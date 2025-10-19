//
//  EnhancedProfileView.swift
//  Beatroo
//
//  Enhanced profile with recent activity and better UX
//

import SwiftUI

struct EnhancedProfileView: View {
    @StateObject private var userManager = UserManager.shared
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var showSettings = false
    @State private var showDailyReview = false
    @State private var showWrappedCards = false
    @State private var recentRatings: [Rating] = []
    @State private var unlockedAchievements: [Achievement] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                if let user = userManager.currentUser {
                    VStack(spacing: 24) {
                        // Profile header with gradient
                        profileHeader(user: user)
                        
                        // Quick actions (Daily Review, Share Wrapped)
                        quickActions
                        
                        // Stats overview with better visuals
                        statsOverview(user: user)
                        
                        // Recent activity preview
                        if !recentRatings.isEmpty {
                            recentActivity
                        }
                        
                        // Recent achievements
                        if !unlockedAchievements.isEmpty {
                            recentAchievements
                        }
                        
                        // Pro upgrade (if not Pro)
                        if !user.isPro {
                            proUpgradeCard
                        }
                        
                        // Sign out button
                        signOutButton
                    }
                    .padding()
                }
            }
            .background(
                LinearGradient(
                    colors: [Color.black, Color(red: 0.1, green: 0.05, blue: 0.15)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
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
            // Wrapped cards sheet
        }
        .task {
            await loadRecentActivity()
        }
    }
    
    // MARK: - Profile Header
    private func profileHeader(user: User) -> some View {
        VStack(spacing: 16) {
            // Avatar with gradient border
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.purple, Color.pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 110, height: 110)
                
                Circle()
                    .fill(Color.black)
                    .frame(width: 104, height: 104)
                
                if let avatarURL = user.avatarURL, let url = URL(string: avatarURL) {
                    AsyncImage(url: url) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Text(String(user.username.prefix(1)).uppercased())
                            .font(.system(size: 40))
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                } else {
                    Text(String(user.username.prefix(1)).uppercased())
                        .font(.system(size: 40))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text(user.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    if user.isPro {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                    }
                }
                
                Text("@\(user.username)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                if let bio = user.bio, !bio.isEmpty {
                    Text(bio)
                        .font(.body)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
            }
            
            // Level & XP with progress bar
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Text("Level \(user.level)")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("•")
                        .foregroundColor(.gray)
                    Text(user.levelTitle)
                        .font(.subheadline)
                        .foregroundColor(.purple)
                }
                
                // XP Progress bar
                VStack(spacing: 4) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.1))
                            
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.purple, Color.pink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * user.levelProgress)
                        }
                    }
                    .frame(height: 8)
                    
                    HStack {
                        Text("\(user.xp) XP")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                        Text("\(user.xpToNextLevel) to next level")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(16)
            
            // Social stats (followers/following)
            HStack(spacing: 40) {
                socialStat(value: user.followers.count, label: "Followers")
                Divider().frame(height: 30).background(Color.gray.opacity(0.3))
                socialStat(value: user.following.count, label: "Following")
                Divider().frame(height: 30).background(Color.gray.opacity(0.3))
                socialStat(value: user.totalRatings, label: "Ratings")
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(16)
        }
    }
    
    private func socialStat(value: Int, label: String) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
    
    // MARK: - Quick Actions
    private var quickActions: some View {
        HStack(spacing: 12) {
            Button(action: { showDailyReview = true }) {
                VStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .font(.title2)
                        .foregroundColor(.yellow)
                    Text("Rate Songs")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.yellow.opacity(0.2))
                .cornerRadius(12)
            }
            
            Button(action: { showWrappedCards = true }) {
                VStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    Text("Share Stats")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.2))
                .cornerRadius(12)
            }
        }
        .foregroundColor(.white)
    }
    
    // MARK: - Stats Overview
    private func statsOverview(user: User) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Stats")
                .font(.headline)
                .foregroundColor(.white)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                statCard(icon: "clock.fill", value: user.listeningTimeFormatted, label: "Listening Time", color: .purple)
                statCard(icon: "flame.fill", value: "\(user.currentStreak)", label: "Day Streak", color: .orange)
                statCard(icon: "music.note.list", value: "\(user.totalSessions)", label: "Songs Played", color: .blue)
                statCard(icon: "trophy.fill", value: "\(user.longestStreak)", label: "Best Streak", color: .yellow)
            }
        }
    }
    
    private func statCard(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
    
    // MARK: - Recent Activity
    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Ratings")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                NavigationLink(destination: Text("All Ratings")) {
                    Text("See All")
                        .font(.caption)
                        .foregroundColor(.purple)
                }
            }
            
            ForEach(recentRatings.prefix(3)) { rating in
                HStack(spacing: 12) {
                    if let albumArtURL = rating.albumArtURL, let url = URL(string: albumArtURL) {
                        AsyncImage(url: url) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle().fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 40, height: 40)
                        .cornerRadius(6)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(rating.trackName)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(rating.artistName)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 2) {
                        ForEach(0..<rating.stars, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundColor(.yellow)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Recent Achievements
    private var recentAchievements: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Achievements")
                .font(.headline)
                .foregroundColor(.white)
            
            ForEach(unlockedAchievements.prefix(3)) { achievement in
                HStack(spacing: 12) {
                    Text(achievement.emoji)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(achievement.name)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        Text(achievement.description)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Pro Upgrade Card
    private var proUpgradeCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                        Text("Upgrade to Pro")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    Text("Get 1.5x XP, no ads, and exclusive features")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
            }
            
            Button(action: {}) {
                Text("Learn More")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.yellow)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.yellow.opacity(0.2), Color.orange.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
    
    // MARK: - Sign Out
    private var signOutButton: some View {
        Button(action: {
            try? authManager.signOut()
        }) {
            Text("Sign Out")
                .font(.subheadline)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
        }
    }
    
    // MARK: - Load Data
    private func loadRecentActivity() async {
        // Load recent ratings and achievements
        // This would be implemented with actual Firestore calls
    }
}

#Preview {
    EnhancedProfileView()
        .preferredColorScheme(.dark)
}

