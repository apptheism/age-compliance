// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "ApptheismAgeCompliance",
  platforms: [.iOS(.v18), .macOS(.v15)],
  products: [
    .library(name: "ApptheismAgeCompliance", targets: ["ApptheismAgeCompliance"])
  ],
  targets: [
    .binaryTarget(
      name: "ApptheismAgeCompliance",
      path: "ApptheismAgeCompliance.xcframework"
    )
  ]
)
