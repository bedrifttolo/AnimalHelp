// Checks a private test server from the outside, with a made-up player that is deleted afterwards.
// SERVER=https://... node tools/sandbox-check.mjs      The client key comes from .env.sandbox and is never printed.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { randomUUID } from 'node:crypto';
const base = (process.env.SERVER || 'http://127.0.0.1:7352').replace(/\/$/, '');
const env = Object.fromEntries(fs.readFileSync(new URL('../.env.sandbox', import.meta.url), 'utf8').split('\n').filter(l => /^[A-Z_]+=/.test(l)).map(l => [l.slice(0, l.indexOf('=')), l.slice(l.indexOf('=') + 1)]));
const version = fs.readFileSync(new URL('../server/legal.ts', import.meta.url), 'utf8').match(/"(\d{4}-\d\d-\d\d(?:-\d+)?)"/)[1];
const id = 'sandbox-check-' + randomUUID();
const basic = key => 'Basic ' + Buffer.from(key + ':').toString('base64');
const call = async (path, auth, data) => {
  const r = await fetch(`${base}/v2/${path}`, { method: 'POST', headers: { 'Content-Type': 'application/json', ...(auth ? { Authorization: auth } : {}) }, body: JSON.stringify(data), signal: AbortSignal.timeout(20000) });
  const text = await r.text(); let body = {}; try { body = JSON.parse(text); } catch {}
  return { status: r.status, body };
};
// A sleeping free server needs up to a minute.
const until = Date.now() + 100000;
for (;;) { try { if ((await fetch(base + '/healthcheck', { signal: AbortSignal.timeout(75000) })).ok) break; } catch {} assert(Date.now() < until, 'server did not wake up'); await new Promise(r => setTimeout(r, 1500)); }
const signin = key => call('account/authenticate/device?create=true', basic(key), { id });
assert.equal((await signin('defaultkey')).status, 401, 'standard client key must be refused');
assert.notEqual((await call('rpc/office?unwrap=true&http_key=defaulthttpkey', '', { action: 'reports' })).status, 200, 'standard owner key must be refused');
assert.notEqual((await call('rpc/harbor?unwrap=true', '', { protocol: 1, action: 'load' })).status, 200, 'no session, no game');
const first = await signin(env.GAME_SERVER_KEY);
assert.equal(first.status, 200, 'sign-in');
const auth = 'Bearer ' + first.body.token;
const play = (action, rev, who = auth) => call('rpc/harbor?unwrap=true', who, { protocol: 1, action, command_id: randomUUID(), expected_revision: rev });
try {
  const early = await play('load', 0);
  assert(!early.body.state, 'nothing is played before the terms are accepted');
  assert.equal((await call('rpc/legal?unwrap=true', auth, { protocol: 1, terms: version, privacy: version })).body.code, 'OK', 'terms');
  const start = await play('load', 0);
  assert(start.body.state, 'load after terms');
  const went = await play('skip', start.body.state.revision);
  assert.equal(went.body.code, 'OK', 'play');
  const again = 'Bearer ' + (await signin(env.GAME_SERVER_KEY)).body.token;
  const back = await play('load', 0, again);
  assert.equal(back.body.state.revision, went.body.state.revision, 'progress is saved');
  assert.equal(back.body.state.xp, went.body.state.xp, 'progress is saved');
  const buy = async order => (await call('rpc/online?unwrap=true', auth, { protocol: 1, action: 'buy', ...order })).body.code;
  assert.notEqual(await buy({ platform: 'test', sku: 'no.potehavn.gems80' }), 'OK', 'pretend purchases must be refused');
  assert.notEqual(await buy({ platform: 'apple', receipt: Buffer.from('not a receipt').toString('base64') }), 'OK', 'forged receipts must be refused');
  if (env.GOOGLE_IAP_EMAIL) {
    const pretend = { orderId: 'GPA.0000-0000-0000-00000', packageName: 'no.potehavn.harbor', productId: 'no.potehavn.gems80', purchaseTime: Date.now(), purchaseState: 0, purchaseToken: 'made-up-by-sandbox-check' };
    assert.equal(await buy({ platform: 'google', receipt: JSON.stringify(pretend) }), 'RECEIPT', 'Google purchases are set up, and forged ones refused');
  }
  // Films: nothing before level three, and nobody but Google can say that one was watched.
  const film = await call('rpc/online?unwrap=true', auth, { protocol: 1, action: 'ad_start' });
  assert.equal(film.body.code, 'LEVEL', 'no films for a new player');
  assert.equal((await fetch(base + '/ads/seen?ad_unit=1&custom_data=x&timestamp=' + Date.now() + '&user_id=x&signature=MEUCIQ&key_id=3335741209', { signal: AbortSignal.timeout(20000) })).status, 403, 'a message without Google signature is refused');
} finally {
  const gone = await call('rpc/online?unwrap=true', auth, { protocol: 1, action: 'erase', sure: 'erase' });
  console.log('made-up player deleted:', gone.body.code === 'OK');
}
console.log('PASS sandbox server: standard keys refused, terms first, progress saved, pretend and forged purchases refused •', base);
