#!/bin/bash
# Client tests side by side, each at most 100 s. Usage: client-tests.sh flow yard late ...
cd "$(dirname "$0")/.."
G=.local/Godot.app/Contents/MacOS/Godot
bad=$($G --headless --path client --check-only --script views/harbor.gd 2>&1 | grep -A1 "ERROR" | head -12)
if [ -n "$bad" ]; then echo "$bad"; exit 1; fi
fail=0; pids=()
one(){ t=${1%%:*}; more=""; [ "$t" != "$1" ] && more=${1#*:}; log=.local/$t$more.log
 $G --headless --path client -s "tests/$t.gd" -- "profile=$t-$(uuidgen)" $more >$log 2>&1 & p=$!
 i=0; while kill -0 $p 2>/dev/null && [ $i -lt 100 ]; do sleep 1; i=$((i+1)); done
 kill $p 2>/dev/null && { echo "TIMEOUT $1"; tail -5 $log; return 1; }
 if grep -q "ERROR:" $log || ! grep -q "PASS" $log; then echo "FAIL $1"; grep -A4 "ERROR:" $log | grep -v "^--" | head -9; return 1; fi
 grep PASS $log; }
for t in "$@"; do one "$t" & pids+=($!); done
for p in "${pids[@]}"; do wait $p || fail=1; done
exit $fail
