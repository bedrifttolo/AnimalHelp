#!/bin/sh
# Pictures of everything people wear, for the dressing room: client/art/robe. Run after tools/avatar and tools/robe.py.
cd "$(dirname "$0")/.." || exit 1
G=.local/Godot.app/Contents/MacOS/Godot
$G --headless --path client --import >/dev/null 2>&1 || true
for r in "icons 0 7" "icons 7 14" "icons 14 99" "looks"; do
  # shellcheck disable=SC2086
  $G --path client --script tests/robe.gd -- $r 2>&1 | grep "PASS\|ERROR" &
done
wait
$G --headless --path client --import >/dev/null 2>&1 || true
# Kept small in the app: the sheets are pictures of cloth, not of letters.
sed -i '' -e 's|^compress/mode=.*|compress/mode=1|' -e 's|^compress/lossy_quality=.*|compress/lossy_quality=0.88|' client/art/robe/*.import
$G --headless --path client --import >/dev/null 2>&1 || true
