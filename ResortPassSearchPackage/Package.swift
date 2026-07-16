// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ResortPassSearchPackage",
    platforms: [
        .iOS("16.0"),
        // Host-only floor keeps package builds on Perception instead of native Observation.
        .macOS("13.0"),
    ],
    products: [
        .library(name: "AppFeature", targets: ["AppFeature"]),
        .library(name: "HotelListingsFeature", targets: ["HotelListingsFeature"]),
        .library(name: "PlacesSearchFeature", targets: ["PlacesSearchFeature"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Models", targets: ["Models"]),
        .library(name: "ResortPassSearchAPIClient", targets: ["ResortPassSearchAPIClient"]),
        .library(name: "Services", targets: ["Services"]),
    ],
    dependencies: [
        .package(url: "https://github.com/kean/Nuke", from: "13.0.6"),
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", from: "1.20.0"),
        .package(url: "https://github.com/apple/swift-openapi-runtime", from: "1.8.0"),
        .package(url: "https://github.com/apple/swift-openapi-urlsession", from: "1.0.0"),
        .package(url: "https://github.com/pointfreeco/swift-dependencies", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "AppFeature",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                "DesignSystem",
                "HotelListingsFeature",
                "PlacesSearchFeature",
            ],
        ),
        .target(
            name: "PlacesSearchFeature",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                "DesignSystem",
                "Models",
                "Services",
            ],
        ),
        .target(
            name: "HotelListingsFeature",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "NukeUI", package: "Nuke"),
                "DesignSystem",
                "Models",
                "Services",
            ],
        ),
        .target(
            name: "DesignSystem",
            resources: [
                .process("Resources/Colors.xcassets"),
                // Preserve the Fonts subdirectory expected by BrandFontRegistration.
                .copy("Resources/Fonts"),
            ],
        ),
        .target(
            name: "Models",
        ),
        .target(
            name: "ResortPassSearchAPIClient",
            dependencies: [
                .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
                .product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession"),
                .product(name: "Dependencies", package: "swift-dependencies"),
                .product(name: "DependenciesMacros", package: "swift-dependencies"),
            ],
            exclude: ["openapi.yaml", "openapi-generator-config.yaml"],
        ),
        .target(
            name: "Services",
            dependencies: [
                "Models",
                "ResortPassSearchAPIClient",
                .product(name: "Dependencies", package: "swift-dependencies"),
                .product(name: "DependenciesMacros", package: "swift-dependencies"),
            ],
        ),
        .testTarget(
            name: "AppFeatureTests",
            dependencies: ["AppFeature"],
        ),
        .testTarget(
            name: "PlacesSearchFeatureTests",
            dependencies: ["PlacesSearchFeature"],
        ),
        .testTarget(
            name: "HotelListingsFeatureTests",
            dependencies: ["HotelListingsFeature"],
        ),
        .testTarget(
            name: "DesignSystemTests",
            dependencies: ["DesignSystem"],
        ),
        // Verbatim staging fixtures catch drift between openapi.yaml and real responses.
        .testTarget(
            name: "ServicesTests",
            dependencies: ["Services"],
            resources: [.process("Fixtures")],
        ),
    ],
)
