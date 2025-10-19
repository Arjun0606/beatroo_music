// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Beatroo",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "Beatroo",
            targets: ["Beatroo"]
        )
    ],
    dependencies: [
        // Firebase
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.18.0"),
        
        // Note: RevenueCat and Google Mobile Ads would be added here
        // For now, we're using StoreKit 2 natively which is built-in
        // .package(url: "https://github.com/RevenueCat/purchases-ios.git", from: "4.0.0"),
        // .package(url: "https://github.com/googleads/swift-package-manager-google-mobile-ads.git", from: "10.0.0")
    ],
    targets: [
        .target(
            name: "Beatroo",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestoreSwift", package: "firebase-ios-sdk"),
                .product(name: "FirebaseStorage", package: "firebase-ios-sdk"),
            ],
            path: "Beatroo"
        )
    ]
)

