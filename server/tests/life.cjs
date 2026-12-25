// Everyday life: bowls, hunger, grooming, vaccines, clothes, toys, events, families, helpers, the main house, diamonds.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.lifeData=lifeData;this.goodsData=goodsData;this.levels=levels;this.groundData=groundData",
  ctx,
);
const { begin, change, refresh, lifeData, goodsData, xpAt, level, steps } = ctx;
const plain = (v) => JSON.parse(JSON.stringify(v)),
  H = 3600,
  winter = Date.UTC(2027, 0, 12) / 1000,
  spring = Date.UTC(2027, 3, 20) / 1000,
  summer = Date.UTC(2027, 6, 5) / 1000;
const act = (s, a, at) => {
  change(s, a, at);
  refresh(s, at);
};
const no = (s, a, code, at) =>
  assert.throws(() => change(plain(s), a, at), new RegExp(code), a);
function shelter(lvl, at, animals = 2) {
  const s = begin("dog");
  change(s, "skip", at);
  s.xp = xpAt(lvl);
  s.coins = 9e6;
  s.house = 12;
  refresh(s, at);
  s.farm.barn = 20;
  for (let i = 0; i < animals; i++) {
    act(s, "next", at);
    while (s.step < 9) act(s, steps[s.step][0], at);
    act(s, "harbor", at);
    s.residents.at(-1).until = at;
  }
  for (const c of s.residents || []) c.step = 10;
  delete s.event;
  s.eventAt = s.familyAt = at + 9e8;
  refresh(s, at);
  return s;
}
// Calendar: seasons and feasts, with Easter on the right Sunday.
for (const [y, m, d] of [
  [2026, 4, 5],
  [2027, 3, 28],
  [2030, 4, 21],
])
  assert.equal(ctx.easterDay(y), Date.UTC(y, m - 1, d) / 86400000);
assert.deepEqual(plain(ctx.calendar(winter)), { season: "w", feast: "" });
// One day inside every feast, and the days just outside.
const at = (y, m, d) => Date.UTC(y, m - 1, d, 12) / 1000;
const feastDays = {
  newyear: at(2027, 1, 1),
  valentine: at(2027, 2, 14),
  lunar: at(2027, 2, 6),
  easter: at(2027, 3, 20),
  may: at(2027, 5, 17),
  midsummer: at(2027, 6, 23),
  animals: at(2027, 10, 4),
  halloween: at(2027, 10, 31),
  harvest: at(2027, 11, 25),
  christmas: at(2026, 12, 22),
};
assert.deepEqual(
  Object.keys(feastDays).sort(),
  Object.keys(lifeData.feasts).sort(),
);
for (const f in feastDays) assert.equal(ctx.calendar(feastDays[f]).feast, f);
for (const d of [
  at(2027, 1, 4),
  at(2027, 2, 13 + 3),
  at(2027, 5, 9),
  at(2027, 6, 27),
  at(2027, 10, 8),
  at(2027, 11, 1),
  at(2027, 11, 29),
])
  assert.equal(ctx.calendar(d).feast, "");
