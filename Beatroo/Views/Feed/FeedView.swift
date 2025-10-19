//
//  FeedView.swift
//  Beatroo
//
//  Main feed with Now Playing, Activity, and Leaderboards tabs
//

import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @StateObject private var adManager = AdManager.shared
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Segmented control
                Picker("", selection: $selectedTab) {
                    Text("🔴 NOW PLAYING").tag(0)
                    Text("📊 Activity").tag(1)
                    Text("🏆 Leaderboards").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Content based on selected tab
                if selectedTab == 0 {
                    NowPlayingView(sessions: viewModel.sessions)
                } else if selectedTab == 1 {
                    ActivityFeedView()
                } else {
                    LeaderboardsView()
                }
                
                // Banner ad at bottom (free users only)
                if adManager.showAds {
                    BannerAdView()
                }
            }
            .navigationTitle("Beatroo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { viewModel.refresh() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .onAppear {
            viewModel.startAutoRefresh()
        }
        .onDisappear {
            viewModel.stopAutoRefresh()
        }
    }
}

// MARK: - Feed ViewModel

class FeedViewModel: ObservableObject {
    @Published var sessions: [ListeningSession] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private var refreshTimer: Timer?
    
    func startAutoRefresh() {
        // Refresh immediately
        refresh()
        
        // Then refresh every 30 seconds
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.refresh()
        }
    }
    
    func stopAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
    
    func refresh() {
        Task {
            await loadSessions()
        }
    }
    
    @MainActor
    func loadSessions() async {
        guard let user = UserManager.shared.currentUser else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Get following user IDs
            let followingIDs = user.following
            
            guard !followingIDs.isEmpty else {
                sessions = []
                isLoading = false
                return
            }
            
            // Fetch recent sessions from followed users
            let fetchedSessions = try await FirestoreManager.shared.fetchRecentListeningSessions(
                userIDs: followingIDs,
                limit: 50
            )
            
            sessions = fetchedSessions
            isLoading = false
            
            print("✅ Loaded \(sessions.count) sessions")
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            print("❌ Failed to load sessions: \(error.localizedDescription)")
        }
    }
}

#Preview {
    FeedView()
}

