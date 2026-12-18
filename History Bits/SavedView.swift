//
//  SavedView 2.swift
//  History Bits
//
//  Created by Diego Chang on 10/16/25.
//


import SwiftUI

struct SavedView: View {
    @EnvironmentObject var factStore: FactStore
    @EnvironmentObject var dayManager: DailyFactsManager
    @State private var selected: Fact? = nil

    private var savedFacts: [Fact] {
        factStore.facts.filter { dayManager.saved.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            if savedFacts.isEmpty {
                ContentUnavailableView(
                    "No saved facts",
                    systemImage: "bookmark.slash",
                    description: Text("Tap ‘Save’ on any fact to keep it here.")
                )
            } else {
                List(savedFacts) { fact in
                    FactRow(fact: fact) {
                        if dayManager.open(fact) { selected = fact }
                    }
                }
                .navigationTitle("Saved")
                .sheet(item: $selected) { fact in
                    FactDetailView(fact: fact)
                }
            }
        }
    }
}
