set -eu
# Turns simulators left, right and upright, and checks that the game stays sideways each time.
# Use: bash tools/turn.sh <name>=<simulator id> ... They run in turn. Pictures land in .local/turn.
# KEEP=1 leaves the simulators on, so the next run starts sooner.
mkdir -p .local/turn
python3 tools/turn/make.py .local/turn
# Build first, so a mistake here shows before any simulator starts.
xcodebuild build-for-testing -project .local/turn/Turn.xcodeproj -scheme Turn -destination 'generic/platform=iOS Simulator' \
 -derivedDataPath "$PWD/.local/turn/build" ARCHS=arm64 >.local/turn/build.log 2>&1 || { grep 'error:' .local/turn/build.log; exit 1; }
one(){
 name="$1"; id="$2"; failed=0
 xcrun simctl boot "$id" --arch=arm64 2>/dev/null || true
 xcrun simctl bootstatus "$id" -b >/dev/null
 xcrun simctl install "$id" "${APP:-.local/xcode/Build/Products/Debug-iphonesimulator/PawHarbor.app}"
 rm -f ".local/turn/$name"-*.png
 seen="$(xcrun simctl get_app_container "$id" no.potehavn.harbor data)/Documents/rendered.txt"
 touch ".local/turn/$name.started"
 xcrun simctl launch --terminate-running-process "$id" no.potehavn.harbor >/dev/null
 for i in {1..300}; do test "$seen" -nt ".local/turn/$name.started" && break; sleep 1; done
 test "$seen" -nt ".local/turn/$name.started" || { echo "FAIL $name never showed the game"; xcrun simctl io "$id" screenshot ".local/turn/$name-stuck.png" >/dev/null 2>&1 || true; test "${KEEP:-}" != "" || xcrun simctl shutdown "$id" || true; return 1; }
 TEST_RUNNER_OUT="$PWD/.local/turn/$name" xcodebuild test-without-building \
  -project .local/turn/Turn.xcodeproj -scheme Turn -destination "platform=iOS Simulator,id=$id" \
  -derivedDataPath "$PWD/.local/turn/build" -resultBundlePath "$PWD/.local/turn/$name-$$.xcresult" >".local/turn/$name.log" 2>&1 || failed=1
 grep -oE 'TURN .*|error: .*' ".local/turn/$name.log" | sort -u | sed "s/^/$name • /"
 if [ $failed = 0 ]; then python3 tools/turn/look.py ".local/turn/$name-left.png" ".local/turn/$name-right.png" || failed=1; fi
 test "${KEEP:-}" != "" || xcrun simctl shutdown "$id" || true
 test $failed = 0 && echo "PASS turn • $name"
}
# One at a time: two simulators drawing on the processor fill the memory of an 8 GB Mac and make the answers unreliable.
bad=0
for pair in "$@"; do one "${pair%%=*}" "${pair#*=}" || bad=1; done
exit $bad
