//
//  XPManager.swift
//  Beatroo
//
//  Manages XP (Experience Points) and leveling system
//

import Foundation
import SwiftUI

class XPManager: ObservableObject {
    static let shared = XPManager()
    
    @Published var showXPGainAnimation: Bool = false
    @Published var xpGainAmount: Int = 0
    @Published var xpGainReason: String = ""
    
    private init() {}
    
    // MARK: - Award XP
    
    func awardXP(_ amount: Int, reason: String) async {
        // Get Pro multiplier
        let isPro = UserManager.shared.currentUser?.isPro ?? false
        let multiplier = isPro ? 1.5 : 1.0
        let finalAmount = Int(Double(amount) * multiplier)
        
        print("💎 Awarding \(finalAmount) XP: \(reason)")
        
        // Show animation
        await MainActor.run {
            self.xpGainAmount = finalAmount
            self.xpGainReason = reason
            self.showXPGainAnimation = true
        }
        
        // Add XP to user
        try? await UserManager.shared.addXP(finalAmount)
        
        // Hide animation after 2 seconds
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        await MainActor.run {
            self.showXPGainAnimation = false
        }
    }
    
    // MARK: - Level Calculation
    
    func calculateLevel(xp: Int) -> Int {
        var remainingXP = xp
        var level = 1
        
        // Levels 1-10: 100 XP each
        if remainingXP < 1000 {
            level = min(remainingXP / 100 + 1, 10)
            return level
        }
        remainingXP -= 1000
        level = 10
        
        // Levels 11-20: 250 XP each
        if remainingXP < 2500 {
            level += min(remainingXP / 250, 10)
            return level
        }
        remainingXP -= 2500
        level = 20
        
        // Levels 21-30: 500 XP each
        if remainingXP < 5000 {
            level += min(remainingXP / 500, 10)
            return level
        }
        remainingXP -= 5000
        level = 30
        
        // Levels 31-40: 1,000 XP each
        if remainingXP < 10000 {
            level += min(remainingXP / 1000, 10)
            return level
        }
        remainingXP -= 10000
        level = 40
        
        // Levels 41-50: 2,000 XP each
        if remainingXP < 20000 {
            level += min(remainingXP / 2000, 10)
            return level
        }
        remainingXP -= 20000
        level = 50
        
        // Levels 51-60: 5,000 XP each
        if remainingXP < 50000 {
            level += min(remainingXP / 5000, 10)
            return level
        }
        
        // Max level 60
        return 60
    }
    
    func xpRequiredForLevel(_ level: Int) -> Int {
        switch level {
        case 1...10:
            return level * 100
        case 11...20:
            return 1000 + (level - 10) * 250
        case 21...30:
            return 3500 + (level - 20) * 500
        case 31...40:
            return 8500 + (level - 30) * 1000
        case 41...50:
            return 18500 + (level - 40) * 2000
        case 51...60:
            return 38500 + (level - 50) * 5000
        default:
            return 88500 // Total XP for level 60
        }
    }
    
    func xpToNextLevel(currentXP: Int, currentLevel: Int) -> Int {
        let nextLevelXP = xpRequiredForLevel(currentLevel + 1)
        return max(0, nextLevelXP - currentXP)
    }
    
    func progressToNextLevel(currentXP: Int, currentLevel: Int) -> Double {
        let currentLevelXP = xpRequiredForLevel(currentLevel)
        let nextLevelXP = xpRequiredForLevel(currentLevel + 1)
        let xpInCurrentLevel = currentXP - currentLevelXP
        let xpNeededForLevel = nextLevelXP - currentLevelXP
        
        return Double(xpInCurrentLevel) / Double(xpNeededForLevel)
    }
    
    func getLevelTitle(_ level: Int) -> String {
        switch level {
        case 1...10: return "🎧 Listener"
        case 11...20: return "🎵 Music Fan"
        case 21...30: return "🎸 Enthusiast"
        case 31...40: return "🎤 Connoisseur"
        case 41...50: return "🎹 Expert"
        case 51...60: return "🏆 Legend"
        default: return "🎧 Listener"
        }
    }
    
    // MARK: - XP Actions
    
    func awardListeningXP(hours: Double) async {
        let xp = Int(hours * 10) // 10 XP per hour
        await awardXP(xp, reason: "Listening to music")
    }
    
    func awardRatingXP() async {
        await awardXP(25, reason: "Rating a song")
    }
    
    func awardNewArtistXP() async {
        await awardXP(50, reason: "Discovered new artist")
    }
    
    func awardDailyStreakXP() async {
        await awardXP(50, reason: "Daily streak")
    }
    
    func awardReactionXP(count: Int) async {
        if count >= 10 {
            await awardXP(100, reason: "Got 10+ reactions")
        }
    }
}

// MARK: - XP Gain Animation View

struct XPGainView: View {
    let amount: Int
    let reason: String
    @State private var offset: CGFloat = 0
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Text("+\(amount)")
                    .font(.title)
                    .bold()
                Text("XP")
                    .font(.title3)
            }
            .foregroundColor(.yellow)
            
            Text(reason)
                .font(.caption)
                .foregroundColor(.white)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.8))
        )
        .offset(y: offset)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                offset = -50
                opacity = 1
            }
            
            // Fade out after 1.5 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.5)) {
                    offset = -100
                    opacity = 0
                }
            }
        }
    }
}

// MARK: - Level Up Animation View

struct LevelUpView: View {
    let level: Int
    @State private var scale: CGFloat = 0.5
    @State private var rotation: Double = -180
    @State private var opacity: Double = 0
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Star icon
                Image(systemName: "star.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(scale)
                    .rotationEffect(.degrees(rotation))
                
                // Level up text
                VStack(spacing: 12) {
                    Text("LEVEL UP!")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                    
                    HStack(spacing: 8) {
                        Text("Level")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("\(level)")
                            .font(.system(size: 50))
                            .bold()
                            .foregroundColor(.yellow)
                    }
                    
                    Text(XPManager.shared.getLevelTitle(level))
                        .font(.title3)
                        .foregroundColor(.white)
                }
                .opacity(opacity)
                
                // Continue button
                Button(action: { dismiss() }) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.yellow)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 40)
                .opacity(opacity)
            }
        }
        .onAppear {
            // Animate star
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                scale = 1.2
                rotation = 0
            }
            
            // Fade in text
            withAnimation(.easeIn(duration: 0.5).delay(0.3)) {
                opacity = 1
            }
            
            // Pulse star
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true).delay(0.8)) {
                scale = 1.0
            }
        }
    }
}

