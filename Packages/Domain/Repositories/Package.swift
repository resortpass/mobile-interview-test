// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Repositories",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "SearchRepository", targets: ["SearchRepository"]),
        .library(name: "SearchRepositoryLive", targets: ["SearchRepositoryLive"]),
        .library(name: "HotelsRepository", targets: ["HotelsRepository"]),
        .library(name: "HotelsRepositoryLive", targets: ["HotelsRepositoryLive"]),
    ],
    dependencies: [
        .package(path: "../../Core/Storage"),
        .package(path: "../../Services/Clients"),
        .package(path: "../Models"),
    ],
    targets: [
        .target(
            name: "SearchRepository",
            dependencies: [
                .product(name: "Models", package: "Models"),
            ]
        ),
        .target(
            name: "SearchRepositoryLive",
            dependencies: [
                "SearchRepository",
                .product(name: "SearchClient", package: "Clients"),
                .product(name: "Storage", package: "Storage"),
            ]
        ),
        .target(
            name: "HotelsRepository",
            dependencies: [
                .product(name: "Models", package: "Models"),
            ]
        ),
        .target(
            name: "HotelsRepositoryLive",
            dependencies: [
                "HotelsRepository",
                .product(name: "HotelsClient", package: "Clients"),
                .product(name: "Storage", package: "Storage"),
            ]
        ),
        .testTarget(
            name: "RepositoriesTests",
            dependencies: [
                "SearchRepository",
                "SearchRepositoryLive",
                "HotelsRepository",
                "HotelsRepositoryLive",
                .product(name: "Storage", package: "Storage"),
                .product(name: "StorageSwiftData", package: "Storage"),
            ]
        ),
    ]
)
