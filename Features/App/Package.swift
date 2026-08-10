// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "App",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "AppFeature", targets: ["AppFeature"]),
    ],
    dependencies: [
        .package(path: "../../Packages/Core/Networking"),
        .package(path: "../../Packages/Services/Clients"),
        .package(path: "../../Packages/Core/Storage"),
        .package(path: "../../Packages/DesignSystem"),
        .package(path: "../../Packages/Domain/Repositories"),
        .package(path: "../../Packages/Domain/Models"),
        .package(path: "../Search"),
        .package(path: "../Details"),
    ],
    targets: [
        // The coordinator: composition root + navigation wiring the two features together.
        .target(name: "AppFeature", dependencies: [
            .product(name: "NetworkingGet", package: "Networking"),   // the ONLY place the app links Get
            .product(name: "SearchClient", package: "Clients"),
            .product(name: "SearchClientLive", package: "Clients"),
            .product(name: "HotelsClient", package: "Clients"),
            .product(name: "HotelsClientLive", package: "Clients"),
            .product(name: "Storage", package: "Storage"),
            .product(name: "StorageFactory", package: "Storage"),
            .product(name: "Models", package: "Models"),
            .product(name: "DesignSystem", package: "DesignSystem"),
            .product(name: "DesignSystemNuke", package: "DesignSystem"),
            .product(name: "SearchRepository", package: "Repositories"),
            .product(name: "SearchRepositoryLive", package: "Repositories"),
            .product(name: "HotelsRepository", package: "Repositories"),
            .product(name: "HotelsRepositoryLive", package: "Repositories"),
            .product(name: "SearchFeature", package: "Search"),
            .product(name: "DetailsFeature", package: "Details"),
        ]),
    ]
)
