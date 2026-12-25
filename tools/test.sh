set -eu
# Independent suites run side by side on separate synthetic accounts.
# The load test runs alone afterwards so its timings stay meaningful.
g=.local/Godot.app/Contents/MacOS/Godot
godot(){ log=$1; want=$2; script=$3; shift 3
 "$g" --headless --path client --quit-after 30000 -s "tests/$script.gd" -- "profile=$script-$(uuidgen)" "$@" >".local/$log" 2>&1 || { cat ".local/$log"; return 1; }
 if grep -q "ERROR:" ".local/$log"; then cat ".local/$log"; return 1; fi
 grep "$want" ".local/$log"
}
# The shelter everybody can visit, on this computer. Left alone when it is already there.
node tools/tolo.mjs create
pids=""
bash tools/resume.sh & pids="$pids $!"
godot west.log "PASS west" west & pids="$pids $!"
godot flow "PASS Godot UI" flow & pids="$pids $!"
godot yard "PASS yard" yard & pids="$pids $!"
godot late "PASS late" late & pids="$pids $!"
godot plan "PASS plan" plan & pids="$pids $!"
godot companions.log "PASS companions" companions & pids="$pids $!"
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
godot fittings0.log "PASS fittings" fittings stage=0 & pids="$pids $!"
godot fittings6.log "PASS fittings" fittings stage=6 & pids="$pids $!"
node server/tests/community.mjs & pids="$pids $!"
node server/tests/boards.mjs & pids="$pids $!"
for p in $pids; do wait "$p" || failed=1; done
pids=""
# Third wave: the guided start, friends, phones, feasts, flags and the player's own character.
godot tour.log "PASS tour" tour & pids="$pids $!"
godot social.log "PASS social" social & pids="$pids $!"
godot tolo.log "PASS tolo" tolo & pids="$pids $!"
godot phone.log "PASS phone" phone & pids="$pids $!"
godot feast.log "PASS feasts" feast & pids="$pids $!"
godot nation.log "PASS flags" nation & pids="$pids $!"
godot me.log "PASS me" me & pids="$pids $!"
godot nest.log "PASS nest" nest english & pids="$pids $!"
godot estate.log "PASS estate" estate & pids="$pids $!"
godot safety.log "PASS safety" safety & pids="$pids $!"
godot heart.log "PASS heart" heart & pids="$pids $!"
godot films.log "PASS films" films & pids="$pids $!"
node server/tests/accounts.mjs & pids="$pids $!"
for p in $pids; do wait "$p" || failed=1; done
pids=""
# Fourth wave: everything done with the finger, and that nothing goes through anything.
godot homes.log "PASS homes" homes & pids="$pids $!"
godot match.log "PASS match" match & pids="$pids $!"
godot ages.log "PASS ages" ages & pids="$pids $!"
godot solid.log "PASS solid" solid & pids="$pids $!"
godot crowd.log "PASS crowd" crowd & pids="$pids $!"
godot meet.log "PASS meet" meet & pids="$pids $!"
godot pier1.log "PASS pier" pier levels=1,9,24,42 & pids="$pids $!"
godot pier2.log "PASS pier" pier levels=4,16,33,50 & pids="$pids $!"
godot course.log "PASS course" course & pids="$pids $!"
godot pals.log "PASS pals" pals & pids="$pids $!"
godot clinic.log "PASS clinic" clinic & pids="$pids $!"
godot things.log "PASS things" things & pids="$pids $!"
godot fits.log "PASS fits" fits & pids="$pids $!"
godot games.log "PASS games" games & pids="$pids $!"
godot field1.log "PASS field" field part=beds & pids="$pids $!"
godot field2.log "PASS field" field part=wild & pids="$pids $!"
godot field3.log "PASS field" field part=things & pids="$pids $!"
godot touch1.log "PASS touch" touch part=care & pids="$pids $!"
godot touch2.log "PASS touch" touch part=toys only=chase,tug,hunt & pids="$pids $!"
godot touch3.log "PASS touch" touch part=toys only=roll,bat,splash,chew & pids="$pids $!"
for p in $pids; do wait "$p" || failed=1; done
pids=""
# The playroom with a dog and a cat, everything the animals do with the things outside, the way the app opens, and the prices.
godot touch4.log "PASS touch" touch part=gym who=dog only=pool,pit,tunnel,tramp & pids="$pids $!"
godot touch5.log "PASS touch" touch part=gym who=dog only=hurdle,weave,snack,hoop,podium & pids="$pids $!"
godot touch6.log "PASS touch" touch part=gym who=cat only=pool,pit,tunnel,tramp,hurdle,weave,snack & pids="$pids $!"
godot touch7.log "PASS touch" touch part=gym who=cat only=hoop,podium,post,bend,tree,hammock,wheel & pids="$pids $!"
godot outing.log "PASS outing" outing & pids="$pids $!"
godot boot.log "PASS boot" boot & pids="$pids $!"
godot prices.log "PASS prices" prices & pids="$pids $!"
for p in $pids; do wait "$p" || failed=1; done
pids=""
# Fifth wave: quick fingers on everything there is, at five stages of the game.
godot monkey1.log "PASS monkey" monkey level=3 animals=2 seed=1 & pids="$pids $!"
godot monkey2.log "PASS monkey" monkey level=9 animals=4 seed=2 lang=pl size=1152x648 & pids="$pids $!"
godot monkey3.log "PASS monkey" monkey level=20 animals=8 seed=3 lang=nb size=1152x864 & pids="$pids $!"
godot monkey4.log "PASS monkey" monkey level=34 animals=20 fine=full seed=4 lang=nb size=1500x648 & pids="$pids $!"
godot monkey5.log "PASS monkey" monkey level=60 animals=12 fine=fine seed=5 lang=pl & pids="$pids $!"
for p in $pids; do wait "$p" || failed=1; done
test "$failed" = 0
node server/tests/network.mjs
