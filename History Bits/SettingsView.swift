import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var streak: StreakStore
    @EnvironmentObject var achievements: AchievementStore
    @EnvironmentObject var appPrefs: PreferencesStore
    @EnvironmentObject var notifier: NotificationManager
    @EnvironmentObject var dayManager: DailyFactsManager

    @State private var showingTimePicker = false
    @State private var notifyTime: Date = PreferencesStore.default9AM
    @State private var notifyEnabled: Bool = true

    var body: some View {
        NavigationStack {
            List {

                // ✅ Profile
                Section(header: Text("Profile").foregroundColor(theme.current.textPrimary)) {
                    HStack {
                        Text("Name")
                            .foregroundColor(theme.current.textPrimary)
                        Spacer()
                        TextField("Your name", text: $appPrefs.username)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .foregroundColor(theme.current.textSecondary)
                    }
                    .listRowBackground(theme.current.card)

                    // ✅ NEW: All-time read counter
                    HStack {
                        Text("Facts read (all-time)")
                            .foregroundColor(theme.current.textPrimary)
                        Spacer()
                        Text("\(appPrefs.factsReadTotal)")
                            .foregroundColor(theme.current.textSecondary)
                    }
                    .listRowBackground(theme.current.card)
                }
                .listRowBackground(theme.current.background)

                // MARK: Notifications
                Section(header: Text("Notifications").foregroundColor(theme.current.textPrimary)) {

                    Toggle("Enable", isOn: $notifyEnabled)
                      .onChange(of: notifyEnabled) { newValue in   // ✅ iOS 16-safe
                          appPrefs.notificationsEnabled = newValue
                          Task {
                              if newValue {
                                  _ = await notifier.requestAuthorization()
                                  await scheduleDaily()
                              } else {
                                  notifier.cancelAll()
                              }
                          }
                      }
                        .foregroundColor(theme.current.textPrimary)
                        .listRowBackground(theme.current.card)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("When to be notified")
                                .foregroundColor(theme.current.textPrimary)
                            Text(timeString(from: notifyTime))
                                .font(.subheadline)
                                .foregroundColor(theme.current.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { showingTimePicker = true }
                    .disabled(!notifyEnabled)
                    .listRowBackground(theme.current.card)

                    Group {
                        switch notifier.authorizationStatus {
                        case .authorized, .provisional:
                            Text("Notifications: On").foregroundColor(.green)
                        case .denied:
                            Text("Notifications: Off – Enable in Settings").foregroundColor(.red)
                        default:
                            Text("Notifications: Permission not requested")
                                .foregroundColor(theme.current.textSecondary)
                        }
                    }
                    .listRowBackground(theme.current.card)
                }
                .listRowBackground(theme.current.background)

                // MARK: Appearance
                Section(header: Text("Appearance").foregroundColor(theme.current.textPrimary)) {
                    NavigationLink {
                        StyleSelectionView().environmentObject(theme)
                    } label: {
                        HStack {
                            Text("Style").foregroundColor(theme.current.textPrimary)
                            Spacer()
                            Text(ThemeManager.shared.style.title)
                                .foregroundColor(theme.current.accent)
                        }
                    }
                    .listRowBackground(theme.current.card)

                    Toggle("Night Mode", isOn: Binding(
                        get: { ThemeManager.shared.nightModeOn },
                        set: { ThemeManager.shared.nightModeOn = $0 }
                    ))
                    .foregroundColor(theme.current.textPrimary)
                    .listRowBackground(theme.current.card)
                }
                .listRowBackground(theme.current.background)

                // MARK: Streaks
                Section(header: Text("Streaks").foregroundColor(theme.current.textPrimary)) {
                    row("Current streak", "\(streak.currentStreak) days")
                    row("Best streak", "\(streak.bestStreak) days")
                }
                .listRowBackground(theme.current.background)

                // MARK: Achievements
                Section(header: Text("Achievements").foregroundColor(theme.current.textPrimary)) {
                    ForEach(achievements.achievements) { a in
                        HStack(spacing: 12) {
                            Image(systemName: a.unlocked ? "checkmark.seal.fill" : "seal")
                                .foregroundColor(a.unlocked ? theme.current.accent : theme.current.textSecondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(a.title).foregroundColor(theme.current.textPrimary)
                                Text(a.detail).font(.caption).foregroundColor(theme.current.textSecondary)
                            }
                            Spacer()
                        }
                        .listRowBackground(theme.current.card)
                    }
                }
                .listRowBackground(theme.current.background)

                #if DEBUG
                Section(header: Text("Developer").foregroundColor(theme.current.textPrimary)) {
                    Button("Send test notification in 5 seconds") {
                        Task {
                            _ = await notifier.requestAuthorization()
                            await notifier.scheduleOneOff(in: 5, body: "Your daily history bit awaits.")
                        }
                    }
                    .tint(theme.current.accent)
                    .listRowBackground(theme.current.card)
                }
                .listRowBackground(theme.current.background)
                #endif
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(theme.current.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.headline)
                        .foregroundColor(theme.current.textPrimary)
                }
            }
            .themedNavBar(theme.current)
            .onChange(of: notifyTime) { _ in
                // Apply a new reminder time right away.
                Task {
                    if notifyEnabled { await scheduleDaily() }
                    else { appPrefs.notificationTime = notifyTime }
                }
            }
            .sheet(isPresented: $showingTimePicker) {
                TimeDialView(time: $notifyTime)
                    .environmentObject(theme)
                    .environmentObject(notifier)
            }
            .task {
                // initialize from prefs
                notifyEnabled = appPrefs.notificationsEnabled
                notifyTime = appPrefs.notificationTime
                if notifyEnabled { await scheduleDaily() }

                achievements.checkAll(savedCount: dayManager.saved.count,
                                      streak: streak.currentStreak,
                                      bestStreak: streak.bestStreak)
            }
        }
        .background(theme.current.background.ignoresSafeArea())
        .tint(theme.current.accent)
    }

    // MARK: helpers
    private func scheduleDaily() async {
        appPrefs.notificationTime = notifyTime
        let comps = Calendar.current.dateComponents([.hour, .minute], from: notifyTime)
        await notifier.scheduleDaily(hour: comps.hour ?? 9,
                                     minute: comps.minute ?? 0)
    }

    private func timeString(from date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "h:mm a"
        return f.string(from: date)
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundColor(theme.current.textPrimary)
            Spacer()
            Text(value).foregroundColor(theme.current.textSecondary)
        }
        .listRowBackground(theme.current.card)
    }
}

