import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
const url = "http://127.0.0.1:7350/v2/";
async function create() {
  const post = async (path, body, authorization) =>
    (
      await fetch(url + path, {
        method: "POST",
        headers: { authorization, "content-type": "application/json" },
        body: JSON.stringify(body),
      })
    ).json();
  const { token } = await post(
    "account/authenticate/device?create=true",
    { id: randomUUID() },
    "Basic " + Buffer.from("defaultkey:").toString("base64"),
  );
  const send = (method, obj) =>
    post(
      "rpc/" + method + "?unwrap=true",
      { protocol: 1, command_id: randomUUID(), ...obj },
      "Bearer " + token,
    );
  const load = async () => (await send("harbor", { action: "load" })).state;
  const profile = await load();
  return {
    club: (obj) => send("volunteer", obj),
    id: profile.friendCode,
    load,
    online: (obj) => send("online", obj),
    raw: async (action) =>
      send("harbor", { action, expected_revision: (await load()).revision }),
    act: async (action, peer, more) =>
      send("community", {
        ...more,
        action,
        peer: peer.id,
        expected_revision: (await load()).revision,
      }),
  };
}
const a = await create(),
  b = await create();
assert.equal((await b.act("visit", a)).code, "PRIVATE");
assert.equal((await a.act("invite", b)).code, "OK");
assert.equal((await b.act("accept", a)).code, "OK");
const visit = await a.act("visit", b);
assert.equal(visit.code, "OK");
assert.deepEqual(Object.keys(visit.snapshot).sort(), [
  "at",
  "beds",
  "built",
  "classicPets",
  "earlierPets",
  "folk",
  "ground",
  "house",
  "level",
  "looks",
  "map",
  "me",
  "name",
  "nation",
  "pets",
  "stars",
]);
// Only how the houses look: nothing about money or what is being made.
assert(Object.values(visit.snapshot.stars).every((n) => n >= 1 && n <= 5));
assert.equal(visit.snapshot.map, "fjord");
// Which crop and how tall, not what is in the storage.
assert(visit.snapshot.beds.every((b) => b === "" || /^c_[a-z]+_[123]$/.test(b)));
assert(
  visit.snapshot.classicPets
    .concat(visit.snapshot.earlierPets)
    .every((n) => visit.snapshot.pets.includes(n)),
);
assert.equal((await a.act("heart", b)).code, "OK");
assert.equal((await a.act("heart", b)).code, "LIMIT");
assert.equal((await b.load()).social.mail.length, 1);
// Gifts leave one storage and arrive in the other, once a day.
assert.equal(
  (await a.act("gift", b, { good: "carrot", n: 9 })).code,
  "INVALID",
);
assert.equal((await a.act("gift", b, { good: "oats", n: 1 })).code, "GOODS");
assert.equal((await a.act("gift", b, { good: "carrot", n: 2 })).code, "OK");
assert.equal((await a.act("gift", b, { good: "carrot", n: 1 })).code, "LIMIT");
assert.equal((await a.load()).farm.store.carrot, 4);
await b.raw("skip");
let got = await b.load();
const at = got.social.mail.findIndex((m) => m.kind === "gift");
assert.deepEqual([got.social.mail[at].g, got.social.mail[at].n], ["carrot", 2]);
// Usernames: one owner each, whatever the capitals.
const name = "Kari" + Math.floor(Math.random() * 1e9);
assert.equal((await a.online({ action: "name", name })).code, "OK");
assert.equal((await a.load()).user, name);
assert.equal(
  (await b.online({ action: "name", name: name.toUpperCase() })).code,
  "TAKEN",
);
for (const bad of [
  "ab",
  "4you",
  "a b c",
  "admin1",
  "x".repeat(16),
  "<b>",
  null,
])
  assert.equal((await b.online({ action: "name", name: bad })).code, "NAME");
assert.equal(
  (await a.online({ action: "name", name: name + "x" })).code,
  "WAIT",
);
const found = await b.online({ action: "find", name: name.toLowerCase() });
assert.deepEqual([found.id, found.name], [a.id, name]);
assert.equal(
  (await b.online({ action: "find", name: "Zz" + name.slice(4) })).code,
  "NOBODY",
);
const people = (await b.online({ action: "people" })).people;
assert.deepEqual(
  [people.length, people[0].name, people[0].friend],
  [1, name, true],
);
// Diamonds: test purchases only here, real shops refuse without keys, a receipt counts once.
const before = (await a.load()).gems,
  order = {
    action: "buy",
    platform: "test",
    sku: "no.potehavn.gems250",
    command_id: randomUUID(),
  };
