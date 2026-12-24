// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "flutter_oewa",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "flutter-oewa", targets: ["flutter_oewa"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "flutter_oewa",
            dependencies: [
                "INFOnlineLibrary",
                "IOMbLibrary",
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .binaryTarget(
            name: "INFOnlineLibrary",
            path: "Frameworks/INFOnlineLibrary.xcframework"
        ),
        .binaryTarget(
            name: "IOMbLibrary",
            path: "Frameworks/IOMbLibrary.xcframework"
        )
    ]
)
