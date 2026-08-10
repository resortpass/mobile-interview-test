// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Models",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "Models", targets: ["Models"]),
    ],
    targets: [
        .target(name: "Models"),
    ]
)
