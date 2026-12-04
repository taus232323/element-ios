// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "Sentry",
    products: [.library(name: "Sentry-Dynamic", targets: ["Sentry-Dynamic"])],
    targets: [
        // The vendor includes matching dSYMs with the dynamic framework.
        .binaryTarget(
            name: "Sentry-Dynamic",
            url: "https://github.com/getsentry/sentry-cocoa/releases/download/9.33.0/Sentry-Dynamic.xcframework.zip",
            checksum: "02615a62509df7b4cc3a4b49c6f818f29d48b355323afb02c6a30464fb723fa9"
        )
    ]
)
