#!/bin/bash
# Collects only what the hosted test server needs in .local/server-repo. The game itself, pictures and keys stay here.
#   bash tools/server-repo.sh    then commit and push that folder to the private repository Render reads
set -euo pipefail
cd "$(dirname "$0")/.."
out=.local/server-repo
mkdir -p "$out/server" "$out/tools" "$out/infra"
cp package.json package-lock.json tsconfig.json .dockerignore "$out/"
cp server/*.ts "$out/server/"
cp tools/sandbox-entrypoint.mjs tools/ad-gate.mjs "$out/tools/"
cp infra/Dockerfile.sandbox "$out/infra/"
cp infra/render.yaml "$out/render.yaml"
printf '.env\n.env.*\nnode_modules/\nserver/runtime/\n' >"$out/.gitignore"
printf '# Paw Rescue test server\n\nPrivate test server only. Made by `tools/server-repo.sh` in the game project; change the files there, not here.\n' >"$out/README.md"
# Stop if any value from the env files has ended up in the folder.
python3 - "$out" <<'P'
import sys
from pathlib import Path
secrets=set()
for name in ('.env','.env.sandbox','.env.tolo'):
    p=Path(name)
    if p.exists():
        for line in p.read_text().splitlines():
            if '=' in line and not line.startswith('#'):
                key,value=(part.strip() for part in line.split('=',1))
                # The ad unit numbers are public: they sit in every copy of the app.
                if len(value)>=16 and key!='ADMOB_UNITS': secrets.add(value)
for f in Path(sys.argv[1]).rglob('*'):
    if f.is_file() and '.git' not in f.parts:
        text=f.read_text(errors='ignore')
        if any(s in text for s in secrets): raise SystemExit(f'STOP: a private value is in {f}')
print('PASS server folder ready, no private values')
P
