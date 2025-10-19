//
//  Reaction.swift
//  Beatroo
//
//  Model for emoji reactions to listening sessions
//

import Foundation
import FirebaseFirestore

struct Reaction: Codable, Identifiable {
    @DocumentID var id: String?
    var sessionID: String // Which listening session
    var userID: String // Who reacted
    var username: String // Denormalized
    var type: ReactionType
    var timestamp: Date
}

enum ReactionType: String, Codable, CaseIterable {
    case fire = "fire"
    case hundred = "hundred"
    case love = "love"
    case music = "music"
    case eyes = "eyes"
    case skull = "skull"
    
    var emoji: String {
        switch self {
        case .fire: return "🔥"
        case .hundred: return "💯"
        case .love: return "😍"
        case .music: return "🎵"
        case .eyes: return "👀"
        case .skull: return "💀"
        }
    }
    
    var label: String {
        switch self {
        case .fire: return "Fire"
        case .hundred: return "Perfect"
        case .love: return "Love it"
        case .music: return "Vibes"
        case .eyes: return "Curious"
        case .skull: return "Again?!"
        }
    }
    
    var description: String {
        switch self {
        case .fire: return "This is a banger!"
        case .hundred: return "Perfect taste!"
        case .love: return "Love this song!"
        case .music: return "Great choice!"
        case .eyes: return "Interesting pick..."
        case .skull: return "Not this again!"
        }
    }
}

// Helper struct for reaction picker
struct ReactionOption: Identifiable {
    let id = UUID()
    let type: ReactionType
    
    var emoji: String { type.emoji }
    var label: String { type.label }
}

// MARK: - Firestore extensions
extension Reaction {
    var dictionary: [String: Any] {
        return [
            "sessionID": sessionID,
            "userID": userID,
            "username": username,
            "type": type.rawValue,
            "timestamp": Timestamp(date: timestamp)
        ]
    }
}

// MARK: - Mock data
extension Reaction {
    static var mock: Reaction {
        Reaction(
            id: UUID().uuidString,
            sessionID: "session_123",
            userID: "user_123",
            username: "John Doe",
            type: .fire,
            timestamp: Date()
        )
    }
}

