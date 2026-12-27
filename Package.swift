// swift-tools-version: 5.9

import PackageDescription

// Modular Firebase integrations for CMS apps built on Ripul's SDK (Messaging, Firestore location trails,
// Analytics & Crashlytics). Kept outside RipulAgent so apps without Firebase never download it.
let package = Package(
    name: "RipulFirebase",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "RipulFirebase", targets: ["RipulFirebase"]),
        .library(name: "RipulFirebaseTrails", targets: ["RipulFirebaseTrails"]),
        .library(name: "RipulFirebaseAnalytics", targets: ["RipulFirebaseAnalytics"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ripulio/ripul-ios-sdk", from: "0.10.17"),
        .package(url: "https://github.com/firebase/firebase-ios-sdk", "11.0.0"..<"13.0.0"),
    ],
    targets: [
        .target(name: "RipulFirebaseCore", dependencies: [
            .product(name: "FirebaseCore", package: "firebase-ios-sdk"),
        ]),
        .target(name: "RipulFirebase", dependencies: [
            "RipulFirebaseCore",
            .product(name: "RipulAgent", package: "ripul-ios-sdk"),
            .product(name: "FirebaseMessaging", package: "firebase-ios-sdk"),
        ]),
        .target(name: "RipulFirebaseTrails", dependencies: [
            "RipulFirebaseCore",
            .product(name: "RipulAgent", package: "ripul-ios-sdk"),
            .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
            .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
        ]),
        .target(name: "RipulFirebaseAnalytics", dependencies: [
            "RipulFirebaseCore",
            .product(name: "RipulAgent", package: "ripul-ios-sdk"),
            .product(name: "FirebaseAnalytics", package: "firebase-ios-sdk"),
            .product(name: "FirebaseCrashlytics", package: "firebase-ios-sdk"),
        ]),
        .testTarget(name: "RipulFirebaseTests", dependencies: ["RipulFirebaseCore", "RipulFirebase"]),
    ]
)
