// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "LinebLaunchKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v10_15)
    ],
    products: [
        .library(
            name: "LinebLaunchKit",
            targets: ["LinebLaunchKit"]
        )
    ],
    targets: [
        .target(name: "LinebLaunchKit")
    ]
)
