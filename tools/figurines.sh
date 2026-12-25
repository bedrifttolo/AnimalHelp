#!/bin/sh
# The small animals on statues, music boxes and the like: baked from the real ones, so everything on the island matches.
set -e
cd "$(dirname "$0")/.."
.local/Godot.app/Contents/MacOS/Godot --headless --path client -s tests/figurine.gd 2>&1 | grep "PASS\|ERROR"
blender -b -P tools/blender/figurines.py 2>&1 | grep "triangles\|Error"
