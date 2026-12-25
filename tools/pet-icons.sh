#!/bin/sh
# Portraits of every animal in every colour, for client/art/kin. Run after tools/pet-art.sh.
set -e
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
for part in 0 1 2; do "$G" --path client --resolution 220x220 -s tests/kin.gd -- $part 3 2>&1 | grep "PASS\|ERROR" & done
wait
"${PYTHON:-python3}" tools/kin.py
rm -r .local/kin
"$G" --headless --path client --import
