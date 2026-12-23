set -eu
# Independent suites run side by side on separate synthetic accounts.
# The load test runs alone afterwards so its timings stay meaningful.
g=.local/Godot.app/Contents/MacOS/Godot
godot(){ log=$1; want=$2; script=$3; shift 3
 "$g" --headless --path client --quit-after 30000 -s "tests/$script.gd" -- "profile=$script-$(uuidgen)" "$@" >".local/$log" 2>&1 || { cat ".local/$log"; return 1; }
 if grep -q "ERROR:" ".local/$log"; then cat ".local/$log"; return 1; fi
 grep "$want" ".local/$log"
}
pids=""
bash tools/resume.sh & pids="$pids $!"
godot west.log "PASS west" west & pids="$pids $!"
godot flow "PASS Godot UI" flow & pids="$pids $!"
godot yard "PASS yard" yard & pids="$pids $!"
godot late "PASS late" late & pids="$pids $!"
godot plan "PASS plan" plan & pids="$pids $!"
godot story.log "PASS story" story & pids="$pids $!"
# Second wave: eight programs at once is enough for one computer.
failed=0
for p in $pids; do wait "$p" || failed=1; done
pids=""
godot yard-en "PASS yard" yard english & pids="$pids $!"
godot offline "PASS offline" offline & pids="$pids $!"
godot work "PASS work" work & pids="$pids $!"
godot remind "PASS reminders" remind & pids="$pids $!"
godot rooms1.log "PASS rooms" rooms part=1 & pids="$pids $!"
godot rooms2.log "PASS rooms" rooms part=2 & pids="$pids $!"
godot room.log "PASS room" room & pids="$pids $!"
node server/tests/community.mjs & pids="$pids $!"
for p in $pids; do wait "$p" || failed=1; done
pids=""
# Third wave: the guided start, friends, phones, feasts, flags and the player's own character.
godot tour.log "PASS tour" tour & pids="$pids $!"
godot social.log "PASS social" social & pids="$pids $!"
godot phone.log "PASS phone" phone & pids="$pids $!"
godot feast.log "PASS feasts" feast & pids="$pids $!"
godot nation.log "PASS flags" nation & pids="$pids $!"
godot me.log "PASS me" me & pids="$pids $!"
godot nest.log "PASS nest" nest english & pids="$pids $!"
godot estate.log "PASS estate" estate & pids="$pids $!"
godot safety.log "PASS safety" safety & pids="$pids $!"
godot films.log "PASS films" films & pids="$pids $!"
node server/tests/accounts.mjs & pids="$pids $!"
for p in $pids; do wait "$p" || failed=1; done
test "$failed" = 0
node server/tests/network.mjs
