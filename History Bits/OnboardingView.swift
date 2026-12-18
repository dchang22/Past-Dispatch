import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var prefs: PreferencesStore
    @EnvironmentObject var streak: StreakStore
    @EnvironmentObject var achievements: AchievementStore
    @EnvironmentObject var notifier: NotificationManager
    @Environment(\.dismiss) private var dismiss

    @State private var localUsername: String = ""
    @State private var theme: String = "Warm Vintage"
    @State private var wantsNotifications = true
    @State private var time: Date = PreferencesStore.default9AM

    let themes = ["Warm Vintage", "Modern Academic", "Night Mode"]

    // ✅ NEW: trimmed username helper
    private var trimmedUsername: String {
        localUsername.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Welcome") {
                    TextField("What is your name?", text: $localUsername)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()

                    Picker("Theme", selection: $theme) {
                        ForEach(themes, id: \.self) { Text($0) }
                    }
                }

                Section("Daily reminder") {
                    Toggle("Enable notifications", isOn: $wantsNotifications)
                    DatePicker("Notify me at", selection: $time, displayedComponents: .hourAndMinute)
                        .disabled(!wantsNotifications)
                }

                Section {
                    Button(role: .none) {
                        finish()
                    } label: {
                        Text("Finish")
                            .frame(maxWidth: .infinity)
                    }
                    // ✅ NEW: require a name before finishing
                    .disabled(trimmedUsername.isEmpty)
                }
            }
            .navigationTitle("History Bits")
        }
        .onAppear {
            localUsername = prefs.username
            theme = prefs.selectedTheme
            time = prefs.notificationTime
            wantsNotifications = prefs.notificationsEnabled
        }
    }

    private func finish() {
        prefs.username = trimmedUsername
        prefs.selectedTheme = theme
        prefs.notificationTime = time
        prefs.notificationsEnabled = wantsNotifications
        prefs.hasCompletedOnboarding = true

        if wantsNotifications {
            Task {
                _ = await notifier.requestAuthorization()
                let comps = Calendar.current.dateComponents([.hour, .minute], from: time)
                await notifier.scheduleDaily(
                    hour: comps.hour ?? 9,
                    minute: comps.minute ?? 0,
                    body: "Your daily history bit awaits."
                )
            }
        } else {
            notifier.cancelAll()
        }

        streak.bumpOnLaunch()
        achievements.checkAll(savedCount: prefs.savedCount,
                              streak: streak.streakCount,
                              bestStreak: streak.bestStreak)
    }
}
