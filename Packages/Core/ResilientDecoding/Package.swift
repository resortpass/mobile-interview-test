// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ResilientDecoding",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "ResilientDecoding", targets: ["ResilientDecoding"]),
    ],
    targets: [
        .target(name: "ResilientDecoding"),
        .testTarget(name: "ResilientDecodingTests", dependencies: ["ResilientDecoding"]),
    ]
)
