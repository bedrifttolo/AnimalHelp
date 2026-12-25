// The good heart: what a home says about the player, gifts by hand, thanks over time, and what cannot be cheated.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8") + "\nthis.lifeData=lifeData;this.groundData=groundData", ctx);
const { begin, change, refresh, heartsFor, heartAt, heartLevel, heartGifts, thankers, hearts, homeHeart, level, stock, boardScores, boardFace, credit } = ctx;
const T = 1766000000,
  D = 86400,
  plain = (v) => JSON.parse(JSON.stringify(v));
function fresh(seed = "dog") {
  const s = begin(seed);
  change(s, "skip", T);
  refresh(s, T);
  s.eventAt = s.familyAt = T + 9e8;
  return s;
}
const home = (fit, rate = 1) => ({ fit, rate, p: { n: 1, f: 1, m: 1, w: 0, h: 0, c: 0, d: 0, q: 0 } }),
  of = (o, ...others) => heartsFor(o, [o, ...others]);
// ---- Levels
for (let l = 2; l <= 30; l++) {
  assert(heartAt(l) > heartAt(l - 1));
  assert.equal(heartLevel(heartAt(l)), l);
  assert.equal(heartLevel(heartAt(l) - 1), l - 1);
}
assert.equal(heartLevel(1e9), 30);
for (const k of Object.values(heartGifts)) assert(ctx.groundData.catalog[k], k);
// ---- What counts is the match. Money only counts when it pulled the other way.
assert(of(home(95)) > of(home(82)) && of(home(82)) > of(home(72)) && of(home(72)) > of(home(60)) && of(home(60)) > 0);
assert(of(home(50)) < 0 && of(home(30)) < of(home(50)));
assert(of(home(85, 1), home(50, 2)) > of(home(85)), "turned down the money");
assert(of(home(50, 2), home(85, 1)) < of(home(50)), "took the money");
assert.equal(of(home(85, 2), home(60, 1)), of(home(85)), "the best home may well be the rich one, and that costs nothing");
assert(of(home(80, 1), home(84, 1.3)) === of(home(80)), "two that are nearly as good are both right");
// ---- A home that fits: hearts, thanks by hand, and it ends
{
  const s = fresh(),
    c = { caseNo: 7, age: { stage: 1 } };
  assert.equal(s.heart.level, 1);
  homeHeart(s, home(90), [home(90)], [c], 500, T);
  refresh(s, T);
  assert.equal(s.heart.from.length, 1);
  assert(s.heart.n >= 12 && s.heart.day > 15 && s.heart.day < 40, "a day " + s.heart.day);
  assert.throws(() => change(plain(s), "thanks:", T), /EMPTY/);
  refresh(s, T + D);
  const one = Math.floor(s.heart.jar + 1e-6);
  assert.equal(one, s.heart.day, "one day in the jar");
  refresh(s, T + 10 * D);
  assert(Math.abs(s.heart.jar - 3 * s.heart.day) < 1, "three days is all it holds");
  const coins = s.coins;
  change(s, "thanks:", T + 10 * D);
  assert.equal(s.coins - coins, 3 * s.heart.day);
  assert.throws(() => change(s, "thanks:", T + 10 * D), /EMPTY/);
  // Looking in often gives the same as looking in once.
  const a = plain(s),
    b = plain(s);
  for (let i = 1; i <= 48; i++) refresh(a, T + 10 * D + i * 1800);
  refresh(b, T + 11 * D);
  assert(Math.abs(a.heart.jar - b.heart.jar) < 0.01);
  refresh(s, T + 29 * D);
  assert.equal(s.heart.from.length, 0, "after four weeks they have done their part");
  assert(s.heart.jar > 0, "what had come in is still there");
}
// ---- Never more at once than the heart has room for
{
  const s = fresh(),
    before = s.heart.homes;
  for (let i = 0; i < 40; i++) homeHeart(s, home(88), [home(88)], [{ caseNo: i + 1, age: { stage: 1 } }], 400 + i, T + i * 3600);
  refresh(s, T + 40 * 3600);
  assert.equal(s.heart.from.length, thankers(s.heart.level));
  assert.equal(s.heart.homes, before + 40);
  // Gifts one at a time, once each, also after falling back.
  let gifts = 0;
  while (s.heart.paid < s.heart.top) {
    const want = s.heart.gift[1],
      coins = s.coins;
    change(s, "heartgift:", T + 41 * 3600);
    assert.equal(s.coins - coins, want);
    refresh(s, T + 41 * 3600);
    gifts++;
  }
  assert(gifts > 5 && s.items.heartbed >= 1 && s.items.lovebench >= 1);
  hearts(s, -300, "poor", T);
  hearts(s, 300, "right", T);
  assert.throws(() => change(s, "heartgift:", T + 41 * 3600), /EMPTY/);
  hearts(s, -99999, "poor", T);
  assert.equal(s.heart.n, 0, "never below nothing");
}
// ---- A wrong home sends nothing, and several friends at once count for more
{
  const s = fresh();
  hearts(s, 50, "right", T);
  homeHeart(s, home(44, 2), [home(44, 2), home(86)], [{ caseNo: 9, age: { stage: 1 } }], 500, T);
  assert(s.heart.n < 50 && !s.heart.from.length && s.heart.good === 0);
  const t = fresh(),
    was = t.heart.n;
  homeHeart(t, home(90), [home(90)], [{ caseNo: 9, age: { stage: 3 }, again: 1 }], 500, T);
  assert.equal(t.heart.n - was, 12 + 6 + 4, "a second chance for somebody old");
  assert(heartsFor(home(90), [], 2) === 18);
}
// ---- A meal a day, from the storehouse
{
  const s = fresh();
  s.farm.store = {};
  assert.throws(() => change(plain(s), "share:dryfood", T), /GOODS/);
  stock(s, "dryfood", 9);
  assert.throws(() => change(plain(s), "share:carrotte", T), /ITEM/);
  assert.throws(() => change(plain(s), "share:constructor", T), /ITEM/);
  const n = s.heart.n;
  change(s, "share:dryfood", T);
  assert.equal(s.heart.n, n + 2);
  assert.equal(s.farm.store.dryfood, 9 - 3);
  assert.throws(() => change(s, "share:dryfood", T + 60), /OWNED/);
  change(s, "share:dryfood", T + D);
}
// ---- The whole way: two offers on a visit, the words on the card are what happens
{
  let good = 0,
    bad = 0;
  for (let i = 0; i < 90; i++) {
    const s = fresh("visit" + i);
    s.xp = 9000;
    change(s, "next", T + 5);
    while (s.step < 9) change(s, ctx.steps[s.step][0], T + 10);
    change(s, "harbor", T + 11);
    s.residents[0].until = T;
    s.familyAt = T + 20;
    refresh(s, T + 20);
    if (!s.family) continue;
    const c = s.residents[0];
    for (const k of ["food", "water", "coat", "temp"]) c.life[k] = 100;
    c.life.hair = c.life.nails = 10;
    c.life.vaxAt = T + 9e6;
    refresh(s, T + 21);
    hearts(s, 100, "right", T);
    refresh(s, T + 21);
    const f = s.family,
      which = i % f.offers.length,
      o = plain(f.offers[which]),
      n = s.heart.n,
      old = c.age.stage === 3 && o.fit >= 75 ? 4 : 0,
      coins = s.coins;
    change(s, `adopt:${f.no}:${which}`, T + 22);
    assert.equal(s.coins - coins, o.coins);
    assert.equal(s.heart.n - n, o.hearts + old);
    assert.equal(s.heart.from.length, o.thanks ? 1 : 0);
    if (o.thanks) assert(Math.abs(s.heart.from[0].c - o.thanks) <= 1, "sends what the card said");
    o.hearts > 0 ? good++ : bad++;
  }
  assert(good > 20 && bad > 5, [good, bad].join());
}
// ---- An older shelter: its good homes count, but there is still far to go
{
  const s = fresh();
  s.xp = 9000;
  for (let i = 1; i <= 120; i++) s.album.push({ index: i, kind: "home", match: 40 + (i % 56), fam: home(80).p, money: 400, at: T - D });
  delete s.heart;
  refresh(s, T);
  assert(s.heart.level >= 4 && s.heart.level <= 8 && s.heart.homes >= 120 && s.heart.from.length <= 5);
  const n = s.heart.n;
  refresh(s, T + 60);
  assert.equal(s.heart.n, n, "only once");
}
// ---- The lists: what is earned, and nothing about who until the player says yes
{
  const s = fresh();
  const was = boardScores(s).money;
  credit(s, "sell:x", 100, T);
  credit(s, "refund:x", 500, T);
  credit(s, "wageback:x", 500, T);
  credit(s, "item:x", -50, T);
  credit(s, "grocer:x", -30, T);
  assert.equal(boardScores(s).money, was + 70);
  s.user = "Kari";
  s.nation = "f_no";
  s.me = { top: "x" };
  assert.deepEqual(plain(boardFace(s)), { l: level(s.xp) });
  s.shown = 0;
  assert.deepEqual(plain(boardFace(s)), { l: level(s.xp) });
  s.shown = 1;
  assert.equal(boardFace(s).n, "Kari");
}
console.log("PASS heart • levels, match and money, thanks, gifts, meals, older shelters, lists");
