set -euo pipefail
compose(){ docker compose -f infra/compose.yaml "$@"; }
db(){ compose exec -T db "$@"; }
temp="qa_restore_$(date +%s)_$$"
db createdb -U postgres "$temp"
trap 'db dropdb --if-exists -U postgres "$temp"' EXIT
db pg_dump -U postgres -Fc postgres | db pg_restore -U postgres --exit-on-error --no-owner -d "$temp"
query="select user_id,value->>'coins',value->>'gems',value->>'xp',value->>'revision' from storage where collection='shelter' order by user_id"
rows(){ db psql -U postgres -d "$1" -At -c "$query"; }
original=$(rows postgres)
copy=$(rows "$temp")
test -n "$original" && test "$original" = "$copy" || exit 1
echo "Identical balances, xp, revisions for $(echo "$copy"|wc -l) accounts in temporary database"
