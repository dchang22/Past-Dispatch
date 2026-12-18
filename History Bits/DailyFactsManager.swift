import Foundation
import Combine

/// Builds today's **Dispatch** (10 briefs) and remembers which briefs were read and saved.
///
/// Today's selection is stored, so reopening the app shows the same facts all day.
/// A new set is picked only when the calendar day changes.
@MainActor
final class DailyFactsManager: ObservableObject {
    @Published private(set) var todayFacts: [Fact] = []
    @Published private(set) var readToday: Set<UUID> = []
    @Published private(set) var saved: Set<UUID> = []

    private var allFacts: [Fact] = []
    private let dailyFactsCount = 10

    // persistence keys
    private let todayKey     = "hb_today_key"        // "yyyy-MM-dd" of the current selection
    private let todayIDsKey  = "hb_today_ids"        // ordered ids of today's facts
    private let savedKey     = "hb_saved_ids"
    private let shownKey     = "hb_shown_fact_ids"   // no-repeat pool
    private let readTodayKey = "hb_read_today_ids"

    private var shown: Set<UUID> = []

    init() {
        restorePersistedState()
    }

    // MARK: - Read-only helpers for the UI

    var savedFacts: [Fact] {
        allFacts.filter { saved.contains($0.id) }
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
        refreshForTodayIfNeeded()
    }

    /// Picks a new set of facts if the day has changed (or if today's set can't be restored).
    func refreshForTodayIfNeeded() {
        guard !allFacts.isEmpty else { return }

        let today = Self.dayString(for: Date())
        let savedDay = UserDefaults.standard.string(forKey: todayKey)

        if savedDay == today, let restored = restoreTodayFacts(), !restored.isEmpty {
            todayFacts = restored
            return
        }

        pickNewFacts()
        UserDefaults.standard.set(today, forKey: todayKey)
    }

    private func restoreTodayFacts() -> [Fact]? {
        guard let ids = UserDefaults.standard.array(forKey: todayIDsKey) as? [String] else { return nil }
        let byID = Dictionary(allFacts.map { ($0.id.uuidString, $0) }, uniquingKeysWith: { first, _ in first })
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
