//
//  DailyReviewViewModel.swift
//  Beatroo
//
//  View model for daily review system
//

import Foundation
import SwiftUI

@MainActor
class DailyReviewViewModel: ObservableObject {
    @Published var todaysSongs: [ListeningSession] = []
    @Published var ratings: [String: Int] = [:] // trackID -> rating
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showingXPAnimation = false
    @Published var xpEarned = 0
    
    private let firestoreManager = FirestoreManager.shared
    private let xpManager = XPManager.shared
    
    // Fetch today's listened songs
    func fetchTodaysSongs() async {
        isLoading = true
        errorMessage = nil
        
        guard let userID = UserManager.shared.currentUser?.id else {
            errorMessage = "Not signed in"
            isLoading = false
            return
        }
        
        do {
            // Get today's start (midnight)
            let calendar = Calendar.current
            let startOfDay = calendar.startOfDay(for: Date())
            
            // Fetch sessions from Firestore
            todaysSongs = try await firestoreManager.fetchListeningSessions(
                userID: userID,
                startDate: startOfDay,
                endDate: Date()
            )
            
            // Remove duplicates by trackID
            var seen = Set<String>()
            todaysSongs = todaysSongs.filter { session in
                if seen.contains(session.trackID) {
                    return false
                } else {
                    seen.insert(session.trackID)
                    return true
                }
            }
            
            // Sort by timestamp (newest first)
            todaysSongs.sort { $0.timestamp > $1.timestamp }
            
            // Load existing ratings
            await loadExistingRatings()
            
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    // Load existing ratings for today's songs
    private func loadExistingRatings() async {
        guard let userID = UserManager.shared.currentUser?.id else { return }
        
        for song in todaysSongs {
            do {
                if let rating = try await firestoreManager.getUserRating(
                    userID: userID,
                    trackID: song.trackID
                ) {
                    ratings[song.trackID] = rating.stars
                }
            } catch {
                // Continue if rating doesn't exist
                continue
            }
        }
    }
    
    // Submit a rating
    func submitRating(for session: ListeningSession, stars: Int) async {
        guard let userID = UserManager.shared.currentUser?.id else { return }
        
        let rating = Rating(
            userID: userID,
            trackID: session.trackID,
            trackName: session.trackName,
            artistName: session.artistName,
            albumName: session.albumName,
            albumArtURL: session.albumArtURL,
            stars: stars,
            timestamp: Date()
        )
        
        do {
            try await firestoreManager.saveRating(rating)
            ratings[session.trackID] = stars
            
            // Award XP
            let xp = rating.xpEarned
            try await xpManager.addXP(amount: xp, reason: "Rated \"\(session.trackName)\"")
            
            // Show animation
            xpEarned = xp
            showingXPAnimation = true
            
            // Hide animation after 2 seconds
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            showingXPAnimation = false
            
            // Check for achievements
            await checkRatingAchievements()
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // Check rating-related achievements
    private func checkRatingAchievements() async {
        // This will be called by AchievementManager
        // Examples: "Rate 10 songs", "Rate 100 songs", "5-star streak"
        // Implementation in AchievementManager.swift
    }
    
    // Get unrated songs count
    var unratedCount: Int {
        todaysSongs.filter { ratings[$0.trackID] == nil }.count
    }
    
    // Get rated songs count
    var ratedCount: Int {
        todaysSongs.filter { ratings[$0.trackID] != nil }.count
    }
    
    // Get average rating
    var averageRating: Double {
        let rated = ratings.values.map { Double($0) }
        guard !rated.isEmpty else { return 0 }
        return rated.reduce(0, +) / Double(rated.count)
    }
}

