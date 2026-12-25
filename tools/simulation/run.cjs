const fs = require("fs");
const seed = Number(process.argv[2] || 221226);
let rng = seed;
function random() {
  rng = (Math.imul(rng, 1664525) + 1013904223) >>> 0;
  return rng / 4294967296;
}
const load = new Function(
  "Math",
  // The list of goods a player can make is asked for constantly; the simulation remembers it.
  fs
    .readFileSync("server/runtime/main.js", "utf8")
    .replace("function reachable(", "function listGoods(") +
    `
const known = {};
function reachable(s, lvl) {
  const k = lvl + Object.keys(s.farm.posts).join();
  return (known[k] = known[k] || listGoods(s, lvl)).slice();
}` +
    "\nreturn {levels,begin,steps,change,price,testReceipt,evaluate,fits,upcoming,level,offers,effect,refresh,stored,barnRoom,goalNow,goalStat,clearCost,bedPrice,bedLimit,groundData,slotsOf,givesOf,handsBusy,starOf,goodsData,lifeData,tierLevel,houseFor,buildCost,groomed,feline,sexOf,kin,advised,breedOf,nestRoom,recipe,capacity,roomFor,homePrice,arrivals,tripCost,whoComes,cribs,wageOf,stamps,curePrice}",
);
const ctx = load(Object.assign(Object.create(Math), { random }));
const G = ctx.goodsData.goods,
  POSTS = ctx.goodsData.posts,
  ITEMS = Object.entries(ctx.groundData.catalog),
  MAPS = Object.entries(ctx.groundData.islands),
  L = ctx.lifeData;
