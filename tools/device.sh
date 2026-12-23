set -eu
xcodebuild -project builds/ios/PawHarbor.xcodeproj -scheme PawHarbor -configuration Debug -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath "$PWD/.local/xcode" CODE_SIGNING_ALLOWED=NO DEVELOPMENT_TEAM= build >.local/device.log 2>&1
