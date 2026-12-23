set -eu
testdir=$(mktemp -d "$PWD/.local/checkout.XXXXXXXX")
trap 'rm -rf "$testdir"' EXIT
mkdir -p "$testdir/.local"
for file in .local/Godot_v4.5.1-stable*;do ln "$file" "$testdir/.local/";done
rsync -a --exclude='.godot' --exclude='*.blend1' --exclude='art/previews' client mobile tools content server docs art package*.json tsconfig.json Makefile Hjertehavn-masterprompt.md "$testdir/"
cd "$testdir"
make bootstrap
make lint content-check
node_modules/.bin/tsc
node server/tests/domain.cjs
node server/tests/residents.cjs
node server/tests/buildings.cjs
node server/tests/ground.cjs
node server/tests/farm.cjs
node server/tests/life.cjs
node server/tests/tour.cjs
node server/tests/shop.cjs
node server/tests/nest.cjs
node server/tests/estate.cjs
bash tools/resume.sh
