//
//  WrappedCardView.swift
//  Beatroo
//
//  Beautiful shareable cards for social media
//

import SwiftUI

struct WrappedCardView: View {
    let stats: UserStats
    @State private var selectedCard: WrappedCardType = .summary
    @State private var showingShareSheet = false
    @State private var renderedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    enum WrappedCardType: String, CaseIterable {
        case summary = "Summary"
        case topArtists = "Top Artists"
        case topGenres = "Top Genres"
        case listeningTime = "Listening Time"
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Text("Your Wrapped")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: { shareCard() }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.title2)
                            .foregroundColor(.purple)
                    }
                }
                .padding()
                
                // Card selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(WrappedCardType.allCases, id: \.self) { type in
                            Button(action: { selectedCard = type }) {
                                Text(type.rawValue)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(selectedCard == type ? .black : .white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedCard == type ? Color.white : Color.white.opacity(0.1))
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Card display
                cardContent
                    .padding()
                
                Spacer()
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let image = renderedImage {
                ShareSheet(items: [image])
            }
        }
    }
    
    // MARK: - Card Content
    @ViewBuilder
    private var cardContent: some View {
        switch selectedCard {
        case .summary:
            summaryCard
        case .topArtists:
            topArtistsCard
        case .topGenres:
            topGenresCard
        case .listeningTime:
            listeningTimeCard
        }
    }
    
    // MARK: - Summary Card
    private var summaryCard: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.5, green: 0.2, blue: 0.8),
                    Color(red: 0.8, green: 0.2, blue: 0.5)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 8) {
                    Text("🎵")
                        .font(.system(size: 60))
                    Text("Your Music Year")
                        .font(.title)
                        .fontWeight(.bold)
                    Text(stats.period.rawValue.capitalized)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Stats grid
                VStack(spacing: 24) {
                    statRow(
                        icon: "clock.fill",
                        value: "\(Int(Double(stats.totalListeningTime) / 3600))h",
                        label: "Total Listening Time"
                    )
                    
                    statRow(
                        icon: "music.note.list",
                        value: "\(stats.totalSongs)",
                        label: "Songs Played"
                    )
                    
                    statRow(
                        icon: "person.fill",
                        value: "\(stats.totalArtists)",
                        label: "Different Artists"
                    )
                    
                    if let topGenre = stats.genreBreakdown.first {
                        statRow(
                            icon: "music.quarternote.3",
                            value: topGenre.name,
                            label: "Top Genre"
                        )
                    }
                }
                
                Spacer()
                
                // Footer
                HStack(spacing: 8) {
                    Text("BEATROO")
                        .font(.caption)
                        .fontWeight(.bold)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 4, height: 4)
                    Text("Your Music, Shared")
                        .font(.caption)
                }
                .foregroundColor(.white.opacity(0.7))
            }
            .padding(40)
        }
        .foregroundColor(.white)
        .frame(width: 350, height: 620)
        .cornerRadius(30)
        .shadow(color: .purple.opacity(0.5), radius: 30)
    }
    
    // MARK: - Top Artists Card
    private var topArtistsCard: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.2, green: 0.5, blue: 0.8),
                    Color(red: 0.2, green: 0.8, blue: 0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 8) {
                    Text("👑")
                        .font(.system(size: 60))
                    Text("Your Top Artists")
                        .font(.title)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                // Top artists list
                VStack(spacing: 20) {
                    ForEach(Array(stats.topArtists.prefix(5).enumerated()), id: \.element.id) { index, artist in
                        HStack {
                            Text("#\(index + 1)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .frame(width: 40, alignment: .leading)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(artist.name)
                                    .font(.headline)
                                    .lineLimit(1)
                                Text("\(artist.playCount) plays")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer()
                
                // Footer
                HStack(spacing: 8) {
                    Text("BEATROO")
                        .font(.caption)
                        .fontWeight(.bold)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 4, height: 4)
                    Text("Your Music, Shared")
                        .font(.caption)
                }
                .foregroundColor(.white.opacity(0.7))
            }
            .padding(40)
        }
        .foregroundColor(.white)
        .frame(width: 350, height: 620)
        .cornerRadius(30)
        .shadow(color: .blue.opacity(0.5), radius: 30)
    }
    
    // MARK: - Top Genres Card
    private var topGenresCard: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.8, green: 0.4, blue: 0.2),
                    Color(red: 0.8, green: 0.6, blue: 0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 8) {
                    Text("🎸")
                        .font(.system(size: 60))
                    Text("Your Top Genres")
                        .font(.title)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                // Top genres list
                VStack(spacing: 20) {
                    ForEach(Array(stats.genreBreakdown.prefix(5).enumerated()), id: \.element.id) { index, genre in
                        HStack {
                            Text(genre.emoji)
                                .font(.title2)
                                .frame(width: 40, alignment: .leading)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(genre.name)
                                    .font(.headline)
                                Text("\(genre.percentage)% of your music")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            
                            Spacer()
                            
                            Text("\(Int(genre.hours))h")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer()
                
                // Footer
                HStack(spacing: 8) {
                    Text("BEATROO")
                        .font(.caption)
                        .fontWeight(.bold)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 4, height: 4)
                    Text("Your Music, Shared")
                        .font(.caption)
                }
                .foregroundColor(.white.opacity(0.7))
            }
            .padding(40)
        }
        .foregroundColor(.white)
        .frame(width: 350, height: 620)
        .cornerRadius(30)
        .shadow(color: .orange.opacity(0.5), radius: 30)
    }
    
    // MARK: - Listening Time Card
    private var listeningTimeCard: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.3, green: 0.2, blue: 0.7),
                    Color(red: 0.6, green: 0.2, blue: 0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 8) {
                    Text("⏰")
                        .font(.system(size: 60))
                    Text("Time Well Spent")
                        .font(.title)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                // Big number
                VStack(spacing: 12) {
                    Text("\(Int(Double(stats.totalListeningTime) / 3600))")
                        .font(.system(size: 100, weight: .bold))
                    Text("HOURS")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .tracking(4)
                    Text("of music")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Fun facts
                VStack(spacing: 16) {
                    funFact(
                        text: "That's \(String(format: "%.1f", Double(stats.totalListeningTime) / 3600 / 24)) days of pure music!"
                    )
                    
                    funFact(
                        text: "You listened to \(stats.totalSongs) different songs"
                    )
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Footer
                HStack(spacing: 8) {
                    Text("BEATROO")
                        .font(.caption)
                        .fontWeight(.bold)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 4, height: 4)
                    Text("Your Music, Shared")
                        .font(.caption)
                }
                .foregroundColor(.white.opacity(0.7))
            }
            .padding(40)
        }
        .foregroundColor(.white)
        .frame(width: 350, height: 620)
        .cornerRadius(30)
        .shadow(color: .purple.opacity(0.5), radius: 30)
    }
    
    // MARK: - Helper Views
    private func statRow(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
        }
    }
    
    private func funFact(text: String) -> some View {
        HStack {
            Image(systemName: "sparkles")
            Text(text)
                .font(.subheadline)
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Share Card
    private func shareCard() {
        // Render the current card as an image
        let card = cardContent
        
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3.0 // High quality for social media
        
        if let image = renderer.uiImage {
            renderedImage = image
            showingShareSheet = true
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    WrappedCardView(stats: UserStats.mock)
        .preferredColorScheme(.dark)
}

