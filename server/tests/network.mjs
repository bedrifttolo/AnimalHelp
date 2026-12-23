import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
const url = "http://127.0.0.1:7350/v2/";
async function send(path, body, authorization) {
  const res = await fetch(url + path, {
    method: "POST",
    headers: { authorization, "content-type": "application/json" },
    body: JSON.stringify(body),
  });
  if (!res.ok) throw Error(await res.text());
  return res.json();
}
async function login(id = randomUUID()) {
  const auth = await send(
    "account/authenticate/device?create=true",
    { id },
    "Basic " + Buffer.from("defaultkey:").toString("base64"),
  );
  return (action = "load", expected_revision = 0, command_id = randomUUID()) =>
    send(
      "rpc/harbor?unwrap=true",
      { action, command_id, expected_revision, protocol: 1 },
      "Bearer " + auth.token,
    );
}
const id = randomUUID(),
  a = await login(id),
  b = await login(id),
  c = await login();
assert.notEqual((await a()).state.animal, (await c()).state.animal);
for (const action of [
  "sit",
  "blanket",
  "id",
  "exam",
  "vet",
  "dry",
  "bowl",
  "bed",
  "corner",
  "ready",
  "play",
  "ask",
  "left",
]) {
  const { state } = await a();
  if (action === "ready") await new Promise((r) => setTimeout(r, 15500));
  const k = randomUUID(),
    r = await b(action, state.revision, k);
  assert.equal(r.code, "OK");
  assert.equal((await a(action, state.revision, k)).code, "REPLAY");
}
const revision = (await a()).state.revision;
const key = randomUUID();
const result = await Promise.all(
  Array.from({ length: 100 }, (_, i) =>
    (i % 2 ? a : b)("confirm", revision, i % 3 ? key : randomUUID()),
  ),
);
assert.equal(result.filter((r) => r.code === "OK").length, 1);
const { state } = await b();
assert.equal(state.coins, 836);
assert.equal(state.xp, 100);
assert.equal(state.album.length, 1);
assert.equal((await c()).state.coins, 650);
console.log(
  "PASS 2 sessions, isolated account, 100 concurrent confirmations • 1 payout",
);
for (const n of [10, 50, 100]) {
  const clients = await Promise.all(Array.from({ length: n }, () => login()));
  const ms = await Promise.all(
    clients.map(async (client) => {
      const t = performance.now();
      assert.equal((await client()).code, "OK");
      return performance.now() - t;
    }),
  );
  console.log(
    n,
    "concurrent first loads p95",
    ms.sort((a, b) => a - b)[Math.ceil(n * 0.95) - 1].toFixed(1),
    "ms, 0 errors",
  );
}
