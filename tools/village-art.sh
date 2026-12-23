#!/bin/sh
# Builds client/art/village/*.glb from the scripts in tools/blender. About fifteen seconds; names as arguments build only those.
set -e
cd "$(dirname "$0")/.."
mkdir -p client/art/village .local
jobs=""
for part in 0 1 2 3; do
  blender -b -P tools/blender/village.py -- $part 4 "$@" > .local/village$part.log 2>&1 &
  jobs="$jobs $!"
done
for job in $jobs; do wait "$job"; done
if grep -hE "Error|Traceback" .local/village?.log; then exit 1; fi
grep -h triangles .local/village?.log | awk '{n+=$2} END {print NR" models, "n" triangles"}'
# Only what changed is imported.
[ -x .local/Godot.app/Contents/MacOS/Godot ] && .local/Godot.app/Contents/MacOS/Godot --headless --path client --import >/dev/null 2>&1 || true
