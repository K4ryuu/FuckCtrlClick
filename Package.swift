// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FuckCtrlClick",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "FuckCtrlClick"),
        .testTarget(name: "FuckCtrlClickTests", dependencies: ["FuckCtrlClick"], path: "tests/FuckCtrlClickTests"),
    ]
)
