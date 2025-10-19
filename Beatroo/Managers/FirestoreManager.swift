//
//  FirestoreManager.swift
//  Beatroo
//
//  Manages all Firestore database operations
//

import Foundation
import FirebaseFirestore

class FirestoreManager {
    static let shared = FirestoreManager()
    
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - User Operations
    
    func createUser(_ user: User) async throws {
        guard let uid = user.id ?? Optional(user.uid) else {
            throw FirestoreError.invalidUserID
        }
        
        try await db.collection("users").document(uid).setData(user.dictionary)
        print("✅ User created in Firestore: \(uid)")
    }
    
    func fetchUser(uid: String) async throws -> User {
        let document = try await db.collection("users").document(uid).getDocument()
        
        guard document.exists else {
            throw FirestoreError.userNotFound
        }
        
        let user = try document.data(as: User.self)
        return user
    }
    
    func updateUser(_ user: User) async throws {
        guard let uid = user.id else {
            throw FirestoreError.invalidUserID
        }
        
        try await db.collection("users").document(uid).setData(user.dictionary, merge: true)
        print("✅ User updated in Firestore")
    }
    
    func userExists(uid: String) async -> Bool {
        do {
            let document = try await db.collection("users").document(uid).getDocument()
            return document.exists
        } catch {
            return false
        }
    }
    
    func isUsernameAvailable(_ username: String) async -> Bool {
        do {
            let snapshot = try await db.collection("users")
                .whereField("username", isEqualTo: username)
                .limit(to: 1)
                .getDocuments()
            
            return snapshot.documents.isEmpty
        } catch {
            return false
        }
    }
    
    func searchUsers(query: String, limit: Int = 20) async throws -> [User] {
        // Search by username or displayName
        let snapshot = try await db.collection("users")
            .whereField("username", isGreaterThanOrEqualTo: query)
            .whereField("username", isLessThan: query + "\u{f8ff}")
            .limit(to: limit)
            .getDocuments()
        
        return try snapshot.documents.compactMap { try $0.data(as: User.self) }
    }
    
    func fetchRandomUsers(limit: Int = 20) async throws -> [User] {
        // Fetch random users for suggestions
        // In production, this would be more sophisticated (based on similar taste, etc.)
        let snapshot = try await db.collection("users")
            .limit(to: limit * 2) // Fetch more and filter
            .getDocuments()
        
        var users = try snapshot.documents.compactMap { try $0.data(as: User.self) }
        users.shuffle()
        return Array(users.prefix(limit))
    }
    
    // MARK: - Following/Followers
    
    func followUser(followerID: String, followingID: String) async throws {
        // Add to follower's following list
        try await db.collection("users").document(followerID).updateData([
            "following": FieldValue.arrayUnion([followingID])
        ])
        
        // Add to followed user's followers list
        try await db.collection("users").document(followingID).updateData([
            "followers": FieldValue.arrayUnion([followerID])
        ])
    }
    
    func unfollowUser(followerID: String, followingID: String) async throws {
        // Remove from follower's following list
        try await db.collection("users").document(followerID).updateData([
            "following": FieldValue.arrayRemove([followingID])
        ])
        
        // Remove from followed user's followers list
        try await db.collection("users").document(followingID).updateData([
            "followers": FieldValue.arrayRemove([followerID])
        ])
    }
    
    // MARK: - Listening Sessions
    
    func saveListeningSession(_ session: ListeningSession) async throws {
        let ref = db.collection("listening_sessions").document()
        var sessionWithID = session
        sessionWithID.id = ref.documentID
        
        try await ref.setData(sessionWithID.dictionary)
        print("✅ Listening session saved: \(sessionWithID.trackName)")
    }
    
