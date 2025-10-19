//
//  RootView.swift
//  Beatroo
//
//  Root view that handles authentication state
//

import SwiftUI

struct RootView: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @StateObject private var userManager = UserManager.shared
    
    var body: some View {
        Group {
            if authManager.isLoading {
                LoadingView()
            } else if authManager.isAuthenticated {
                if userManager.hasCompletedOnboarding {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            } else {
                WelcomeView()
            }
        }
    }
}

struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // App logo placeholder
                Image(systemName: "music.note")
                    .font(.system(size: 80))
                    .foregroundColor(.purple)
                
                Text("Beatroo")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
            }
        }
    }
}

#Preview {
    RootView()
}

