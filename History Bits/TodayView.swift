//
//  TodayView 2.swift
//  History Bits
//
//  Created by Diego Chang on 10/16/25.
//


import SwiftUI

struct TodayView: View {
    @EnvironmentObject var dayManager: DailyFactsManager
    @State private var selected: Fact? = nil

    var body: some View {
        NavigationStack {
            List {
                Section(header: header) {
                    ForEach(dayManager.todayFacts) { fact in
                        FactRow(fact: fact) {
                            if dayManager.open(fact) { selected = fact }
                        }
                    }
                }
            }
            .navigationTitle("Today’s \(dayManager.todayFacts.count)")
            .sheet(item: $selected) { fact in
                FactDetailView(fact: fact)
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Tap a fact to read the paragraph.")
            Spacer()
            Label("\(dayManager.readsRemaining) left", systemImage: "bolt.fill")
                .labelStyle(.titleAndIcon)
                .font(.callout)
                .foregroundStyle(dayManager.readsRemaining > 0 ? .green : .red)
        }
    }
}
