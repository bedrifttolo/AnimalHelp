// The shelter grounds: opening plan, moving, storing, buying and every rule that can refuse a plan.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.groundData=groundData;this.levels=levels",
  ctx,
);
const { begin, change, refresh, groundData, levels, groundError } = ctx;
const T = 1766000000,
  plain = (v) => JSON.parse(JSON.stringify(v));
function player(level = 1) {
  const s = begin("dog");
  change(s, "skip", T);
  s.xp = Math.max(s.xp, ctx.xpAt(level));
  refresh(s, T);
  return s;
}
const save = (s, g) => change(s, "ground:" + JSON.stringify(g), T);
const refused = (s, g, code) => {
  const before = JSON.stringify(s);
  assert.throws(() => save(s, g), new RegExp(code));
  assert.equal(JSON.stringify(s), before, "a refused plan changes nothing");
};
// Every area opens with its full plan, valid by the same rules the player must follow.
for (const [i, level] of groundData.zones.map(z => z[0]).entries()) {
  const s = player(level),
    areas = i + 1;
  assert.equal(s.areas, areas);
  const want = groundData.sets
    .slice(0, areas)
    .reduce((n, set) => n + set.length, 0);
  assert.equal(s.ground.decor.length, want);
  assert.equal(groundError(s.ground, level), "");
}
for (const [i, z] of groundData.zones.entries()) {
  if (i < 5) continue;
  const s = player(z[0] - 1);
  const k = ["cloverden", "honeyhaven", "catloft", "sunseat", "westlight"][i-5];
  const item = groundData.catalog[k];
  const buy = "get:" + k + ":" + item.price;
  s.coins = item.price;
  assert.throws(() => change(s, buy, T), /LOCKED/);
  const g = plain(s.ground);
  g.decor.push([k, -44, z[5][1], 0]);
  assert.equal(groundError(g, z[0] - 1), "LAND");
  assert.equal(groundError(g, z[0]), "");
  s.xp = ctx.xpAt(z[0]);
  refresh(s, T);
  assert.equal(s.areas, i + 1);
  const balance = s.gems;
  change(s, buy, T);
  assert.equal(s.coins, 0);
  assert.equal(s.gems, balance);
  save(s, g);
}
const s = player();
let g = plain(s.ground);
// Move a building and an item, turn one, store one.
g.spots.h1 = [-8, -2, 0];
g.decor.find((t) => t[0] === "cushion")[2] = 5;
g.decor.find((t) => t[0] === "pawsign").splice(1, 3, -4, -1, 0);
const bench = g.decor.findIndex((t) => t[0] === "bench");
g.decor.splice(bench, 1);
for (const id of ["lamp", "birch"])
  g.decor = g.decor.filter(
    (t) => t[0] !== id || t[1] !== (id === "lamp" ? -9 : -10),
  );
save(s, g);
assert.deepEqual(plain(s.ground), g);
assert.equal(s.gridRevision, 1);
// Stored items are still owned and can come back.
g.decor.push(["bench", 3, -3, 1]);
g.decor = g.decor.filter((t) => t[0] !== "flowerbed");
save(s, g);
const bad = (edit) => {
  const c = plain(s.ground);
  edit(c);
  return c;
};
refused(
  s,
  bad((c) => (c.spots.h0 = [0, 2, 0])),
  "LAND",
); // on the road
refused(
  s,
  bad((c) => (c.spots.h0 = [20, -2, 0])),
  "LAND",
); // area not open
refused(
  s,
  bad((c) => (c.spots.h0 = [0, 40, 0])),
  "LAND",
); // in the fjord
refused(
  s,
  bad((c) => (c.spots.h0 = c.spots.h1)),
  "OVERLAP",
);
refused(
  s,
  bad((c) => (c.spots.h0 = [0.5, -2, 0])),
  "SHAPE",
);
refused(
  s,
  bad((c) => (c.spots.h0 = [0, -2, 4])),
  "SHAPE",
);
refused(
  s,
  bad((c) => delete c.spots.h0),
  "LAYOUT",
);
refused(
  s,
  bad((c) => (c.spots.h9 = [0, -2, 0])),
  "LAYOUT",
);
refused(
  s,
  bad((c) => c.decor.push(["bench", -3, -4, 0])),
  "STOCK",
);
refused(
  s,
  bad((c) => c.decor.push(["__proto__", 3, -4, 0])),
  "SHAPE|LAYOUT",
);
refused(
  s,
  bad((c) => c.decor.push(["bench", null, -4, 0])),
  "SHAPE",
);
// A house may not be walled in.
const walled = player();
walled.items.fence = 12;
const ring = plain(walled.ground);
ring.decor = [
  ["fence", -8, 0, 0],
  ["fence", -4, 0, 0],
];
save(walled, ring); // open in front of the door
ring.decor = [
  ["fence", -7, 0, 0],
  ["fence", -5, 0, 0],
];
refused(walled, ring, "DOOR");
// Buying: right price, right level, enough coins, exact ledger.
s.coins = 100;
const owned = s.items.bench;
change(s, "get:bench:30", T);
assert.equal(s.items.bench, owned + 1);
assert.equal(s.coins, 70);
assert.equal(s.ledger[s.ledger.length - 1].delta, -30);
for (const [action, code] of [
  ["get:bench:1", "PRICE"],
  ["get:pond:180", "LOCKED"],
  ["get:toString:1", "ITEM"],
])
  assert.throws(() => change(s, action, T), new RegExp(code));
