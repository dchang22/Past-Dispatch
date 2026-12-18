import SwiftUI

struct RootView: View {
    @StateObject private var theme = ThemeManager.shared
    @EnvironmentObject var prefs: PreferencesStore
    @EnvironmentObject var streak: StreakStore
    @EnvironmentObject var achievements: AchievementStore
    @EnvironmentObject var dayManager: DailyFactsManager

    @State private var showSplash = true

    /// Show the welcome screen until the reader has finished it once.
    private var showOnboarding: Binding<Bool> {
        Binding(
            get: { !showSplash && !prefs.hasCompletedOnboarding },
            set: { _ in } // OnboardingView sets hasCompletedOnboarding when finished
        )
    }

    var body: some View {
        ZStack {
            TabView {
                TodayView()
                    .tabItem { Label("Today", systemImage: "sun.max.fill") }

                SavedView()
                    .tabItem { Label("Saved", systemImage: "bookmark.fill") }

                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gearshape") }
            }
            .environmentObject(theme)
            .preferredColorScheme(theme.nightModeOn ? .dark : .light)
            .background(theme.current.background.ignoresSafeArea())
            .tint(theme.current.accent)

            if showSplash {
                SplashView {
                    withAnimation(.easeInOut(duration: 0.3)) { showSplash = false }
                }
                .environmentObject(theme)
                .transition(.opacity)
                .zIndex(10)
                .allowsHitTesting(false)
            }
        }
        .fullScreenCover(isPresented: showOnboarding) {
            OnboardingView()
                .environmentObject(theme)
                .environmentObject(prefs)
                .environmentObject(streak)
                .environmentObject(achievements)
                .environmentObject(NotificationManager.shared)
                .interactiveDismissDisabled()
        }
    }
}
