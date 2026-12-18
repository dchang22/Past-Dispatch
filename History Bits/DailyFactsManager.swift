import Foundation
import Combine

@MainActor
final class DailyFactsManager: ObservableObject {
    @Published private(set) var todayFacts: [Fact] = []

    // ✅ read tracking (no restrictions)
    @Published private(set) var readToday: Set<UUID> = []

    @Published private(set) var saved: Set<UUID> = []

    private var allFacts: [Fact] = []
    private let dailyFactsCount = 10
    private let todayKey = "hb_today_key"

    // persistence keys
    private let savedKey = "hb_saved_ids"

    // no-repeat system
    private let shownKey = "hb_shown_fact_ids"
    private var shown: Set<UUID> = []

    // persistence key for read-today set
    private let readTodayKey = "hb_read_today_ids"

    // MARK: - Rank system (same ladder + rules as TodayView)
    enum RankStyle { case prefix, suffix }
    struct Rank { let title: String; let style: RankStyle }

    private let rankLadder: [Rank] = [
        // Military (prefix)
        Rank(title: "Cadet", style: .prefix),
        Rank(title: "Private", style: .prefix),
        Rank(title: "Corporal", style: .prefix),
        Rank(title: "Lieutenant", style: .prefix),
        Rank(title: "Captain", style: .prefix),

        // Academic / historical (suffix)
        Rank(title: "Archivist", style: .suffix),
        Rank(title: "Chronicler", style: .suffix),
        Rank(title: "Antiquarian", style: .suffix),
        Rank(title: "Curator", style: .suffix),
        Rank(title: "Annalist", style: .suffix),
        Rank(title: "Tacitean", style: .suffix),
        Rank(title: "Plinian", style: .suffix),
        Rank(title: "Strategist", style: .suffix),
        Rank(title: "Historian", style: .suffix),
        Rank(title: "Custodian", style: .suffix),
        Rank(title: "Gibbonian", style: .suffix),
        Rank(title: "Scholar", style: .suffix),
        Rank(title: "Herodotean", style: .suffix),
        Rank(title: "Keeper", style: .suffix),
        Rank(title: "Buff", style: .suffix)
    ]

    private func titleOnly(rankIndex: Int) -> String {
        let safe = min(max(rankIndex, 0), rankLadder.count - 1)
        return rankLadder[safe].title
    }

    private func formattedRank(userName: String, rankIndex: Int, stars: Int) -> String {
        let safeIndex = min(max(rankIndex, 0), rankLadder.count - 1)
        let rank = rankLadder[safeIndex]
        let starString = String(repeating: "★", count: max(1, min(3, stars)))

        switch rank.style {
        case .prefix:
            return "\(rank.title) \(userName) \(starString)"
        case .suffix:
            return "\(userName) the \(rank.title) \(starString)"
        }
    }

    // computed list for SavedView
    var savedFacts: [Fact] {
        allFacts.filter { saved.contains($0.id) }
    }

    func isSaved(_ fact: Fact) -> Bool {
        saved.contains(fact.id)
    }

    // helpers for UI
    var readTodayCount: Int { readToday.count }
    var dailyTotal: Int { todayFacts.count }
    var hasReadAllToday: Bool { dailyTotal > 0 && readTodayCount >= dailyTotal }

    func hasRead(_ fact: Fact) -> Bool {
        readToday.contains(fact.id)
    }

    // ✅ NEW: call this when opening a fact (this version also updates total reads + promotion)
    func markRead(_ fact: Fact, prefs: PreferencesStore) {
        guard todayFacts.contains(where: { $0.id == fact.id }) else { return }

        // Only count once per day per fact
        let inserted = readToday.insert(fact.id).inserted
        if inserted {
            persistReadToday()

            // ✅ increment all-time reads
            prefs.incrementFactsReadTotal()

            // ✅ compute new title/rank from TOTAL reads
            let total = max(0, prefs.factsReadTotal)
            let rankIndex = min(total / 10, rankLadder.count - 1)
            let newTitle = titleOnly(rankIndex: rankIndex)

            // Only show promo when TITLE changes (stars don’t trigger it)
            if newTitle != prefs.lastRankTitle {
                let trimmed = prefs.username.trimmingCharacters(in: .whitespacesAndNewlines)
                let userName = trimmed.isEmpty ? "You" : trimmed
                let stars = min(3, max(1, (total % 10) / 3 + 1))

                prefs.pendingRankTitle = newTitle
                prefs.pendingRankFull = formattedRank(userName: userName, rankIndex: rankIndex, stars: stars)

                // Do NOT update lastRankTitle here; TodayView clears pending + sets lastRankTitle after the banner dismisses.
            }
        }
    }

    // ✅ Keep your old signature too (so nothing else breaks)
    func markRead(_ fact: Fact) {
        guard todayFacts.contains(where: { $0.id == fact.id }) else { return }
        if readToday.insert(fact.id).inserted {
            persistReadToday()
        }
    }

    // Load facts + restore persisted state
    func initializeIfNeeded(with facts: [Fact]) async {
        self.allFacts = facts
        restorePersistedState()
        refreshForTodayIfNeeded(force: true)
    }

    func refreshForTodayIfNeeded(force: Bool = false) {
        let savedDate = UserDefaults.standard.string(forKey: todayKey)
        let today = DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .none)

        if force || savedDate != today {
            // pick today's facts with no repeats until pool is exhausted
            let unseen = allFacts.filter { !shown.contains($0.id) }
            let source = unseen.count >= dailyFactsCount ? unseen : allFacts

            let selection = Array(source.shuffled().prefix(dailyFactsCount))
            todayFacts = selection

            selection.forEach { shown.insert($0.id) }
            persistShown()

            // reset daily read tracking
            readToday.removeAll()
            persistReadToday()

            UserDefaults.standard.set(today, forKey: todayKey)
        }
    }

    func toggleSaved(_ fact: Fact) {
        if saved.contains(fact.id) {
            saved.remove(fact.id)
        } else {
            saved.insert(fact.id)
        }
        persistSaved()
    }

    // MARK: - persistence
    private func restorePersistedState() {
        if let savedData = UserDefaults.standard.array(forKey: savedKey) as? [String] {
            self.saved = Set(savedData.compactMap { UUID(uuidString: $0) })
        }
        if let shownData = UserDefaults.standard.array(forKey: shownKey) as? [String] {
            self.shown = Set(shownData.compactMap { UUID(uuidString: $0) })
        }
        if let readData = UserDefaults.standard.array(forKey: readTodayKey) as? [String] {
            self.readToday = Set(readData.compactMap { UUID(uuidString: $0) })
        }
    }

    private func persistSaved() {
        let ids = saved.map { $0.uuidString }
        UserDefaults.standard.set(ids, forKey: savedKey)
    }

    private func persistShown() {
        let ids = shown.map { $0.uuidString }
        UserDefaults.standard.set(ids, forKey: shownKey)
    }

    private func persistReadToday() {
        let ids = readToday.map { $0.uuidString }
        UserDefaults.standard.set(ids, forKey: readTodayKey)
    }
}
