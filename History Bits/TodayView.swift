import SwiftUI

struct TodayView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var factStore: FactStore
    @EnvironmentObject var dayManager: DailyFactsManager
    @EnvironmentObject var streak: StreakStore
    @EnvironmentObject var prefs: PreferencesStore
    @EnvironmentObject var achievements: AchievementStore

    @State private var isLoading = false

    // Promotion overlay
    @State private var showPromotion = false
    @State private var promoFull = ""
    @State private var promoTitleOnly = ""

    private var rankProgress: RankProgress {
        RankProgress(userName: prefs.username, totalReads: prefs.factsReadTotal)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ThemedBackground()

                VStack(spacing: 16) {

                    // Header card
                    VStack(spacing: 8) {
                        HStack(spacing: 12) {
                            Text("🔥").font(.title2)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(streakLabel)
                                    .font(.headline)
                                    .foregroundColor(theme.current.textPrimary)
                                Text("Best \(streak.bestStreak)")
                                    .font(.caption)
                                    .foregroundColor(theme.current.textSecondary)
                            }

                            Spacer()

                            Text(rankProgress.fullTitle)
                                .font(.headline)
                                .foregroundColor(theme.current.textPrimary)
                                .multilineTextAlignment(.trailing)
                        }

                        if dayManager.hasReadAllToday {
                            Text("You’ve read all of today’s bits.")
                                .font(.caption)
                                .foregroundColor(theme.current.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding()
                    .background(theme.current.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(radius: 6)

                    // Daily list
                    if isLoading {
                        ProgressView("Loading facts…")
                    } else {
                        List {
                            Section {
                                ForEach(dayManager.todayFacts) { fact in
                                    let wasRead = dayManager.hasRead(fact)

                                    NavigationLink {
                                        FactDetailView(fact: fact)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(fact.title)
                                                .font(.headline)
                                                .foregroundColor(
                                                    wasRead ? theme.current.textSecondary : theme.current.textPrimary
                                                )

                                            Text(fact.body)
                                                .font(.subheadline)
                                                .lineLimit(3)
                                                .foregroundColor(theme.current.textSecondary.opacity(wasRead ? 0.6 : 1))
                                        }
                                        .padding(.vertical, 6)
                                    }
                                    .listRowBackground(theme.current.card)
                                }
                            } header: {
                                HStack {
                                    Text("Today’s Bits")
                                        .foregroundColor(theme.current.textPrimary)
                                    Spacer()
                                    Text("Read \(dayManager.readTodayCount)/\(dayManager.dailyTotal)")
                                        .font(.caption)
                                        .foregroundColor(theme.current.textSecondary)
                                }
                                .textCase(nil)
                            }
                        }
                        .listStyle(.insetGrouped)
                        .scrollContentBackground(.hidden)
                    }

                    Spacer()
                }
                .padding()

                // Promotion overlay
                if showPromotion {
                    PromotionBannerView(
                        fullTitle: promoFull,
                        newRankTitleOnly: promoTitleOnly
                    ) {
                        showPromotion = false
                        // The reader has seen this promotion; don't show it again.
                        if !prefs.pendingRankTitle.isEmpty {
                            prefs.lastRankTitle = prefs.pendingRankTitle
                        }
                        prefs.pendingRankTitle = ""
                        prefs.pendingRankFull = ""
                    }
                    .zIndex(999)
                }
            }
            .navigationTitle("History Bits")
            #if DEBUG
            .toolbar {
                Button("Test Promotion") {
                    promoFull = rankProgress.fullTitle
                    promoTitleOnly = rankProgress.titleOnly
                    showPromotion = true
                }
            }
            #endif
        }
        // Show a promotion earned while reading, once the reader is back on this screen.
        .onAppear(perform: showPendingPromotionIfNeeded)
        .onChange(of: prefs.pendingRankTitle) { _ in showPendingPromotionIfNeeded() }
        .task {
            guard dayManager.todayFacts.isEmpty else { return }
            isLoading = true
            await factStore.loadFacts()
            await dayManager.initializeIfNeeded(with: factStore.facts)
            isLoading = false
        }
    }

    private var streakLabel: String {
        let days = streak.currentStreak
        return days == 1 ? "1-day streak" : "\(days)-day streak"
    }

    private func showPendingPromotionIfNeeded() {
        guard !showPromotion, !prefs.pendingRankTitle.isEmpty else { return }
        promoFull = prefs.pendingRankFull
        promoTitleOnly = prefs.pendingRankTitle
        showPromotion = true
    }
}
