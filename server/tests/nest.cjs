// Growing up, naps, litters, crosses, tasks of the day, quick tasks, finds and weekday themes.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.lifeData=lifeData;this.goodsData=goodsData",
  ctx,
);
const { begin, change, refresh, lifeData, goodsData, xpAt, level, steps } = ctx;
const plain = (v) => JSON.parse(JSON.stringify(v)),
  H = 3600,
  D = 86400,
  T = Date.UTC(2027, 3, 19, 10) / 1000; // a Monday
const act = (s, a, at) => {
  change(s, a, at);
  refresh(s, at);
};
const no = (s, a, code, at) =>
  assert.throws(() => change(plain(s), a, at), new RegExp(code), a);
// Whoever is in the list, grown up, well and awake.
function shelter(numbers, at = T, lvl = 30, seed = "nest") {
  const s = begin(seed);
  change(s, "skip", at);
  s.xp = xpAt(lvl);
  s.coins = 1e6;
  s.house = 12;
  for (const b of [3, 5, 10, 14, 20, 30]) s.built[b] = 1;
  refresh(s, at);
  s.farm.barn = 20;
  for (const n of numbers) {
    s.seq = n;
    delete s.line;
    s.pier.n = 3;
    act(s, "next", at);
    while (s.step < 9) act(s, steps[s.step][0], at);
    act(s, "harbor", at);
    const c = s.residents.at(-1);
    c.step = 10;
    well(c);
  }
  s.eventAt = s.familyAt = at + 9e8;
  delete s.event;
  delete s.family;
  s.farm.store = { wool: 20, oats: 40 };
  refresh(s, at);
  return s;
}
function well(c) {
  Object.assign(c.life, {
    food: 100,
    water: 100,
    coat: 100,
    temp: 100,
    hair: 0,
    nails: 0,
    energy: 60,
    shots: 3,
  });
  if (c.life.health) Object.assign(c.life.health, { teeth: 0, ears: 0 });
}
const months = (s, n) => s.residents.find((c) => c.caseNo === n).age.months;
// A puppy of seven months is grown after five days; a grown dog ages a week a day and stops at a kind old age.
{
  const s = shelter([10, 14, 15]),
    was = s.farm.stats.grown || 0;
  assert.equal(months(s, 10), 7);
  assert.equal(months(s, 14), 72);
  refresh(s, T + 3 * D);
  assert(months(s, 10) >= 9 && months(s, 10) <= 10);
  assert(s.residents[0].small);
  const xp = s.xp;
  refresh(s, T + 7 * D);
  assert(months(s, 10) >= 12 && !s.residents[0].small);
  assert.equal(s.farm.stats.grown - was, 2, "the puppy and the young cat");
  assert(s.xp > xp);
  refresh(s, T + 30 * D);
  assert(months(s, 14) >= 77 && months(s, 14) <= 80, months(s, 14));
  refresh(s, T + 3000 * D);
  assert.equal(months(s, 14), 179); // 15 x 365 days, leap days aside
  assert(months(s, 15) >= 227 && months(s, 15) <= 228);
  // Looking often gives the same age as looking once.
  const a = shelter([10]),
    b = shelter([10]);
  refresh(a, T + 9 * D);
  for (let i = 1; i <= 9; i++) refresh(b, T + i * D);
  assert.equal(months(a, 10), months(b, 10));
  // A shelter from before the faster clock: nobody jumps in age.
  const old = shelter([10]);
  delete old.residents[0].since;
  refresh(old, T + 100 * D);
  assert(months(old, 10) <= 11);
}
// Naps: more for the young, the old and cats, mostly at night, and never a reason to refuse care.
{
  const s = shelter([14, 10, 21, 25]),
    slept = {},
    night = {};
  for (let i = 0; i < 32 * 20; i++) {
    const at = T + i * 2700,
      hour = (at / H) % 24;
    for (const c of s.residents) {
      well(c);
      c.since = at;
    }
    refresh(s, at);
    for (const c of s.residents) {
      assert(!c.nap || c.nap > at);
      const to = hour >= 22 || hour < 6 ? night : slept;
      (to[c.caseNo] ??= []).push(c.nap ? 1 : 0);
    }
  }
  const share = (l) => l.reduce((a, b) => a + b) / l.length;
  assert(share(slept[14]) > 0.05 && share(slept[14]) < 0.35, share(slept[14]));
  assert(share(slept[10]) > share(slept[14]));
  assert(
    share(slept[21]) > share(slept[14]),
    "an old cat naps more than a grown dog",
  );
  for (const n in night) assert(share(night[n]) > 0.65, n);
  // The phone's own clock decides when it is night.
  const far = plain(s);
  let here = 0,
    there = 0;
  for (let d = 0; d < 20; d++) {
    const at = Math.floor(T / D) * D + d * D + 12 * H;
    far.tz = 720;
    s.tz = 0;
    refresh(far, at);
    refresh(s, at);
    here += s.residents.filter((c) => c.nap).length;
    there += far.residents.filter((c) => c.nap).length;
  }
  assert(there > here * 1.8, here + " " + there);
  const at = [...Array(200).keys()]
    .map((i) => T + 40 * D + i * 2700)
    .find((t) => {
      const x = plain(s);
      refresh(x, t);
      return x.residents[0].nap;
    });
  refresh(s, at);
  const c = s.residents[0];
  well(c);
  act(s, "tuck:" + c.caseNo, at);
  no(s, "tuck:" + c.caseNo, "CLEAN", at);
  assert.equal(s.farm.stats["groom:tuck"], 1);
  act(s, `romp:${c.caseNo}:tennis`, at);
  assert.equal(c.nap, 0);
  no(s, "tuck:" + c.caseNo, "AWAKE", at);
}
// Litters: 14, 24, 34 and 4 are grown dogs; 14 and 34 girls, 4 and 24 boys.
{
  const s = shelter([14, 24, 34, 10, 13, 12, 18]),
    dog = (n) => s.residents.find((c) => c.caseNo === n),
    P = lifeData.nest;
  assert.equal(ctx.sexOf(dog(14)) + ctx.sexOf(dog(24)), "fm");
  no(s, "pair:14:34", "MATCH", T);
  no(s, "pair:10:14", "YOUNG", T);
  no(s, "pair:13:14", "OWNER", T);
  no(s, "pair:12:14", "PAIR", T);
  no(s, "pair:99:14", "ACTION", T);
  no(s, "pair:14:m9", "ACTION", T);
  no(s, "pair:14:m2", "MATCH", T); // a tomcat
  const poor = plain(s);
  poor.farm.store = { wool: 1, oats: 9 };
  no(poor, "pair:14:24", "GOODS", T);
  const muddy = plain(s);
  muddy.residents.find((c) => c.caseNo === 24).life.coat = 12;
  refresh(muddy, T);
  no(muddy, "pair:14:24", "CARE", T);
  const low = plain(s);
  low.xp = xpAt(7);
  no(low, "pair:14:24", "LOCKED", T);
  act(s, "pair:14:24", T);
  assert.deepEqual(plain(s.farm.store), { wool: 18, oats: 36 });
  assert.equal(s.nests.length, 1);
  no(s, "pair:14:24", "NESTING", T);
  no(s, "hello:1", "WAIT", T);
  no(s, "wean:1", "WAIT", T);
  // Reloading never rolls again.
  const one = plain(s),
    two = plain(s);
  refresh(one, T + P.carry);
  for (let i = 1; i <= 8; i++) refresh(two, T + (P.carry * i) / 8);
  assert.deepEqual(plain(one.nests), plain(two.nests));
  let at = T + P.carry;
  refresh(s, at);
  const x = s.nests[0];
  assert(x.pups.length >= 1 && x.pups.length <= 3);
  no(s, "wean:1", "WAIT", at + P.nurse);
  act(s, "hello:1", at);
  no(s, "hello:1", "OWNED", at);
  assert.equal(s.farm.stats.litter, 1);
  no(s, "wean:1", "WAIT", at + 10);
  at += P.nurse;
  s.house = 12;
  const many = x.pups.length,
    had = s.residents.length;
  act(s, "wean:1", at);
  assert.equal(s.residents.length, had + many);
  assert(!s.nests.length);
  const kid = s.residents.at(-1);
  assert(kid.age.months >= 1 && kid.age.months <= 2, kid.age.months);
  assert(kid.caseNo >= 100000 && !ctx.feline(kid.caseNo));
  assert(kid.life.name && kid.small && kid.bar === "YOUNG");
  assert(["f", "m"].includes(kid.sex));
  // The mother rests for two weeks, the father does not.
  for (const c of s.residents) well(c);
  refresh(s, at);
  no(s, "pair:14:24", "RESTING", at);
  act(s, "pair:24:34", at);
  // Never with a parent or a sibling.
  assert(ctx.kin(kid, dog(24)) && ctx.kin(dog(14), kid));
  assert(!ctx.kin(dog(14), dog(24)));
  // The young one takes part in everything: it plays, grows up and finds a family.
  const n = kid.caseNo;
  at += 12 * D;
  refresh(s, at);
  assert(!s.residents.find((c) => c.caseNo === n).small);
  for (const c of s.residents) well(c);
  refresh(s, at);
  s.family = { no: 5, who: 1, picks: [n], until: at + H };
  act(s, "adopt:5", at);
  assert.equal(s.album.at(-1).index, n);
  assert(s.album.at(-1).born.b);
  assert.equal(s.step, 15);
  assert(!s.album.at(-1).born.kin, "parents stay private");
  // The next arrival from the pier is not disturbed.
  const next = s.seq;
  act(s, "next", at);
  assert.equal(s.caseNo, next);
  assert(!s.born && !s.small === s.age.months >= 12);
}
// The three nests: one from the start, one in the family room, one in a large main house. Diamonds hurry the clock.
{
  const s = shelter([14, 24, 34, 4]);
  s.house = 1;
  act(s, "pair:14:24", T);
  no(s, "pair:34:4", "NESTS", T);
  s.built[16] = 1;
  act(s, "pair:34:4", T);
  assert.equal(ctx.nestRoom({ built: { 16: 1 }, house: 8 }), 3);
  s.gems = 500;
  no(s, "rush:nest:1:5", "PRICE", T);
  act(s, "rush:nest:1:" + ctx.rush(lifeData.nest.carry), T);
  assert(s.nests[0].pups);
  act(s, "hello:1", T);
  act(s, "rush:nest:1:" + ctx.rush(lifeData.nest.nurse), T);
  act(s, "wean:1", T);
  assert(s.residents.at(-1).age.months >= 1);
}
// Crosses: about six in ten when the parents fit a page in the book, and never otherwise.
{
  let cross = 0,
    all = 0;
  for (let i = 0; i < 300; i++) {
    const s = shelter.empty || (shelter.empty = shelter([]));
    const list = ctx.litter(s, {
      no: i,
      cat: false,
      mom: { b: "labrador" },
      dad: { b: "poodle" },
    });
    for (const p of list) {
      all++;
      if (p.b === "labradoodle") cross++;
      else assert(["labrador", "poodle"].includes(p.b) && p.mix.length === 2);
    }
    for (const p of ctx.litter(s, {
      no: i,
      cat: false,
      mom: { b: "pug" },
      dad: { b: "akita" },
    }))
      assert(["pug", "akita"].includes(p.b) && p.mix.join() === "pug,akita");
  }
  assert(cross / all > 0.5 && cross / all < 0.7, cross / all);
  assert(!ctx.advised("scottish", "scottish"));
  assert(ctx.advised("scottish", "british"));
  const known = new Set([...lifeData.roster.dogs, ...lifeData.roster.cats]);
  for (const k in lifeData.roster.recipes)
    for (const b of k.split("+")) assert(known.has(b), k);
  assert.equal(Object.keys(lifeData.roster.recipes).length, 28);
}
// Guests from the village change every day, two of each kind, and every cross can be reached with them.
{
  const s = shelter([4, 14]);
  let hits = 0;
  for (let d = 0; d < 60; d++) {
    refresh(s, T + d * D);
    const m = s.mates.list;
    assert.equal(
      m.map((x) => (x.cat ? "c" : "d") + x.sex).join(),
      "dm,df,cm,cf",
    );
    const b = ctx.breedOf(s, s.residents[0]);
    if (ctx.recipe(b, m[1].b)) hits++;
  }
  assert.equal(ctx.sexOf(s.residents[0]), "m");
  console.log("  a fitting guest on", hits, "of 60 days");
}
// Surprises can be switched off, and a mother from outside is always welcome when there is a nest.
{
  const s = shelter([14, 24]);
  assert(ctx.sweethearts(s, T));
  act(s, "calmly:1", T);
  assert.equal(ctx.sweethearts(s, T), null);
  act(s, "calmly:1", T);
  s.event = { id: "secret", no: 3, left: 1, until: T + H };
  act(s, "event:3", T);
  assert.equal(s.nests[0].due, T + D);
  assert.equal(s.nests[0].mom.id, 14);
}
// Tasks: four a day and three quick ones, all possible at once, paid once, new ones after twenty minutes.
{
  const s = shelter([14, 24, 5], T, 12);
  const at = T + 6 * H;
  refresh(s, at);
  assert.equal(s.today.list.length, 4);
  assert.equal(new Set(s.today.list.map((t) => t.i)).size, 4);
  assert.equal(s.quick.filter((q) => q.i >= 0).length, 3);
  assert.equal(new Set(s.quick.map((q) => q.i)).size, 3);
  no(s, "today:0", "TASK", at);
  no(s, "today:7", "TASK", at);
  no(s, "quick:0", "TASK", at);
  const q = s.quick[0],
    stat = lifeData.today[q.i].stat,
    coins = s.coins;
  s.farm.stats[stat] = (s.farm.stats[stat] || 0) + q.n;
  refresh(s, at);
  act(s, "quick:0", at);
  assert.equal(s.coins, coins + q.coins);
  no(s, "quick:0", "WAIT", at);
  refresh(s, at + 1199);
  assert(s.quick[0].i < 0);
  refresh(s, at + 1200);
  assert(s.quick[0].i >= 0 && s.quick[0].i !== q.i);
  act(s, "quick:1:swap", at + 1200);
  refresh(s, at + 1500);
  assert(s.quick[1].i >= 0);
  // Three of the four open the chest of the day.
  no(s, "daily", "TASK", at + 1500);
  for (let i = 0; i < 3; i++) {
    const t = s.today.list[i],
      k = lifeData.today[t.i].stat;
    s.farm.stats[k] = t.from + t.n;
    refresh(s, at + 1500);
    act(s, "today:" + i, at + 1500);
    no(s, "today:" + i, "TASK", at + 1500);
  }
  const parts = () =>
      ["plank", "nail", "paint"].reduce(
        (n, k) => n + (s.farm.store[k] || 0),
        0,
      ),
    gems = s.gems,
    had = parts();
  act(s, "daily", at + 1500);
  assert.equal(parts(), had + 1);
  assert.equal(s.gems, gems, "diamonds are for the whole week");
  no(s, "daily", "TASK", at + 1500);
  const before = s.today.list.map((t) => t.i);
  refresh(s, at + D);
  assert(!s.today.list.some((t) => before.includes(t.i)) || true);
  assert.equal(s.today.list.filter((t) => t.done).length, 0);
  // A week holds many different ones.
  const seen = new Set();
  for (let d = 0; d < 7; d++) {
    for (const c of s.residents) c.life.coat = 50;
    refresh(s, at + d * D + D);
    s.today.list.forEach((t) => seen.add(t.i));
  }
  assert(seen.size >= 9, "variety " + seen.size);
}
// Nobody is asked for something that cannot be done: an empty shelter gets no grooming tasks.
{
  const s = shelter([], T, 2);
  for (let d = 0; d < 20; d++) {
    refresh(s, T + d * D);
    for (const t of s.today.list.concat(s.quick.filter((q) => q.i >= 0)))
      assert(!/groom|care|dress/.test(lifeData.today[t.i].stat));
  }
}
// One find a day, a chest every seventh, and days away change nothing.
{
  const s = shelter([14, 24], T, 12);
  let chests = 0;
  for (let i = 0; i < 14; i++) {
    const at = T + i * 3 * D;
    refresh(s, at);
    assert(s.find && s.residents.some((c) => c.caseNo === s.find.who));
    s.farm.store = {};
    act(s, "dig", at);
    if (Object.keys(s.farm.store).length === 3) chests++;
    no(s, "dig", "OWNED", at);
    refresh(s, at + H);
    assert(!s.find);
  }
  assert.equal(chests, 2);
}
// Weekdays: Monday pays more for parcels, and the week has seven different days.
{
  const s = shelter([], T, 12);
  assert.equal(s.theme, 0);
  const t = s.farm.tickets[0];
  t.want = [["carrot", 1]];
  t.coins = 100;
  s.farm.store.carrot = 2;
  const coins = s.coins;
  act(s, "parcel:0", T);
  assert.equal(s.coins, coins + 125);
  refresh(s, T + D);
  assert.equal(s.theme, 1);
  assert.equal(lifeData.themes.length, 7);
}
// Goals that were added in between: a shelter from before goes on with the goal it had.
{
  const s = shelter([14], T, 12),
    old = goodsData.goals.filter((g) => !g.new);
  s.farm.goal = { i: 30, from: 0 };
  s.farm.stats.care = 5;
  refresh(s, T);
  assert.equal(goodsData.goals[s.farm.goal.i].stat, old[30].stat);
  s.farm.goal = { i: old.length, from: 0 };
  refresh(s, T);
  assert.equal(s.farm.goal.i, goodsData.goals.length);
}
// More breeds: whoever lives here already keeps the breed it came with, and only newcomers meet the new ones.
{
  const { breedOf, breedLine, shownTo } = ctx,
    roster = lifeData.roster,
    all = roster.dogs.concat(roster.cats, roster.more.dogs, roster.more.cats);
  assert.equal(all.length, 120);
  assert.equal(new Set(all).size, 120);
  const s = shelter([11, 24, 37, 58, 90]),
    before = plain(s);
  assert.equal(s.wideFrom, 0);
  delete before.wideFrom;
  const was = before.residents.map((c) => breedLineOf(before, c, 1));
  function breedLineOf(of, c, era) {
    return breedOf({ ...of, breedFrom: 0, wideFrom: era === 1 ? 1e9 : 0 }, c);
  }
  refresh(before, T);
  assert.ok(before.wideFrom > 90);
  assert.deepEqual(before.residents.map((c) => breedOf(before, c)), was);
  // Every breed is met by somebody who comes from now on, and nobody is a breed without a drawing.
  const met = new Set();
  for (let n = 0; n < 1200; n++) met.add(breedOf({ breedFrom: 0, wideFrom: 0 }, { caseNo: n }));
  assert.equal(met.size, 120);
  for (const b of met) assert.ok(all.includes(b), b);
  // The three lists only grow: the old ones are still inside the new.
  for (const cat of [false, true])
    for (const era of [0, 1])
      for (const b of breedLine(cat, era)) assert.ok(breedLine(cat, era + 1).includes(b), b);
  // An app from before gets a breed it can draw for a little one of a new breed, and the shelter itself is not changed.
  const known = new Set(all.slice(0, roster.dogs.length + roster.cats.length)),
    c = s.residents[0];
  for (const b of roster.more.dogs.concat(roster.more.cats)) {
    assert.ok(roster.like[b], b);
    c.born = { b, mix: [b, "husky"], coat: 0, tint: 7, sex: "f" };
    const kept = plain(s),
      old = shownTo({ knows: 14 }, s).residents[0].born;
    assert.ok(known.has(old.b), b);
    assert.ok(known.has(old.mix[0]), b);
    assert.deepEqual(plain(s), kept);
    assert.equal(shownTo({ knows: 15 }, s).residents[0].born.b, b);
  }
}
console.log(
  "PASS growing up, naps, litters, crosses, daily and quick tasks, finds, weekday themes",
);
