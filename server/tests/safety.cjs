// The spending limit, the share for a real shelter, money given back, and that counts and crash reports hold nothing
// that points at a person.
const assert = require("node:assert");
const { createHash } = require("node:crypto");
const fs = require("node:fs"),
  vm = require("node:vm");
const box = { Date, Math, JSON, console };
vm.createContext(box);
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nObject.assign(this,{purse,setLimit,mayBuy,shareOf,givenBack,buyGems,numbers,office,cleanFault,partnerData,begin,change,refresh,rest,capacity});this.packs=lifeData.packs",
  box,
);
const none = "00000000-0000-0000-0000-000000000000",
  me = "11111111-2222-3333-4444-555555555555";
const store = new Map(),
  cache = {};
const at = (k) => [k.collection, k.key, k.userId].join("/");
const nk = {
  sha256Hash: (x) => createHash("sha256").update(x).digest("hex"),
  localcacheGet: (k) => cache[k],
  localcachePut: (k, v) => (cache[k] = v),
  storageRead: (keys) => keys.map((k) => store.get(at(k))).filter(Boolean),
  storageWrite(rows) {
    for (const r of rows) {
      const old = store.get(at(r));
      if (r.version === "*" ? old : r.version && old.version !== r.version)
        throw Error("version");
    }
    for (const r of rows)
      store.set(at(r), {
        ...r,
        value: JSON.parse(JSON.stringify(r.value)),
        version: String(Math.random()),
      });
  },
  storageDelete: (rows) => rows.forEach((r) => store.delete(at(r))),
  storageList: (user, collection) => ({
    objects: [...store.values()].filter(
      (r) => r.collection === collection && (!user || r.userId === user),
    ),
  }),
};
const day = 86400,
  now = Math.floor(Date.UTC(2027, 0, 10) / 1000);
// The limit: down at once, up after a day, spent starts again every month.
let s = {};
assert.equal(box.purse(s, now).limit, 700);
const sku = (nok) => box.packs.find((p) => p.nok === nok).sku;
assert.equal(box.mayBuy(s, sku(699), now), "OK");
assert.equal(box.mayBuy(s, sku(1399), now), "LIMIT");
assert.equal(box.mayBuy(s, "other", now), "INVALID");
assert.equal(box.setLimit(s, 1500, now), "OK");
assert.equal(box.mayBuy(s, sku(1399), now + day - 1), "LIMIT");
assert.equal(box.mayBuy(s, sku(1399), now + day), "OK");
assert.equal(box.setLimit(s, 0, now + day), "OK");
assert.equal(box.mayBuy(s, sku(19), now + day), "LIMIT");
for (const bad of [-1, 100, "700", null, 1e9])
  assert.equal(box.setLimit(s, bad, now), "INVALID");
box.setLimit(s, 700, now + day);
// A raise that waits is dropped when the limit is lowered.
box.setLimit(s, 0, now + day);
assert.equal(box.purse(s, now + 9 * day).limit, 0);
s = { purse: { limit: 200, month: "2027-01", spent: 190 } };
assert.equal(box.mayBuy(s, sku(55), now), "LIMIT");
assert.equal(box.mayBuy(s, sku(55), now + 31 * day), "OK");
// The share: ten per cent of what is left after tax and the shop's cut.
assert.equal(box.partnerData.active, false);
assert.equal(box.shareOf(1399), 7834);
assert.equal(box.shareOf(19), 106);
// A payment writes receipt, share and diamonds together; given back, all three are turned round once.
const main = { collection: "shelter", key: "main", userId: me };
store.set(at(main), {
  ...main,
  value: { gems: 5, revision: 0 },
  version: "1",
});
const say = (code, more) => ({ code, ...more });
const buy = (platform) => {
  const row = nk.storageRead([main])[0];
  return box.buyGems(
    { userId: me, env: { MODE: "local", APPLE_IAP_SECRET: "x" } },
    { warn() {} },
    nk,
    JSON.parse(JSON.stringify(row.value)),
    row,
    { platform, sku: sku(279), receipt: "r", command_id: "7" },
    say,
  );
};
nk.purchaseValidateApple = () => ({
  validatedPurchases: [{ productId: sku(279), transactionId: "T1" }],
});
assert.equal(buy("apple").code, "OK");
const share = () => [...store.values()].filter((r) => r.collection === "share");
assert.equal(share().length, 1);
assert.equal(share()[0].value.ore, box.shareOf(279));
assert(!JSON.stringify(share()).includes(me), "the share names nobody");
let mine = () => store.get(at(main)).value;
assert.equal(mine().purse.spent, 279);
assert.equal(buy("apple").code, "USED");
assert.equal(share().length, 1);
const spent = mine();
spent.gems = 100;
const t = Math.floor(Date.now() / 1000);
assert.equal(box.givenBack(nk, "T1", t), "OK");
assert.equal(mine().gems, 0);
assert.equal(mine().purse.spent, 0);
assert(share()[0].value.back);
assert.equal(box.givenBack(nk, "T1", t), "BEFORE");
assert.equal(box.givenBack(nk, "T2", t), "UNKNOWN");
// A test purchase is marked and never counted as money set aside.
assert.equal(buy("test").code, "OK");
assert.equal(share().filter((r) => r.value.test).length, 1);
// Counting: only after a yes, only known words, and no trace of who.
const ctx = { userId: me };
const send = (more) =>
  JSON.parse(
    box.numbers(ctx, null, nk, JSON.stringify({ protocol: 1, ...more })),
  ).code;
