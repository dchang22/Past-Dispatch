//
//  FactRow 2.swift
//  History Bits
//
//  Created by Diego Chang on 10/16/25.
//


import SwiftUI

struct FactRow: View {
    @EnvironmentObject var dayManager: DailyFactsManager
    let fact: Fact
    let action: () -> Void

    private var category: String { (fact.tags?.first) ?? "General" }
    private var opened: Bool { dayManager.unlocked.contains(fact.id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(category)
                    .font(.caption).bold()
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                Spacer()
                if opened {
                    Label("Opened", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                }
            }
            Text(fact.title)
                .font(.headline)
                .onTapGesture { action() }

            HStack {
                Button(action: action) {
                    Label(opened ? "Read again" : "Read more", systemImage: "book")
                }
                .disabled(!opened && dayManager.readsRemaining == 0)

                Spacer()

                Button(action: { dayManager.toggleSaved(fact) }) {
                    Label(dayManager.saved.contains(fact.id) ? "Saved" : "Save",
                          systemImage: dayManager.saved.contains(fact.id) ? "bookmark.fill" : "bookmark")
                }
                .buttonStyle(.borderless)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
}
