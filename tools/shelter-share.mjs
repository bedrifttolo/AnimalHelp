// Reads the money reports from Apple and Google and works out the shelter's part. It cannot send money.
//   node tools/shelter-share.mjs <report> [<report> ...]      reports straight from the shops: .txt/.tsv/.csv
//   Apple:  App Store Connect > Payments and Financial Reports > the month > the report for each region
//   Google: Play Console > Download reports > Financial > Earnings, unzipped
// Writes .local/shelter/statement.json for tools/reconcile-proceeds.mjs, and prints what to pay per month.
// Only Paw Rescue's own products are counted; other apps on the same accounts are left out.
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';
const OURS = 'no.potehavn.';
const partner = JSON.parse(fs.readFileSync(new URL('../content/partner.json', import.meta.url)));
const files = process.argv.slice(2);
if (!files.length) throw Error('Use: node tools/shelter-share.mjs <report> [<report> ...]');
const rows = text => {
  const lines = text.replace(/^\uFEFF/, '').split(/\r?\n/), head = lines.findIndex(l => /Extended Partner Share|Amount \(Merchant Currency\)/i.test(l));
  if (head < 0) return null;
  const tab = lines[head].includes('\t');
  const cut = line => {
    if (tab) return line.split('\t').map(x => x.trim());
    const out = []; let cell = '', quoted = false;
    for (let i = 0; i < line.length; i++) {
      const c = line[i];
      if (c === '"') { if (quoted && line[i + 1] === '"') { cell += c; i++; } else quoted = !quoted; }
      else if (c === ',' && !quoted) { out.push(cell.trim()); cell = ''; } else cell += c;
    }
    return [...out, cell.trim()];
  };
  const names = cut(lines[head]).map(n => n.toLowerCase());
  return lines.slice(head + 1).filter(l => l.trim()).map(cut).filter(c => c.length >= names.length - 1).map(c => Object.fromEntries(names.map((n, i) => [n, c[i] ?? ''])));
};
// Minor units, as whole numbers: "1,234.50" and "-3.2" both work. Anything else stops the run.
const minor = value => {
  const m = String(value).replace(/,(?=\d{3}(\D|$))/g, '').match(/^(-?)(\d*)(?:\.(\d+))?$/);
  if (!m || (!m[2] && !m[3])) throw Error(`Not an amount: ${value}`);
  return Math.round(Number(`${m[1]}${m[2] || 0}.${m[3] || 0}`) * 100);
};
const month = value => {
  const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  let m;
  if ((m = value.match(/^(\d\d)\/\d\d\/(20\d\d)$/))) return `${m[2]}-${m[1]}`; // Apple: 12/27/2026
  if ((m = value.match(/^(20\d\d)-(\d\d)-\d\d$/))) return `${m[1]}-${m[2]}`;
  if ((m = value.match(/^([A-Za-z]{3})[a-z]* \d{1,2}, (20\d\d)$/)) && months.includes(m[1].toLowerCase())) return `${m[2]}-${String(months.indexOf(m[1].toLowerCase()) + 1).padStart(2, '0')}`; // Google: Dec 5, 2026
  throw Error(`Not a date: ${value}`);
};
const sums = new Map(), seen = new Set();
let other = 0;
for (const file of files) {
  const text = fs.readFileSync(file, 'utf8'), print = createHash('sha256').update(text).digest('hex');
  if (seen.has(print)) throw Error(`The same report twice: ${path.basename(file)}`);
  seen.add(print);
  const list = rows(text);
  if (!list) throw Error(`Not a money report from Apple or Google: ${path.basename(file)}`);
  for (const r of list) {
    const apple = 'extended partner share' in r;
    const sku = apple ? r['vendor identifier'] : r['sku id'];
    if (!String(sku).startsWith(OURS)) { other++; continue; }
    const currency = apple ? r['partner share currency'] : r['merchant currency'];
    if (!/^[A-Z]{3}$/.test(currency)) throw Error(`Unknown currency in ${path.basename(file)}`);
    const period = month(apple ? r['end date'] : r['transaction date']), platform = apple ? 'apple' : 'google', key = `${platform}|${period}|${currency}`;
    sums.set(key, (sums.get(key) || 0) + minor(apple ? r['extended partner share'] : r['amount (merchant currency)']));
  }
}
const lines = [...sums].sort().map(([key, net_minor]) => { const [platform, period, currency] = key.split('|'); return { id: `${platform}-${period}-${currency}`, platform, period, currency, net_minor }; });
if (!lines.length) { console.log(`No Paw Rescue sales in these reports (${other} other lines left out).`); process.exit(0); }
const part = n => Math.sign(n) * Math.round(Math.abs(n) * partner.percent / 100), show = n => (n / 100).toFixed(2), total = {};
console.log(`month    shop    paid to us        ${partner.percent} % to the shelter`);
for (const l of lines) { total[l.currency] = (total[l.currency] || 0) + part(l.net_minor); console.log(`${l.period}  ${l.platform.padEnd(6)}  ${show(l.net_minor).padStart(10)} ${l.currency}  ${show(part(l.net_minor)).padStart(10)} ${l.currency}`); }
console.log('To pay: ' + Object.entries(total).map(([c, n]) => `${show(n)} ${c}`).join(' + ') + `   (${other} lines from other apps or without a product left out)`);
const out = new URL('../.local/shelter/', import.meta.url);
fs.mkdirSync(out, { recursive: true });
fs.writeFileSync(new URL('statement.json', out), JSON.stringify(lines, null, 1) + '\n');
console.log(partner.active ? `Pay ${partner.name} from the bank, then raise handed_over_nok in content/partner.json.` : 'No agreement is signed yet: nothing should be paid or promised.');
