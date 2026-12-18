import SwiftUI

/// A single story, laid out like a printed article.
struct FactDetailView: View {
    let fact: Fact
    @EnvironmentObject var dayManager: DailyFactsManager
    @EnvironmentObject var prefs: PreferencesStore
    @EnvironmentObject var achievements: AchievementStore
    @EnvironmentObject var streak: StreakStore
    @EnvironmentObject var theme: ThemeManager

    private var section: String { fact.tags?.first ?? "History" }

    var body: some View {
        ZStack {
            ThemedBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Kicker(text: (fact.tags ?? [section]).joined(separator: "  ·  "))

                    Text(fact.title)
                        .font(Typo.articleHead)
                        .foregroundColor(theme.current.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

                    // Byline
                    VStack(alignment: .leading, spacing: 8) {
                        Rule()
                        HStack {
                            Text(Brand.name.uppercased())
                                .font(Typo.kicker)
                                .tracking(1.6)
                            Spacer()
                            Text(EditionDate.long())
                                .font(Typo.meta)
                        }
                        .foregroundColor(theme.current.textSecondary)
                        Rule(opacity: 0.35)
                    }

                    Text(fact.body)
                        .font(Typo.body)
                        .lineSpacing(6)
                        .foregroundColor(theme.current.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)

                    // Source link (only real http/https)
                    if let url = fact.sourceURL,
                       let scheme = url.scheme?.lowercased(),
                       scheme == "http" || scheme == "https" {
                        Link(destination: url) {
                            Text("Source  ↗")
                                .font(Typo.meta.weight(.semibold))
                                .underline()
                                .foregroundColor(theme.current.accent)
                        }
                    }

                    Text("✦")
                        .foregroundColor(theme.current.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)

                    // Actions, set as a simple ruled line rather than big buttons
                    VStack(spacing: 0) {
                        Rule(opacity: 0.35)
                        HStack(spacing: 28) {
                            Button {
                                dayManager.toggleSaved(fact)
                                achievements.checkAll(
                                    savedCount: dayManager.saved.count,
                                    streak: nil,
                                    bestStreak: nil
                                )
                            } label: {
                                Label(dayManager.isSaved(fact) ? "Saved" : "Save",
                                      systemImage: dayManager.isSaved(fact) ? "bookmark.fill" : "bookmark")
                            }

                            ShareLink(items: [shareText]) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            .simultaneousGesture(
                                TapGesture().onEnded { achievements.markSharedOnce() }
                            )

                            Spacer()
                        }
                        .font(.system(.subheadline, design: .serif).weight(.semibold))
                        .foregroundColor(theme.current.accent)
                        .padding(.vertical, 14)
                        Rule(opacity: 0.35)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 40)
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
        .toolbar(.visible, for: .navigationBar)
        .themedNavBar(theme.current)
        .navigationTitle(section)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var shareText: String {
        "From \(Brand.name): \(fact.title)\n\n\(fact.body)"
    }
}
