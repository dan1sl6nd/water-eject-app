//
//  Water_EjectApp.swift
//  Water Eject
//
//  Created by Daniil Mukashev on 2025-11-29.
//

import SwiftUI
import CoreData

@main
struct Water_EjectApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
