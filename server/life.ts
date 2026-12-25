// How the animals live between the stories: hunger, thirst, coat, hair, nails, warmth, energy, vaccines,
// names, clothes and toys. Also small events, families who adopt, helpers and the main house.
// Everything follows the server clock and the stored dice, so looking never changes what happens next.
const HOUR = 3600;
// Points per hour. Nothing falls below the floor: an absent player finds hungry friends, never harmed ones.
const lose: Data = { food: 7, water: 9, coat: 1.1, temp: 5 };
const gain: Data = { hair: 0.9, nails: 0.75, energy: 18 };
const floorAt = 12;
const lifeKeys = ["food", "water", "coat", "temp", "hair", "nails", "energy"];
const slots = ["neck", "head", "body"];
// Easter Sunday (Gauss/Butcher), as a day number.
function easterDay(year: number): number {
  const a = year % 19,
    b = Math.floor(year / 100),
    c = year % 100,
    d = Math.floor(b / 4),
    e = b % 4,
    g = Math.floor((8 * b + 13) / 25),
    h = (19 * a + b - d - g + 15) % 30,
    i = Math.floor(c / 4),
    k = c % 4,
    l = (32 + 2 * e + 2 * i - h - k) % 7,
    m = Math.floor((a + 11 * h + 22 * l) / 451),
    n = h + l - 7 * m + 114;
  return Math.floor(
    Date.UTC(year, Math.floor(n / 31) - 1, (n % 31) + 1) / 86400000,
  );
}
// w winter, s spring, u summer, a autumn, and the feast of the day if there is one.
function calendar(now: number): Data {
  const d = new Date(now * 1000),
    m = d.getUTCMonth(),
    date = d.getUTCDate(),
    left = easterDay(d.getUTCFullYear()) - Math.floor(now / 86400);
  const today = Math.floor(now / 86400),
    moon = lifeData.lunar.filter(
      (x: number) => today >= x - 3 && today <= x + 6,
    );
  let feast = "";
  if (m === 11) feast = date <= 27 ? "christmas" : "newyear";
  else if (m === 0 && date <= 3) feast = "newyear";
  else if (m === 1 && date >= 10 && date <= 15) feast = "valentine";
  else if (moon.length) feast = "lunar";
  else if (left >= -1 && left <= 13) feast = "easter";
  else if (m === 4 && date >= 10 && date <= 18) feast = "may";
  else if (m === 5 && date >= 18 && date <= 26) feast = "midsummer";
  else if (m === 9 && date <= 7) feast = "animals";
  else if (m === 9 && date >= 15) feast = "halloween";
  else if (m === 10 && date >= 18 && date <= 28) feast = "harvest";
  return { season: "wwsssuuuaaaw".charAt(m), feast: feast };
}
// The feast now with its last moment, and the next one with its first. Worked out once a day.
function feastPlan(s: Data, now: number) {
  const day = Math.floor(now / 86400),
    feast = calendar(now).feast;
  if (s.fest && s.fest.day === day && s.fest.now === feast) {
    s.fest.gift = feast !== "" && s.greeted !== feast + s.fest.until;
    return;
  }
  const plan: Data = { day: day, now: feast, until: 0, next: "", at: 0 };
  for (let i = 1; i < 200 && !plan.next; i++) {
    const other = calendar((day + i) * 86400).feast;
    if (feast && !plan.until && other !== feast) plan.until = (day + i) * 86400;
    if (other && other !== feast) {
      plan.next = other;
      plan.at = (day + i) * 86400;
    }
  }
  plan.gift = feast !== "" && s.greeted !== feast + plan.until;
  s.fest = plan;
}
// Things for a feast are only sold while it lasts. Whoever has one keeps it.
function onSale(it: Data, now: number) {
  if (it.feast && it.feast !== calendar(now).feast) throw Error("SEASON");
}
// Newcomers bring their own appetite, coat and sometimes a name.
// Nobody here shares a name with a housemate, a newborn or a guest from the village.
function freshName(s: Data, roll: number): string {
  const taken: string[] = [];
  for (const c of [s].concat(s.residents || []))
    if (c.life) taken.push(c.life.name);
  for (const x of s.nests || [])
    for (const p of x.pups || []) taken.push(p.name);
  const free = lifeData.names.filter((n: string) => taken.indexOf(n) < 0),
    all = free.length ? free : lifeData.names;
  return all[Math.floor(roll * all.length)];
}
function newLife(s: Data, no: number, now: number): Data {
  const d = (k: string) => dice(s, "life", k, no);
  return {
    at: now,
    food: 62,
    water: 62,
    // The first new guest comes straight from a muddy ditch: the guided start washes it.
    coat: no === 1 ? 28 : 72,
    temp: 100,
    hair: Math.round(25 + 45 * d("hair")),
    nails: Math.round(20 + 50 * d("nails")),
    energy: 40,
    eats: Math.round((0.8 + 0.6 * d("eats")) * 100) / 100,
    name: d("known") < 0.45 ? freshName(s, d("name")) : "",
    style: "natural",
    wear: {},
    shots: 0,
    vaxAt: now,
  };
}
function warmth(l: Data): number {
  let n = 0;
  for (const k of slots)
    if (l.wear[k] && lifeData.wear[l.wear[k]].warm) n += k === "body" ? 2 : 1;
  return n;
}
// In a big flock they groom each other and lie close together: baths, brushing, nails and warmth for the whole yard
// never add up to more than for six. Food and water are as before.
const flock = 6;
const shared = ["coat", "hair", "nails", "temp"];
function drift(l: Data, to: number, season: string, many: number = 1) {
  const h = (to - l.at) / HOUR;
  if (h <= 0) return;
  const cold = season === "w" ? Math.max(0, 1 - 0.4 * warmth(l)) : 1;
  for (const k in lose) {
    let rate = lose[k];
    if (k === "food") rate *= l.eats;
    if (k === "temp")
      rate = season === "w" || season === "u" ? rate * cold : -20;
    if (shared.indexOf(k) >= 0 && rate > 0) rate *= Math.min(1, flock / many);
    const next = l[k] - rate * h;
    l[k] = Math.min(100, Math.max(Math.min(l[k], floorAt), next));
  }
  for (const k in gain)
    l[k] = Math.min(
      100,
      l[k] +
        gain[k] * h * (shared.indexOf(k) >= 0 ? Math.min(1, flock / many) : 1),
    );
  l.at = to;
}
function mealFits(meal: Data, c: Data): boolean {
  return meal.who === "any" || meal.who === (feline(c.caseNo) ? "cat" : "dog");
}
// Food made for another age still fills, but not as well.
function mealFill(meal: Data, c: Data): number {
  const age = c.age ? c.age.stage : 1;
  return meal.stage === -1 || meal.stage === age ? meal.fill : meal.fill * 0.6;
}
function housemates(s: Data): Data[] {
  return (s.residents || []).filter((c: Data) => !c.partner && c.life);
}
// Everyone walks to a common bowl when half empty. Meals happen in the order they fell due, one portion each.
function dine(s: Data, now: number, season: string) {
  const all = housemates(s),
    bowls = Object.keys(s.bowls).map((k) => s.bowls[k]);
  for (let guard = 0; guard < 800; guard++) {
    let best: any = null;
    for (const c of all) {
      const l = c.life;
      for (const b of bowls) {
        if (b.n <= 0 || (b.k === "food" && !mealFits(lifeData.meals[b.g], c)))
          continue;
        const rate = lose[b.k] * (b.k === "food" ? l.eats : 1),
          t = Math.max(l.at + Math.max(0, (l[b.k] - 50) / rate) * HOUR, b.at);
        if (t <= now && (!best || t < best.t)) best = { t: t, c: c, b: b };
      }
    }
    if (!best) return;
    const l = best.c.life,
      b = best.b;
    drift(l, best.t, season, all.length);
    l[b.k] = Math.min(
      100,
      l[b.k] + (b.k === "water" ? 50 : mealFill(lifeData.meals[b.g], best.c)),
    );
    b.n--;
  }
}
// What an animal asks for, most urgent first. The client draws the first one above it.
function asks(s: Data, c: Data, now: number, season: string): string[] {
  const l = c.life,
    list: string[] = [],
    day = Math.floor(now / 86400);
  if (l.water < 38) list.push("thirsty");
  if (l.food < 38) list.push("hungry");
  else if (l.extra !== day && dice(s, "extra", c.caseNo, day) < 0.18)
    list.push("extra");
  if (l.shots < 3 && l.vaxAt <= now) list.push("vaccine");
  if (l.temp < 35) list.push(season === "w" ? "cold" : "hot");
  if (l.coat < 40) list.push("dirty");
  if (l.hair > 75) list.push("hair");
  if (l.nails > 75) list.push("nails");
  if (l.energy > 92) list.push("zoom");
  healthAsks(s, c, list, now);
  return list;
}
// How well an animal is looked after, from 0 to 100. Families look at this, never at money spent.
function welfare(l: Data): number {
  const tidy = (v: number) => (v <= 60 ? 100 : 100 - (v - 60) * 1.6);
  return Math.round(
    0.22 * Math.min(100, l.food * 1.6) +
      0.2 * Math.min(100, l.water * 1.6) +
      0.2 * Math.min(100, l.coat * 1.4) +
      0.1 * tidy(l.hair) +
      0.1 * tidy(l.nails) +
      0.08 * Math.min(100, l.temp * 1.6) +
      (l.shots ? 10 : 0),
  );
}
// A family says yes when the friend is well and nothing is waiting to be done.
function groomed(c: Data): boolean {
  return (
    c.well >= 70 &&
    (c.asks || []).every((k: string) => k === "zoom" || k === "extra")
  );
}
function crew(s: Data): number {
  return (s.crew || [0]).length;
}
function tierLevel(id: number, tier: number): number {
  return tier <= 3
    ? Math.min(50, id + [0, 0, 2, 5][tier])
    : Math.min(118, id + [22, 42, 68][tier - 4]);
}
const tierCost = [0, 1, 1.6, 2.5, 7, 16, 34];
const tierTime = [0, 1, 1.25, 1.75, 4, 8, 14];
const tierHouse = [0, 1, 1, 1, 7, 9, 11];
function houseFor(id: number, tier: number): number {
  let h = 1;
  while (id > lifeData.hqfor[h - 1]) h++;
  return Math.max(h, tierHouse[tier]);
}
function buildCost(id: number, tier: number): number {
  return Math.round((levels[id - 1].cost * tierCost[tier]) / 10) * 10;
}
function buildTime(id: number, tier: number): number {
  return Math.min(
    tier <= 3 ? 86400 : 1209600,
    Math.round(levels[id - 1].time * tierTime[tier]),
  );
}
// Any coin price can be paid with a few diamonds instead.
function inGems(coins: number): number {
  return Math.max(1, Math.ceil(Math.pow(coins, 0.62) / 4));
}
function eventFor(s: Data, no: number, now: number): Data | null {
  const cal = calendar(now),
    lvl = level(s.xp),
    pool = lifeData.events.filter(
      (e: Data) =>
        e.level <= lvl &&
        ((!has(lifeData.feasts, e.when) && e.when.indexOf(cal.season) >= 0) ||
          e.when === cal.feast) &&
        // Never the same twice in a row.
        (s.lastEvents || []).indexOf(e.id) < 0 &&
        (!/^(muddy|groomed|do:groom|do:care)/.test(e.how) ||
          housemates(s).length > 0) &&
        (e.how !== "litter" || sweethearts(s, now) !== null) &&
        (e.how !== "stray" || s.nests.length < nestRoom(s)) &&
        // Nobody is brought to a shelter without a place for them.
        (e.how !== "stray" || (cribs(s, true) > 0 && cribs(s, false) > 0)) &&
        (e.how !== "intake" || fits(s, upcoming(s)) || !partnerFull(s)),
    );
  if (!pool.length) return null;
  return pool[Math.floor(dice(s, "event", no) * pool.length)];
}
function eventOf(id: string): Data {
  return lifeData.events.filter((e: Data) => e.id === id)[0];
}
// Company, sleep or play for everyone, after a choice that was about the animals.
const moods: Data = { trust: 3, rest: 4, play: 5 };
function closeEvent(s: Data, now: number, won: boolean, pick?: Data) {
  const e = pick || eventOf(s.event.id);
  if (won) {
    if (e.coins)
      credit(
        s,
        "event:" + s.event.no,
        Math.round(e.coins * (1 + level(s.xp) / 20)),
        now,
      );
    award(s, e.xp);
    if (e.bonus === "gem") s.gems++;
    else if (e.bonus) stock(s, e.bonus, 2, true);
    if (e.mood)
      for (const c of housemates(s))
        c.needs[moods[e.mood]] = Math.min(100, c.needs[moods[e.mood]] + 8);
    count(s, "event");
  }
  s.lastEvents = [s.event.id].concat(s.lastEvents || []).slice(0, 12);
  s.eventAt = now + Math.round((3 + 4 * dice(s, "gap", s.event.no)) * HOUR);
  delete s.event;
}
// Families look for a friend for life. Mostly one, now and then two, very rarely three.
function familyVisit(s: Data, now: number) {
  const ready = housemates(s).filter(
    (c) =>
      // Settled in is enough. A family may fall for somebody before the player has played with them.
      (c.step === 9 ? c.until <= now : c.step >= 10 && c.step <= 13) &&
      c.caseNo % 10 !== 3 &&
      c.vet &&
      c.owner &&
      !c.kept && !c.mine,
  );
  if (!ready.length) {
    s.familyAt = now + HOUR;
    return;
  }
  const no = (s.familyNo = (s.familyNo || 0) + 1),
    r = dice(s, "family", no),
    many = Math.min(ready.length, r < 0.84 ? 1 : r < 0.97 ? 2 : 3),
    picks: number[] = [];
  for (let i = 0; i < many; i++)
    picks.push(
      ready.splice(Math.floor(dice(s, "pick", no, i) * ready.length), 1)[0]
        .caseNo,
    );
  s.family = {
    no: no,
    who: Math.floor(dice(s, "face2", no) * 60),
    picks: picks,
    until: now + 8 * HOUR,
    offers: offersFor(
      s,
      housemates(s).filter((c) => picks.indexOf(c.caseNo) >= 0),
      "visit",
      no,
    ),
  };
}
function life(s: Data, now: number) {
  const cal = calendar(now),
    lvl = level(s.xp);
  s.season = cal.season;
  s.feast = cal.feast;
  feastPlan(s, now);
  if (!s.bowls)
    s.bowls = {
      w_dish0: { k: "food", g: "dryfood", n: 6, at: now },
      w_tank0: { k: "water", g: "", n: 10, at: now },
    };
  settleStations(s);
  if (!s.toys) s.toys = { tennis: 1, feather: 1 };
  if (!s.closet) s.closet = {};
  if (!s.crew) s.crew = [0];
  if (!s.house) {
    // Shelters from before the main house keep everything they have built.
    let h = 1;
    for (const id in s.built) h = Math.max(h, houseFor(Number(id), 1));
    s.house = h;
  }
  for (const c of [s].concat(s.residents || []))
    if (!c.life && c.caseNo > 0 && c.step < 14) {
      c.life = newLife(s, c.caseNo, now);
      // Intake, the yard and the care room share one coat even before the first bath.
      if (c.step <= 5) c.life.coat = 12;
    }
  helpersWork(s, now, cal.season);
  dine(s, now, cal.season);
  health(s, now);
  const many = housemates(s).length;
  for (const c of [s].concat(s.residents || []))
    if (c.life) {
      drift(c.life, now, cal.season, many);
      c.asks = c.partner || c === s ? [] : asks(s, c, now, cal.season);
      c.well = welfare(c.life);
      if (c.life.health) c.life.stamps = stamps(s, c, now);
    }
  if (s.caseNo < 1) return;
  if (s.event && s.event.until <= now) closeEvent(s, s.event.until, false);
  if (!s.eventAt) s.eventAt = now + HOUR / 2;
  if (!s.event && s.eventAt <= now) {
    const no = (s.eventNo = (s.eventNo || 0) + 1),
      e = eventFor(s, no, now);
    if (!e) s.eventAt = now + HOUR;
    else {
      const how = e.how.split(":");
      s.event = {
        id: e.id,
        no: no,
        left:
          how[0] === "tap"
            ? Number(how[1])
            : how[0] === "do"
              ? Number(how[how.length - 1])
              : 1,
        until: now + 8 * HOUR,
      };
      if (how[0] === "do")
        s.event.from = goalStat(s, how.slice(1, -1).join(":"));
      if (e.how === "muddy") {
        const wet = housemates(s).slice(0, 3);
        for (const c of wet) c.life.coat = Math.min(c.life.coat, 20);
        s.event.pets = wet.map((c) => c.caseNo);
      }
      if (e.how === "hot")
        for (const c of housemates(s)) c.life.temp = Math.min(c.life.temp, 25);
    }
  }
  if (s.family) {
    const here = housemates(s).filter(c => !c.kept && !c.mine).map(c => c.caseNo);
    if (s.family.until <= now || !s.family.picks.length || s.family.picks.some((n: number) => here.indexOf(n) < 0)) {
      delete s.family;
      s.familyAt = now + HOUR;
    }
  }
  if (!s.familyAt) s.familyAt = now + HOUR / 3;
  if (!s.family && s.familyAt <= now && lvl >= 2) familyVisit(s, now);
}
// Some events end by themselves when the animals are fine again.
function eventCheck(s: Data, now: number) {
  if (!s.event) return;
  const e = eventOf(s.event.id),
    all = housemates(s);
  if (
    (e.how === "muddy" &&
      all.every(
        (c) => s.event.pets.indexOf(c.caseNo) < 0 || c.life.coat >= 60,
      )) ||
    (e.how === "hot" && all.every((c) => c.life.temp >= 60)) ||
    (e.how === "groomed" &&
      all.some((c) => c.life.coat >= 80 && c.life.hair <= 45))
  )
    closeEvent(s, now, true);
}
function resident(s: Data, no: string): Data {
  for (const c of s.residents || [])
    if (c.caseNo === Number(no) && c.life) return c;
  throw Error("ACTION");
}
function spare(o: Data, k: string): Data {
  if (!has(o, k)) throw Error("ITEM");
  return o[k];
}
function shop(s: Data, it: Data, key: string, confirmed: string, now: number) {
  if (level(s.xp) < it.level) throw Error("LOCKED");
  onSale(it, now);
  const cost = it.gems || it.price;
  if (Number(confirmed) !== cost) throw Error("PRICE");
  if (it.gems) pay(s, cost, cost);
  else credit(s, key + ":" + s.revision, -cost, now);
}
// Moves one animal's case into the hand, so the ordinary story rules decide, and puts the old one back.
function adopt(s: Data, no: number, now: number, o?: Data): number {
  const kept: Data = {},
    before = s.coins;
  for (const k of caseFields) kept[k] = s[k];
  resume(s, no);
  s.plan = s.offered = true;
  s.home = no % 2;
  // Nobody becomes a memory page because a family came by.
  if (kindOf(no, s.home) === "memory") s.home = 0;
  s.needs = s.needs.map((v: number, i: number) => Math.max(v, i ? 70 : 84));
  const well = s.life.well || s.well || welfare(s.life);
  delete s.suitors;
  const c: Data = {};
  for (const k of caseFields) if (s[k] !== undefined) c[k] = s[k];
  settle(s, now);
  const page = s.album[s.album.length - 1];
  page.name = s.life.name;
  if (o) moved(s, o, page, c, now);
  for (const k of caseFields)
    if (kept[k] === undefined) delete s[k];
    else s[k] = kept[k];
  return Math.round(
    (s.coins - before) * (well / 100) * (0.2 + level(s.xp) / 30),
  );
}
// Filling a bowl counts when it was needed, or once in a while. Swapping the food back and forth earns nothing.
function filled(s: Data, b: Data, low: boolean, now: number) {
  if (now - (b.paid || 0) < (low ? 600 : 2 * HOUR)) return;
  b.paid = now;
  count(s, "fill");
  award(s, 2);
}
function lifeAction(s: Data, a: string, now: number): boolean {
  if (a.indexOf(":") < 0 && a !== "waterall" && a !== "greet") return false;
  if (healthAction(s, a, now)) return true;
  const p = a.split(":"),
    lvl = level(s.xp),
    small = (c: Data, stat: string, xp: number) => {
      c.tended = now;
      // Hands on the coat wake the deepest sleeper, gently.
      if (c.nap) c.woke = napSlot(now);
      c.needs[3] = Math.min(100, c.needs[3] + 2);
      const lucky =
        stat === "play"
          ? themed(s, 2)
          : ["bath", "comb", "clip", "nails"].indexOf(stat) >= 0 &&
            themed(s, 1);
      award(s, xp * (lucky ? 2 : 1));
      count(s, "care");
      count(s, "groom:" + stat);
    };
  switch (p[0]) {
    case "grocer": {
      const g = spare(goodsData.goods, p[1]),
        n = Number(p[2]);
      if (g.kind !== "bought" || !(n >= 1 && n <= 50) || n % 1)
        throw Error("ACTION");
      if (g.level > lvl) throw Error("LOCKED");
      onSale(g, now);
      if (Number(p[3]) !== g.cost * n) throw Error("PRICE");
      stock(s, p[1], n);
      credit(s, "grocer:" + p[1] + ":" + s.revision, -g.cost * n, now);
      return true;
    }
    case "fill": {
      const b = spare(s.bowls, p[1]),
        low = b.n <= lifeData.bowls[b.k].cap / 2;
      if (b.k === "water") {
        if (b.n >= lifeData.bowls.water.cap) throw Error("FULLUP");
        b.n = lifeData.bowls.water.cap;
      } else {
        const meal = spare(lifeData.meals, p[2]);
        if (meal.kind !== "food") throw Error("TASTE");
        if (b.g !== p[2] && b.n) stock(s, b.g, b.n, true);
        if (b.g !== p[2]) b.n = 0;
        const n = Math.min(
          lifeData.bowls.food.cap - b.n,
          s.farm.store[p[2]] || 0,
        );
        if (lifeData.bowls.food.cap === b.n) throw Error("FULLUP");
        stock(s, p[2], -Math.max(1, n));
        b.g = p[2];
        b.n += n;
      }
      b.at = now;
      filled(s, b, low, now);
      return true;
    }
    case "waterall": {
      let some = 0;
      for (const k in s.bowls) {
        const b = s.bowls[k],
          low = b.n <= lifeData.bowls.water.cap / 2;
        if (b.k !== "water" || b.n >= lifeData.bowls.water.cap) continue;
        b.n = lifeData.bowls.water.cap;
        b.at = now;
        filled(s, b, low, now);
        some++;
      }
      if (!some) throw Error("FULLUP");
      return true;
    }
    case "newbowl": {
      const rule = has(lifeData.bowls, p[1]) ? lifeData.bowls[p[1]] : null;
      if (!rule) throw Error("ITEM");
      const all = Object.keys(s.bowls).filter((k) => s.bowls[k].k === p[1]),
        cost = rule.price * all.length * all.length;
      if (all.length >= Math.min(rule.most, 1 + s.house)) throw Error("LOCKED");
      if (Number(p[2]) !== cost) throw Error("PRICE");
      const id = (p[1] === "food" ? "w_dish" : "w_tank") + all.length;
      credit(s, "bowl:" + id, -cost, now);
      place(s, id, p.slice(3));
      s.bowls[id] = { k: p[1], g: "", n: 0, at: now };
      return true;
    }
    case "feed": {
      const c = resident(s, p[1]),
        l = c.life,
        meal = spare(lifeData.meals, p[2]),
        day = Math.floor(now / 86400);
      if (!mealFits(meal, c)) throw Error("TASTE");
      if (meal.kind === "wash") throw Error("ACTION");
      const stat = meal.kind === "drink" ? "water" : "food",
        extra = c.asks && c.asks.indexOf("extra") >= 0;
      if (meal.kind === "treat") {
        if (!l.treats || l.treats[0] !== day) l.treats = [day, 0];
        // Three treats a day, as a vet would say.
        if (l.treats[1] >= 3) throw Error("TREATS");
        l.treats[1]++;
        c.needs[3] = Math.min(100, c.needs[3] + 4);
      } else if (l[stat] >= 85 && !(extra && stat === "food"))
        throw Error("FULLUP");
      stock(s, p[2], -1);
      if (
        ["icedog", "icecat", "icecube", "berryice", "fishice"].indexOf(p[2]) >=
        0
      )
        l.temp = 100;
      l[stat] = Math.min(100, l[stat] + mealFill(meal, c));
      if (stat === "food") l.extra = day;
      c.needs[1] = Math.max(c.needs[1], 75);
      small(
        c,
        "feed",
        2 + Math.round(worth(goodsData.goods[p[2]].value) * 0.1),
      );
      eventCheck(s, now);
      return true;
    }
    case "feedall": {
      const meal = spare(lifeData.meals, p[1]);
      if (meal.kind !== "food" && meal.kind !== "drink") throw Error("TASTE");
      const stat = meal.kind === "drink" ? "water" : "food";
      let some = 0;
      for (const c of housemates(s)) {
        if (!mealFits(meal, c) || c.life[stat] >= 80 || !s.farm.store[p[1]])
          continue;
        stock(s, p[1], -1);
        c.life[stat] = Math.min(100, c.life[stat] + mealFill(meal, c));
        c.needs[1] = Math.max(c.needs[1], 75);
        c.tended = now;
        some++;
      }
      if (!some) throw Error(s.farm.store[p[1]] ? "FULLUP" : "GOODS");
      count(s, "care", some);
      count(s, "groom:feed", some);
      award(s, some);
      return true;
    }
    case "bath": {
      const c = resident(s, p[1]),
        l = c.life;
      // Plain water takes the dirt off, and a coat that is only rinsed is not washed again before it needs it. Shampoo
      // makes it shine and smells good.
      if (l.coat >= (p[2] ? 85 : 70) && l.temp >= 60) throw Error("CLEAN");
      let shine = 78;
      if (p[2]) {
        const soap = spare(lifeData.meals, p[2]);
        if (soap.kind !== "wash") throw Error("ACTION");
        stock(s, p[2], -1);
        shine = 100;
      }
      l.coat = Math.max(l.coat, shine);
      l.washed = now;
      if (s.season === "u") l.temp = 100;
      c.needs[2] = Math.max(c.needs[2], shine);
      small(c, "bath", p[2] ? 7 : 4);
      eventCheck(s, now);
      return true;
    }
    case "comb": {
      const c = resident(s, p[1]);
      if (c.life.combed && now - c.life.combed < 4 * HOUR) throw Error("CLEAN");
      c.life.combed = now;
      c.life.coat = Math.min(100, c.life.coat + 12);
      small(c, "comb", 3);
      eventCheck(s, now);
      return true;
    }
    case "clip": {
      const c = resident(s, p[1]),
        cut = spare(lifeData.styles, p[2]);
      if (cut.level > lvl) throw Error("LOCKED");
      if (c.life.hair < 30 && c.life.style === p[2]) throw Error("CLEAN");
      if (cut.price)
        credit(s, "style:" + p[2] + ":" + s.revision, -cut.price, now);
      const hair = c.life.hair;
      c.life.hair = 0;
      c.life.style = p[2];
      // A new look on short hair is only for fun.
      if (hair >= 30) small(c, "clip", hair >= 50 ? 7 : 1);
      eventCheck(s, now);
      return true;
    }
    case "nails": {
      const c = resident(s, p[1]);
      if (c.life.nails < 30) throw Error("CLEAN");
      const due = c.life.nails >= 50;
      c.life.nails = 0;
      small(c, "nails", due ? 6 : 2);
      return true;
    }
    case "warm": {
      const c = resident(s, p[1]);
      if (c.life.temp >= 60) throw Error("CLEAN");
      c.life.temp = 100;
      small(c, "warm", 3);
      eventCheck(s, now);
      return true;
    }
    case "vax": {
      // Three visits, three days and then a month apart. Free for a new shelter, later one dose from the cupboard each time.
      const c = resident(s, p[1]),
        l = c.life;
      if (l.shots >= 3 || l.vaxAt > now) throw Error("WAIT");
      if (clinicOf(s, now).first) useUp(s, "dose", now);
      l.shots++;
      l.vaxAt = now + [0, 3, 30, 0][l.shots] * 86400;
      c.needs[0] = Math.min(100, c.needs[0] + 5);
      small(c, "vax", 10);
      return true;
    }
    case "romp": {
      const c = resident(s, p[1]),
        toy = spare(lifeData.toys, p[2]);
      if (!s.toys[p[2]]) throw Error("GOODS");
      if (toy.who !== "any" && toy.who !== (feline(c.caseNo) ? "cat" : "dog"))
        throw Error("TASTE");
      if (c.life.energy < 25) throw Error("TIRED");
      const zoom = c.life.energy > 92;
      c.life.favoriteToy = p[2];
      c.life.energy = Math.max(0, c.life.energy - 60);
      c.life.coat = Math.max(floorAt, c.life.coat - 4);
      if (toy.how === "splash") c.life.temp = 100;
      c.needs[5] = Math.min(100, c.needs[5] + 14);
      small(c, "play", zoom ? 6 : 3);
      eventCheck(s, now);
      return true;
    }
    case "frolic": {
      // Three things in the playroom: free play, a little less tiring and a little less worth than a game with a toy.
      const c = resident(s, p[1]);
      if (c.life.energy < 25) throw Error("TIRED");
      const zoom = c.life.energy > 92;
      c.life.energy = Math.max(0, c.life.energy - 45);
      c.life.coat = Math.max(floorAt, c.life.coat - 3);
      c.needs[5] = Math.min(100, c.needs[5] + 10);
      small(c, "play", zoom ? 5 : 2);
      eventCheck(s, now);
      return true;
    }
    case "wear": {
      const c = resident(s, p[1]);
      if (slots.indexOf(p[2]) < 0) throw Error("ITEM");
      if (p[3]) {
        const w = spare(lifeData.wear, p[3]);
        if (w.slot !== p[2]) throw Error("ITEM");
        let used = 0;
        for (const r of s.residents)
          if (r !== c && r.life && r.life.wear[p[2]] === p[3]) used++;
        if (s.step < 14 && s.life && s.life.wear[p[2]] === p[3]) used++;
        if (used >= (s.closet[p[3]] || 0)) throw Error("STOCK");
        const day = Math.floor(now / 86400);
        // Neck, head and body count once a day each. Trying on everything in the cupboard is allowed, but only for fun.
        if (!c.life.dressed || c.life.dressed[0] !== day) c.life.dressed = [day];
        if (c.life.wear[p[2]] !== p[3] && c.life.dressed.indexOf(p[2]) < 0) {
          c.life.dressed.push(p[2]);
          count(s, "dress");
        }
        c.life.wear[p[2]] = p[3];
        if (w.warm && s.season === "w") c.life.temp = 100;
      } else delete c.life.wear[p[2]];
      eventCheck(s, now);
      return true;
    }
    case "name": {
      const c = resident(s, p[1]),
        text = p.slice(2).join(":").replace(/\s+/g, " ").trim();
      // Letters of any language, spaces, hyphen and apostrophe. Seen only by the player.
      if (
        !text ||
        text.length > 14 ||
        /[0-9!-&(-,.\/:-@\[-`{-\u00bf\u2000-\u2fff]/.test(text)
      )
        throw Error("NAME");
      // One animal is one name day, however often it changes.
      if (c.life.name !== text && !c.life.named) {
        c.life.named = 1;
        count(s, "named");
      }
      c.life.name = text;
      return true;
    }
    case "buytoy": {
      if (s.toys[p[1]]) throw Error("OWNED");
      shop(s, spare(lifeData.toys, p[1]), "toy:" + p[1], p[2], now);
      s.toys[p[1]] = 1;
      count(s, "toys");
      return true;
    }
    case "buywear": {
      if ((s.closet[p[1]] || 0) >= 12) throw Error("LIMIT");
      shop(s, spare(lifeData.wear, p[1]), "wear:" + p[1], p[2], now);
      s.closet[p[1]] = (s.closet[p[1]] || 0) + 1;
      return true;
    }
    // Where the player is from, if they want to say. The first flag comes with its pole for free.
    case "nation": {
      if (p[1] === "") {
        s.nation = "";
        return true;
      }
      const f = spare(groundData.catalog, p[1]);
      if (f.group !== "flag") throw Error("ITEM");
      if (!s.flagged) s.items[p[1]] = (s.items[p[1]] || 0) + 1;
      s.flagged = true;
      s.nation = p[1];
      return true;
    }
    // One small present for each feast, however often the shelter is opened.
    case "greet": {
      if (!s.fest.gift) throw Error("OWNED");
      s.greeted = s.fest.now + s.fest.until;
      s.fest.gift = false;
      s.gems += 5;
      return true;
    }
    case "hire": {
      const w = lifeData.workers[Number(p[1])];
      if (!w || s.crew.indexOf(Number(p[1])) >= 0) throw Error("OWNED");
      shop(s, w, "hire:" + p[1], p[2], now);
      s.crew.push(Number(p[1]));
      return true;
    }
    case "shift": {
      startShift(s, Number(p[1]), p[2], now);
      return true;
    }
    case "house": {
      const h = lifeData.house[s.house];
      if (!h || s.jobs.some((j: Data) => j.id === 0)) throw Error("LOCKED");
      if (lvl < h.level) throw Error("LOCKED");
      if (handsBusy(s) >= crew(s)) throw Error("CREW");
      if (Number(p[1]) !== h.cost) throw Error("PRICE");
      credit(s, "house:" + (s.house + 1), -h.cost, now);
      s.jobs.push({
        id: 0,
        tier: s.house + 1,
        // Paid with diamonds, like any other building: nothing comes back in coins.
        cost: s.swap === undefined ? h.cost : 0,
        start: now,
        end: now + h.time,
        version: 2,
      });
      return true;
    }
    case "event": {
      if (!s.event || Number(p[1]) !== s.event.no) throw Error("ACTION");
      const e = eventOf(s.event.id),
        how = e.how.split(":");
      if (how[0] === "pick") {
        const pick = e.picks[Number(p[2])];
        if (!pick) throw Error("ACTION");
        closeEvent(s, now, true, pick);
        return true;
      }
      if (how[0] === "litter") {
        const two = sweethearts(s, now);
        if (!two) throw Error("CARE");
        startLitter(s, two[0], two[1], now + DAY, now);
      } else if (how[0] === "stray") {
        if (s.nests.length >= nestRoom(s)) throw Error("NESTS");
        const cat = dice(s, "straycat", s.event.no) < 0.5,
          of = (k: string) => {
            const list = cat ? lifeData.roster.cats : lifeData.roster.dogs;
            return list[Math.floor(dice(s, k, s.event.no) * list.length)];
          },
          mom = of("straymom");
        newNest(
          s,
          cat,
          { id: "stray", b: mom, name: "" },
          {
            id: "unknown",
            b: dice(s, "straydad", s.event.no) < 0.4 ? mom : of("straypa"),
            name: "",
          },
          now + 6 * HOUR,
        );
      } else if (how[0] === "good") stock(s, how[1], -Number(how[2]));
      else if (how[0] === "tap") {
        if (--s.event.left > 0) return true;
      } else throw Error("WAIT");
      closeEvent(s, now, true);
      return true;
    }
    case "adopt":
    case "later": {
      const f = s.family;
      if (!f || Number(p[1]) !== f.no) throw Error("ACTION");
      if (p[0] === "adopt") {
        for (const n of f.picks)
          if (resident(s, n).kept || resident(s, n).mine || !groomed(resident(s, n))) throw Error("CARE");
        // adopt:<visit>[:<which family>]
        const o = f.offers ? f.offers[Number(p[2] || 0)] : null,
          start = s.coins,
          rate = o ? rateOf(s, o) : 1,
          friends = f.picks.map((n: number) => JSON.parse(JSON.stringify(resident(s, String(n))))),
          base = gifts(s, friends);
        if (f.offers && !o) throw Error("ACTION");
        let extra = 0;
        for (const n of f.picks) extra += adopt(s, n, now, o);
        if (themed(s, 4)) extra = Math.round(extra * 1.25);
        // Their own offer, to the coin, as it stood on the screen.
        if (o)
          extra =
            Math.round((s.coins - start + extra) * rate) - (s.coins - start);
        if (extra) credit(s, "family:" + f.no, extra, now);
        if (o) homeHeart(s, o, f.offers, friends, base, now);
        count(s, "adopted", f.picks.length);
        transfer(s);
        luck(s, "family");
      }
      // Saying no when nobody was right takes some heart too.
      else if (f.offers && f.offers.every((o: Data) => o.fit < 58)) hearts(s, 2, "wait", now, f.picks[0]);
      delete s.family;
      s.familyAt = now + Math.round((1.5 + 2.5 * dice(s, "next", f.no)) * HOUR);
      return true;
    }
    case "unwrap": {
      const mail = graph(s).mail,
        m = mail[Number(p[1])];
      if (!m || m.kind !== "gift") throw Error("MAIL");
      stock(s, m.g, m.n, true);
      mail.splice(Number(p[1]), 1);
      return true;
    }
    case "keep": {
      // A favourite can be kept back from visiting families.
      const c = resident(s, p[1]);
      if (c.mine) throw Error("ACTION");
      c.kept = !c.kept;
      if (c.kept) withdrawVisit(s, c.caseNo, now);
      return true;
    }
  }
  return false;
}
