const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8"), ctx);
const {
  begin,
  change,
  draw,
  family,
  eligible,
  price,
  chance,
  payout,
  level,
  quality,
} = ctx;
assert.deepEqual(
  [0, 60, 61, 300, 3600, 86400].map(price),
  [0, 0, 1, 4, 16, 76],
);
assert.equal(payout(80, 90), 189);
assert(Math.abs(chance(80, 90, 100) - 0.8055) < 1e-8);
assert(
  chance(60, 90, 100) < chance(80, 90, 100) &&
    chance(80, 90, 100) <= chance(100, 90, 100),
);
let s = begin("dog"),
  now = 100000;
for (let i = 0; i < 15; i++) {
  const skipped = structuredClone(s);
  change(skipped, "skip", now);
  assert.equal(skipped.xp, 100);
  assert.equal(skipped.coins, 836);
  assert.equal(skipped.album.length, 1);
  assert.throws(() => change(skipped, "skip", now));
  change(s, ctx.steps[i][0], (now += 16));
  s = structuredClone(s);
}
assert.equal(s.coins, 836);
assert.equal(s.xp, 100);
assert.equal(level(s.xp), 2);
for (let i = 0; i < 100000; i++) {
  let f = family(i % 2);
  f[["safe", "allowed", "together", "support"][i % 4]] = false;
  assert(!eligible(s, f));
}
s.count = 2;
assert(!eligible(s, { ...family(0), capacity: 1 }));
s.caseNo = 1;
s.round = 0;
s.next = now;
s.offered = false;
draw(s, now + 2399, () => 1);
assert.equal(s.round, 2);
draw(s, now + 3599, () => 1);
assert(!s.offered);
draw(s, now + 3600, () => 1);
assert(s.offered);
change(s, "build:2", now);
// After the guided start nothing is skipped for free.
s.tour = 99;
assert.throws(() => change(s, "finish:0", now));
change(s, "finish:0", now + 60);
assert.throws(() => change(s, "finish:0", now + 60));
assert.equal(s.built[2], 1);
s.coins = 0;
s.gems = 0;
change(s, "next", now);
assert.equal(s.paid, 0);
assert.equal(s.coins, 0);
s = begin("long");
change(s, "skip", now);
while (level(s.xp) < 50) {
  change(s, "next", now);
  while (s.step !== 15) {
    if (s.step === 9) now = Math.max(now, s.until);
    change(s, ctx.steps[s.step][0], (now += 1201));
  }
}
assert.equal(s.xp, 104500);
assert.equal(s.album.length, 1045);
console.log(
  "PASS skip/resume, gates, forced offer, costs, shortage, 1045 placements through level 50",
);
const account = begin("qa"),
  order = {
    id: "local-1",
    owner: "qa",
    environment: "local",
    amount: 30,
    status: "pending",
  };
ctx.testReceipt(account, order);
assert.equal(account.gems, 15);
for (const invalid of [{ owner: "x" }, { environment: "prod" }, { amount: 1 }])
  assert.throws(() => ctx.testReceipt(account, { ...order, ...invalid }));
for (let i = 0; i < 100; i++)
  ctx.testReceipt(account, { ...order, status: "verified" });
assert.equal(account.gems, 45);
for (let i = 0; i < 2; i++)
  ctx.testReceipt(account, { ...order, status: "refund" });
assert.equal(account.gems, 15);
ctx.purchase(account, "bow", 3);
assert.throws(() => ctx.purchase(account, "bow", 3));
assert.equal(account.gems, 12);
console.log("PASS local receipt replay, refund and cosmetic price");
const leap = Date.UTC(2024, 1, 29) / 1000;
assert.equal(ctx.age(leap, Date.UTC(2025, 1, 28) / 1000, true).months, 12);
assert.equal(ctx.age(leap, Date.UTC(2035, 1, 28) / 1000, true).stage, 3);
for (let day = 0; day < 5; day++) {
  const ts = Date.UTC(2026, 11, 21 + day) / 1000;
  for (const event of ["vet", "dry", "play"]) ctx.quest(account, ts, event);
  ctx.quest(account, ts, "daily");
  assert.throws(() => ctx.quest(account, ts, "daily"));
  if (day === 4) {
    const before = account.gems;
    ctx.quest(account, ts, "weekly");
    assert.equal(account.gems, before + 3);
    assert.throws(() => ctx.quest(account, ts, "weekly"));
  }
}
console.log("PASS leap birthday and UTC weekly/daily claims");
assert.equal(s.album[1].clues[0].card, 1);
assert.equal(
  new Set(s.album.flatMap((r) => r.clues.map((c) => c.card))).size,
  49,
); // default path always picks the window
let variant = begin("alt");
for (const action of [
  "rug",
  "blanket",
  "id",
  "exam",
  "vet",
  "dry",
  "meal",
  "nest",
])
  change(variant, action, now++);
assert.equal(variant.clues[1].card, 41);
assert.equal(s.album[39].familyIndex, 18);
console.log(
  "PASS stored observation IDs and 50-clue coverage across both bed choices",
);
