//
//  Achievement.swift
//  Beatroo
//
//  Model for achievements and gamification
//

import Foundation
import FirebaseFirestore

struct Achievement: Codable, Identifiable {
    var id: String // Unique achievement ID
    var name: String
    var description: String
    var icon: String // Emoji
    var xpReward: Int
    var category: AchievementCategory
    var condition: AchievementCondition
    var isSecret: Bool // Hidden until unlocked
    
    enum AchievementCategory: String, Codable {
        case listening = "listening"
        case artists = "artists"
        case ratings = "ratings"
        case social = "social"
        case streaks = "streaks"
        
        var displayName: String {
            return rawValue.capitalized
        }
    }
}

// Achievement condition types
enum AchievementCondition: Codable, Equatable {
    case listeningSessions(count: Int)
    case listeningTime(hours: Int)
    case genresListened(count: Int)
    case listenAtTime(hour: Int)
    case weekendListening(hours: Int)
    case genreDominance(percentage: Int)
    case fullAlbum
    case repeatSong(times: Int)
    case singleSession(hours: Int)
    case listenOnDay(weekday: Int)
    case allSeasons
    case artistPlays(count: Int)
    case uniqueArtists(count: Int)
    case firstArtist
    case monthlyDiscoveries(count: Int)
    case smallArtist
    case earlyAdopter(months: Int)
    case topArtistStreak(months: Int)
    case featuredArtists(count: Int)
    case soloArtists(count: Int)
    case bands(count: Int)
    case artistCountries(count: Int)
    case decades(count: Int)
    case ratings(count: Int)
    case fiveStarRatings(count: Int)
    case oneStarRatings(count: Int)
    case allRatingsUsed
    case dailyRating(days: Int)
    case reactionsReceived(count: Int)
    case controversialRating
    case ratingStreak(count: Int)
    case following(count: Int)
    case followers(count: Int)
    case reactionsGiven(count: Int)
    case specificReaction(type: ReactionType, count: Int)
    case specificReactionReceived(type: ReactionType, count: Int)
    case compatibility(percentage: Int)
    case sharesCount(count: Int)
    case dailyReactions(uniqueUsers: Int)
    case streak(days: Int)
    case streakComeback
}

// User's unlocked achievement
struct UnlockedAchievement: Codable, Identifiable {
    @DocumentID var id: String?
    var achievementID: String
    var userID: String
    var unlockedAt: Date
    var xpAwarded: Int
}

