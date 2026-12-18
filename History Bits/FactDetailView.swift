//
//  FactDetailView 2.swift
//  History Bits
//
//  Created by Diego Chang on 10/16/25.
//


import SwiftUI

struct FactDetailView: View, Identifiable {
    let id = UUID()
    let fact: Fact
    @Environment(\.dismiss) private var dismiss

    private var shareText: String {
        var s = "\(fact.title)\n\n\(fact.body)"
        if let url = fact.sourceURL { s += "\n\n\(url.absoluteString)" }
        return s
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(fact.title).font(.title2).bold()
                    Text(fact.body).font(.body)
                    if let url = fact.sourceURL {
                        Link(destination: url) { Label("Source", systemImage: "arrow.up.right.square") }
                    }
                }
                .padding()
            }
            .navigationTitle("Fun Fact")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    ShareLink(item: shareText) { Label("Share", systemImage: "square.and.arrow.up") }
                }
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
