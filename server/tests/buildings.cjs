const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext("Math.random = () => 0", ctx); // repeatable visits
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.buildings=buildings;this.levels=levels",
  ctx,
);
const { begin, change, refresh, steps, buildings, levels } = ctx;
const T = 1766000000;
const near = (a, b, m) => assert(Math.abs(a - b) < 0.02, `${m}: ${a} vs ${b}`);
function run(id, tier, caseNo, to = 15, pick = 0) {
  const s = begin("dog");
  let now = T;
  change(s, "skip", now);
  s.coins = 5000;
  if (tier) s.built[id] = tier;
  s.seq = caseNo;
  refresh(s, now);
  change(s, "next", now);
  while (s.step !== to) {
    if (s.step === 9) now = Math.max(now, s.until);
    refresh(s, now);
    const options = steps[s.step];
    change(
      s,
      options[Math.min(s.step === 12 ? pick : 0, options.length - 1)],
      now,
    );
    now += s.step === 10 ? 1201 : 5;
  }
  return s;
}
const example = { any: 1, cat: 1, dog: 0, pair: 2, senior: 9, recovery: 4 };
const other = { cat: 4, dog: 5, pair: 1, senior: 4, recovery: 0 };
const tested = new Set([1, 4]);
for (const b of buildings) {
  assert(b.nb && b.en && levels[b.id - 1].id === b.id);
  for (const e of b.effects) {
    if (e.type === "care") {
      const n = example[e.who] === 0 ? 10 : example[e.who];
      const base = run(b.id, 0, n, 12).needs[e.need];
      const want = (g) => Math.min(100, base + g);
      near(run(b.id, 1, n, 12).needs[e.need], want(e.gain), "care " + b.id);
      near(run(b.id, 3, n, 12).needs[e.need], want(e.gain + 4), "tier " + b.id);
      assert(want(e.gain) > base, "effect hidden by the ceiling " + b.id);
      if (e.who !== "any") {
        const m = other[e.who] || 10;
        near(
          run(b.id, 1, m, 12).needs[e.need],
          run(b.id, 0, m, 12).needs[e.need],
          "only " + e.who + " " + b.id,
        );
      }
      tested.add(b.id);
    }
    if (e.type === "place") {
      const s = run(b.id, 1, 1);
      refresh(s, T);
      assert.equal(s.places.total, 2 + e.n + 2 * Math.floor(s.house / 3));
      tested.add(b.id);
    }
    if (e.type === "activity") {
      const s = run(8, 1, 1);
      s.built[b.id] = 2;
      delete s.offers;
      refresh(s, T);
      while (s.offers[0].id !== b.id) change(s, "swap:" + s.offers[0].hour, T);
      const coins = s.coins,
        xp = s.xp,
        hour = s.offers[0].hour;
      change(s, "offer:" + hour, T);
      assert.equal(s.coins - coins, 20);
      assert.equal(s.xp - xp, 7);
      assert.throws(() => change(s, "offer:" + hour, T));
      refresh(s, T - 7200);
      refresh(s, T);
      assert.equal(s.offers.length, 0, "same hour once");
      tested.add(b.id);
    }
  }
}
const list = (s, n) => s.album.at(-1);
// 17 follows level, the rest are built.
let a = run(0, 0, 8),
  b = begin("x");
assert.equal(list(a).kind, "foster");
b = (() => {
  const s = begin("dog");
  change(s, "skip", T);
  s.xp = 6480;
  s.seq = 8;
  s.coins = 500;
  refresh(s, T);
  return s;
})();
let now = T;
change(b, "next", now);
while (b.step !== 15) {
  if (b.step === 9) now = Math.max(now, b.until);
  change(b, steps[b.step][0], (now += 1201));
}
assert.equal(b.rep - a.rep, 1);
tested.add(17);
a = run(27, 0, 4, 10);
b = run(27, 1, 4, 10);
for (const s of [a, b]) {
  s.plan = true;
  s.round = 0;
  s.next = T;
  s.needs = [84, 75, 75, 75, 75, 75];
  s.clues = [];
  s.offered = false;
  ctx.draw(s, T, () => 1);
}
assert.equal(a.next - T, 1200);
assert.equal(b.next - T, 900);
tested.add(27);
for (const [built, max] of [
  [0, 1],
  [1, 2],
]) {
  const s = begin("dog");
  change(s, "skip", T);
  s.coins = 900;
  if (built) s.built[35] = 1;
  let partners = 0;
  try {
    for (;;) {
      change(s, "next", T);
      if (s.partner) partners++;
      change(s, "harbor", T);
    }
  } catch (e) {
    assert.match(String(e), /FULL/);
  }
  assert.equal(partners, max);
}
tested.add(35);
assert.throws(() => change(run(37, 0, 1), "collar:2", T));
a = run(37, 1, 1);
change(a, "collar:2", T);
assert.equal(a.collar, 2);
assert.throws(() => change(a, "collar:9", T));
tested.add(37);
assert.equal(run(38, 1, 1).rep - run(38, 0, 1).rep, 1);
assert.equal(run(38, 1, 4).rep, run(38, 0, 4).rep);
tested.add(38);
assert.equal(run(41, 1, 1).album.at(-1).paid, 50);
tested.add(41);
for (const [built, max] of [
  [0, 6],
  [1, 8],
]) {
  const s = run(8, 1, 1);
  if (built) s.built[46] = 1;
  refresh(s, T + 40 * 3600);
  refresh(s, T + 90 * 3600);
  assert.equal(s.offers.length, max);
  assert.equal(new Set(s.offers.map((o) => o.hour)).size, max);
}
tested.add(46);
for (const [built, gain] of [
  [0, 1],
  [1, 2],
]) {
  const s = run(49, built, 1),
    rep = s.rep;
  change(s, "read:1", T + 200000);
  assert.equal(s.rep - rep, gain);
}
tested.add(49);
a = begin("dog");
change(a, "skip", T);
a.built[50] = 1;
now = T;
for (let i = 0; i < 10; i++) {
  change(a, "next", now);
  while (a.step !== 15) {
    if (a.step === 9) now = Math.max(now, a.until);
    change(a, steps[a.step][0], (now += 1201));
  }
}
assert.equal(a.marks, 1);
tested.add(50);
assert.equal(levels.filter((l) => !tested.has(l.id)).length, 0);
console.log(
  "PASS a measured effect for 48 of 50 levels, 1 is the start, 4 is social",
);
// Outcomes. A memory book is quiet; permanent care for the same cat is supported as usual.
const care = run(0, 0, 9),
  memory = run(0, 0, 9, 15, 1);
assert.equal(list(care).kind, "comfort");
assert(list(care).money > 0);
assert.equal(list(memory).kind, "memory");
assert.equal(list(memory).money, 0);
assert.equal(care.xp - memory.xp, 55);
assert.equal(care.rep - memory.rep, 3);
assert.equal(memory.gems, 15);
assert(!memory.ledger.some((l) => l.key.startsWith("home:dog/9")));
assert.equal(list(run(0, 0, 3)).kind, "reunion");
console.log("PASS reunion, foster, permanent care and a quiet memory book");
