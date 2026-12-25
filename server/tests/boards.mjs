// The lists on the real server: places, names only after a yes, blocked and deleted players, and the doors that must be shut.
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
const url = "http://127.0.0.1:7350/v2/";
const call = async (method, path, authorization, body) => {
  const r = await fetch(url + path, {
    method,
    headers: { authorization, "content-type": "application/json" },
    body: body && JSON.stringify(body),
  });
  return { status: r.status, body: await r.json().catch(() => ({})) };
};
async function create() {
  const { token } = (await call("POST", "account/authenticate/device?create=true", "Basic " + Buffer.from("defaultkey:").toString("base64"), { id: randomUUID() })).body;
  const send = async (rpc, obj) => (await call("POST", "rpc/" + rpc + "?unwrap=true", "Bearer " + token, { protocol: 1, command_id: randomUUID(), ...obj })).body,
    load = async () => (await send("harbor", { action: "load" })).state,
    p = {
      raw: (method, path, body) => call(method, path, "Bearer " + token, body),
      load,
      online: (obj) => send("online", obj),
      act: async (action) => send("harbor", { action, expected_revision: (await load()).revision }),
      peer: async (action, id, more) => send("community", { ...more, action, peer: id, expected_revision: (await load()).revision }),
      board: (which, who = "") => send("online", { action: "board", which, who }),
    };
  p.id = (await load()).friendCode;
  return p;
}
const a = await create(),
  b = await create();
assert.equal((await a.act("skip")).code, "OK");
assert.equal((await b.act("skip")).code, "OK");
// Every list answers, and the player always finds their own place.
for (const which of ["level", "heart", "money", "homes"]) {
  const r = await a.board(which);
  assert.equal(r.code, "OK", which);
  assert(r.mine.place >= 1 && r.mine.you && r.list.length <= 25, which);
  assert.equal(r.shown, -1, "nobody has been asked yet");
  for (let i = 1; i < r.list.length; i++) assert(r.list[i].n <= r.list[i - 1].n && r.list[i].place >= r.list[i - 1].place, "in order");
}
for (const which of ["", "gems", "constructor", null]) assert.equal((await a.board(which)).code, "INVALID");
// Not a word about who it is before a yes, not even for a friend.
const name = "Kari" + Math.floor(Math.random() * 1e9);
assert.equal((await a.online({ action: "name", name })).code, "OK");
await a.peer("invite", b.id);
await b.peer("accept", a.id);
await a.board("level");
const among = async () => (await b.board("level", "friends")).list;
let list = await among();
assert.equal(list.length, 2);
let other = list.find((r) => !r.you);
assert.deepEqual(Object.keys(other).sort(), ["friend", "id", "level", "n", "place", "you"]);
const c = await create();
await c.act("skip");
const near = async () => (await c.board("level")).list.concat((await c.board("level", "friends")).list);
assert(!(await near()).some((r) => r.id || r.name === name), "a stranger sees no name and no way in");
assert.equal((await c.peer("visit", a.id)).code, "PRIVATE");
assert.equal((await a.online({ action: "shown", yes: "maybe" })).code, "INVALID");
assert.equal((await a.online({ action: "shown", yes: true })).code, "OK");
other = (await among()).find((r) => !r.you);
assert.deepEqual([other.name, other.id, other.friend], [name, a.id, true]);
// A no takes it away at once.
assert.equal((await a.online({ action: "shown", yes: false })).code, "OK");
other = (await among()).find((r) => !r.you);
assert(!other.name && !other.nation && !other.me);
assert.equal((await c.peer("visit", a.id)).code, "PRIVATE");
await a.online({ action: "shown", yes: true });
// More done, more on the list.
const before = (await a.board("money")).mine.n;
await a.act("daily");
const after = (await a.board("money")).mine.n;
assert(after >= before);
// A name on the list can be reported by somebody who is no friend, and then it has no name for them.
const seen = await c.peer("visit", a.id);
assert.deepEqual([seen.code, seen.snapshot.name], ["OK", name]);
assert.equal((await b.online({ action: "shown", yes: false })).code, "OK");
assert.equal((await c.peer("report", b.id, { why: "name" })).code, "PRIVATE");
assert.equal((await c.peer("report", a.id, { why: "name" })).code, "OK");
assert.equal((await c.peer("visit", a.id)).code, "PRIVATE", "and the gate is shut both ways");
assert.equal((await a.peer("visit", c.id)).code, "PRIVATE");
// Somebody who wants no place at all is taken off by the owner, and stays off also after more play.
const office = async (action, about) =>
  (await (await fetch((process.env.SERVER || "http://127.0.0.1:7350") + "/v2/rpc/office?unwrap=true&http_key=" + (process.env.OFFICE_KEY || "defaulthttpkey"), { method: "POST", body: JSON.stringify({ action, about }) })).json()).code;
assert.equal(await office("unlist", name), "OK");
await a.act("load");
let gone = await a.board("level");
assert(!gone.mine && !gone.list.some((r) => r.you || r.name === name));
assert.equal(await office("relist", a.id), "OK");
gone = await a.board("level");
assert(gone.mine);
assert.equal(await office("unlist", "nobodyhasthis"), "NOBODY");
// The doors that come with the server.
for (const [method, path, body] of [
  ["GET", "leaderboard/level?limit=10"],
  ["GET", "leaderboard/level/owner/" + a.id],
  ["POST", "leaderboard/level", { score: "999999" }],
  ["DELETE", "leaderboard/level"],
]) {
  const r = await a.raw(method, path, body);
  assert(r.status >= 400, method + " " + path + " " + r.status);
}
// Whoever leaves is gone from the lists.
assert.equal((await a.online({ action: "erase", sure: "erase" })).code, "OK");
const d = await create();
await d.act("skip");
for (const which of ["level", "heart", "money", "homes"]) {
  const r = await d.board(which);
  assert(!r.list.some((x) => x.id === a.id || x.name === name), which);
}
await b.online({ action: "erase", sure: "erase" });
await c.online({ action: "erase", sure: "erase" });
await d.online({ action: "erase", sure: "erase" });
console.log("PASS boards • four lists, own place, names after a yes, blocked, reported, deleted, closed doors");
