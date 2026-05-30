// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MoneyField",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .watchOS(.v10),
        .visionOS(.v1),
    ],
    products: [
        .library(
            name: "MoneyField",
            targets: ["MoneyField"]
        ),
    ],
    targets: [
        .target(
            name: "MoneyField"
        ),
        .testTarget(
            name: "MoneyFieldTests",
            dependencies: ["MoneyField"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
