//
//  LeaderboardsView.swift
//  Beatroo
//
//  Leaderboards for different metrics
//

import SwiftUI

struct LeaderboardsView: View {
    @State private var selectedMetric: LeaderboardMetric = .diversityScore
    @State private var scope: LeaderboardScope = .friends
    @State private var entries: [LeaderboardEntry] = []
    
    var body: some View {
        VStack(spacing: 0) {
            // Scope picker
            Picker("", selection: $scope) {
                Text("Following").tag(LeaderboardScope.friends)
                Text("Global").tag(LeaderboardScope.global)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()
            
            // Metric selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(LeaderboardMetric.allCases.filter { !$0.isProOnly }, id: \.self) { metric in
                        MetricChip(metric: metric, isSelected: selectedMetric == metric) {
                            selectedMetric = metric
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.bottom)
            
            // Leaderboard list
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(entries) { entry in
                        LeaderboardRow(entry: entry, metric: selectedMetric)
                    }
                }
                .padding()
            }
        }
        .onAppear {
            loadLeaderboard()
        }
        .onChange(of: selectedMetric) { _ in
            loadLeaderboard()
        }
        .onChange(of: scope) { _ in
            loadLeaderboard()
        }
    }
    
    func loadLeaderboard() {
        Task {
            do {
                let userIDs = scope == .friends ? UserManager.shared.currentUser?.following : nil
                
                entries = try await FirestoreManager.shared.fetchLeaderboard(
                    metric: selectedMetric,
                    scope: scope,
                    userIDs: userIDs,
                    limit: 50
                )
            } catch {
                print("❌ Failed to load leaderboard: \(error.localizedDescription)")
            }
        }
    }
}

struct MetricChip: View {
    let metric: LeaderboardMetric
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(metric.emoji)
                Text(metric.displayName)
                    .font(.subheadline)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.purple : Color.white.opacity(0.1))
            .foregroundColor(.white)
            .cornerRadius(20)
        }
    }
}

struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    let metric: LeaderboardMetric
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            Text("#\(entry.rank)")
                .font(.headline)
                .foregroundColor(rankColor)
                .frame(width: 40)
            
            // Avatar placeholder
            Circle()
                .fill(Color.purple.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(entry.username.prefix(1)).uppercased())
                        .font(.headline)
                        .foregroundColor(.white)
                )
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(entry.displayName)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if entry.isPro {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
                
                Text("@\(entry.username)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Value
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(entry.value)")
                    .font(.title3)
                    .bold()
                    .foregroundColor(.white)
                
                Text(metricUnit)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
    
    var rankColor: Color {
        switch entry.rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .brown
        default: return .white
        }
    }
    
    var metricUnit: String {
        switch metric {
        case .listeningTime: return "hours"
        case .streak: return "days"
        case .diversityScore: return "genres"
        default: return ""
        }
    }
}

#Preview {
    LeaderboardsView()
        .preferredColorScheme(.dark)
}

