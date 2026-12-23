// swift-tools-version: 6.0
// Checks that the patched polyfill is still chosen on an iOS 16 deployment target,
// where SwiftUI's navigationDestination(item:destination:) is unavailable.
import PackageDescription

let package = Package(
  name: "IOS16Check",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "IOS16Check", targets: ["IOS16Check"])],
  dependencies: [.package(path: "../Patched/swift-navigation")],
  targets: [
    .target(
      name: "IOS16Check",
      dependencies: [.product(name: "SwiftUINavigation", package: "swift-navigation")]
    )
  ]
)
