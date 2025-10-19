//
//  UserManager.swift
//  Beatroo
//
//  Manages current user state and operations
//

import Foundation
import SwiftUI

class UserManager: ObservableObject {
    static let shared = UserManager()
    
    @Published var currentUser: User?
    @Published var isLoading: Bool = false
    @Published var hasCompletedOnboarding: Bool = false
    
    private init() {}
    
    // MARK: - Load User
    
    func loadUser(uid: String) async {
        await MainActor.run { isLoading = true }
        
        do {
            let user = try await FirestoreManager.shared.fetchUser(uid: uid)
            
            await MainActor.run {
                self.currentUser = user
                self.hasCompletedOnboarding = user.hasCompletedOnboarding
                self.isLoading = false
            }
            
            print("✅ User loaded: \(user.username)")
        } catch {
            print("❌ Failed to load user: \(error.localizedDescription)")
            await MainActor.run { isLoading = false }
        }
    }
    
    func clearUser() {
        currentUser = nil
        hasCompletedOnboarding = false
    }
    
    func refreshCurrentUser() async {
        guard let uid = currentUser?.uid else { return }
        await loadUser(uid: uid)
    }
    
    // MARK: - Update User
    
    func updateUser(_ user: User) async throws {
        var updatedUser = user
        updatedUser.updatedAt = Date()
        
        try await FirestoreManager.shared.updateUser(updatedUser)
        
        await MainActor.run {
            self.currentUser = updatedUser
        }
        
        print("✅ User updated")
    }
    
    func updateProfile(displayName: String?, bio: String?, avatarURL: String?) async throws {
        guard var user = currentUser else { return }
        
        if let displayName = displayName {
            user.displayName = displayName
        }
        if let bio = bio {
            user.bio = bio
        }
        if let avatarURL = avatarURL {
            user.avatarURL = avatarURL
        }
        
        try await updateUser(user)
    }
    
    func completeOnboarding() async throws {
        guard var user = currentUser else { return }
        
        user.hasCompletedOnboarding = true
        try await updateUser(user)
        
        await MainActor.run {
            self.hasCompletedOnboarding = true
        }
    }
    
    // MARK: - Pro Status
    
    func updateProStatus(_ isPro: Bool, expirationDate: Date? = nil) {
        guard var user = currentUser else { return }
        
        user.isPro = isPro
        user.proExpirationDate = expirationDate
        
        Task {
            try await updateUser(user)
        }
    }
    
    // MARK: - Stats Updates
    
    func updateListeningStats(duration: Int) async throws {
        guard var user = currentUser else { return }
        
        user.totalListeningTime += duration
        user.totalSessions += 1
        user.lastListenDate = Date()
        
        // Update streak
        updateStreak(user: &user)
        
        try await updateUser(user)
    }
    
    func updateRatingCount() async throws {
        guard var user = currentUser else { return }
        
        user.totalRatings += 1
        
        try await updateUser(user)
    }
    
    private func updateStreak(user: inout User) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastListenDate = user.lastListenDate {
            let lastListenDay = calendar.startOfDay(for: lastListenDate)
            let daysDifference = calendar.dateComponents([.day], from: lastListenDay, to: today).day ?? 0
            
            if daysDifference == 0 {
                // Same day, streak continues
                return
            } else if daysDifference == 1 {
                // Consecutive day, increment streak
                user.currentStreak += 1
                if user.currentStreak > user.longestStreak {
                    user.longestStreak = user.currentStreak
                }
            } else {
                // Streak broken
                user.currentStreak = 1
            }
        } else {
            // First listen
            user.currentStreak = 1
            user.longestStreak = 1
        }
    }
    
    // MARK: - XP and Leveling
    
    func addXP(_ amount: Int) async throws {
        guard var user = currentUser else { return }
        
        // Apply Pro multiplier
        let multiplier = user.isPro ? 1.5 : 1.0
        let finalAmount = Int(Double(amount) * multiplier)
        
        user.xp += finalAmount
        
        // Check for level up
        let newLevel = XPManager.shared.calculateLevel(xp: user.xp)
        let didLevelUp = newLevel > user.level
        
        if didLevelUp {
            user.level = newLevel
            print("🎉 Level up! Now level \(newLevel)")
            
            // Show level up animation
            await MainActor.run {
                NotificationManager.shared.showLevelUpNotification(level: newLevel)
            }
        }
        
        try await updateUser(user)
        
        // Check for achievements
        await AchievementManager.shared.checkAllAchievements()
    }
    
    // MARK: - Social Features
    
    func followUser(_ userID: String) async throws {
        guard var user = currentUser else { return }
        guard let currentUID = user.id else { return }
        
        // Add to following list
        if !user.following.contains(userID) {
            user.following.append(userID)
        }
        
        // Update Firestore
        try await FirestoreManager.shared.followUser(followerID: currentUID, followingID: userID)
        
        await MainActor.run {
            self.currentUser = user
        }
    }
    
    func unfollowUser(_ userID: String) async throws {
        guard var user = currentUser else { return }
        guard let currentUID = user.id else { return }
        
        // Remove from following list
        user.following.removeAll { $0 == userID }
        
        // Update Firestore
        try await FirestoreManager.shared.unfollowUser(followerID: currentUID, followingID: userID)
        
        await MainActor.run {
            self.currentUser = user
        }
    }
    
    func isFollowing(_ userID: String) -> Bool {
        return currentUser?.following.contains(userID) ?? false
    }
    
    // MARK: - Music Service Connections
    
    func connectSpotify(userID: String) async throws {
        guard var user = currentUser else { return }
        
        user.hasSpotifyConnected = true
        user.spotifyUserID = userID
        
        try await updateUser(user)
    }
    
    func connectAppleMusic(userID: String) async throws {
        guard var user = currentUser else { return }
        
        user.hasAppleMusicConnected = true
        user.appleMusicUserID = userID
        
        try await updateUser(user)
    }
    
    func disconnectSpotify() async throws {
        guard var user = currentUser else { return }
        
        user.hasSpotifyConnected = false
        user.spotifyUserID = nil
        
        try await updateUser(user)
    }
    
    func disconnectAppleMusic() async throws {
        guard var user = currentUser else { return }
        
        user.hasAppleMusicConnected = false
        user.appleMusicUserID = nil
        
        try await updateUser(user)
    }
}

