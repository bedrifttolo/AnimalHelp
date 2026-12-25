// The daily work of the shelter: garden beds, workshops, storage, parcels, ferry, visitors, wishes,
// goals and badges. Everything is a pure function of the stored state and the server clock, so
// looking at the shelter never changes what a later action will find.
const has = (o: Data, k: string) => Object.prototype.hasOwnProperty.call(o, k);
// 32-bit multiplication, the same in every script engine.
const times = (a: number, b: number) =>
  ((a & 65535) * b + ((((a >>> 16) * b) & 65535) << 16)) | 0;
// Same seed and same words always give the same number from 0 up to 1.
function dice(s: Data, ...words: any[]): number {
  let h = 2166136261;
  const text = s.farm.seed + "|" + words.join("|");
  for (let i = 0; i < text.length; i++)
    h = times(h ^ text.charCodeAt(i), 16777619);
  h = times(h ^ (h >>> 15), 2246822507);
  h = times(h ^ (h >>> 13), 3266489909);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}
function rush(left: number) {
  return left <= 0 ? 0 : Math.max(1, Math.ceil(Math.sqrt(left / 60) / 1.6));
}
function count(s: Data, stat: string, n = 1) {
  const all = s.farm.stats;
  all[stat] = (all[stat] || 0) + n;
}
function barnRoom(s: Data) {
  return 60 + 20 * s.farm.barn + 25 * ((s.house || 1) - 1);
}
function stored(s: Data) {
  let n = 0;
  for (const k in s.farm.store)
    if (goodsData.goods[k].kind !== "special") n += s.farm.store[k];
  return n;
}
// Harvest needs room. Small thanks and refunds may go over, so nothing is ever lost.
function stock(s: Data, k: string, n: number, force = false) {
  if (!force && n > 0 && stored(s) + n > barnRoom(s)) throw Error("STORAGE");
  const left = (s.farm.store[k] || 0) + n;
  if (left < 0) throw Error("GOODS");
  if (left) s.farm.store[k] = left;
  else delete s.farm.store[k];
}
// Now and then a plank, a nail or a tin of paint turns up. They make the storage bigger.
function luck(s: Data, what: string) {
  const f = s.farm;
  f.rolls = (f.rolls || 0) + 1;
  if (dice(s, "luck", f.rolls) > (themed(s, 6) ? 0.18 : 0.09)) return;
  const k = ["plank", "nail", "paint"][Math.floor(dice(s, what, f.rolls) * 3)];
  stock(s, k, 1, true);
  f.found = { k: k, n: f.rolls };
}
// Experience grows slower than price, so late goods fill the purse and stories still carry the level.
function worth(sum: number) {
  return sum <= 20 ? sum : 20 * Math.pow(sum / 20, 0.5);
}
function fairPrice(value: number, n: number) {
  return Math.max(1, Math.floor((value * n * 4) / 10));
}
function bedLimit(lvl: number) {
  return Math.min(goodsData.beds.most, 3 + lvl);
}
function bedPrice(n: number) {
  return 15 + 12 * (n - goodsData.beds.start) * (n - goodsData.beds.start + 1);
}
// Where a new station would like to stand. More beds continue on the western side of the garden.
function wanted(id: string): number[] {
  return id.charAt(0) === "f"
    ? groundData.beds[Number(id.slice(1))] || [-28, 4]
    : /^w_(dish|tank)/.test(id)
      ? [Number(id.slice(6)) - 5, 6]
      : groundData.stand[id.slice(2).replace(/[23]$/, "")] || [-16, 0];
}
// "oven2" is a second oven: it makes what the first one makes.
const baseOf = (k: string): string => goodsData.posts[k].of || k;
const starOf = (w: Data): number => w.star || 1;
// Stars make a station quicker and roomier, and finer buildings lend it a hand.
function pace(s: Data, k: string): number {
  let help = 0;
  for (const id of goodsData.help[baseOf(k)])
    if (s.built[id]) help += s.built[id] - 1;
  return goodsData.star.speed[starOf(s.farm.posts[k]) - 1] * (1 - help / 100);
}
const slotsOf = (w: Data): number =>
  w.slots + goodsData.star.slots[starOf(w) - 1];
