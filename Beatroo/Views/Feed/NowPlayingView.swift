//
//  NowPlayingView.swift
//  Beatroo
//
//  Shows live "Now Playing" feed with progress bars
//

import SwiftUI

struct NowPlayingView: View {
    let sessions: [ListeningSession]
    
    var liveSessions: [ListeningSession] {
        sessions.filter { $0.isLive }.sorted { $0.playedAt > $1.playedAt }
    }
    
    var recentSessions: [ListeningSession] {
        sessions.filter { !$0.isLive }.sorted { $0.playedAt > $1.playedAt }
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Live sessions (large cards)
                ForEach(liveSessions) { session in
                    LargeNowPlayingCard(session: session)
                }
                
                // Recent sessions (compact cards)
                ForEach(recentSessions) { session in
                    CompactNowPlayingCard(session: session)
                }
                
                if sessions.isEmpty {
                    EmptyFeedView()
                }
            }
            .padding()
        }
    }
}

// MARK: - Large Now Playing Card (for live sessions)

struct LargeNowPlayingCard: View {
    let session: ListeningSession
    @State private var showReactions = false
    @State private var progress: Double = 0
    @State private var timer: Timer?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Album art
            AsyncImage(url: URL(string: session.albumArtURL ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "music.note")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    )
            }
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .cornerRadius(12)
            
            // User info with LIVE indicator
            HStack(spacing: 8) {
                Text(session.username)
                    .font(.headline)
                    .foregroundColor(.white)
                
                if session.isLive {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                    Text("LIVE")
                        .font(.caption)
                        .bold()
                        .foregroundColor(.red)
                }
                
                Spacer()
                
                // Pro badge
                Image(systemName: "star.fill")
                    .font(.caption)
                    .foregroundColor(.yellow)
            }
            
            // Track info
            Text(session.trackName)
                .font(.title2)
                .bold()
                .foregroundColor(.white)
            
            Text("\(session.artistName) • \(session.albumName)")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            // Progress bar (for live sessions)
            if session.isLive {
                VStack(spacing: 4) {
                    ProgressView(value: progress, total: 1.0)
                        .tint(.purple)
                    
                    HStack {
                        Text(formatTime(Int(progress * Double(session.duration))))
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                        Text(formatTime(session.duration))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Text("Started \(session.timeAgo)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            // Reactions
            if !session.reactions.isEmpty {
                HStack(spacing: 12) {
                    if session.reactions.fire > 0 {
                        ReactionBadge(emoji: "🔥", count: session.reactions.fire)
                    }
                    if session.reactions.hundred > 0 {
                        ReactionBadge(emoji: "💯", count: session.reactions.hundred)
                    }
                    if session.reactions.love > 0 {
                        ReactionBadge(emoji: "😍", count: session.reactions.love)
                    }
                    if session.reactions.music > 0 {
                        ReactionBadge(emoji: "🎵", count: session.reactions.music)
                    }
                    if session.reactions.eyes > 0 {
                        ReactionBadge(emoji: "👀", count: session.reactions.eyes)
                    }
                    if session.reactions.skull > 0 {
                        ReactionBadge(emoji: "💀", count: session.reactions.skull)
                    }
                }
            }
            
            // Action buttons
            HStack(spacing: 12) {
                Button(action: { showReactions = true }) {
                    Label("React", systemImage: "face.smiling")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.purple)
                
                Button(action: { openInSpotify() }) {
                    Label("Play", systemImage: "play.fill")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .onAppear {
            startProgressAnimation()
        }
        .onDisappear {
            timer?.invalidate()
        }
        .sheet(isPresented: $showReactions) {
            EmojiReactionPicker(session: session)
        }
    }
    
    func startProgressAnimation() {
        progress = session.progress
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            let newProgress = session.progress
            if newProgress >= 1.0 {
                timer?.invalidate()
            } else {
                progress = newProgress
            }
        }
    }
    
    func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }
    
    func openInSpotify() {
        if let urlString = session.spotifyURL, let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Compact Now Playing Card (for recent sessions)

struct CompactNowPlayingCard: View {
    let session: ListeningSession
    @State private var showReactions = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Album art
            AsyncImage(url: URL(string: session.albumArtURL ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "music.note")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 80, height: 80)
            .cornerRadius(8)
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(session.username)
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.white)
                    Text("• \(session.timeAgo)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Text(session.trackName)
                    .font(.body)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(session.artistName)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
                
                // Reactions (compact)
                if !session.reactions.isEmpty {
                    HStack(spacing: 8) {
                        if session.reactions.fire > 0 {
                            Text("🔥 \(session.reactions.fire)")
                                .font(.caption2)
                        }
                        if session.reactions.hundred > 0 {
                            Text("💯 \(session.reactions.hundred)")
                                .font(.caption2)
                        }
                        if session.reactions.love > 0 {
                            Text("😍 \(session.reactions.love)")
                                .font(.caption2)
                        }
                    }
                    .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            Button(action: { showReactions = true }) {
                Image(systemName: "face.smiling")
                    .foregroundColor(.purple)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
        .sheet(isPresented: $showReactions) {
            EmojiReactionPicker(session: session)
        }
    }
}

// MARK: - Reaction Badge

struct ReactionBadge: View {
    let emoji: String
    let count: Int
    
    var body: some View {
        HStack(spacing: 4) {
            Text(emoji)
            Text("\(count)")
                .font(.caption)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
        .foregroundColor(.white)
    }
}

// MARK: - Empty Feed View

struct EmptyFeedView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "music.note.list")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Activity Yet")
                .font(.title2)
                .bold()
                .foregroundColor(.white)
            
            Text("Follow friends to see what they're listening to!")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            NavigationLink(destination: DiscoverView()) {
                Text("Find Friends")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.purple)
                    .cornerRadius(12)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NowPlayingView(sessions: [.mockLive, .mock])
        .preferredColorScheme(.dark)
}

