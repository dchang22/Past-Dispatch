import SwiftUI

@main
struct HistoryBitsApp: App {
    @StateObject private var streakStore = StreakStore()
    @StateObject private var prefs = PreferencesStore()
    @StateObject private var achievements = AchievementStore()
    @StateObject private var factStore = FactStore()
    @StateObject private var dayManager = DailyFactsManager()   // ← must exist

    var body: some Scene {
        WindowGroup {
            RootView()
                // ↓↓↓ these lines “inject” the objects so any child view can use @EnvironmentObject
                .environmentObject(streakStore)
                .environmentObject(prefs)
                .environmentObject(achievements)
                .environmentObject(NotificationManager.shared)
                .environmentObject(factStore)                     // ← FactStore injected
                .environmentObject(dayManager)                    // ← DailyFactsManager injected
                .onAppear {
                    streakStore.bumpOnLaunch()
                    achievements.checkAll(savedCount: prefs.savedCount,
                                          streak: streakStore.streakCount,
                                          bestStreak: streakStore.bestStreak)
                }
        }
    }
}