    func fetchRecentListeningSessions(userIDs: [String], limit: Int = 50) async throws -> [ListeningSession] {
        guard !userIDs.isEmpty else { return [] }
        
        // Firestore 'in' query limit is 10, so we need to batch if more
        let batchedUserIDs = userIDs.chunked(into: 10)
        var allSessions: [ListeningSession] = []
        
        for batch in batchedUserIDs {
            let tenMinutesAgo = Date().addingTimeInterval(-600)
            
            let snapshot = try await db.collection("listening_sessions")
                .whereField("userID", in: batch)
                .whereField("playedAt", isGreaterThan: Timestamp(date: tenMinutesAgo))
                .order(by: "playedAt", descending: true)
                .limit(to: limit)
                .getDocuments()
            
            let sessions = try snapshot.documents.compactMap { try $0.data(as: ListeningSession.self) }
            allSessions.append(contentsOf: sessions)
        }
        
        // Sort by most recent and limit
        return Array(allSessions.sorted { $0.playedAt > $1.playedAt }.prefix(limit))
    }
    
    func fetchUserListeningSessions(userID: String, limit: Int = 100) async throws -> [ListeningSession] {
        let snapshot = try await db.collection("listening_sessions")
            .whereField("userID", isEqualTo: userID)
            .order(by: "playedAt", descending: true)
            .limit(to: limit)
            .getDocuments()
        
        return try snapshot.documents.compactMap { try $0.data(as: ListeningSession.self) }
    }
    
    func fetchTodaysListeningSessions(userID: String) async throws -> [ListeningSession] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        
        let snapshot = try await db.collection("listening_sessions")
            .whereField("userID", isEqualTo: userID)
            .whereField("playedAt", isGreaterThan: Timestamp(date: startOfDay))
            .order(by: "playedAt", descending: true)
            .getDocuments()
        
