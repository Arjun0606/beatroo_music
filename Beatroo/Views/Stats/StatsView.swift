//
//  StatsView.swift
//  Beatroo
//
//  User's music statistics dashboard with Swift Charts
//

import SwiftUI
import Charts

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()
    @State private var showProUpgrade = false
    @State private var showWrappedCardsSheet = false
    
    private var isPro: Bool {
        UserManager.shared.currentUser?.isPro ?? false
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
                // Header with period selector
                headerView
                
                // Content
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    errorView(error)
                } else if let stats = viewModel.stats {
                    statsContent(stats: stats)
                } else {
                    emptyStateView
                }
            }
        }
        .task {
            await viewModel.fetchStats()
        }
        .sheet(isPresented: $showProUpgrade) {
            // Pro upgrade sheet would go here
            Text("Pro Upgrade Coming Soon")
        }
        .sheet(isPresented: $showWrappedCardsSheet) {
            if let stats = viewModel.stats {
                WrappedCardView(stats: stats)
            }
        }
    }
    
    private func showWrappedCards() {
        if viewModel.stats != nil {
            showWrappedCardsSheet = true
        } else {
            // Show alert that they need to listen to some music first
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Your Stats")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                // Share Wrapped button (prominent!)
                Button(action: { showWrappedCards() }) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up.fill")
                        Text("Share")
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.beatrooGradient)
                    .cornerRadius(20)
                }
                
                if !isPro {
                    Button(action: { showProUpgrade = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "crown.fill")
                            Text("Pro")
                        }
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.yellow)
                        .cornerRadius(12)
                    }
                }
            }
            
            // Period selector
            Picker("Period", selection: $viewModel.selectedPeriod) {
                Text("This Month").tag(UserStats.StatsPeriod.thisMonth)
                if isPro {
                    Text("Last 30 Days").tag(UserStats.StatsPeriod.last30Days)
                    Text("All Time").tag(UserStats.StatsPeriod.allTime)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: viewModel.selectedPeriod) { _, _ in
                Task { await viewModel.fetchStats() }
            }
        }
        .padding()
        .background(Color.black.opacity(0.5))
    }
    
    // MARK: - Stats Content
    private func statsContent(stats: UserStats) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Overview cards
                overviewCards(stats: stats)
                
                // Genre breakdown (pie chart)
                if !stats.genreBreakdown.isEmpty {
                    genreChart(stats: stats)
                }
                
                // Listening by day (bar chart)
                if !stats.listeningByDay.isEmpty {
                    listeningByDayChart(stats: stats)
                }
                
                // Top artists
                if !stats.topArtists.isEmpty {
                    topArtistsList(stats: stats)
                }
                
                // Top songs
                if !stats.topSongs.isEmpty {
                    topSongsList(stats: stats)
                }
                
                // Top albums
                if !stats.topAlbums.isEmpty {
                    topAlbumsList(stats: stats)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Overview Cards
    private func overviewCards(stats: UserStats) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            statCard(
                icon: "clock.fill",
                value: viewModel.totalHoursText,
                label: "Total Time",
                color: .purple
            )
            
            statCard(
                icon: "music.note.list",
                value: "\(stats.totalSongs)",
                label: "Songs",
                color: .blue
            )
            
            statCard(
                icon: "person.fill",
                value: "\(stats.totalArtists)",
                label: "Artists",
                color: .green
            )
            
            statCard(
                icon: "calendar",
                value: viewModel.avgHoursPerDayText,
                label: "Avg/Day",
                color: .orange
            )
        }
    }
    
    private func statCard(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Genre Chart
    private func genreChart(stats: UserStats) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Top Genres", icon: "music.quarternote.3")
            
            Chart(stats.genreBreakdown.prefix(5)) { genre in
                SectorMark(
                    angle: .value("Hours", genre.hours),
                    innerRadius: .ratio(0.5),
                    angularInset: 2
                )
                .foregroundStyle(by: .value("Genre", genre.name))
                .cornerRadius(4)
            }
            .frame(height: 250)
            .chartLegend(position: .bottom, spacing: 12)
            
            // Genre list
            ForEach(stats.genreBreakdown.prefix(5)) { genre in
                HStack {
                    Text(genre.emoji)
                    Text(genre.name)
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(Int(genre.hours))h")
                        .foregroundColor(.gray)
                    Text("(\(genre.percentage)%)")
                        .foregroundColor(.purple)
                }
                .font(.subheadline)
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Listening by Day Chart
    private func listeningByDayChart(stats: UserStats) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Listening by Day", icon: "calendar")
            
            Chart(stats.listeningByDay) { day in
                BarMark(
                    x: .value("Day", day.dayName),
                    y: .value("Hours", day.hours)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(4)
            }
            .frame(height: 200)
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(.gray.opacity(0.3))
                    AxisValueLabel()
                        .foregroundStyle(.gray)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(.white)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Top Artists
    private func topArtistsList(stats: UserStats) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Top Artists", icon: "person.3.fill")
            
            ForEach(Array(stats.topArtists.prefix(10).enumerated()), id: \.element.id) { index, artist in
                HStack(spacing: 12) {
                    // Rank
                    Text("#\(index + 1)")
                        .font(.headline)
                        .foregroundColor(.purple)
                        .frame(width: 40, alignment: .leading)
                    
                    // Artist info
                    VStack(alignment: .leading, spacing: 2) {
                        Text(artist.name)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("\(artist.playCount) plays • \(String(format: "%.1fh", artist.hours))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    // Play bar
                    if let maxHours = stats.topArtists.first?.hours {
                        GeometryReader { geo in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.purple.opacity(0.3))
                                .frame(width: geo.size.width * (artist.hours / maxHours))
                        }
                        .frame(width: 60, height: 4)
                    }
                }
                .padding(.vertical, 8)
                
                if index < 9 && index < stats.topArtists.count - 1 {
                    Divider().background(Color.gray.opacity(0.3))
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Top Songs
    private func topSongsList(stats: UserStats) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Top Songs", icon: "music.note")
            
            ForEach(Array(stats.topSongs.prefix(10).enumerated()), id: \.element.id) { index, song in
                HStack(spacing: 12) {
                    // Rank
                    Text("#\(index + 1)")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(width: 40, alignment: .leading)
                    
                    // Album art
                    if let albumArtURL = song.albumArtURL, let url = URL(string: albumArtURL) {
                        AsyncImage(url: url) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle().fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 40, height: 40)
                        .cornerRadius(6)
                    } else {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 40, height: 40)
                            .cornerRadius(6)
                            .overlay(Image(systemName: "music.note").foregroundColor(.gray).font(.caption))
                    }
                    
                    // Song info
                    VStack(alignment: .leading, spacing: 2) {
                        Text(song.name)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(song.artistName)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    // Play count
                    Text("\(song.playCount)")
                        .font(.headline)
                        .foregroundColor(.blue)
                }
                .padding(.vertical, 4)
                
                if index < 9 && index < stats.topSongs.count - 1 {
                    Divider().background(Color.gray.opacity(0.3))
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Top Albums
    private func topAlbumsList(stats: UserStats) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Top Albums", icon: "square.stack.fill")
            
            ForEach(Array(stats.topAlbums.prefix(10).enumerated()), id: \.element.id) { index, album in
                HStack(spacing: 12) {
                    // Rank
                    Text("#\(index + 1)")
                        .font(.headline)
                        .foregroundColor(.green)
                        .frame(width: 40, alignment: .leading)
                    
                    // Album art
                    if let albumArtURL = album.albumArtURL, let url = URL(string: albumArtURL) {
                        AsyncImage(url: url) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle().fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 50, height: 50)
                        .cornerRadius(8)
                    } else {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 50, height: 50)
                            .cornerRadius(8)
                            .overlay(Image(systemName: "music.note").foregroundColor(.gray))
                    }
                    
                    // Album info
                    VStack(alignment: .leading, spacing: 2) {
                        Text(album.name)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(album.artistName)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                        Text("\(album.playCount) plays • \(String(format: "%.1fh", album.hours))")
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 4)
                
                if index < 9 && index < stats.topAlbums.count - 1 {
                    Divider().background(Color.gray.opacity(0.3))
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Section Header
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.purple)
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No stats yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Start listening to music to see your stats!")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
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
                Task { await viewModel.fetchStats() }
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
}

#Preview {
    StatsView()
        .preferredColorScheme(.dark)
}
