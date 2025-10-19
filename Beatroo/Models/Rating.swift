//
//  Rating.swift
//  Beatroo
//
//  Model for song ratings
//

import Foundation
import FirebaseFirestore

struct Rating: Codable, Identifiable {
    @DocumentID var id: String?
    var userID: String
    var trackID: String
    var trackName: String
    var artistName: String
    var albumName: String?
    var albumArtURL: String?
    var stars: Int // 1-5
    var timestamp: Date
    
    // Computed properties
    var xpEarned: Int {
        // Pro users get 1.5x XP
        return UserManager.shared.currentUser?.isPro == true ? 37 : 25
    }
    
    var starEmojis: String {
        let filled = String(repeating: "⭐", count: stars)
        let empty = String(repeating: "☆", count: 5 - stars)
        return filled + empty
    }
    
    var isPositive: Bool {
        return stars >= 4
    }
    
    var isNegative: Bool {
        return stars <= 2
    }
}

// MARK: - Firestore extensions
extension Rating {
    var dictionary: [String: Any] {
        return [
            "userID": userID,
            "trackID": trackID,
            "trackName": trackName,
            "artistName": artistName,
            "albumName": albumName as Any,
            "albumArtURL": albumArtURL as Any,
            "stars": stars,
            "timestamp": Timestamp(date: timestamp)
        ]
    }
}

// MARK: - Mock data
extension Rating {
    static var mock: Rating {
        Rating(
            id: UUID().uuidString,
            userID: "mock_user_id",
            trackID: "track_123",
            trackName: "Blinding Lights",
            artistName: "The Weeknd",
            albumName: "After Hours",
            albumArtURL: nil,
            stars: 5,
            timestamp: Date()
        )
    }
}

