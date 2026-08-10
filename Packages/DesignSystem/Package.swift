// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DesignSystem",
    defaultLocalization: "en",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "DesignSystemNuke", targets: ["DesignSystemNuke"]),
    ],
    dependencies: [
        .package(url: "https://github.com/kean/Nuke", from: "12.0.0"),
    ],
    targets: [
        .target(
            name: "DesignSystem",
            resources: [.process("Resources")]
        ),
        .target(
            name: "DesignSystemNuke",
            dependencies: [
                "DesignSystem",
                .product(name: "Nuke", package: "Nuke"),
            ]
        ),
        .testTarget(
            name: "DesignSystemTests",
            dependencies: ["DesignSystem"]
        ),
    ]
)
