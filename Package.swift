// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SolfecraftMacCore",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "SolfecraftMacCore",
            targets: ["SolfecraftMacCore"]
        ),
    ],
    targets: [
        .target(
            name: "SolfecraftMacCore",
            path: "SolfecraftMacCore/Sources/SolfecraftMacCore"
        ),
        .testTarget(
            name: "SolfecraftMacCoreTests",
            dependencies: ["SolfecraftMacCore"],
            path: "SolfecraftMacCore/Tests/SolfecraftMacCoreTests"
        ),
    ]
)
