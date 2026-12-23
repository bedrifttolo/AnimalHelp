set -e
g=.local/Godot.app/Contents/MacOS/Godot
"$g" --headless --path client --import >.local/import 2>&1
"$g" --path client -- --qa capture profile="${1:-preview}"
