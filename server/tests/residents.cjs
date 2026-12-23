const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext("Math.random = () => 0", ctx); // repeatable visits
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8"), ctx);
const { begin, change, refresh, steps, family, eligible } = ctx;
const plain = (x) => JSON.parse(JSON.stringify(x));
const H = 3600;
let now = 1766000000;
function ready() {
  const s = begin("dog");
  change(s, "skip", now);
  refresh(s, now);
  return s;
}
function until(s, step) {
  while (s.step !== step) {
    if (s.step === 9) now = Math.max(now, s.until);
    change(s, steps[s.step][0], (now += 1201));
  }
}
{
  const original = ready();
  assert.equal(original.breedFrom, 0);
  delete original.breedFrom;
  original.seq = 83;
  refresh(original, now);
  assert.equal(original.breedFrom, 84);
  original.seq++;
  refresh(original, now);
  assert.equal(original.breedFrom, 84);
}
// The parts of the overview this test is about.
const places = (s) => {
  const { used, total, partner, open, most } = s.places;
  return { used, total, partner, open, most };
};
// Two cases side by side, and each keeps its own clues, needs and choices.
let s = ready();
assert.deepEqual(places(s), {
  used: 0,
  total: 2,
  partner: false,
  open: true,
  most: 3,
});
change(s, "next", now);
change(s, "rug", now);
change(s, "blanket", now);
const birk = plain({
  id: s.animal,
  clues: s.clues,
  needs: s.needs,
  step: s.step,
});
change(s, "harbor", now);
assert.equal(s.step, 15);
assert.throws(() => change(s, "harbor", now));
assert.throws(() => change(s, "open:99", now));
// Birk fills the only cat place, so the bonded pair gets the partner place, together.
change(s, "next", now);
assert.equal(s.caseNo, 2);
assert.equal(s.partner, true);
change(s, "harbor", now);
// Luna is a dog. The dog place is free.
change(s, "next", now);
assert.equal(s.partner, false);
change(s, "harbor", now);
const coins = s.coins,
  seq = s.seq;
assert.throws(() => change(s, "next", now), /FULL/);
assert.equal(s.coins, coins);
assert.equal(s.seq, seq);
refresh(s, now);
assert.deepEqual(places(s), {
  used: 2,
  total: 2,
  partner: true,
  open: false,
  most: 3,
});
change(s, "open:1", now);
assert.deepEqual(
  plain({ id: s.animal, clues: s.clues, needs: s.needs, step: s.step }),
  birk,
);
assert.equal(s.residents.length, 2);
until(s, 15);
assert.equal(s.album.length, 2);
// One cat place is still too small for two. An extra cat room lets both move in at once.
assert.equal(s.residents[0].partner, true);
s.xp = 548;
s.coins = 5000;
change(s, "build:5", now);
change(s, "finish:0", (now += 600));
assert.equal(s.residents.find((c) => c.caseNo === 2).partner, false);
assert.equal(new Set(s.ledger.map((l) => l.key)).size, s.ledger.length);
console.log(
  "PASS parallel cases, partner place, bonded pair, full center, transfer",
);
// Absence: 30 days never costs a home, coins or health.
s = ready();
change(s, "next", now);
until(s, 10);
change(s, "harbor", now);
const before = plain(s);
now += 30 * 24 * H;
const looked = plain(s);
refresh(looked, now);
refresh(looked, now);
const c = looked.residents[0];
assert(c.needs.every((v) => v >= 50));
assert.deepEqual(
  [1, 2, 4].map((i) => c.needs[i]),
  [55, 55, 55],
);
assert.equal(c.needs[0], 84);
assert.equal(c.needs[5], 50); // arrived lower, unchanged by time
assert.equal(looked.coins, before.coins);
// The same end state whether evaluated once or hourly.
const stepped = plain(before);
for (let t = 1; t <= 12; t++)
  refresh(stepped, before.residents[0].tended + t * H);
const once = plain(before);
refresh(once, before.residents[0].tended + 12 * H);
once.residents[0].needs.forEach((v, i) =>
  assert(Math.abs(v - stepped.residents[0].needs[i]) < 1e-9),
);
change(s, "open:1", now);
refresh(s, now);
assert(!eligible({ ...s, plan: true }, family(0)));
assert.throws(() => change(plain(s), "play", now), /SAFETY/);
const money = s.coins,
  xp = s.xp;
change(s, "tend", now);
assert.throws(() => change(s, "tend", now));
assert.equal(s.coins, money);
assert.equal(s.xp, xp);
until(s, 15);
console.log(
  "PASS 30 days away, floor 55, closed form equals hourly, free care reopens visits",
);
// Each early building changes the outcome of real care.
for (const [id, caseNo, need, gain] of [
  [2, 1, 5, 6],
  [6, 1, 2, 8],
  [7, 1, 0, 6],
  [8, 3, 5, 6],
  [9, 1, 4, 6],
]) {
  const run = (built, n = caseNo) => {
    const k = ready();
    k.seq = n;
    if (built) k.built[id] = built;
    change(k, "next", now);
    until(k, 11);
    return k.needs[need];
  };
  assert(Math.abs(run(1) - run(0) - gain) < 0.01, "building " + id);
  assert(Math.abs(run(3) - run(0) - gain - 4) < 0.01);
  if ([2, 8, 9].includes(id))
    assert.equal(run(1, caseNo === 1 ? 3 : 1), run(0, caseNo === 1 ? 3 : 1));
}
for (const [id, extra] of [
  [3, 1],
  [5, 1],
  [10, 2],
  [14, 2],
  [20, 3],
  [30, 3],
  [39, 2],
  [48, 3],
]) {
  const k = ready();
  k.built[id] = 1;
  refresh(k, now);
  assert.equal(k.places.total, 2 + extra);
}
console.log("PASS building effects 2, 6, 7, 8, 9 and all places by level");
