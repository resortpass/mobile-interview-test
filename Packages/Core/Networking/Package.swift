// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Networking",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "Networking", targets: ["Networking"]),
        .library(name: "NetworkingGet", targets: ["NetworkingGet"]),
        .library(name: "NetworkingLogging", targets: ["NetworkingLogging"]),
        .library(name: "NetworkingTestSupport", targets: ["NetworkingTestSupport"]),
    ],
    dependencies: [
        .package(path: "../ResilientDecoding"),
        .package(url: "https://github.com/kean/Get", from: "2.2.1"),
    ],
    targets: [
        .target(
            name: "Networking",
            dependencies: [
                .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            ]
        ),
        .target(name: "NetworkingLogging"),
        .target(name: "NetworkingGet", dependencies: [
            "Networking",
            "NetworkingLogging",
            .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            .product(name: "Get", package: "Get"),
        ]),
        .target(name: "NetworkingTestSupport", dependencies: [
            "Networking",
            "NetworkingGet",
            "NetworkingLogging",
            .product(name: "ResilientDecoding", package: "ResilientDecoding"),
            .product(name: "Get", package: "Get"),
        ]),
        .testTarget(name: "NetworkingTests", dependencies: [
            "Networking",
        ]),
        .testTarget(name: "NetworkingTestSupportTests", dependencies: [
            "NetworkingTestSupport",
            "Networking",
            "NetworkingGet",
        ]),
        .testTarget(name: "NetworkingGetTests", dependencies: [
            "NetworkingGet",
            "NetworkingTestSupport",
            "Networking",
            .product(name: "ResilientDecoding", package: "ResilientDecoding"),
        ]),
    ]
)
