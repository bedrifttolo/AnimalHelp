// What the helpers do. Everyone has one job and only that one, and works only when the player has asked them to come in
// today. They never sow, cook, send parcels, see the vet, play, take animals in or find homes: that is the player's
// part. Their work gives no experience and counts for no task.
const shiftHours = 4;
function wageOf(s: Data, i: number): number {
  const w = lifeData.workers[i];
  // Volunteers want nothing. The others get a day's pay that follows the level.
  return w.wage ? 20 + w.wage * level(s.xp) : 0;
}
// One small thing at a time. False when there is nothing to do just now.
const jobs: { [job: string]: (s: Data, t: number) => boolean } = {
  water: (s, t) => {
    const cap = lifeData.bowls.water.cap;
    for (const k in s.bowls) {
      const b = s.bowls[k];
      if (b.k !== "water" || b.n > cap / 2) continue;
      b.n = cap;
      b.at = t;
      return true;
    }
    return false;
  },
  food: (s, t) => {
    const cap = lifeData.bowls.food.cap,
      store = s.farm.store;
    for (const k in s.bowls) {
      const b = s.bowls[k];
      if (b.k !== "food" || b.n > cap / 3) continue;
      // More of the same, or the plainest food on the shelf. Always from the player's own storage.
      const all = Object.keys(store).filter(
        (g) =>
          has(lifeData.meals, g) &&
          lifeData.meals[g].kind === "food" &&
          (b.n > 0 ? g === b.g : lifeData.meals[g].who === "any"),
      );
      if (!all.length) continue;
      all.sort((x, y) => goodsData.goods[x].value - goodsData.goods[y].value);
      const n = Math.min(cap - b.n, store[all[0]]);
      stock(s, all[0], -n);
      b.g = all[0];
      b.n += n;
      b.at = t;
      return true;
    }
    return false;
  },
  garden: (s, t) => {
    const f = s.farm;
    for (let i = 0; i < f.beds.length; i++) {
      const b = f.beds[i];
      if (!b || b.end > t || stored(s) + 2 > barnRoom(s)) continue;
      stock(s, b.g, 2);
      f.beds[i] = 0;
      return true;
    }
    return false;
  },
  barn: (s, t) => {
    const all = s.farm.posts;
    for (const k in all) {
      const gives = goodsData.posts[k].gives;
      if (!gives || all[k].next > t || all[k].open > t) continue;
      const n = givesOf(k, all[k]);
      if (stored(s) + n > barnRoom(s)) continue;
      stock(s, gives, n);
      all[k].next = t + Math.round(goodsData.posts[k].every * pace(s, k));
      return true;
    }
    return false;
  },
  brush: (s) => {
    let one: Data | null = null;
    for (const c of housemates(s))
      if (c.life.coat < 60 && (!one || c.life.coat < one.life.coat)) one = c;
    if (!one) return false;
    // Tidy again. A real wash, and the shine that comes with it, is up to the player.
    one.life.coat = Math.min(75, one.life.coat + 25);
    return true;
  },
  families: (s, t) => {
    if (s.family || !s.familyAt || s.familyAt <= t) return false;
    s.familyAt = Math.max(t, s.familyAt - HOUR / 2);
    return true;
  },
};
// The work since the last look, in the order it happened, with the meals in between.
function helpersWork(s: Data, now: number, season: string) {
  if (!s.shifts) s.shifts = {};
  const turns: { t: number; i: string }[] = [];
  for (const i in s.shifts) {
    const x = s.shifts[i];
    if (x.over) continue;
    const most = lifeData.workers[i].most;
    for (let k = x.may; k < most; k++) {
      const t = x.start + Math.floor((k * (x.end - x.start)) / most);
      if (t <= now) turns.push({ t: t, i: i });
    }
  }
  turns.sort((a, b) => a.t - b.t);
  const work = (i: string, t: number) => {
    const x = s.shifts[i];
    while (x.did < x.may && jobs[lifeData.workers[i].job](s, t)) x.did++;
  };
  for (const e of turns) {
    dine(s, e.t, season);
    const all = housemates(s);
    for (const c of all) drift(c.life, e.t, season, all.length);
    s.shifts[e.i].may++;
    work(e.i, e.t);
  }
  for (const i in s.shifts) {
    const x = s.shifts[i];
    if (x.over) continue;
    if (now < x.end) work(i, now);
    else {
      x.over = true;
      // Nothing to do all day is not the player's loss.
      if (!x.did && x.wage) {
        credit(s, "wageback:" + i + ":" + x.start, x.wage, now);
        x.back = true;
      }
    }
  }
}
// shift:<helper>:<wage>: asks one helper to come in. Once a day, four hours, a fixed number of small jobs.
function startShift(s: Data, i: number, confirmed: string, now: number) {
  const w = lifeData.workers[i],
    day = Math.floor(now / 86400);
  if (!w || s.crew.indexOf(i) < 0 || !has(jobs, w.job)) throw Error("ACTION");
  const old = s.shifts[i];
  if (old && (!old.over || old.day === day)) throw Error("SHIFT");
  const wage = wageOf(s, i);
  if (Number(confirmed) !== wage) throw Error("PRICE");
  if (wage) credit(s, "wage:" + i + ":" + s.revision, -wage, now);
  s.shifts[i] = {
    day: day,
    start: now,
    end: now + shiftHours * HOUR,
    may: 0,
    did: 0,
    wage: wage,
    over: false,
  };
}
