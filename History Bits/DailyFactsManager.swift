//
//  DailyFactsManager 2.swift
//  History Bits
//
//  Created by Diego Chang on 10/16/25.
//


import Foundation
import Combine

@MainActor
final class DailyFactsManager: ObservableObject {
    @Published private(set) var todayFacts: [Fact] = []
    @Published private(set) var readsRemaining: Int = 5        // 5 opens/day
    @Published private(set) var saved: Set<UUID> = []
    @Published private(set) var unlocked: Set<UUID> = []       // facts opened today

    private var allFacts: [Fact] = []
    private let todayLimit = 5

    func initializeIfNeeded(with facts: [Fact]) async {
        self.allFacts = facts
        refreshForTodayIfNeeded()
        loadSaved()
        loadUnlocked()
    }

    func refreshForTodayIfNeeded(force: Bool = false) {
        let key = Self.todayKey(date: Date())
        let storedKey = UserDefaults.standard.string(forKey: HBKeys.todayDateKey)
        if storedKey != key || force {
            UserDefaults.standard.set(key, forKey: HBKeys.todayDateKey)
            UserDefaults.standard.set(0, forKey: HBKeys.dailyReadCount)
            readsRemaining = todayLimit
            unlocked = []
            UserDefaults.standard.set([], forKey: HBKeys.unlockedTodayIDs)
            selectTodayFacts()
        } else {
            let used = UserDefaults.standard.integer(forKey: HBKeys.dailyReadCount)
            readsRemaining = max(0, todayLimit - used)
            restoreTodayFacts()
        }
    }

    /// Open a fact. If already unlocked today, doesn't consume another read.
    @discardableResult
    func open(_ fact: Fact) -> Bool {
        if unlocked.contains(fact.id) { return true }
        guard readsRemaining > 0 else { return false }
        let used = UserDefaults.standard.integer(forKey: HBKeys.dailyReadCount) + 1
        UserDefaults.standard.set(used, forKey: HBKeys.dailyReadCount)
        readsRemaining = max(0, todayLimit - used)
        unlocked.insert(fact.id)
        UserDefaults.standard.set(Array(unlocked).map { $0.uuidString }, forKey: HBKeys.unlockedTodayIDs)
        return true
    }

    func toggleSaved(_ fact: Fact) {
        var set = saved
        if set.contains(fact.id) { set.remove(fact.id) } else { set.insert(fact.id) }
        saved = set
        UserDefaults.standard.set(Array(set).map { $0.uuidString }, forKey: HBKeys.savedIDs)
    }

    private func loadSaved() {
        let ids = UserDefaults.standard.stringArray(forKey: HBKeys.savedIDs) ?? []
        saved = Set(ids.compactMap { UUID(uuidString: $0) })
    }

    private func loadUnlocked() {
        let ids = UserDefaults.standard.stringArray(forKey: HBKeys.unlockedTodayIDs) ?? []
        unlocked = Set(ids.compactMap { UUID(uuidString: $0) })
    }

    private func selectTodayFacts() {
        let recent = Self.getRecentSet()
        let pool = allFacts.filter { !recent.contains($0.id) }
        var selection: [Fact] = []
        if pool.count >= todayLimit {
            selection = Array(pool.shuffled().prefix(todayLimit))
        } else {
            selection = pool.shuffled()
            let remaining = todayLimit - selection.count
            let remainder = allFacts.filter { recent.contains($0.id) }.shuffled().prefix(remaining)
            selection.append(contentsOf: remainder)
        }
        todayFacts = selection
        UserDefaults.standard.set(selection.map { $0.id.uuidString }, forKey: HBKeys.todayIDs)

        // reset unlocked set for the new day
        unlocked = []
        UserDefaults.standard.set([], forKey: HBKeys.unlockedTodayIDs)

        var newRecent = Array(recent)
        newRecent.append(contentsOf: selection.map { $0.id })
        let maxRecent = 14 * todayLimit
        if newRecent.count > maxRecent { newRecent = Array(newRecent.suffix(maxRecent)) }
        Self.setRecentSet(Set(newRecent))
    }

    private func restoreTodayFacts() {
        let idStrings = UserDefaults.standard.stringArray(forKey: HBKeys.todayIDs) ?? []
        let idSet = Set(idStrings.compactMap { UUID(uuidString: $0) })
        todayFacts = allFacts.filter { idSet.contains($0.id) }
        if todayFacts.isEmpty || todayFacts.count != idSet.count {
            selectTodayFacts()
        }
    }

    // helpers
    private static func todayKey(date: Date) -> String {
        let fmt = DateFormatter()
        fmt.calendar = Calendar(identifier: .gregorian)
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: date)
    }
    private static func getRecentSet() -> Set<UUID> {
        let ids = UserDefaults.standard.stringArray(forKey: HBKeys.recentIDs) ?? []
        return Set(ids.compactMap { UUID(uuidString: $0) })
    }
    private static func setRecentSet(_ set: Set<UUID>) {
        UserDefaults.standard.set(Array(set).map { $0.uuidString }, forKey: HBKeys.recentIDs)
    }
}
