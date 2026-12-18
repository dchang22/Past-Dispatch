import SwiftUI

@main
struct HistoryBitsApp: App {
    @StateObject private var streakStore = StreakStore()
    @StateObject private var prefs = PreferencesStore()
    @StateObject private var achievements = AchievementStore()
    @StateObject private var factStore = FactStore()
    @StateObject private var dayManager = DailyFactsManager()

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                // Make the shared stores available to every screen via @EnvironmentObject.
                .environmentObject(streakStore)
                .environmentObject(prefs)
                .environmentObject(achievements)
                .environmentObject(NotificationManager.shared)
                .environmentObject(factStore)
                .environmentObject(dayManager)
                .onAppear {
                    achievements.checkAll(savedCount: dayManager.saved.count,
                                          streak: streakStore.currentStreak,
                                          bestStreak: streakStore.bestStreak)
                }
        }
        .onChange(of: scenePhase) { phase in
            // If the app was left open overnight, load the new day's Dispatch when it comes back.
            if phase == .active {
                Task { await dayManager.refreshForTodayIfNeeded() }
            }
        }
    }
}
