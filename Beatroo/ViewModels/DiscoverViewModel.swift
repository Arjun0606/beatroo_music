//
//  DiscoverViewModel.swift
//  Beatroo
//
//  View model for discovering and following users
//

import Foundation
import SwiftUI

@MainActor
class DiscoverViewModel: ObservableObject {
    @Published var searchResults: [User] = []
    @Published var suggestedUsers: [User] = []
    @Published var isSearching = false
    @Published var isLoadingSuggestions = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    
    private let firestoreManager = FirestoreManager.shared
    private let userManager = UserManager.shared
    
    // Search users
    func searchUsers(query: String) async {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        
        isSearching = true
        errorMessage = nil
        
        do {
            let users = try await firestoreManager.searchUsers(query: query.lowercased())
            
            // Filter out current user
            searchResults = users.filter { $0.id != userManager.currentUser?.id }
            isSearching = false
        } catch {
            errorMessage = error.localizedDescription
            isSearching = false
        }
    }
    
    // Load suggested users (users with similar taste, popular users, etc.)
    func loadSuggestedUsers() async {
        isLoadingSuggestions = true
        errorMessage = nil
        
        do {
            // For now, just fetch random users
            // In production, this would use a recommendation algorithm
            let users = try await firestoreManager.fetchRandomUsers(limit: 20)
            
            // Filter out current user and users already following
            let currentUserID = userManager.currentUser?.id
            let following = userManager.currentUser?.following ?? []
            
            suggestedUsers = users.filter { user in
                user.id != currentUserID && !following.contains(user.id ?? "")
            }
            
            isLoadingSuggestions = false
        } catch {
            errorMessage = error.localizedDescription
            isLoadingSuggestions = false
        }
    }
    
    // Follow a user
    func followUser(_ user: User) async {
        guard let currentUserID = userManager.currentUser?.id,
              let targetUserID = user.id else { return }
        
        do {
            try await firestoreManager.followUser(
                followerID: currentUserID,
                followingID: targetUserID
            )
            
            // Update local state
            await userManager.refreshCurrentUser()
            
            // Update UI
            if let index = searchResults.firstIndex(where: { $0.id == targetUserID }) {
                searchResults[index].followers.append(currentUserID)
            }
            if let index = suggestedUsers.firstIndex(where: { $0.id == targetUserID }) {
                suggestedUsers[index].followers.append(currentUserID)
            }
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // Unfollow a user
    func unfollowUser(_ user: User) async {
        guard let currentUserID = userManager.currentUser?.id,
              let targetUserID = user.id else { return }
        
        do {
            try await firestoreManager.unfollowUser(
                followerID: currentUserID,
                followingID: targetUserID
            )
            
            // Update local state
            await userManager.refreshCurrentUser()
            
            // Update UI
            if let index = searchResults.firstIndex(where: { $0.id == targetUserID }) {
                searchResults[index].followers.removeAll { $0 == currentUserID }
            }
            if let index = suggestedUsers.firstIndex(where: { $0.id == targetUserID }) {
                suggestedUsers[index].followers.removeAll { $0 == currentUserID }
            }
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // Check if current user is following a user
    func isFollowing(_ user: User) -> Bool {
        guard let targetUserID = user.id else { return false }
        return userManager.currentUser?.following.contains(targetUserID) ?? false
    }
}

