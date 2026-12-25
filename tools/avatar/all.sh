#!/bin/sh
# Runs one of the makers in several programs at once: tools/avatar/all.sh cuts [how many]
cd "$(dirname "$0")/../.." || exit 1
n=${2:-3}; i=0
while [ "$i" -lt "$n" ]; do blender -b -P "tools/avatar/$1.py" -- part $i $n 2>&1 | grep -E "PIECE|ALL|Error|line " & i=$((i + 1)); done
wait
