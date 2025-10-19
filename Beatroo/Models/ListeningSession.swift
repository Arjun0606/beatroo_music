//
//  ListeningSession.swift
//  Beatroo
//
//  Model for a single listening session (one song played)
//

import Foundation
import FirebaseFirestore

struct ListeningSession: Codable, Identifiable {
    @DocumentID var id: String?
    var userID: String // Firebase Auth UID
    var username: String // Denormalized for faster queries
    var userAvatarURL: String? // Denormalized
    
    // Track info
    var trackID: String // Universal track ID
    var trackName: String
    var artistName: String
    var albumName: String
    var duration: Int // seconds
    var albumArtURL: String?
    var genre: String?
    
    // Platform
    var platform: Platform
    var spotifyID: String?
    var appleMusicID: String?
    var spotifyURL: String?
    var appleMusicURL: String?
    
    // Timing
    var playedAt: Date
    
    // Reactions (aggregated counts)
    var reactions: ReactionCounts
    
    // Computed properties
    var isLive: Bool {
        let elapsed = Date().timeIntervalSince(playedAt)
        return elapsed >= 0 && elapsed < Double(duration) && elapsed < 300 // 5 minutes max
    }
    
    var progress: Double {
        let elapsed = Date().timeIntervalSince(playedAt)
        guard elapsed >= 0 && elapsed < Double(duration) else { return 0 }
        return elapsed / Double(duration)
    }
    
    var timeAgo: String {
        let elapsed = Date().timeIntervalSince(playedAt)
        
        if elapsed < 60 {
            return "\(Int(elapsed))s ago"
        } else if elapsed < 3600 {
            let minutes = Int(elapsed / 60)
            return "\(minutes)m ago"
        } else if elapsed < 86400 {
            let hours = Int(elapsed / 3600)
            return "\(hours)h ago"
        } else {
            let days = Int(elapsed / 86400)
            return "\(days)d ago"
        }
    }
    
    var durationFormatted: String {
        let minutes = duration / 60
        let seconds = duration % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    enum Platform: String, Codable {
        case spotify = "spotify"
        case appleMusic = "appleMusic"
        
        var displayName: String {
            switch self {
            case .spotify: return "Spotify"
            case .appleMusic: return "Apple Music"
            }
        }
        
        var icon: String {
            switch self {
            case .spotify: return "🎵"
            case .appleMusic: return "🎵"
            }
        }
    }
}

struct ReactionCounts: Codable {
    var fire: Int = 0
    var hundred: Int = 0
    var love: Int = 0
    var music: Int = 0
    var eyes: Int = 0
    var skull: Int = 0
    
    var total: Int {
        return fire + hundred + love + music + eyes + skull
    }
    
    var isEmpty: Bool {
        return total == 0
    }
}

// MARK: - Firestore extensions
extension ListeningSession {
    var dictionary: [String: Any] {
        return [
            "userID": userID,
            "username": username,
            "userAvatarURL": userAvatarURL as Any,
            "trackID": trackID,
            "trackName": trackName,
            "artistName": artistName,
            "albumName": albumName,
            "duration": duration,
            "albumArtURL": albumArtURL as Any,
            "genre": genre as Any,
            "platform": platform.rawValue,
            "spotifyID": spotifyID as Any,
            "appleMusicID": appleMusicID as Any,
            "spotifyURL": spotifyURL as Any,
            "appleMusicURL": appleMusicURL as Any,
            "playedAt": Timestamp(date: playedAt),
            "reactions": [
                "fire": reactions.fire,
                "hundred": reactions.hundred,
                "love": reactions.love,
                "music": reactions.music,
                "eyes": reactions.eyes,
                "skull": reactions.skull
            ]
        ]
    }
}

// MARK: - Mock data for previews
extension ListeningSession {
    static var mock: ListeningSession {
        ListeningSession(
            id: UUID().uuidString,
            userID: "mock_user_id",
            username: "Sarah Martinez",
            userAvatarURL: nil,
            trackID: "track_123",
            trackName: "Blinding Lights",
            artistName: "The Weeknd",
            albumName: "After Hours",
            duration: 222, // 3:42
            albumArtURL: nil,
            genre: "Pop",
            platform: .spotify,
            spotifyID: "0VjIjW4GlUZAMYd2vXMi3b",
            appleMusicID: nil,
            spotifyURL: "https://open.spotify.com/track/0VjIjW4GlUZAMYd2vXMi3b",
            appleMusicURL: nil,
            playedAt: Date().addingTimeInterval(-120), // 2 minutes ago
            reactions: ReactionCounts(fire: 12, hundred: 8, love: 5, music: 3, eyes: 2, skull: 1)
        )
    }
    
    static var mockLive: ListeningSession {
        ListeningSession(
            id: UUID().uuidString,
            userID: "mock_user_id",
            username: "Mike Chen",
            userAvatarURL: nil,
            trackID: "track_456",
            trackName: "Anti-Hero",
            artistName: "Taylor Swift",
            albumName: "Midnights",
            duration: 191, // 3:11
            albumArtURL: nil,
            genre: "Pop",
            platform: .spotify,
            spotifyID: "0V3wPSX9ygBnCm8psDIegu",
            appleMusicID: nil,
            spotifyURL: "https://open.spotify.com/track/0V3wPSX9ygBnCm8psDIegu",
            appleMusicURL: nil,
            playedAt: Date().addingTimeInterval(-60), // 1 minute ago (LIVE)
            reactions: ReactionCounts(fire: 5, hundred: 3, love: 2, music: 0, eyes: 0, skull: 0)
        )
    }
}

