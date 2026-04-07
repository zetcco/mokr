// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "mokr",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "mokr", targets: ["mokr"])
    ],
    targets: [
        .executableTarget(
            name: "mokr",
            path: "Sources"
        )
    ]
)
