set -eu
# Both exports use the same Godot cache and run in turn. The compilers then run side by side.
# Device and simulator share derived data, so they stay in one lane.
bash tools/export.sh Android >.local/android-export 2>&1
bash tools/apple.sh >.local/apple-final 2>&1
bash tools/studio.sh >.local/android-final 2>&1 & gradle=$!
(bash tools/device.sh && bash tools/simulator.sh) & xcode=$!
failed=0
wait $gradle || failed=1
wait $xcode || failed=1
test $failed = 0
grep 'BUILD SUCCEEDED' .local/{device,xcode}.log
grep -E '^Verifies|BUILD SUCCESSFUL' .local/android-final
shasum -a 256 builds/PawHarbor.apk builds/android/build/outputs/apk/standard/debug/android_debug.apk builds/ios/PawHarbor.pck >docs/checksums.txt
