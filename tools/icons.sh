#!/bin/sh
# Draws every button, item and building picture from the 3D models, then adds a dark rim.
# Names as arguments draw only those, "new" only what is missing.
set -e
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
rm -rf .local/icons; mkdir -p .local/icons
jobs=""
for part in 0 1 2; do
  $G --path client --resolution 200x200 -s tests/icons.gd -- part=$part/3 "$@" > .local/icons$part.log 2>&1 & jobs="$jobs $!"
done
for job in $jobs; do wait "$job"; done
grep -h "PASS\|SCRIPT ERROR" .local/icons?.log
python3 tools/icons.py
$G --headless --path client --import >/dev/null 2>&1 || true
