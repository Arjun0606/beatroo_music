//
//  AdManager.swift
//  Beatroo
//
//  Manages Google AdMob ads (for free tier users only)
//

import Foundation
import SwiftUI

class AdManager: ObservableObject {
    static let shared = AdManager()
    
    @Published var showAds: Bool = true
    private var actionCounter: Int = 0
    private var interstitialAd: Any? // GADInterstitialAd placeholder
    
    // Ad Unit IDs (replace with your actual AdMob IDs)
    private let bannerAdUnitID = "ca-app-pub-3940256099942544/2934735716" // Test ID
    private let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910" // Test ID
    
    private init() {}
    
    func configure() {
        // Initialize Google Mobile Ads SDK
        // GADMobileAds.sharedInstance().start(completionHandler: nil)
        
        updateAdStatus()
        // loadInterstitialAd()
        
        print("✅ AdMob configured (Test mode)")
    }
    
    func updateAdStatus() {
        // Hide ads for Pro users
        showAds = !(UserManager.shared.currentUser?.isPro ?? false)
        print("📱 Ads status: \(showAds ? "Enabled" : "Disabled")")
    }
    
    // MARK: - Banner Ads
    
    func getBannerAdUnitID() -> String {
        return bannerAdUnitID
    }
    
    // MARK: - Interstitial Ads
    
    func loadInterstitialAd() {
        guard showAds else { return }
        
        // Load interstitial ad
        // In production, use Google Mobile Ads SDK:
        /*
        let request = GADRequest()
        GADInterstitialAd.load(
            withAdUnitID: interstitialAdUnitID,
            request: request
        ) { [weak self] ad, error in
            if let error = error {
                print("❌ Failed to load interstitial ad: \(error.localizedDescription)")
                return
            }
            self?.interstitialAd = ad
            print("✅ Interstitial ad loaded")
        }
        */
        
        print("📱 Interstitial ad loaded (simulated)")
    }
    
    func showInterstitialAd() {
        guard showAds else { return }
        guard interstitialAd != nil else {
            print("⚠️ Interstitial ad not ready")
            loadInterstitialAd()
            return
        }
        
        // Show interstitial ad
        // In production:
        /*
        guard let interstitial = interstitialAd,
              let rootViewController = UIApplication.shared.keyWindow?.rootViewController else {
            return
        }
        
        interstitial.present(fromRootViewController: rootViewController)
        */
        
        print("📱 Showing interstitial ad (simulated)")
        
        // Load next ad
        loadInterstitialAd()
    }
    
    // MARK: - Track Actions
    
    func trackAction() {
        guard showAds else { return }
        
        actionCounter += 1
        
        // Show interstitial ad after every 5 actions
        if actionCounter % 5 == 0 {
            showInterstitialAd()
        }
    }
    
    // Reset counter (e.g., on app restart)
    func resetActionCounter() {
        actionCounter = 0
    }
}

// MARK: - Banner Ad View (SwiftUI Wrapper)

struct BannerAdView: View {
    @StateObject private var adManager = AdManager.shared
    let adUnitID: String
    
    init() {
        self.adUnitID = AdManager.shared.getBannerAdUnitID()
    }
    
    var body: some View {
        if adManager.showAds {
            // In production, wrap GADBannerView here
            // For now, show placeholder
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(height: 50)
                .overlay(
                    Text("Ad Space")
                        .font(.caption)
                        .foregroundColor(.gray)
                )
        }
    }
}

// In production, create UIViewRepresentable for GADBannerView:
/*
struct BannerAdView: UIViewRepresentable {
    let adUnitID: String
    
    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = adUnitID
        banner.rootViewController = UIApplication.shared.keyWindow?.rootViewController
        
        let request = GADRequest()
        banner.load(request)
        
        return banner
    }
    
    func updateUIView(_ uiView: GADBannerView, context: Context) {}
}
*/

