//
//  ProfileView.swift
//  Beatroo
//
//  User profile view
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var userManager = UserManager.shared
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var showSettings = false
    @State private var showDailyReview = false
    @State private var showWrappedCards = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                if let user = userManager.currentUser {
                    VStack(spacing: 24) {
                        // Profile header
                        VStack(spacing: 12) {
                            Circle()
                                .fill(Color.purple.opacity(0.3))
                                .frame(width: 100, height: 100)
                                .overlay(
                                    Text(String(user.username.prefix(1)).uppercased())
                                        .font(.largeTitle)
                                        .bold()
                                        .foregroundColor(.white)
                                )
                            
                            Text(user.displayName)
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            
                            Text("@\(user.username)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            // Level & XP
                            HStack(spacing: 20) {
                                VStack {
                                    Text("Level \(user.level)")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text(user.levelTitle)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                
                                Divider()
                                    .frame(height: 30)
                                
                                VStack {
                                    Text("\(user.xp) XP")
                                        .font(.headline)
                                        .foregroundColor(.yellow)
                                    Text("Experience")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        // Stats
                        VStack(spacing: 16) {
                            StatRow(label: "Listening Time", value: user.listeningTimeFormatted)
                            StatRow(label: "Current Streak", value: "\(user.currentStreak) days 🔥")
                            StatRow(label: "Songs Rated", value: "\(user.totalRatings)")
                            StatRow(label: "Followers", value: "\(user.followerCount)")
                            StatRow(label: "Following", value: "\(user.followingCount)")
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        
                        // Actions
                        VStack(spacing: 12) {
                            Button(action: { showDailyReview = true }) {
                                HStack {
                                    Image(systemName: "star.fill")
                                    Text("Rate Today's Songs")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            
                            Button(action: { showWrappedCards = true }) {
                                HStack {
                                    Image(systemName: "square.and.arrow.up.fill")
                                    Text("Share Wrapped")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.3))
                                .foregroundColor(.blue)
                                .cornerRadius(12)
                            }
                            
                            if !user.isPro {
                                Button(action: {}) {
                                    HStack {
                                        Image(systemName: "crown.fill")
                                        Text("Upgrade to Pro")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.yellow.opacity(0.2))
                                    .foregroundColor(.yellow)
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.purple)
                    }
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showDailyReview) {
            DailyReviewView()
        }
        .sheet(isPresented: $showWrappedCards) {
            if let stats = try? await FirestoreManager.shared.fetchUserStats(
                userID: userManager.currentUser?.id ?? "",
                period: .thisMonth
            ) {
                WrappedCardView(stats: stats)
            }
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .bold()
                .foregroundColor(.white)
        }
    }
}

#Preview {
    ProfileView()
        .preferredColorScheme(.dark)
}


