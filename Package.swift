// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "KorProfanityKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(
            name: "KorProfanityKit",
            targets: ["KorProfanityKit"]
        ),
        .library(
            name: "KorProfanityKitFoundationModels",
            targets: ["KorProfanityKitFoundationModels"]
        ),
    ],
    targets: [
        .target(
            name: "KorProfanityKit",
            path: "Sources/KorProfanityKit"
        ),
        .target(
            name: "KorProfanityKitFoundationModels",
            dependencies: ["KorProfanityKit"],
            path: "Sources/KorProfanityKitFoundationModels",
            linkerSettings: [
                .linkedFramework("FoundationModels", .when(platforms: [.iOS, .macOS])),
            ]
        ),
        .testTarget(
            name: "KorProfanityKitTests",
            dependencies: ["KorProfanityKit"],
            path: "Tests/KorProfanityKitTests"
        ),
    ]
)