// MARK: - All Achievements Definition
class AchievementLibrary {
    static let all: [Achievement] = [
        // LISTENING ACHIEVEMENTS (20)
        Achievement(
            id: "first_listen",
            name: "First Listen",
            description: "Play your first song",
            icon: "🎵",
            xpReward: 50,
            category: .listening,
            condition: .listeningSessions(count: 1),
            isSecret: false
        ),
        Achievement(
            id: "century_club",
            name: "Century Club",
            description: "Listen to 100 songs",
            icon: "💯",
            xpReward: 100,
            category: .listening,
            condition: .listeningSessions(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "thousand_songs",
            name: "Thousand Songs",
            description: "Listen to 1,000 songs",
            icon: "🎶",
            xpReward: 200,
            category: .listening,
            condition: .listeningSessions(count: 1000),
            isSecret: false
        ),
        Achievement(
            id: "ten_thousand",
            name: "Ten Thousand",
            description: "Listen to 10,000 songs",
            icon: "💎",
            xpReward: 500,
            category: .listening,
            condition: .listeningSessions(count: 10000),
            isSecret: false
        ),
        Achievement(
            id: "marathon",
            name: "Marathon Runner",
            description: "Listen for 24 hours total",
            icon: "🏃",
            xpReward: 200,
            category: .listening,
            condition: .listeningTime(hours: 24),
            isSecret: false
        ),
        Achievement(
            id: "hundred_hours",
            name: "Hundred Hours",
            description: "Listen for 100 hours total",
            icon: "⏰",
            xpReward: 300,
            category: .listening,
            condition: .listeningTime(hours: 100),
            isSecret: false
        ),
        Achievement(
            id: "thousand_hours",
            name: "Thousand Hours",
            description: "Listen for 1,000 hours total",
            icon: "⏳",
            xpReward: 1000,
            category: .listening,
            condition: .listeningTime(hours: 1000),
            isSecret: false
        ),
        Achievement(
            id: "night_owl",
            name: "Night Owl",
            description: "Listen to music at 3 AM",
            icon: "🦉",
            xpReward: 50,
            category: .listening,
            condition: .listenAtTime(hour: 3),
            isSecret: true
        ),
        Achievement(
            id: "early_bird",
            name: "Early Bird",
            description: "Listen to music at 6 AM",
            icon: "🐦",
            xpReward: 50,
            category: .listening,
            condition: .listenAtTime(hour: 6),
            isSecret: true
        ),
        Achievement(
            id: "weekend_warrior",
            name: "Weekend Warrior",
            description: "Listen for 20 hours on a weekend",
            icon: "⚔️",
            xpReward: 150,
            category: .listening,
            condition: .weekendListening(hours: 20),
            isSecret: false
        ),
        Achievement(
            id: "genre_tourist",
            name: "Genre Tourist",
            description: "Try 5 different genres",
            icon: "🗺️",
            xpReward: 75,
            category: .listening,
            condition: .genresListened(count: 5),
            isSecret: false
        ),
        Achievement(
            id: "genre_explorer",
            name: "Genre Explorer",
            description: "Try 20 different genres",
            icon: "🧭",
            xpReward: 150,
            category: .listening,
            condition: .genresListened(count: 20),
            isSecret: false
        ),
        Achievement(
            id: "musical_omnivore",
            name: "Musical Omnivore",
            description: "Listen to all major genres",
            icon: "🌍",
            xpReward: 300,
            category: .listening,
            condition: .genresListened(count: 50),
            isSecret: false
        ),
        Achievement(
            id: "genre_purist",
            name: "Genre Purist",
            description: "Listen to 95%+ of one genre",
            icon: "⚡",
            xpReward: 100,
            category: .listening,
            condition: .genreDominance(percentage: 95),
            isSecret: true
        ),
        Achievement(
            id: "album_completionist",
            name: "Album Completionist",
            description: "Listen to a full album in one session",
            icon: "💿",
            xpReward: 75,
            category: .listening,
            condition: .fullAlbum,
            isSecret: false
        ),
        Achievement(
            id: "repeat_offender",
            name: "Repeat Offender",
            description: "Listen to the same song 10 times in a day",
            icon: "🔁",
            xpReward: 50,
            category: .listening,
            condition: .repeatSong(times: 10),
            isSecret: true
        ),
        Achievement(
            id: "long_session",
            name: "Music Marathon",
            description: "Listen for 6 hours straight",
            icon: "🏃‍♂️",
            xpReward: 150,
            category: .listening,
            condition: .singleSession(hours: 6),
            isSecret: false
        ),
        Achievement(
            id: "midweek_listener",
            name: "Midweek Listener",
            description: "Listen on Wednesday (hump day!)",
            icon: "🐪",
            xpReward: 25,
            category: .listening,
            condition: .listenOnDay(weekday: 4),
            isSecret: true
        ),
        Achievement(
            id: "seasonal_explorer",
            name: "Seasonal Explorer",
            description: "Listen to music in all 4 seasons",
            icon: "🍂",
            xpReward: 200,
            category: .listening,
            condition: .allSeasons,
            isSecret: false
        ),
        Achievement(
            id: "daily_driver",
            name: "Daily Driver",
            description: "Listen to music every day for a week",
            icon: "🚗",
            xpReward: 100,
            category: .listening,
            condition: .streak(days: 7),
            isSecret: false
        ),
        
        // ARTIST ACHIEVEMENTS (15)
        Achievement(
            id: "fan_club",
            name: "Fan Club",
            description: "Listen to one artist 10 times",
            icon: "🎤",
            xpReward: 50,
            category: .artists,
            condition: .artistPlays(count: 10),
            isSecret: false
        ),
        Achievement(
            id: "superfan",
            name: "Superfan",
            description: "Listen to one artist 50 times",
            icon: "⭐",
            xpReward: 100,
            category: .artists,
            condition: .artistPlays(count: 50),
            isSecret: false
        ),
        Achievement(
            id: "hyperfan",
            name: "Hyperfan",
            description: "Listen to one artist 100 times",
            icon: "🌟",
            xpReward: 200,
            category: .artists,
            condition: .artistPlays(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "hipster",
            name: "Hipster",
            description: "Discover an artist with <1K followers",
            icon: "🕶️",
            xpReward: 150,
            category: .artists,
            condition: .smallArtist,
            isSecret: true
        ),
        Achievement(
            id: "trendsetter",
            name: "Trendsetter",
            description: "Discover an artist 3 months before they blow up",
            icon: "📈",
            xpReward: 200,
            category: .artists,
            condition: .earlyAdopter(months: 3),
            isSecret: true
        ),
        Achievement(
            id: "loyalist",
            name: "Loyalist",
            description: "Have the same #1 artist for 3 months",
            icon: "💙",
            xpReward: 150,
            category: .artists,
            condition: .topArtistStreak(months: 3),
            isSecret: false
        ),
        Achievement(
            id: "diverse_taste",
            name: "Diverse Taste",
            description: "Listen to 100 different artists",
            icon: "🎨",
            xpReward: 100,
            category: .artists,
            condition: .uniqueArtists(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "thousand_artists",
            name: "Thousand Artists",
            description: "Listen to 1,000 different artists",
            icon: "🎭",
            xpReward: 300,
            category: .artists,
            condition: .uniqueArtists(count: 1000),
            isSecret: false
        ),
        Achievement(
            id: "new_discovery",
            name: "New Discovery",
            description: "Listen to a new artist for the first time",
            icon: "🔍",
            xpReward: 50,
            category: .artists,
            condition: .firstArtist,
            isSecret: false
        ),
        Achievement(
            id: "artist_explorer",
            name: "Artist Explorer",
            description: "Discover 10 new artists in a month",
            icon: "🧭",
            xpReward: 100,
            category: .artists,
            condition: .monthlyDiscoveries(count: 10),
            isSecret: false
        ),
        Achievement(
            id: "feature_fan",
            name: "Feature Fan",
            description: "Listen to 10 songs with featured artists",
            icon: "🤝",
            xpReward: 75,
            category: .artists,
            condition: .featuredArtists(count: 10),
            isSecret: false
        ),
        Achievement(
            id: "solo_supporter",
            name: "Solo Supporter",
            description: "Listen to 10 solo artists",
            icon: "🎙️",
            xpReward: 75,
            category: .artists,
            condition: .soloArtists(count: 10),
            isSecret: false
        ),
        Achievement(
            id: "band_lover",
            name: "Band Lover",
            description: "Listen to 10 bands/groups",
            icon: "🎸",
            xpReward: 75,
            category: .artists,
            condition: .bands(count: 10),
            isSecret: false
        ),
        Achievement(
            id: "international_taste",
            name: "International Taste",
            description: "Listen to artists from 10 countries",
            icon: "🌍",
            xpReward: 150,
            category: .artists,
            condition: .artistCountries(count: 10),
            isSecret: false
        ),
        Achievement(
            id: "decade_hopper",
            name: "Decade Hopper",
            description: "Listen to music from 5 different decades",
            icon: "⏰",
            xpReward: 100,
            category: .artists,
            condition: .decades(count: 5),
            isSecret: false
        ),
        
        // RATING ACHIEVEMENTS (10)
        Achievement(
            id: "first_rate",
            name: "First Rating",
            description: "Rate your first song",
            icon: "⭐",
            xpReward: 25,
            category: .ratings,
            condition: .ratings(count: 1),
            isSecret: false
        ),
        Achievement(
            id: "critic",
            name: "Critic",
            description: "Rate 100 songs",
            icon: "📝",
            xpReward: 100,
            category: .ratings,
            condition: .ratings(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "expert_reviewer",
            name: "Expert Reviewer",
            description: "Rate 500 songs",
            icon: "🎯",
            xpReward: 200,
            category: .ratings,
            condition: .ratings(count: 500),
            isSecret: false
        ),
        Achievement(
            id: "five_star_giver",
            name: "Five Star Giver",
            description: "Give 100 five-star ratings",
            icon: "🌟",
            xpReward: 100,
            category: .ratings,
            condition: .fiveStarRatings(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "harsh_critic",
            name: "Harsh Critic",
            description: "Give 10 one-star ratings",
            icon: "💀",
            xpReward: 50,
            category: .ratings,
            condition: .oneStarRatings(count: 10),
            isSecret: true
        ),
        Achievement(
            id: "balanced_rater",
            name: "Balanced Rater",
            description: "Use all star ratings (1-5)",
            icon: "⚖️",
            xpReward: 75,
            category: .ratings,
            condition: .allRatingsUsed,
            isSecret: false
        ),
        Achievement(
            id: "daily_rater",
            name: "Daily Rater",
            description: "Rate at least one song every day for a week",
            icon: "📅",
            xpReward: 100,
            category: .ratings,
            condition: .dailyRating(days: 7),
            isSecret: false
        ),
        Achievement(
            id: "taste_maker",
            name: "Taste Maker",
            description: "Have 100 people react to your ratings",
            icon: "👑",
            xpReward: 200,
            category: .ratings,
            condition: .reactionsReceived(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "controversial",
            name: "Controversial",
            description: "Rate a popular song 1 star",
            icon: "⚡",
            xpReward: 50,
            category: .ratings,
            condition: .controversialRating,
            isSecret: true
        ),
        Achievement(
            id: "rate_streak",
            name: "Rating Streak",
            description: "Rate 10 songs in a row",
            icon: "🔥",
            xpReward: 75,
            category: .ratings,
            condition: .ratingStreak(count: 10),
            isSecret: false
        ),
        
        // SOCIAL ACHIEVEMENTS (10)
        Achievement(
            id: "first_friend",
            name: "First Friend",
            description: "Follow your first person",
            icon: "👋",
            xpReward: 25,
            category: .social,
            condition: .following(count: 1),
            isSecret: false
        ),
        Achievement(
            id: "social_butterfly",
            name: "Social Butterfly",
            description: "Follow 50 people",
            icon: "🦋",
            xpReward: 100,
            category: .social,
            condition: .following(count: 50),
            isSecret: false
        ),
        Achievement(
            id: "popular",
            name: "Popular",
            description: "Get 100 followers",
            icon: "🌟",
            xpReward: 150,
            category: .social,
            condition: .followers(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "influencer",
            name: "Influencer",
            description: "Get 1,000 followers",
            icon: "💫",
            xpReward: 500,
            category: .social,
            condition: .followers(count: 1000),
            isSecret: false
        ),
        Achievement(
            id: "reaction_master",
            name: "Reaction Master",
            description: "React to 100 friends' songs",
            icon: "😊",
            xpReward: 100,
            category: .social,
            condition: .reactionsGiven(count: 100),
            isSecret: false
        ),
        Achievement(
            id: "fire_giver",
            name: "Fire Giver",
            description: "Give 100 🔥 reactions",
            icon: "🔥",
            xpReward: 75,
            category: .social,
            condition: .specificReaction(type: .fire, count: 100),
            isSecret: false
        ),
        Achievement(
            id: "vibes_curator",
            name: "Vibes Curator",
            description: "Get 50 🎵 reactions on your listening",
            icon: "🎵",
            xpReward: 100,
            category: .social,
            condition: .specificReactionReceived(type: .music, count: 50),
            isSecret: false
        ),
        Achievement(
            id: "music_twin",
            name: "Music Twin",
            description: "Find someone with 90%+ compatibility",
            icon: "👯",
            xpReward: 150,
            category: .social,
            condition: .compatibility(percentage: 90),
            isSecret: false
        ),
        Achievement(
            id: "share_master",
            name: "Share Master",
            description: "Share 10 wrapped cards",
            icon: "📱",
            xpReward: 100,
            category: .social,
            condition: .sharesCount(count: 10),
            isSecret: false
        ),
        Achievement(
            id: "community_helper",
            name: "Community Helper",
            description: "React to 10 different people's songs in a day",
            icon: "❤️",
            xpReward: 75,
            category: .social,
            condition: .dailyReactions(uniqueUsers: 10),
            isSecret: false
        ),
        
        // STREAK ACHIEVEMENTS (5)
        Achievement(
            id: "week_warrior",
            name: "Week Warrior",
            description: "7-day listening streak",
            icon: "🔥",
            xpReward: 100,
            category: .streaks,
            condition: .streak(days: 7),
            isSecret: false
        ),
        Achievement(
            id: "month_master",
            name: "Month Master",
            description: "30-day listening streak",
            icon: "🔥🔥",
            xpReward: 200,
            category: .streaks,
            condition: .streak(days: 30),
            isSecret: false
        ),
        Achievement(
            id: "hundred_day_streak",
            name: "Hundred Day Streak",
            description: "100-day listening streak",
            icon: "🔥🔥🔥",
            xpReward: 500,
            category: .streaks,
            condition: .streak(days: 100),
            isSecret: false
        ),
        Achievement(
            id: "year_legend",
            name: "Year Legend",
            description: "365-day listening streak",
            icon: "🏆",
            xpReward: 1000,
            category: .streaks,
            condition: .streak(days: 365),
            isSecret: false
        ),
        Achievement(
            id: "comeback_kid",
            name: "Comeback Kid",
            description: "Rebuild a 7-day streak after breaking one",
            icon: "💪",
            xpReward: 100,
            category: .streaks,
            condition: .streakComeback,
            isSecret: true
        )
    ]
    
    static func getAchievement(byID id: String) -> Achievement? {
        return all.first { $0.id == id }
    }
    
    static func getAchievements(byCategory category: Achievement.AchievementCategory) -> [Achievement] {
        return all.filter { $0.category == category }
    }
}

// MARK: - Firestore extensions
extension UnlockedAchievement {
    var dictionary: [String: Any] {
        return [
            "achievementID": achievementID,
            "userID": userID,
            "unlockedAt": Timestamp(date: unlockedAt),
            "xpAwarded": xpAwarded
        ]
    }
}

