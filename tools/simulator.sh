set -eu
cp .local/godot-4.5.1-stable/bin/*simulator*.a builds/ios/PawHarbor.xcframework/ios-arm64_x86_64-simulator/libgodot.a
xcodebuild -project builds/ios/PawHarbor.xcodeproj -scheme PawHarbor -configuration Debug -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath "$PWD/.local/xcode" ARCHS=arm64 ONLY_ACTIVE_ARCH=YES CODE_SIGNING_ALLOWED=NO DEVELOPMENT_TEAM= build >.local/xcode.log 2>&1
