// Second and third stations, stars, builders, faster work, paint and style, and what everything costs.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.lifeData=lifeData;this.goodsData=goodsData;this.levels=levels;this.stageOf=stageOf",
  ctx,
);
const { begin, change, refresh, lifeData, goodsData, levels, xpAt, stageOf } =
  ctx;
const P = goodsData.posts,
  T = Date.UTC(2027, 3, 19, 10) / 1000;
const act = (s, a, at = T) => {
  change(s, a, at);
  refresh(s, at);
};
const no = (s, a, code, at = T) =>
  assert.throws(
    () => change(JSON.parse(JSON.stringify(s)), a, at),
    new RegExp(code),
    a,
  );
function shelter(lvl, coins = 1e7) {
  const s = begin("estate");
  change(s, "skip", T);
  s.xp = xpAt(lvl);
  s.coins = coins;
  s.gems = 500;
  s.house = Math.max(1, lifeData.house.filter((h) => h.level <= lvl).length);
  refresh(s, T);
  s.farm.barn = 40;
  for (const k in goodsData.goods)
    s.farm.store[k] = goodsData.goods[k].kind === "crop" ? 9 : 3;
  return s;
}
// One at level 1, two at level 18, three at level 39, each with its own price.
{
  assert.deepEqual(
    ["pot", "pot2", "pot3"].map((k) => P[k].level),
    [1, 18, 39],
  );
  const early = shelter(17),
    s = shelter(39);
  no(early, "station:pot2:" + P.pot2.cost, "LOCKED");
  no(s, "station:pot2:0", "PRICE");
  act(s, "station:pot2:" + P.pot2.cost);
  no(s, "station:pot2:" + P.pot2.cost, "ACTION");
  no(s, "make:mash:pot2", "LOCKED");
  assert.ok(s.ground.spots.w_pot2);
  const open = T + P.pot2.time;
  refresh(s, open);
  act(s, "make:mash:pot2", open);
  assert.equal(s.farm.posts.pot2.q.length, 1);
  assert.equal(s.farm.posts.pot.q.length, 0);
  no(s, "make:mash:oven", "LOCKED", open);
  no(s, "make:mash:nowhere", "LOCKED", open);
  act(s, "make:mash", open);
  assert.equal(s.farm.posts.pot.q.length, 1, "the old way still works");
}
// Stars: a price, a level, a builder and time; then faster and with more room.
{
  const s = shelter(60),
    [need, cost, time] = P.pot.stars[0];
  no(shelter(need - 1), "star:pot:" + cost, "LOCKED");
  no(s, "star:pot:1", "PRICE");
  const coins = s.coins,
    xp = s.xp;
  act(s, "star:pot:" + cost);
  assert.equal(coins - s.coins, cost);
  no(s, "star:pot:" + cost, "ACTION");
  // One builder: nothing else can be built meanwhile, and the kitchen goes on working.
  no(s, "build:2", "CREW");
  act(s, "make:kibble");
  let j = s.farm.posts.pot.q[0];
  assert.equal(j.end - j.at, goodsData.goods.kibble.time);
  refresh(s, T + time - 1);
  assert.equal(s.farm.posts.pot.star, undefined);
  refresh(s, T + time);
  assert.equal(s.farm.posts.pot.star, 2);
  assert.equal(s.xp - xp, 60);
  refresh(s, T + time);
  assert.equal(s.xp - xp, 60, "paid once");
  s.farm.store.carrot = s.farm.store.oats = 9;
  act(s, "make:kibble", T + time);
  j = s.farm.posts.pot.q[1] || s.farm.posts.pot.q[0];
  assert.equal(j.end - j.at, Math.round(goodsData.goods.kibble.time * 0.95));
  // A finer building helps: every stage after the first is one per cent.
  s.built[11] = 4;
  act(s, "make:kibble", T + time + 5);
  j = s.farm.posts.pot.q[s.farm.posts.pot.q.length - 1];
  assert.equal(
    j.end - j.at,
    Math.round(goodsData.goods.kibble.time * 0.95 * 0.97),
  );
  // Diamonds finish it, and the price is what the game shows.
  const [, c3, t3] = P.pot.stars[1];
  act(s, "star:pot:" + c3, T + time);
  const gems = s.gems,
    price = Math.ceil(2 * Math.sqrt((t3 - 60) / 60));
  no(s, "rush:star:pot:" + (price - 1), "PRICE", T + time);
  act(s, "rush:star:pot:" + price, T + time);
  assert.equal(gems - s.gems, price);
  assert.equal(s.farm.posts.pot.star, 3);
  // Three stars hold one more in line.
  s.farm.posts.pot.q = [];
  s.farm.store.carrot = 50;
  for (let i = 0; i < 3; i++) act(s, "make:mash", T + time);
  no(s, "make:mash", "QUEUE", T + time);
  s.farm.posts.pot.star = 5;
  no(s, "star:pot:0", "ACTION", T + time);
}
// A source gives more and comes round sooner.
{
  const s = shelter(60);
  act(s, "station:net:" + P.net.cost);
  s.farm.posts.net.star = 5;
  const had = s.farm.store.fish;
  act(s, "take:net");
  assert.equal(s.farm.store.fish - had, P.net.amount + 2);
  assert.equal(s.farm.posts.net.next, T + Math.round(P.net.every * 0.8));
}
// Paint: only for what stands there, finer colours need finer houses, and it is paid once.
{
  const s = shelter(30);
  s.built[2] = 1;
  const cost = goodsData.style.price[0] + goodsData.style.price[1] * 30,
    coins = s.coins;
  no(s, "style:9:1:1:1", "ACTION");
  no(s, "style:2:0:0:0", "ACTION");
  no(s, "style:2:12:1:1", "ACTION");
  no(s, "style:2:1.5:1:1", "ACTION");
  no(s, "style:2:7:1:0", "LOCKED");
  no(s, "style:__proto__:1:1:1", "ACTION");
  act(s, "style:2:3:4:2");
  assert.equal(coins - s.coins, cost);
  assert.equal(JSON.stringify(s.looks), '{"2":[3,4,2]}');
  no(s, "style:2:3:4:2", "ACTION");
  s.built[2] = 5;
  act(s, "style:2:11:11:0");
  act(s, "style:2:0:0:0");
  assert.equal(Object.keys(s.looks).length, 0);
  act(s, "style:w_barn:1:1:0");
  act(s, "style:w_pot:1:1:0");
  assert.equal(stageOf(s, "w_none"), 0);
  no({ ...s, coins: 0 }, "style:2:1:1:1", "FUNDS");
}
// What it all costs. A steady player with three visits a day earns less than 9,500 coins a day at the top.
{
  const income = (l) => Math.min(10200, 1200 + 130 * l),
    tiers = [1, 1.6, 2.5, 7, 16, 34];
  let all = 0;
  for (const k in P) {
    const p = P[k];
    all += p.cost;
    if (p.of) {
      const days = p.cost / income(p.level);
      assert.ok(days >= 1.2 && days < 40, k + " " + days);
      assert.ok(p.level > P[p.of].level && p.cost > P[p.of].cost, k);
    }
    let last = 0;
    for (const [l, cost, time] of p.stars) {
      all += cost;
      assert.ok(cost > last && time > 0 && l > p.level && l <= 118, k);
      assert.ok(cost / income(l) < 10, k + " takes too long");
      last = cost;
    }
  }
  for (const h of lifeData.house) all += h.cost;
  for (const l of levels) for (const t of tiers) all += l.cost * t;
  assert.ok(all / 10200 > 3 * 365, "years for a steady player");
  assert.ok(all / 23900 > 365, "more than a year for eight visits a day");
  console.log(
    `everything costs ${Math.round(all / 1e6)} million coins: ${Math.round(all / 10200 / 36.5) / 10} years with three visits a day, ${Math.round(all / 23900 / 36.5) / 10} with eight`,
  );
}
// Our own numbers have to make sense beside each other.
{
  const { inGems, price } = ctx,
    day = price(86400);
  // A day of income and a day of waiting are worth about the same in diamonds.
  for (const [coins, least] of [
    [2505, 0.35],
    [6728, 0.6],
    [10223, 0.8],
  ])
    assert.ok(inGems(coins) > day * least && inGems(coins) <= day * 1.2);
  // What lasts for good costs more than hurrying a few minutes, less than hurrying a day.
  assert.ok(6 >= price(600) && 24 < day);
  // With the same time in the workshop, late recipes add more than early ones.
  const added = Object.values(goodsData.goods)
    .filter((g) => g.kind === "made")
    .map((g) => [
      g.time,
      g.level,
      g.value -
        Object.keys(g.needs).reduce(
          (n, k) => n + goodsData.goods[k].value * g.needs[k],
          0,
        ),
    ]);
  const mean = (l) => l.reduce((a, g) => a + g[2], 0) / l.length;
  for (const time of [3600, 5400, 7200, 14400]) {
    const same = added.filter((g) => g[0] === time).sort((a, b) => a[1] - b[1]),
      half = Math.floor(same.length / 2);
    assert.ok(
      mean(same.slice(-half)) > mean(same.slice(0, half)),
      "late " + time,
    );
  }
  assert.ok(added.every((g) => g[2] > 0));
  // Every level takes longer than the one before.
  for (let l = 2; l < 120; l++)
    assert.ok(xpAt(l + 1) - xpAt(l) > xpAt(l) - xpAt(l - 1));
}
console.log(
  "PASS estate • three of a kind, stars, builders, faster work, paint, prices",
);
