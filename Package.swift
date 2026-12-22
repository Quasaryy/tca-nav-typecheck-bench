// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Bench",
  platforms: [.iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "Bench", targets: ["Bench"])
  ],
  dependencies: [
    .package(url: "https://github.com/pointfreeco/swift-composable-architecture", exact: "1.26.2"),
    .package(url: "https://github.com/pointfreeco/swift-navigation", exact: "2.11.2"),
  ],
  targets: [
    .target(
      name: "Bench",
      dependencies: [
        .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
        .product(name: "SwiftUINavigation", package: "swift-navigation"),
      ],
      swiftSettings: [.swiftLanguageMode(.v5)]
    )
  ]
)
