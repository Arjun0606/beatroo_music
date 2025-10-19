//
//  EmojiReactionPicker.swift
//  Beatroo
//
//  Modal to select emoji reaction for a listening session
//

import SwiftUI

struct EmojiReactionPicker: View {
    let session: ListeningSession
    @Environment(\.dismiss) var dismiss
    @StateObject private var reactionManager = ReactionManager.shared
    
    let reactions: [ReactionOption] = ReactionType.allCases.map { ReactionOption(type: $0) }
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("React to \(session.username)'s song:")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text("\"\(session.trackName)\"")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
            .padding(.top, 24)
            
            // Reaction grid
            LazyVGrid(columns: [GridItem(), GridItem(), GridItem()], spacing: 20) {
                ForEach(reactions) { reaction in
                    ReactionButton(reaction: reaction) {
                        selectReaction(reaction.type)
                    }
                }
            }
            .padding()
            
            // Close button
            Button(action: { dismiss() }) {
                Text("Cancel")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity)
        .background(Color.black)
        .cornerRadius(20)
        .presentationDetents([.medium])
    }
    
    func selectReaction(_ type: ReactionType) {
        Task {
            do {
                guard let sessionID = session.id else { return }
                try await reactionManager.addReaction(sessionID: sessionID, type: type)
                
                // Track action for ad manager
                AdManager.shared.trackAction()
                
                await MainActor.run {
                    dismiss()
                }
            } catch {
                print("❌ Failed to add reaction: \(error.localizedDescription)")
            }
        }
    }
}

struct ReactionButton: View {
    let reaction: ReactionOption
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            isPressed = true
            action()
        }) {
            VStack(spacing: 8) {
                Text(reaction.emoji)
                    .font(.system(size: 50))
                
                Text(reaction.label)
                    .font(.caption)
                    .foregroundColor(.white)
            }
            .frame(width: 100, height: 100)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(isPressed ? 0.3 : 0.1))
            )
            .scaleEffect(isPressed ? 0.9 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    EmojiReactionPicker(session: .mock)
        .preferredColorScheme(.dark)
}

