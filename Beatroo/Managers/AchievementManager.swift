//
//  AchievementManager.swift
//  Beatroo
//
//  Manages achievement checking, unlocking, and notifications
//

import Foundation
import SwiftUI

class AchievementManager: ObservableObject {
    static let shared = AchievementManager()
    
    @Published var unlockedAchievementIDs: Set<String> = []
    @Published var recentUnlocks: [Achievement] = []
    @Published var showAchievementUnlock: Bool = false
    @Published var currentUnlockingAchievement: Achievement?
    
    private init() {}
    
    // MARK: - Load Unlocked Achievements
    
    func loadUnlockedAchievements(userID: String) async {
        do {
            let unlocked = try await FirestoreManager.shared.fetchUnlockedAchievements(userID: userID)
            
            await MainActor.run {
                self.unlockedAchievementIDs = Set(unlocked.map { $0.achievementID })
            }
            
            print("✅ Loaded \(unlocked.count) unlocked achievements")
        } catch {
            print("❌ Failed to load achievements: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Check All Achievements
    
    func checkAllAchievements() async {
        guard let user = UserManager.shared.currentUser else { return }
        
        for achievement in AchievementLibrary.all {
            // Skip if already unlocked
            if unlockedAchievementIDs.contains(achievement.id) {
                continue
            }
            
            // Check condition
            if await checkCondition(achievement.condition, for: user) {
                await unlockAchievement(achievement)
            }
        }
    }
    
    func checkSpecificAchievement(_ achievementID: String) async {
        guard let user = UserManager.shared.currentUser else { return }
        guard !unlockedAchievementIDs.contains(achievementID) else { return }
        guard let achievement = AchievementLibrary.getAchievement(byID: achievementID) else { return }
        
        if await checkCondition(achievement.condition, for: user) {
            await unlockAchievement(achievement)
        }
    }
    
    // MARK: - Check Conditions
    
    private func checkCondition(_ condition: AchievementCondition, for user: User) async -> Bool {
        switch condition {
        case .listeningSessions(let count):
            return user.totalSessions >= count
            
        case .listeningTime(let hours):
            return (user.totalListeningTime / 3600) >= hours
            
        case .genresListened(let count):
            // Would need to query user's unique genres from listening sessions
            return await checkUniqueGenres(userID: user.uid) >= count
            
        case .listenAtTime(let hour):
            return await checkListenedAtHour(userID: user.uid, hour: hour)
            
        case .weekendListening(let hours):
            return await checkWeekendListening(userID: user.uid) >= hours
            
        case .genreDominance(let percentage):
            return await checkGenreDominance(userID: user.uid, percentage: percentage)
            
        case .fullAlbum:
            return await checkFullAlbumPlayed(userID: user.uid)
            
        case .repeatSong(let times):
            return await checkRepeatSong(userID: user.uid, times: times)
            
        case .singleSession(let hours):
            return await checkLongSession(userID: user.uid, hours: hours)
            
        case .listenOnDay(let weekday):
            return await checkListenedOnDay(userID: user.uid, weekday: weekday)
            
        case .allSeasons:
            return await checkAllSeasons(userID: user.uid)
            
        case .artistPlays(let count):
            return await checkTopArtistPlays(userID: user.uid) >= count
            
        case .uniqueArtists(let count):
            return await checkUniqueArtists(userID: user.uid) >= count
            
        case .firstArtist:
            return user.totalSessions >= 1
            
        case .monthlyDiscoveries(let count):
            return await checkMonthlyNewArtists(userID: user.uid) >= count
            
        case .smallArtist:
            return await checkSmallArtistDiscovery(userID: user.uid)
            
        case .earlyAdopter(let months):
            return await checkEarlyAdopter(userID: user.uid, months: months)
            
        case .topArtistStreak(let months):
            return await checkTopArtistStreak(userID: user.uid, months: months)
            
        case .featuredArtists(let count):
            return await checkFeaturedArtists(userID: user.uid) >= count
            
        case .soloArtists(let count):
            return await checkSoloArtists(userID: user.uid) >= count
            
        case .bands(let count):
            return await checkBands(userID: user.uid) >= count
            
        case .artistCountries(let count):
            return await checkArtistCountries(userID: user.uid) >= count
            
        case .decades(let count):
            return await checkDecades(userID: user.uid) >= count
            
        case .ratings(let count):
            return user.totalRatings >= count
            
        case .fiveStarRatings(let count):
            return await checkFiveStarRatings(userID: user.uid) >= count
            
        case .oneStarRatings(let count):
            return await checkOneStarRatings(userID: user.uid) >= count
            
        case .allRatingsUsed:
            return await checkAllRatingsUsed(userID: user.uid)
            
        case .dailyRating(let days):
            return await checkDailyRatingStreak(userID: user.uid, days: days)
            
        case .reactionsReceived(let count):
            return await checkReactionsReceived(userID: user.uid) >= count
            
        case .controversialRating:
            return await checkControversialRating(userID: user.uid)
            
        case .ratingStreak(let count):
            return await checkRatingStreak(userID: user.uid, count: count)
            
        case .following(let count):
            return user.following.count >= count
            
        case .followers(let count):
            return user.followers.count >= count
            
        case .reactionsGiven(let count):
            return await checkReactionsGiven(userID: user.uid) >= count
            
        case .specificReaction(let type, let count):
            return await checkSpecificReactionsGiven(userID: user.uid, type: type) >= count
            
        case .specificReactionReceived(let type, let count):
            return await checkSpecificReactionsReceived(userID: user.uid, type: type) >= count
            
        case .compatibility(let percentage):
            return await checkHighCompatibility(userID: user.uid, percentage: percentage)
            
        case .sharesCount(let count):
            return await checkSharesCount(userID: user.uid) >= count
            
        case .dailyReactions(let uniqueUsers):
            return await checkDailyReactions(userID: user.uid, uniqueUsers: uniqueUsers)
            
        case .streak(let days):
            return user.currentStreak >= days
            
        case .streakComeback:
            return await checkStreakComeback(userID: user.uid)
        }
    }
    
    // MARK: - Unlock Achievement
    
    func unlockAchievement(_ achievement: Achievement) async {
        guard let user = UserManager.shared.currentUser else { return }
        
        // Add to unlocked set
        await MainActor.run {
            unlockedAchievementIDs.insert(achievement.id)
            recentUnlocks.append(achievement)
        }
        
        // Save to Firestore
        let unlocked = UnlockedAchievement(
            achievementID: achievement.id,
            userID: user.uid,
            unlockedAt: Date(),
            xpAwarded: achievement.xpReward
        )
        
        try? await FirestoreManager.shared.saveUnlockedAchievement(unlocked)
        
        // Award XP
        await XPManager.shared.awardXP(achievement.xpReward, reason: "Achievement: \(achievement.name)")
        
        // Show unlock animation
        await showAchievementUnlockAnimation(achievement)
        
        // Send push notification
        await NotificationManager.shared.sendAchievementNotification(achievement)
        
        print("🏆 Achievement unlocked: \(achievement.name)")
    }
    
    func showAchievementUnlockAnimation(_ achievement: Achievement) async {
        await MainActor.run {
            self.currentUnlockingAchievement = achievement
            self.showAchievementUnlock = true
        }
        
        // Hide after 3 seconds
        try? await Task.sleep(nanoseconds: 3_000_000_000)
        
        await MainActor.run {
            self.showAchievementUnlock = false
            self.currentUnlockingAchievement = nil
        }
    }
    
    // MARK: - Helper Functions (Condition Checking)
    // These would query Firestore for actual data
    
    private func checkUniqueGenres(userID: String) async -> Int {
        // Query distinct genres from user's listening sessions
        return 0 // Placeholder
    }
    
    private func checkListenedAtHour(userID: String, hour: Int) async -> Bool {
        // Check if user has listened at specific hour
        return false // Placeholder
    }
    
    private func checkWeekendListening(userID: String) async -> Int {
        // Calculate total hours listened on weekends
        return 0 // Placeholder
    }
    
    private func checkGenreDominance(userID: String, percentage: Int) async -> Bool {
        // Check if one genre accounts for X% of listening
        return false // Placeholder
    }
    
    private func checkFullAlbumPlayed(userID: String) async -> Bool {
        // Check if user played full album consecutively
        return false // Placeholder
    }
    
    private func checkRepeatSong(userID: String, times: Int) async -> Bool {
        // Check if same song played X times in one day
        return false // Placeholder
    }
    
    private func checkLongSession(userID: String, hours: Int) async -> Bool {
        // Check for long continuous session
        return false // Placeholder
    }
    
    private func checkListenedOnDay(userID: String, weekday: Int) async -> Bool {
        // Check if listened on specific weekday
        return false // Placeholder
    }
    
    private func checkAllSeasons(userID: String) async -> Bool {
        // Check if listened in all 4 seasons
        return false // Placeholder
    }
    
    private func checkTopArtistPlays(userID: String) async -> Int {
        // Get play count of most-played artist
        return 0 // Placeholder
    }
    
    private func checkUniqueArtists(userID: String) async -> Int {
        // Count unique artists
        return 0 // Placeholder
    }
    
    private func checkMonthlyNewArtists(userID: String) async -> Int {
        // Count new artists this month
        return 0 // Placeholder
    }
    
    private func checkSmallArtistDiscovery(userID: String) async -> Bool {
        // Check if discovered artist with <1K followers
        return false // Placeholder
    }
    
    private func checkEarlyAdopter(userID: String, months: Int) async -> Bool {
        // Check if discovered artist before they got popular
        return false // Placeholder
    }
    
    private func checkTopArtistStreak(userID: String, months: Int) async -> Bool {
        // Check same #1 artist for X months
        return false // Placeholder
    }
    
    private func checkFeaturedArtists(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkSoloArtists(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkBands(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkArtistCountries(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkDecades(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkFiveStarRatings(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkOneStarRatings(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkAllRatingsUsed(userID: String) async -> Bool {
        return false // Placeholder
    }
    
    private func checkDailyRatingStreak(userID: String, days: Int) async -> Bool {
        return false // Placeholder
    }
    
    private func checkReactionsReceived(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkControversialRating(userID: String) async -> Bool {
        return false // Placeholder
    }
    
    private func checkRatingStreak(userID: String, count: Int) async -> Bool {
        return false // Placeholder
    }
    
    private func checkReactionsGiven(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkSpecificReactionsGiven(userID: String, type: ReactionType) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkSpecificReactionsReceived(userID: String, type: ReactionType) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkHighCompatibility(userID: String, percentage: Int) async -> Bool {
        return false // Placeholder
    }
    
    private func checkSharesCount(userID: String) async -> Int {
        return 0 // Placeholder
    }
    
    private func checkDailyReactions(userID: String, uniqueUsers: Int) async -> Bool {
        return false // Placeholder
    }
    
    private func checkStreakComeback(userID: String) async -> Bool {
        return false // Placeholder
    }
}

// MARK: - Achievement Unlock View

struct AchievementUnlockView: View {
    let achievement: Achievement
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var offsetY: CGFloat = 50
    
    var body: some View {
        VStack(spacing: 16) {
            Text(achievement.icon)
                .font(.system(size: 60))
                .scaleEffect(scale)
            
            VStack(spacing: 8) {
                Text("ACHIEVEMENT UNLOCKED!")
                    .font(.caption)
                    .bold()
                    .foregroundColor(.yellow)
                
                Text(achievement.name)
                    .font(.title3)
                    .bold()
                    .foregroundColor(.white)
                
                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 4) {
                    Text("+\(achievement.xpReward)")
                        .font(.headline)
                    Text("XP")
                        .font(.subheadline)
                }
                .foregroundColor(.yellow)
            }
        }
        .padding(24)
        .frame(maxWidth: 320)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.95))
                .shadow(color: .yellow.opacity(0.3), radius: 20)
        )
        .scaleEffect(scale)
        .opacity(opacity)
        .offset(y: offsetY)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1
                offsetY = 0
            }
            
            // Pulse animation
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true).delay(0.5)) {
                scale = 1.05
            }
        }
    }
}

