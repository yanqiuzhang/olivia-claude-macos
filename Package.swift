// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "OliviaClaudeClient",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "OliviaClaudeClient",
            path: "Sources"
        ),
    ]
)
