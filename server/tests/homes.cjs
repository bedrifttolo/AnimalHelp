// Families with a life of their own: honest numbers, sums that are paid to the coin, a choice between home and
// money now and then, asking for more, and a gentle way back. And building sites that take time.
const assert = require("node:assert/strict"),
  vm = require("node:vm"),
  fs = require("node:fs");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.homesData=homesData;this.groundData=groundData;this.lifeData=lifeData",
  ctx,
);
const { begin, change, refresh, steps, suit, person, offersFor, siteTime } =
  ctx;
const T = 1766000000,
  H = 3600,
  plain = (v) => JSON.parse(JSON.stringify(v));
function fresh(seed = "dog") {
  const s = begin(seed);
  change(s, "skip", T);
  refresh(s, T);
  s.eventAt = T + 9e8;
  s.familyAt = T + 9e8;
  return s;
}
// ---- Everybody is somebody
{
  const s = fresh(),
    seen = new Set(),
    names = new Set();
  let faces = new Set();
  for (let i = 0; i < 400; i++) {
    const p = person(s, i);
    seen.add([p.w, p.h, p.c, p.d].join());
    names.add(p.n + "/" + p.f);
    faces.add(p.m);
    const old = homesAge(p);
    assert(ctx.homesData.looks[old].includes(p.m), "a face that fits the work");
  }
  function homesAge(p) {
    return (
      (ctx.homesData.work[p.w].old ? "old" : "") + (p.n < 1000 ? "she" : "he")
    );
  }
  assert(
    seen.size > 390 && names.size > 370 && faces.size > 32,
    [seen.size, names.size, faces.size].join(),
  );
}
// ---- The number means something
{
  const runner = { w: 0, h: 1, c: 0, d: 0 },
    couch = { w: 10, h: 0, c: 0, d: 1 },
    away = { w: 9, h: 3, c: 8, d: 12 };
  const wild = { caseNo: 3, traits: [70, 90, 50, 80, 60], age: { stage: 0 } },
    old = { caseNo: 3, traits: [40, 40, 50, 20, 60], age: { stage: 3 } };
  assert(suit(wild, runner).fit > suit(wild, couch).fit + 20);
  assert(suit(old, couch).fit > suit(old, runner).fit + 10);
  assert(suit(old, away).fit < 45);
  assert(suit(wild, couch).why.includes("pace-"));
  assert(suit(wild, runner).why.includes("pace+"));
}
// ---- Home or money. The two are drawn on their own: the most money is sometimes the wrong home and sometimes the very best.
{
  const seen = { alone: 0, wrong: 0, lucky: 0, gap: 0 };
  let n = 1200,
    left = 0;
  for (let i = 0; i < n; i++) {
    const s = { farm: { seed: "v" + i }, xp: 900 },
      c = {
        caseNo: i % 10,
        age: { stage: i % 4 },
        traits: [68, 72, 63, 55, 46].map(
          (x, k) => (x + (k + 1) * i * 13) % 101,
        ),
      },
      list = offersFor(s, [c], "visit", i),
      best = list.reduce((a, b) => (b.fit > a.fit ? b : a)),
      most = list.reduce((a, b) => (b.rate > a.rate ? b : a));
    assert(list.length >= 1 && list.length <= 2);
    assert(best.fit >= 55, "somebody good comes " + best.fit);
    if (list.length === 1) seen.alone++;
    else if (most === best) seen.lucky++;
    else seen.wrong++;
    if (list.length === 2 && list[0] === best) left++;
    if (list.length === 2 && most.rate / Math.min(...list.map((o) => o.rate)) >= 1.4) seen.gap++;
    const rich = list.find((o) => o.rich);
    if (rich) assert(rich.fit <= 58 && rich.rate > best.rate && rich.fit < best.fit);
    for (const o of list) assert(o.fit >= 20 && o.fit <= 98 && o.rate >= 0.6 && o.why.length);
  }
  const share = (k) => seen[k] / n;
  assert(share("wrong") > 0.4 && share("wrong") < 0.7, JSON.stringify(seen));
  assert(share("lucky") > 0.22 && share("lucky") < 0.45, JSON.stringify(seen));
  assert(share("alone") < 0.2 && share("gap") > 0.25, JSON.stringify(seen));
  // Which side the good one stands on says nothing.
  assert(left > n * 0.35 && left < n * 0.6, "left " + left);
}
// ---- In the story: a choice, a question, the sum on the screen
function toChoice(s, at) {
  change(s, "next", at);
  while (s.step !== 12) {
    if (s.step === 9) at = Math.max(at, s.until);
    change(s, steps[s.step][0], (at += 1201));
    refresh(s, at);
  }
  return at;
}
{
  let hit = 0;
  for (let i = 0; i < 30; i++) {
    const s = fresh("story" + i);
    let at = toChoice(s, T + 100);
    if (!s.suitors) continue;
    hit++;
    assert.equal(s.suitors.length, 2);
    const before = s.suitors[1].coins;
    change(s, "haggle:0:1", at);
    assert(s.suitors[1].coins >= before && s.suitors[1].asked);
    assert.throws(() => change(s, "haggle:0:1", at), /ACTION/);
    refresh(s, at);
    const offer = s.suitors[1].coins,
      coins = s.coins;
    change(s, "right", at);
    change(s, "confirm", at);
    assert.equal(s.coins - coins, offer);
    const page = s.album[s.album.length - 1];
    assert.equal(page.match, s.suitors[1].fit);
    assert(page.fam.m >= 0);
    change(s, "post", at);
    change(s, "next", at + 10);
    assert(!s.suitors, "the next friend has its own families");
  }
  assert(hit > 10, "choices " + hit);
}
// ---- Visits: paid to the coin, one question, and sometimes back again
{
  let back = 0,
    poor = 0;
  for (let i = 0; i < 160; i++) {
    const s = fresh("visit" + i);
    s.xp = 9000;
    change(s, "next", T + 5);
    while (s.step < 9) change(s, steps[s.step][0], T + 10);
    change(s, "harbor", T + 11);
    const c = s.residents[0];
    c.until = T;
    s.familyAt = T + 20;
    refresh(s, T + 20);
    if (!s.family) continue;
    for (const k of ["food", "water", "coat", "temp"]) c.life[k] = 100;
    c.life.hair = c.life.nails = 10;
    c.life.vaxAt = T + 9e6;
    refresh(s, T + 21);
    const f = s.family;
    let which = 0;
    f.offers.forEach((o, j) => {
      if (o.fit < f.offers[which].fit) which = j;
    });
    if (i % 2) {
      const was = f.offers[which].coins;
      change(s, `haggle:${f.no}:${which}`, T + 22);
      assert(f.offers[which].coins >= was);
    }
    refresh(s, T + 22);
    const want = f.offers[which].coins,
      fit = f.offers[which].fit,
      coins = s.coins,
      no = f.picks[0];
    assert.throws(() => change(plain(s), `adopt:${f.no}:7`, T + 22), /ACTION/);
    change(s, `adopt:${f.no}:${which}`, T + 22);
    assert.equal(s.coins - coins, want, "the sum on the screen");
    if (fit <= 58) poor++;
    else assert(!(s.trials || []).length);
    if ((s.trials || []).length) {
      back++;
      refresh(s, T + 45 * H);
      assert(s.residents.some((r) => r.caseNo === no));
      assert.deepEqual(plain(s.backs), [no]);
      assert(s.album[s.album.length - 1].back);
      change(s, "backhome:" + no, T + 45 * H);
      assert.equal(s.backs.length, 0);
      assert.throws(() => change(s, "backhome:" + no, T + 45 * H), /ACTION/);
    }
  }
  assert(poor > 12 && back > 3 && back < poor, [poor, back].join());
}
// ---- Found a home through the story, came back, and finds a new one. Also when nobody else lives here.
{
  let back = 0;
  // Every step of the friend in hand, with an hour between, until the wish comes true.
  const play = (s, t, done) => {
    for (let n = 0; n < 60 && !done(s); n++) {
      t += H / 2;
      refresh(s, t);
      const all = steps[s.step];
      if (s.step >= 10 && [1, 2, 4].concat(s.plan ? [5] : []).some((i) => s.needs[i] < 60)) change(s, "tend", t);
      change(s, all[s.step === 12 && s.caseNo % 10 !== 3 && s.suitors[1].fit < s.suitors[0].fit ? 1 : 0], t);
    }
    assert(done(s), "stuck at step " + s.step + ", visit " + s.round);
    return t;
  };
  for (let i = 0; i < 90; i++) {
    const s = fresh("story" + i);
    s.xp = 9000;
    change(s, "next", T + 5);
    const no = s.caseNo;
    while (s.step < 9) change(s, steps[s.step][0], T + 10);
    s.until = T + 10;
    let t = play(s, T + 10, (s) => s.step > 13);
    if (!(s.trials || []).length) continue;
    back++;
    assert(!(s.residents || []).length);
    if (back % 2) delete s.residents;
    t = s.trials[0].at + 60;
    refresh(s, t);
    assert(s.residents.some((r) => r.caseNo === no), "home again");
    if (s.step === 14) change(s, steps[14][0], t);
    // Older saves came back with four visits behind them and no offer.
    if (back % 3 === 0) Object.assign(s.residents.find((r) => r.caseNo === no), { plan: true, round: 4, step: 10, next: t });
    change(s, "open:" + no, t);
    play(s, t, (s) => s.step > 13);
  }
  assert(back > 5, "came back " + back);
}
// ---- Building sites
{
  const s = fresh();
  change(s, "tour:99", T);
  assert.equal(s.raw.doghouse[1], 1, "a present that is still to be put up");
  delete s.raw;
  s.coins = 9999;
  s.xp = 3000;
  refresh(s, T);
  const room = s.places.total;
  assert.equal(siteTime("fence"), 0);
  assert.equal(siteTime("f_ad"), 0);
  assert(siteTime("doghouse") >= 90 && siteTime("catcastle") > 1000);
  const c = ctx.groundData.catalog.doghouse;
  change(s, "get:doghouse:" + ctx.homePrice(s, "doghouse"), T);
  const free = [];
  for (let x = -14; x < 14 && free.length < 3; x += 1)
    for (let z = -10; z < 8 && free.length < 3; z++) {
      const g = plain(s.ground);
      for (const f of free) g.decor.push(["doghouse", ...f, 0]);
      g.decor.push(["doghouse", x, z, 0]);
      if (!ctx.groundError(g, ctx.level(s.xp), s.cleared)) free.push([x, z]);
    }
  assert.equal(free.length, 3);
  const put = (...all) => {
    const at = all.filter(Boolean);
    const g = plain(s.ground);
    g.decor = g.decor.filter(
      (t) =>
        t[0] !== "doghouse" ||
        !free.some((f) => f[0] === t[1] && f[1] === t[2]),
    );
    for (const p of at) g.decor.push(["doghouse", ...p, 0]);
    return "ground:" + JSON.stringify(g);
  };
  change(s, put(free[0]), T + 1);
  refresh(s, T + 1);
  assert.equal(s.sites.length, 1);
  assert.equal(s.places.total, room, "nobody moves in before the roof is on");
  const end = s.sites[0].end;
  change(s, put(free[1]), T + 2);
  assert.deepEqual(
    [s.sites[0].x, s.sites[0].z, s.sites[0].end],
    [...free[1], end],
    "a moved site keeps its clock",
  );
  change(s, put(), T + 3);
  assert.equal(s.sites.length, 0);
  assert.equal(s.raw.doghouse[0], 1);
  change(s, put(free[2]), T + 4);
  assert.equal(s.sites.length, 1);
  assert.throws(
    () => change(plain(s), `raise:${free[2][0]}:${free[2][1]}:0`, T + 4),
    /PRICE/,
  );
  const gems = s.gems;
  change(s, `raise:${free[2][0]}:${free[2][1]}:50`, T + 4);
  assert(s.gems < gems);
  refresh(s, T + 5);
  assert.equal(s.places.total, room + 1);
  change(s, put(free[0]), T + 6);
  assert.equal(
    (s.sites || []).length,
    0,
    "finished pieces can be moved freely",
  );
  change(s, "get:doghouse:" + ctx.homePrice(s, "doghouse"), T + 7);
  change(s, put(free[0], free[1]), T + 8);
  refresh(s, T + 8 + siteTime("doghouse"));
  assert.equal(s.sites.length, 0);
  assert.equal(s.places.total, room + 2);
}
console.log(
  "PASS homes • people, match, home or money, asking, sums, coming back, building sites",
);
