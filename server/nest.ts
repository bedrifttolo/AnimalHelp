// Growing up, naps, litters and what makes each day different: tasks of the day, the find of the day and events
// with a choice. Same rule as everywhere: looking never changes what happens next.
const DAY = 86400;
// Little ones grow a month a day. Grown animals age a week a day, so a favourite stays for a long time.
const growing = 30,
  living = 7,
  yearLong = 365 * DAY;
// Nobody grows older than this. The game never tells of an animal's death.
const oldest: Data = { dog: 15 * yearLong, cat: 19 * yearLong };
function lifeClock(c: Data, now: number): number {
  let old = c.since - c.birth;
  const passed = Math.max(0, now - c.since),
    small = Math.min(passed, Math.max(0, yearLong - old) / growing);
  old += small * growing + (passed - small) * living;
  return (
    c.birth +
    Math.floor(Math.min(old, oldest[feline(c.caseNo) ? "cat" : "dog"]))
  );
}
function sexOf(c: Data): string {
  if (c.born) return c.born.sex;
  const x = lifeData.sex.charAt(c.caseNo % 40);
  return x === "-" ? "f" : x;
}
// The same order as client/domain/appearance.gd, so the rules know who is who.
function breedOf(s: Data, c: Data): string {
  if (c.born) return c.born.b;
  const cat = feline(c.caseNo),
    list = breedLine(cat, c.caseNo < s.breedFrom ? 0 : c.caseNo < s.wideFrom ? 1 : 2),
    at = (cat ? [1, 2, 5, 7, 9] : [0, 3, 4, 6, 8]).indexOf(c.caseNo % 10);
  return list[(Math.floor(c.caseNo / 10) * 5 + Math.max(0, at)) % list.length];
}
// An animal keeps the list that was in use when it came: 0 is the first one, 1 has eight more breeds, 2 has them all.
function breedLine(cat: boolean, era: number): string[] {
  const all: string[] = cat ? lifeData.roster.cats : lifeData.roster.dogs,
    old = all.slice(0, -4);
  if (!era) return old;
  const order = all.slice(0, 20).concat(all.slice(-4), all.slice(20, -4));
  if (era === 1) return order;
  const rest = order.slice(20),
    more: string[] = cat ? lifeData.roster.more.cats : lifeData.roster.more.dogs,
    out = order.slice(0, 20);
  more.forEach((b, i) => {
    out.push(b);
    if (i % 2 && rest.length) out.push(rest.shift() as string);
  });
  return out.concat(rest);
}
// The same save for an app that has no drawing of the newest breeds.
function olderBreeds(s: Data): Data {
  const like = (b: string) => lifeData.roster.like[b] || b,
    one = (x: Data) => (x && x.b ? { ...x, b: like(x.b), ...(x.mix ? { mix: x.mix.map(like) } : {}) } : x);
  return {
    ...s,
    ...(s.born ? { born: one(s.born) } : {}),
    ...(s.residents ? { residents: s.residents.map((c: Data) => (c.born ? { ...c, born: one(c.born) } : c)) } : {}),
    ...(s.album ? { album: s.album.map((c: Data) => (c && c.born ? { ...c, born: one(c.born) } : c)) } : {}),
    ...(s.nests
      ? { nests: s.nests.map((n: Data) => ({ ...n, mom: one(n.mom), dad: one(n.dad), ...(n.pups ? { pups: n.pups.map(one) } : {}) })) }
      : {}),
    ...(s.mates ? { mates: { ...s.mates, list: s.mates.list.map(one) } } : {}),
  };
}
// ------------------------------------------------------------------ naps
const napLong = 2700;
function napSlot(now: number) {
  return Math.floor(now / napLong);
}
// Dogs sleep about half the day, cats more, the youngest and the oldest most of all. Nights are quiet.
function sleepy(s: Data, c: Data, slot: number): boolean {
  if (c.woke === slot) return false;
  const hour =
      ((((slot * napLong + (s.tz || 0) * 60) % DAY) + DAY) % DAY) / HOUR,
    stage = c.age ? c.age.stage : 1,
    day = [0.4, 0.14, 0.2, 0.36][stage] + (feline(c.caseNo) ? 0.1 : 0);
  return (
    dice(s, "nap", c.caseNo, slot) <
    (hour >= 22 || hour < 6 ? 0.85 : day) + (c.life.energy < 20 ? 0.3 : 0)
  );
}
// When the nap ends, or 0 for someone who is awake.
function napOf(s: Data, c: Data, now: number): number {
  let slot = napSlot(now);
  if (!sleepy(s, c, slot)) return 0;
  for (let i = 0; i < 12 && sleepy(s, c, slot + 1); i++) slot++;
  return (slot + 1) * napLong;
}
// ------------------------------------------------------------------ litters
function nestRoom(s: Data): number {
  return (
    1 +
    (s.built[lifeData.nest.built] ? 1 : 0) +
    ((s.house || 1) >= lifeData.nest.house ? 1 : 0)
  );
}
// Why someone cannot have a litter now, or "". The same advice a vet would give.
function nestBar(s: Data, c: Data, now: number): string {
  const n = lifeData.nest,
    months = c.age ? c.age.months : 0;
  if (heads(c.caseNo) > 1) return "PAIR";
  if (c.caseNo % 10 === 3) return "OWNER";
  if (months < n.youngest) return "YOUNG";
  if (months >= n.oldest[sexOf(c)]) return "OLD";
  if (s.nests.some((x: Data) => x.mom.id === c.caseNo || x.dad.id === c.caseNo))
    return "NESTING";
  if (c.rested > now) return "RESTING";
  if (!c.vet || !c.life || !c.life.shots || !groomed(c)) return "CARE";
  return "";
}
function kin(a: Data, b: Data): boolean {
  const of = (x: Data) => (x.born ? x.born.kin : []);
  return (
    of(a).indexOf(b.caseNo) >= 0 ||
    of(b).indexOf(a.caseNo) >= 0 ||
    of(a).some((k: any) => typeof k === "number" && of(b).indexOf(k) >= 0)
  );
}
// Two with folded ears, no tail or very short legs should not have young together.
const never = ["scottish", "manx", "munchkin"];
function advised(a: string, b: string): boolean {
  return a !== b || never.indexOf(a) < 0;
}
function recipe(a: string, b: string): string {
  const k = [a, b].sort().join("+");
  return has(lifeData.roster.recipes, k) ? lifeData.roster.recipes[k] : "";
}
// Four well-behaved guests from the village stop by each day. Now and then just the one you were hoping for.
function mates(s: Data, now: number) {
  const day = Math.floor(now / DAY);
  if (s.mates && s.mates.day === day) return;
  const list: Data[] = [];
  for (let i = 0; i < 4; i++) {
    const cat = i > 1,
      sex = i % 2 ? "f" : "m",
      kinds = breedLine(cat, 2),
      wanted: string[] = [];
    for (const c of s.residents || [])
      if (
        !c.partner &&
        feline(c.caseNo) === cat &&
        sexOf(c) !== sex &&
        ["PAIR", "OWNER", "YOUNG", "OLD"].indexOf(nestBar(s, c, now)) < 0
      ) {
        const b = breedOf(s, c);
        for (const k in lifeData.roster.recipes) {
          const p = k.split("+"),
            other = p[0] === b ? p[1] : p[1] === b ? p[0] : "";
          if (other && !has(s.mixes, lifeData.roster.recipes[k]))
            wanted.push(other);
        }
      }
    const from =
      wanted.length && dice(s, "hoped", day, i) < 0.6 ? wanted : kinds;
    list.push({
      b: from[Math.floor(dice(s, "mate", day, i) * from.length)],
      cat: cat,
      sex: sex,
      name: freshName(s, dice(s, "matename", day, i)),
    });
  }
  s.mates = { day: day, list: list };
}
function someone(s: Data, c: Data): Data {
  return { id: c.caseNo, b: breedOf(s, c), name: c.life.name };
}
function newNest(s: Data, cat: boolean, mom: Data, dad: Data, due: number) {
  s.nestNo = (s.nestNo || 0) + 1;
  const room = cribs(s, cat);
  if (!room) throw Error("CRIBS");
  s.nests.push({
    no: s.nestNo,
    cat: cat,
    mom: mom,
    dad: dad,
    due: due,
    room: room,
  });
}
function litter(s: Data, x: Data): Data[] {
  const d = (k: string, i: number) => dice(s, "pup", k, x.no, i),
    r = d("many", 0),
    // Never more than there are places kept for.
    many = Math.min(r < 0.25 ? 1 : r < 0.75 ? 2 : 3, x.room || 1),
    a = x.mom.b,
    b = x.dad.b,
    special = recipe(a, b),
    list: Data[] = [];
  for (let i = 0; i < many; i++) {
    const looks = d("looks", i),
      cross = special && looks < 0.6,
      own = d("side", i) < 0.5 ? a : b;
    list.push({
      b: cross ? special : own,
      // Both parents, when the little one is a bit of each.
      mix: cross || a === b ? [] : [a, b],
      coat: Math.floor(d("coat", i) * 5),
      // With the first number: any of the colours the breed has.
      tint: Math.floor(d("tint", i) * 12),
      sex: d("sex", i) < 0.5 ? "f" : "m",
      name: freshName(s, d("name", i)),
    });
  }
  // Brothers and sisters get names of their own.
  for (let i = 1; i < list.length; i++)
    while (list.slice(0, i).some((p) => p.name === list[i].name))
      list[i].name =
        lifeData.names[
          (lifeData.names.indexOf(list[i].name) + 7) % lifeData.names.length
        ];
  return list;
}
// Those who like each other well enough for a surprise.
function sweethearts(s: Data, now: number): Data[] | null {
  if (s.calm || s.nests.length >= nestRoom(s)) return null;
  const all = housemates(s).filter((c) => !nestBar(s, c, now));
  for (const a of all)
    for (const b of all)
      if (
        sexOf(a) === "f" &&
        sexOf(b) === "m" &&
        feline(a.caseNo) === feline(b.caseNo) &&
        cribs(s, feline(a.caseNo)) > 0 &&
        !kin(a, b) &&
        advised(breedOf(s, a), breedOf(s, b))
      )
        return [a, b];
  return null;
}
function startLitter(s: Data, a: Data, b: Data, due: number, now: number) {
  newNest(s, feline(a.caseNo), someone(s, a), someone(s, b), due);
  a.rested = now + lifeData.nest.rest;
}
// Eight weeks old: every little one gets a place of its own and can find a family like anyone else.
function moveOut(s: Data, x: Data, now: number) {
  let some = 0;
  for (const p of x.pups.slice()) {
    const id = 100000 + 10 * (s.kidNo || 0) + (x.cat ? 5 : 0);
    // Their places are kept. If a house has been put away since, they simply stay with their mother.
    if (!fits(s, id, x)) break;
    s.kidNo = (s.kidNo || 0) + 1;
    if (!s.residents) s.residents = [];
    const c: Data = {
      animal: s.animal.split("/")[0] + "/" + id,
      caseNo: id,
      step: 10,
      choice: "",
      clues: [],
      needs: [84, 78, 80, 75, 75, 60],
      owner: true,
      vet: true,
      plan: false,
      offered: false,
      asked: false,
      exam: now,
      paid: 0,
      count: 1,
      care: "bed",
      food: "bowl",
      home: 0,
      until: 0,
      round: 0,
      next: now,
      partner: false,
      tended: now,
      evaluated: now,
      birth: x.due,
      since: x.due,
      traits: [0, 1, 2, 3, 4].map((i) =>
        Math.floor(dice(s, "trait", id, i) * 100),
      ),
      born: {
        b: p.b,
        mix: p.mix,
        coat: p.coat,
        tint: p.tint || 0,
        sex: p.sex,
        kin: [x.mom.id, x.dad.id],
      },
      small: true,
    };
    c.life = newLife(s, id, now);
    c.life.name = p.name;
    c.life.coat = 90;
    s.residents.push(c);
    x.pups.splice(x.pups.indexOf(p), 1);
    some++;
  }
  if (!some) throw Error("FULL");
  if (!x.pups.length) s.nests.splice(s.nests.indexOf(x), 1);
}
// ------------------------------------------------------------------ what changes from day to day
function themed(s: Data, n: number): boolean {
  return s.theme === n && level(s.xp) >= 3;
}
function taskSize(t: Data, lvl: number): number {
  return Math.min(t.most, t.n + Math.floor((lvl - t.level) / t.per));
}
// How much of a task could be done this very minute. Nobody gets a task they have to wait hours for.
function taskRoom(s: Data, stat: string, lvl: number, now: number): number {
  const all = housemates(s),
    f = s.farm,
    some = (ok: (c: Data) => boolean) => all.filter(ok).length;
  switch (stat) {
    case "groom:comb":
      return some((c) => !c.life.combed || now - c.life.combed >= 4 * HOUR);
    case "groom:bath":
      return some((c) => c.life.coat < 70);
    case "groom:play":
      return some((c) => c.life.energy >= 25);
    case "groom:feed":
      return some((c) => c.life.food < 85 || c.life.water < 85);
    case "groom:nails":
      return some((c) => c.life.nails >= 30);
    case "groom:teeth":
      return some((c) => c.life.health && c.life.health.teeth >= 30);
    case "groom:exam":
      return s.clinic && s.clinic.gear.stetho && s.clinic.gear.thermo
        ? some((c) => c.life.health && !(c.life.health.exam && now - c.life.health.exam < passes(s)))
        : 0;
    case "groom:pals":
      return all.length > 1 ? some((c) => c.life.energy >= 25) : 0;
    case "groom:tuck":
      return some((c) => c.nap && c.tucked !== c.nap);
    case "care":
      return some((c) => c.wish && c.wish.at <= now);
    case "dress":
      return Object.keys(s.closet).length ? all.length : 0;
    case "ticket":
      return f.tickets.filter((t: Data) => t.want).length;
    case "guest":
      return f.guests.length;
    case "crate":
      return f.ferry && f.ferry.crates && f.ferry.leave > now
        ? f.ferry.crates.filter((c: Data) => !c.done).length
        : 0;
    case "take":
      return Object.keys(f.posts)
        .filter((k) => goodsData.posts[k].gives)
        .reduce((n, k) => n + givesOf(k, f.posts[k]), 0);
    case "fill":
      return Object.keys(s.bowls).filter(
        (k) => s.bowls[k].n < lifeData.bowls[s.bowls[k].k].cap,
      ).length;
    case "event":
      return s.event && s.event.until > now + HOUR ? 1 : 0;
  }
  // Beds and workshops are always there.
  return stat === "sow" ? f.beds.length : 99;
}
// Round 16. An app from before has no words for these; the nearest of the old ones stands in on that screen.
const newTasks: Data = { "groom:teeth": "groom:nails", "groom:exam": "groom:comb", "groom:pals": "groom:play" };
function olderTasks(s: Data): Data {
  const of = (stat: string) => lifeData.today.map((t: Data) => t.stat).indexOf(stat),
    one = (t: Data) => {
      const task = t && t.i >= 0 ? lifeData.today[t.i] : null;
      return task && newTasks[task.stat] ? { ...t, i: of(newTasks[task.stat]) } : t;
    };
  return {
    ...s,
    ...(s.today ? { today: { ...s.today, list: s.today.list.map(one) } } : {}),
    ...(s.quick ? { quick: s.quick.map(one) } : {}),
  };
}
// Different ones, and other ones than last time as long as there is a choice.
function writeTasks(
  s: Data,
  many: number,
  avoid: number[],
  share: number,
  now: number,
  ...tag: any[]
): Data[] {
  const lvl = level(s.xp),
    all: Data[] = [];
  lifeData.today.forEach((t: Data, i: number) => {
    const room = t.level <= lvl && (newApp(s) || !newTasks[t.stat]) ? taskRoom(s, t.stat, lvl, now) : 0;
    if (room)
      all.push({
        i: i,
        n: Math.max(
          1,
          Math.min(
            Math.ceil(taskSize(t, lvl) * share),
            share < 1 ? room : 3 * room,
          ),
        ),
      });
  });
  const fresh = all.filter((t) => avoid.indexOf(t.i) < 0),
    pool = fresh.length >= many ? fresh : all,
    list: Data[] = [];
  for (let k = 0; k < many && pool.length; k++) {
    const t = pool.splice(Math.floor(dice(s, ...tag, k) * pool.length), 1)[0];
    t.from = goalStat(s, lifeData.today[t.i].stat);
    t.got = 0;
    t.done = false;
    list.push(t);
  }
  return list;
}
const quickWait = 1200;
function days(s: Data, now: number) {
  const day = Math.floor(now / DAY),
    lvl = level(s.xp);
  s.theme = (day + 3) % 7;
  if (!s.today || s.today.day !== day)
    s.today = {
      day: day,
      list: writeTasks(
        s,
        4,
        s.today ? s.today.list.map((t: Data) => t.i) : [],
        1,
        now,
        "today",
        day,
      ),
      coins: 20 + 8 * lvl,
      xp: Math.round(10 + 1.5 * lvl),
    };
  // Three small ones at any hour. A new one takes the place of a finished one after twenty minutes.
  if (!s.quick) s.quick = [0, 1, 2].map((i) => ({ i: -1, no: i, at: now }));
  s.quick.forEach((q: Data, k: number) => {
    if (q.i >= 0 || q.at > now) return;
    const busy = s.quick
        .map((o: Data) => o.i)
        .concat(s.today.list.filter((t: Data) => !t.done).map((t: Data) => t.i))
        .concat(q.last === undefined ? [] : [q.last]),
      t = writeTasks(s, 1, busy, 0.5, now, "quick", k, q.no)[0];
    if (!t) return;
    s.quick[k] = {
      i: t.i,
      n: t.n,
      from: t.from,
      got: 0,
      no: q.no + 3,
      at: now,
      coins: 8 + 3 * lvl,
      xp: Math.round(4 + 0.4 * lvl),
    };
  });
  for (const t of s.today.list.concat(s.quick.filter((q: Data) => q.i >= 0)))
    t.got = Math.min(t.n, goalStat(s, lifeData.today[t.i].stat) - t.from);
  // One of the animals has found something. It keeps until the player looks, and waits a day at a time.
  const all = housemates(s);
  if (s.dug === day || !all.length) delete s.find;
  else if (
    !s.find ||
    s.find.day !== day ||
    !all.some((c) => c.caseNo === s.find.who)
  )
    s.find = {
      day: day,
      who: all[Math.floor(dice(s, "finder", day) * all.length)].caseNo,
    };
}
function nursery(s: Data, now: number) {
  if (!s.nests) s.nests = [];
  if (!s.mixes) s.mixes = {};
  mates(s, now);
  for (const x of s.nests)
    if (!x.pups && !x.room) x.room = Math.max(1, cribs(s, x.cat));
  for (const x of s.nests)
    if (!x.pups && x.due <= now) {
      x.pups = litter(s, x);
      x.out = x.due + lifeData.nest.nurse;
    }
  // Whoever has moved in leaves a copy on the examination table until the next one arrives. It must not grow up twice.
  const here = s.step < 14 ? [s] : [];
  for (const c of here.concat(s.residents || [])) {
    if (!c.life) continue;
    const small = c.age.months < 12;
    if (small) c.small = true;
    else if (c.small) {
      delete c.small;
      count(s, "grown");
      award(s, 12 + level(s.xp));
    }
    c.sex = sexOf(c);
    c.nap = c === s || c.partner ? 0 : napOf(s, c, now);
    if (c.nap)
      c.asks = c.asks.filter((k: string) => k !== "zoom" && k !== "extra");
    if (c !== s) c.bar = c.partner ? "OWNER" : nestBar(s, c, now);
  }
  s.nestRoom = nestRoom(s);
}
// Finished by caring for the animals, so it is checked after every action.
function eventDone(s: Data, now: number) {
  if (!s.event) return;
  const how = eventOf(s.event.id).how.split(":");
  if (how[0] !== "do") return;
  const n = Number(how.pop()),
    got = goalStat(s, how.slice(1).join(":")) - s.event.from;
  s.event.left = Math.max(0, n - got);
  if (got >= n) closeEvent(s, now, true);
}
function dayAction(s: Data, a: string, now: number): boolean {
  const p = a.split(":"),
    lvl = level(s.xp),
    nest = () => {
      for (const x of s.nests) if (x.no === Number(p[1])) return x;
      throw Error("ACTION");
    };
  switch (p[0]) {
    case "pair": {
      if (lvl < lifeData.nest.level) throw Error("LOCKED");
      if (s.nests.length >= nestRoom(s)) throw Error("NESTS");
      const c = resident(s, p[1]),
        why = c.partner ? "OWNER" : nestBar(s, c, now);
      if (why) throw Error(why);
      let other: Data,
        them: Data | null = null;
      if (/^m[0-9]$/.test(p[2])) {
        const m = s.mates.list[Number(p[2].slice(1))];
        if (!m) throw Error("ACTION");
        if (m.cat !== feline(c.caseNo) || m.sex === sexOf(c))
          throw Error("MATCH");
        other = { id: "m" + s.mates.day + p[2], b: m.b, name: m.name };
      } else {
        them = resident(s, p[2]);
        const no = them.partner ? "OWNER" : nestBar(s, them, now);
        if (no) throw Error(no);
        if (
          feline(them.caseNo) !== feline(c.caseNo) ||
          sexOf(them) === sexOf(c)
        )
          throw Error("MATCH");
        if (kin(c, them)) throw Error("KIN");
        other = someone(s, them);
      }
      const mine = someone(s, c);
      if (!advised(mine.b, other.b)) throw Error("ADVICE");
      if (!cribs(s, feline(c.caseNo))) throw Error("CRIBS");
      for (const k in lifeData.nest.needs) stock(s, k, -lifeData.nest.needs[k]);
      const girl = sexOf(c) === "f";
      newNest(
        s,
        feline(c.caseNo),
        girl ? mine : other,
        girl ? other : mine,
        now + lifeData.nest.carry,
      );
      const mom = girl ? c : them;
      if (mom) mom.rested = now + lifeData.nest.rest;
      award(s, 8);
      return true;
    }
    case "hello": {
      // The first look into the basket. New crosses go into the book.
      const x = nest();
      if (!x.pups) throw Error("WAIT");
      if (x.seen) throw Error("OWNED");
      x.seen = true;
      let news = 0;
      for (const q of x.pups)
        if (
          !q.mix.length &&
          (q.b !== x.mom.b || q.b !== x.dad.b) &&
          recipe(x.mom.b, x.dad.b) === q.b &&
          !has(s.mixes, q.b)
        ) {
          s.mixes[q.b] = now;
          news++;
        }
      if (news) count(s, "mix", news);
      count(s, "litter");
      award(s, 20 + 2 * lvl + news * (30 + 3 * lvl));
      return true;
    }
    case "wean": {
      const x = nest();
      if (!x.pups || !x.seen || x.out > now) throw Error("WAIT");
      moveOut(s, x, now);
      return true;
    }
    case "calmly": {
      // Surprise litters can be switched off. Planned ones are always up to the player.
      s.calm = !s.calm;
      return true;
    }
    case "tuck": {
      const c = resident(s, p[1]);
      if (!c.nap) throw Error("AWAKE");
      if (c.tucked === c.nap) throw Error("CLEAN");
      c.tucked = c.nap;
      c.tended = now;
      c.needs[4] = Math.min(100, c.needs[4] + 8);
      c.needs[3] = Math.min(100, c.needs[3] + 2);
      award(s, 3);
      count(s, "groom:tuck");
      return true;
    }
    case "wake": {
      resident(s, p[1]).woke = napSlot(now);
      return true;
    }
    case "today": {
      const t = s.today.list[Number(p[1])];
      if (!t || t.done || t.got < t.n) throw Error("TASK");
      t.done = true;
      credit(s, "today:" + s.today.day + ":" + p[1], s.today.coins, now);
      award(s, s.today.xp);
      count(s, "today");
      quest(s, now, "today" + p[1]);
      return true;
    }
    case "quick": {
      // quick:<place> collects, quick:<place>:swap asks for another one.
      const q = s.quick[Number(p[1])];
      if (!q || q.i < 0) throw Error("WAIT");
      const swap = p[2] === "swap";
      if (!swap) {
        if (q.got < q.n) throw Error("TASK");
        credit(s, "quick:" + p[1] + ":" + q.no, q.coins, now);
        award(s, q.xp);
        count(s, "quick");
      }
      s.quick[Number(p[1])] = {
        i: -1,
        no: q.no,
        last: q.i,
        at: now + (swap ? 300 : quickWait),
      };
      return true;
    }
    case "dig": {
      if (!s.find) throw Error("OWNED");
      const day = s.find.day,
        r = dice(s, "dug", day),
        three = ["plank", "nail", "paint"];
      s.dug = day;
      delete s.find;
      count(s, "dig");
      // Every seventh find is a chest. Days away are never held against anyone.
      if (s.farm.stats.dig % 7 === 0)
        for (const k of three) stock(s, k, 1, true);
      else if (r < 0.5)
        credit(s, "dig:" + day, 25 + 6 * lvl + Math.floor(r * 40), now);
      else if (r < 0.75) {
        const all = reachable(s, lvl);
        stock(s, all[Math.floor(dice(s, "bone", day) * all.length)], 2, true);
      } else if (r < 0.97)
        stock(s, three[Math.floor(dice(s, "bone", day) * 3)], 1, true);
      else s.gems++;
      award(s, 5 + lvl);
      return true;
    }
  }
  return false;
}
