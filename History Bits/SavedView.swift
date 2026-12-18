import SwiftUI

/// The reader's clippings: stories they saved, in the same newspaper layout.
struct SavedView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var dayManager: DailyFactsManager

    var body: some View {
        NavigationStack {
            ZStack {
                ThemedBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // Section header
                        VStack(alignment: .leading, spacing: 8) {
                            Kicker(text: Brand.name)
                            Text("Saved Clippings")
                                .font(.system(size: 32, weight: .bold, design: .serif))
                                .foregroundColor(theme.current.textPrimary)
                            DoubleRule()
                        }
                        .padding(.top, 8)

                        if dayManager.savedFacts.isEmpty {
                            VStack(spacing: 10) {
                                Text("Nothing clipped yet.")
                                    .font(.system(.title3, design: .serif).italic())
                                    .foregroundColor(theme.current.textPrimary)
                                Text("Tap Save on any brief to keep it here.")
                                    .font(Typo.meta)
                                    .foregroundColor(theme.current.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                        } else {
                            ForEach(dayManager.savedFacts) { fact in
                                NavigationLink {
                                    FactDetailView(fact: fact)
                                } label: {
                                    ArticleRow(fact: fact)
                                }
                                .buttonStyle(.plain)

                                Rule(opacity: 0.35)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
