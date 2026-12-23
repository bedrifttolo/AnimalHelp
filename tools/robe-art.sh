#!/bin/sh
# Builds client/art/robe from tools/robe.py. Three at a time. Optional: names separated by commas.
set -e
cd "$(dirname "$0")/.."
mkdir -p client/art/robe .local
jobs=""
for part in 0 1 2; do blender -b -P tools/blender/wardrobe.py -- $part 3 $1 > .local/robe$part.log 2>&1 & jobs="$jobs $!"; done
for job in $jobs; do wait "$job"; done
if grep -hE -A8 "Error|Traceback" .local/robe?.log; then exit 1; fi
for p in client/art/robe/*.png; do
  # Masks are kept exactly as they are; packing them would mix the colours.
  mode=0; case "$p" in */skin*) mode=2;; esac
  [ -f "$p.import" ] && grep -q "mipmaps/generate=true" "$p.import" || printf '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\ncompress/mode=%s\ncompress/high_quality=false\nmipmaps/generate=true\nmipmaps/limit=-1\nroughness/mode=0\nprocess/fix_alpha_border=false\ndetect_3d/compress_to=0\n' "${p#client/}" "$mode" > "$p.import"
done
grep -h "^PIECE" .local/robe?.log | python3 -c "
import sys,json,pathlib
f=pathlib.Path('content/robe_const.json');c=json.loads(f.read_text()) if f.exists() else {};n=t=0
for l in sys.stdin:
 _,k,q,_,v=l.split(' ',4);n+=1;t+=int(q);v=json.loads(v)
 if v:c[k]=v
f.write_text(json.dumps(dict(sorted(c.items())))+'\n');print(n,'pieces,',t,'triangles')"
python3 tools/robe.py
