// Parallel cases. The case in hand keeps its flat fields; every other one waits in s.residents.
const caseFields = [
  "den",
  "animal",
  "caseNo",
  "step",
  "choice",
  "clues",
  "needs",
  "owner",
  "vet",
  "plan",
  "offered",
  "asked",
  "exam",
  "paid",
  "count",
  "care",
  "food",
  "home",
  "until",
  "round",
  "next",
  "birth",
  "traits",
  "age",
  "partner",
  "tended",
  "evaluated",
  "wish",
  "wishAt",
  "wishes",
  "life",
  "asks",
  "well",
  "mine",
  "kept",
  "since",
  "born",
  "small",
  "rested",
  "woke",
  "tucked",
  "suitors",
  "again",
];
function feline(caseNo: number) {
  return [1, 2, 5, 7, 9].indexOf(caseNo % 10) >= 0;
}
function heads(caseNo: number) {
  return [2, 7].indexOf(caseNo % 10) >= 0 ? 2 : 1;
}
function upcoming(s: Data): number {
  return s.seq === undefined ? s.caseNo + 1 : s.seq;
}
function suits(s: Data, who: string) {
  if (who === "senior") return !!s.age && s.age.stage === 3;
  if (who === "recovery") return s.caseNo % 10 === 4;
  if (who === "pair") return heads(s.caseNo) === 2;
  return who === "any" || who === (feline(s.caseNo) ? "cat" : "dog");
}
function improve(s: Data, need: number, gain: number) {
  for (const b of buildings)
    if (s.built[b.id])
      for (const e of b.effects)
        if (e.type === "care" && e.need === need && suits(s, e.who))
          gain += e.gain + 2 * (s.built[b.id] - 1);
  s.needs[need] = Math.min(100, s.needs[need] + gain);
}
// The most animals the shelter may hold at a level.
function roomFor(lvl: number): number {
  let most = 0;
  for (const r of lifeData.room) if (lvl >= r[0]) most = r[1];
  return most;
}
// Places in the houses that stand in the yard. The ones that came with each area are part of the basic places.
function kennels(s: Data) {
  const own: Data = { dog: 0, cat: 0, any: 0 };
  const add = (kind: string, sign: number) => {
    const h = has(lifeData.homes, kind) ? lifeData.homes[kind] : null;
    if (h) own[h[0]] += sign * h[1];
  };
  for (const t of (s.ground || { decor: [] }).decor) add(t[0], 1);
  // Nobody moves in before the roof is on.
  for (const j of s.sites || []) add(j.k, -1);
  for (let i = 0; i < (s.areas || 0) && i < groundData.sets.length; i++)
    for (const t of groundData.sets[i]) add(t[0], -1);
  for (const who in own) own[who] = Math.max(0, own[who]);
  return own;
}
// The next house costs more the more there are, so there is always one to save for.
function homePrice(s: Data, kind: string): number {
  const c = groundData.catalog[kind];
  if (c.gems || !has(lifeData.homes, kind)) return c.gems || c.price;
  let own = 0;
  for (const k in s.items)
    if (has(lifeData.homes, k)) own += s.items[k] * lifeData.homes[k][1];
  for (let i = 0; i < (s.areas || 0) && i < groundData.sets.length; i++)
    for (const t of groundData.sets[i])
      if (has(lifeData.homes, t[0])) own -= lifeData.homes[t[0]][1];
  own = Math.max(0, own);
  return c.price + 120 * lifeData.homes[kind][1] * own * own;
}
function capacity(s: Data) {
  // The main house gives room for two more on every third floor.
  const total: Data = {
    dog: 1,
    cat: 1,
    any: 2 * Math.floor((s.house || 1) / 3),
  };
  for (const b of buildings)
    if (s.built[b.id])
      for (const e of b.effects) if (e.type === "place") total[e.who] += e.n;
  // Dog and cat houses the player has put up, as many as the level has room for.
  const own = kennels(s);
  let left = roomFor(level(s.xp)) - total.dog - total.cat - total.any;
  for (const who of ["dog", "cat", "any"]) {
    const n = Math.max(0, Math.min(own[who], left));
    total[who] += n;
    left -= n;
  }
  return total;
}
function partnerFull(s: Data) {
  return (
    (s.residents || []).filter((c: Data) => c.partner).length >=
    1 + effect(s, "partner")
  );
}
// Is there a place for these too, beside everyone who lives here and everyone a place is kept for? Little ones
// sleep with their mother, but their own places wait for them from the day the litter is planned.
function seats(s: Data, more: number[], pups?: Data, skip?: Data): boolean {
  const total = capacity(s),
    used: Data = { dog: 0, cat: 0 },
    add = (id: number, n: number) => {
      used[feline(id) ? "cat" : "dog"] += n;
    };
  for (const id of more) add(id, heads(id));
  if (pups) used[pups.cat ? "cat" : "dog"] += pups.n;
  for (const c of (s.residents || []).concat(s.step < 14 ? [s] : []))
    if (!c.mine && !c.partner && c.caseNo && more.indexOf(c.caseNo) < 0)
      add(c.caseNo, heads(c.caseNo));
  for (const x of s.nests || [])
    if (x !== skip) used[x.cat ? "cat" : "dog"] += kept(x);
  for (const id of expected(s)) if (more.indexOf(id) < 0) add(id, heads(id));
  return (
    Math.max(0, used.dog - total.dog) + Math.max(0, used.cat - total.cat) <=
    total.any
  );
}
// Places kept for a litter: as many as there can be, then as many as there are.
function kept(x: Data): number {
  return x.pups ? x.pups.length : x.room || 0;
}
// Those the van has gone to fetch, and those it has brought who still sit on the pier.
function expected(s: Data): number[] {
  return (s.fetched || []).concat(s.trip && s.trip.id ? [s.trip.id] : []);
}
function fits(s: Data, caseNo: number, skip?: Data): boolean {
  return seats(s, [caseNo], undefined, skip);
}
// How many little ones there is room for, three at most.
function cribs(s: Data, cat: boolean): number {
  let n = 0;
  while (n < 3 && seats(s, [], { cat: cat, n: n + 1 })) n++;
  return n;
}
// Partner guests move in, oldest first, as soon as there is a real place.
function transfer(s: Data) {
  for (const c of s.residents || [])
    if (c.partner && fits(s, c.caseNo)) c.partner = false;
}
function intake(s: Data, now: number) {
  const n = upcoming(s),
    own = fits(s, n);
  if (!own && partnerFull(s)) throw Error("FULL");
  welcomed(s, now);
  s.caseNo = n;
  s.seq = nextInLine(s, n);
  s.fetched = (s.fetched || []).filter((id: number) => id !== n);
  s.birth = 0;
  s.animal = s.animal.split("/")[0] + "/" + n;
  s.paid = Math.min(s.coins, 60 - effect(s, "pack"));
  credit(s, "care:" + s.animal, -s.paid, now);
  s.choice = "";
  s.clues = [];
  s.needs = [50, 40, 45, 40, 50, 50];
  s.owner = s.vet = s.plan = s.offered = s.asked = false;
  s.count = heads(n);
  s.partner = !own;
  s.tended = s.evaluated = now;
  s.until = 0;
  s.step = 0;
  delete s.den;
  delete s.wish;
  delete s.wishAt;
  delete s.wishes;
  delete s.life;
  delete s.asks;
  delete s.well;
  for (const k of [
    "mine",
    "kept",
    "since",
    "born",
    "small",
    "rested",
    "woke",
    "tucked",
    "suitors",
    "again",
  ])
    delete s[k];
  if (s.event && eventOf(s.event.id).how === "intake") closeEvent(s, now, true);
  if (s.farm) count(s, "intake");
}
function park(s: Data) {
  if (s.caseNo === 0 || s.step > 13) throw Error("ACTION");
  const c: Data = {};
  for (const k of caseFields) if (s[k] !== undefined) c[k] = s[k];
  if (!s.residents) s.residents = [];
  s.residents.push(c);
  s.seq = upcoming(s);
  s.animal = s.animal.split("/")[0];
  s.clues = [];
  s.partner = false;
  s.step = 15;
  transfer(s);
}
function resume(s: Data, caseNo: number) {
  const list = s.residents || [];
  for (let i = 0; i < list.length; i++)
    if (list[i].caseNo === caseNo && !list[i].mine) {
      const c = list.splice(i, 1)[0];
      s.seq = upcoming(s);
      for (const k of caseFields) {
        if (c[k] === undefined) delete s[k];
        else s[k] = c[k];
      }
      return;
    }
  throw Error("ACTION");
}
// Closed form. One quiet hour, then a slow slope. Time alone never goes below 55 and never
// worsens a value that arrived lower. Health and trust do not fall with time.
const hourly = [0, 2, 1, 0, 1.5, 2];
function evaluate(c: Data, now: number) {
  if (!c.caseNo || !c.tended || c.step > 13) return;
  // While somebody lives here and settles in, the daily care keeps up the comfort the houses gave.
  if (c.step === 9) {
    c.evaluated = now;
    return;
  }
  const from = Math.max(c.evaluated || 0, c.tended + 3600);
  if (now <= from) return;
  c.needs = c.needs.map((v: number, i: number) =>
    Math.max(Math.min(v, 55), v - (hourly[i] * (now - from)) / 3600),
  );
  c.evaluated = now;
}
// Free basic care. Restores ordinary comfort without rewarding repetition.
function tend(s: Data, now: number) {
  const n = s.needs,
    due = [1, 2, 4].concat(s.plan ? [5] : []);
  if (s.step < 10 || s.step > 13 || !due.some((i) => n[i] < 70))
    throw Error("ACTION");
  for (const i of due) n[i] = Math.max(n[i], 75);
  s.tended = s.evaluated = now;
}
// Three quarters full, or no place for the next one: whoever has settled in the longest is ready for a family. One at
// a time, so there is always somebody to find a home for and never a rush.
function roomSoon(s: Data, now: number, used: number, total: number) {
  const stuck = !fits(s, s.seq);
  if (used < 0.75 * total && !stuck) return;
  const here = (s.residents || []).filter(
    (c: Data) =>
      !c.partner &&
      !c.kept &&
      (!stuck || used >= 0.75 * total || feline(c.caseNo) === feline(s.seq)),
  );
  if (here.some((c: Data) => c.step >= 10 || (c.step === 9 && c.until <= now)))
    return;
  const next = here
    .filter((c: Data) => c.step === 9)
    .sort((a: Data, b: Data) => a.until - b.until)[0];
  if (next) next.until = now;
}
// Derived fields for the client. Runs on every request, also without a write.
function refresh(s: Data, now: number) {
  // Existing residents, the album and the next animal already waiting on the pier keep their original models.
  // Counted from the start for new shelters. Older ones begin with what the storehouse remembers.
  if (s.gained === undefined) s.gained = (s.farm && s.farm.stats && s.farm.stats.earned) || 0;
  if (s.breedFrom === undefined) s.breedFrom = upcoming(s) + 1;
  if (s.wideFrom === undefined) s.wideFrom = upcoming(s) + 1;
  for (const c of [s].concat(s.residents || [])) {
    attributes(c, now);
    evaluate(c, now);
  }
  s.seq = upcoming(s);
  grounds(s);
  dressHouse(s, now);
  offers(s, now);
  farm(s, now);
  sitesDone(s, now);
  life(s, now);
  nursery(s, now);
  eventDone(s, now);
  days(s, now);
  tourState(s);
  arrivals(s, now);
  comeBack(s, now);
  heartState(s, now);
  priceOffers(s);
  const total = capacity(s);
  let used = s.step < 14 && !s.partner ? heads(s.caseNo) : 0;
  for (const c of s.residents || []) if (!c.partner && !c.mine) used += heads(c.caseNo);
  roomSoon(s, now, used, total.dog + total.cat + total.any);
  s.pets = petBeds(s);
  s.places = {
    used: used,
    total: total.dog + total.cat + total.any,
    partner: partnerFull(s),
    open: fits(s, s.seq),
    // Kept for little ones and for those the van brings.
    kept:
      s.nests.reduce((n: number, x: Data) => n + kept(x), 0) +
      expected(s).reduce((n: number, id: number) => n + heads(id), 0),
    trip: { dog: whoComes(s, "dog") > 0, cat: whoComes(s, "cat") > 0 },
    cribs: { dog: cribs(s, false), cat: cribs(s, true) },
    most: Math.max(total.dog + total.cat + total.any, roomFor(level(s.xp))),
  };
}
