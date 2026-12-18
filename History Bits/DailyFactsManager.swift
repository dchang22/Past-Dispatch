import Foundation
import Combine

/// Builds today's **Dispatch** (10 briefs) and remembers which briefs were read and saved.
///
/// Each day it first asks the database for the Dispatch scheduled in the Control Center
/// (see DispatchService). If that isn't available (offline, not set up, nothing scheduled),
/// it picks 10 briefs from the bundled library instead.
/// Today's selection is stored, so reopening the app shows the same briefs all day.
@MainActor
final class DailyFactsManager: ObservableObject {
    @Published private(set) var todayFacts: [Fact] = []
    @Published private(set) var readToday: Set<UUID> = []
    @Published private(set) var saved: Set<UUID> = []

    private var allFacts: [Fact] = []
    private let dailyFactsCount = 10

    /// Every brief downloaded from the database, kept on the device so saved clippings
    /// and today's Dispatch still open offline.
    private var archive: [UUID: Fact] = [:]
    private var isRefreshing = false

    // persistence keys
    private let todayKey     = "hb_today_key"        // "yyyy-MM-dd" of the current selection
    private let todayIDsKey  = "hb_today_ids"        // ordered ids of today's facts
    private let savedKey     = "hb_saved_ids"
    private let shownKey     = "hb_shown_fact_ids"   // no-repeat pool
    private let readTodayKey = "hb_read_today_ids"
    private let todaySourceKey = "pd_today_source"   // "server" or "library"

    private var shown: Set<UUID> = []

    init() {
        restorePersistedState()
    }

    // MARK: - Read-only helpers for the UI

    var savedFacts: [Fact] {
        let fromLibrary = allFacts.filter { saved.contains($0.id) }
        let libraryIDs = Set(fromLibrary.map(\.id))
        let fromServer = archive.values
            .filter { saved.contains($0.id) && !libraryIDs.contains($0.id) }
            .sorted { $0.title < $1.title }
        return fromServer + fromLibrary
    }

    func isSaved(_ fact: Fact) -> Bool { saved.contains(fact.id) }
    func hasRead(_ fact: Fact) -> Bool { readToday.contains(fact.id) }
    func isTodayFact(_ fact: Fact) -> Bool { todayFacts.contains { $0.id == fact.id } }

    var readTodayCount: Int { readToday.count }
    var dailyTotal: Int { todayFacts.count }
    var hasReadAllToday: Bool { dailyTotal > 0 && readTodayCount >= dailyTotal }

    // MARK: - Reading

    /// Marks one of today's facts as read. Counts once per fact per day.
    /// Updates the all-time read count and queues a promotion banner when the rank title changes.
    /// - Returns: `true` if this was the first time the fact was read today.
    @discardableResult
    func markRead(_ fact: Fact, prefs: PreferencesStore) -> Bool {
        guard isTodayFact(fact) else { return false }
        guard readToday.insert(fact.id).inserted else { return false }
        persistReadToday()

        prefs.incrementFactsReadTotal()

        // Only announce a promotion when the reader moves UP to a new title (stars alone don't count).
        let progress = RankProgress(userName: prefs.username, totalReads: prefs.factsReadTotal)
        let lastIndex = RankProgress.index(ofTitle: prefs.lastRankTitle) ?? -1
        if progress.rankIndex > lastIndex {
            prefs.pendingRankTitle = progress.titleOnly
            prefs.pendingRankFull = progress.fullTitle
            // TodayView shows the banner, then sets lastRankTitle and clears the pending values.
        } else if progress.rankIndex < lastIndex {
            // The rules changed (e.g. more facts per rank): quietly adjust, no banner.
            prefs.lastRankTitle = progress.titleOnly
        }
        return true
    }

    // MARK: - Daily selection

    /// Call once the fact library has loaded.
    func initializeIfNeeded(with facts: [Fact]) async {
        allFacts = facts
        await refreshForTodayIfNeeded()
    }