const givesOf = (k: string, w: Data): number =>
  goodsData.posts[k].amount + goodsData.star.more[starOf(w) - 1];
// The builders put up houses and improve stations. Everyone does one thing at a time.
function handsBusy(s: Data): number {
  let n = s.jobs.length;
  for (const k in s.farm ? s.farm.posts : {}) if (s.farm.posts[k].up) n++;
  return n;
}
// How far a place has come, for the finer paints.
function stageOf(s: Data, key: string): number {
  if (/^w_(orders|barn)$/.test(key) || /^h[0-4]$/.test(key))
    return Math.min(5, 1 + Math.floor((s.house || 1) / 2));
  if (/^w_/.test(key))
    return has(s.farm.posts, key.slice(2))
      ? starOf(s.farm.posts[key.slice(2)])
      : 0;
  return has(s.built, key) ? s.built[key] : 0;
}
function stationSize(id: string): number[] {
  const k = id.slice(2);
  if (id.charAt(0) === "f") return [2, 2];
  if (/^(dish|tank)/.test(k)) return [1, 1];
  if (goodsData.fixed[k]) return goodsData.fixed[k].slice(3);
  return [goodsData.posts[k].w, goodsData.posts[k].d];
}
function stations(s: Data): string[] {
  const list = ["w_orders", "w_barn"];
  for (let i = 0; i < s.farm.beds.length; i++) list.push("f" + i);
  for (const k in s.farm.posts) list.push("w_" + k);
  for (const k in s.bowls || {}) list.push(k);
  return list;
}
// Every station has a place. A new one stands where the player asked, or on the nearest free ground.
function settleStations(s: Data) {
  for (const id of stations(s))
    if (!s.ground.spots[id]) {
      const want = wanted(id),
        size = stationSize(id);
      s.ground.spots[id] = freeSpot(
        s.ground,
        level(s.xp),
        size[0],
        size[1],
        want[0],
        want[1],
        s.cleared,
      );
    }
}
function farm(s: Data, now: number) {
  if (!s.farm)
    s.farm = {
      seed: String(s.animal).split("/")[0],
      store: { carrot: 6 },
      beds: [0, 0, 0, 0],
      posts: { pot: { q: [], slots: 2, open: 0 } },
      barn: 0,
      stats: {},
      tickets: [],
      goal: { i: 0, from: 0 },
      badges: {},
      guests: [],
      guestAt: now + 60,
      guestNo: 0,
      rolls: 0,
    };
  const f = s.farm,
    lvl = level(s.xp);
  // Goals were added in between. Everyone goes on with the goal they had.
  if (f.goal.v !== 3) {
    const had = f.goal.v || 1;
    let left = f.goal.i,
      i = 0;
    if (left || Object.keys(f.stats).length)
      for (; i < goodsData.goals.length; i++)
        if (!(goodsData.goals[i].new >= had) && left-- === 0) break;
    f.goal.i = i;
    f.goal.v = 3;
  }
  // A star that was being earned is there now.
  for (const k in f.posts) {
    const w = f.posts[k];
    if (w.up && w.up <= now) {
      delete w.up;
      w.star = starOf(w) + 1;
      award(s, 15 * w.star * w.star);
    }
  }
  settleStations(s);
  wild(s);
  // Parcels: more places on the board as the shelter grows.
  const places = Math.min(9, 3 + Math.floor(lvl / 3));
  while (f.tickets.length < places) f.tickets.push({ no: 0, ready: 0 });
  f.tickets.forEach((t: Data, i: number) => {
    if (!t.want && t.ready <= now) writeTicket(s, t, i, lvl);
  });
  // Visitors come every ten minutes and wait. Three at most, so nobody queues in vain.
  while (f.guests.length < 3 && f.guestAt <= now) {
    f.guests.push(writeGuest(s, f.guestNo++, lvl));
    f.guestAt = Math.max(f.guestAt + 600, now - 1200);
  }
  if (f.guests.length >= 3 && f.guestAt <= now) f.guestAt = now + 300;
  ferry(s, now, lvl);
  wishes(s, now, lvl);
  f.room = barnRoom(s);
  f.used = stored(s);
}
// What the player can make or gather right now.
function reachable(s: Data, lvl: number): string[] {
  return Object.keys(goodsData.goods).filter((k) => {
    const g = goodsData.goods[k];
    if (g.kind === "special" || g.kind === "bought" || g.level > lvl)
      return false;
    if (g.from && !(s.farm.posts[g.from] && s.farm.posts[g.from].open !== -1))
      return false;
    for (const i in g.needs || {})
      if (
        goodsData.goods[i].level > lvl ||
        (goodsData.goods[i].from && !s.farm.posts[goodsData.goods[i].from])
      )
        return false;
    return true;
  });
}
function pickGoods(s: Data, lvl: number, kinds: number, ...tag: any[]) {
  // Newer goods come up a little more often, so there is always a use for what just opened.
  const pool = reachable(s, lvl).sort(
      (a, b) => goodsData.goods[b].level - goodsData.goods[a].level,
    ),
    want: any[][] = [];
  for (let i = 0; i < kinds && pool.length; i++) {
    const at = Math.floor(Math.pow(dice(s, ...tag, i), 1.35) * pool.length),
      k = pool.splice(at, 1)[0],
      g = goodsData.goods[k],
      most =
        g.kind === "made"
          ? 1 + Math.min(3, Math.floor(lvl / 9))
          : 3 + Math.min(7, Math.floor(lvl / 4));
    want.push([k, 1 + Math.floor(dice(s, ...tag, "n", i) * most)]);
  }
  return want;
}
const sumOf = (want: any[][]) =>
  want.reduce((t, w) => t + goodsData.goods[w[0]].value * w[1], 0);
