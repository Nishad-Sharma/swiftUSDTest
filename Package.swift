// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "SwiftUsdTest",
    platforms: [
        .macOS(.v15)
    ],
    dependencies: [
        .package(url: "https://github.com/apple/SwiftUsd", from: "5.2.0"),
    ],
    targets: [
        .executableTarget(
            name: "SwiftUsdLoader",
            dependencies: [
                .product(name: "OpenUSD", package: "SwiftUsd")
            ],
            swiftSettings: [
                .interoperabilityMode(.Cxx)
            ]
        ),
    ],
    cxxLanguageStandard: .gnucxx17
)