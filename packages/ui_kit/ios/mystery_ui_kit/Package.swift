// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "mystery_ui_kit",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "mystery-ui-kit", targets: ["mystery_ui_kit"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "mystery_ui_kit",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: []
        )
    ]
)
