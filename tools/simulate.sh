set -euo pipefail
# Seven scenarios and the two-year game. Every account has its own dice, so the work is cut into slices that run six
# at a time. The base scenario has the full number of accounts, the six variations a twentieth each.
# About twenty minutes for 10 000 accounts. PARTS=<folder> keeps finished slices, so a stopped run can go on.
node_modules/.bin/tsc
export SEED=${1:-221226}; accounts=${2:-10000}; out=${CSV:-docs/economy.csv}
if [ -n "${PARTS:-}" ]; then PART=$PARTS; mkdir -p "$PART"; else PART=$(mktemp -d); trap 'rm -rf "$PART"' EXIT; fi
export PART
names="base cheap costly low high brief long"
few=$((accounts / 20))
# <accounts> <scenario> <group> <days> <slice> <name of the table>. The groups that play most get the most slices, and
# they start first.
{
  for g in 2 1 5 0 3 4; do
    many=4; if [ $g = 2 ]; then many=24; elif [ $g = 1 ] || [ $g = 5 ]; then many=10; fi
    for i in $(seq 0 $((many - 1))); do echo "$accounts base $g 90 $i/$many base"; done
    for i in 0 1 2 3; do echo "288 base $g 731 $i/4 years"; done
    for n in cheap costly low high brief long; do echo "$few $n $g 90 0/1 $n"; done
  done
} | xargs -P 6 -L 1 sh -c '
  f="$PART/$5.$2"; [ -s "$f" ] && exit 0
  s="$f.$(echo "$4" | tr / _)"; [ -s "$s" ] && exit 0
  DAYS=$3 SLICE=$4 CSV="$s.part" node tools/simulation/run.cjs "$SEED" "$0" "$1" "$2" >/dev/null && mv "$s.part" "$s"'
join() { # <file> <scenarios...>
  to=$1; shift
  for n in "$@"; do
    scenario=$n; if [ "$n" = years ]; then scenario=base; fi
    for g in 0 1 2 3 4 5; do
      [ -s "$PART/$n.$g" ] || node tools/simulation/merge.cjs "$SEED" $scenario "$PART/$n.$g" "$PART/$n.$g".*_*
    done
  done
  head -1 "$PART/$1.0" >"$to"
  for n in "$@"; do for g in 0 1 2 3 4 5; do tail -n +2 "$PART/$n.$g"; done; done >>"$to"
}
join "$out" $names
echo "PASS simulation $accounts accounts in the base scenario, $few in each of six variations"
join "${out%.csv}-years.csv" years
echo "PASS two years with 48 accounts in each group"
