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

    // MARK: - Rank system
    enum RankStyle { case prefix, suffix }
    struct Rank { let title: String; let style: RankStyle }

    private let rankLadder: [Rank] = [
        Rank(title: "Cadet", style: .prefix),
        Rank(title: "Private", style: .prefix),
        Rank(title: "Corporal", style: .prefix),
        Rank(title: "Lieutenant", style: .prefix),
        Rank(title: "Captain", style: .prefix),

        Rank(title: "Archivist", style: .suffix),
        Rank(title: "Chronicler", style: .suffix),
        Rank(title: "Antiquarian", style: .suffix),
        Rank(title: "Curator", style: .suffix),
        Rank(title: "Annalist", style: .suffix),
        Rank(title: "Tacitean", style: .suffix),
        Rank(title: "Plinian", style: .suffix),
        Rank(title: "Strategist", style: .suffix),
        Rank(title: "Historian", style: .suffix),
        Rank(title: "Custodian", style: .suffix),
        Rank(title: "Gibbonian", style: .suffix),
        Rank(title: "Scholar", style: .suffix),
        Rank(title: "Herodotean", style: .suffix),
        Rank(title: "Keeper", style: .suffix),
        Rank(title: "Buff", style: .suffix)
    ]

    // ✅ SINGLE source of truth for rank math
    private var rankProgress: RankProgress {
        RankProgress(
            userName: prefs.username.isEmpty ? "You" : prefs.username,
            totalReads: prefs.factsReadTotal,
            ladder: rankLadder
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.current.background.ignoresSafeArea()

                if theme.nightModeOn {
                    StarryBackground().allowsHitTesting(false)
                }

                VStack(spacing: 16) {

                    // Header card
                    VStack(spacing: 8) {
                        HStack(spacing: 12) {
                            Text("🔥").font(.title2)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Day \(max(1, streak.streakCount))")
                                    .font(.headline)
                                Text("Best \(streak.bestStreak)")
                                    .font(.caption)
                                    .foregroundColor(theme.current.textSecondary)
                            }

                            Spacer()

                            Text(rankProgress.fullTitle)
                                .font(.headline)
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
                    }
                    .zIndex(999)
                }
            }
            .navigationTitle("History Bits")
            .toolbar {
                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gearshape")
                }

                #if DEBUG
                Button("Test Promotion") {
                    promoFull = rankProgress.fullTitle
                    promoTitleOnly = rankProgress.titleOnly
                    showPromotion = true
                }
                #endif
            }
        }
        .task {
            guard dayManager.todayFacts.isEmpty else { return }
            isLoading = true
            await factStore.loadFacts()
            await dayManager.initializeIfNeeded(with: factStore.facts)
            isLoading = false
        }
    }
}

// MARK: - Rank helper (compiler-safe)
struct RankProgress {
    let userName: String
    let fullTitle: String
    let titleOnly: String

    init(userName: String, totalReads: Int, ladder: [TodayView.Rank]) {
        let safeReads = max(0, totalReads)
        let rankIndex = min(safeReads / 10, ladder.count - 1)
        let stars = min(3, max(1, (safeReads % 10) / 3 + 1))

        let rank = ladder[rankIndex]
        let starString = String(repeating: "★", count: stars)

        switch rank.style {
        case .prefix:
            self.fullTitle = "\(rank.title) \(userName) \(starString)"
        case .suffix:
            self.fullTitle = "\(userName) the \(rank.title) \(starString)"
        }

        self.titleOnly = rank.title
        self.userName = userName
    }
}
