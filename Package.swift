// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "quick-screen-record",
    platforms: [
        .macOS(.v15)
    ],
    targets: [
        .executableTarget(
            name: "quick-screen-record",
            path: "Sources/quick-screen-record"
        )
    ]
)
