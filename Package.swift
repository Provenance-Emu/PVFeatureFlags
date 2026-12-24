// swift-tools-version: 6.0
import Foundation
import PackageDescription

// The release workflow stamps this declaration on the tagged commit.
let binaryRelease: (version: String, checksums: [String: String])? = ("1.0.0", ["PVFeatureFlags": "1e140c9b2ab598f4ce66cb36d8fb54e5ca3cb7b59df2696b6299d3666fbd7009"])
let environment = ProcessInfo.processInfo.environment
let buildFromSource = binaryRelease == nil || environment["PV_BUILD_FROM_SOURCE"] != nil
let buildingRelease = environment["PV_XCFRAMEWORK_BUILD"] != nil

let binaryTargets: [Target] = binaryRelease.map { release in
    release.checksums.sorted { $0.key < $1.key }.map { module, checksum in
        .binaryTarget(
            name: module,
            url: "https://github.com/Provenance-Emu/PVFeatureFlags/releases/download/\(release.version)/\(module).xcframework.zip",
            checksum: checksum
        )
    }
} ?? []

let package = Package(
    name: "PVFeatureFlags",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .watchOS(.v9),
        .visionOS(.v1),
        .macCatalyst(.v17)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "PVFeatureFlags",
            type: buildingRelease && buildFromSource ? .dynamic : nil, targets: ["PVFeatureFlags"]),
    ],
    targets: buildFromSource ? [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "PVFeatureFlags",
            resources: [.process("Resources")]),
    ] + (buildingRelease ? [] : [
        .testTarget(
            name: "PVFeatureFlagsTests",
            dependencies: ["PVFeatureFlags"]
        ),
    ]) : binaryTargets
)
