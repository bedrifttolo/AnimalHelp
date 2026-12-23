// Helpers: one job each, only when asked, a few small things a day, wages, and nothing that plays the game alone.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.lifeData=lifeData;this.goodsData=goodsData;this.jobs=jobs",
  ctx,
);
const { begin, change, refresh, lifeData, goodsData, xpAt } = ctx;
const T = Date.UTC(2027, 3, 19, 8) / 1000,
  HOUR = 3600,
  W = Array.from(lifeData.workers);
const plain = (x) => JSON.parse(JSON.stringify(x));
const act = (s, a, at = T) => {
  change(s, a, at);
  refresh(s, at);
};
const no = (s, a, code, at = T) =>
  assert.throws(() => change(plain(s), a, at), new RegExp(code), a);
function shelter(lvl = 30, seed = "shift") {
  const s = begin(seed);
  change(s, "skip", T);
  s.xp = xpAt(lvl);
  s.coins = 1e5;
  s.crew = [0, 1, 2, 3, 4, 5, 6];
  s.house = 8;
  refresh(s, T);
  s.eventAt = T + 9e8;
  s.familyAt = T + 9e8;
  delete s.event;
  s.farm.barn = 40;
  for (const n of [1, 3]) {
    s.seq = n;
    s.pier.n = 1;
    act(s, "next");
    while (s.step < 9) act(s, ctx.steps[s.step][0]);
    act(s, "harbor");
  }
  return s;
}
const wage = (s, i) => ctx.wageOf(s, i);
const start = (s, i, at = T) => act(s, `shift:${i}:${wage(s, i)}`, at);
// Two volunteers, five on a wage, and nobody shares a job.
assert.equal(W.filter((w) => !w.wage && !w.price && !w.gems).length, 2);
assert.equal(W.filter((w) => w.wage).length, 5);
assert.equal(new Set(W.map((w) => w.job)).size, W.length);
assert.deepEqual(
  Object.keys(ctx.jobs).sort(),
  W.map((w) => w.job)
    .filter((j) => j !== "build")
    .sort(),
);
// Nobody works unless asked, however long the player is away.
{
  const s = shelter();
  for (const k in s.bowls) s.bowls[k].n = 0;
  s.farm.beds[0] = { g: "carrot", at: T - 900, end: T - 100 };
  refresh(s, T + 5 * 86400);
  assert.ok(s.farm.beds[0]);
  assert.ok(Object.values(s.bowls).every((b) => b.n === 0));
}
// Wages: asked for exactly, paid once, by level. No wage, no work, and no debt.
{
  const s = shelter(),
    coins = s.coins;
  no(s, "shift:2:0", "PRICE");
  no(s, "shift:0:0", "ACTION");
  no(s, "shift:9:0", "ACTION");
  no({ ...plain(s), crew: [0] }, "shift:2:" + wage(s, 2), "ACTION");
  no({ ...plain(s), coins: 5 }, "shift:2:" + wage(s, 2), "FUNDS");
  start(s, 2);
  assert.equal(s.coins, coins - wage(s, 2));
  no(s, "shift:2:" + wage(s, 2), "SHIFT", T + HOUR);
  no(s, "shift:2:" + wage(s, 2), "SHIFT", T + 5 * HOUR);
  start(s, 1);
  assert.equal(s.coins, coins - wage(s, 2), "volunteers cost nothing");
  assert.ok(wage(shelter(60), 2) > wage(s, 2));
  // Nothing to pick all day: the wage comes back, once.
  refresh(s, T + 5 * HOUR);
  assert.ok(s.shifts[2].back);
  assert.equal(s.coins, coins);
  refresh(s, T + 6 * HOUR);
  assert.equal(s.coins, coins);
  start(s, 2, T + 86400);
}
// The garden: six at most, picked and never planted, and nothing for experience, tasks or luck.
{
  const s = shelter(60);
  s.farm.beds = Array.from({ length: 10 }, () => ({
    g: "carrot",
    at: T - 900,
    end: T - 1,
  }));
  s.farm.store = {};
  const xp = s.xp,
    stats = plain(s.farm.stats);
  start(s, 2);
  assert.equal(s.shifts[2].did, 1, "starts at once");
  refresh(s, T + 2 * HOUR);
  assert.ok(s.shifts[2].did < 6, "takes time");
  refresh(s, T + 86400);
  assert.equal(s.shifts[2].did, 6);
  assert.equal(s.farm.beds.filter(Boolean).length, 4);
  assert.equal(s.farm.store.carrot, 12);
  assert.equal(s.xp, xp);
  assert.deepEqual(plain(s.farm.stats), stats);
  // A full storage is never filled further.
  const full = shelter(60);
  full.farm.beds[0] = { g: "carrot", at: T - 900, end: T - 1 };
  full.farm.store = { carrot: ctx.barnRoom(full) };
  start(full, 2);
  assert.ok(full.farm.beds[0]);
}
// Water, food, hens, brush and families: each does its own thing and leaves the rest.
{
  const s = shelter(40);
  for (const k in s.bowls) s.bowls[k].n = 0;
  s.farm.store = { dryfood: 5 };
  start(s, 1);
  assert.ok(
    Object.values(s.bowls).some((b) => b.k === "water" && b.n > 0) &&
      Object.values(s.bowls).every((b) => b.k !== "food" || !b.n),
  );
  start(s, 3);
  assert.ok(Object.values(s.bowls).some((b) => b.k === "food" && b.n > 0));
  assert.ok(!s.farm.store.dryfood, "from the player's own storage");
  s.farm.posts.hens = { next: T - 5, star: 1 };
  start(s, 5);
  assert.equal(s.farm.store[goodsData.posts.hens.gives] > 0, true);
  assert.ok(s.farm.posts.hens.next > T);
  for (const c of s.residents) c.life.coat = 30;
  start(s, 4);
  assert.equal(s.residents.filter((c) => c.life.coat > 50).length, 1);
  assert.ok(s.residents.every((c) => c.life.coat <= 75));
  s.familyAt = T + 3 * HOUR;
  start(s, 6);
  assert.equal(s.familyAt, T + 2.5 * HOUR);
  assert.ok(!s.family, "nobody is given away");
}
// A month away with everyone asked in on the first day: one shift each, no more. The game is not played for anyone.
{
  const s = shelter(60);
  s.farm.posts.hens = { next: T, star: 1 };
  for (let i = 1; i < 7; i++) start(s, i);
  const homes = s.album.length,
    here = s.residents.length;
  refresh(s, T + 30 * 86400);
  for (let i = 1; i < 7; i++) {
    assert.ok(s.shifts[i].over && s.shifts[i].did <= W[i].most);
    assert.ok(W[i].most <= 6);
  }
  assert.equal(s.album.length, homes);
  assert.equal(s.residents.length, here);
  assert.ok(!s.farm.posts.pot.q.length);
}
// Looking often or seldom gives the same day.
{
  const make = () => {
    const s = shelter(40, "same");
    s.farm.posts.hens = { next: T, star: 1 };
    for (const k in s.bowls) s.bowls[k].n = 1;
    start(s, 1);
    start(s, 5);
    return s;
  };
  const a = make(),
    b = make();
  for (let t = T; t <= T + 5 * HOUR; t += 300) refresh(a, t);
  refresh(b, T + 5 * HOUR);
  assert.deepEqual(plain(a.farm.store), plain(b.farm.store));
  assert.equal(a.shifts[5].did, b.shifts[5].did);
}
console.log(
  "PASS shifts • one job each, two volunteers, wages, once a day, no experience, nothing without the player",
);
