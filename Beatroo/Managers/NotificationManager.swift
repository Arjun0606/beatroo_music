//
//  NotificationManager.swift
//  Beatroo
//
//  Manages local and push notifications
//

import Foundation
import UserNotifications
import SwiftUI

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var hasPermission: Bool = false
    
    private init() {}
    
    func configure() {
        checkNotificationPermission()
        scheduleDailyReviewNotification()
    }
    
    // MARK: - Permission
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            
            await MainActor.run {
                self.hasPermission = granted
            }
            
            if granted {
                print("✅ Notification permission granted")
            } else {
                print("⚠️ Notification permission denied")
            }
            
            return granted
        } catch {
            print("❌ Failed to request notification permission: \(error.localizedDescription)")
            return false
        }
    }
    
    func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.hasPermission = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // MARK: - Daily Review Notification
    
    func scheduleDailyReviewNotification() {
        guard hasPermission else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "🎵 Time to rate your music!"
        content.body = "You listened to some great songs today. Rate them and earn XP!"
        content.sound = .default
        content.badge = 1
        
        // Schedule for 9:00 PM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 21 // 9 PM
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "dailyReview",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Failed to schedule daily review notification: \(error.localizedDescription)")
            } else {
                print("✅ Daily review notification scheduled for 9:00 PM")
            }
        }
    }
    
    // MARK: - Achievement Notifications
    
    func sendAchievementNotification(_ achievement: Achievement) async {
        guard hasPermission else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "🏆 Achievement Unlocked!"
        content.body = "\(achievement.icon) \(achievement.name) - \(achievement.description)"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "achievement_\(achievement.id)",
            content: content,
            trigger: trigger
        )
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("✅ Achievement notification sent: \(achievement.name)")
        } catch {
            print("❌ Failed to send achievement notification: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Reaction Notifications
    
    func sendReactionNotification(sessionID: String, fromUser: String, reactionType: ReactionType) async {
        guard hasPermission else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "\(reactionType.emoji) New reaction!"
        content.body = "\(fromUser) reacted to your music"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "reaction_\(sessionID)_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("✅ Reaction notification sent")
        } catch {
            print("❌ Failed to send reaction notification: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Level Up Notification
    
    func showLevelUpNotification(level: Int) {
        // This would show an in-app modal
        print("🎉 Level Up! Now level \(level)")
    }
    
    // MARK: - Pro Upgrade Notification
    
    func showProUpgradeNotification() {
        print("⭐ Pro upgrade successful!")
    }
    
    // MARK: - Follower Notifications
    
    func sendNewFollowerNotification(followerUsername: String) async {
        guard hasPermission else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "👋 New follower!"
        content.body = "\(followerUsername) started following you"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "follower_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("✅ Follower notification sent")
        } catch {
            print("❌ Failed to send follower notification: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Streak Reminder
    
    func sendStreakReminderNotification() async {
        guard hasPermission else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "🔥 Don't break your streak!"
        content.body = "Listen to some music to keep your streak alive"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "streakReminder",
            content: content,
            trigger: trigger
        )
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("✅ Streak reminder sent")
        } catch {
            print("❌ Failed to send streak reminder: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Clear Notifications
    
    func clearAllNotifications() {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("✅ All notifications cleared")
    }
    
    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }
}

