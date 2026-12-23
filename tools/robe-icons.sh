#!/bin/sh
# Pictures of the player's clothes for the wardrobe window. Run after tools/robe-art.sh.
set -e
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
$G --headless --path client --import >/dev/null 2>&1 || true
rm -rf .local/icons
$G --path client --resolution 200x200 -s tests/robe.gd -- icons 2>&1 | grep "PASS\|ERROR"
python3 tools/icons.py
$G --headless --path client --import >/dev/null 2>&1 || true
