#!/bin/bash
# Makes a signed test build for TestFlight. Uses the account that is signed in to Xcode and .env.testflight.
#   bash tools/testflight.sh build    export, archive and sign in builds/testflight
#   bash tools/testflight.sh upload   send the newest archive to App Store Connect. TestFlight only, never a release.
#   bash tools/testflight.sh upload external   the same, but Apple may let invited people outside the team test it
set -euo pipefail
cd "$(dirname "$0")/.."
export MOBILE_ENV=.env.testflight IOS_BUILD=builds/testflight
out="$PWD/$IOS_BUILD"; log=.local/testflight; archive="$out/PawRescue.xcarchive"
mkdir -p "$out" "$log"
case "${1:-}" in
build)
 test -f "$MOBILE_ENV" || { echo "Missing $MOBILE_ENV, see .env.mobile.example"; exit 1; }
 export BUILD_NUMBER="${BUILD_NUMBER:-$(date -u +%Y%m%d%H%M)}"
 # The local game gets its own settings back whatever happens.
 trap 'env -u MOBILE_ENV python3 tools/configure_mobile.py >/dev/null' EXIT
 python3 tools/configure_mobile.py
 grep -q '^server_url="https://' client/mobile.cfg || { echo "The test build needs an https server"; exit 1; }
 .local/Godot.app/Contents/MacOS/Godot --headless --path client --export-release iOS "$out/PawHarbor.ipa" >"$log/export.log" 2>&1
 # The settings are inside the exported game now. Tests that run at the same time need the local ones.
 env -u MOBILE_ENV python3 tools/configure_mobile.py >/dev/null
 echo "exported"
 python3 tools/apple_locale.py
 # Automatic signing wants the development identity here. Apple's distribution signature is added on upload.
 sed -i '' 's/"Apple Distribution"/"Apple Development"/g' "$out/PawHarbor.xcodeproj/project.pbxproj"
 rm -rf "$archive"
 xcodebuild -project "$out/PawHarbor.xcodeproj" -scheme PawHarbor -configuration Release -destination 'generic/platform=iOS' -archivePath "$archive" -derivedDataPath "$PWD/.local/xcode-testflight" -allowProvisioningUpdates archive >"$log/archive.log" 2>&1 || { grep -E "error:|ARCHIVE" "$log/archive.log" | head; exit 1; }
 codesign --verify --deep --strict "$archive/Products/Applications/PawHarbor.app"
 echo "PASS archived build $BUILD_NUMBER"
 ;;
upload)
 inside=true; if [ "${2:-}" = external ]; then inside=false; fi
 team="$(sed -n 's/^APPLE_TEAM_ID=//p' "$MOBILE_ENV")"
 cat >"$log/upload.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>method</key><string>app-store-connect</string><key>destination</key><string>upload</string><key>teamID</key><string>$team</string><key>signingStyle</key><string>automatic</string><key>testFlightInternalTestingOnly</key><$inside/><key>manageAppVersionAndBuildNumber</key><false/></dict></plist>
P
 xcodebuild -exportArchive -archivePath "$archive" -exportOptionsPlist "$log/upload.plist" -exportPath "$out/upload" -allowProvisioningUpdates >"$log/upload.log" 2>&1 || { grep -E "error:|EXPORT" "$log/upload.log" | head; exit 1; }
 echo "PASS uploaded. Apple needs some minutes before it shows in TestFlight."
 ;;
*) sed -n 2,5p "$0";;
esac
