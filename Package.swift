// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ZscalerCheckinator",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ZscalerCheckinator",
            path: "Sources/ZscalerCheckinator"
        )
    ]
)
