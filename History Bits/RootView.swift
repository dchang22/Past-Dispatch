//
//  RootView 2.swift
//  History Bits
//
//  Created by Diego Chang on 10/16/25.
//


import SwiftUI

struct RootView: View {
    @EnvironmentObject var dayManager: DailyFactsManager

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max.fill") }
            SavedView()
                .tabItem { Label("Saved", systemImage: "bookmark.fill") }
        }
        .onAppear { dayManager.refreshForTodayIfNeeded() }
    }
}
