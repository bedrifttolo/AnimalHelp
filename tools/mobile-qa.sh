set -eu
id="$1"
name="$2"
xcrun simctl boot "$id" --arch=arm64 || true
trap 'xcrun simctl shutdown "$id" || true' EXIT
xcrun simctl bootstatus "$id" -b
if [ "${REUSE:-}" = "" ];then
 xcrun simctl install "$id" .local/xcode/Build/Products/Debug-iphonesimulator/PawHarbor.app
fi
dir="$(xcrun simctl get_app_container "$id" no.potehavn.harbor data)/Documents"
broken(){
 xcrun simctl spawn "$id" log show --last 1m --style compact --predicate 'process == "PawHarbor" AND subsystem == "no.potehavn.harbor"' 2>/dev/null | cut -c1-300 | grep "SCRIPT ERROR"
}
show(){
 touch ".local/$name.started"
 xcrun simctl launch --terminate-running-process --console "$id" no.potehavn.harbor >".local/$name.console" 2>&1 &
 for i in {1..260}; do
  sleep 1
  if [ "$dir/rendered.txt" -nt ".local/$name.started" ];then
   # The start screen loads first. Longer waits show the game behind it.
   sleep "${WAIT:-25}"
   break
  fi
  # A script that fails to load leaves an empty screen, so look for it early.
  if [ $((i % 15)) = 0 ] && broken;then return 1;fi
 done
 if ! [ "$dir/rendered.txt" -nt ".local/$name.started" ];then
  echo "FAIL $1 never showed the game"
  return 1
 fi
 xcrun simctl io "$id" screenshot "art/previews/$1.png"
}
show "$name"
# SAVE=<a local test profile> also opens that shelter. The simulator's own profile is put back.
if [ "${SAVE:-}" != "" ];then
 cp "$dir/guest" ".local/$name.guest"
 cp "$SAVE" "$dir/guest"
 shown=0
 show "$name-shelter" || shown=1
 xcrun simctl terminate "$id" no.potehavn.harbor || true
 cp ".local/$name.guest" "$dir/guest"
 test $shown = 0
fi
if grep -q '^cached=' "$dir/guest";then echo 'server state cached';else echo 'no cached state';fi
