// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Clients",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "SearchClient", targets: ["SearchClient"]),
        .library(name: "SearchClientLive", targets: ["SearchClientLive"]),
        .library(name: "HotelsClient", targets: ["HotelsClient"]),
        .library(name: "HotelsClientLive", targets: ["HotelsClientLive"]),
    ],
    dependencies: [
        .package(path: "../../Core/Networking"),
        .package(path: "../../Core/ResilientDecoding"),
        .package(path: "../../Domain/Models"),
    ],
    targets: [
        .target(
            name: "SearchClient",
            dependencies: [
                .product(name: "Models", package: "Models"),
                .product(name: "Networking", package: "Networking"),
                .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            ]
        ),
        .target(
            name: "SearchClientLive",
            dependencies: [
                "SearchClient",
                .product(name: "Networking", package: "Networking"),
                .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            ]
        ),
        .target(
            name: "HotelsClient",
            dependencies: [
                .product(name: "Models", package: "Models"),
                .product(name: "Networking", package: "Networking"),
                .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            ]
        ),
        .target(
            name: "HotelsClientLive",
            dependencies: [
                "HotelsClient",
                .product(name: "Networking", package: "Networking"),
                .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            ]
        ),
        .testTarget(
            name: "ClientsTests",
            dependencies: [
                "SearchClient",
                "SearchClientLive",
                "HotelsClient",
                "HotelsClientLive",
                .product(name: "Networking", package: "Networking"),
                .product(name: "NetworkingTestSupport", package: "Networking"),
                .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            ]
        ),
    ]
)
