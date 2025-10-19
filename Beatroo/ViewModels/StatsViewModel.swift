//
//  StatsViewModel.swift
//  Beatroo
//
//  View model for stats dashboard
//

import Foundation
import SwiftUI

@MainActor
class StatsViewModel: ObservableObject {
    @Published var stats: UserStats?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedPeriod: UserStats.StatsPeriod = .thisMonth
    
    private let firestoreManager = FirestoreManager.shared
    
    // Fetch or calculate stats
    func fetchStats() async {
        isLoading = true
        errorMessage = nil
        
        guard let userID = UserManager.shared.currentUser?.id else {
            errorMessage = "Not signed in"
            isLoading = false
            return
        }
        
        do {
            // Try to fetch pre-calculated stats from Firestore
            if let existingStats = try await firestoreManager.fetchUserStats(
                userID: userID,
                period: selectedPeriod
            ) {
                stats = existingStats
            } else {
                // Calculate stats from listening sessions
                await calculateStats(userID: userID)
            }
            
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    // Calculate stats from listening sessions
    private func calculateStats(userID: String) async {
        do {
            // Get date range based on period
            let (startDate, endDate) = getDateRange(for: selectedPeriod)
            
            // Fetch listening sessions
            let sessions = try await firestoreManager.fetchListeningSessions(
                userID: userID,
                startDate: startDate,
                endDate: endDate
            )
            
            guard !sessions.isEmpty else {
                stats = createEmptyStats(userID: userID)
                return
            }
            
            // Calculate all stats
            let totalListeningTime = calculateTotalListeningTime(sessions: sessions)
            let dayCount = Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 1
            let avgTimePerDay = totalListeningTime / max(dayCount, 1)
            
            let genreBreakdown = calculateGenreBreakdown(sessions: sessions)
            let topArtists = calculateTopArtists(sessions: sessions)
            let topSongs = calculateTopSongs(sessions: sessions)
            let topAlbums = calculateTopAlbums(sessions: sessions)
            let listeningByDay = calculateListeningByDay(sessions: sessions)
            
            // Count unique items
            let uniqueArtists = Set(sessions.map { $0.artistName }).count
            let uniqueSongs = Set(sessions.map { $0.trackID }).count
            let uniqueAlbums = Set(sessions.compactMap { $0.albumName }).count
            let uniqueGenres = Set(sessions.compactMap { $0.genre }).count
            
            let calculatedStats = UserStats(
                userID: userID,
                period: selectedPeriod,
                totalListeningTime: totalListeningTime,
                averageListeningTimePerDay: avgTimePerDay,
                longestSession: sessions.map { $0.duration }.max() ?? 0,
                longestSessionDate: sessions.max(by: { $0.duration < $1.duration })?.timestamp,
                totalSongs: uniqueSongs,
                totalArtists: uniqueArtists,
                totalAlbums: uniqueAlbums,
                totalGenres: uniqueGenres,
                genreBreakdown: genreBreakdown,
                topArtists: topArtists,
                topSongs: topSongs,
                topAlbums: topAlbums,
                listeningByDay: listeningByDay,
                listeningByHour: [],
                calculatedAt: Date()
            )
            
            stats = calculatedStats
            
            // Save to Firestore for future use
            try await firestoreManager.saveUserStats(calculatedStats)
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // Helper functions
    
    private func getDateRange(for period: UserStats.StatsPeriod) -> (Date, Date) {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .thisMonth:
            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            return (start, now)
        case .last30Days:
            let start = calendar.date(byAdding: .day, value: -30, to: now)!
            return (start, now)
        case .allTime:
            // Go back 2 years for "all time"
            let start = calendar.date(byAdding: .year, value: -2, to: now)!
            return (start, now)
        }
    }
    
    private func createEmptyStats(userID: String) -> UserStats {
        UserStats(
            userID: userID,
            period: selectedPeriod,
            totalListeningTime: 0,
            averageListeningTimePerDay: 0,
            longestSession: 0,
            longestSessionDate: nil,
            totalSongs: 0,
            totalArtists: 0,
            totalAlbums: 0,
            totalGenres: 0,
            genreBreakdown: [],
            topArtists: [],
            topSongs: [],
            topAlbums: [],
            listeningByDay: [],
            listeningByHour: [],
            calculatedAt: Date()
        )
    }
    
    private func calculateTotalListeningTime(sessions: [ListeningSession]) -> Int {
        sessions.reduce(0) { $0 + $1.duration }
    }
    
    private func calculateGenreBreakdown(sessions: [ListeningSession]) -> [GenreData] {
        var genreMap: [String: (hours: Double, count: Int)] = [:]
        let totalTime = Double(calculateTotalListeningTime(sessions: sessions))
        
        for session in sessions {
            let genre = session.genre ?? "Unknown"
            let hours = Double(session.duration) / 3600.0
            genreMap[genre, default: (0, 0)].hours += hours
            genreMap[genre, default: (0, 0)].count += 1
        }
        
        return genreMap.map { (key, value) in
            GenreData(
                name: key,
                emoji: getGenreEmoji(key),
                hours: value.hours,
                percentage: Int((value.hours * 3600.0 / totalTime) * 100),
                playCount: value.count
            )
        }
        .sorted { $0.hours > $1.hours }
        .prefix(10)
        .map { $0 }
    }
    
    private func calculateTopArtists(sessions: [ListeningSession]) -> [ArtistData] {
        var artistMap: [String: (hours: Double, count: Int)] = [:]
        
        for session in sessions {
            let hours = Double(session.duration) / 3600.0
            artistMap[session.artistName, default: (0, 0)].hours += hours
            artistMap[session.artistName, default: (0, 0)].count += 1
        }
        
        return artistMap.map { (key, value) in
            ArtistData(
                name: key,
                hours: value.hours,
                playCount: value.count,
                imageURL: nil
            )
        }
        .sorted { $0.hours > $1.hours }
        .prefix(10)
        .map { $0 }
    }
    
    private func calculateTopSongs(sessions: [ListeningSession]) -> [SongData] {
        var songMap: [String: (name: String, artist: String, count: Int, artURL: String?)] = [:]
        
        for session in sessions {
            if songMap[session.trackID] == nil {
                songMap[session.trackID] = (session.trackName, session.artistName, 1, session.albumArtURL)
            } else {
                songMap[session.trackID]?.count += 1
            }
        }
        
        return songMap.map { (_, value) in
            SongData(
                name: value.name,
                artistName: value.artist,
                playCount: value.count,
                albumArtURL: value.artURL
            )
        }
        .sorted { $0.playCount > $1.playCount }
        .prefix(10)
        .map { $0 }
    }
    
    private func calculateTopAlbums(sessions: [ListeningSession]) -> [AlbumData] {
        var albumMap: [String: (name: String, artist: String, hours: Double, count: Int, artURL: String?)] = [:]
        
        for session in sessions {
            guard let albumName = session.albumName else { continue }
            let hours = Double(session.duration) / 3600.0
            
            if albumMap[albumName] == nil {
                albumMap[albumName] = (albumName, session.artistName, hours, 1, session.albumArtURL)
            } else {
                albumMap[albumName]?.hours += hours
                albumMap[albumName]?.count += 1
            }
        }
        
        return albumMap.map { (_, value) in
            AlbumData(
                name: value.name,
                artistName: value.artist,
                hours: value.hours,
                playCount: value.count,
                albumArtURL: value.artURL
            )
        }
        .sorted { $0.hours > $1.hours }
        .prefix(10)
        .map { $0 }
    }
    
    private func calculateListeningByDay(sessions: [ListeningSession]) -> [DayData] {
        var dayMap: [String: (hours: Double, count: Int)] = [:]
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE"
        
        for session in sessions {
            let dayName = dateFormatter.string(from: session.timestamp)
            let hours = Double(session.duration) / 3600.0
            dayMap[dayName, default: (0, 0)].hours += hours
            dayMap[dayName, default: (0, 0)].count += 1
        }
        
        // Return in week order
        let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        return weekdays.compactMap { day in
            guard let data = dayMap[day] else { return nil }
            return DayData(dayName: day, hours: data.hours, playCount: data.count)
        }
    }
    
    private func getGenreEmoji(_ genre: String) -> String {
        let lowercased = genre.lowercased()
        switch lowercased {
        case let g where g.contains("pop"): return "🎸"
        case let g where g.contains("hip") || g.contains("rap"): return "🎤"
        case let g where g.contains("rock"): return "🎺"
        case let g where g.contains("indie"): return "🎹"
        case let g where g.contains("electronic") || g.contains("edm"): return "🎻"
        case let g where g.contains("jazz"): return "🎷"
        case let g where g.contains("country"): return "🪕"
        case let g where g.contains("classical"): return "🎼"
        case let g where g.contains("r&b") || g.contains("soul"): return "💿"
        case let g where g.contains("metal"): return "🎸"
        default: return "🎵"
        }
    }
    
    // Formatted strings for display
    var totalHoursText: String {
        guard let stats = stats else { return "0h" }
        let hours = Double(stats.totalListeningTime) / 3600.0
        return String(format: "%.1fh", hours)
    }
    
    var avgHoursPerDayText: String {
        guard let stats = stats else { return "0h" }
        let hours = Double(stats.averageListeningTimePerDay) / 3600.0
        return String(format: "%.1fh", hours)
    }
}

