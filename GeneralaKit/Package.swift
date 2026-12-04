// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "GeneralaKit",
    defaultLocalization: "es",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "GeneralaKit", targets: ["GeneralaKit"])
    ],
    targets: [
        .target(name: "GeneralaKit"),
        .testTarget(name: "GeneralaKitTests", dependencies: ["GeneralaKit"])
    ]
)
