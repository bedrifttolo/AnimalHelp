#!/bin/sh
# Builds client/art/pets from the rows in tools/pets.py and the colours in tools/coats.py. Three at a time, which 8 GB of memory can take.
# Optional: names with spaces between. Then run tools/pet-icons.sh for the portraits.
set -e
cd "$(dirname "$0")/.."
mkdir -p client/art/pets .local
python3 tools/pets.py
"${PYTHON:-python3}" tools/avatar/pelt.py
if [ $# -gt 0 ]; then
  blender -b -P tools/avatar/beast.py -- "$@" > .local/beast0.log 2>&1
  rm -f .local/beast[123].log
else
  jobs=""
  for part in 0 1 2; do blender -b -P tools/avatar/beast.py -- part $part 3 > .local/beast$part.log 2>&1 & jobs="$jobs $!"; done
  for job in $jobs; do wait "$job"; done
fi
if grep -hE "Error|Traceback" .local/beast?.log; then exit 1; fi
grep -h "^PET" .local/beast?.log | awk '{n+=$3} END {print NR" animals, "n" triangles"}'
.local/Godot.app/Contents/MacOS/Godot --headless --path client --import
