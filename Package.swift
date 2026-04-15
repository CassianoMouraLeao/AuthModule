// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "AuthModule",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "AuthModule",
            targets: ["AuthModule"]
        ),
    ],
    targets: [
        .target(
            name: "AuthModule",
            path: "Sources/AuthModule"
        ),
        .testTarget(
            name: "AuthModuleTests",
            dependencies: ["AuthModule"],
            path: "Tests/AuthModuleTests"
        ),
    ]
)
