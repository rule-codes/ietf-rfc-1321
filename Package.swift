// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-1321",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 1321", targets: ["IETF RFC 1321"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "IETF RFC 1321",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 1321 Tests",
            dependencies: [
                .target(name: "IETF RFC 1321"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
