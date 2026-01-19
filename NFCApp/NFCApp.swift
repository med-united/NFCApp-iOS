//
//  NFCApp_iOSApp.swift
//  NFCApp
//
//  Created by Beatriz Correia on 18/04/2024.
//

import SwiftUI
import SwiftData
import DataModels

@main
struct NFCAppApp: App {
    
    init() {
            UIView.appearance().tintColor = AppColors.baderITBlueUIColor
        }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            StartView()
        }
        .modelContainer(sharedModelContainer)
    }
}
