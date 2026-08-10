// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Search",
    defaultLocalization: "en",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "SearchFeature", targets: ["SearchFeature"]),
    ],
    dependencies: [
        .package(path: "../../Packages/Domain/Models"),
        .package(path: "../../Packages/Domain/Repositories"),
        .package(path: "../../Packages/DesignSystem"),
    ],
    targets: [
        .target(
            name: "SearchFeature",
            dependencies: [
                .product(name: "SearchRepository", package: "Repositories"),
                .product(name: "Models", package: "Models"),
                .product(name: "DesignSystem", package: "DesignSystem"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "SearchFeatureTests",
            dependencies: [
                "SearchFeature",
                .product(name: "SearchRepository", package: "Repositories"),
                .product(name: "Models", package: "Models"),
            ]
        ),
    ]
)
