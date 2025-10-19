//
//  SubscriptionManager.swift
//  Beatroo
//
//  Manages Pro subscriptions via RevenueCat
//

import Foundation
import StoreKit

class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()
    
    @Published var isProUser: Bool = false
    @Published var subscriptionStatus: SubscriptionStatus = .notSubscribed
    @Published var expirationDate: Date?
    @Published var availableProducts: [Product] = []
    @Published var isLoading: Bool = false
    
    enum SubscriptionStatus {
        case notSubscribed
        case subscribed
        case expired
        case inGracePeriod
    }
    
    // Product IDs (configure these in App Store Connect)
    private let monthlyProductID = "com.beatroo.pro.monthly"
    private let annualProductID = "com.beatroo.pro.annual"
    
    private init() {}
    
    func configure() {
        Task {
            await loadProducts()
            await checkSubscriptionStatus()
        }
    }
    
    // MARK: - Load Products
    
    func loadProducts() async {
        do {
            let products = try await Product.products(for: [monthlyProductID, annualProductID])
            
            await MainActor.run {
                self.availableProducts = products.sorted { $0.price < $1.price }
            }
            
            print("✅ Loaded \(products.count) subscription products")
        } catch {
            print("❌ Failed to load products: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Check Subscription Status
    
    func checkSubscriptionStatus() async {
        await MainActor.run { isLoading = true }
        
        do {
            // Check for active subscriptions
            for await result in Transaction.currentEntitlements {
                if case .verified(let transaction) = result {
                    if transaction.productID == monthlyProductID || transaction.productID == annualProductID {
                        if let expirationDate = transaction.expirationDate {
                            await updateSubscriptionStatus(
                                isActive: expirationDate > Date(),
                                expirationDate: expirationDate
                            )
                        }
                    }
                }
            }
            
            await MainActor.run { isLoading = false }
        }
    }
    
    private func updateSubscriptionStatus(isActive: Bool, expirationDate: Date) async {
        await MainActor.run {
            self.isProUser = isActive
            self.expirationDate = expirationDate
            self.subscriptionStatus = isActive ? .subscribed : .expired
        }
        
        // Update user in Firestore
        UserManager.shared.updateProStatus(isActive, expirationDate: expirationDate)
        
        // Update ad status
        AdManager.shared.updateAdStatus()
        
        print("✅ Subscription status: \(isActive ? "Active" : "Expired")")
    }
    
    // MARK: - Purchase Subscription
    
    func purchaseSubscription(_ product: Product) async throws {
        await MainActor.run { isLoading = true }
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    // Transaction is verified, grant access
                    await transaction.finish()
                    
                    if let expirationDate = transaction.expirationDate {
                        await updateSubscriptionStatus(
                            isActive: true,
                            expirationDate: expirationDate
                        )
                    }
                    
                    // Show success
                    await showProUpgradeSuccess()
                    
                case .unverified:
                    throw SubscriptionError.verificationFailed
                }
                
            case .userCancelled:
                print("⚠️ User cancelled purchase")
                
            case .pending:
                print("⏳ Purchase pending")
                
            @unknown default:
                break
            }
            
            await MainActor.run { isLoading = false }
        } catch {
            await MainActor.run { isLoading = false }
            print("❌ Purchase failed: \(error.localizedDescription)")
            throw error
        }
    }
    
    // MARK: - Restore Purchases
    
    func restorePurchases() async throws {
        await MainActor.run { isLoading = true }
        
        do {
            try await AppStore.sync()
            await checkSubscriptionStatus()
            
            await MainActor.run { isLoading = false }
            
            print("✅ Purchases restored")
        } catch {
            await MainActor.run { isLoading = false }
            print("❌ Restore failed: \(error.localizedDescription)")
            throw SubscriptionError.restoreFailed
        }
    }
    
    // MARK: - Manage Subscription
    
    func manageSubscription() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            Task {
                do {
                    try await AppStore.showManageSubscriptions(in: scene)
                } catch {
                    print("❌ Failed to show manage subscriptions: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func showProUpgradeSuccess() async {
        // Show celebration animation
        await NotificationManager.shared.showProUpgradeNotification()
    }
    
    func getProductPrice(_ productID: String) -> String {
        if let product = availableProducts.first(where: { $0.id == productID }) {
            return product.displayPrice
        }
        return "$4.99" // Fallback
    }
    
    func getAnnualSavings() -> String {
        guard let monthly = availableProducts.first(where: { $0.id == monthlyProductID }),
              let annual = availableProducts.first(where: { $0.id == annualProductID }) else {
            return "33%"
        }
        
        let monthlyYearly = monthly.price * 12
        let savings = ((monthlyYearly - annual.price) / monthlyYearly) * 100
        
        return "\(Int(savings))%"
    }
}

// MARK: - Subscription Errors

enum SubscriptionError: LocalizedError {
    case verificationFailed
    case purchaseFailed
    case restoreFailed
    case productNotFound
    
    var errorDescription: String? {
        switch self {
        case .verificationFailed:
            return "Failed to verify purchase"
        case .purchaseFailed:
            return "Purchase failed. Please try again."
        case .restoreFailed:
            return "Failed to restore purchases"
        case .productNotFound:
            return "Subscription product not found"
        }
    }
}

// MARK: - UIApplication Extension

extension UIApplication {
    var keyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}

