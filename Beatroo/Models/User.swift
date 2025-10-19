//
//  User.swift
//  Beatroo
//
//  Core user model
//

import Foundation
import FirebaseFirestore

struct User: Codable, Identifiable {
    @DocumentID var id: String?
    var uid: String // Firebase Auth UID
    var username: String
    var displayName: String
    var email: String
    var avatarURL: String?
    var bio: String?
    
    // Stats
    var totalListeningTime: Int // seconds
    var totalSessions: Int
    var totalRatings: Int
    var level: Int
    var xp: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastListenDate: Date?
    
    // Social
    var followers: [String] // Array of user IDs
    var following: [String] // Array of user IDs
    
    // Subscription
    var isPro: Bool
    var proExpirationDate: Date?
    
    // Music services
    var hasSpotifyConnected: Bool
    var hasAppleMusicConnected: Bool
    var spotifyUserID: String?
    var appleMusicUserID: String?
    
    // Settings
    var isPrivate: Bool // Ghost mode for Pro users
    var allowPushNotifications: Bool
    var hasCompletedOnboarding: Bool
    
    // Timestamps
    var createdAt: Date
    var updatedAt: Date
    
    // Computed properties
    var followerCount: Int {
        return followers.count
    }
    
    var followingCount: Int {
        return following.count
    }
    
    var levelTitle: String {
        switch level {
        case 1...10: return "🎧 Listener"
        case 11...20: return "🎵 Music Fan"
        case 21...30: return "🎸 Enthusiast"
        case 31...40: return "🎤 Connoisseur"
        case 41...50: return "🎹 Expert"
        case 51...60: return "🏆 Legend"
        default: return "🎧 Listener"
        }
    }
    
    var listeningTimeFormatted: String {
        let hours = totalListeningTime / 3600
        let minutes = (totalListeningTime % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    // Initialize new user
    init(uid: String, username: String, displayName: String, email: String) {
        self.uid = uid
        self.username = username
        self.displayName = displayName
        self.email = email
        self.avatarURL = nil
        self.bio = nil
        
        // Initial stats
        self.totalListeningTime = 0
        self.totalSessions = 0
        self.totalRatings = 0
        self.level = 1
        self.xp = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastListenDate = nil
        
        // Social
        self.followers = []
        self.following = []
        
        // Subscription
        self.isPro = false
        self.proExpirationDate = nil
        
        // Music services
        self.hasSpotifyConnected = false
        self.hasAppleMusicConnected = false
        self.spotifyUserID = nil
        self.appleMusicUserID = nil
        
        // Settings
        self.isPrivate = false
        self.allowPushNotifications = true
        self.hasCompletedOnboarding = false
        
        // Timestamps
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Firestore extensions
extension User {
    var dictionary: [String: Any] {
        return [
            "uid": uid,
            "username": username,
            "displayName": displayName,
            "email": email,
            "avatarURL": avatarURL as Any,
            "bio": bio as Any,
            "totalListeningTime": totalListeningTime,
            "totalSessions": totalSessions,
            "totalRatings": totalRatings,
            "level": level,
            "xp": xp,
            "currentStreak": currentStreak,
            "longestStreak": longestStreak,
            "lastListenDate": lastListenDate as Any,
            "followers": followers,
            "following": following,
            "isPro": isPro,
            "proExpirationDate": proExpirationDate as Any,
            "hasSpotifyConnected": hasSpotifyConnected,
            "hasAppleMusicConnected": hasAppleMusicConnected,
            "spotifyUserID": spotifyUserID as Any,
            "appleMusicUserID": appleMusicUserID as Any,
            "isPrivate": isPrivate,
            "allowPushNotifications": allowPushNotifications,
            "hasCompletedOnboarding": hasCompletedOnboarding,
            "createdAt": Timestamp(date: createdAt),
            "updatedAt": Timestamp(date: updatedAt)
        ]
    }
}

