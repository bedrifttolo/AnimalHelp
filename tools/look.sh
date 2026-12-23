#!/bin/sh
# Pictures of the daily work into .local/look. Stops at once if a script does not compile, and never runs longer than 75 s.
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
bad=$($G --headless --path client --check-only --script views/harbor.gd 2>&1 | grep -A1 "ERROR" | head -12)
if [ -n "$bad" ]; then echo "$bad"; exit 1; fi
$G ${RENDER:-} --path client -s tests/look.gd -- "profile=look-$(uuidgen)" "$@" >.local/look.log 2>&1 & p=$!
i=0; while kill -0 $p 2>/dev/null && [ $i -lt 75 ]; do sleep 1; i=$((i+1)); done
kill $p 2>/dev/null && echo "stopped after $i s"
grep -v "^$\|Metal\|Godot Engine\| • \|^   at\|^     at" .local/look.log | sort | uniq -c | sort -rn | head -14
