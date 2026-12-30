// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Chud",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Chud"),
        .testTarget(name: "ChudTests", dependencies: ["Chud"]),
    ]
)
