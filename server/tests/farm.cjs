// The daily work: every rule for beds, workshops, parcels, ferry, visitors, wishes, goals and badges.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.groundData=groundData;this.goodsData=goodsData;this.levels=levels",
  ctx,
);
const { begin, change, refresh, goodsData, levels, groundError, rush, stored } =
  ctx;
const goods = goodsData.goods,
  posts = goodsData.posts,
  plain = (v) => JSON.parse(JSON.stringify(v));
let T = 1766000000;
function player(level = 1, coins) {
  const s = begin("dog");
  change(s, "skip", T);
  s.xp = Math.max(s.xp, levels[level - 1].xp);
  if (coins) s.coins = coins;
  refresh(s, T);
  return s;
}
const act = (s, a, at = T) => {
  change(s, a, at);
  refresh(s, at);
};
const no = (s, a, code, at = T) => {
  const before = JSON.stringify(s);
  // The server works on a copy and throws it away when an action is refused.
  assert.throws(() => change(plain(s), a, at), new RegExp(code), a);
  assert.equal(JSON.stringify(s), before);
};
// The watering can: a tenth off, once for each crop, and nothing for empty or ripe beds.
{
  const s = player(3, 200);
  s.farm.beds = s.farm.beds.map(() => 0);
  act(s, "sow:carrot:0,1");
  const end = s.farm.beds[0].end,
    time = goods.carrot.time;
  act(s, "sprinkle:x:0,2");
  assert.equal(s.farm.beds[0].end, end - Math.round(time * 0.1));
  assert.equal(s.farm.beds[1].end, end);
  no(s, "sprinkle:x:0,2", "WAIT");
  no(s, "sprinkle:x:1", "WAIT", T + time);
  act(s, "reap:x:0", T + time);
  act(s, "sow:carrot:0", T + time);
  act(s, "sprinkle:x:0", T + time);
  assert.equal(s.farm.beds[0].w, 1);
}
// Same state and clock, same result, however often it is looked at.
{
  const a = player(12),
    b = plain(a);
  for (let i = 0; i < 5; i++) refresh(b, T + 40000);
  refresh(a, T + 40000);
  assert.deepEqual(plain(a), plain(b));
}
// Beds: sow, wait, harvest two of each, never twice.
{
  const s = player();
  no(s, "reap:x:0", "WAIT");
  no(s, "sow:oats:9", "BUSY");
  no(player(1), "sow:pumpkin:0", "LOCKED");
  no(s, "sow:kibble:0", "ACTION");
  no(s, "sow:__proto__:0", "ACTION");
  const coins = s.coins;
  act(s, "sow:carrot:0,1,1,2");
  assert.equal(s.coins, coins - 3 * goods.carrot.cost);
  no(s, "sow:carrot:0", "BUSY");
  no(s, "reap:x:0,1,2", "WAIT", T + 119);
  const xp = s.xp;
  act(s, "reap:x:0,1,2", T + 120);
  assert.equal(s.farm.store.carrot, 6 + 6);
  assert(s.xp > xp);
  no(s, "reap:x:0", "WAIT", T + 120);
  assert.equal(s.farm.stats["reap:carrot"], 6);
}
// Selling: what is left over goes for less than half its worth, never more than there is.
{
  const s = player();
  s.farm.store = { carrot: 7, plank: 2 };
  const coins = s.coins,
    xp = s.xp;
  act(s, "sell:carrot:5");
  assert.equal(s.coins, coins + 8);
  assert.equal(s.xp, xp);
  assert.equal(s.farm.store.carrot, 2);
  no(s, "sell:carrot:3", "GOODS");
  for (const a of [
    "sell:plank:1",
    "sell:carrot:0",
    "sell:carrot:-4",
    "sell:carrot:1.5",
    "sell:carrot:x",
    "sell:toString:1",
  ])
    no(s, a, "ACTION");
  // Never better than the cheapest parcel or visitor.
  for (const k in goods)
    if (goods[k].kind !== "special")
      assert(ctx.fairPrice(goods[k].value, 10) <= goods[k].value * 5);
}
// Settling in: a new friend rests before the first game, and a wish makes the wait a fifth shorter.
{
  const s = player(12);
  s.seq = 8;
  for (const a of [
    "next",
    "sit",
    "blanket",
    "id",
    "exam",
    "vet",
    "dry",
    "meal",
    "nest",
    "corner",
  ])
    act(s, a);
  assert.equal(s.until, T + 4200);
  no(s, "ready", "WAIT", T + 4199);
  no(plain(s), "rush:rest:10:0", "ACTION");
  act(s, "harbor");
  const c = s.residents.find((c) => c.caseNo === 8);
  c.wish = { k: "cuddle", g: "", at: T };
  act(s, "care:8");
  assert.equal(c.until, T + 3360);
  act(s, "open:8", T + 3360);
  act(s, "ready", T + 3360);
  assert.equal(s.step, 10);
  assert.deepEqual(
    [0, 1, 2, 5, 8].map((n) => ctx.rest({ ...s, caseNo: n })),
    [15, 0, 600, 2400, 4200],
  );
  // From the ninth on it takes days, never more than four weeks, and never the same for all.
  const days = [9, 10, 25, 900].map(
    (n) => ctx.rest({ ...s, caseNo: n }) / 86400,
  );
  assert(days.every((d) => d > 0.2 && d <= 28) && new Set(days).size === 4);
  // Over a long stay a wish saves half an hour.
  assert.equal(ctx.sooner(9 * 86400), 1800);
}
// Workshop: goods are used once, queue in turn, finish in turn, slots cost diamonds.
{
  const s = player(2);
  s.farm.store = { carrot: 10, oats: 10 };
  act(s, "make:mash");
  act(s, "make:kibble");
  assert.equal(s.farm.store.carrot, 7);
  no(s, "make:mash", "QUEUE");
  no(s, "make:cake", "LOCKED");
  no(s, "take:pot", "WAIT", T + 119);
  act(s, "take:pot", T + 120);
  assert.equal(s.farm.store.mash, 1);
  assert.equal(s.farm.posts.pot.q[0].end, T + 420);
  no(s, "slot:pot:5", "PRICE");
  act(s, "slot:pot:6", T + 120);
  assert.equal(s.farm.posts.pot.slots, 3);
  // Hurry: the real price now, never more than confirmed.
  const gems = s.gems;
  no(s, "rush:work:pot:1", "PRICE", T + 130);
  act(s, "rush:work:pot:99", T + 130);
  assert.equal(gems - s.gems, rush(290));
  act(s, "take:pot", T + 130);
  assert.equal(s.farm.store.kibble, 1);
}
// Storage: harvest stops at the limit, nothing disappears, planks and nails make it bigger.
{
  const s = player(3);
  s.farm.store = { carrot: 59, plank: 5 };
  act(s, "sow:carrot:0,1");
  no(s, "reap:x:0,1", "STORAGE", T + 200);
  assert.equal(stored(s), 59);
  no(s, "barn:1", "PRICE");
  const gems = s.gems;
  act(s, "barn:4");
  assert.equal(gems - s.gems, 4);
  assert.equal(s.farm.store.plank, 4);
  assert.equal(s.farm.room, 80);
  act(s, "reap:x:0,1", T + 200);
  assert.equal(s.farm.beds[0], 0);
}
// New beds and stations: price, level, place.
{
  const s = player(3, 5000);
  no(s, "newbed:1", "PRICE");
  no(s, "newbed:15:0:-2", "OVERLAP");
  no(s, "newbed:15:20:0", "LAND");
  act(s, "newbed:15");
  act(s, "newbed:39");
  assert.equal(groundError(s.ground, 3), "");
  no(s, "newbed:87", "LOCKED|PRICE");
  no(s, "station:loom:900", "LOCKED");
  no(s, "station:oven:1", "PRICE");
  act(s, "station:oven:120:-18:6");
  assert.deepEqual(plain(s.ground.spots.w_oven), [-18, 6, 0]);
  no(s, "station:oven:120", "ACTION");
  s.farm.store = { oats: 4, carrot: 4 };
  no(s, "make:biscuit", "LOCKED");
  act(s, "make:biscuit", T + 120);
  act(s, "station:net:60");
  act(s, "take:net");
  assert.equal(s.farm.store.fish, 3);
  no(s, "take:net", "WAIT", T + 1199);
  assert.equal(groundError(s.ground, 3), "");
}
// Parcels: exact pay, new one after a while, passing costs only time.
{
  const s = player(6);
  assert.equal(s.farm.tickets.length, 5);
  const t = plain(s.farm.tickets[0]);
  s.farm.store = {};
  no(s, "parcel:0", "GOODS");
  for (const [g, n] of t.want) s.farm.store[g] = n;
  const coins = s.coins;
  act(s, "parcel:0");
  assert.equal(s.coins, coins + t.coins);
  no(s, "parcel:0", "WAIT");
  assert(!s.farm.tickets[0].want);
  refresh(s, T + 90);
  assert(s.farm.tickets[0].want);
  act(s, "pass:1");
  refresh(s, T + 899);
  assert(!s.farm.tickets[1].want);
  act(s, "rush:parcel:1:9", T + 100);
  assert(s.farm.tickets[1].want);
}
// Everything that is asked for can be made with what the player has, at every level.
for (let level = 2; level <= 50; level++) {
  const s = player(level, 1e6);
  for (const k in posts)
    if (posts[k].level <= level && !s.farm.posts[k])
      act(s, "station:" + k + ":" + posts[k].cost);
  assert.equal(groundError(s.ground, level), "", "level " + level);
  for (let round = 0; round < 6; round++) {
    const asked = [];
    for (const t of s.farm.tickets) if (t.want) asked.push(...t.want);
    for (const g of s.farm.guests) asked.push(g.want);
    for (const c of (s.farm.ferry || {}).crates || []) asked.push([c.g, c.n]);
    assert(asked.length);
    for (const [g, n] of asked) {
      assert(goods[g].level <= level && n > 0 && n <= 10, g);
      if (goods[g].from) assert(s.farm.posts[goods[g].from], g);
    }
    for (let i = 0; i < s.farm.tickets.length; i++)
      if (s.farm.tickets[i].want) act(s, "pass:" + i, T + round * 1000);
    refresh(s, T + (round + 1) * 1000);
  }
}
// Ferry: ten hours, whole load gives a diamond, half a load keeps what it earned.
{
  const s = player(9);
  const b = s.farm.ferry;
  assert.equal(b.leave, T + 36000);
  for (const c of b.crates) s.farm.store[c.g] = (s.farm.store[c.g] || 0) + c.n;
  const gems = s.gems,
    n = b.crates.length;
  for (let i = 0; i < n; i++) act(s, "crate:" + i);
  no(s, "crate:0", "ACTION");
  act(s, "sail");
  assert.equal(s.gems, gems + 1);
  assert.equal(s.farm.stats.ferry, 1);
  assert(!s.farm.ferry.crates);
  refresh(s, T + 7200);
  assert(s.farm.ferry.crates);
  refresh(s, T + 7200 + 36001);
  assert.equal(s.farm.stats.ferry, 1);
}
// A partial crossing cannot consume the next bonus or count towards it.
{
  const s = player(9);
  let at = T;
  for (const full of [true, false, true, true, true]) {
    const before = s.gems,
      loads = s.farm.stats.ferry || 0;
    const crates = s.farm.ferry.crates;
    if (full)
      for (let i = 0; i < crates.length; i++) {
        const c = crates[i];
        s.farm.store[c.g] = (s.farm.store[c.g] || 0) + c.n;
        act(s, "crate:" + i, at);
      }
    act(s, "sail", at);
    assert.equal(s.gems - before, full && (loads === 0 || loads === 3) ? 1 : 0);
    assert.equal(s.farm.stats.ferry, loads + Number(full));
    at += 7200;
    refresh(s, at);
  }
}
// Visitors: at most three, pay once, and a no is fine.
{
  const s = player(4);
  refresh(s, T + 86400);
  assert.equal(s.farm.guests.length, 3);
  const g = s.farm.guests[0];
  s.farm.store = { [g.want[0]]: g.want[1] };
  const coins = s.coins;
  act(s, "guest:" + g.no, T + 86400);
  assert.equal(s.coins, coins + g.coins);
  no(s, "guest:" + g.no, "ACTION", T + 86400);
  act(s, "sorry:" + s.farm.guests[0].no, T + 86400);
  assert.equal(s.farm.guests.length, 1);
}
// Wishes: free or with goods, one at a time, needs only go up, partner guests ask for nothing.
{
  const s = player(8);
  s.coins = 5000;
  for (const k of ["net", "oven", "toys"])
    act(s, "station:" + k + ":" + posts[k].cost);
  for (const a of ["next", "sit", "blanket", "harbor", "next", "sit", "harbor"])
    act(s, a);
  const c = s.residents[0];
  assert(c.wish);
  const seen = {};
  let at = T;
  for (let i = 0; i < 60; i++) {
    const w = c.wish,
      needs = plain(c.needs);
    seen[w.k] = true;
    if (w.g) {
      s.farm.store = {};
      if (i % 7 === 0) no(s, "care:" + c.caseNo, "GOODS", at + 6000);
      s.farm.store[w.g] = 1;
    }
    at += 6000;
    act(s, "care:" + c.caseNo, at);
    no(s, "care:" + c.caseNo, "WAIT", at);
    assert(c.needs[3] >= Math.min(needs[3], 55));
  }
  assert(Object.keys(seen).length >= 5, Object.keys(seen).join());
  assert.equal(s.farm.stats.care, 60);
}
// The first goals can be done in order by a new player, with no waiting beyond the timers.
{
  const s = player();
  let at = T;
  const go = (a) => act(s, a, at),
    goal = () => goodsData.goals[s.farm.goal.i].stat;
  no(s, "goal:0", "TASK");
  go("sow:carrot:0,1,2,3");
  at += 120;
  go("reap:x:0,1,2,3");
  go("goal:0");
  assert.equal(goal(), "make:mash");
  go("make:mash");
  at += 120;
  go("take:pot");
  go("goal:1");
  assert.equal(goal(), "ticket");
  let sent = false;
  for (let i = 0; i < 30 && !sent; i++) {
    s.farm.tickets.forEach((t, n) => {
      if (sent || !t.want) return;
      if (t.want.every(([g, k]) => (s.farm.store[g] || 0) >= k)) {
        go("parcel:" + n);
        sent = true;
      }
    });
    if (sent) break;
    const free = s.farm.beds.map((b, k) => (b ? -1 : k)).filter((k) => k >= 0);
    if (free.length) go("sow:carrot:" + free.join());
    at += 300;
    go("reap:x:0,1,2,3");
    if ((s.farm.store.carrot || 0) > 5) go("make:mash");
    at += 130;
    try {
      go("take:pot");
    } catch (e) {}
  }
  assert(sent);
  go("goal:2");
  assert(s.gems > 15);
}
// Badges: three steps, each paid once.
{
  const s = player(5);
  const i = goodsData.badges.findIndex((b) => b.stat === "care");
  no(s, "badge:" + i, "TASK");
  s.farm.stats.care = 450;
  act(s, "badge:" + i);
  act(s, "badge:" + i);
  no(s, "badge:" + i, "TASK");
}
// Old saves get the new stations on free ground, also with a crowded yard.
{
  const s = player(30);
  delete s.farm;
  for (const k in s.ground.spots) if (/^[fw]/.test(k)) delete s.ground.spots[k];
  for (let x = -33; x < -14; x++)
    if (x !== -25 && x !== -24) s.ground.decor.push(["bush", x, 4, 0]);
  s.items.bush = 60;
  refresh(s, T);
  assert.equal(groundError(s.ground, 30), "");
  assert(s.ground.spots.w_orders && s.ground.spots.f3);
}
console.log(
  "PASS daily work • beds, workshops, storage, parcels, ferry, visitors, wishes, goals, badges, 50 levels",
);
