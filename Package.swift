// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "catlock",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "CatDetector"),
        .executableTarget(name: "catlock", dependencies: ["CatDetector"]),
        .testTarget(name: "CatDetectorTests", dependencies: ["CatDetector"]),
    ]
)