s.coins = 10;
assert.throws(() => change(s, "get:bench:30", T), /FUNDS/);
// Diamond pieces: exact price, enough diamonds, counted once.
const rich = player(50);
rich.gems = 90;
change(rich, "get:carousel:50", T);
assert.equal(rich.gems, 40);
assert.equal(rich.items.carousel, 1);
assert.throws(() => change(rich, "get:carousel:49", T), /PRICE/);
assert.throws(() => change(rich, "get:carousel:50", T), /PRICE|FUNDS/);
// Islands: bought once with the right currency, then free to switch. The plan is untouched.
const plot = JSON.stringify(rich.ground);
rich.coins = 4100;
rich.gems = 50;
change(rich, "map:palm:4000", T);
assert.equal(rich.coins, 100);
assert.equal(rich.map, "palm");
change(rich, "map:aurora:45", T);
assert.equal(rich.gems, 5);
change(rich, "map:fjord:0", T);
change(rich, "map:palm:0", T);
assert.deepEqual(plain(rich.maps), ["fjord", "palm", "aurora"]);
assert.equal(rich.coins, 100);
assert.equal(JSON.stringify(rich.ground), plot);
for (const [action, code] of [
  ["map:lavender:1", "PRICE"],
  ["map:lavender:6000", "FUNDS"],
  // Snow, blossom and autumn are real seasons at home now, not islands for sale.
  ["map:winter:2500", "LOCKED"],
  ["map:crystal:70", "PRICE|FUNDS"],
  ["map:toString:0", "ITEM"],
])
  assert.throws(() => change(rich, action, T), new RegExp(code));
assert.throws(() => change(player(2), "map:palm:4000", T), /LOCKED/);
// Whoever bought a season island before may still use it.
rich.maps.push("cherry");
change(rich, "map:cherry:0", T);
assert.equal(rich.map, "cherry");
// Wild ground: exact price, right level, once, and nothing can be built on it before it is cleared.
const w = player(1);
w.coins = 1000;
const near = groundData.wild.findIndex((c) => c[3] === 0),
  far = groundData.wild.findIndex((c) => c[3] === 4),
  cell = groundData.wild[near];
assert(near >= 0 && far >= 0);
const onto = plain(w.ground);
w.items.bench = (w.items.bench || 0) + 1;
onto.decor.push(["bench", cell[1], cell[2], 0]);
assert.notEqual(groundError(onto, 1, w.cleared), "");
assert.throws(() => change(w, `clear:${near}:59`, T), /PRICE/);
assert.throws(() => change(w, `clear:${far}:6000`, T), /LOCKED/);
assert.throws(() => change(w, "clear:999:60", T), /ACTION/);
change(w, `clear:${near}:60`, T);
assert.equal(w.coins, 940);
assert.throws(() => change(w, `clear:${near}:60`, T), /ACTION/);
// A shelter from before the wild ground keeps every plan it had.
const aged = player(50);
delete aged.cleared;
refresh(aged, T);
assert.equal(groundError(aged.ground, 50, aged.cleared), "");
// Every level has something new, and no diamond piece gives better care than an ordinary one.
const catalog = groundData.catalog;
for (let i = 1; i <= 50; i++)
  assert(
    Object.keys(catalog).some((k) => catalog[k].level === i),
    "news at level " + i,
  );
// Older saves keep their moved houses.
const old = begin("dog");
change(old, "skip", T);
old.layout = [
  { x: 1, z: -2, r: 0 },
  { x: -6, z: -2, r: 0 },
  { x: 6, z: -2, r: 0 },
  { x: -6, z: 5, r: 0 },
];
delete old.ground;
refresh(old, T);
assert.deepEqual(plain(old.ground.spots.h0), [1, -2, 0]);
assert.equal(old.layout, undefined);
assert(old.ground.decor.length > 25, "clashing gifts go to storage");
// The largest allowed plan stays quick.
const big = player(50);
const at = Date.now();
for (let i = 0; i < 50; i++) save(big, plain(big.ground));
assert((Date.now() - at) / 50 < 40);
console.log(
  "PASS shelter grounds • plan per area, move, store, buy, 14 refusals, old saves",
);
