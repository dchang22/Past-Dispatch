import Foundation
import Combine

@MainActor
final class StreakStore: ObservableObject {
    @Published private(set) var streakCount: Int
    @Published private(set) var bestStreak: Int
    @Published private(set) var lastOpenedDate: Date?

    private let calendar = Calendar.current
    private let kStreakCount = "hb.streak.count"
    private let kBestStreak  = "hb.streak.best"
    private let kLastOpen    = "hb.streak.lastOpen"

    init() {
        let d = UserDefaults.standard
        self.streakCount   = d.integer(forKey: kStreakCount)
        self.bestStreak    = d.integer(forKey: kBestStreak)
        self.lastOpenedDate = d.object(forKey: kLastOpen) as? Date
    }

    func bumpOnLaunch() {
        let today = Date()
        defer {
            lastOpenedDate = today
            UserDefaults.standard.set(today, forKey: kLastOpen)
        }

        guard let last = lastOpenedDate else {
            setStreak(1)
            return
        }

        if calendar.isDateInToday(last) { return } // already counted today

        if let diff = calendar.dateComponents([.day], from: calendar.startOfDay(for: last),
                                              to: calendar.startOfDay(for: today)).day {
            if diff == 1 {
                setStreak(streakCount + 1)
            } else if diff > 1 {
                setStreak(1)
            }
        }
    }

    private func setStreak(_ value: Int) {
        streakCount = max(1, value)
        bestStreak  = max(bestStreak, streakCount)
        let d = UserDefaults.standard
        d.set(streakCount, forKey: kStreakCount)
        d.set(bestStreak,  forKey: kBestStreak)
    }

    func reset() {
        setStreak(1)
        lastOpenedDate = Date()
        UserDefaults.standard.set(lastOpenedDate!, forKey: kLastOpen)
    }
}

//  StreakStore.swift
//  History Bits
//
//  Created by Diego Chang on 11/7/25.
//

