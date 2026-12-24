// swift-tools-version: 5.9

import PackageDescription

// Firebase Cloud Messaging for a CMS site whose own server sends its notifications through it. A package of its own, so that
// an app without Firebase never downloads it: README.md.
let package = Package(
    name: "RipulFirebase",
    platforms: [.iOS(.v17)],
    products: [.library(name: "RipulFirebase", targets: ["RipulFirebase"])],
    dependencies: [
        .package(url: "https://github.com/ripulio/ripul-ios-sdk", from: "0.10.1"),
        .package(url: "https://github.com/firebase/firebase-ios-sdk", from: "12.0.0"),
    ],
    targets: [
        .target(name: "RipulFirebase", dependencies: [
            .product(name: "RipulAgent", package: "ripul-ios-sdk"),
            .product(name: "FirebaseMessaging", package: "firebase-ios-sdk"),
        ]),
        .testTarget(name: "RipulFirebaseTests", dependencies: ["RipulFirebase"]),
    ]
)
