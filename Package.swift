// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SemanticPhotoSearch",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "SemanticPhotoSearchCore",
            targets: ["SemanticPhotoSearchCore"]
        ),
    ],
    dependencies: [
        // Anthropic Swift SDK will be added in Phase 2
        // .package(url: "https://github.com/anthropics/anthropic-sdk-swift", from: "0.1.0"),
    ],
    targets: [
        // Core library (shared between macOS and iOS)
        .target(
            name: "SemanticPhotoSearchCore",
            dependencies: []
        ),
        .testTarget(
            name: "SemanticPhotoSearchCoreTests",
            dependencies: ["SemanticPhotoSearchCore"]
        ),
    ]
)
