import SwiftUI

struct RootView: View {
    @StateObject private var theme = ThemeManager.shared
    @State private var showSplash = true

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
    }
}
