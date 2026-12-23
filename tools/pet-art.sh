#!/bin/sh
# Builds client/art/pets from content/pets.json. Three at a time. Optional: names separated by commas.
set -e
cd "$(dirname "$0")/.."
mkdir -p client/art/pets .local
python3 tools/pets.py
jobs=""
for part in 0 1 2; do blender -b -P tools/blender/pets.py -- $part 3 $1 > .local/pets$part.log 2>&1 & jobs="$jobs $!"; done
for job in $jobs; do wait "$job"; done
if grep -hE "Error|Traceback" .local/pets?.log; then exit 1; fi
for p in client/art/pets/*.png; do
  # Mip maps and compressed textures: smooth from far away and light on memory.
  [ -f "$p.import" ] && grep -q "mipmaps/generate=true" "$p.import" || printf '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=false\nmipmaps/generate=true\nmipmaps/limit=-1\nroughness/mode=0\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=1\n' "${p#client/}" > "$p.import"
done
grep -h "^PET" .local/pets?.log | awk '{n+=$3} END {print NR" animals, "n" triangles"}'