// Which home these players choose: CHOOSE=match always the best one for the animal, CHOOSE=money always the most coins.
// Otherwise whoever stands first, which is by chance.
function chosenHome(list, usual) {
  const by = { match: (o) => o.fit * 1e4 + o.coins, money: (o) => o.coins * 1e3 + o.fit }[process.env.CHOOSE];
  if (!by || !list || !list.length) return usual;
  return list.reduce((best, o, i) => (by(o) > by(list[best]) ? i : best), 0);
}
// Looking after everyone: bowls, baths, coats, nails, vaccines, play, small events and families.
function looking(s, now, end) {
  const f = s.farm;
  let did = 0,
    games = 0;
  const act = (a, seconds) => {
    ctx.change(s, a, now);
    now += seconds;
    did++;
  };
  ctx.refresh(s, now);
  if (!s.bowls || (s.step !== 15 && !s.caseNo)) return [now, 0];
  const bowls = Object.keys(s.bowls);
  if (bowls.some((k) => s.bowls[k].k === "water" && s.bowls[k].n < 8))
    act("waterall", 2);
  for (const k of bowls) {
    const b = s.bowls[k];
    if (b.k !== "food" || b.n > 4 || now >= end) continue;
    let food = Object.keys(f.store).find(
      (g) =>
        f.store[g] &&
        L.meals[g] &&
        L.meals[g].kind === "food" &&
        L.meals[g].who === "any",
    );
    if (
      !food &&
      s.coins >= G.dryfood.cost * 8 &&
      ctx.barnRoom(s) - ctx.stored(s) >= 8
    ) {
      act("grocer:dryfood:8:" + G.dryfood.cost * 8, 5);
      food = "dryfood";
    }
    if (food) act("fill:" + k + ":" + food, 4);
  }
  ctx.refresh(s, now);
  clinic(s, now, end, act);
  for (const c of (s.residents || []).slice()) {
    if (c.partner || !c.life || now >= end) continue;
    for (const a of (c.asks || []).slice()) {
      if (now >= end) break;
      const id = ":" + c.caseNo;
      try {
        if (a === "dirty") act("bath" + id, 12);
        if (a === "hot") act("bath" + id, 12);
        if (a === "hair") act("clip" + id + ":natural", 10);
        if (a === "nails") act("nails" + id, 8);
        if (a === "teeth") act("teeth" + id, 14);
        if (a === "ears") act("ears" + id, 14);
        if (a === "vaccine") act("vax" + id, 4);
        if (a === "cold") act("warm" + id, 3);
        // A game with somebody full of energy is nice, not a duty: three in a visit.
        if (a === "zoom" && games++ < 3) {
          const toy = Object.keys(s.toys).find(
            (t) =>
              L.toys[t].who === "any" ||
              L.toys[t].who ===
                (c.caseNo % 40 && ctx.feline(c.caseNo) ? "cat" : "dog"),
          );
          if (toy) act("romp" + id + ":" + toy, 6);
        }
      } catch (e) {
        if (!/CLEAN|TASTE|WAIT|TIRED|GOODS/.test(e.message)) throw e;
      }
    }
  }
  ctx.refresh(s, now);
  if (s.event && now < end) {
    const how = L.events.find((e) => e.id === s.event.id).how.split(":");
    if (how[0] === "tap") while (s.event) act("event:" + s.event.no, 2);
    else if (how[0] === "good" && (f.store[how[1]] || 0) >= Number(how[2]))
      act("event:" + s.event.no, 3);
    else if (how[0] === "pick")
      act("event:" + s.event.no + ":" + Math.floor(random() * 2), 6);
    else if (["litter", "stray"].includes(how[0])) {
      try {
        act("event:" + s.event.no, 4);
      } catch (e) {
        if (!/CARE|NESTS|CRIBS/.test(e.message)) throw e;
      }
    }
  }
  now = dayWork(s, now, end, act);
  if (s.family && now < end) {
    const mine = (s.residents || []).filter((c) =>
      s.family.picks.includes(c.caseNo),
    );
    if (mine.length === s.family.picks.length && mine.every(ctx.groomed))
      act("adopt:" + s.family.no + ":" + chosenHome(s.family.offers, 0), 6);
  }
  // Thanks from happy families, once there is a day of them, and the gift for a new level.
  if (s.heart && now < end) {
    if (s.heart.jar >= 1 && s.heart.jar >= s.heart.day * 0.9) act("thanks:", 3);
    if (s.heart.paid < s.heart.top) act("heartgift:", 4);
  }
  if (now < end) passport(s, now, end, act);
  return [now, did];
}
// The vet's corner: things that last when there is plenty of money, a few of what is used up, and whoever is hurt.
function clinic(s, now, end, act) {
  const v = s.clinic,
    lvl = ctx.level(s.xp),
    K = L.clinic;
  if (!v || !v.first) return;
  for (const k in K.gear)
    if (!v.gear[k] && K.gear[k].level <= lvl && s.coins >= K.gear[k].price * (K.gear[k].price < 500 ? 1.5 : 2.5)) act(`buygear:${k}:${K.gear[k].price}`, 5);
  for (const k in K.stock)
    if (K.stock[k].level <= lvl && !v.stock[k] && s.coins >= ctx.curePrice(s, K.stock[k].price) * 12) act(`buycure:${k}:5:${ctx.curePrice(s, K.stock[k].price) * 5}`, 4);
  if (v.hurt && now < end) act("treat:" + v.hurt.no, 20);
}
// The health passport is something extra, for when there is time left.
function passport(s, now, end, act) {
  const v = s.clinic,
    lvl = ctx.level(s.xp),
    K = L.clinic;
  if (!v || !v.first) return;
  for (const c of s.residents || []) {
    if (c.partner || !c.life || !c.life.health || now >= end) continue;
    // Some players see to the passport, and only now and then.
    // Bought a microscope a moment ago: the stamps are different now.
    const st = ctx.stamps(s, c, now);
    if (random() > 0.25) continue;
    if (!st[1] && v.gear.stetho && v.gear.thermo) act("exam:" + c.caseNo, 25);
    if (!st[4] && K.stock.wormtab.level <= lvl) act("worm:" + c.caseNo, 6);
  }
}
// What each day brings: small jobs with the animals, finished tasks, the find of the day and the nursery.
function dayWork(s, now, end, act) {
  const f = s.farm,
    from = now,
    take = (a, seconds) => {
      act(a, seconds);
      now += seconds;
    };
  ctx.refresh(s, now);
  const open = s.today.list
    .filter((t) => !t.done)
    .concat(s.quick.filter((q) => q.i >= 0));
  for (const t of open) {
    const stat = L.today[t.i].stat;
    if (!stat.startsWith("groom:") || t.got >= t.n) continue;
    let left = t.n - t.got;
    for (const c of (s.residents || []).slice()) {
      if (left <= 0 || now >= end || c.partner || !c.life) continue;
      const id = ":" + c.caseNo,
        kind = stat.slice(6),
        fits = (w) =>
          w === "any" || w === (ctx.feline(c.caseNo) ? "cat" : "dog"),
        toy = Object.keys(s.toys).find((k) => fits(L.toys[k].who)),
        food = Object.keys(f.store).find(
          (k) =>
            f.store[k] &&
            L.meals[k] &&
            L.meals[k].kind === "food" &&
            fits(L.meals[k].who),
        );
      try {
        if (kind === "comb") take("comb" + id, 6);
        else if (kind === "bath" && c.life.coat < 70) take("bath" + id, 12);
        else if (kind === "nails" && c.life.nails >= 30) take("nails" + id, 8);
        else if (kind === "teeth" && c.life.health.teeth >= 30) take("teeth" + id, 14);
        else if (kind === "exam") take("exam" + id, 25);
        else if (kind === "pals") {
          const two = s.residents.filter((r) => !r.partner && r.life && r.life.energy >= 25);
          if (two.length < 2) continue;
          take("playdate:" + two[0].caseNo + "," + two[1].caseNo, 6);
          left--;
        } else if (kind === "tuck" && c.nap) take("tuck" + id, 3);
        else if (kind === "play" && toy) take("romp" + id + ":" + toy, 6);
        else if (kind === "feed" && food) take("feed" + id + ":" + food, 4);
        else continue;
        left--;
      } catch (e) {
        if (!/CLEAN|TASTE|WAIT|TIRED|GOODS|FULLUP|AWAKE|TREATS/.test(e.message))
          throw e;
      }
    }
  }
  ctx.refresh(s, now);
  s.today.list.forEach((t, i) => {
    if (!t.done && t.got >= t.n) take("today:" + i, 2);
  });
  s.quick.forEach((q, i) => {
    if (q.i >= 0 && q.got >= q.n) take("quick:" + i, 2);
  });
  if (s.tasks && s.tasks.events.length >= 3 && !s.tasks.claimed)
    take("daily", 2);
  if (s.tasks && s.tasks.days >= 5 && !s.tasks.bonus) take("weekly", 2);
  if (s.find) take("dig", 3);
  for (const x of s.nests.slice()) {
    if (x.pups && !x.seen) take("hello:" + x.no, 4);
    if (x.pups && x.out <= now) {
      try {
        take("wean:" + x.no, 4);
      } catch (e) {
        if (e.message !== "FULL") throw e;
      }
    }
  }
  if (
    ctx.level(s.xp) >= L.nest.level &&
    s.nests.length < ctx.nestRoom(s) &&
    now < end
  ) {
    ctx.refresh(s, now);
    const ready = (s.residents || []).filter(
      (c) =>
        !c.partner && c.life && !c.bar && ctx.cribs(s, ctx.feline(c.caseNo)),
    );
    // Something new for the book first, otherwise anyone who suits.
    const pairs = ready.flatMap((a) =>
      s.mates.list
        .map((m, i) => ({ a, m, i, new: ctx.recipe(ctx.breedOf(s, a), m.b) }))
        .filter(
          ({ m }) =>
            m.cat === ctx.feline(a.caseNo) &&
            m.sex !== ctx.sexOf(a) &&
            ctx.advised(ctx.breedOf(s, a), m.b),
        ),
    );
    const best =
      pairs.find((p) => p.new && !s.mixes[p.new]) ||
      // Most wait for a match and take someone else now and then.
      (Math.floor(now / 86400) % 4 === 0 ? pairs[0] : undefined);
    if (best && (f.store.wool || 0) >= 2 && (f.store.oats || 0) >= 4)
      take("pair:" + best.a.caseNo + ":m" + best.i, 8);
  }
  return Math.max(now, from);
}
// One round of daily work, with the same actions the player taps. Seconds are what a practised thumb needs.
function chores(s, now, end) {
  ctx.refresh(s, now);
  const f = s.farm,
    act = (a, seconds) => {
      ctx.change(s, a, now);
      now += seconds;
      did++;
    },
    have = (k) => f.store[k] || 0,
    room = () => ctx.barnRoom(s) - ctx.stored(s);
  let did = 0;
  const lvl = ctx.level(s.xp);
  let goal = ctx.goalNow(s);
  while (goal && goal.got >= goal.need) {
    act("goal:" + f.goal.i, 2);
    goal = ctx.goalNow(s);
  }
  ctx.goodsData.badges.forEach((b, i) => {
    const got = f.badges[i] || 0;
    if (got < 3 && ctx.goalStat(s, b.stat) >= b.n[got]) act("badge:" + i, 2);
  });
  // Deliver what is ready, best paid first.
  for (const c of s.residents || [])
    if (
      c.wish &&
      c.wish.at <= now &&
      (!c.wish.g || have(c.wish.g)) &&
      now < end
    )
      act("care:" + c.caseNo, 5);
  for (const g of f.guests.slice())
    if (have(g.want[0]) >= g.want[1] && now < end) act("guest:" + g.no, 3);
    // Whoever asks for something that never gets made hears no in the end, so that somebody else can come.
    else if (f.guestNo - g.no > 6 && now < end) act("sorry:" + g.no, 2);
  f.tickets.forEach((t, i) => {
    if (t.want && t.want.every((w) => have(w[0]) >= w[1]) && now < end)
      act("parcel:" + i, 4);
  });
  if (f.ferry && f.ferry.crates && f.ferry.leave > now) {
    f.ferry.crates.forEach((c, i) => {
      if (!c.done && have(c.g) >= c.n && now < end) act("crate:" + i, 3);
    });
    if (f.ferry.crates.every((c) => c.done)) act("sail", 3);
  }
  // Fetch what is finished.
  for (const k in f.posts) {
    const w = f.posts[k];
    if (now >= end) break;
    if (POSTS[k].gives) {
      if (
        w.next <= now &&
        have(POSTS[k].gives) < 14 + lvl / 2 &&
        room() >= ctx.givesOf(k, w)
      )
        act("take:" + k, 2);
    } else if (w.q.some((j) => j.end <= now) && room() >= 1)
      act("take:" + k, 2);
  }
  const ripe = f.beds.flatMap((b, i) => (b && b.end <= now ? [i] : []));
  if (ripe.length && room() >= 2 && now < end)
    act("reap:x:" + ripe.join(","), 2 + ripe.length * 0.4);
  const n = 1 + Math.floor(f.barn / 2);
  if (f.barn < 40 && ["plank", "nail", "paint"].every((k) => have(k) >= n))
    act("barn:0", 3);
  // Too full: the biggest pile goes to the fair.
  if (room() < 12) {
    const [k, n] = Object.entries(f.store)
      .filter((g) => G[g[0]].kind !== "special")
      .sort((a, b) => b[1] - a[1])[0];
    act("sell:" + k + ":" + Math.ceil(n / 2), 4);
  }
  // What is asked for, and what that needs.
  const want = {},
    ask = (k, n) => {
      want[k] = (want[k] || 0) + n;
    };
  for (const c of s.residents || []) if (c.wish && c.wish.g) ask(c.wish.g, 1);
  for (const g of f.guests) ask(...g.want);
  if (lvl >= L.nest.level && s.nests.length < ctx.nestRoom(s))
    for (const k in L.nest.needs) ask(k, L.nest.needs[k]);
  for (const t of f.tickets) if (t.want) t.want.forEach((w) => ask(...w));
  if (f.ferry && f.ferry.crates)
    for (const c of f.ferry.crates) if (!c.done) ask(c.g, c.n);
  for (const k in f.posts)
    if (!POSTS[k].gives) for (const j of f.posts[k].q) ask(j.g, -1);
  const aim = ctx.goodsData.goals[f.goal.i],
    [stat, thing] = aim ? aim.stat.split(":") : [];
  if (stat === "make" && G[thing].level <= lvl) ask(thing, have(thing) + 1);
  if (stat === "reap" && thing) ask(thing, have(thing) + 4);
  // What the goal asks for comes first, then what somebody in the yard is waiting for, and then the most advanced goods.
  // Without this the simple goods never got a turn, and both the goal and the three visitors stood still for months.
  const rank = {},
    first = (k) => rank[k] || 0;
  for (const g of f.guests) rank[g.want[0]] = 1;
  if (stat === "make" || stat === "reap") rank[thing] = 2;
  const made = Object.keys(want)
    .filter((k) => G[k].kind === "made")
    .sort((a, b) => first(b) - first(a) || G[b].level - G[a].level);
  for (let i = 0; i < made.length; i++) {
    const k = made[i],
      g = G[k];
    let missing = want[k] - have(k);
    for (; missing > 0; missing--) {
      // Any station of the kind with a free place.
      const at = ["", "2", "3"]
          .map((n) => g.from + n)
          .find((p) => {
            const w = f.posts[p];
            return (
              w &&
              w.open <= now &&
              w.q.filter((j) => j.end > now).length < ctx.slotsOf(w) &&
              w.q.length < ctx.slotsOf(w) + 6
            );
          }),
        free = !!at,
        ready = Object.keys(g.needs).every((r) => have(r) >= g.needs[r]);
      if (free && ready && now < end) act("make:" + k + ":" + at, 3);
      else
        for (const r in g.needs) {
          ask(r, g.needs[r]);
          rank[r] = Math.max(first(r), first(k));
          if (G[r].kind === "made" && !made.includes(r)) made.splice(first(r) ? i + 1 : made.length, 0, r);
        }
    }
  }
  const empty = f.beds.flatMap((b, i) => (b === 0 ? [i] : []));
  if (empty.length && now < end) {
    const growing = {};
    for (const b of f.beds) if (b) growing[b.g] = (growing[b.g] || 0) + 2;
    const crops = Object.keys(want)
      .filter((k) => G[k].kind === "crop")
      .map((k) => [k, want[k] - have(k) - (growing[k] || 0)])
      .filter((c) => c[1] > 0)
      .sort((a, b) => first(b[0]) - first(a[0]) || G[a[0]].time - G[b[0]].time);
    const plan = {};
    for (const [k, n] of crops)
      for (let i = 0; i < n && empty.length; i += 2)
        (plan[k] ??= []).push(empty.pop());
    if (empty.length && room() > 20) {
      const all = Object.keys(G).filter(
        (k) => G[k].kind === "crop" && G[k].level <= lvl,
      );
      plan[all[Math.floor(random() * all.length)]] ??= empty.splice(0);
    }
    for (const k in plan)
      if (s.coins >= G[k].cost * plan[k].length)
        act("sow:" + k + ":" + plan[k].join(","), 2 + plan[k].length * 0.4);
  }
  // The next goal may be to decorate or build storage.
  const next = ctx.goodsData.goals[f.goal.i];
  if (next && next.stat === "decor") {
    const [k, i] = ITEMS.filter(([, i]) => !i.gems && i.level <= lvl).sort(
      (a, b) => a[1].price - b[1].price,
    )[0];
    if (s.step === 15 && s.coins >= i.price * 2)
      act("get:" + k + ":" + i.price, 8);
  }
  // Things only a goal makes these players do.
  const pet = (s.residents || []).find((c) => c.life && !c.partner),
    thing_ = next ? next.stat : "",
    cheapest = (list) =>
      Object.entries(list)
        .filter(([, i]) => !i.gems && !i.feast && i.level <= lvl && i.price)
        .sort((a, b) => a[1].price - b[1].price);
  if (s.step === 15 && thing_ === "clear") {
    const i = ctx.groundData.wild.findIndex(
        (w, i) =>
          !s.cleared[i] &&
          lvl >= ctx.groundData.zones[w[3]][0] &&
          s.coins >= ctx.clearCost(w[3]) * 2,
      ),
      w = ctx.groundData.wild[i];
    if (w) act("clear:" + i + ":" + ctx.clearCost(w[3]), 5);
  }
  if (thing_ === "toys") {
    const t = cheapest(L.toys).find(([k]) => !s.toys[k]);
    if (t && s.coins >= t[1].price * 2)
      act("buytoy:" + t[0] + ":" + t[1].price, 6);
  }
  if (thing_ === "dress" && pet) {
    const w = cheapest(L.wear)[0];
    if (!s.closet[w[0]] && s.coins >= w[1].price * 2)
      act("buywear:" + w[0] + ":" + w[1].price, 6);
    if (s.closet[w[0]] && !pet.life.wear[w[1].slot]) {
      act("wear:" + pet.caseNo + ":" + w[1].slot + ":" + w[0], 5);
      act("wear:" + pet.caseNo + ":" + w[1].slot + ":", 3);
    }
  }
  if (thing_ === "groom:comb" && pet && !(now - pet.life.combed < 4 * 3600))
    act("comb:" + pet.caseNo, 6);
  if (thing_ === "groom:bath" && pet && (pet.life.coat < 70 || pet.life.temp < 60))
    act("bath:" + pet.caseNo, 12);
  // The main house is saved for first; small things may still be bought on the way.
  const hq_ = L.house[s.house],
    saved =
      hq_ && hq_.level <= lvl && !s.jobs.some((j) => j.id === 0) ? hq_.cost : 0,
    spare = (cost) => s.coins >= cost * 1.3 + (cost > saved * 0.08 ? saved : 0);
  // New workshops and beds come before other shopping.
  for (const k in POSTS)
    if (
      !f.posts[k] &&
      lvl >= POSTS[k].level &&
      (POSTS[k].of ? spare(POSTS[k].cost) : s.coins >= POSTS[k].cost) &&
      (!POSTS[k].of || s.step === 15)
    )
      act("station:" + k + ":" + POSTS[k].cost, 8);
  // A star when a builder is free: the cheapest first.
  if (s.step === 15) {
    const next = Object.keys(f.posts)
      .filter((k) => !f.posts[k].up && !(f.posts[k].open > now))
      .map((k) => [k, POSTS[k].stars[ctx.starOf(f.posts[k]) - 1]])
      .filter(([, n]) => n && n[0] <= lvl)
      .sort((a, b) => a[1][1] - b[1][1])[0];
    if (
      next &&
      spare(next[1][1]) &&
      ctx.handsBusy(s) < s.crew.length - (random() < 0.7 ? 1 : 0)
    )
      act("star:" + next[0] + ":" + next[1][1], 6);
    if (thing_ === "painted" && s.built[2] && s.coins > 60 + 12 * lvl)
      act("style:2:" + (1 + Math.floor(random() * 6)) + ":2:0", 10);
  }
  if (f.beds.length < ctx.bedLimit(lvl)) {
    const cost = ctx.bedPrice(f.beds.length);
    if (s.coins >= cost * 2) act("newbed:" + cost, 5);
  }
  return [now, did];
}
const { summary, HEAD, groups } = require("./merge.cjs");
const out = [HEAD];
const rounds = Number(process.argv[3] || 10000);
// One scenario per process keeps runs independent and repeatable. See tools/simulate.sh.
const only = process.argv[4];
// Optional: one group of players, so that a scenario can be shared between processes.
const part = process.argv[5];
// Optional: SLICE=2/8 takes every eighth account of the group and writes its raw numbers, for merge.cjs.
const [slice, slices] = (process.env.SLICE || "0/1").split("/").map(Number);
// Fewer days give the same first weeks, account for account.
const days = Number(process.env.DAYS || 90);
for (const [scenario, cost, income, time] of [
  ["base", 1, 1, 1],
  ["cheap", 0.75, 1, 1],
  ["costly", 1.25, 1, 1],
  ["low", 1, 0.75, 1],
  ["high", 1, 1.25, 1],
  ["brief", 1, 1, 0.75],
  ["long", 1, 1, 1.25],
]) {
  if (only && only !== scenario) continue;
  const rows = groups.map(() => ({}));
  for (let u = 0; u < rounds; u++) {
    if (part && u % 6 !== Number(part)) continue;
    if (Math.floor(u / 6) % slices !== slice) continue;
    // Every account has its own dice, whoever runs it.
    rng = (seed ^ Math.imul(u + 1, 2654435761)) >>> 0;
    let g = u % 6,
      s = ctx.begin("local-" + u),
      start = 1700000000,
      full = 0,
      stuck = 0,
      bought = 0,
      tasks = 0,
      spend = 0,
      build = 0,
      last = 0,
      wait = [],
      net = 0,
      work = 0,
      decor = 0,
      beds = 0,
      trips = 0,
      wages = 0,
      crew = 0,
      poor = 0;
    const metric = (k, v) => (rows[g][k] ??= []).push(v);
    ctx.change(s, "skip", start);
    let next = 2;
    if (g === 5)
      ctx.testReceipt(s, {
        id: "local-1",
        owner: s.animal,
        environment: "local",
        amount: 30,
        status: "verified",
      });
    const marks = [],
      filled = [];
    // Coins and experience a day gives at each level, so that prices can be read as days of income.
    const bands = {};
    for (let day = 0; day < days; day++) {
      if ([1, 7, 30, 90, 180, 365, 540, 730].includes(day))
        marks.push([day, ctx.level(s.xp)]);
      // Never without a way on: fewer than thirty coins and nothing ripe, stored or waiting.
      const from = [ctx.level(s.xp), net, s.xp];
      if (s.coins < 30 && !ctx.stored(s) && s.farm.beds.every((b) => !b))
        poor++;
      let count = [
        1,
        3,
        8,
        day % 7 >= 5 ? 3 : 0,
        day < 3 || day > 75 ? 3 : 0,
        3,
      ][g];
      for (let visit = 0; visit < count; visit++) {
        let now = start + 86400 * day + visit * 5400;
        if (random() < 0.09) continue;
        // Three minutes for a short visit, seven for the others.
        const end = now + (g === 0 ? 180 : 420) * time;
        // Those on the pier first. The crew does most of the check-ins, but one is often kept for the full story.
        ctx.refresh(s, now);
        while (
          s.step === 15 &&
          s.album.length + (s.residents || []).length >= 10 &&
          s.pier.n > 0 &&
          ctx.fits(s, ctx.upcoming(s)) &&
          random() < 0.8
        ) {
          ctx.change(s, "welcome", now);
          crew++;
          now += 5;
          ctx.refresh(s, now);
        }
        let chore = 0;
        for (let action = 0; now < end; action++) {
          // Daily work first, then a step in a story, then a look around again.
          if (action % 3 === 0) {
            const before = s.coins;
            [now, chore] = looking(s, now, end);
            const more = chores(s, now, end);
            now = more[0];
            chore += more[1];
            work += chore;
            net += Math.max(0, s.coins - before);
          }
          if (now >= end) break;
          ctx.evaluate(s, now);
          if (s.step === 10 && s.plan && s.next > now && !s.offered) {
            // Visits take time. Leave this pet on the yard and help another one.
            ctx.change(s, "harbor", now);
          }
          if (s.step === 9 && s.until > now) ctx.change(s, "harbor", now);
          if (s.step === 15) {
            for (const j of s.jobs.slice()) {
              const fee = ctx.price(j.end - now);
              if (fee === 0 || (g === 5 && fee <= s.gems)) {
                ctx.change(s, "finish:" + fee + ":" + j.id, now);
                spend += fee;
                if (j.id === 3 && !build) build = s.album.length;
              }
            }
            const lvl = ctx.level(s.xp),
              hq = L.house[s.house];
            // The main house first, then more hands, then the cheapest building that is allowed.
            L.workers.forEach((w, i) => {
              if (
                !s.crew.includes(i) &&
                !w.gems &&
                w.level <= lvl &&
                s.coins >= w.price * 1.2
              )
                ctx.change(s, "hire:" + i + ":" + w.price, now);
            });
            // Whoever has hired help asks them in when the wage is small change.
            L.workers.forEach((w, i) => {
              const x = s.shifts[i];
              if (
                w.most &&
                s.crew.includes(i) &&
                (!x || (x.over && x.day !== Math.floor(now / 86400))) &&
                s.coins >= ctx.wageOf(s, i) * 6
              ) {
                wages += ctx.wageOf(s, i);
                ctx.change(s, "shift:" + i + ":" + ctx.wageOf(s, i), now);
              }
            });
            let saving = 0;
            if (hq && hq.level <= lvl && !s.jobs.some((j) => j.id === 0)) {
              if (s.coins >= hq.cost + 60 && ctx.handsBusy(s) < s.crew.length)
                ctx.change(s, "house:" + hq.cost, now);
              else saving = hq.cost;
            }
            if (ctx.handsBusy(s) < s.crew.length) {
              // What the goal asks for first, then the cheapest that leaves enough for the main house.
              const aim = ctx.goodsData.goals[s.farm.goal.i],
                asked = aim ? aim.stat.split(":") : [],
                wanted = (l) =>
                  asked[0] === "built" && Number(asked[1]) === l.id ? 0 : 1;
              const item = ctx.levels
                .filter((l) => l.cost && !s.jobs.some((j) => j.id === l.id))
                .map((l) => ({ id: l.id, tier: (s.built[l.id] || 0) + 1 }))
                .filter(
                  (l) =>
                    l.tier < 7 &&
                    ctx.tierLevel(l.id, l.tier) <= lvl &&
                    ctx.houseFor(l.id, l.tier) <= s.house,
                )
                .map((l) => ({ ...l, cost: ctx.buildCost(l.id, l.tier) }))
                .filter(
                  (l) =>
                    s.coins >=
                    Math.max(l.cost, l.cost * cost) +
                      60 +
                      (l.tier > 1 ? saving : 0),
                )
                .sort((a, b) => wanted(a) - wanted(b) || a.cost - b.cost)[0];
              const real = item ? Math.round(item.cost * cost) : 0,
                keep = (saving && item && item.tier > 1 ? saving : 0) + 60;
              if (item && s.coins >= Math.max(real, item.cost) + keep) {
                s.coins += item.cost - real;
                ctx.change(s, "build:" + item.id, now);
                bought++;
              }
            }
            // Another dog or cat house while the level has room for more animals.
            const room = ctx.capacity(s);
            if (room.dog + room.cat + room.any < ctx.roomFor(lvl)) {
              const kind = room.dog <= room.cat ? "doghouse" : "cathouse",
                price = ctx.homePrice(s, kind);
              if (
                ctx.groundData.catalog[kind].level <= lvl &&
                s.coins > price * 1.5 + 60
              )
                try {
                  ctx.change(s, "get:" + kind + ":" + price, now);
                  s.ground.decor.push([kind, 0, 0, 0]);
                  beds++;
                } catch (e) {
                  if (e.message !== "LIMIT") throw e;
                }
            }
            // A twentieth of what is left may go to something beautiful, and stumps are cleared.
            if (action % 4 === 0) {
              const nice = ITEMS.filter(
                ([k, i]) =>
                  !ctx.lifeData.homes[k] &&
                  !i.gems &&
                  !i.feast &&
                  i.level <= lvl &&
                  i.price <= s.coins / (saving ? 60 : 20),
              );
              if (nice.length) {
                const [k, i] = nice[Math.floor(random() * nice.length)];
                // The shed holds a set number of each thing.
                try {
                  ctx.change(s, "get:" + k + ":" + ctx.homePrice(s, k), now);
                  decor++;
                } catch (e) {
                  if (e.message !== "LIMIT") throw e;
                }
                now += 10;
              }
              const map = MAPS.find(
                ([k, m]) =>
                  m[3] &&
                  !ctx.groundData.seasons.includes(k) &&
                  !(s.maps || []).includes(k) &&
                  m[2] <= lvl,
              );
              if (map && s.coins > map[1][3] * 3 + saving * 0.5)
                ctx.change(s, "map:" + map[0] + ":" + map[1][3], now);
            }
            // Hourly tasks saved while away. Each takes about a minute.
            ctx.offers(s, now);
            if (s.offers && s.offers.length && g !== 0) {
              ctx.change(s, "offer:" + s.offers[0].hour, now);
              tasks++;
              now += 60;
              continue;
            }
            const list = s.residents || [];
            const due = list.find(
              (c) =>
                !(c.step === 10 && c.plan && c.next > now) &&
                !(c.step === 9 && c.until > now),
            );
            if (due) ctx.change(s, "open:" + due.caseNo, now);
            else if (
              (ctx.arrivals(s, now), s.pier.n > 0) &&
              (ctx.fits(s, ctx.upcoming(s)) || !list.some((c) => c.partner))
            ) {
              if (last) wait.push(now - last);
              s.coins = Math.max(0, s.coins + 60 - Math.round(60 * cost));
              ctx.change(s, "next", now);
            } else {
              // Room, but nobody on the pier: sometimes the van goes out for someone.
              const who = ["dog", "cat", "any"][Math.floor(random() * 3)];
              if (
                !s.pier.n &&
                !s.trip &&
                lvl >= ctx.lifeData.arrivals.trip.level &&
                ctx.whoComes(s, who) &&
                s.coins > ctx.tripCost(s, who) * 8
              ) {
                ctx.change(s, "trip:" + who + ":" + ctx.tripCost(s, who), now);
                trips++;
              }
              if (!list.length && s.pier.n) stuck++;
              full++;
              // Nothing to do in the stories: wait half a minute with the daily work, then leave.
              if (!chore) break;
              now += 20;
              action = 2;
              continue;
            }
            now += 9;
            continue;
          }
          if (
            s.step >= 10 &&
            [1, 2, 4].concat(s.plan ? [5] : []).some((i) => s.needs[i] < 60)
          )
            ctx.change(s, "tend", now);
          const options = ctx.steps[s.step],
            which =
              s.caseNo % 10 === 3 && s.step === 12
                ? 0
                : s.step === 12
                  ? chosenHome(s.suitors, Math.floor(random() * options.length))
                  : Math.floor(random() * options.length);
          const before = s.coins,
            step = s.step;
          ctx.change(s, options[which], now);
          if (step === 13) {
            s.coins += Math.round((income - 1) * (s.coins - before));
            last = now;
          }
          net += s.coins - before;
          if (s.xp >= ctx.levels[next - 1]?.xp) {
            metric("days_level_" + next, day + 1);
            next++;
          }
          now += 18;
        }
      }
      // How full the houses are, evening after evening.
      if (s.places && day > 6)
        filled.push((100 * s.places.used) / Math.max(1, s.places.total));
      const b = (bands[Math.floor(from[0] / 10) * 10] ??= [0, 0, 0]);
      b[0]++;
      b[1] += net - from[1];
      b[2] += s.xp - from[2];
    }
    for (const b in bands)
      if (bands[b][0] > 2) {
        metric("income_level_" + b, Math.round(bands[b][1] / bands[b][0]));
        metric("xp_level_" + b, Math.round(bands[b][2] / bands[b][0]));
        metric("days_level_band_" + b, bands[b][0]);
      }
    metric("net_after_intro", net);
    metric("full_center_visits", full);
    metric("stuck_visits", stuck);
    metric("rooms_built", bought);
    metric("hourly_tasks", tasks);
    metric("level_last_day", ctx.level(s.xp));
    metric("daily_work_actions", work);
    metric("storage", ctx.barnRoom(s));
    metric("goal", s.farm.goal.i);
    metric(
      "upgrades",
      Object.values(s.built).reduce((n, t) => n + Math.max(0, t - 1), 0),
    );
    metric("decor_bought", decor);
    metric("houses_bought", beds);
    metric("rescue_trips", trips);
    metric("wages", wages);
    metric("crew_checkins", crew);
    metric("animals_at_home", (s.residents || []).length);
    metric("places", s.places.total);
    filled.sort((a, b) => a - b);
    metric("filled_percent", Math.round(filled[filled.length >> 1]));
    metric("stars", ctx.goalStat(s, "stars"));
    metric("extra_stations", ctx.goalStat(s, "twins"));
    metric("islands", (s.maps || []).length);
    metric("placements", s.album.length);
    metric("house", s.house);
    metric("heart_level", s.heart.level);
    metric("hearts", s.heart.n);
    metric("thanks_coins", s.heart.sum);
    metric("happy_homes_percent", Math.round((100 * s.heart.good) / Math.max(1, s.heart.homes)));
    metric("adopted_by_families", s.farm.stats.adopted || 0);
    metric("events_solved", s.farm.stats.event || 0);
    metric("poor_days", poor);
    for (const k of ["today", "quick", "dig", "litter", "mix", "grown"])
      metric(k, s.farm.stats[k] || 0);
    metric("gems_free", s.gems + spend);
    metric("gems_spent", spend);
    metric("coins", s.coins);
    for (const [d, l] of marks) metric("level_day_" + d, l);
    metric("gems", s.gems);
    metric(
      "seconds_to_intake",
      wait.length ? Math.round(wait.reduce((a, b) => a + b) / wait.length) : 0,
    );
    if (build) metric("placements_before_dog_room", build);
  }
  if (process.env.SLICE) {
    fs.writeFileSync(process.env.CSV, JSON.stringify(rows));
    continue;
  }
  summary(out, rows, seed, scenario);
  fs.writeFileSync(
    process.env.CSV || "docs/economy.csv",
    out.join("\n") + "\n",
  );
  console.log(scenario, rounds);
}
