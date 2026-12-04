// swift-tools-version: 5.9

import PackageDescription

// element-hq/swift-ogg 0.0.4, with libogg 1.3.4 built from source.
let package = Package(
    name: "SwiftOGG",
    platforms: [.iOS(.v10), .macOS(.v10_15)],
    products: [.library(name: "SwiftOGG", targets: ["SwiftOGG"])],
    dependencies: [.package(url: "https://github.com/vector-im/opus-swift", exact: "0.8.4")],
    targets: [
        .target(
            name: "SwiftOGG",
            dependencies: ["Copustools", "YbridOgg", .product(name: "YbridOpus", package: "opus-swift")],
            resources: [.copy("LICENCE")]
        ),
        .target(name: "Copustools"),
        .target(name: "YbridOgg", resources: [.copy("COPYING")])
    ]
)
