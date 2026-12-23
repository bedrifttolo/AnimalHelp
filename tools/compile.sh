#!/bin/sh
# Compile check of the given scripts (default: the main scene), four at a time. Fast gate before any test run.
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
[ $# -eq 0 ] && set -- views/harbor.gd
out=$(printf '%s\n' "$@" | xargs -P 4 -I{} sh -c "$G --headless --path client --check-only --script {} 2>&1 | grep -A1 'SCRIPT ERROR'" | sort -u | head -24)
if [ -n "$out" ]; then echo "$out"; exit 1; fi
echo "PASS compile $#"
