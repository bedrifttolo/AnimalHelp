// Sign-in proofs made for other apps are refused, receipts without keys give nothing, and an erased account is gone.
import assert from "node:assert";
import { randomBytes } from "node:crypto";
const root = "http://127.0.0.1:7350/v2/";
async function post(path, auth, body) {
  const r = await fetch(root + path, {
    method: "POST",
    headers: { Authorization: auth, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  return { status: r.status, body: await r.json().catch(() => ({})) };
}
const key = "Basic " + Buffer.from("defaultkey:").toString("base64");
const device = randomBytes(16).toString("hex");
const enter = (create) =>
  post(`account/authenticate/device?create=${create}`, key, { id: device });
const me = "Bearer " + (await enter(true)).body.token;
const part = (x) => Buffer.from(JSON.stringify(x)).toString("base64url");
const fake = [
  part({ alg: "RS256" }),
  part({ iss: "https://accounts.google.com", aud: "another-app" }),
  "x",
].join(".");
for (const token of [fake, "", "a.b.c"]) {
  const a = await post("account/authenticate/google?create=true", key, {
    token,
  });
  assert(a.status >= 400, "google sign-in with a foreign proof");
  assert((await post("account/link/google", me, { token })).status >= 400);
  assert((await post("account/link/apple", me, { token })).status >= 400);
}
const rpc = async (id, body) =>
  (await post(`rpc/${id}?unwrap=true`, me, { protocol: 1, ...body })).body;
await rpc("harbor", { action: "load", revision: 0, command_id: device });
for (const platform of ["apple", "google", "other"])
  assert.equal(
    (await rpc("online", { action: "buy", platform, receipt: "{}" })).code,
    "SETUP",
  );
// The test shop only exists on this computer. It uses the same list of delivered receipts as the real ones.
const trial = {
  action: "buy",
  platform: "test",
  sku: "no.potehavn.gems80",
  command_id: device,
};
assert.equal((await rpc("online", trial)).code, "OK");
assert.equal((await rpc("online", trial)).code, "USED");
assert.equal((await rpc("online", { action: "erase" })).code, "INVALID");
assert.equal((await enter(false)).status, 200);
assert.equal(
  (await rpc("online", { action: "erase", sure: "erase" })).code,
  "OK",
);
assert.equal((await enter(false)).status, 404);
// Passwords are only for accounts made on the owner's side. Nobody can sign up with an e-mail address, or add one.
const mail = { email: device + "@example.invalid", password: "a long password" };
assert.equal((await post("account/authenticate/email?create=true", key, mail)).status, 404);
const other = "Bearer " + (await enter(true)).body.token;
assert((await post("account/link/email", other, mail)).status >= 400);
// The name others see can only be set by the game's own rules.
const renamed = await fetch(root + "account", { method: "PUT", headers: { Authorization: other, "Content-Type": "application/json" }, body: JSON.stringify({ display_name: "Tolo (Owner)" }) });
assert(renamed.status >= 400, "a shown name past the rules");
await post("rpc/harbor?unwrap=true", other, { protocol: 1, action: "load", revision: 0, command_id: device });
assert.equal((await post("rpc/online?unwrap=true", other, { protocol: 1, action: "erase", sure: "erase" })).body.code, "OK");
console.log("PASS accounts");
