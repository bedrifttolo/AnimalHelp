// Stands in front of the game server. Google calls /ads/seen when somebody has watched a film; the message is only
// believed when Google's own signature fits. Everything else goes straight through to the game server.
import http from 'node:http';
import { createVerify } from 'node:crypto';
const KEYS = 'https://www.gstatic.com/admob/reward/verifier-keys.json';
let keys = new Map(), fetched = 0;
async function keyFor(id, load) {
  const old = Date.now() - fetched;
  // Google changes keys now and then. An unknown key may ask again, but not more than once a minute.
  if (old > 86400000 || (!keys.has(id) && old > 60000)) {
    fetched = Date.now();
    keys = new Map((await load()).keys.map(k => [String(k.keyId), k.pem]));
  }
  return keys.get(id);
}
const fromGoogle = async () => { const r = await fetch(KEYS, { signal: AbortSignal.timeout(8000) }); if (!r.ok) throw Error('keys'); return r.json(); };
// The signature covers the text exactly as it was sent, up to "&signature=".
export async function genuine(query, { units, now = Date.now(), load = fromGoogle, note = () => {} }) {
  const cut = query.indexOf('&signature=');
  if (cut < 1 || query.length > 4000) return note('no signature'), null;
  const all = new URLSearchParams(query), pem = await keyFor(all.get('key_id') || '', load);
  if (!pem) return note('unknown key ' + Number(all.get('key_id'))), null;
  if (!createVerify('sha256').update(query.slice(0, cut)).verify(pem, all.get('signature') || '', 'base64url')) return note('signature does not fit: ' + [...all.keys()].join(' ').slice(0, 200)), null;
  // Only what was signed counts.
  const signed = new URLSearchParams(query.slice(0, cut));
  // AdMob's "check the address" button signs for this made-up unit. It gets a yes, and never a reward.
  if (signed.get('ad_unit') === '1234567890') return { user: '', ticket: '', film: '' };
  if (!units.includes(signed.get('ad_unit'))) return note('signed, but for ad unit ' + signed.get('ad_unit')), null;
  if (!(Math.abs(now - Number(signed.get('timestamp'))) <= 86400000)) return note('signed, but too old'), null;
  return { user: signed.get('user_id') || '', ticket: signed.get('custom_data') || '', film: signed.get('transaction_id') || '' };
}
export function gate({ port, inner, office, units, load }) {
  const seen = async (req, res) => {
    const end = code => { res.writeHead(code, { 'Content-Type': 'text/plain' }); res.end(); };
    try {
      const film = await genuine(req.url.slice(req.url.indexOf('?') + 1), { units, load, note: why => console.log('ad message refused: ' + why) });
      if (!film) return end(403);
      // Nobody to reward: the check button, or a film without a player.
      if (!film.user) return end(200);
      const r = await fetch(`http://127.0.0.1:${inner}/v2/rpc/office?unwrap=true&http_key=${encodeURIComponent(office)}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ action: 'ad', ...film }), signal: AbortSignal.timeout(8000) });
      const code = r.ok ? (await r.json()).code : 'DOWN';
      // Google tries again unless it hears 200. Only a server that is down or busy is worth another try.
      return end(['DOWN', 'CONFLICT'].includes(code) ? 503 : 200);
    } catch { return end(503); }
  };
  const server = http.createServer((req, res) => {
    if (req.method === 'GET' && req.url.startsWith('/ads/seen?')) return void seen(req, res);
    const on = http.request({ host: '127.0.0.1', port: inner, method: req.method, path: req.url, headers: req.headers }, back => { res.writeHead(back.statusCode, back.headers); back.pipe(res); });
    on.on('error', () => { if (!res.headersSent) res.writeHead(502); res.end(); });
    res.on('close', () => on.destroy());
    req.pipe(on);
  });
  return server.listen(port);
}