// Wheel time picker using Date
struct TimeDialView: View {
    @Binding var time: Date
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var notifier: NotificationManager

    private var forceDarkWheel: Bool {
        ThemeManager.shared.style == .modernAcademic || ThemeManager.shared.nightModeOn
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("When do you want to learn?")
                    .font(.headline)
                    .foregroundColor(theme.current.textPrimary)
                    .padding(.top)

                DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxHeight: 180)
                    .environment(\.colorScheme, forceDarkWheel ? .dark : .light)

                let comps = Calendar.current.dateComponents([.hour, .minute], from: time)
                Text(notifier.blurbForTime(hour: comps.hour ?? 0, minute: comps.minute ?? 0))
                    .font(.footnote)
                    .foregroundColor(theme.current.textSecondary)
                    .padding(.top, 6)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Text("Save")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(theme.current.accent)
                        .foregroundColor(.black.opacity(0.85))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
            }
            .padding()
            .background(theme.current.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("When to be notified")
                        .font(.headline)
                        .foregroundColor(theme.current.textPrimary)
                }
            }
            .themedNavBar(theme.current)
        }
        .background(theme.current.background.ignoresSafeArea())
    }
}

// Put this here if you don’t already have it elsewhere
struct StyleSelectionView: View {
    @EnvironmentObject var theme: ThemeManager

    var body: some View {
        List {
            ForEach(ThemeStyle.allCases) { style in
                HStack {
                    Text(style.title)
                        .foregroundColor(theme.current.textPrimary)
                    Spacer()
                    if style == ThemeManager.shared.style {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(theme.current.accent)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { ThemeManager.shared.style = style }
                .listRowBackground(theme.current.card)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(theme.current.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Choose Style")
                    .font(.headline)
                    .foregroundColor(theme.current.textPrimary)
            }
        }
        .themedNavBar(theme.current)
    }
}
