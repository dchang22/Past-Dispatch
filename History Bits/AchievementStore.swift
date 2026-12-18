import Foundation
import Combine

struct Achievement: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let detail: String
    var unlocked: Bool
}

@MainActor
final class AchievementStore: ObservableObject {
    @Published var achievements: [Achievement] = []

    private let kSharedOnce = "hb.ach.sharedOnce"

    init() {
        achievements = [
            Achievement(title: "Scholar",   detail: "Read 5 days in a row", unlocked: false),
            Achievement(title: "Historian", detail: "Save 10 facts",        unlocked: false),
            Achievement(title: "Messenger", detail: "Share a fact",         unlocked: UserDefaults.standard.bool(forKey: kSharedOnce)),
            Achievement(title: "Marathon",  detail: "Best streak ≥ 30",     unlocked: false)
        ]
    }

    func markSharedOnce() {
        UserDefaults.standard.set(true, forKey: kSharedOnce)
        checkAll(savedCount: nil, streak: nil, bestStreak: nil)
    }

    func checkAll(savedCount: Int?, streak: Int?, bestStreak: Int?) {
        var updated = achievements

        func set(_ name: String, _ isOn: Bool) {
            if let i = updated.firstIndex(where: { $0.title == name }) {
                updated[i].unlocked = isOn
            }
        }

        if let s = streak { set("Scholar", s >= 5) }
        if let b = bestStreak { set("Marathon", b >= 30) }
        if let sv = savedCount { set("Historian", sv >= 10) }
        set("Messenger", UserDefaults.standard.bool(forKey: kSharedOnce))

        achievements = updated
    }
}
//
//  AchievementStore.swift
//  History Bits
//
//  Created by Diego Chang on 11/7/25.
//

