//
//  DiscoverView.swift
//  Beatroo
//
//  Discover and follow users (Twitter-style)
//

import SwiftUI

struct DiscoverView: View {
    @StateObject private var viewModel = DiscoverViewModel()
    @State private var selectedTab: DiscoverTab = .suggested
    
    enum DiscoverTab: String, CaseIterable {
        case suggested = "Suggested"
        case search = "Search"
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color.black, Color(red: 0.1, green: 0.05, blue: 0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Tab selector
                tabSelector
                
                // Content
                if selectedTab == .suggested {
                    suggestedUsersView
                } else {
                    searchView
                }
            }
        }
        .task {
            await viewModel.loadSuggestedUsers()
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("Discover")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding()
        .background(Color.black.opacity(0.5))
    }
    
    // MARK: - Tab Selector
    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(DiscoverTab.allCases, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    VStack(spacing: 8) {
                        Text(tab.rawValue)
                            .font(.headline)
                            .foregroundColor(selectedTab == tab ? .white : .gray)
                        
                        Rectangle()
                            .fill(selectedTab == tab ? Color.purple : Color.clear)
                            .frame(height: 3)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Suggested Users
    private var suggestedUsersView: some View {
        ScrollView {
            VStack(spacing: 16) {
                if viewModel.isLoadingSuggestions {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.5)
                        .padding(.top, 40)
                } else if viewModel.suggestedUsers.isEmpty {
                    emptyStateView(
                        icon: "person.2.fill",
                        message: "No suggestions yet",
                        description: "Check back later for recommended users"
                    )
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.suggestedUsers) { user in
                            UserCard(
                                user: user,
                                isFollowing: viewModel.isFollowing(user),
                                onFollowTap: {
                                    Task {
                                        if viewModel.isFollowing(user) {
                                            await viewModel.unfollowUser(user)
                                        } else {
                                            await viewModel.followUser(user)
                                        }
                                    }
                                }
                            )
                        }
                    }
                    .padding()
                }
            }
        }
    }
    
    // MARK: - Search View
    private var searchView: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search users...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                    .foregroundColor(.white)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .onChange(of: viewModel.searchText) { _, newValue in
                        Task {
                            await viewModel.searchUsers(query: newValue)
                        }
                    }
                
                if !viewModel.searchText.isEmpty {
                    Button(action: { viewModel.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .padding()
            
            // Results
            ScrollView {
                VStack(spacing: 16) {
                    if viewModel.isSearching {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.5)
                            .padding(.top, 40)
                    } else if viewModel.searchText.isEmpty {
                        emptyStateView(
                            icon: "magnifyingglass",
                            message: "Search for users",
                            description: "Find friends by username"
                        )
                    } else if viewModel.searchResults.isEmpty {
                        emptyStateView(
                            icon: "person.fill.xmark",
                            message: "No users found",
                            description: "Try a different search term"
                        )
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.searchResults) { user in
                                UserCard(
                                    user: user,
                                    isFollowing: viewModel.isFollowing(user),
                                    onFollowTap: {
                                        Task {
                                            if viewModel.isFollowing(user) {
                                                await viewModel.unfollowUser(user)
                                            } else {
                                                await viewModel.followUser(user)
                                            }
                                        }
                                    }
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
        }
    }
    
    // MARK: - Empty State
    private func emptyStateView(icon: String, message: String, description: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text(message)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text(description)
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - User Card
struct UserCard: View {
    let user: User
    let isFollowing: Bool
    let onFollowTap: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            if let avatarURL = user.avatarURL, let url = URL(string: avatarURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.purple.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text(String(user.username.prefix(1).uppercased()))
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    )
            }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(user.displayName)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if user.isPro {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
                
                Text("@\(user.username)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                // Stats
                HStack(spacing: 12) {
                    statBadge(icon: "music.note", value: "\(user.totalSessions)")
                    statBadge(icon: "star.fill", value: "Lv. \(user.level)")
                    statBadge(icon: "person.2.fill", value: "\(user.followers.count)")
                }
            }
            
            Spacer()
            
            // Follow button
            Button(action: onFollowTap) {
                Text(isFollowing ? "Following" : "Follow")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(isFollowing ? .white : .black)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(isFollowing ? Color.white.opacity(0.2) : Color.white)
                    .cornerRadius(20)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    private func statBadge(icon: String, value: String) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.caption2)
            Text(value)
                .font(.caption2)
        }
        .foregroundColor(.gray)
    }
}

#Preview {
    DiscoverView()
        .preferredColorScheme(.dark)
}
