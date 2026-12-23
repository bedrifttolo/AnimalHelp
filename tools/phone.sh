#!/bin/bash
# Puts a test build on a paired iPhone or iPad. Uses a signing certificate and profile that are already on this Mac and
# does not change anything in the Apple account.
#   bash tools/phone.sh build              make and sign the app in builds/phone
#   bash tools/phone.sh install <device>   put it on the device and open it (xcrun devicectl list devices)
#   bash tools/phone.sh server             let devices on the same Wi-Fi reach the test server, until ctrl-C
# The app asks to use the local network the first time. The test server has test keys: only use it on a network you trust.
set -euo pipefail
cd "$(dirname "$0")/.."
export IOS_BUILD=builds/phone
port=17350
app=".local/xcode-phone/Build/Products/Debug-iphoneos/PawHarbor.app"
case "${1:-}" in
build)
 host="$(scutil --get LocalHostName).local"
 mkdir -p "$IOS_BUILD" .local/phone-build
 cp client/mobile.cfg .local/phone-build/mobile.cfg
 trap 'cp .local/phone-build/mobile.cfg client/mobile.cfg' EXIT
 sed "s#^server_url=.*#server_url=\"http://$host:$port/v2/\"#" .local/phone-build/mobile.cfg >client/mobile.cfg
 .local/Godot.app/Contents/MacOS/Godot --headless --path client --export-debug iOS "$PWD/$IOS_BUILD/PawHarbor.ipa" >.local/phone-build/export.log 2>&1
 python3 tools/apple_locale.py
 xcodebuild -project "$IOS_BUILD/PawHarbor.xcodeproj" -scheme PawHarbor -configuration Debug -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath "$PWD/.local/xcode-phone" CODE_SIGNING_ALLOWED=NO DEVELOPMENT_TEAM= build >.local/phone-build/xcode.log 2>&1
 # The newest profile on this Mac that fits any app.
 best=""
 for f in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"/*.mobileprovision; do
  security cms -D -i "$f" >.local/phone-build/p.plist 2>/dev/null || continue
  id=$(plutil -extract Entitlements.application-identifier raw .local/phone-build/p.plist)
  case "$id" in *'.*') best="$f"; team="${id%%.*}"; cp .local/phone-build/p.plist .local/phone-build/best.plist;; esac
 done
 rm -f .local/phone-build/p.plist
 test -n "$best" || { echo "No signing profile for any app on this Mac. Open Xcode and sign in first."; exit 1; }
 plutil -extract Entitlements xml1 -o .local/phone-build/ent.plist .local/phone-build/best.plist
 plutil -replace application-identifier -string "$team.no.potehavn.harbor" .local/phone-build/ent.plist
 plutil -replace keychain-access-groups -json "[\"$team.no.potehavn.harbor\"]" .local/phone-build/ent.plist
 cp "$best" "$app/embedded.mobileprovision"
 for f in "$app"/Frameworks/* "$app"/*.dylib; do [ -e "$f" ] && codesign --force --sign "Apple Development" "$f"; done
 codesign --force --sign "Apple Development" --entitlements .local/phone-build/ent.plist --generate-entitlement-der "$app"
 codesign --verify --deep --strict "$app"
 rm -f .local/phone-build/best.plist
 echo "PASS signed: $app"
 ;;
install)
 xcrun devicectl device install app --device "$2" "$app"
 xcrun devicectl device process launch --device "$2" no.potehavn.harbor
 ;;
server)
 curl -fsS http://127.0.0.1:7350/healthcheck >/dev/null || { echo "Start the server first: make server"; exit 1; }
 echo "Devices on this Wi-Fi can now play. Stop with ctrl-C."
 exec node -e "require('net').createServer(a=>{const b=require('net').connect(7350,'127.0.0.1');a.pipe(b);b.pipe(a);const end=()=>{a.destroy();b.destroy()};a.on('error',end);b.on('error',end)}).listen($port)"
 ;;
*) sed -n 2,8p "$0";;
esac
