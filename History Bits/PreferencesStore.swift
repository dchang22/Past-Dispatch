import Foundation
import SwiftUI
import Combine

@MainActor
final class PreferencesStore: ObservableObject {

    // MARK: - Profile
    @AppStorage("hb.username") var username: String = ""
    @AppStorage("hb.selectedTheme") var selectedTheme: String = "Warm Vintage"

    // MARK: - Notifications
    @AppStorage("hb.notifications.enabled") var notificationsEnabled: Bool = false
    @AppStorage("hb.notifications.time") var notificationTimeRaw: Double =
        PreferencesStore.default9AM.timeIntervalSince1970

    // MARK: - Counts
    @AppStorage("hb.saved.count") var savedCount: Int = 0
    @AppStorage("hb.facts.read.total") var factsReadTotal: Int = 0

    // ✅ NEW: promotion tracking (rank TITLE only, not stars)
    @AppStorage("hb.rank.lastTitle") var lastRankTitle: String = ""
    @AppStorage("hb.rank.pendingTitle") var pendingRankTitle: String = ""
    @AppStorage("hb.rank.pendingFull") var pendingRankFull: String = ""

    // MARK: - Onboarding
    @AppStorage("hb.onboarding.done") var hasCompletedOnboarding: Bool = false

    // MARK: - Defaults
    static var default9AM: Date {
        var comps = DateComponents()
        comps.hour = 9
        comps.minute = 0
        return Calendar.current.date(from: comps) ?? Date()
    }

    // MARK: - Computed
    var notificationTime: Date {
        get { Date(timeIntervalSince1970: notificationTimeRaw) }
        set { notificationTimeRaw = newValue.timeIntervalSince1970 }
    }

    // MARK: - Mutations
    func incrementSavedCount() {
        savedCount += 1
    }

    func incrementFactsReadTotal() {
        factsReadTotal += 1
    }
}
