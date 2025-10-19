//
//  SpotifyManager.swift
//  Beatroo
//
//  Manages Spotify API integration and OAuth
//

import Foundation

class SpotifyManager: ObservableObject {
    static let shared = SpotifyManager()
    
    @Published var isConnected: Bool = false
    @Published var isAuthorizing: Bool = false
    
    // Spotify API Configuration
    private let clientID = "YOUR_SPOTIFY_CLIENT_ID" // Replace with actual
    private let clientSecret = "YOUR_SPOTIFY_CLIENT_SECRET" // Replace with actual
    private let redirectURI = "beatroo://spotify-callback"
    private let scopes = "user-read-recently-played user-top-read user-read-playback-state"
    
    // Auth tokens
    private var accessToken: String?
    private var refreshToken: String?
    private var tokenExpirationDate: Date?
    
    private init() {
        loadStoredTokens()
    }
    
    // MARK: - Authentication
    
    func authorize() {
        isAuthorizing = true
        
        // Build authorization URL
        var components = URLComponents(string: "https://accounts.spotify.com/authorize")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "scope", value: scopes),
            URLQueryItem(name: "show_dialog", value: "true")
        ]
        
        guard let url = components?.url else {
            print("❌ Failed to build Spotify auth URL")
            isAuthorizing = false
            return
        }
        
        // Open in Safari/Web
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            print("✅ Opening Spotify authorization...")
        }
    }
    
    func handleCallback(code: String) async {
        do {
            try await exchangeCodeForTokens(code: code)
            
            // Save connection status
            await MainActor.run {
                self.isConnected = true
                self.isAuthorizing = false
            }
            
            // Save to user profile
            if let userID = await getCurrentUserID() {
                try? await UserManager.shared.connectSpotify(userID: userID)
            }
            
            print("✅ Spotify connected successfully")
        } catch {
            print("❌ Spotify auth failed: \(error.localizedDescription)")
            await MainActor.run {
                self.isAuthorizing = false
            }
        }
    }
    
    private func exchangeCodeForTokens(code: String) async throws {
        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": redirectURI,
            "client_id": clientID,
            "client_secret": clientSecret
        ]
        
        request.httpBody = body.percentEncoded()
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw SpotifyError.authFailed
        }
        
        let tokenResponse = try JSONDecoder().decode(SpotifyTokenResponse.self, from: data)
        
        // Store tokens
        accessToken = tokenResponse.access_token
        refreshToken = tokenResponse.refresh_token
        tokenExpirationDate = Date().addingTimeInterval(TimeInterval(tokenResponse.expires_in))
        
        saveTokens()
    }
    
    func refreshAccessToken() async throws {
        guard let refreshToken = refreshToken else {
            throw SpotifyError.noRefreshToken
        }
        
        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "grant_type": "refresh_token",
            "refresh_token": refreshToken,
            "client_id": clientID,
            "client_secret": clientSecret
        ]
        
        request.httpBody = body.percentEncoded()
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let tokenResponse = try JSONDecoder().decode(SpotifyTokenResponse.self, from: data)
        
        accessToken = tokenResponse.access_token
        tokenExpirationDate = Date().addingTimeInterval(TimeInterval(tokenResponse.expires_in))
        
        saveTokens()
        print("✅ Spotify token refreshed")
    }
    
    // MARK: - Fetch Recently Played
    
    func fetchRecentlyPlayed() async throws -> [ListeningSession] {
        guard isConnected else {
            throw SpotifyError.notConnected
        }
        
        // Check if token needs refresh
        if let expirationDate = tokenExpirationDate, Date() > expirationDate {
            try await refreshAccessToken()
        }
        
        guard let accessToken = accessToken else {
            throw SpotifyError.noAccessToken
        }
        
        // Build request
        var components = URLComponents(string: "https://api.spotify.com/v1/me/player/recently-played")
        components?.queryItems = [
            URLQueryItem(name: "limit", value: "50")
        ]
        
        guard let url = components?.url else {
            throw SpotifyError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw SpotifyError.apiError
        }
        
        // Parse response
        let spotifyResponse = try JSONDecoder().decode(SpotifyRecentlyPlayedResponse.self, from: data)
        
        // Convert to ListeningSession objects
        guard let user = UserManager.shared.currentUser else {
            throw SpotifyError.userNotFound
        }
        
        let sessions = spotifyResponse.items.map { item in
            ListeningSession(
                userID: user.uid,
                username: user.username,
                userAvatarURL: user.avatarURL,
                trackID: item.track.id,
                trackName: item.track.name,
                artistName: item.track.artists.first?.name ?? "Unknown Artist",
                albumName: item.track.album.name,
                duration: item.track.duration_ms / 1000,
                albumArtURL: item.track.album.images.first?.url,
                genre: nil, // Would need additional API call
                platform: .spotify,
                spotifyID: item.track.id,
                appleMusicID: nil,
                spotifyURL: item.track.external_urls.spotify,
                appleMusicURL: nil,
                playedAt: ISO8601DateFormatter().date(from: item.played_at) ?? Date(),
                reactions: ReactionCounts()
            )
        }
        
        print("✅ Fetched \(sessions.count) Spotify tracks")
        return sessions
    }
    
    // MARK: - Get Current User
    
    func getCurrentUserID() async -> String? {
        guard let accessToken = accessToken else { return nil }
        
        do {
            var request = URLRequest(url: URL(string: "https://api.spotify.com/v1/me")!)
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
            
            let (data, _) = try await URLSession.shared.data(for: request)
            let user = try JSONDecoder().decode(SpotifyUser.self, from: data)
            
            return user.id
        } catch {
            print("❌ Failed to get Spotify user ID: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Disconnect
    
    func disconnect() async {
        accessToken = nil
        refreshToken = nil
        tokenExpirationDate = nil
        
        clearStoredTokens()
        
        await MainActor.run {
            isConnected = false
        }
        
        try? await UserManager.shared.disconnectSpotify()
        
        print("✅ Spotify disconnected")
    }
    
    // MARK: - Token Storage
    
    private func saveTokens() {
        UserDefaults.standard.set(accessToken, forKey: "spotify_access_token")
        UserDefaults.standard.set(refreshToken, forKey: "spotify_refresh_token")
        UserDefaults.standard.set(tokenExpirationDate, forKey: "spotify_token_expiration")
    }
    
    private func loadStoredTokens() {
        accessToken = UserDefaults.standard.string(forKey: "spotify_access_token")
        refreshToken = UserDefaults.standard.string(forKey: "spotify_refresh_token")
        tokenExpirationDate = UserDefaults.standard.object(forKey: "spotify_token_expiration") as? Date
        
        isConnected = accessToken != nil
    }
    
    private func clearStoredTokens() {
        UserDefaults.standard.removeObject(forKey: "spotify_access_token")
        UserDefaults.standard.removeObject(forKey: "spotify_refresh_token")
        UserDefaults.standard.removeObject(forKey: "spotify_token_expiration")
    }
}

// MARK: - Spotify Models

struct SpotifyTokenResponse: Codable {
    let access_token: String
    let token_type: String
    let expires_in: Int
    let refresh_token: String?
    let scope: String
}

struct SpotifyRecentlyPlayedResponse: Codable {
    let items: [SpotifyPlayHistoryItem]
}

struct SpotifyPlayHistoryItem: Codable {
    let track: SpotifyTrack
    let played_at: String
}

struct SpotifyTrack: Codable {
    let id: String
    let name: String
    let artists: [SpotifyArtist]
    let album: SpotifyAlbum
    let duration_ms: Int
    let external_urls: SpotifyExternalURLs
}

struct SpotifyArtist: Codable {
    let id: String
    let name: String
}

struct SpotifyAlbum: Codable {
    let id: String
    let name: String
    let images: [SpotifyImage]
}

struct SpotifyImage: Codable {
    let url: String
    let height: Int
    let width: Int
}

struct SpotifyExternalURLs: Codable {
    let spotify: String
}

struct SpotifyUser: Codable {
    let id: String
    let display_name: String?
    let email: String?
}

// MARK: - Spotify Errors

enum SpotifyError: LocalizedError {
    case notConnected
    case authFailed
    case noRefreshToken
    case noAccessToken
    case invalidURL
    case apiError
    case userNotFound
    
    var errorDescription: String? {
        switch self {
        case .notConnected:
            return "Spotify is not connected"
        case .authFailed:
            return "Spotify authorization failed"
        case .noRefreshToken:
            return "No refresh token available"
        case .noAccessToken:
            return "No access token available"
        case .invalidURL:
            return "Invalid Spotify API URL"
        case .apiError:
            return "Spotify API error"
        case .userNotFound:
            return "User not found"
        }
    }
}

// MARK: - Dictionary Extension

extension Dictionary {
    func percentEncoded() -> Data? {
        return map { key, value in
            let escapedKey = "\(key)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            let escapedValue = "\(value)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            return escapedKey + "=" + escapedValue
        }
        .joined(separator: "&")
        .data(using: .utf8)
    }
}

