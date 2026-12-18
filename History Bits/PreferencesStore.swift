import Foundation
import SwiftUI
import Combine

@MainActor
final class PreferencesStore: ObservableObject {
    // Note: @AppStorage inside an ObservableObject does not refresh views on its own,
    // so each property announces its change explicitly.

    // MARK: - Profile
    @AppStorage("hb.username") var username: String = "" { willSet { objectWillChange.send() } }

    // MARK: - Notifications
    @AppStorage("hb.notifications.enabled") var notificationsEnabled: Bool = false { willSet { objectWillChange.send() } }
    @AppStorage("hb.notifications.time") var notificationTimeRaw: Double =
        PreferencesStore.default9AM.timeIntervalSince1970 { willSet { objectWillChange.send() } }

    // MARK: - Counts
    @AppStorage("hb.facts.read.total") var factsReadTotal: Int = 0 { willSet { objectWillChange.send() } }

    // MARK: - Promotion tracking (rank TITLE only, not stars)
    @AppStorage("hb.rank.lastTitle") var lastRankTitle: String = "" { willSet { objectWillChange.send() } }
    @AppStorage("hb.rank.pendingTitle") var pendingRankTitle: String = "" { willSet { objectWillChange.send() } }
    @AppStorage("hb.rank.pendingFull") var pendingRankFull: String = "" { willSet { objectWillChange.send() } }

    // MARK: - Onboarding
    @AppStorage("hb.onboarding.done") var hasCompletedOnboarding: Bool = false { willSet { objectWillChange.send() } }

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

    var notificationHourMinute: (hour: Int, minute: Int) {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: notificationTime)
        return (comps.hour ?? 9, comps.minute ?? 0)
    }

    // MARK: - Mutations
    func incrementFactsReadTotal() {
        factsReadTotal += 1
    }
}
