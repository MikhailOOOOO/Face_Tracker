//
//  FaceTrackerApp.swift
//  FaceTracker
//
//  Created by Миша Ожегов on 05.06.2026.
//

import SwiftUI
import CoreData

@main
struct FaceTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
