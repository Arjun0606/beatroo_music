//
//  SwipeReviewView.swift
//  Beatroo
//
//  TikTok-style swipe rating mode
//

import SwiftUI

struct SwipeReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: DailyReviewViewModel
    @State private var currentIndex = 0
    @State private var dragOffset: CGSize = .zero
    @State private var selectedRating = 0
    
    private var currentSong: ListeningSession? {
        guard currentIndex < viewModel.todaysSongs.count else { return nil }
        return viewModel.todaysSongs[currentIndex]
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color.black, Color(red: 0.1, green: 0.05, blue: 0.2)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                header
                
                // Main card area
                if let song = currentSong {
                    cardStack(for: song)
                } else {
                    completionView
                }
                
                // Rating selector
                if currentSong != nil {
                    ratingSelector
                }
            }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            // Progress
            Text("\(currentIndex + 1) / \(viewModel.todaysSongs.count)")
                .font(.headline)
                .foregroundColor(.white)
            
            Spacer()
            
            // Skip button
            Button(action: { skipSong() }) {
                Text("Skip")
                    .fontWeight(.semibold)
                    .foregroundColor(.purple)
            }
        }
        .padding()
    }
    
    // MARK: - Card Stack
    private func cardStack(for song: ListeningSession) -> some View {
        ZStack {
            // Next card (background)
            if currentIndex + 1 < viewModel.todaysSongs.count {
                songCard(viewModel.todaysSongs[currentIndex + 1])
                    .scaleEffect(0.9)
                    .offset(y: 20)
                    .opacity(0.5)
            }
            
            // Current card
            songCard(song)
                .offset(dragOffset)
                .rotationEffect(.degrees(Double(dragOffset.width) / 20))
                .gesture(
                    DragGesture()
                        .onChanged { gesture in
                            dragOffset = gesture.translation
                        }
                        .onEnded { gesture in
                            handleDragEnd(gesture)
                        }
                )
        }
        .padding(.horizontal, 20)
        .frame(maxHeight: .infinity)
    }
    
    // MARK: - Song Card
    private func songCard(_ song: ListeningSession) -> some View {
        VStack(spacing: 20) {
            // Album art
            if let albumArtURL = song.albumArtURL, let url = URL(string: albumArtURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 400)
                .cornerRadius(20)
                .shadow(radius: 20)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(maxWidth: .infinity)
                    .frame(height: 400)
                    .cornerRadius(20)
                    .overlay(
                        Image(systemName: "music.note")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                    )
            }
            
            // Song info
            VStack(spacing: 8) {
                Text(song.trackName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(song.artistName)
                    .font(.title3)
                    .foregroundColor(.gray)
                
                if let albumName = song.albumName {
                    Text(albumName)
                        .font(.subheadline)
                        .foregroundColor(.gray.opacity(0.7))
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(24)
    }
    
    // MARK: - Rating Selector
    private var ratingSelector: some View {
        VStack(spacing: 16) {
            Text("Rate this song")
                .font(.headline)
                .foregroundColor(.gray)
            
            HStack(spacing: 20) {
                ForEach(1...5, id: \.self) { rating in
                    Button(action: {
                        submitRating(rating)
                    }) {
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(selectedRating == rating ? Color.purple : Color.white.opacity(0.1))
                                    .frame(width: 60, height: 60)
                                
                                Text("\(rating)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            
                            Text(String(repeating: "⭐", count: rating))
                                .font(.caption)
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 20)
        .background(Color.black.opacity(0.5))
    }
    
    // MARK: - Completion View
    private var completionView: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("All done! 🎉")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text("You've rated all of today's songs")
                .font(.body)
                .foregroundColor(.gray)
            
            Button(action: { dismiss() }) {
                Text("Back to Feed")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.top, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Actions
    private func submitRating(_ rating: Int) {
        guard let song = currentSong else { return }
        
        selectedRating = rating
        
        Task {
            await viewModel.submitRating(for: song, stars: rating)
            
            // Animate to next card
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                dragOffset = CGSize(width: 500, height: 0)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                dragOffset = .zero
                selectedRating = 0
                currentIndex += 1
            }
        }
    }
    
    private func skipSong() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            dragOffset = CGSize(width: -500, height: 0)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dragOffset = .zero
            currentIndex += 1
        }
    }
    
    private func handleDragEnd(_ gesture: DragGesture.Value) {
        let threshold: CGFloat = 100
        
        if abs(gesture.translation.width) > threshold {
            // Swiped away - skip
            skipSong()
        } else {
            // Return to center
            withAnimation(.spring()) {
                dragOffset = .zero
            }
        }
    }
}

#Preview {
    SwipeReviewView(viewModel: DailyReviewViewModel())
        .preferredColorScheme(.dark)
}

