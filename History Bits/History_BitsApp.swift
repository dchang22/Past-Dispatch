//
//  History_BitsApp.swift
//  History Bits
//
//  Created by Diego Chang on 10/16/25.
//

import SwiftUI
import CoreData

@main
struct History_BitsApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
