import SwiftUI

/// First-launch welcome: name, look, and daily reminder.
struct OnboardingView: View {
    @EnvironmentObject var prefs: PreferencesStore
    @EnvironmentObject var notifier: NotificationManager
    @EnvironmentObject var theme: ThemeManager

    @State private var localUsername: String = ""
    @State private var style: ThemeStyle = .warmVintage
    @State private var nightMode = false
    @State private var wantsNotifications = true
    @State private var time: Date = PreferencesStore.default9AM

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

                    Picker("Style", selection: $style) {
                        ForEach(ThemeStyle.allCases) { Text($0.title).tag($0) }
                    }

                    Toggle("Night Mode", isOn: $nightMode)
                }

                Section("Daily reminder") {
                    Toggle("Enable notifications", isOn: $wantsNotifications)
                    DatePicker("Notify me at", selection: $time, displayedComponents: .hourAndMinute)
                        .disabled(!wantsNotifications)
                }

                Section {
                    Button {
                        finish()
                    } label: {
                        Text("Finish")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(trimmedUsername.isEmpty)
                }
            }
            .navigationTitle("History Bits")
        }
        .onAppear {
            localUsername = prefs.username
            style = theme.style
            nightMode = theme.nightModeOn
            time = prefs.notificationTime
            wantsNotifications = true
        }
        // Preview the look live while choosing.
        .onChange(of: style) { theme.style = $0 }
        .onChange(of: nightMode) { theme.nightModeOn = $0 }
        .preferredColorScheme(nightMode ? .dark : .light)
    }

    private func finish() {
        prefs.username = trimmedUsername
        prefs.notificationTime = time
        prefs.notificationsEnabled = wantsNotifications
        theme.style = style
        theme.nightModeOn = nightMode

        if wantsNotifications {
            Task {
                _ = await notifier.requestAuthorization()
                let (hour, minute) = prefs.notificationHourMinute
                await notifier.scheduleDaily(hour: hour, minute: minute)
            }
        } else {
            notifier.cancelAll()
        }

        // Closes the welcome screen (RootView watches this flag).
        prefs.hasCompletedOnboarding = true
    }
}
