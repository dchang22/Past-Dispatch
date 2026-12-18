import SwiftUI

/// The promotion map: every rank, how many facts it takes, and where the reader stands.
struct RanksView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var prefs: PreferencesStore

    private var progress: RankProgress {
        RankProgress(userName: prefs.username, totalReads: prefs.factsReadTotal)
    }

    var body: some View {
        List {
            // Where the reader is now
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text(progress.fullTitle)
                        .font(.system(.title3, design: .serif).weight(.semibold))
                        .foregroundColor(theme.current.textPrimary)

                    if let next = progress.nextRank {
                        let p = progress.progressToNext
                        ProgressView(value: Double(p.done), total: Double(p.needed))
                            .tint(theme.current.accent)
                        Text("\(p.needed - p.done) more briefs to \(next.title)")
                            .font(.subheadline)
                            .foregroundColor(theme.current.textSecondary)
                    } else {
                        Text("You've reached the highest rank.")
                            .font(.subheadline)
                            .foregroundColor(theme.current.textSecondary)
                    }

                    Text("\(prefs.factsReadTotal) briefs read in total")
                        .font(.caption)
                        .foregroundColor(theme.current.textSecondary)
                }
                .padding(.vertical, 6)
                .listRowBackground(theme.current.card)
            } footer: {
                Text("You move up one rank for every \(RankProgress.readsPerRank) briefs you read. Stars show how far you are through your current rank.")
                    .foregroundColor(theme.current.textSecondary)
            }

            // The full ladder
            Section {
                ForEach(Array(rankLadder.enumerated()), id: \.offset) { index, rank in
                    rankRow(index: index, rank: rank)
                        .listRowBackground(theme.current.card)
                }
            } header: {
                Text("All ranks")
                    .foregroundColor(theme.current.textSecondary)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(ThemedBackground())
        .navigationTitle("Ranks")
        .navigationBarTitleDisplayMode(.inline)
        .themedNavBar(theme.current)
    }

    @ViewBuilder
    private func rankRow(index: Int, rank: Rank) -> some View {
        let current = progress.rankIndex
        let reached = index <= current
        let isCurrent = index == current

        HStack(spacing: 12) {
            Image(systemName: isCurrent ? "star.circle.fill" : (reached ? "checkmark.circle.fill" : "lock.circle"))
                .font(.title3)
                .foregroundColor(reached ? theme.current.accent : theme.current.textSecondary.opacity(0.6))

            VStack(alignment: .leading, spacing: 2) {
                Text(rank.title)
                    .font(.body.weight(isCurrent ? .semibold : .regular))
                    .foregroundColor(reached ? theme.current.textPrimary : theme.current.textSecondary)
                Text(example(for: rank))
                    .font(.caption)
                    .foregroundColor(theme.current.textSecondary)
            }

            Spacer()

            Text(index == 0 ? "Start" : "\(RankProgress.readsRequired(forRankAt: index)) briefs")
                .font(.caption.monospacedDigit())
                .foregroundColor(isCurrent ? theme.current.accent : theme.current.textSecondary)
        }
        .padding(.vertical, 2)
    }

    /// How the title reads with the reader's name, e.g. "Captain Diego" or "Diego the Herodotean".
    private func example(for rank: Rank) -> String {
        let trimmed = prefs.username.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "You" : trimmed
        switch rank.style {
        case .prefix: return "\(rank.title) \(name)"
        case .suffix: return "\(name) the \(rank.title)"
        }
    }
}
