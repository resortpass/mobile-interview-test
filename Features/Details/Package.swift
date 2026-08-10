// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Details",
    defaultLocalization: "en",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "DetailsFeature", targets: ["DetailsFeature"]),
    ],
    dependencies: [
        .package(path: "../../Packages/Domain/Models"),
        .package(path: "../../Packages/Domain/Repositories"),
        .package(path: "../../Packages/DesignSystem"),
    ],
    targets: [
        .target(
            name: "DetailsFeature",
            dependencies: [
                .product(name: "HotelsRepository", package: "Repositories"),
                .product(name: "Models", package: "Models"),
                .product(name: "DesignSystem", package: "DesignSystem"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "DetailsFeatureTests",
            dependencies: [
                "DetailsFeature",
                .product(name: "HotelsRepository", package: "Repositories"),
                .product(name: "Models", package: "Models"),
            ]
        ),
    ]
)
