// Room by level, dog and cat houses, who turns up on the pier and when, and trips to fetch someone.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.lifeData=lifeData;this.groundData=groundData;this.buildings=buildings",
  ctx,
);
const { begin, change, refresh, lifeData, groundData, buildings, xpAt } = ctx;
const T = Date.UTC(2027, 3, 19, 10) / 1000,
  HOUR = 3600;
const plain = (x) => JSON.parse(JSON.stringify(x));
const act = (s, a, at = T) => {
  change(s, a, at);
  refresh(s, at);
};
const no = (s, a, code, at = T) =>
  assert.throws(() => change(plain(s), a, at), new RegExp(code), a);
function shelter(lvl, seed = "room") {
  const s = begin(seed);
  change(s, "skip", T);
  s.xp = xpAt(lvl);
  s.coins = 1e7;
  s.gems = 500;
  refresh(s, T);
  return s;
}
const add = (s, kind, n) => {
  for (let i = 0; i < n; i++) s.ground.decor.push([kind, 0, 0, 0]);
  refresh(s, T);
};
// The level always has room for what the rooms and the main house give, with something left for houses.
let last = 0;
for (let lvl = 1; lvl <= 120; lvl++) {
  const s = shelter(lvl);
  s.house = Math.max(1, lifeData.house.filter((h) => h.level <= lvl).length);
  for (const b of buildings) if (b.id <= lvl) s.built[b.id] = 1;
  refresh(s, T);
  const most = ctx.roomFor(lvl);
  assert.ok(most >= last, "never less room");
  assert.ok(
    s.places.total <= most,
    "level " + lvl + " total " + s.places.total + " of " + most,
  );
  last = most;
  // As many houses as one likes: the level decides.
  add(s, "doghouse", 60);
  assert.equal(s.places.total, most, "full at level " + lvl);
}
assert.equal(last, 40);
// One dog house is one place for a dog, and none for a cat. Things put away give nothing.
{
  const s = shelter(5),
    before = plain(ctx.capacity(s));
  add(s, "doghouse", 1);
  assert.deepEqual(plain(ctx.capacity(s)), { ...before, dog: before.dog + 1 });
  add(s, "cathouse", 1);
  assert.equal(ctx.capacity(s).cat, before.cat + 1);
  s.ground.decor = s.ground.decor.filter((d) => d[0] !== "doghouse");
  assert.equal(ctx.capacity(s).dog, before.dog);
}
// Houses cost more the more there are. Other things do not.
{
  const s = shelter(30);
  const first = ctx.homePrice(s, "doghouse");
  assert.equal(first, groundData.catalog.doghouse.price);
  act(s, "get:doghouse:" + first);
  const second = ctx.homePrice(s, "doghouse");
  assert.ok(second > first);
  no(s, "get:doghouse:" + first, "PRICE");
  act(s, "get:doghouse:" + second);
  assert.ok(ctx.homePrice(s, "doghouse") - second > second - first);
  assert.equal(ctx.homePrice(s, "oak"), groundData.catalog.oak.price);
}
// The first four are there at once. After that they come one to four hours apart, never more than three waiting.
{
  const s = shelter(20, "pier");
  assert.equal(s.pier.n, 1);
  add(s, "petkennel", 6);
  s.seq = 9;
  s.pier = { n: 0, k: 1, at: T + 5000 };
  refresh(s, T);
  assert.equal(s.pier.n, 0);
  no(s, "next", "NOBODY");
  refresh(s, T + 5000);
  assert.equal(s.pier.n, 1);
  const gaps = [];
  for (let k = 0; k < 60; k++) {
    s.pier.k = k;
    gaps.push(ctx.gap(s));
  }
  assert.ok(Math.min(...gaps) >= HOUR && Math.max(...gaps) <= 4 * HOUR);
  assert.ok(new Set(gaps).size > 40, "not a timetable");
  refresh(s, T + 90 * 86400);
  assert.equal(s.pier.n, 3);
  // Nobody can fill the shelter by waiting a month: the next one is hours away again.
  const late = T + 90 * 86400;
  change(s, "next", late);
  refresh(s, late);
  assert.equal(s.pier.n, 2);
  // The lighthouse guides them in sooner.
  const slow = ctx.gap(s);
  s.built[50] = 1;
  assert.ok(ctx.gap(s) < slow);
  const early = shelter(3, "new");
  early.pier.n = 0;
  refresh(early, T);
  assert.equal(early.pier.n, 1, "a new player never waits");
}
// Rescue trips: the same price for a dog and a cat, paid once, and the right kind comes back.
for (const who of ["dog", "cat", "any"]) {
  const s = shelter(20, "trip" + who),
    cost = ctx.tripCost(s, who);
  add(s, "petkennel", 9);
  assert.equal(ctx.tripCost(s, "dog"), ctx.tripCost(s, "cat"));
  assert.ok(ctx.tripCost(s, "any") < ctx.tripCost(s, "dog"));
  no(shelter(4), "trip:" + who + ":" + ctx.tripCost(shelter(4), who), "LOCKED");
  no(s, "trip:" + who + ":" + (cost - 1), "PRICE");
  no(s, "trip:bird:" + cost, "ACTION");
  s.pier.n = 0;
  s.pier.at = T + 9e8;
  s.seq = 6;
  const coins = s.coins;
  act(s, "trip:" + who + ":" + cost);
  assert.equal(s.coins, coins - cost);
  no(s, "trip:" + who + ":" + cost, "AWAY");
  const end = s.trip.end;
  assert.equal(end - T, 2700);
  refresh(s, end - 1);
  assert.equal(s.pier.n, 0);
  refresh(s, end);
  assert.equal(s.pier.n, 1);
  assert.ok(!s.trip);
  if (who !== "any") assert.equal(ctx.feline(s.seq), who === "cat");
  act(s, "next", end);
}
{
  const s = shelter(20, "hurry");
  add(s, "petkennel", 9);
  s.built[13] = s.built[47] = 1;
  act(s, "trip:any:" + ctx.tripCost(s, "any"));
  assert.equal(s.trip.end - T, 2700 - 25 * 60);
  const gems = s.gems;
  no(s, "home:trip:0", "PRICE");
  act(s, "home:trip:" + ctx.price(s.trip.end - T));
  assert.ok(!s.trip && s.gems < gems);
  no(s, "home:trip:0", "ACTION");
  const full = shelter(20, "full");
  full.residents = [];
  for (let n = 1; n < 9; n++)
    full.residents.push({
      ...plain(full),
      residents: [],
      caseNo: n + 100,
      step: 13,
    });
  no(full, "trip:dog:" + ctx.tripCost(full, "dog"), "FULL");
}
// Nobody is lost when another goes first, and nobody comes twice.
{
  const s = shelter(60, "line");
  add(s, "petkennel", 60);
  s.seq = 11;
  const met = [];
  for (let i = 0; i < 24; i++) {
    s.pier.n = 3;
    if (i % 3 === 0) ctx.bring(s, ctx.whoComes(s, i % 2 ? "dog" : "cat"));
    if (i % 5 === 0) {
      const line = [s.seq].concat(s.line || []);
      while (line.length < 3) line.push(line.at(-1) + 1);
      act(s, "first:" + line[2]);
      no(s, "first:999", "ACTION");
    }
    met.push(s.seq);
    s.seq = ctx.nextInLine(s, s.seq);
  }
  assert.equal(new Set(met).size, met.length, "each one once");
  const rest = [s.seq].concat(s.line || []),
    top = Math.max(...met, ...rest);
  for (let n = 11; n < top; n++)
    assert.ok(met.includes(n) || rest.includes(n), "still in line " + n);
}
// Never more on the pier than there are places for, and nobody new while it is full.
// Cats and dogs by turns.
const guest = (s) => {
  const n = s.residents.length,
    id = 200 + n * 10 + (n % 2 ? 1 : 4);
  s.residents.push({
    animal: "x/" + id,
    caseNo: id,
    step: 10,
    needs: [80, 80, 80, 80, 80, 80],
    birth: T - 9e7,
    traits: [50, 50, 50, 50, 50],
    clues: [],
    tended: T,
    evaluated: T,
    next: T,
    until: 0,
    owner: true,
    vet: true,
    plan: true,
  });
};
const freeOf = (s) => s.places.total - s.places.used - s.places.kept;
for (const lvl of [5, 12, 20, 40]) {
  const s = shelter(lvl, "free" + lvl);
  s.residents = [];
  s.seq = 31;
  add(s, "petkennel", 5);
  const total = s.places.total;
  for (let have = 0; have < total; have++) {
    const late = T + (have + 1) * 86400;
    refresh(s, late);
    const heads = [s.seq]
      .concat(s.line || [])
      .slice(0, s.pier.n)
      .reduce((n, id) => n + (id % 10 === 2 ? 2 : 1), 0);
    if (!(s.event && ctx.eventOf(s.event.id).how === "intake"))
      assert.ok(heads <= Math.max(0, freeOf(s)), lvl + ": " + heads);
    if (freeOf(s) >= 3) assert.ok(s.pier.n >= 1, "someone comes");
    guest(s);
  }
  const month = T + 60 * 86400;
  delete s.event;
  s.eventAt = month + 9e8;
  refresh(s, month);
  assert.equal(s.pier.n, 0, "full means full");
  no(s, "trip:dog:" + ctx.tripCost(s, "dog"), "FULL", month);
  no(s, "next", "FULL|NOBODY", month);
  // Someone finds a home. The next one still takes some hours to come.
  s.residents.pop();
  refresh(s, month + 1);
  assert.equal(s.pier.n, 0);
  refresh(s, month + 1 + 4 * HOUR);
  assert.equal(s.pier.n, 1);
}
// A litter needs places of its own before it is planned, and it is never larger than what is kept for it.
{
  let most = 0;
  for (let i = 0; i < 40; i++)
    for (const free of [0, 1, 2, 3, 6]) {
      const s = shelter(20, "crib" + i);
      s.eventAt = T + 9e8;
      delete s.event;
      s.seq = 31;
      s.residents = [];
      add(s, "petkennel", 5);
      while (s.places.total - s.places.used > free) {
        guest(s);
        refresh(s, T);
      }
      const mom = { id: "stray", b: "beagle", name: "" };
      if (!free) {
        assert.throws(() => ctx.newNest(s, false, mom, mom, T + HOUR), /CRIBS/);
        continue;
      }
      ctx.newNest(s, false, mom, mom, T + HOUR);
      refresh(s, T);
      assert.equal(s.places.kept, Math.min(3, free));
      assert.ok(s.pier.n <= free - s.places.kept, "the pier gives way");
      // Three days of arrivals cannot take their places.
      refresh(s, T + HOUR);
      const born = s.nests[0].pups.length;
      assert.ok(born >= 1 && born <= Math.min(3, free));
      most = Math.max(most, born);
      act(s, "hello:1", T + HOUR);
      const out = s.nests[0].out;
      while ((refresh(s, out), s.pier.n && s.places.open && s.step === 15)) {
        act(s, "next", out);
        for (let k = 0; s.step < 9 && k < 20; k++)
          act(s, ctx.steps[s.step][0], out);
        act(s, "harbor", out);
      }
      const before = s.residents.length;
      act(s, "wean:1", out);
      assert.equal(s.residents.length, before + born, "all move in at once");
      assert.ok(!s.nests.length && s.places.used <= s.places.total);
    }
  assert.equal(most, 3);
  // A house put away afterwards: they stay with their mother, safe, until there is a place.
  const s = shelter(20, "away");
  s.eventAt = T + 9e8;
  s.seq = 31;
  s.residents = [];
  add(s, "petkennel", 1);
  const mom = { id: "stray", b: "beagle", name: "" };
  ctx.newNest(s, false, mom, mom, T);
  refresh(s, T);
  act(s, "hello:1");
  while (s.places.used < s.places.total) {
    guest(s);
    refresh(s, T);
  }
  no(s, "wean:1", "FULL", T + 9 * 86400);
  assert.ok(s.nests[0].pups.length);
}
// Whoever the van has brought keeps a place until welcomed, whatever else is planned.
{
  const s = shelter(20, "sure");
  s.eventAt = T + 9e8;
  delete s.event;
  s.seq = 31;
  s.residents = [];
  refresh(s, T);
  act(s, "trip:dog:" + ctx.tripCost(s, "dog"));
  const id = s.trip.id,
    end = s.trip.end;
  refresh(s, end);
  assert.equal(s.seq, id);
  const mom = { id: "stray", b: "beagle", name: "" };
  while (ctx.cribs(s, false)) guest(s);
  assert.throws(() => ctx.newNest(s, false, mom, mom, end), /CRIBS/);
  refresh(s, end);
  assert.ok(s.pier.n >= 1 && s.places.open && s.seq === id);
  act(s, "next", end);
  assert.equal(s.caseNo, id);
  assert.equal(s.partner, false);
}
console.log(
  "PASS room • places by level up to 40, houses, prices, random arrivals, trips, the line",
);
