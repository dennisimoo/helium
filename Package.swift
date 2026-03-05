// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Helium",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Helium",
            path: "Sources/Helium",
            resources: [.process("Resources/Helium.entitlements")]
        )
    ]
)
