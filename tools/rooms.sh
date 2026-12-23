#!/bin/sh
# One story played by hand, one on buttons, side by side. Pictures in .local/rooms. Never longer than 60 s.
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
sh tools/compile.sh views/harbor.gd tests/rooms.gd || exit 1
jobs=""
for part in 1 2; do $G --path client -s tests/rooms.gd -- "profile=rooms-$(uuidgen)" part=$part "$@" >.local/rooms$part.log 2>&1 & jobs="$jobs $!"; done
( sleep 60; kill $jobs 2>/dev/null && echo "stopped after 60 s" ) & guard=$!
for j in $jobs; do wait $j; done
kill $guard 2>/dev/null
cat .local/rooms1.log .local/rooms2.log | grep "ERROR\|PASS\|^   *at:\|\[0\]" | sort | uniq -c | sort -rn | head -12
[ "$(cat .local/rooms1.log .local/rooms2.log | grep -c PASS)" = 2 ] && ! cat .local/rooms1.log .local/rooms2.log | grep -q ERROR
