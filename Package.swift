// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Music-Player",
    platforms: [
        .macOS(.v13)  // ensures SwiftUI and AVFoundation are available
    ],
    products: [
        .executable(
            name: "Music-Player",
            targets: ["Music-Player"]
        )
    ],
    dependencies: [
        // Add optional Swift packages here if you want later (e.g. Lottie, SQLite.swift)
    ],
    targets: [
        .executableTarget(
            name: "Music-Player",
            dependencies: [],
            path: "Sources",
            resources: [
                // Include app resources (album art, icons, etc.)
                .process("Assets")
            ]
        )
    ]
)
