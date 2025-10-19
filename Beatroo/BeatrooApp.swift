//
//  BeatrooApp.swift
//  Beatroo
//
//  Created on 2025
//

import SwiftUI
import FirebaseCore

@main
struct BeatrooApp: App {
    
    // Initialize Firebase
    init() {
        FirebaseApp.configure()
        
        // Configure all managers
        setupManagers()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark) // Default to dark mode
        }
    }
    
    private func setupManagers() {
        // Authentication
        AuthenticationManager.shared.configure()
        
        // Subscription management
        SubscriptionManager.shared.configure()
        
        // Ad management
        AdManager.shared.configure()
        
        // Push notifications
        NotificationManager.shared.configure()
        
        // Background tasks
        BackgroundSyncManager.shared.configure()
        
        print("✅ Beatroo initialized successfully")
    }
}

