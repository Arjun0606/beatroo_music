//
//  UserStats.swift
//  Beatroo
//
//  Model for aggregated user statistics
//

import Foundation
import FirebaseFirestore

struct UserStats: Codable, Identifiable {
    @DocumentID var id: String?
    var userID: String
    var period: StatsPeriod // This month, all time, etc.
    
    // Time-based stats
    var totalListeningTime: Int // seconds
    var averageListeningTimePerDay: Int // seconds
    var longestSession: Int // seconds
    var longestSessionDate: Date?
    
    // Count stats
    var totalSongs: Int
    var totalArtists: Int
    var totalAlbums: Int
    var totalGenres: Int
    
    // Genre breakdown
    var genreBreakdown: [GenreData]
    
    // Top lists
    var topArtists: [ArtistData]
    var topSongs: [SongData]
    var topAlbums: [AlbumData]
    
    // Day of week breakdown
    var listeningByDay: [DayData]
    
    // Time of day breakdown (hour 0-23)
    var listeningByHour: [HourData]
    
    // Timestamp
    var calculatedAt: Date
    
    enum StatsPeriod: String, Codable {
        case thisMonth = "thisMonth"
        case last30Days = "last30Days"
        case allTime = "allTime"
    }
}

struct GenreData: Codable, Identifiable {
    var id = UUID()
    var name: String
    var emoji: String
    var hours: Double
    var percentage: Int
    var playCount: Int
    
    enum CodingKeys: String, CodingKey {
        case name, emoji, hours, percentage, playCount
    }
}

struct ArtistData: Codable, Identifiable {
    var id = UUID()
    var name: String
    var hours: Double
    var playCount: Int
    var imageURL: String?
    
    enum CodingKeys: String, CodingKey {
        case name, hours, playCount, imageURL
    }
}

struct SongData: Codable, Identifiable {
    var id = UUID()
    var name: String
    var artistName: String
    var playCount: Int
    var albumArtURL: String?
    
    enum CodingKeys: String, CodingKey {
        case name, artistName, playCount, albumArtURL
    }
}

struct AlbumData: Codable, Identifiable {
    var id = UUID()
    var name: String
    var artistName: String
    var hours: Double
    var playCount: Int
    var albumArtURL: String?
    
    enum CodingKeys: String, CodingKey {
        case name, artistName, hours, playCount, albumArtURL
    }
}

struct DayData: Codable, Identifiable {
    var id = UUID()
    var dayName: String // "Mon", "Tue", etc.
    var hours: Double
    var playCount: Int
    
    enum CodingKeys: String, CodingKey {
        case dayName, hours, playCount
    }
}

struct HourData: Codable, Identifiable {
    var id = UUID()
    var hour: Int // 0-23
    var playCount: Int
    var hours: Double
    
    enum CodingKeys: String, CodingKey {
        case hour, playCount, hours
    }
}

// MARK: - Firestore extensions
extension UserStats {
    var dictionary: [String: Any] {
        return [
            "userID": userID,
            "period": period.rawValue,
            "totalListeningTime": totalListeningTime,
            "averageListeningTimePerDay": averageListeningTimePerDay,
            "longestSession": longestSession,
            "longestSessionDate": longestSessionDate as Any,
            "totalSongs": totalSongs,
            "totalArtists": totalArtists,
            "totalAlbums": totalAlbums,
            "totalGenres": totalGenres,
            "genreBreakdown": genreBreakdown.map { [
                "name": $0.name,
                "emoji": $0.emoji,
                "hours": $0.hours,
                "percentage": $0.percentage,
                "playCount": $0.playCount
            ]},
            "topArtists": topArtists.map { [
                "name": $0.name,
                "hours": $0.hours,
                "playCount": $0.playCount,
                "imageURL": $0.imageURL as Any
            ]},
            "topSongs": topSongs.map { [
                "name": $0.name,
                "artistName": $0.artistName,
                "playCount": $0.playCount,
                "albumArtURL": $0.albumArtURL as Any
            ]},
            "topAlbums": topAlbums.map { [
                "name": $0.name,
                "artistName": $0.artistName,
                "hours": $0.hours,
                "playCount": $0.playCount,
                "albumArtURL": $0.albumArtURL as Any
            ]},
            "listeningByDay": listeningByDay.map { [
                "dayName": $0.dayName,
                "hours": $0.hours,
                "playCount": $0.playCount
            ]},
            "listeningByHour": listeningByHour.map { [
                "hour": $0.hour,
                "playCount": $0.playCount,
                "hours": $0.hours
            ]},
            "calculatedAt": Timestamp(date: calculatedAt)
        ]
    }
}

// MARK: - Mock data
extension UserStats {
    static var mock: UserStats {
        UserStats(
            id: UUID().uuidString,
            userID: "mock_user_id",
            period: .thisMonth,
            totalListeningTime: 122040, // 33.9 hours
            averageListeningTimePerDay: 5760, // 1.6 hours
            longestSession: 15120, // 4.2 hours
            longestSessionDate: Date(),
            totalSongs: 423,
            totalArtists: 87,
            totalAlbums: 34,
            totalGenres: 8,
            genreBreakdown: [
                GenreData(name: "Pop", emoji: "🎸", hours: 14.2, percentage: 42, playCount: 178),
                GenreData(name: "Hip-Hop", emoji: "🎤", hours: 9.5, percentage: 28, playCount: 118),
                GenreData(name: "Indie", emoji: "🎹", hours: 6.1, percentage: 18, playCount: 76),
                GenreData(name: "Rock", emoji: "🎺", hours: 2.7, percentage: 8, playCount: 34),
                GenreData(name: "Electronic", emoji: "🎻", hours: 1.4, percentage: 4, playCount: 17)
            ],
            topArtists: [
                ArtistData(name: "Taylor Swift", hours: 4.2, playCount: 47, imageURL: nil),
                ArtistData(name: "The Weeknd", hours: 3.1, playCount: 34, imageURL: nil),
                ArtistData(name: "Drake", hours: 2.8, playCount: 29, imageURL: nil)
            ],
            topSongs: [
                SongData(name: "Anti-Hero", artistName: "Taylor Swift", playCount: 89, albumArtURL: nil),
                SongData(name: "Blinding Lights", artistName: "The Weeknd", playCount: 67, albumArtURL: nil),
                SongData(name: "As It Was", artistName: "Harry Styles", playCount: 54, albumArtURL: nil)
            ],
            topAlbums: [
                AlbumData(name: "Midnights", artistName: "Taylor Swift", hours: 12.3, playCount: 134, albumArtURL: nil),
                AlbumData(name: "After Hours", artistName: "The Weeknd", hours: 8.7, playCount: 98, albumArtURL: nil)
            ],
            listeningByDay: [
                DayData(dayName: "Mon", hours: 4.2, playCount: 58),
                DayData(dayName: "Tue", hours: 2.1, playCount: 29),
                DayData(dayName: "Wed", hours: 5.3, playCount: 73),
                DayData(dayName: "Thu", hours: 3.8, playCount: 52),
                DayData(dayName: "Fri", hours: 6.1, playCount: 84),
                DayData(dayName: "Sat", hours: 7.2, playCount: 99),
                DayData(dayName: "Sun", hours: 5.2, playCount: 72)
            ],
            listeningByHour: [],
            calculatedAt: Date()
        )
    }
}

