// The guided start: in order, stored, three free things that must fit, a reward once, and nothing lost by skipping.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.groundData=groundData;this.kitChoices=kitChoices;this.tourLast=tourLast;this.guideStops=guideStops",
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
  // What Daria asks for at each stop can really be done by someone who owns nothing yet.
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
// The longer walk: every stop in order, everything Daria asks for can be done, waits are skipped for free.
{
  const s = fresh(),
    G = ctx.guideStops,
    gems = s.gems,
    go = (a) => {
      change(s, a, T);
      refresh(s, T);
    };
  assert.equal(s.guide, 0);
  assert.throws(() => change(s, "guide:2", T), /ACTION/);
  for (let i = 0; i < G.length; i++) {
    const name = G[i][0];
    assert.equal(s.guide, i);
    assert.equal(s.tour, G[i][1], "an older app would find its place");
    if (kitChoices[name]) {
      const it = kitChoices[name][1],
        at = spot(s, it);
      go(`kit:${name}:${it}:${at.join(":")}`);
      assert(
        s.sites.some((j) => j.k === it && j.free && j.end > T),
        "under construction",
      );
    }
    if (name === "raise") {
      go(`raise:${s.sites[0].x}:${s.sites[0].z}:0`);
      assert.equal(s.sites.length, 0);
    }
    if (name === "intake") {
      go("next");
      while (s.step < 9) go(ctx.steps[s.step][0]);
      go("harbor");
    }
    const no = s.residents && s.residents.length ? s.residents[0].caseNo : 0;
    if (name === "fill") {
      s.bowls.w_dish0.n = 0;
      go("fill:w_dish0:dryfood");
    }
    if (name === "wash") {
      assert(s.residents[0].life.coat >= 28);
      s.residents[0].life.coat = 30;
      go(`bath:${no}`);
    }
    if (name === "cuddle") go(`care:${no}`);
    if (name === "romp")
      go(`romp:${no}:${ctx.feline(no) ? "feather" : "tennis"}`);
    if (name === "reap") go("reap:x:0,1,2,3");
    if (name === "sow") go("sow:carrot:0,1");
    if (name === "make") go("make:mash");
    if (name === "take") {
      assert.throws(() => change(plain(s), "take:pot", T), /WAIT/);
      go("rush:work:pot:0");
      go("take:pot");
    }
    if (name === "parcel") go("parcel:0");
    go("guide:" + (i + 1));
  }
  assert.equal(s.tour, 99);
  assert.equal(s.guide, 99);
  assert(s.gems >= gems + 3 && s.skips <= 3);
  assert.throws(
    () => change(s, "rush:bed:0:0", T),
    /PRICE/,
    "after that waiting costs again",
  );
  const half = fresh();
  half.tour = 6;
  delete half.guide;
  refresh(half, T);
  assert.equal(G[half.guide][1], 6);
}
console.log(
  "PASS tour • order, three free choices, one reward, skip, older players",
);
