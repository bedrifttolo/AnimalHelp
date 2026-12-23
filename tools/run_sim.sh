set -eu
device="${1:-iPhone-17-Pro}"
id="${QA_ID:-$(xcrun simctl create "Paw Rescue QA" "com.apple.CoreSimulator.SimDeviceType.$device" com.apple.CoreSimulator.SimRuntime.iOS-26-5)}"
echo "$id"
bash tools/mobile-qa.sh "$id" "$device"
