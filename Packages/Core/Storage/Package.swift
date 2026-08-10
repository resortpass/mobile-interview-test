// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Storage",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "Storage", targets: ["Storage"]),
        .library(name: "StorageSwiftData", targets: ["StorageSwiftData"]),
        .library(name: "StorageFactory", targets: ["StorageFactory"]),
    ],
    dependencies: [
        .package(path: "../../Domain/Models"),
    ],
    targets: [
        .target(name: "Storage"),
        .target(
            name: "StorageSwiftData",
            dependencies: [
                "Storage",
                .product(name: "Models", package: "Models"),
            ]
        ),
        .target(
            name: "StorageFactory",
            dependencies: [
                "Storage",
                "StorageSwiftData",
            ]
        ),
        .testTarget(
            name: "StorageTests",
            dependencies: [
                "Storage",
                "StorageSwiftData",
                .product(name: "Models", package: "Models"),
            ]
        ),
    ]
)
