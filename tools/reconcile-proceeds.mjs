// Import normalised financial statement lines; no transfers are possible in this tool.
// node tools/reconcile-proceeds.mjs statement.json          validate and preview
// SERVER=https://... OFFICE_KEY=... node tools/reconcile-proceeds.mjs statement.json --apply
// [{"id":"apple-2026-12-NO-001","platform":"apple","period":"2026-12","currency":"NOK","net_minor":10640}]
import fs from 'node:fs';
const [file, flag] = process.argv.slice(2);
if (!file || (flag && flag !== '--apply')) throw Error('Use: node tools/reconcile-proceeds.mjs statement.json [--apply]');
const lines = JSON.parse(fs.readFileSync(file, 'utf8'));
const partner = JSON.parse(fs.readFileSync(new URL('../content/partner.json', import.meta.url)));
if (!Array.isArray(lines) || !lines.length) throw Error('A non-empty array of statement lines is required');
const seen = new Set();
for (const line of lines) {
  const id = `${line.platform}:${line.id}`;
  if (!/^[A-Za-z0-9_.:-]{1,100}$/.test(line.id) || !['apple','google'].includes(line.platform) ||
      !/^20\d{2}-(0[1-9]|1[0-2])$/.test(line.period) || !/^[A-Z]{3}$/.test(line.currency) ||
      !Number.isSafeInteger(line.net_minor) || Math.abs(line.net_minor) > 1e12 || seen.has(id))
    throw Error('Invalid or repeated statement line');
  seen.add(id);
}
const server = process.env.SERVER || 'http://127.0.0.1:7350';
const url = new URL(server);
const local = ['127.0.0.1','localhost'].includes(url.hostname);
const key = process.env.OFFICE_KEY || (local ? 'defaulthttpkey' : '');
if (flag === '--apply' && ((!local && url.protocol !== 'https:') || !key || (!local && key === 'defaulthttpkey')))
  throw Error('A remote server requires HTTPS and a private OFFICE_KEY');
for (const line of lines) {
  const contribution = Math.sign(line.net_minor) * Math.round(Math.abs(line.net_minor) * partner.percent / 100);
  if (flag === '--apply') {
    const target = new URL('/v2/rpc/office', url);
    target.searchParams.set('unwrap', 'true');
    target.searchParams.set('http_key', key);
    const response = await fetch(target, {method:'POST',body:JSON.stringify({action:'reconcile',line})});
    if (!response.ok) throw Error(`Statement import failed (HTTP ${response.status}); no money moved`);
    const result = await response.json();
    if (!['OK','USED'].includes(result.code)) throw Error(`Statement import returned ${result.code}; stop and inspect`);
    console.log(`${line.id}: ${result.code}`);
  } else console.log(`${line.id}: ${line.currency} ${line.net_minor} net minor units; ${contribution} contribution minor units (${partner.percent}%)`);
}
console.log(flag === '--apply' ? 'Recorded only. No transfers made.' : 'Preview only. No records changed and no transfers made.');
