import Foundation
import SwiftUI
import Combine

@MainActor
final class PreferencesStore: ObservableObject {
    @AppStorage("hb.username") var username: String = ""
    @AppStorage("hb.selectedTheme") var selectedTheme: String = "Warm Vintage"

    @AppStorage("hb.notifications.enabled") var notificationsEnabled: Bool = false
    @AppStorage("hb.notifications.time") var notificationTimeRaw: Double = PreferencesStore.default9AM.timeIntervalSince1970

    @AppStorage("hb.saved.count") var savedCount: Int = 0

    @AppStorage("hb.onboarding.done") var hasCompletedOnboarding: Bool = false

    static var default9AM: Date {
        var comps = DateComponents()
        comps.hour = 9; comps.minute = 0
        return Calendar.current.date(from: comps) ?? Date()
    }

    var notificationTime: Date {
        get { Date(timeIntervalSince1970: notificationTimeRaw) }
        set { notificationTimeRaw = newValue.timeIntervalSince1970 }
    }

    func incrementSavedCount() {
        savedCount += 1
    }
}
