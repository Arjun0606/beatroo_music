//
//  BackgroundSyncManager.swift
//  Beatroo
//
//  Manages background sync of listening data
//

import Foundation
import BackgroundTasks

class BackgroundSyncManager: ObservableObject {
    static let shared = BackgroundSyncManager()
    
    @Published var lastSyncDate: Date?
    @Published var isSyncing: Bool = false
    
    private let syncTaskIdentifier = "com.beatroo.sync"
    private let syncInterval: TimeInterval = 3600 // 1 hour
    
    private init() {
        loadLastSyncDate()
    }
    
    func configure() {
        registerBackgroundTasks()
        scheduleNextSync()
    }
    
    // MARK: - Register Background Tasks
    
    private func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: syncTaskIdentifier, using: nil) { task in
            self.handleBackgroundSync(task: task as! BGAppRefreshTask)
        }
        
        print("✅ Background sync task registered")
    }
    
    // MARK: - Schedule Background Sync
    
    func scheduleNextSync() {
        let request = BGAppRefreshTaskRequest(identifier: syncTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: syncInterval)
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("✅ Next sync scheduled for \(request.earliestBeginDate!)")
        } catch {
            print("❌ Failed to schedule background sync: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Handle Background Sync
    
    private func handleBackgroundSync(task: BGAppRefreshTask) {
        print("🔄 Background sync started")
        
        // Schedule next sync
        scheduleNextSync()
        
        // Create task with expiration handler
        task.expirationHandler = {
            print("⏰ Background sync expired")
            self.isSyncing = false
        }
        
        // Perform sync
        Task {
            do {
                try await performSync()
                task.setTaskCompleted(success: true)
                print("✅ Background sync completed")
            } catch {
                print("❌ Background sync failed: \(error.localizedDescription)")
                task.setTaskCompleted(success: false)
            }
        }
    }
    
    // MARK: - Manual Sync
    
    func syncNow() async throws {
        guard !isSyncing else {
            print("⚠️ Sync already in progress")
            return
        }
        
        await MainActor.run {
            isSyncing = true
        }
        
        do {
            try await performSync()
            
            await MainActor.run {
                isSyncing = false
            }
        } catch {
            await MainActor.run {
                isSyncing = false
            }
            throw error
        }
    }
    
    // MARK: - Perform Sync
    
    private func performSync() async throws {
        print("🔄 Starting music sync...")
        
        var allSessions: [ListeningSession] = []
        
        // 1. Sync Spotify
        if SpotifyManager.shared.isConnected {
            do {
                let spotifySessions = try await SpotifyManager.shared.fetchRecentlyPlayed()
                allSessions.append(contentsOf: spotifySessions)
                print("✅ Synced \(spotifySessions.count) Spotify tracks")
            } catch {
                print("❌ Spotify sync failed: \(error.localizedDescription)")
            }
        }
        
        // 2. Sync Apple Music
        if AppleMusicManager.shared.isConnected {
            do {
                let appleMusicSessions = try await AppleMusicManager.shared.fetchRecentlyPlayed()
                allSessions.append(contentsOf: appleMusicSessions)
                print("✅ Synced \(appleMusicSessions.count) Apple Music tracks")
            } catch {
                print("❌ Apple Music sync failed: \(error.localizedDescription)")
            }
        }
        
        // 3. Deduplicate tracks (same song from both services)
        let uniqueSessions = deduplicateSessions(allSessions)
        
        // 4. Save to Firestore
        for session in uniqueSessions {
            do {
                try await FirestoreManager.shared.saveListeningSession(session)
            } catch {
                print("❌ Failed to save session: \(error.localizedDescription)")
            }
        }
        
        // 5. Update user stats
        guard let user = UserManager.shared.currentUser else { return }
        
        let totalDuration = uniqueSessions.reduce(0) { $0 + $1.duration }
        try await UserManager.shared.updateListeningStats(duration: totalDuration)
        
        // 6. Check for achievements
        await AchievementManager.shared.checkAllAchievements()
        
        // 7. Update last sync date
        await MainActor.run {
            self.lastSyncDate = Date()
        }
        saveLastSyncDate()
        
        print("✅ Sync completed: \(uniqueSessions.count) tracks synced")
    }
    
    // MARK: - Deduplication
    
    private func deduplicateSessions(_ sessions: [ListeningSession]) -> [ListeningSession] {
        var uniqueSessions: [ListeningSession] = []
        var seenTracks: Set<String> = []
        
        for session in sessions.sorted(by: { $0.playedAt > $1.playedAt }) {
            let key = "\(session.trackName)_\(session.artistName)_\(Int(session.playedAt.timeIntervalSince1970 / 60))"
            
            if !seenTracks.contains(key) {
                seenTracks.insert(key)
                uniqueSessions.append(session)
            }
        }
        
        return uniqueSessions
    }
    
    // MARK: - Check If Sync Needed
    
    func shouldSync() -> Bool {
        guard let lastSync = lastSyncDate else {
            return true // Never synced before
        }
        
        let timeSinceLastSync = Date().timeIntervalSince(lastSync)
        return timeSinceLastSync >= syncInterval
    }
    
    // MARK: - Persistence
    
    private func saveLastSyncDate() {
        UserDefaults.standard.set(lastSyncDate, forKey: "lastSyncDate")
    }
    
    private func loadLastSyncDate() {
        lastSyncDate = UserDefaults.standard.object(forKey: "lastSyncDate") as? Date
    }
}

