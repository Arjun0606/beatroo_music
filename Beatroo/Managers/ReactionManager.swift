//
//  ReactionManager.swift
//  Beatroo
//
//  Manages emoji reactions to listening sessions
//

import Foundation

class ReactionManager: ObservableObject {
    static let shared = ReactionManager()
    
    @Published var userReactions: [String: Reaction] = [:] // sessionID: Reaction
    
    private init() {}
    
    // MARK: - Add Reaction
    
    func addReaction(sessionID: String, type: ReactionType) async throws {
        guard let user = UserManager.shared.currentUser else {
            throw ReactionError.userNotAuthenticated
        }
        
        // Check if user already reacted
        if let existing = userReactions[sessionID] {
            // Update reaction type
            try await updateReaction(existing, newType: type)
            return
        }
        
        // Create new reaction
        let reaction = Reaction(
            sessionID: sessionID,
            userID: user.uid,
            username: user.username,
            type: type,
            timestamp: Date()
        )
        
        // Save to Firestore
        try await FirestoreManager.shared.addReaction(reaction)
        
        // Update local state
        await MainActor.run {
            userReactions[sessionID] = reaction
        }
        
        // Send notification to session owner
        await NotificationManager.shared.sendReactionNotification(
            sessionID: sessionID,
            fromUser: user.username,
            reactionType: type
        )
        
        print("✅ Reaction added: \(type.emoji)")
    }
    
    private func updateReaction(_ reaction: Reaction, newType: ReactionType) async throws {
        // In a full implementation, you'd update the existing reaction
        // For now, we'll just create a new one
        var updatedReaction = reaction
        updatedReaction.type = newType
        updatedReaction.timestamp = Date()
        
        try await FirestoreManager.shared.addReaction(updatedReaction)
        
        await MainActor.run {
            userReactions[reaction.sessionID] = updatedReaction
        }
    }
    
    // MARK: - Load User Reactions
    
    func loadUserReaction(sessionID: String) async {
        guard let user = UserManager.shared.currentUser else { return }
        
        do {
            if let reaction = try await FirestoreManager.shared.getUserReaction(
                sessionID: sessionID,
                userID: user.uid
            ) {
                await MainActor.run {
                    userReactions[sessionID] = reaction
                }
            }
        } catch {
            print("❌ Failed to load reaction: \(error.localizedDescription)")
        }
    }
    
    func getUserReactionType(sessionID: String) -> ReactionType? {
        return userReactions[sessionID]?.type
    }
    
    func hasUserReacted(sessionID: String) -> Bool {
        return userReactions[sessionID] != nil
    }
}

// MARK: - Reaction Errors

enum ReactionError: LocalizedError {
    case userNotAuthenticated
    case sessionNotFound
    case alreadyReacted
    
    var errorDescription: String? {
        switch self {
        case .userNotAuthenticated:
            return "You must be logged in to react"
        case .sessionNotFound:
            return "Session not found"
        case .alreadyReacted:
            return "You've already reacted to this"
        }
    }
}

