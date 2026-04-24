// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Spkr",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "Spkr",
            targets: ["Spkr"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/soffes/HotKey", from: "0.2.0")
    ],
    targets: [
        .executableTarget(
            name: "Spkr",
            dependencies: ["HotKey"],
            path: "Sources/Spkr"
        )
    ]
)