    /// Loads today's Dispatch if the day has changed (or if today's set can't be restored).
    func refreshForTodayIfNeeded() async {
        guard !allFacts.isEmpty, !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        let today = Self.dayString(for: Date())
        let defaults = UserDefaults.standard

        if defaults.string(forKey: todayKey) == today, let restored = restoreTodayFacts(), !restored.isEmpty {
            todayFacts = restored
            // Today's set came from the bundled library because the database couldn't be reached.
            // Try again, but only before the reader has started, so nothing changes under them.
            let fromServer = defaults.string(forKey: todaySourceKey) == "server"
            guard !fromServer, readToday.isEmpty, DispatchService.isConfigured else { return }
            if let briefs = await DispatchService.fetchDispatch(for: today), readToday.isEmpty {
                useServerDispatch(briefs, day: today)
            }
            return
        }

        if let briefs = await DispatchService.fetchDispatch(for: today) {
            useServerDispatch(briefs, day: today)
        } else {
            pickNewFacts()
            defaults.set(today, forKey: todayKey)
            defaults.set("library", forKey: todaySourceKey)
        }
    }

    private func useServerDispatch(_ briefs: [Fact], day: String) {
        todayFacts = briefs
        briefs.forEach { archive[$0.id] = $0; shown.insert($0.id) }
        persistArchive()
        persistShown()

        let defaults = UserDefaults.standard
        defaults.set(briefs.map { $0.id.uuidString }, forKey: todayIDsKey)
        defaults.set(day, forKey: todayKey)
        defaults.set("server", forKey: todaySourceKey)

        readToday.removeAll()
        persistReadToday()
    }

    private func restoreTodayFacts() -> [Fact]? {
        guard let ids = UserDefaults.standard.array(forKey: todayIDsKey) as? [String] else { return nil }
        var byID = Dictionary(allFacts.map { ($0.id.uuidString, $0) }, uniquingKeysWith: { first, _ in first })
        for brief in archive.values { byID[brief.id.uuidString] = brief }
        let facts = ids.compactMap { byID[$0] }
        // If the library changed and some facts are gone, start fresh.
        return facts.count == ids.count ? facts : nil
    }

    private func pickNewFacts() {
        // No repeats until every fact has been shown once; then start the cycle again.
        var unseen = allFacts.filter { !shown.contains($0.id) }
        if unseen.count < dailyFactsCount {
            shown.removeAll()
            unseen = allFacts
        }

        let selection = Array(unseen.shuffled().prefix(dailyFactsCount))
        todayFacts = selection

        selection.forEach { shown.insert($0.id) }
        persistShown()
        UserDefaults.standard.set(selection.map { $0.id.uuidString }, forKey: todayIDsKey)

        // New day, new reading progress.
        readToday.removeAll()
        persistReadToday()
    }

    private static func dayString(for date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    // MARK: - Saving

    func toggleSaved(_ fact: Fact) {
        if saved.contains(fact.id) {
            saved.remove(fact.id)
        } else {
            saved.insert(fact.id)
        }
        persistSaved()
    }

    // MARK: - Persistence

    private func restorePersistedState() {
        let d = UserDefaults.standard
        if let ids = d.array(forKey: savedKey) as? [String] {
            saved = Set(ids.compactMap(UUID.init(uuidString:)))
        }
        if let ids = d.array(forKey: shownKey) as? [String] {
            shown = Set(ids.compactMap(UUID.init(uuidString:)))
        }
        if let ids = d.array(forKey: readTodayKey) as? [String] {
            readToday = Set(ids.compactMap(UUID.init(uuidString:)))
        }
        if let data = try? Data(contentsOf: Self.archiveURL),
           let briefs = try? JSONDecoder().decode([Fact].self, from: data) {
            archive = Dictionary(briefs.map { ($0.id, $0) }, uniquingKeysWith: { _, latest in latest })
        }
    }

    private static var archiveURL: URL {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return folder.appendingPathComponent("brief_archive.json")
    }

    private func persistArchive() {
        let url = Self.archiveURL
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(Array(archive.values)) {
            try? data.write(to: url, options: .atomic)
        }
    }

    private func persistSaved() {
        UserDefaults.standard.set(saved.map(\.uuidString), forKey: savedKey)
    }

    private func persistShown() {
        UserDefaults.standard.set(shown.map(\.uuidString), forKey: shownKey)
    }

    private func persistReadToday() {
        UserDefaults.standard.set(readToday.map(\.uuidString), forKey: readTodayKey)
    }
}
