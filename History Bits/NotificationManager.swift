import Combine
import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined

    // MARK: - Init
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // MARK: - NEW: Time-of-day copy (for SettingsView or anywhere)
    func blurbForTime(hour: Int, minute: Int) -> String {
        let h = max(0, min(23, hour)) // clamp to 0...23

        if h >= 0 && h < 11 {
            return "Just some knowledge with your morning coffee ☕️"
        } else if h >= 11 && h < 17 {
            return "Take a break from work and learn something new 🧠"
        } else {
            return "Unwind from a long day with a quick history bit 🌙"
        }
    }

    // MARK: - Delegate — show banners in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        // Handle tap if desired
        print("Tapped notification:", response.notification.request.identifier)
    }

    // MARK: - Authorization (async on iOS 16+, closure fallback earlier)
    func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()

        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus

        if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
            return true
        }

        do {
            let granted: Bool
            if #available(iOS 16.0, *) {
                granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            } else {
                granted = await withCheckedContinuation { cont in
                    center.requestAuthorization(options: [.alert, .sound, .badge]) { g, _ in
                        cont.resume(returning: g)
                    }
                }
            }

            let newSettings = await center.notificationSettings()
            authorizationStatus = newSettings.authorizationStatus
            return granted
        } catch {
            print("Notification auth error:", error)
            return false
        }
    }

    // MARK: - Scheduling
    /// Schedules the repeating daily reminder, replacing any earlier one.
    /// If no body is given, the text matches the time of day.
    func scheduleDaily(hour: Int, minute: Int, body: String? = nil) async {
        cancelAll()
        let text = body ?? blurbForTime(hour: hour, minute: minute)

        let content = UNMutableNotificationContent()
        content.title = "History Bits"
        content.body = text
        content.sound = .default

        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "hb.daily", content: content, trigger: trigger)

        if #available(iOS 16.0, *) {
            try? await UNUserNotificationCenter.current().add(req)
        } else {
            addLegacy(req)  // <- no deprecation warning
        }
    }

    func scheduleOneOff(in seconds: TimeInterval, body: String) async {
        let content = UNMutableNotificationContent()
        content.title = "History Bits"
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false)
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

        if #available(iOS 16.0, *) {
            try? await UNUserNotificationCenter.current().add(req)
        } else {
            addLegacy(req)  // <- no deprecation warning
        }
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: - Legacy helper to avoid warnings on iOS < 16
    @available(iOS, introduced: 10.0, deprecated: 16.0)
    private func addLegacy(_ request: UNNotificationRequest) {
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }
}
