//
//  ImprovedEmptyStates.swift
//  Beatroo
//
//  Beautiful, engaging empty states with clear CTAs
//

import SwiftUI

// MARK: - Empty Feed State
struct EmptyFeedState: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showDiscover = false
    
    var body: some View {
        VStack(spacing: 32) {
            // Animated icon
            ZStack {
                Circle()
                    .fill(Color.purple.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "person.2.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.purple)
            }
            
            VStack(spacing: 12) {
                Text("Your Feed is Empty")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Follow people to see what they're listening to in real-time")
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            VStack(spacing: 16) {
                // Primary CTA
                Button(action: { showDiscover = true }) {
                    HStack {
                        Image(systemName: "sparkles")
                        Text("Discover People")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .cornerRadius(16)
                }
                .padding(.horizontal, 40)
                
                // Secondary info
                HStack(spacing: 20) {
                    featureItem(icon: "music.note.list", text: "See live activity")
                    featureItem(icon: "face.smiling", text: "React to songs")
                    featureItem(icon: "chart.bar.fill", text: "Compare stats")
                }
                .padding(.horizontal)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $showDiscover) {
            DiscoverView()
        }
    }
    
    private func featureItem(icon: String, text: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.purple)
            Text(text)
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Empty Stats State
struct EmptyStatsState: View {
    var body: some View {
        VStack(spacing: 32) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "music.note")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
            }
            
            VStack(spacing: 12) {
                Text("Start Listening!")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Connect Spotify or Apple Music to start tracking your listening and see beautiful stats")
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    statPreview(icon: "chart.pie.fill", label: "Genre breakdown")
                    statPreview(icon: "person.fill", label: "Top artists")
                }
                HStack(spacing: 16) {
                    statPreview(icon: "music.note", label: "Top songs")
                    statPreview(icon: "calendar", label: "Listening patterns")
                }
            }
            .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func statPreview(icon: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
            Text(label)
                .font(.caption2)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

// MARK: - First Time User Experience
struct FirstTimeUserView: View {
    @State private var currentPage = 0
    let onComplete: () -> Void
    
    let pages: [(icon: String, title: String, description: String, color: Color)] = [
        ("music.note.list", "Track Your Music", "Automatically sync your Spotify and Apple Music listening", .purple),
        ("face.smiling", "Share & React", "See what friends are listening to in real-time and react with emojis", .pink),
        ("star.fill", "Rate & Earn XP", "Rate your daily songs to earn XP, level up, and unlock achievements", .yellow),
        ("chart.bar.fill", "Beautiful Stats", "Get stunning insights about your music taste and share them", .blue)
    ]
    
    var body: some View {
        VStack {
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    featurePage(
                        icon: pages[index].icon,
                        title: pages[index].title,
                        description: pages[index].description,
                        color: pages[index].color
                    )
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            
            // Action button
            Button(action: {
                if currentPage < pages.count - 1 {
                    withAnimation {
                        currentPage += 1
                    }
                } else {
                    onComplete()
                }
            }) {
                Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(pages[currentPage].color)
                    .cornerRadius(16)
            }
            .padding()
        }
    }
    
    private func featurePage(icon: String, title: String, description: String, color: Color) -> some View {
        VStack(spacing: 40) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 160, height: 160)
                
                Image(systemName: icon)
                    .font(.system(size: 70))
                    .foregroundColor(color)
            }
            
            VStack(spacing: 16) {
                Text(title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
    }
}

#Preview("Empty Feed") {
    EmptyFeedState()
        .preferredColorScheme(.dark)
}

#Preview("Empty Stats") {
    EmptyStatsState()
        .preferredColorScheme(.dark)
}

