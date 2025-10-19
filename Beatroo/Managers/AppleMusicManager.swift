//
//  AppleMusicManager.swift
//  Beatroo
//
//  Manages Apple Music integration via MusicKit
//

import Foundation
import MusicKit

class AppleMusicManager: ObservableObject {
    static let shared = AppleMusicManager()
    
    @Published var isConnected: Bool = false
    @Published var isAuthorizing: Bool = false
    @Published var authorizationStatus: MusicAuthorization.Status = .notDetermined
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    
    func checkAuthorizationStatus() {
        authorizationStatus = MusicAuthorization.currentStatus
        isConnected = authorizationStatus == .authorized
    }
    
    func requestAuthorization() async {
        isAuthorizing = true
        
        let status = await MusicAuthorization.request()
        
        await MainActor.run {
            self.authorizationStatus = status
            self.isConnected = status == .authorized
            self.isAuthorizing = false
        }
        
        if status == .authorized {
            // Save connection to user profile
            if let userID = await getCurrentUserID() {
                try? await UserManager.shared.connectAppleMusic(userID: userID)
            }
            print("✅ Apple Music authorized")
        } else {
            print("⚠️ Apple Music authorization denied")
        }
    }
    
    // MARK: - Fetch Recently Played
    
    func fetchRecentlyPlayed() async throws -> [ListeningSession] {
        guard isConnected else {
            throw AppleMusicError.notAuthorized
        }
        
        guard let user = UserManager.shared.currentUser else {
            throw AppleMusicError.userNotFound
        }
        
        // Fetch recently played tracks
        var request = MusicRecentlyPlayedRequest()
        request.limit = 50
        
        let response = try await request.response()
        
        // Convert to ListeningSession objects
        let sessions = response.items.compactMap { item -> ListeningSession? in
            guard let song = item as? Song else { return nil }
            
            return ListeningSession(
                userID: user.uid,
                username: user.username,
                userAvatarURL: user.avatarURL,
                trackID: song.id.rawValue,
                trackName: song.title,
                artistName: song.artistName,
                albumName: song.albumTitle ?? "",
                duration: Int(song.duration ?? 0),
                albumArtURL: song.artwork?.url(width: 300, height: 300)?.absoluteString,
                genre: song.genreNames.first,
                platform: .appleMusic,
                spotifyID: nil,
                appleMusicID: song.id.rawValue,
                spotifyURL: nil,
                appleMusicURL: song.url?.absoluteString,
                playedAt: Date(), // Apple Music doesn't provide exact play time in history
                reactions: ReactionCounts()
            )
        }
        
        print("✅ Fetched \(sessions.count) Apple Music tracks")
        return sessions
    }
    
    // MARK: - Get Current User
    
    func getCurrentUserID() async -> String? {
        // Apple Music doesn't have a user ID in the same way Spotify does
        // We'll use a generated ID or the device's identifierForVendor
        return UIDevice.current.identifierForVendor?.uuidString
    }
    
    // MARK: - Disconnect
    
    func disconnect() async {
        await MainActor.run {
            isConnected = false
        }
        
        try? await UserManager.shared.disconnectAppleMusic()
        
        print("✅ Apple Music disconnected")
    }
    
    // MARK: - Search for Songs
    
    func searchSong(title: String, artist: String) async throws -> Song? {
        guard isConnected else {
            throw AppleMusicError.notAuthorized
        }
        
        var searchRequest = MusicCatalogSearchRequest(term: "\(title) \(artist)", types: [Song.self])
        searchRequest.limit = 1
        
        let response = try await searchRequest.response()
        
        return response.songs.first
    }
}

// MARK: - Apple Music Errors

enum AppleMusicError: LocalizedError {
    case notAuthorized
    case userNotFound
    case apiError
    case songNotFound
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Apple Music is not authorized"
        case .userNotFound:
            return "User not found"
        case .apiError:
            return "Apple Music API error"
        case .songNotFound:
            return "Song not found"
        }
    }
}