        return try snapshot.documents.compactMap { try $0.data(as: ListeningSession.self) }
    }
    
    // MARK: - Reactions
    
    func addReaction(_ reaction: Reaction) async throws {
        let ref = db.collection("reactions").document()
        var reactionWithID = reaction
        reactionWithID.id = ref.documentID
        
        try await ref.setData(reactionWithID.dictionary)
        
        // Increment reaction count on listening session (handled by Cloud Function ideally)
        // For now, we can do it client-side:
        try await db.collection("listening_sessions").document(reaction.sessionID).updateData([
            "reactions.\(reaction.type.rawValue)": FieldValue.increment(Int64(1))
        ])
        
        print("✅ Reaction added: \(reaction.type.emoji)")
    }
    
    func getUserReaction(sessionID: String, userID: String) async throws -> Reaction? {
        let snapshot = try await db.collection("reactions")
            .whereField("sessionID", isEqualTo: sessionID)
            .whereField("userID", isEqualTo: userID)
            .limit(to: 1)
            .getDocuments()
        
        return try snapshot.documents.first?.data(as: Reaction.self)
    }
    
    // MARK: - Ratings
    
    func saveRating(_ rating: Rating) async throws {
        let ref = db.collection("ratings").document()
        var ratingWithID = rating
        ratingWithID.id = ref.documentID
        
        try await ref.setData(ratingWithID.dictionary)
        print("✅ Rating saved: \(rating.trackName) - \(rating.stars)⭐")
    }
    
    func getUserRating(userID: String, trackID: String) async throws -> Rating? {
        let snapshot = try await db.collection("ratings")
            .whereField("userID", isEqualTo: userID)
            .whereField("trackID", isEqualTo: trackID)
            .limit(to: 1)
            .getDocuments()
        
        return try snapshot.documents.first?.data(as: Rating.self)
    }
    
    func getUserRatings(userID: String, limit: Int = 100) async throws -> [Rating] {
        let snapshot = try await db.collection("ratings")
            .whereField("userID", isEqualTo: userID)
            .order(by: "timestamp", descending: true)
            .limit(to: limit)
            .getDocuments()
        
        return try snapshot.documents.compactMap { try $0.data(as: Rating.self) }
    }
    
    // MARK: - Achievements
    
    func saveUnlockedAchievement(_ achievement: UnlockedAchievement) async throws {
        let ref = db.collection("unlocked_achievements").document()
        var achievementWithID = achievement
        achievementWithID.id = ref.documentID
        
        try await ref.setData(achievementWithID.dictionary)
        print("✅ Achievement unlocked: \(achievement.achievementID)")
    }
    
    func fetchUnlockedAchievements(userID: String) async throws -> [UnlockedAchievement] {
        let snapshot = try await db.collection("unlocked_achievements")
            .whereField("userID", isEqualTo: userID)
            .order(by: "unlockedAt", descending: true)
            .getDocuments()
        
        return try snapshot.documents.compactMap { try $0.data(as: UnlockedAchievement.self) }
    }
    
    // MARK: - User Stats
    
    func saveUserStats(_ stats: UserStats) async throws {
        let ref = db.collection("user_stats").document("\(stats.userID)_\(stats.period.rawValue)")
        
        try await ref.setData(stats.dictionary, merge: true)
        print("✅ User stats saved for period: \(stats.period.rawValue)")
    }
    
    func fetchUserStats(userID: String, period: UserStats.StatsPeriod) async throws -> UserStats? {
        let document = try await db.collection("user_stats")
            .document("\(userID)_\(period.rawValue)")
            .getDocument()
        
        guard document.exists else { return nil }
        
        return try document.data(as: UserStats.self)
    }
    
    // MARK: - Leaderboards
    
    func fetchLeaderboard(
        metric: LeaderboardMetric,
        scope: LeaderboardScope,
        userIDs: [String]? = nil,
        limit: Int = 50
    ) async throws -> [LeaderboardEntry] {
        // This would ideally be calculated server-side
        // For now, return mock data or implement client-side aggregation
        
        var query: Query = db.collection("users")
        
        if scope == .friends, let userIDs = userIDs, !userIDs.isEmpty {
            let batched = userIDs.chunked(into: 10)
            var allUsers: [User] = []
            
            for batch in batched {
                let snapshot = try await db.collection("users")
                    .whereField(FieldPath.documentID(), in: batch)
                    .getDocuments()
                
                let users = try snapshot.documents.compactMap { try $0.data(as: User.self) }
                allUsers.append(contentsOf: users)
            }
            
            return sortAndMapToLeaderboard(users: allUsers, metric: metric)
        } else {
            // Global leaderboard
            let orderField = getOrderField(for: metric)
            let snapshot = try await db.collection("users")
                .order(by: orderField, descending: true)
                .limit(to: limit)
                .getDocuments()
            
            let users = try snapshot.documents.compactMap { try $0.data(as: User.self) }
            return sortAndMapToLeaderboard(users: users, metric: metric)
        }
    }
    
    private func getOrderField(for metric: LeaderboardMetric) -> String {
        switch metric {
        case .listeningTime:
            return "totalListeningTime"
        case .streak:
            return "currentStreak"
        case .ratingLeaders:
            return "totalRatings"
        default:
            return "xp"
        }
    }
    
    private func sortAndMapToLeaderboard(users: [User], metric: LeaderboardMetric) -> [LeaderboardEntry] {
        let sorted = users.sorted { user1, user2 in
            let value1 = getMetricValue(for: user1, metric: metric)
            let value2 = getMetricValue(for: user2, metric: metric)
            return value1 > value2
        }
        
        return sorted.enumerated().map { index, user in
            LeaderboardEntry(
                rank: index + 1,
                userID: user.uid,
                username: user.username,
                displayName: user.displayName,
                userAvatarURL: user.avatarURL,
                isPro: user.isPro,
                level: user.level,
                value: getMetricValue(for: user, metric: metric),
                metric: metric
            )
        }
    }
    
    private func getMetricValue(for user: User, metric: LeaderboardMetric) -> Int {
        switch metric {
        case .listeningTime:
            return user.totalListeningTime / 3600 // Convert to hours
        case .streak:
            return user.currentStreak
        case .ratingLeaders:
            return user.totalRatings
        default:
            return user.xp
        }
    }
}

// MARK: - Firestore Errors

enum FirestoreError: LocalizedError {
    case invalidUserID
    case userNotFound
    case networkError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidUserID:
            return "Invalid user ID"
        case .userNotFound:
            return "User not found"
        case .networkError:
            return "Network error occurred"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}

// MARK: - Array Extension for Chunking

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}