assert.equal((await a.online(order)).gems, 250);
assert.equal((await a.online(order)).code, "USED");
assert.equal((await a.load()).gems, before + 250);
// Not "USED": the phone would then tell the shop that an unknown product was delivered.
assert.equal(
  (await a.online({ ...order, sku: "x", command_id: randomUUID() })).code,
  "RECEIPT",
);
for (const platform of ["apple", "google", "x"])
  assert.equal(
    (await a.online({ ...order, platform, receipt: "{}" })).code,
    "SETUP",
  );
assert.equal((await b.act("block", a)).code, "OK");
assert.equal((await b.act("visit", a)).code, "PRIVATE");
assert.equal((await a.act("visit", b)).code, "PRIVATE");
// Reporting: a friend or somebody who asks, kept apart at once, seen by the owner without who told.
{
  const c = await create(),
    d = await create(),
    office = async (body) =>
      (
        await fetch(url + "rpc/office?unwrap=true&http_key=defaulthttpkey", {
          method: "POST",
          body: JSON.stringify(body),
        })
      ).json(),
    about = async (id) => {
      const rows = [];
      let cursor = "";
      do {
        const got = await office({ action: "list", book: "reports", cursor });
        rows.push(...got.rows.filter((r) => r.about === id));
        cursor = got.cursor;
      } while (cursor);
      return rows;
    };
  assert.equal((await c.act("report", d, { why: "name" })).code, "PRIVATE");
  const rude = "Rude" + Math.floor(Math.random() * 1e9);
  assert.equal((await d.online({ action: "name", name: rude })).code, "OK");
  assert.equal((await d.act("invite", c)).code, "OK");
  assert.equal((await c.act("report", d, { why: "chat" })).code, "INVALID");
  assert.equal((await c.act("report", d, { why: "name" })).code, "OK");
  assert.equal((await d.act("invite", c)).code, "PRIVATE");
  const rows = await about(d.id);
  assert.equal(rows.length, 1);
  assert.deepEqual([rows[0].why, rows[0].name], ["name", rude]);
  assert(!JSON.stringify(rows).includes(c.id));
  // The owner takes the name away. The report is closed, and the player may choose a new one at once.
  assert.equal((await office({ action: "rename", about: d.id })).gone, 1);
  assert.equal((await d.load()).user, undefined);
  assert.equal(
    (
      await d.online({
        action: "name",
        name: "Kind" + Math.floor(Math.random() * 1e9),
      })
    ).code,
    "OK",
  );
  assert.equal((await about(d.id)).length, 0);
  // A player cannot open the office, and the counts only take a yes.
  assert.notEqual(
    (await c.online({ action: "list", book: "reports" })).code,
    "OK",
  );
  assert.equal(
    (await c.online({ action: "limit", limit: 200 })).purse.limit,
    200,
  );
  assert.equal(
    (await c.online({ action: "may", sku: "no.potehavn.gems700" })).code,
    "OK",
  );
  assert.equal(
    (await c.online({ action: "may", sku: "no.potehavn.gems1600" })).code,
    "LIMIT",
  );
  assert.equal((await c.online({ action: "partner" })).code, "NOBODY");
  console.log("PASS reports, taken names, spending limit on the server");
}
console.log(
  "PASS private visit, request, acceptance, snapshot allowlist, daily heart and gift, unique names, one-time receipts, two-way block",
);

async function play(person, action, choice = 0) {
  const board = await person.club({ action: "show" });
  return person.club({
    action,
    choice,
    turn: board.turn,
    week: board.week,
    expected_revision: board.revision,
  });
}
const one = await play(a, "join");
assert.equal(one.code, "OK");
assert.equal((await play(b, "join")).code, "OK");
for (const answer of [0, 1, 1, 0, 1, 0, 0, 1, 0, 1]) {
  for (const p of [a, b])
    assert.equal((await play(p, "answer", answer)).code, "OK");
}
const final = await play(a, "answer");
assert.equal(final.code, "INVALID");
assert.equal(final.total - one.total, 2000);
assert.equal(final.score, 1000);
assert.equal(final.rank, 1);
assert.equal((await play(b, "leave")).joined, false);
assert.equal((await play(a, "leave")).joined, false);
console.log("PASS anonymous club, two equal 1000 scores, cap and exit");
