import Foundation
import Combine

/// Tracks reading streaks: consecutive days on which the reader opened at least one brief.
/// (Opening the app without reading no longer counts.)
@MainActor
final class StreakStore: ObservableObject {
    @Published private(set) var streakCount: Int
    @Published private(set) var bestStreak: Int
    @Published private(set) var lastReadDate: Date?

    private let calendar = Calendar.current
    private let kStreakCount = "hb.streak.count"
    private let kBestStreak  = "hb.streak.best"
    private let kLastRead    = "hb.streak.lastOpen"   // key kept from the earlier version

    init() {
        let d = UserDefaults.standard
        self.streakCount  = d.integer(forKey: kStreakCount)
        self.bestStreak   = d.integer(forKey: kBestStreak)
        self.lastReadDate = d.object(forKey: kLastRead) as? Date
    }

    /// The streak as it stands right now: 0 if the reader missed a full day.
    var currentStreak: Int {
        guard let last = lastReadDate else { return 0 }
        if calendar.isDateInToday(last) || calendar.isDateInYesterday(last) {
            return streakCount
        }
        return 0
    }

    /// Whether the reader has already read something today.
    var hasReadToday: Bool {
        guard let last = lastReadDate else { return false }
        return calendar.isDateInToday(last)
    }

    /// Call when the reader opens one of today’s briefs. Safe to call many times a day.
    func recordRead() {
        let today = Date()

        if let last = lastReadDate {
            if calendar.isDateInToday(last) { return } // already counted today
            setStreak(calendar.isDateInYesterday(last) ? streakCount + 1 : 1)
        } else {
            setStreak(1)
        }

        lastReadDate = today
        UserDefaults.standard.set(today, forKey: kLastRead)
    }

    private func setStreak(_ value: Int) {
        streakCount = max(1, value)
        bestStreak  = max(bestStreak, streakCount)
        let d = UserDefaults.standard
        d.set(streakCount, forKey: kStreakCount)
        d.set(bestStreak,  forKey: kBestStreak)
    }
}
