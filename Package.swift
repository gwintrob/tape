// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "tape",
    platforms: [
        .macOS(.v15)
    ],
    targets: [
        .executableTarget(
            name: "tape",
            path: "Sources/tape"
        )
    ]
)
