#!/bin/sh
# Refresh the faces of the families and the haircuts from the imported rigs. Optional argument: people.
set -eu
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
export PAW_PORTRAITS="$(mktemp -d "$PWD/.local/portraits.XXXXXX")"
"$G" --path client --resolution 220x220 -s tests/portraits.gd -- people
if [ "${1:-}" != people ]; then
  "$G" --path client --resolution 220x220 -s tests/portraits.gd
fi
"${PYTHON:-python3}" tools/icons.py
"$G" --headless --path client --import
