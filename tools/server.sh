set -eu
node_modules/.bin/tsc
docker compose -f infra/compose.yaml up -d --wait db
docker compose -f infra/compose.yaml up -d --force-recreate --no-deps game
for i in {1..35}; do
 if curl -fsS http://127.0.0.1:7350/healthcheck 2>/dev/null;then exit 0;fi
 sleep 1
done
docker compose -f infra/compose.yaml logs --tail=6 game
exit 1
