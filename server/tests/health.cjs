// Teeth, ears, check-ups, the medicine cupboard, small mishaps, catnip and playing together.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8") + "\nthis.lifeData=lifeData;this.steps=steps", ctx);
const { begin, change, refresh, lifeData, level, groomed, stamps, healthy, noNip, feline, passes, shownTo, homeHeart, hurtOf } = ctx;
const T = 1766000000,
  H = 3600,
  D = 86400,
  C = lifeData.clinic;
function act(s, a, at = T) {
  change(s, a, at);
  refresh(s, at);
  s.revision++;
}
function xpFor(l) {
  let x = 0;
  while (level(x) < l) x += 50;
  return x;
}
function fresh(lvl = 20, seed = "dog", many = 4) {
  const s = begin(seed);
  change(s, "skip", T);
  s.xp = xpFor(lvl);
  s.house = 12;
  refresh(s, T);
  s.farm.barn = 20;
  for (let i = 0; i < Math.min(3, many); i++) {
    s.coins = 90000;
    act(s, "next");
    while (s.step < 9) act(s, ctx.steps[s.step][0]);
    act(s, "harbor");
    s.residents[s.residents.length - 1].until = T;
  }
  // The rest are copies with numbers of their own.
  while (s.residents.length < many) {
    const c = JSON.parse(JSON.stringify(s.residents[0]));
    c.caseNo = 500 + s.residents.length;
    delete c.life;
    s.residents.push(c);
  }
  for (const c of s.residents) c.step = 10;
  delete s.event;
  s.xp = xpFor(lvl);
  s.coins = 5000;
  s.eventAt = s.familyAt = T + 9e8;
  delete s.clinic;
  refresh(s, T);
  s.clinic.next = T + 9e8;
  return s;
}
const no = (s, a, why, at = T) => assert.throws(() => change(s, a, at), (e) => String(e).includes(why), a + " " + why),
  pet = (s, i = 0) => s.residents.filter((c) => !c.partner)[i];
