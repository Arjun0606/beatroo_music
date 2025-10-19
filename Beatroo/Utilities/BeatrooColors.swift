//
//  BeatrooColors.swift
//  Beatroo
//
//  Brand colors matching the beet logo
//

import SwiftUI

extension Color {
    // MARK: - Beatroo Brand Colors (from logo)
    
    /// Primary brand color - Hot Pink/Magenta from beet logo
    static let beatrooPink = Color(red: 1.0, green: 0.08, blue: 0.41) // #FF1568
    
    /// Lighter shade for backgrounds and accents
    static let beatrooPinkLight = Color(red: 1.0, green: 0.2, blue: 0.5)
    
    /// Darker shade for depth
    static let beatrooPinkDark = Color(red: 0.8, green: 0.06, blue: 0.33)
    
    /// Very light pink for subtle backgrounds
    static let beatrooPinkSubtle = Color(red: 1.0, green: 0.08, blue: 0.41).opacity(0.2)
    
    // MARK: - Gradients
    
    /// Primary gradient (pink to darker pink)
    static let beatrooGradient = LinearGradient(
        colors: [Color.beatrooPink, Color.beatrooPinkDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Subtle gradient for backgrounds
    static let beatrooGradientSubtle = LinearGradient(
        colors: [Color.beatrooPink.opacity(0.3), Color.beatrooPinkDark.opacity(0.1)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Semantic Colors
    
    /// Primary action color (buttons, CTAs)
    static let beatrooPrimary = beatrooPink
    
    /// Success color (achievements, level ups)
    static let beatrooSuccess = Color.green
    
    /// Warning color (streaks at risk)
    static let beatrooWarning = Color.orange
    
    /// Error color
    static let beatrooError = Color.red
    
    /// XP and rewards
    static let beatrooXP = Color.yellow
    
    /// Pro features
    static let beatrooPro = Color.yellow
    
    /// Live indicator
    static let beatrooLive = Color.red
    
    // MARK: - Text Colors
    
    /// Primary text (white for dark mode)
    static let beatrooTextPrimary = Color.white
    
    /// Secondary text (gray)
    static let beatrooTextSecondary = Color.gray
    
    /// Tertiary text (dimmed gray)
    static let beatrooTextTertiary = Color.gray.opacity(0.6)
    
    // MARK: - Background Colors
    
    /// Main background (black)
    static let beatrooBackground = Color.black
    
    /// Secondary background (dark gray)
    static let beatrooBackgroundSecondary = Color(white: 0.1)
    
    /// Card background
    static let beatrooCard = Color.white.opacity(0.05)
    
    /// Card background elevated
    static let beatrooCardElevated = Color.white.opacity(0.1)
}

// MARK: - Helper Extensions

extension LinearGradient {
    /// Main brand gradient
    static var beatrooBrand: LinearGradient {
        Color.beatrooGradient
    }
    
    /// Background gradient (black to dark with pink tint)
    static var beatrooAppBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color.black,
                Color(red: 0.1, green: 0.02, blue: 0.05)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Button Styles

struct BeatrooPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.beatrooGradient)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

struct BeatrooSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .foregroundColor(.beatrooPink)
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.beatrooPinkSubtle)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == BeatrooPrimaryButtonStyle {
    static var beatrooPrimary: BeatrooPrimaryButtonStyle {
        BeatrooPrimaryButtonStyle()
    }
}

extension ButtonStyle where Self == BeatrooSecondaryButtonStyle {
    static var beatrooSecondary: BeatrooSecondaryButtonStyle {
        BeatrooSecondaryButtonStyle()
    }
}