function writeTicket(s: Data, t: Data, i: number, lvl: number) {
  const kinds =
    1 + Math.floor(dice(s, "kinds", i, t.no) * (lvl < 3 ? 1 : lvl < 8 ? 2 : 3));
  t.want = pickGoods(s, lvl, kinds, "ticket", i, t.no);
  const sum = sumOf(t.want);
  t.coins = Math.round(sum * (1.15 + dice(s, "coins", i, t.no) * 0.3)) + 6;
  t.xp = Math.round(worth(sum) * 0.16) + 4;
  t.who = Math.floor(dice(s, "who", i, t.no) * 60);
}
function writeGuest(s: Data, no: number, lvl: number) {
  const want = pickGoods(s, lvl, 1, "guest", no)[0],
    sum = sumOf([want]),
    all = goodsData.guests.length;
  // Never the same face twice at once.
  let who = Math.floor(dice(s, "face", no) * all);
  for (let i = 0; i < all; i++)
    if ((s.farm.guests || []).some((g: Data) => g.who === who))
      who = (who + 1) % all;
  return {
    no: no,
    who: who,
    want: want,
    coins: Math.round(sum * (1.0 + dice(s, "tip", no) * 0.7)) + 4,
    xp: Math.round(worth(sum) * 0.1) + 3,
  };
}
// The ferry docks from level 9. Ten hours to fill it, two hours until the next.
function ferry(s: Data, now: number, lvl: number) {
  const f = s.farm;
  if (lvl < 9) return;
  if (!f.ferry) f.ferry = { no: 0, at: now, leave: 0 };
  const b = f.ferry;
  if (b.leave && b.leave <= now) {
    b.no++;
    b.at = Math.max(b.leave + 7200, now - 1);
    b.leave = 0;
    delete b.crates;
  }
  if (!b.leave && b.at <= now) {
    const kinds = lvl < 16 ? 2 : 3,
      want = pickGoods(s, lvl, kinds, "ferry", b.no);
    b.crates = [];
    want.forEach((w, i) => {
      const n = 2 + Math.floor(dice(s, "crates", b.no, i) * 2);
      for (let j = 0; j < n; j++)
        b.crates.push({ g: w[0], n: w[1], done: false });
    });
    let sum = 0;
    for (const c of b.crates) sum += goodsData.goods[c.g].value * c.n;
    b.coins = Math.round(sum * 0.5) + 20;
    b.xp = Math.round(worth(sum) * 0.08) + 10;
    b.leave = now + 36000;
  }
}
// A few animals wish for something at a time, however many live here. Whoever has waited longest is next.
function wishes(s: Data, now: number, lvl: number) {
  const all = (s.residents || []).slice();
  let open = all.filter((c: Data) => c.wish && !c.partner).length;
  all.sort((a: Data, b: Data) => (a.wishAt || 0) - (b.wishAt || 0));
  for (const c of all)
    if (c.partner) delete c.wish;
    else if (!c.wish && open < 6 + Math.floor(lvl / 15)) {
      wishFor(s, c, now, lvl);
      open++;
    }
}
// One wish at a time for each animal on the grounds. Never urgent, never a loss.
function wishFor(s: Data, c: Data, now: number, lvl: number) {
  c.wishes = c.wishes || 0;
  const cat = feline(c.caseNo),
    able = reachable(s, lvl),
    options: any[] = [];
  for (const k in goodsData.wishes) {
    const list = goodsData.wishes[k][cat ? "cat" : "dog"].filter(
      (g: string) => able.indexOf(g) >= 0,
    );
    if (["cuddle", "play"].indexOf(k) >= 0) options.push([k, ""]);
    else if (list.length)
      options.push(
        [
          k,
          list[Math.floor(dice(s, "gift", c.caseNo, c.wishes) * list.length)],
        ],
        [k, list[list.length - 1]],
      );
  }
  const o =
    options[Math.floor(dice(s, "wish", c.caseNo, c.wishes) * options.length)];
  c.wish = { k: o[0], g: o[1], at: c.wishAt || now };
}
function care(s: Data, caseNo: number, now: number) {
  for (const c of s.residents || [])
    if (c.caseNo === caseNo) {
      if (!c.wish || c.wish.at > now) throw Error("WAIT");
      const w = goodsData.wishes[c.wish.k];
      let sum = 0;
      if (c.wish.g) {
        stock(s, c.wish.g, -1);
        sum = goodsData.goods[c.wish.g].value;
      }
      c.needs[w.need] = Math.min(100, c.needs[w.need] + w.gain);
      c.needs[3] = Math.min(100, c.needs[3] + 2);
      c.tended = c.evaluated = now;
      if (c.step === 9 && c.until > now) c.until -= sooner(c.until - now);
      award(s, 3 + Math.round(worth(sum) * 0.2));
      if (sum)
        credit(
          s,
          "care:" + c.animal + ":" + c.wishes,
          Math.round(sum * 0.9) + 2,
          now,
        );
      count(s, "care");
      count(s, "wish:" + c.wish.k);
      luck(s, "care");
      c.wishes++;
      c.wishAt = now + w.wait;
      delete c.wish;
      return;
    }
  throw Error("ACTION");
}
function goalStat(s: Data, stat: string): number {
  const f = s.farm,
    part = stat.split(":");
  if (part[0] === "built") {
    if (part[1]) return s.built[part[1]] ? 1 : 0;
    return Object.keys(s.built).length;
  }
  if (part[0] === "own") return f.posts[part[1]] ? 1 : 0;
  if (stat === "beds") return f.beds.length;
  if (stat === "barn") return f.barn;
  if (stat === "level") return level(s.xp);
  if (stat === "works")
    return Object.keys(f.posts).filter(
      (k) => goodsData.posts[k].makes && !goodsData.posts[k].of,
    ).length;
  if (stat === "stars")
    return Object.keys(f.posts).reduce((n, k) => n + starOf(f.posts[k]) - 1, 0);
  if (stat === "twins")
    return Object.keys(f.posts).filter((k) => goodsData.posts[k].of).length;
  if (stat === "painted") return Object.keys(s.looks || {}).length;
  if (stat === "tier3")
    return Object.keys(s.built).filter((k) => s.built[k] >= 3).length;
  if (stat === "maps") return (s.maps || ["fjord"]).length;
  if (stat === "house") return s.house - 1;
  if (stat === "toys") return Object.keys(s.toys).length;
  if (stat === "clear") return Object.keys(s.cleared).length;
  return f.stats[stat] || 0;
}
// States are read as they are; everything that is counted starts when the goal appears.
function goalNow(s: Data) {
  const g = goodsData.goals[s.farm.goal.i];
  if (!g) return null;
  const fixed =
    /^(built|own|beds|barn|level|works|stars|twins|painted|tier3|maps|house|toys|clear|dig|litter|mix|grown)/.test(
      g.stat,
    );
  const got = goalStat(s, g.stat) - (fixed ? 0 : s.farm.goal.from);
  return { need: g.n, got: Math.min(g.n, got) };
}
function shelterAction(s: Data, a: string, now: number): boolean {
  const p = a.split(":"),
    f = s.farm,
    lvl = level(s.xp),
    list = () =>
      (p[2] || "none")
        .split(",")
        .map(Number)
        .filter((n, i, all) => all.indexOf(n) === i);
  if (p[0] === "sow") {
    const g = has(goodsData.goods, p[1]) ? goodsData.goods[p[1]] : null;
    if (!g || g.kind !== "crop") throw Error("ACTION");
    if (g.level > lvl) throw Error("LOCKED");
    const beds = list();
    for (const i of beds) if (f.beds[i] !== 0) throw Error("BUSY");
    credit(s, "sow:" + p[1] + ":" + s.revision, -g.cost * beds.length, now);
    for (const i of beds) f.beds[i] = { g: p[1], at: now, end: now + g.time };
    count(s, "sow", beds.length);
  } else if (p[0] === "sprinkle") {
    // Once for each crop the can takes a tenth off the time it needs.
    let some = 0;
    for (const i of list()) {
      const b = f.beds[i];
      if (!b || b.end <= now || b.w) continue;
      b.w = 1;
      b.end = Math.max(now, b.end - Math.round((b.end - b.at) * 0.1));
      some++;
    }
    if (!some) throw Error("WAIT");
    count(s, "sprinkle", some);
  } else if (p[0] === "reap") {
    let some = 0;
    for (const i of list()) {
      const b = f.beds[i];
      if (!b || b.end > now) continue;
      if (stored(s) + 2 > barnRoom(s)) {
        if (!some) throw Error("STORAGE");
        break;
      }
      stock(s, b.g, 2);
      f.beds[i] = 0;
      award(
        s,
        Math.max(1, Math.round(worth(goodsData.goods[b.g].value) * 0.16)),
      );
      count(s, "reap", 2);
      count(s, "reap:" + b.g, 2);
      luck(s, "reap");
      some++;
    }
    if (!some) throw Error("WAIT");
  } else if (p[0] === "make") {
    const g = has(goodsData.goods, p[1]) ? goodsData.goods[p[1]] : null,
      // make:<thing>[:<station>]
      at = p[2] || (g ? g.from : ""),
      w =
        g && g.kind === "made" && has(f.posts, at) && baseOf(at) === g.from
          ? f.posts[at]
          : null;
    if (!g || !w || g.level > lvl || w.open > now) throw Error("LOCKED");
    if (
      w.q.filter((j: Data) => j.end > now).length >= slotsOf(w) ||
      w.q.length >= slotsOf(w) + 6
    )
      throw Error("QUEUE");
    for (const k in g.needs) stock(s, k, -g.needs[k]);
    const last = w.q.length ? w.q[w.q.length - 1].end : 0,
      start = Math.max(now, last);
    w.q.push({
      g: p[1],
      at: start,
      end: start + Math.round(g.time * pace(s, at)),
    });
  } else if (p[0] === "take") {
    const w = has(f.posts, p[1]) ? f.posts[p[1]] : null,
      post = goodsData.posts[p[1]];
    if (!w) throw Error("ACTION");
    if (post.gives) {
      if (w.next > now) throw Error("WAIT");
      const n = givesOf(p[1], w);
      stock(s, post.gives, n);
      w.next = now + Math.round(post.every * pace(s, p[1]));
      award(
        s,
        1 + Math.round(worth(goodsData.goods[post.gives].value * n) * 0.1),
      );
      count(s, "take", n);
      count(s, "take:" + post.gives, n);
      luck(s, "take");
    } else {
      const done = w.q.filter((j: Data) => j.end <= now);
      if (!done.length) throw Error("WAIT");
      let some = 0;
      for (const j of done) {
        if (stored(s) + 1 > barnRoom(s)) break;
        stock(s, j.g, 1);
        w.q.splice(w.q.indexOf(j), 1);
        award(
          s,
          (1 + Math.round(worth(goodsData.goods[j.g].value) * 0.12)) *
            (themed(s, 5) ? 2 : 1),
        );
        count(s, "make");
        count(s, "make:" + j.g);
        luck(s, "make");
        some++;
      }
      if (!some) throw Error("STORAGE");
    }
  } else if (p[0] === "newbed") {
    if (f.beds.length >= bedLimit(lvl)) throw Error("LOCKED");
    const cost = bedPrice(f.beds.length);
    if (Number(p[1]) !== cost) throw Error("PRICE");
    credit(s, "bed:" + f.beds.length, -cost, now);
    place(s, "f" + f.beds.length, p.slice(2));
    f.beds.push(0);
  } else if (p[0] === "station") {
    const post = has(goodsData.posts, p[1]) ? goodsData.posts[p[1]] : null;
    if (!post || f.posts[p[1]]) throw Error("ACTION");
    if (lvl < post.level) throw Error("LOCKED");
    if (Number(p[2]) !== post.cost) throw Error("PRICE");
    credit(s, "station:" + p[1], -post.cost, now);
    place(s, "w_" + p[1], p.slice(3));
    f.posts[p[1]] = post.gives
      ? { next: now }
      : { q: [], slots: 2, open: now + post.time };
  } else if (p[0] === "star") {
    // star:<station>:<price>
    const w = has(f.posts, p[1]) ? f.posts[p[1]] : null,
      next = w ? goodsData.posts[p[1]].stars[starOf(w) - 1] : null;
    if (!next || w.up) throw Error("ACTION");
    if (lvl < next[0] || w.open > now) throw Error("LOCKED");
    if (handsBusy(s) >= crew(s)) throw Error("CREW");
    if (Number(p[2]) !== next[1]) throw Error("PRICE");
    credit(s, "star:" + p[1] + ":" + (starOf(w) + 1), -next[1], now);
    w.up = now + next[2];
    // For the bar on the sign; the length never changes while they work.
    w.upAt = now;
  } else if (p[0] === "style") {
    // style:<place>:<walls>:<roof>:<garden, seaside or hotel>
    const y = goodsData.style,
      pick = [Number(p[2]), Number(p[3]), Number(p[4])],
      stage = stageOf(s, p[1]);
    if (!stage) throw Error("ACTION");
    [y.walls, y.roofs, y.kits].forEach((list: any[], i: number) => {
      const it = pick[i] % 1 === 0 ? list[pick[i]] : null;
      if (!it) throw Error("ACTION");
      if ((it[3] || 1) > stage) throw Error("LOCKED");
    });
    const old = (s.looks || {})[p[1]] || [0, 0, 0];
    if (old.join() === pick.join()) throw Error("ACTION");
    credit(s, "style:" + p[1], -(y.price[0] + y.price[1] * lvl), now);
    if (!s.looks) s.looks = {};
    if (pick.join() === "0,0,0") delete s.looks[p[1]];
    else s.looks[p[1]] = pick;
  } else if (p[0] === "slot") {
    const w = has(f.posts, p[1]) ? f.posts[p[1]] : null;
    if (!w || !w.q || w.slots >= 6) throw Error("ACTION");
    // Lasts for good, so it costs more than hurrying once.
    pay(s, 6 * (w.slots - 1), Number(p[2]));
    w.slots++;
  } else if (p[0] === "barn") {
    const n = 1 + Math.floor(f.barn / 2);
    if (f.barn >= 40) throw Error("LOCKED");
    let missing = 0;
    for (const k of ["plank", "nail", "paint"])
      missing += Math.max(0, n - (f.store[k] || 0));
    pay(s, missing * 2, Number(p[1]));
    for (const k of ["plank", "nail", "paint"])
      stock(s, k, -Math.min(n, f.store[k] || 0));
    f.barn++;
  } else if (p[0] === "sell") {
    // Village fair: anything left over can go, for much less than a parcel pays.
    const g = has(goodsData.goods, p[1]) ? goodsData.goods[p[1]] : null,
      n = Number(p[2]);
    if (!g || g.kind === "special" || !(n >= 1) || n % 1) throw Error("ACTION");
    stock(s, p[1], -n);
    const coins = fairPrice(g.value, n);
    credit(s, "sell:" + p[1] + ":" + s.revision, coins, now);
    count(s, "earned", coins);
  } else if (p[0] === "parcel" || p[0] === "pass") {
    const t = f.tickets[Number(p[1])];
    if (!t || !t.want) throw Error("WAIT");
    if (p[0] === "parcel") {
      for (const w of t.want) stock(s, w[0], -w[1]);
      const coins = Math.round(t.coins * (themed(s, 0) ? 1.25 : 1));
      credit(s, "parcel:" + p[1] + ":" + t.no, coins, now);
      award(s, t.xp);
      count(s, "ticket");
      count(s, "earned", coins);
      luck(s, "parcel");
    }
    delete t.want;
    t.no++;
    t.ready = now + (p[0] === "parcel" ? 90 : 900);
  } else if (p[0] === "guest" || p[0] === "sorry") {
    const i = f.guests.map((g: Data) => g.no).indexOf(Number(p[1]));
    if (i < 0) throw Error("ACTION");
    const g = f.guests[i];
    if (p[0] === "guest") {
      stock(s, g.want[0], -g.want[1]);
      credit(s, "guest:" + g.no, g.coins, now);
      award(s, g.xp);
      count(s, "guest");
      count(s, "earned", g.coins);
      luck(s, "guest");
    }
    f.guests.splice(i, 1);
    f.guestAt = Math.max(f.guestAt, now + 240);
  } else if (p[0] === "crate") {
    const b = f.ferry,
      c = b && b.leave > now && b.crates ? b.crates[Number(p[1])] : null;
    if (!c || c.done) throw Error("ACTION");
    stock(s, c.g, -c.n);
    c.done = true;
    const sum = goodsData.goods[c.g].value * c.n;
    credit(
      s,
      "crate:" + b.no + ":" + p[1],
      Math.round((Math.round(sum * 0.9) + 2) * (themed(s, 3) ? 1.25 : 1)),
      now,
    );
    award(s, Math.round(worth(sum) * 0.14) + 2);
    count(s, "crate");
  } else if (p[0] === "sail") {
    const b = f.ferry;
    if (!b || !b.crates || !b.leave || b.leave <= now) throw Error("ACTION");
    if (b.crates.every((c: Data) => c.done)) {
      credit(s, "ferry:" + b.no, b.coins, now);
      award(s, b.xp);
      // First full sailing, then one for each set of three. Partial departures never advance it.
      if ((f.stats.ferry || 0) % 3 === 0) s.gems += 1;
      count(s, "ferry");
      count(s, "earned", b.coins);
      luck(s, "ferry");
      stock(s, ["plank", "nail", "paint"][b.no % 3], 1, true);
    }
    b.leave = now;
  } else if (p[0] === "care") care(s, Number(p[1]), now);
  else if (p[0] === "goal") {
    const g = goodsData.goals[f.goal.i],
      at = goalNow(s);
    if (!g || !at || Number(p[1]) !== f.goal.i || at.got < at.need)
      throw Error("TASK");
    credit(s, "goal:" + f.goal.i, g.coins, now);
    s.gems += g.gems;
    award(s, g.xp);
    f.goal.i++;
    const next = goodsData.goals[f.goal.i];
    f.goal.from = next ? goalStat(s, next.stat) : 0;
  } else if (p[0] === "badge") {
    // The number itself is the key: 0, 00 and 0.0 are the same badge, and it is only given once.
    const n = Number(p[1]),
      b = goodsData.badges[n],
      got = f.badges[n] || 0;
    if (!b || got >= 3 || goalStat(s, b.stat) < b.n[got]) throw Error("TASK");
    f.badges[n] = got + 1;
    s.gems += [1, 1, 2][got];
    award(s, [15, 80, 300][got]);
  } else if (p[0] === "rush") {
    const cost = Number(p[3]);
    let left = 0;
    if (p[1] === "bed") {
      const b = f.beds[Number(p[2])];
      if (!b) throw Error("ACTION");
      left = b.end - now;
      hurry(s, rush(left), cost);
      b.end = Math.min(b.end, now);
    } else if (p[1] === "work") {
      const w = has(f.posts, p[2]) ? f.posts[p[2]] : null;
      if (!w) throw Error("ACTION");
      if (w.next) {
        hurry(s, rush(w.next - now), cost);
        w.next = Math.min(w.next, now);
      } else if (w.open > now) {
        hurry(s, rush(w.open - now), cost);
        w.open = now;
      } else {
        const j = w.q.filter((q: Data) => q.end > now)[0];
        if (!j) throw Error("ACTION");
        left = j.end - now;
        hurry(s, rush(left), cost);
        for (const q of w.q)
          if (q.end > now) {
            q.end -= left;
            q.at -= left;
          }
      }
    } else if (p[1] === "star") {
      const w = has(f.posts, p[2]) ? f.posts[p[2]] : null;
      if (!w || !w.up) throw Error("ACTION");
      // The same price as for any other building work.
      hurry(s, price(w.up - now), cost);
      w.up = now;
      farm(s, now);
    } else if (p[1] === "parcel") {
      const t = f.tickets[Number(p[2])];
      if (!t || t.want) throw Error("ACTION");
      hurry(s, rush(t.ready - now), cost);
      t.ready = now;
    } else if (p[1] === "nest") {
      const x = s.nests.filter((n: Data) => n.no === Number(p[2]))[0];
      if (!x) throw Error("ACTION");
      left = (x.pups ? x.out : x.due) - now;
      if (left <= 0) throw Error("ACTION");
      hurry(s, rush(left), cost);
      if (x.pups) {
        x.out = now;
        // They really are eight weeks old when they move out.
        x.due = Math.min(x.due, now - lifeData.nest.nurse);
      } else x.due = now;
    } else if (p[1] === "ferry") {
      if (!f.ferry || f.ferry.leave) throw Error("ACTION");
      hurry(s, rush(f.ferry.at - now), cost);
      f.ferry.at = now;
    } else throw Error("ACTION");
  } else return false;
  return true;
}
// Skipping a wait. During the guided start a few of them are free.
function hurry(s: Data, price: number, confirmed: number) {
  if (!gratis(s, confirmed)) pay(s, price, confirmed);
}
// The price falls every second, so the player never pays more than they confirmed.
function pay(s: Data, price: number, confirmed: number) {
  if (!(price <= confirmed) || price > s.gems) throw Error("PRICE");
  s.gems -= price;
}
function place(s: Data, id: string, at: string[]) {
  const size = stationSize(id),
    lvl = level(s.xp);
  if (at.length < 2) {
    const want = wanted(id);
    s.ground.spots[id] = freeSpot(
      s.ground,
      lvl,
      size[0],
      size[1],
      want[0],
      want[1],
      s.cleared,
    );
    return;
  }
  const spot = [Number(at[0]), Number(at[1]), Number(at[2] || 0)],
    spots: Record<string, number[]> = {};
  for (const k in s.ground.spots) spots[k] = s.ground.spots[k];
  spots[id] = spot;
  const bad = groundError(
    { spots: spots, decor: s.ground.decor },
    lvl,
    s.cleared,
  );
  if (bad) throw Error(bad);
  s.ground.spots = spots;
}
