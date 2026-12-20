// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KomaReader",
    platforms: [
        .iOS(.v17),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "KomaReader",
            targets: ["KomaReader"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.7.0")
    ],
    targets: [
        .target(
            name: "KomaReader",
            dependencies: [
                .product(name: "SwiftSoup", package: "SwiftSoup")
            ],
            path: "Sources/KomaReader"
        )
    ]
)