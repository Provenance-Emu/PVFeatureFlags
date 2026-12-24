#!/bin/bash
set -euo pipefail
version=${1:-1.0.0}
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
tmp=$(mktemp -d)
cd "$tmp"
mkdir Sources
cat > Package.swift <<EOF
// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "Probe", platforms: [.macOS(.v14)],
    dependencies: [.package(url: "https://github.com/Provenance-Emu/PVFeatureFlags.git", exact: "$version")],
    targets: [.executableTarget(name: "Probe", dependencies: [.product(name: "PVFeatureFlags", package: "PVFeatureFlags")], path: "Sources")]
)
EOF
cat > Sources/main.swift <<'EOF'
import PVFeatureFlags
precondition(PVFeatureFlags().loadBundledConfiguration())
EOF
xcrun swift build --disable-keychain --disable-netrc -j 3
bin=$(xcrun swift build --disable-keychain --disable-netrc --show-bin-path)
otool -L "$bin/Probe" | grep 'PVFeatureFlags.framework/'
DYLD_FRAMEWORK_PATH="$bin" "$bin/Probe"
