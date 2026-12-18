import SwiftUI

struct FactDetailView: View {
    let fact: Fact
    @EnvironmentObject var dayManager: DailyFactsManager
    @EnvironmentObject var prefs: PreferencesStore
    @EnvironmentObject var achievements: AchievementStore
    @EnvironmentObject var streak: StreakStore
    @EnvironmentObject var theme: ThemeManager

    var body: some View {
        ZStack {
            // Full-screen background (fixes side white bars)
            theme.current.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    Text(fact.title)
                        .font(.title)
                        .bold()
                        .foregroundColor(theme.current.textPrimary)

                    Text(fact.body)
                        .font(.body)
                        .foregroundColor(theme.current.textPrimary)

                    // Source link (only real http/https)
                    if let url = fact.sourceURL,
                       let scheme = url.scheme?.lowercased(),
                       scheme == "http" || scheme == "https" {

                        Link(destination: url) {
                            HStack(spacing: 10) {
                                Image(systemName: "link")
                                Text("Source")
                                    .font(.subheadline)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(theme.current.textSecondary)
                            }
                            .foregroundColor(theme.current.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(theme.current.card)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .tint(theme.current.accent)
                    }

                    HStack(spacing: 12) {
                        Button {
                            dayManager.toggleSaved(fact)
                            achievements.checkAll(
                                savedCount: dayManager.saved.count,
                                streak: nil,
                                bestStreak: nil
                            )
                        } label: {
                            Label(
                                dayManager.isSaved(fact) ? "Saved" : "Save",
                                systemImage: dayManager.isSaved(fact) ? "bookmark.fill" : "bookmark"
                            )
                        }

                        ShareLink(items: [shareText]) {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                        .simultaneousGesture(
                            TapGesture().onEnded {
                                achievements.markSharedOnce()
                            }
                        )
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
        }
        // Single source of truth for reads, streaks and promotions
        .onAppear {
            if dayManager.markRead(fact, prefs: prefs) {
                streak.recordRead()
                achievements.checkAll(savedCount: dayManager.saved.count,
                                      streak: streak.currentStreak,
                                      bestStreak: streak.bestStreak)
            }
        }
        .toolbarBackground(theme.current.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .navigationTitle("Fact")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var shareText: String {
        "History Bits — \(fact.title)\n\(fact.body)"
    }
}
