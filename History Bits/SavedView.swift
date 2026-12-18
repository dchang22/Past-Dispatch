import SwiftUI

struct SavedView: View {
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var dayManager: DailyFactsManager

    var body: some View {
        NavigationStack {
            ZStack {
                // BACKGROUND LAYERS
                theme.current.background.ignoresSafeArea()
                if theme.nightModeOn {
                    StarryBackground()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }

                // CONTENT
                if dayManager.savedFacts.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "bookmark").font(.largeTitle)
                        Text("No saved facts yet")
                            .foregroundColor(theme.current.textSecondary)
                    }
                } else {
                    List {
                        Section {
                            ForEach(dayManager.savedFacts) { fact in
                                NavigationLink {
                                    FactDetailView(fact: fact)
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(fact.title)
                                            .font(.headline)
                                            .foregroundColor(theme.current.textPrimary)
                                        Text(fact.body)
                                            .font(.subheadline)
                                            .foregroundColor(theme.current.textSecondary)
                                            .lineLimit(2)
                                    }
                                    .padding(.vertical, 6)
                                }
                                .listRowBackground(theme.current.card)
                            }
                        } header: {
                            Text("Saved")
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .background(theme.current.background)
                }
            }
            .navigationTitle("Saved")
        }
    }
}