assert.equal(send({ counts: { "step:01_play": 1 } }), "INVALID");
assert.equal(
  send({ yes: true, counts: { "step:01_play": 1, "time:01_play": 12 } }),
  "OK",
);
assert.equal(send({ yes: true, counts: { "name:kari": 1 } }), "INVALID");
assert.equal(send({ yes: true, counts: { "step:Kari N": 1 } }), "INVALID");
assert.equal(send({ yes: true, counts: { "step:x": 1.5 } }), "INVALID");
assert.equal(
  send({
    yes: true,
    faults: [
      {
        text: `Broken at /Users/kari/game ${me} kari@example.com ${"ab12".repeat(12)}`,
        where: "shop",
        version: "0.9",
        system: "iOS",
      },
    ],
  }),
  "OK",
);
const kept = JSON.stringify(
  [...store.values()].filter((r) =>
    ["numbers", "faults"].includes(r.collection),
  ),
);
for (const trace of [me, "kari", "example", "ab12ab12"])
  assert(!kept.includes(trace), "no trace of " + trace);
assert(kept.includes("Broken at"));
for (let i = 0; i < 50; i++) send({ yes: true, counts: { "step:x": 1 } });
assert.equal(send({ yes: true, counts: { "step:x": 1 } }), "LIMIT");
// The office is closed to players.
assert.equal(
  box.office(ctx, null, nk, '{"action":"list","book":"reports"}'),
  '{"code":"PRIVATE"}',
);
store.set("old", {
  collection: "numbers",
  key: "2020-01-01.3",
  userId: none,
  value: { "step:x": 1 },
});
nk.storageDelete = (rows) =>
  rows.forEach((r) => {
    for (const [k, v] of store) if (v.key === r.key) store.delete(k);
  });
assert.equal(JSON.parse(box.office({}, null, nk, '{"action":"tidy"}')).gone, 1);
// A full yard: the first friends are quick, later ones stay for days, and families come sooner when it fills up.
s = box.begin("stay");
box.change(s, "skip", now);
box.refresh(s, now);
s.caseNo = 5;
assert.equal(box.rest(s), 2400);
s.caseNo = 30;
const places = Object.values(box.capacity(s)).reduce((a, b) => a + b);
assert(box.rest(s) >= 8640 * places && box.rest(s) <= 86400 * places);
s.caseNo = 0;
const pet = (n, until) => ({
  caseNo: n,
  animal: "stay/" + n,
  step: 9,
  until,
  needs: [84, 80, 80, 80, 80, 80],
  clues: [],
  count: 1,
  tended: now,
  evaluated: now,
  owner: true,
  vet: true,
  plan: false,
});
s.residents = [pet(1, now + 9 * day), pet(3, now + 5 * day)];
s.seq = 4;
const roomy = JSON.parse(JSON.stringify(s));
box.refresh(s, now);
assert.equal(
  s.residents.filter((c) => c.until <= now).length,
  1,
  "one at a time",
);
assert.equal(s.residents.find((c) => c.until <= now).caseNo, 3);
roomy.house = 12;
box.refresh(roomy, now);
assert.equal(
  roomy.residents.filter((c) => c.until <= now).length,
  0,
  "plenty of room: nobody leaves early",
);
console.log(
  "PASS safety: spending limit, shelter share, money given back, counting without names, longer stays",
);
// The crew does the check-in for somebody experienced: healthy, vaccinated, settling in, and no experience for it.
s = box.begin("crew");
box.change(s, "skip", now);
s.coins = 9000;
box.refresh(s, now);
assert.throws(() => box.change(s, "welcome", now), /LOCKED/);
while (s.album.length < 10) s.album.push({ ...s.album[0] });
s.house = 12;
s.seq = 14;
s.line = [];
s.pier.n = 1;
box.refresh(s, now);
const had = [s.xp, s.gems, s.coins];
box.change(s, "welcome", now);
const guest = s.residents.find((c) => c.caseNo === 14);
assert.equal(s.step, 15);
assert.deepEqual([s.xp, s.gems], had.slice(0, 2));
assert.equal(had[2] - s.coins, 60);
assert(guest.owner && guest.vet && guest.step === 9 && guest.until > now);
assert(guest.needs[0] >= 84);
box.refresh(s, now);
assert.equal(s.residents.find((c) => c.caseNo === 14).life.shots, 1);
// Nobody on the pier, nobody comes in.
s.pier.n = 0;
s.pier.at = now + 9e4;
assert.throws(() => box.change(s, "welcome", now), /NOBODY/);
console.log("PASS check-in by the crew");
