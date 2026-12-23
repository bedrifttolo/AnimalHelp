#!/bin/bash
# The shelter's part, worked out from made-up reports in both shops' own formats.
set -euo pipefail
cd "$(dirname "$0")/.."
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
printf 'Start Date\tEnd Date\tUPC\tISRC/ISBN\tVendor Identifier\tQuantity\tPartner Share\tExtended Partner Share\tPartner Share Currency\tSales or Return\n11/29/2026\t12/26/2026\t\t\tno.potehavn.gems80\t3\t10.64\t31.92\tNOK\tS\n11/29/2026\t12/26/2026\t\t\tno.potehavn.gems80\t-1\t10.64\t-10.64\tNOK\tR\n11/29/2026\t12/26/2026\t\t\tno.kollekt.pro\t9\t100\t900.00\tNOK\tS\nTotal_Rows\t3\n' >"$d/apple.txt"
printf 'Description,Transaction Date,Transaction Type,Product Title,Product id,Sku Id,Merchant Currency,Amount (Merchant Currency)\nGPA.1,"Dec 5, 2026",Charge,"Diamonds, 700",no.potehavn.harbor,no.potehavn.gems700,NOK,"1,111.20"\nGPA.1,"Dec 5, 2026",Google fee,"Diamonds, 700",no.potehavn.harbor,no.potehavn.gems700,NOK,-166.68\nGPA.2,"Dec 6, 2026",Charge,Other,no.kollekt.app,pro,NOK,500.00\n' >"$d/google.csv"
keep=$(cat .local/shelter/statement.json 2>/dev/null || true)
got=$(node tools/shelter-share.mjs "$d/apple.txt" "$d/google.csv")
grep -q '2026-12  apple        21.28 NOK        2.13 NOK' <<<"$got"
grep -q '2026-12  google      944.52 NOK       94.45 NOK' <<<"$got"
grep -q 'To pay: 96.58 NOK' <<<"$got"
node tools/reconcile-proceeds.mjs .local/shelter/statement.json | grep -q 'apple-2026-12-NOK: NOK 2128 net minor units; 213'
if node tools/shelter-share.mjs "$d/apple.txt" "$d/apple.txt" >/dev/null 2>&1; then echo "counted a report twice"; exit 1; fi
if node tools/shelter-share.mjs package.json >/dev/null 2>&1; then echo "took a file that is no report"; exit 1; fi
if [ -n "$keep" ]; then printf '%s\n' "$keep" >.local/shelter/statement.json; else rm -f .local/shelter/statement.json; fi
echo "PASS shelter share: both shops, refunds and fees counted, other apps left out, no report twice"