// ---- The cupboard. The first things are a gift, once.
{
  const s = fresh();
  assert(s.clinic.gear.thermo && s.clinic.gear.tweezers && s.clinic.stock.dose === 6);
  assert(!fresh(3).clinic.first, "not before level four");
  const had = s.coins;
  no(s, "buygear:xray:38000", "LOCKED");
  no(s, "buygear:brush:1", "PRICE");
  no(s, "buygear:constructor:1", "ITEM");
  act(s, "buygear:brush:120");
  assert.equal(s.coins, had - 120);
  no(s, "buygear:brush:120", "OWNED");
  // Medicine costs more in a bigger shelter: as written up to level ten, half as much again at twenty, double at thirty. It stops at forty.
  for (const [lvl, cost] of [[6, 45], [10, 45], [20, 70], [30, 90], [40, 115], [50, 115], [90, 115]]) {
    const q = fresh(lvl);
    if (lvl !== 20) no(q, "buycure:paste:5:70", "PRICE");
    const had = q.coins;
    act(q, "buycure:paste:5:" + cost);
    assert.equal(q.coins, had - cost, "level " + lvl);
  }
  act(s, "buycure:paste:5:70");
  assert.equal(s.clinic.stock.paste, 5);
  no(s, "buycure:paste:5:44", "PRICE");
  for (const n of ["0", "-3", "1.5", "11", "NaN", ""]) no(s, `buycure:paste:${n}:0`, "ACTION");
  s.clinic.stock.paste = 48;
  no(s, "buycure:paste:3:27", "LIMIT");
}
// ---- Teeth and ears come slowly, ask when it is time, and never get worse than waiting.
{
  const s = fresh();
  const c = pet(s),
    n = c.caseNo;
  c.life.health.teeth = 10;
  no(s, "teeth:" + n, "CLEAN");
  // Without a brush of one's own the vet lends hers, for a few coins.
  c.life.health.teeth = 90;
  s.clinic.stock.paste = 1;
  const purse_ = s.coins;
  act(s, "teeth:" + n);
  assert.equal(s.coins, purse_ - C.borrow.brush * 1.5);
  s.clinic.gear.brush = s.clinic.gear.earlight = 1;
  c.life.health.teeth = c.life.health.ears = 90;
  refresh(s, T);
  assert(c.asks.includes("teeth") && c.asks.includes("ears") && !groomed(c));
  s.clinic.stock.paste = 1;
  const coins = s.coins;
  act(s, "teeth:" + n);
  assert.equal(s.clinic.stock.paste, 0);
  assert.equal(s.coins, coins, "one from the cupboard costs nothing more");
  act(s, "ears:" + n);
  assert.equal(s.coins, coins - C.stock.drops.price * 1.5, "none left: the price of one");
  assert(!c.asks.includes("teeth") && !c.asks.includes("ears"));
  refresh(s, T + 400 * D);
  assert(c.life.health.teeth <= 100 && c.life.health.ears <= 100);
  // Below the level nobody asks.
  const low = fresh(6);
  pet(low).life.health.teeth = pet(low).life.health.ears = 100;
  refresh(low, T);
  assert(!pet(low).asks.includes("teeth") && !pet(low).asks.includes("ears"));
}
// ---- An empty purse is never a reason to leave somebody without help.
{
  const s = fresh();
  s.coins = 3;
  s.clinic.stock = {};
  const c = pet(s);
  c.life.health.ears = 90;
  act(s, "ears:" + c.caseNo);
  assert.equal(s.coins, 0);
  c.life.shots = 1;
  c.life.vaxAt = 0;
  act(s, "vax:" + c.caseNo);
  assert(s.coins === 0 && c.life.shots === 2);
}
// ---- Vaccines take a dose each.
{
  const s = fresh(),
    c = pet(s);
  c.life.shots = 0;
  c.life.vaxAt = 0;
  act(s, "vax:" + c.caseNo);
  assert.equal(s.clinic.stock.dose, 5);
}
// ---- Check-up and tablet, and the passport with six stamps.
{
  const s = fresh(32),
    c = pet(s),
    n = c.caseNo;
  no(s, "exam:" + n, "GEAR");
  Object.assign(s.clinic.gear, { stetho: 1, brush: 1, earlight: 1 });
  act(s, "exam:" + n);
  no(s, "exam:" + n, "WAIT", T + 13 * D);
  act(s, "worm:" + n);
  no(s, "worm:" + n, "WAIT", T + 29 * D);
  assert.equal(passes(s), 14 * D);
  s.clinic.gear.microscope = 1;
  assert.equal(passes(s), 28 * D);
  Object.assign(c.life, { shots: 3, nails: 0 });
  Object.assign(c.life.health, { teeth: 0, ears: 0 });
  assert(healthy(s, c, T) && stamps(s, c, T).length === 6);
  const before = s.heart.n;
  homeHeart(s, { fit: 60, rate: 1, p: {} }, [], [c], 100, T);
  const with_ = s.heart.n - before;
  c.life.nails = 90;
  homeHeart(s, { fit: 60, rate: 1, p: {} }, [], [c], 100, T);
  assert.equal(with_ - (s.heart.n - before - with_), 2, "a full passport is worth two hearts");
}
// ---- Something happens now and then: one at a time, at uneven hours, to somebody who lives here.
{
  const s = fresh(20, "mishap", 6),
    gaps = [],
    kinds = new Set(),
    who = new Set();
  s.clinic.next = T;
  let last = 0;
  for (let h = 0; h < 24 * 120; h++) {
    const at = T + h * H;
    for (const c of s.residents) Object.assign(c.life, { food: 90, water: 90 });
    refresh(s, at);
    const ill = s.clinic.hurt;
    if (!ill) continue;
    if (last) gaps.push((at - last) / H);
    last = at;
    kinds.add(ill.k);
    who.add(ill.who);
    const c = s.residents.find((r) => r.caseNo === ill.who),
      of = hurtOf(ill.k);
    assert(c && of.when.includes(s.season), ill.k + " in " + s.season);
    assert(c.asks[0] === "hurt" && !groomed(c));
    no(s, `treat:${ill.no + 1}`, "ACTION", at);
    no(s, "treat:", "ACTION", at);
    const hearts = s.heart.n;
    act(s, `treat:${ill.no}`, at);
    assert(!s.clinic.hurt && !c.asks.includes("hurt") && s.heart.n === hearts + 2);
    assert(!of.rest || c.life.sore.until > at);
    no(s, `treat:${ill.no}`, "ACTION", at);
  }
  assert(gaps.length > 30 && gaps.length < 80, "about every other day: " + gaps.length);
  assert(Math.min(...gaps) >= 27 && Math.max(...gaps) <= 110 && Math.max(...gaps) - Math.min(...gaps) > 24, "uneven");
  assert(kinds.size >= 6 && who.size >= 4);
}
// ---- Away for a week: the vet has seen to it, no harm, no reward, and not one waiting for each day.
{
  const s = fresh();
  s.clinic.next = T;
  refresh(s, T);
  const ill = s.clinic.hurt,
    coins = s.coins,
    n = s.heart.n;
  assert(ill);
  refresh(s, T + 21 * H);
  assert(!s.clinic.hurt && s.clinic.last.vet === 1 && s.coins === coins && s.heart.n === n);
  assert(s.clinic.next > T + 21 * H);
  // Below level five, with only one animal, or with an app from before: nothing.
  for (const [lvl, many, app] of [[4, 4], [20, 1], [20, 4, 15]]) {
    const q = fresh(lvl, "dog", many);
    if (many === 1) q.residents = q.residents.slice(0, 1);
    q.app = app;
    q.clinic.next = 0;
    refresh(q, T);
    refresh(q, T + 3 * D);
    assert(!q.clinic.hurt, lvl + " " + many + " " + app);
  }
}
// ---- Catnip: cats only, grown ones, not all of them care, and a pause in between.
{
  const s = fresh(20, "cats", 24),
    cats = s.residents.filter((c) => feline(c.caseNo) && !c.partner),
    dog = s.residents.find((c) => !feline(c.caseNo));
  for (const c of cats) c.age = { ...c.age, months: 30 };
  s.farm.store.catnip = 3;
  const keen = cats.find((c) => !noNip(s, c.caseNo));
  if (dog) no(s, "nip:" + dog.caseNo, "TASTE");
  change(s, "nip:" + keen.caseNo, T);
  assert(s.farm.store.catnip === 2 && keen.life.nip === T);
  no(s, "nip:" + keen.caseNo, "FULLUP", T + H);
  keen.age.months = 3;
  no(s, "nip:" + keen.caseNo, "KITTEN", T + 3 * H);
  let shrug = 0;
  for (let i = 0; i < 1000; i++) shrug += noNip(s, i) ? 1 : 0;
  assert(shrug > 100 && shrug < 250);
  const cool = cats.find((c) => noNip(s, c.caseNo));
  if (cool) {
    no(s, "nip:" + cool.caseNo, "SHRUG");
    assert.equal(s.farm.store.catnip, 2);
  }
}
// ---- Playing together costs energy, gives friends, and best friends once.
{
  const s = fresh(),
    [a, b] = [pet(s, 0), pet(s, 1)],
    go = `playdate:${a.caseNo},${b.caseNo}`;
  for (const c of [a, b]) c.life.energy = 90;
  act(s, go);
  assert(a.life.energy <= 60);
  no(s, `playdate:${a.caseNo}`, "ACTION");
  no(s, `playdate:${a.caseNo},${a.caseNo}`, "ACTION");
  no(s, `playdate:${a.caseNo},99999`, "ACTION");
  a.life.energy = 5;
  no(s, go, "TIRED");
  const n = s.heart.n;
  for (let i = 0; i < 8; i++) {
    a.life.energy = b.life.energy = 90;
    act(s, go);
  }
  assert.equal(s.heart.n, n + 2);
  assert.equal(Object.keys(s.pals).length, 1);
  s.residents = s.residents.filter((c) => c !== a);
  refresh(s, T);
  assert.equal(Object.keys(s.pals).length, 0, "somebody who has moved is let go");
}
// ---- An app from before this round never sees a need or a task it has no words for.
{
  const s = fresh();
  s.app = 13;
  pet(s).life.health.teeth = 99;
  refresh(s, T);
  assert(!pet(s).asks.includes("teeth"));
  const at = lifeData.today.findIndex((t) => t.stat === "groom:pals");
  s.today.list[0].i = at;
  assert.notEqual(shownTo({ knows: 13 }, s).today.list[0].i, at);
  assert.equal(shownTo({ knows: 16 }, s).today.list[0].i, at);
  assert.equal(s.today.list[0].i, at);
}
console.log("HEALTH: PASS");
