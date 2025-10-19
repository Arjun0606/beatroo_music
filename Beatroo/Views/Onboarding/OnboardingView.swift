//
//  OnboardingView.swift
//  Beatroo
//
//  Onboarding flow for new users
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @StateObject private var spotifyManager = SpotifyManager.shared
    @StateObject private var appleMusicManager = AppleMusicManager.shared
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                // Page 1: Welcome
                WelcomeOnboardingPage()
                    .tag(0)
                
                // Page 2: Connect Spotify
                ConnectSpotifyPage()
                    .tag(1)
                
                // Page 3: Connect Apple Music
                ConnectAppleMusicPage()
                    .tag(2)
                
                // Page 4: Enable Notifications
                NotificationsPage()
                    .tag(3)
                
                // Page 5: Complete
                CompletePage()
                    .tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
    }
}

// MARK: - Onboarding Pages

struct WelcomeOnboardingPage: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "music.note")
                .font(.system(size: 100))
                .foregroundColor(.purple)
            
            Text("Welcome to Beatroo!")
                .font(.largeTitle)
                .bold()
                .foregroundColor(.white)
            
            Text("The social network for music lovers")
                .font(.title3)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            VStack(spacing: 16) {
                FeatureBullet(icon: "waveform", text: "Automatically track your listening")
                FeatureBullet(icon: "person.2.fill", text: "See what friends are playing")
                FeatureBullet(icon: "star.fill", text: "Rate songs and earn XP")
                FeatureBullet(icon: "chart.bar.fill", text: "Beautiful music stats")
            }
            .padding()
            
            Spacer()
            
            Text("Swipe to continue →")
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.bottom, 40)
        }
        .padding()
    }
}

struct ConnectSpotifyPage: View {
    @StateObject private var spotifyManager = SpotifyManager.shared
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "music.note.list")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("Connect Spotify")
                .font(.largeTitle)
                .bold()
                .foregroundColor(.white)
            
            Text("Automatically sync your Spotify listening history")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Button(action: {
                spotifyManager.authorize()
            }) {
                HStack {
                    Image(systemName: spotifyManager.isConnected ? "checkmark.circle.fill" : "music.note")
                    Text(spotifyManager.isConnected ? "Connected!" : "Connect Spotify")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(spotifyManager.isConnected ? Color.green : Color.green.opacity(0.8))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding(.horizontal)
            .disabled(spotifyManager.isConnected)
            
            Button(action: {}) {
                Text("Skip for now")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
    }
}

struct ConnectAppleMusicPage: View {
    @StateObject private var appleMusicManager = AppleMusicManager.shared
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "applelogo")
                .font(.system(size: 80))
                .foregroundColor(.pink)
            
            Text("Connect Apple Music")
                .font(.largeTitle)
                .bold()
                .foregroundColor(.white)
            
            Text("Automatically sync your Apple Music listening history")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Button(action: {
                Task {
                    await appleMusicManager.requestAuthorization()
                }
            }) {
                HStack {
                    Image(systemName: appleMusicManager.isConnected ? "checkmark.circle.fill" : "music.note")
                    Text(appleMusicManager.isConnected ? "Connected!" : "Connect Apple Music")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(appleMusicManager.isConnected ? Color.green : Color.pink.opacity(0.8))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding(.horizontal)
            .disabled(appleMusicManager.isConnected)
            
            Button(action: {}) {
                Text("Skip for now")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
    }
}

struct NotificationsPage: View {
    @StateObject private var notificationManager = NotificationManager.shared
    @State private var isRequesting = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 80))
                .foregroundColor(.yellow)
            
            Text("Enable Notifications")
                .font(.largeTitle)
                .bold()
                .foregroundColor(.white)
            
            Text("Get notified about achievements, reactions, and your daily music review")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Button(action: {
                isRequesting = true
                Task {
                    await notificationManager.requestPermission()
                    isRequesting = false
                }
            }) {
                HStack {
                    Image(systemName: notificationManager.hasPermission ? "checkmark.circle.fill" : "bell.fill")
                    Text(notificationManager.hasPermission ? "Enabled!" : "Enable Notifications")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(notificationManager.hasPermission ? Color.green : Color.yellow.opacity(0.8))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding(.horizontal)
            .disabled(notificationManager.hasPermission || isRequesting)
            
            Button(action: {}) {
                Text("Skip for now")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
    }
}

struct CompletePage: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.green)
            
            Text("You're All Set!")
                .font(.largeTitle)
                .bold()
                .foregroundColor(.white)
            
            Text("Start exploring and connecting with music lovers")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Button(action: {
                Task {
                    try? await UserManager.shared.completeOnboarding()
                }
            }) {
                Text("Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
}

struct FeatureBullet: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.purple)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
                .foregroundColor(.white)
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
}

