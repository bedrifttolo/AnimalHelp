#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tools/configure_neon.py
node_modules/.bin/tsc
docker compose -f infra/compose.neon.yaml up -d
for attempt in {1..40}; do
 if curl -fsS http://127.0.0.1:7351/healthcheck >/dev/null 2>&1; then
  echo 'PASS Neon-backed Nakama is healthy on localhost:7351'
  exit 0
 fi
 sleep 1
done
echo 'Neon backend did not become healthy. Inspect its logs locally; do not share credentials.'
exit 1
