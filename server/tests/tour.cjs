// The guided start: in order, stored, three free things that must fit, a reward once, and nothing lost by skipping.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.groundData=groundData;this.kitChoices=kitChoices;this.tourLast=tourLast",
  ctx,
);
const {
  begin,
  change,
  refresh,
  groundError,
  groundData,
  kitChoices,
  tourLast,
} = ctx;
const T = 1766000000,
  plain = (v) => JSON.parse(JSON.stringify(v));
function fresh() {
  const s = begin("dog");
  change(s, "skip", T);
  refresh(s, T);
  return s;
}
function spot(s, kind) {
  for (let x = -14; x < 14; x++)
    for (let z = -10; z < 8; z++) {
      const g = plain(s.ground);
      g.decor.push([kind, x, z, 0]);
      if (!groundError(g, 1, s.cleared)) return [x, z, 0];
    }
  throw Error("no room for " + kind);
}
const s = fresh();
assert.equal(s.tour, 0);
assert.throws(() => change(s, "tour:2", T), /ACTION/);
const coins = s.coins;
for (const k in kitChoices) {
  for (const it of kitChoices[k]) assert(groundData.catalog[it], it);
  assert.throws(() => change(plain(s), `kit:${k}:carousel:0:0:0`, T), /ITEM/);
  assert.throws(() =>
    change(plain(s), `kit:${k}:${kitChoices[k][0]}:0:0:0`, T),
  );
  const at = spot(s, kitChoices[k][1]).join(":");
  change(s, `kit:${k}:${kitChoices[k][1]}:${at}`, T);
  assert.throws(
    () => change(s, `kit:${k}:${kitChoices[k][1]}:${at}`, T),
    /ACTION/,
  );
}
assert.equal(s.coins, coins, "all three are free");
const gems = s.gems;
for (let n = 1; n <= tourLast; n++) {
  change(s, "tour:" + n, T);
  // What Ada asks for at each stop can really be done by someone who owns nothing yet.
  const t = plain(s);
  if (n === 3) {
    t.bowls.w_dish0.n = 0;
    change(t, "fill:w_dish0:dryfood", T);
  }
  if (n === 6) change(s, "reap:x:0,1,2,3", T);
  if (n === 7) change(t, "make:mash", T);
}
assert.equal(s.tour, 99);
assert.equal(s.gems, gems + 3);
assert(s.coins >= coins + 150);
assert.throws(() => change(s, "tour:1", T), /ACTION/);
assert.throws(() => change(s, "kit:home:cathouse:0:0:0", T), /ACTION/);
const lazy = fresh();
change(lazy, "tour:99", T);
for (const k in kitChoices)
  assert(lazy.items[kitChoices[k][0]] > 0, "waits in the shed");
const old = fresh();
delete old.tour;
refresh(old, T);
assert.equal(old.tour, 99);
console.log(
  "PASS tour • order, three free choices, one reward, skip, older players",
);
