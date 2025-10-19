//
//  LeaderboardEntry.swift
//  Beatroo
//
//  Model for leaderboard entries
//

import Foundation

struct LeaderboardEntry: Identifiable, Codable {
    var id = UUID()
    var rank: Int
    var userID: String
    var username: String
    var displayName: String
    var userAvatarURL: String?
    var isPro: Bool
    var level: Int
    var value: Int // The actual metric value (hours, count, etc.)
    var metric: LeaderboardMetric
    
    enum CodingKeys: String, CodingKey {
        case rank, userID, username, displayName, userAvatarURL, isPro, level, value, metric
    }
}

enum LeaderboardMetric: String, Codable, CaseIterable {
    case diversityScore = "diversityScore"
    case listeningTime = "listeningTime"
    case streak = "streak"
    case genreChampion = "genreChampion" // Pro only
    case earlyAdopter = "earlyAdopter" // Pro only
    case ratingLeaders = "ratingLeaders" // Pro only
    
    var displayName: String {
        switch self {
        case .diversityScore: return "Diversity Score"
        case .listeningTime: return "Listening Time"
        case .streak: return "Streak"
        case .genreChampion: return "Genre Champion"
        case .earlyAdopter: return "Early Adopter"
        case .ratingLeaders: return "Rating Leaders"
        }
    }
    
    var emoji: String {
        switch self {
        case .diversityScore: return "🎨"
        case .listeningTime: return "⏰"
        case .streak: return "🔥"
        case .genreChampion: return "🎸"
        case .earlyAdopter: return "🔍"
        case .ratingLeaders: return "⭐"
        }
    }
    
    var isProOnly: Bool {
        switch self {
        case .genreChampion, .earlyAdopter, .ratingLeaders:
            return true
        default:
            return false
        }
    }
    
    var description: String {
        switch self {
        case .diversityScore:
            return "Listen to the most diverse music"
        case .listeningTime:
            return "Who listens to music the most"
        case .streak:
            return "Longest listening streak"
        case .genreChampion:
            return "Most hours in a single genre"
        case .earlyAdopter:
            return "Discover artists before they're popular"
        case .ratingLeaders:
            return "Most songs rated"
        }
    }
}

enum LeaderboardScope: String, CaseIterable {
    case friends = "friends"
    case global = "global"
    
    var displayName: String {
        return rawValue.capitalized
    }
}

// MARK: - Mock data
extension LeaderboardEntry {
    static var mock: [LeaderboardEntry] {
        [
            LeaderboardEntry(
                rank: 1,
                userID: "user_1",
                username: "sarah_music",
                displayName: "Sarah Martinez",
                userAvatarURL: nil,
                isPro: true,
                level: 42,
                value: 87,
                metric: .diversityScore
            ),
            LeaderboardEntry(
                rank: 2,
                userID: "user_2",
                username: "mike_beats",
                displayName: "Mike Chen",
                userAvatarURL: nil,
                isPro: false,
                level: 38,
                value: 76,
                metric: .diversityScore
            ),
            LeaderboardEntry(
                rank: 3,
                userID: "user_3",
                username: "emma_tunes",
                displayName: "Emma Lee",
                userAvatarURL: nil,
                isPro: true,
                level: 45,
                value: 72,
                metric: .diversityScore
            )
        ]
    }
}

