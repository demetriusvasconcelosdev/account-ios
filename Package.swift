// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "AccountCore", platforms: [.iOS(.v17), .macOS(.v14)],
  products: [.library(name: "AccountCore", targets: ["AccountCore"])],
  targets: [
    .target(name: "AccountCore"),
    .testTarget(name: "AccountCoreTests", dependencies: ["AccountCore"]),
  ])
