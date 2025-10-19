//
//  DailyReviewView.swift
//  Beatroo
//
//  Daily review system - rate today's songs
//

import SwiftUI

struct DailyReviewView: View {
    @StateObject private var viewModel = DailyReviewViewModel()
    @State private var showingSwipeMode = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.black, Color(red: 0.1, green: 0.05, blue: 0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Content
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    errorView(error)
                } else if viewModel.todaysSongs.isEmpty {
                    emptyStateView
                } else {
                    songsList
                }
            }
            
            // XP Animation Overlay
            if viewModel.showingXPAnimation {
                xpAnimationView
            }
        }
        .task {
            await viewModel.fetchTodaysSongs()
        }
        .sheet(isPresented: $showingSwipeMode) {
            SwipeReviewView(viewModel: viewModel)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Review")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Rate today's songs to earn XP")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Mode toggle button
                Button(action: { showingSwipeMode = true }) {
                    VStack(spacing: 4) {
                        Image(systemName: "rectangle.stack.fill")
                            .font(.title2)
                        Text("Swipe")
                            .font(.caption2)
                    }
                    .foregroundColor(.purple)
                    .padding(8)
                    .background(Color.purple.opacity(0.2))
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal)
            
            // Stats bar
            statsBar
        }
        .padding(.vertical)
        .background(Color.black.opacity(0.5))
    }
    
    private var statsBar: some View {
        HStack(spacing: 20) {
            statItem(
                icon: "music.note.list",
                value: "\(viewModel.todaysSongs.count)",
                label: "Songs"
            )
            
            statItem(
                icon: "star.fill",
                value: "\(viewModel.ratedCount)",
                label: "Rated"
            )
            
            statItem(
                icon: "clock.fill",
                value: "\(viewModel.unratedCount)",
                label: "Unrated"
            )
            
            if viewModel.ratedCount > 0 {
                statItem(
                    icon: "chart.bar.fill",
                    value: String(format: "%.1f", viewModel.averageRating),
                    label: "Avg"
                )
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private func statItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.purple)
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
            Text(label)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Songs List
    private var songsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.todaysSongs) { session in
                    SongRatingCard(
                        session: session,
                        rating: Binding(
                            get: { viewModel.ratings[session.trackID] ?? 0 },
                            set: { newRating in
                                Task {
                                    await viewModel.submitRating(for: session, stars: newRating)
                                }
                            }
                        )
                    )
                }
            }
            .padding()
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "music.note.list")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No songs today yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Start listening to some music and come back to rate your songs!")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                Task { await viewModel.fetchTodaysSongs() }
            }) {
                Text("Refresh")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.purple)
                    .cornerRadius(25)
            }
            .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.red)
            
            Text(message)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                Task { await viewModel.fetchTodaysSongs() }
            }) {
                Text("Try Again")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.purple)
                    .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - XP Animation
    private var xpAnimationView: some View {
        VStack {
            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                Text("+\(viewModel.xpEarned) XP")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .font(.title2)
            .padding()
            .background(
                Capsule()
                    .fill(Color.purple)
                    .shadow(color: .purple.opacity(0.5), radius: 20)
            )
        }
        .transition(.scale.combined(with: .opacity))
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: viewModel.showingXPAnimation)
    }
}

// MARK: - Song Rating Card
struct SongRatingCard: View {
    let session: ListeningSession
    @Binding var rating: Int
    @State private var hasRated = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                // Album art
                if let albumArtURL = session.albumArtURL, let url = URL(string: albumArtURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(width: 60, height: 60)
                    .cornerRadius(8)
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 60)
                        .cornerRadius(8)
                        .overlay(
                            Image(systemName: "music.note")
                                .foregroundColor(.gray)
                        )
                }
                
                // Song info
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.trackName)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text(session.artistName)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    
                    Text(session.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.gray.opacity(0.7))
                }
                
                Spacer()
            }
            
            // Star rating
            HStack {
                StarRatingView(rating: $rating, size: 28)
                    .onChange(of: rating) { oldValue, newValue in
                        if oldValue == 0 && newValue > 0 {
                            hasRated = true
                        }
                    }
                
                Spacer()
                
                if hasRated || rating > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Rated")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

#Preview {
    DailyReviewView()
        .preferredColorScheme(.dark)
}

