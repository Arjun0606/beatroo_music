//
//  MainTabView.swift
//  Beatroo
//
//  Main tab bar interface with floating action button
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .feed
    @State private var showDailyReview = false
    
    enum Tab {
        case feed
        case discover
        case stats
        case profile
    }
    
    var body: some View {
        ZStack {
            // Main tab view
            TabView(selection: $selectedTab) {
                // Tab 1: Feed (Now Playing, Activity, Leaderboards)
                FeedView()
                    .tabItem {
                        Label("Feed", systemImage: "music.note.list")
                    }
                    .tag(Tab.feed)
                
                // Tab 2: Discover (Find friends, trending music)
                DiscoverView()
                    .tabItem {
                        Label("Discover", systemImage: "sparkles")
                    }
                    .tag(Tab.discover)
                
                // Tab 3: Stats (Your music stats)
                StatsView()
                    .tabItem {
                        Label("Stats", systemImage: "chart.bar.fill")
                    }
                    .tag(Tab.stats)
                
                // Tab 4: Profile
                ProfileView()
                    .tabItem {
                        Label("Profile", systemImage: "person.fill")
                    }
                    .tag(Tab.profile)
            }
            .accentColor(.beatrooPink)
            
            // Floating Action Button (like Instagram's + button)
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    Button(action: { showDailyReview = true }) {
                        ZStack {
                            Circle()
                                .fill(Color.beatrooGradient)
                                .frame(width: 60, height: 60)
                                .shadow(color: Color.beatrooPink.opacity(0.5), radius: 10, x: 0, y: 5)
                            
                            Image(systemName: "star.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 80) // Above tab bar
                }
            }
        }
        .sheet(isPresented: $showDailyReview) {
            DailyReviewView()
        }
    }
}

#Preview {
    MainTabView()
}
