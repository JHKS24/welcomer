// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "Welcomer",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "WelcomerCore", targets: ["WelcomerCore"]),
        .library(name: "WelcomerAppSupport", targets: ["WelcomerAppSupport"]),
        .executable(name: "Welcomer", targets: ["Welcomer"])
    ],
    targets: [
        .target(
            name: "WelcomerCore",
            path: "Sources/WelcomerCore"
        ),
        .target(
            name: "WelcomerAppSupport",
            dependencies: ["WelcomerCore"],
            path: "Sources/WelcomerAppSupport"
        ),
        .executableTarget(
            name: "Welcomer",
            dependencies: ["WelcomerCore", "WelcomerAppSupport"],
            path: "Sources/Welcomer"
        ),
        .testTarget(
            name: "WelcomerCoreTests",
            dependencies: ["WelcomerCore"],
            path: "Tests/WelcomerCoreTests"
        )
    ]
)