// Every feast sells its own decorations, food, toys and clothes, and only then.
for (const f in feastDays) {
  const s = shelter(40, feastDays[f]),
    off = shelter(40, at(2027, 7, 20));
  s.coins = off.coins = 1e6;
  s.gems = off.gems = 1e4;
  assert.equal(s.feast, f);
  assert(s.fest.until > feastDays[f] && s.fest.next && s.fest.next !== f);
  assert(s.fest.at >= s.fest.until);
  const before = s.gems;
  assert(s.fest.gift && !off.fest.gift);
  act(s, "greet", feastDays[f]);
  assert.equal(s.gems, before + 5);
  no(s, "greet", "OWNED", feastDays[f] + 3600);
  no(off, "greet", "OWNED", at(2027, 7, 20));
  const all = [
    ["get:", ctx.groundData.catalog, 5],
    ["buytoy:", lifeData.toys, 1],
    ["buywear:", lifeData.wear, 1],
  ];
  for (const [verb, list, least] of all) {
    const mine = Object.keys(list).filter((k) => list[k].feast === f);
    assert(mine.length >= least, f + " " + verb);
    for (const k of mine) {
      // The next dog house costs more the more there are.
      const cost =
        verb === "get:" ? ctx.homePrice(s, k) : list[k].gems || list[k].price;
      no(
        off,
        verb + k + ":" + (list[k].gems || list[k].price),
        "SEASON",
        at(2027, 7, 20),
      );
      act(s, verb + k + ":" + cost, feastDays[f]);
    }
  }
  const food = Object.keys(goodsData.goods).filter(
    (k) => goodsData.goods[k].feast === f,
  );
  assert(food.length >= 2);
  for (const k of food) {
    const cost = goodsData.goods[k].cost;
    no(off, `grocer:${k}:1:${cost}`, "SEASON", at(2027, 7, 20));
    act(s, `grocer:${k}:1:${cost}`, feastDays[f]);
  }
}
// Flags: the first is free, later choices only change what friends see.
{
  const s = shelter(3, spring);
  const had = plain(s.items);
  act(s, "nation:f_no", spring);
  assert.equal(s.nation, "f_no");
  assert.equal(s.items.f_no, (had.f_no || 0) + 1);
  act(s, "nation:f_se", spring);
  assert(s.nation === "f_se" && !s.items.f_se);
  act(s, "nation:", spring);
  assert.equal(s.nation, "");
  act(s, "nation:f_no", spring);
  assert.equal(s.items.f_no, (had.f_no || 0) + 1);
  no(s, "nation:bench", "ITEM", spring);
  act(s, "get:f_jp:40", spring);
  assert.equal(s.items.f_jp, 1);
  assert(
    Object.keys(ctx.groundData.catalog).filter((k) => k.indexOf("f_") === 0)
      .length >= 240,
  );
}
// The player's own character: free looks, bought clothes, feast clothes in their time, nothing unknown stored.
{
  const s = shelter(12, spring),
    r = ctx.robeData;
  s.coins = 1e6;
  s.gems = 500;
  const say = (o) =>
    "me:" +
    Object.keys(r.start)
      .map((k) => (k in o ? o[k] : r.start[k]))
      .join(".");
  act(s, say({}), spring);
  assert.deepEqual(plain(s.me), plain(r.start));
  act(s, say({ skin: 9, hair: "", freckles: 1, hat: "r_headscarf" }), spring);
  assert(s.me.skin === 9 && s.me.hair === "" && s.me.hat === "r_headscarf");
  no(s, say({ skin: r.most.skin }), "SHAPE", spring);
  no(s, say({ man: 2 }), "SHAPE", spring);
  no(s, say({ over: "r_teepaw" }), "SHAPE", spring);
  no(s, say({ skin: "1e0" }), "SHAPE", spring);
  no(s, say({ top: "" }), "SHAPE", spring);
  no(s, say({ top: "r_cap" }), "SHAPE", spring);
  no(s, say({ top: "nothing" }), "ITEM", spring);
  no(s, say({ hat: "r_cap" }), "STOCK", spring);
  no(s, "me:1.2", "SHAPE", spring);
  // A man or a woman, a face of one's own and the new colours are free. An app from before changes only what it knows.
  act(s, say({ man: 1, skin: 19, tint: 41, top1: 50, nose: 4, beard: "r_beard", tall: 4 }), spring);
  assert(s.me.man === 1 && s.me.skin === 19 && s.me.beard === "r_beard");
  const first = Object.keys(r.start).slice(0, 21),
    before = ctx.wornFor({ knows: 14 }, s.me);
  assert.deepEqual(Object.keys(before), first, "the look older apps know");
  assert(before.skin < 10 && before.tint < 14 && before.top1 < 18 && before.beard === "r_beard");
  act(s, "me:" + first.map((k) => before[k]).join("."), spring);
  assert(s.me.man === 1 && s.me.nose === 4 && s.me.tall === 4 && s.me.skin === before.skin);
  assert.deepEqual(plain(ctx.wornFor({ knows: 15 }, s.me)), plain(s.me));
  assert(ctx.shownTo({}, s).me.man === undefined && ctx.shownTo({ knows: 16 }, s) === s);
  no(s, "robe:r_cap:1", "PRICE", spring);
  act(s, "robe:r_cap:60", spring);
  no(s, "robe:r_cap:60", "OWNED", spring);
  act(s, say({ hat: "r_cap" }), spring);
  no(s, "robe:r_vet:1200", "LOCKED", spring);
  const gems = s.gems;
  act(s, "robe:r_crown:50", spring);
  assert.equal(s.gems, gems - 50);
  no(s, "robe:r_nordic:160", "SEASON", spring);
  for (const f in feastDays) {
    const x = shelter(30, feastDays[f]);
    x.coins = 1e6;
    const mine = Object.keys(r.pieces).filter((k) => r.pieces[k].feast === f);
    assert(mine.length, "clothes for " + f);
    for (const k of mine)
      act(x, `robe:${k}:${r.pieces[k].price}`, feastDays[f]);
  }
}
// Bowls: animals eat by themselves, the bowl runs empty, and they never fall below the floor.
{
  const s = shelter(20, spring);
  s.farm.store = { dryfood: 5, catfood: 3 };
  s.bowls.w_dish0.n = 3;
  const start = plain(s);
  refresh(s, spring + 30 * H);
  assert.equal(s.bowls.w_dish0.n, 0);
  assert(s.residents.every((c) => c.asks.includes("hungry")));
  refresh(s, spring + 40 * 24 * H);
  for (const c of s.residents)
    for (const k of ["food", "water", "coat"]) assert(c.life[k] >= 12);
  // Looking every hour gives the same day as looking once.
  const once = plain(start),
    often = plain(start);
  refresh(once, spring + 20 * H);
  for (let h = 1; h <= 20; h++) refresh(often, spring + h * H);
  assert.equal(once.bowls.w_dish0.n, often.bowls.w_dish0.n);
  once.residents.forEach((c, i) => {
    for (const k of ["food", "water", "hair"])
      assert(Math.abs(c.life[k] - often.residents[i].life[k]) < 1e-6, k);
  });
  const at = spring + 30 * H,
    t = plain(start);
  refresh(t, at);
  no(t, "fill:w_dish0:biscuit", "TASTE", at);
  no(t, "fill:w_dish0:stew", "GOODS", at);
  act(t, "fill:w_dish0:dryfood", at);
  assert.equal(t.farm.store.dryfood || 0, 0);
  assert(t.residents.every((c) => !c.asks.includes("hungry")));
  // Water is free. A second dish costs coins, and another kind of food sends the rest back to storage.
  act(t, "waterall", at);
  no(t, "waterall", "FULLUP", at);
  no(t, "newbowl:food:1", "PRICE", at);
  act(t, "newbowl:food:60", at);
  assert(t.ground.spots.w_dish1);
  assert.equal(ctx.groundError(t.ground, 20), "");
  t.bowls.w_dish0.n = 2;
  act(t, "fill:w_dish0:catfood", at);
  assert.equal(t.farm.store.dryfood, 2);
}
// Feeding by hand: taste, three treats a day, feeding everyone at once.
{
  const s = shelter(30, spring),
    cat = s.residents.find((c) => ctx.feline(c.caseNo)),
    at = spring + 12 * H;
  s.bowls = {};
  s.bowls.w_tank0 = { k: "water", g: "", n: 20, at: spring };
  s.farm.store = { wetdog: 5, crunch: 9, wetchick: 1, dryfood: 9 };
  refresh(s, at);
  no(s, `feed:${cat.caseNo}:wetdog`, "TASTE", at);
  no(s, "feed:99:dryfood", "ACTION", at);
  no(s, `feed:${cat.caseNo}:__proto__`, "ITEM", at);
  for (let i = 0; i < 3; i++) act(s, `feed:${cat.caseNo}:crunch`, at);
  no(s, `feed:${cat.caseNo}:crunch`, "TREATS", at);
  act(s, "feedall:dryfood", at);
  assert.equal(s.farm.store.dryfood, 7);
  act(s, "feedall:dryfood", at);
  no(s, "feedall:dryfood", "FULLUP", at);
  s.farm.store.dryfood = 7;
  no(s, "grocer:dryfood:2:11", "PRICE", at);
  no(s, "grocer:carrot:2:4", "ACTION", at);
  act(s, "grocer:dryfood:2:12", at);
  assert.equal(s.farm.store.dryfood, 9);
}
// Grooming, vaccines, names, clothes and play. No reward for doing it twice.
{
  const s = shelter(40, spring),
    c = s.residents[0],
    n = c.caseNo,
    at = spring + 4 * 24 * H;
  s.farm.store.basicsoap = 2;
  assert.equal(c.life.shots, 1);
  // The first dose counts, so the vaccine goal never has to wait for the next one.
  assert.equal(s.farm.stats["groom:vax"], s.residents.length);
  refresh(s, at);
  assert(c.asks.includes("vaccine"));
  act(s, "vax:" + n, at);
  no(s, "vax:" + n, "WAIT", at);
  act(s, `bath:${n}:`, at);
  assert.equal(c.life.coat, 78);
  act(s, `bath:${n}:basicsoap`, at);
  assert.equal(c.life.coat, 100);
  no(s, `bath:${n}:basicsoap`, "CLEAN", at);
  act(s, "comb:" + n, at);
  no(s, "comb:" + n, "CLEAN", at);
  c.life.hair = c.life.nails = 90;
  act(s, `clip:${n}:teddy`, at);
  no(s, `clip:${n}:teddy`, "CLEAN", at);
  act(s, "nails:" + n, at);
  no(s, "nails:" + n, "CLEAN", at);
  c.life.food = c.life.water = 90;
  refresh(s, at);
  assert(c.well > 80, "well cared for: " + c.well);
  act(s, `name:${n}:Bjørn-Åse`, at);
  assert.equal(c.life.name, "Bjørn-Åse");
  for (const bad of ["", "  ", "a<b", "0451", "waytoolongforanyone", "a@b.no"])
    no(s, `name:${n}:${bad}`, "NAME", at);
  act(s, "buywear:tartan:380", at);
  no(s, `wear:${n}:head:tartan`, "ITEM", at);
  act(s, `wear:${n}:body:tartan`, at);
  no(s, `wear:${s.residents[1].caseNo}:body:tartan`, "STOCK", at);
  act(s, `wear:${n}:body:`, at);
  assert(!c.life.wear.body);
  const toy = ctx.feline(n) ? "feather" : "tennis",
    other = ctx.feline(n) ? "tennis" : "feather";
  c.life.energy = 100;
  act(s, `romp:${n}:${toy}`, at);
  no(s, `romp:${n}:${other}`, "TASTE", at);
  c.life.energy = 10;
  no(s, `romp:${n}:${toy}`, "TIRED", at);
}
// Seasons: a warm coat holds the winter out, a bath cools in summer, spring asks for neither.
{
  const w = shelter(20, winter);
  w.closet = { puffer: 1, beanie: 1 };
  act(w, "wear:1:body:puffer", winter);
  act(w, "wear:1:head:beanie", winter);
  refresh(w, winter + 20 * H);
  assert(w.residents[1].asks.includes("cold"));
  assert(!w.residents[0].asks.includes("cold"));
  act(w, "warm:2", winter + 20 * H);
  assert(!w.residents[1].asks.includes("cold"));
  const u = shelter(20, summer);
  refresh(u, summer + 20 * H);
  assert(u.residents[0].asks.includes("hot"));
  act(u, "bath:1:", summer + 20 * H);
  assert(!u.residents[0].asks.includes("hot"));
  const v = shelter(20, spring);
  refresh(v, spring + 200 * H);
  assert(v.residents.every((c) => c.life.temp === 100));
}
// Events: all of them can be finished, a missed one costs nothing, and they do not crowd the day.
{
  for (const e of lifeData.events) {
    const day =
      feastDays[e.when] ||
      { w: winter, s: spring, u: summer, a: Date.UTC(2026, 9, 10) / 1000 }[
        e.when[0]
      ];
    const s = shelter(40, day, e.how === "intake" ? 1 : 2),
      how = e.how.split(":");
    s.event = { id: e.id, no: 7, left: Number(how[1]) || 1, until: day + H };
    if (how[0] === "do") s.event.from = 1e9;
    if (e.how === "muddy") {
      s.event.pets = [1];
      s.residents[0].life.coat = 20;
    }
    const missed = plain(s);
    refresh(missed, day + 2 * H);
    assert(!missed.event);
    assert.equal(missed.coins, s.coins);
    const xp = s.xp;
    if (how[0] === "tap")
      for (let i = 0; i < how[1]; i++) act(s, "event:7", day);
    else if (how[0] === "good") {
      no(s, "event:7", "GOODS", day);
      s.farm.store[how[1]] = Number(how[2]);
      act(s, "event:7", day);
    } else if (how[0] === "intake") act(s, "next", day);
    else if (e.how === "muddy") act(s, "bath:1:", day);
    else if (e.how === "hot")
      for (const c of s.residents) {
        c.life.temp = 20;
        c.life.coat = 40;
        act(s, `bath:${c.caseNo}:`, day);
      }
    else if (how[0] === "do") {
      // Any stat may do it: what counts is that it is counted.
      s.event.from = 0;
      s.farm.stats[how.slice(1, -1).join(":")] = Number(how.at(-1)) - 1;
      refresh(s, day);
      assert.equal(s.event.left, 1, e.id);
      s.farm.stats[how.slice(1, -1).join(":")]++;
      s.xp++;
      refresh(s, day);
    } else if (how[0] === "pick") {
      no(s, "event:7", "ACTION", day);
      no(s, "event:7:2", "ACTION", day);
      const other = plain(s);
      act(other, "event:7:1", day);
      assert(!other.event && other.xp > xp, e.id);
      act(s, "event:7:0", day);
    } else if (how[0] === "stray") {
      act(s, "event:7", day);
      assert.equal(s.nests.length, 1);
    } else if (how[0] === "litter")
      continue; // see nest.cjs
    else {
      s.farm.store.basicsoap = 1;
      s.residents[0].life.hair = 0;
      s.residents[0].life.coat = 50;
      act(s, "bath:1:basicsoap", day);
    }
    assert(!s.event, e.id);
    assert(s.xp > xp, e.id);
  }
  const s = shelter(40, spring);
  s.eventAt = spring;
  let seen = [],
    last = 0;
  for (let h = 0; h < 24 * 14; h++) {
    refresh(s, spring + h * H);
    if (s.event && s.event.no !== last) seen.push(s.event.id);
    if (s.event) last = s.event.no;
  }
  assert(
    seen.length >= 20 && seen.length <= 50,
    "events in 14 days " + seen.length,
  );
  assert(new Set(seen).size >= 12, "variety " + new Set(seen).size);
  seen.forEach((e, i) => assert(e !== seen[i - 1]));
}
shelter.pet = shelter(20, spring, 1).residents[0];
// Families: mostly one animal, only when it is well, never a reunion animal or a favourite.
{
  const many = [0, 0, 0, 0];
  for (let i = 0; i < 400; i++) {
    const s = shelter(20, spring, 0);
    s.farm.seed = "f" + i;
    s.caseNo = 9;
    s.residents = [1, 2, 4, 5].map((n) => ({
      ...plain(shelter.pet),
      caseNo: n,
    }));
    s.familyAt = spring;
    refresh(s, spring);
    many[s.family.picks.length]++;
  }
  assert(many[1] > 300 && many[2] > 20 && many[3] >= 2, many.join());
}
{
  const s = shelter(20, spring);
  s.familyAt = spring;
  refresh(s, spring);
  const n = s.family.picks[0],
    c = s.residents.find((c) => c.caseNo === n);
  s.family.picks = [n];
  c.life.food = c.life.water = c.life.coat = 15;
  refresh(s, spring);
  no(s, "adopt:" + s.family.no, "CARE", spring);
  c.life.food = c.life.water = c.life.coat = 100;
  refresh(s, spring);
  const coins = s.coins,
    homes = s.album.length;
  act(s, "adopt:" + s.family.no, spring);
  assert(s.coins > coins);
  assert.equal(s.album.length, homes + 1);
  assert.equal(s.step, 15);
  assert(!s.residents.some((c) => c.caseNo === n));
  assert(!s.family);
  const left = s.residents[0];
  act(s, "keep:" + left.caseNo, spring);
  refresh(s, spring + 30 * H);
  assert(!s.family, "a favourite stays");
  const r = shelter(20, spring, 3);
  r.residents = r.residents.filter((c) => c.caseNo === 3);
  r.familyAt = spring;
  refresh(r, spring);
  assert(!r.family, "an animal with an owner is not offered");
}
// Helpers build side by side, the main house opens the rest, diamonds can replace coins but never care.
{
  const s = shelter(52, spring);
  s.house = 1;
  no(s, "build:9", "HOUSE", spring);
  act(s, "build:3", spring);
  no(s, "build:5", "CREW", spring);
  no(s, "hire:4:900", "PRICE", spring);
  act(s, "hire:1:0", spring);
  act(s, "house:600", spring);
  no(s, "house:600", "LOCKED", spring);
  assert.equal(s.jobs.length, 2);
  act(s, "finish:0:0", spring + 900);
  assert.equal(s.house, 2);
  act(s, "build:9", spring + 900);
  s.gems = 500;
  const coins = s.coins;
  act(s, "hire:2:9000", spring);
  act(s, "gem:999:build:7", spring + 900);
  assert.equal(s.coins, coins - 9000);
  assert(s.gems < 500);
  assert.equal(s.swap, undefined);
  act(s, "finish:99:3", spring + 900);
  no(s, "gem:1:build:10", "PRICE", spring + 900);
  no(s, "gem:50:vax:1", "ACTION", spring);
  no(s, "gem:50:gem:50:build:8", "ACTION", spring);
  // A cancelled diamond job never turns into coins.
  act(s, "cancel:7", spring + 900);
  assert.equal(s.coins, coins - 9000);
  s.house = 12;
  s.xp = xpAt(120);
  s.crew = [0, 1, 2, 3, 4, 5, 6];
  s.jobs = [];
  s.coins = 9e9;
  let at = spring;
  for (let tier = s.built[2] || 0; tier < 6; tier++) {
    act(s, "build:2", at);
    at = s.jobs[0].end;
    act(s, "finish:0", at);
  }
  assert.equal(s.built[2], 6);
  no(s, "build:2", "LOCKED", at);
  assert.equal(level(xpAt(120)), 120);
  assert.equal(level(9e9), 120);
  assert.equal(xpAt(50), ctx.levels[49].xp);
}
// Premium is paid with diamonds alone. Everything else that is bought once can be paid with coins or with diamonds,
// and paying one way never touches the other purse.
{
  const { robeData } = vm.runInContext("({robeData})", ctx);
  const s = shelter(120, spring);
  const inGems = (c) => Math.max(1, Math.ceil(Math.pow(c, 0.62) / 4));
  let premium = 0,
    plainThings = 0;
  const each = (kind, all, verb, ok = () => true) => {
    for (const k in all) {
      const it = all[k];
      if (!ok(k, it) || it.feast || (!it.price && !it.gems)) continue;
      const t = plain(s);
      t.gems = 99999;
      const coins = t.coins;
      if (it.gems) {
        premium++;
        assert(!it.price, `${kind} ${k} has two prices`);
        no(t, `gem:999:${verb}:${k}:${it.gems}`, "PRICE", spring);
        change(t, `${verb}:${k}:${it.gems}`, spring);
        assert.equal(t.gems, 99999 - it.gems, k);
        assert.equal(t.coins, coins, k);
      } else {
        plainThings++;
        const due = inGems(it.price);
        no(t, `gem:${due - 1}:${verb}:${k}:${it.price}`, "PRICE", spring);
        change(t, `gem:${due}:${verb}:${k}:${it.price}`, spring);
        assert.equal(t.gems, 99999 - due, k);
        assert.equal(t.coins, coins, k);
      }
    }
  };
  each("toy", lifeData.toys, "buytoy");
  each("garment", lifeData.wear, "buywear");
  each("piece", robeData.pieces, "robe");
  each("thing", ctx.groundData.catalog, "get", (k) => !lifeData.homes[k]);
  assert(premium > 180 && plainThings > 1500, `${premium} ${plainThings}`);
  // Haircuts, finer workshops and new paint as well.
  const t = plain(s),
    c = t.residents[0];
  t.gems = 5000;
  const cut = Object.keys(lifeData.styles).find((k) => lifeData.styles[k].price && k !== c.life.style);
  const coins = t.coins;
  act(t, `gem:99:clip:${c.caseNo}:${cut}`, spring);
  assert.equal(t.residents[0].life.style, cut);
  assert.equal(t.coins, coins);
  no(t, `gem:99:clip:${c.caseNo}:natural`, "PRICE", spring);
  no(t, `gem:99:shift:0:20`, "ACTION", spring);
}
// Three things in the playroom count as play, tire the animal less than a toy, and a tired friend is left in peace.
{
  const s = shelter(20, spring),
    c = s.residents[0];
  c.life.energy = 100;
  act(s, "frolic:" + c.caseNo, spring);
  assert.equal(Math.round(s.residents[0].life.energy), 55);
  act(s, "frolic:" + c.caseNo, spring);
  no(s, "frolic:" + c.caseNo, "TIRED", spring);
}
console.log(
  "PASS life • bowls, care, seasons, ten feasts, " +
    lifeData.events.length +
    " events, families, helpers, main house, diamonds, 120 levels",
);
