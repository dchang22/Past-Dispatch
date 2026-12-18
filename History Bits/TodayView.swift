import SwiftUI

/// Today's edition, laid out like the front page of a newspaper.
struct TodayView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var factStore: FactStore
    @EnvironmentObject var dayManager: DailyFactsManager
    @EnvironmentObject var streak: StreakStore
    @EnvironmentObject var prefs: PreferencesStore
    @EnvironmentObject var achievements: AchievementStore

    @State private var isLoading = false

    // Promotion screen
    @State private var showPromotion = false
    @State private var promoFull = ""
    @State private var promoTitleOnly = ""

    /// The day this reader received their first edition; editions are numbered from it.
    @AppStorage("pd.firstEditionDate") private var firstEditionDate: Double = 0

    private var rankProgress: RankProgress {
        RankProgress(userName: prefs.username, totalReads: prefs.factsReadTotal)
    }

    private var editionNumber: Int {
        guard firstEditionDate > 0 else { return 1 }
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date(timeIntervalSince1970: firstEditionDate))
        let days = cal.dateComponents([.day], from: start, to: cal.startOfDay(for: Date())).day ?? 0
        return max(1, days + 1)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ThemedBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        masthead

                        if isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 60)
                        } else {
                            ForEach(Array(dayManager.todayFacts.enumerated()), id: \.element.id) { index, fact in
                                NavigationLink {
                                    FactDetailView(fact: fact)
                                } label: {
                                    ArticleRow(fact: fact,
                                               isLead: index == 0,
                                               isRead: dayManager.hasRead(fact))
                                }
                                .buttonStyle(.plain)

                                Rule(opacity: index == 0 ? 1 : 0.35)
                            }

                            endOfEdition
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            // Show a promotion earned while reading once the reader is back on this page
            // (this fires again when returning from a story, so it never interrupts reading).
            .onAppear(perform: showPendingPromotionIfNeeded)
            .toolbar(.hidden, for: .navigationBar)
        }
        // Full-screen promotion (covers the tab bar)
        .fullScreenCover(isPresented: $showPromotion) {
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
            .environmentObject(theme)
        }
        .task {
            if firstEditionDate == 0 { firstEditionDate = Date().timeIntervalSince1970 }
            guard dayManager.todayFacts.isEmpty else { return }
            isLoading = true
            await factStore.loadFacts()
            await dayManager.initializeIfNeeded(with: factStore.facts)
            isLoading = false
        }
    }

    // MARK: - Masthead

    private var masthead: some View {
        VStack(spacing: 10) {
            HStack {
                Text(EditionDate.long())
                Spacer()
                Text("DISPATCH NO. \(editionNumber)")
            }
            .font(Typo.meta)
            .tracking(0.8)
            .foregroundColor(theme.current.textSecondary)

            Rule()

            Text(Brand.name)
                .font(Typo.masthead)
                .foregroundColor(theme.current.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .padding(.vertical, 2)

            DoubleRule()

            // Reader line: rank, streak, progress through today's edition
            HStack(spacing: 6) {
                Text(rankProgress.fullTitle)
                    .foregroundColor(theme.current.textPrimary)
                Text("·")
                Text(streakLabel)
                Spacer()
                Text("\(dayManager.readTodayCount) of \(dayManager.dailyTotal) briefs read")
            }
            .font(Typo.meta)
            .foregroundColor(theme.current.textSecondary)
            .lineLimit(1)
            .minimumScaleFactor(0.8)

            Rule(opacity: 0.35)
        }
        .padding(.top, 8)
    }

    // MARK: - Footer

    private var endOfEdition: some View {
        VStack(spacing: 10) {
            Text("✦")
                .foregroundColor(theme.current.accent)
            Text(dayManager.hasReadAllToday
                 ? "You’ve read today’s Dispatch."
                 : "End of today’s Dispatch")
                .font(.system(.body, design: .serif).italic())
                .foregroundColor(theme.current.textPrimary)
            Text("The next Dispatch arrives tomorrow morning.")
                .font(Typo.meta)
                .foregroundColor(theme.current.textSecondary)

            #if DEBUG
            Button("Test Promotion") {
                promoFull = rankProgress.fullTitle
                promoTitleOnly = rankProgress.titleOnly
                showPromotion = true
            }
            .font(Typo.meta)
            .padding(.top, 12)
            #endif
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 28)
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
