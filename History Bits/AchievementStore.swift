import Foundation
import Combine

struct Achievement: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let detail: String
    var unlocked: Bool
}

/// Achievements stay unlocked once earned (e.g. un-saving a fact won't take "Historian" away).
@MainActor
final class AchievementStore: ObservableObject {
    @Published private(set) var achievements: [Achievement] = []

    private let kSharedOnce = "hb.ach.sharedOnce"
    private let kUnlocked   = "hb.ach.unlocked"

    private var unlocked: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: kUnlocked) ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: kUnlocked) }
    }

    init() {
        if UserDefaults.standard.bool(forKey: kSharedOnce) {
            unlocked.insert("Messenger")
        }
        rebuild()
    }

    func markSharedOnce() {
        UserDefaults.standard.set(true, forKey: kSharedOnce)
        unlock("Messenger")
    }

    /// Pass whatever values are known; nil values are skipped.
    func checkAll(savedCount: Int?, streak: Int?, bestStreak: Int?) {
        if let s = streak, s >= 5 { unlock("Scholar") }
        if let b = bestStreak, b >= 5 { unlock("Scholar") }
        if let b = bestStreak, b >= 30 { unlock("Marathon") }
        if let sv = savedCount, sv >= 10 { unlock("Historian") }
    }

    private func unlock(_ title: String) {
        guard !unlocked.contains(title) else { return }
        unlocked.insert(title)
        rebuild()
    }

    private func rebuild() {
        let done = unlocked
        achievements = [
            Achievement(title: "Scholar",   detail: "Read 5 days in a row", unlocked: done.contains("Scholar")),
            Achievement(title: "Historian", detail: "Save 10 facts",        unlocked: done.contains("Historian")),
            Achievement(title: "Messenger", detail: "Share a fact",         unlocked: done.contains("Messenger")),
            Achievement(title: "Marathon",  detail: "Read 30 days in a row", unlocked: done.contains("Marathon"))
        ]
    }
}
