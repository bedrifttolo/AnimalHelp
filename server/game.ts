type Data = Record<string, any>;
function begin(id: string): Data {
  return {
    schema_version: 1,
    revision: 0,
    animal: id,
    step: 0,
    choice: "",
    coins: 650,
    gems: 15,
    xp: 0,
    rep: 0,
    clues: [],
    needs: [50, 40, 45, 40, 50, 50],
    album: [],
    ledger: [],
    jobs: [],
    built: {},
    history: [],
    caseNo: 0,
    breedFrom: 0,
    wideFrom: 0,
    paid: 0,
    tour: 0,
  };
}
function quality(n: number[]) {
  return (
    (25 * n[0] + 15 * n[1] + 10 * n[2] + 20 * n[3] + 15 * n[4] + 15 * n[5]) /
    100
  );
}
function fit(v: number[]) {
  return (30 * v[0] + 25 * v[1] + 20 * v[2] + 15 * v[3] + 10 * v[4]) / 100;
}
function chance(q: number, f: number, k: number) {
  return Math.min(
    0.9,
    Math.max(0.35, 0.2 + 0.007 * (0.45 * q + 0.45 * f + 0.1 * k)),
  );
}
function payout(q: number, f: number) {
  return 105 + Math.floor(0.6 * q) + Math.floor(0.4 * f);
}
function price(t: number) {
  return t <= 60 ? 0 : Math.ceil(2 * Math.sqrt((t - 60) / 60));
}
// Experience needed for a level. The first fifty are the table in data.ts; the same curve goes on.
const topLevel = 120;
function xpAt(l: number) {
  const n = l - 1;
  return 100 * n + 10 * n * (n - 1) + (n * (n - 1) * (2 * n - 1)) / 3;
}
function level(xp: number) {
  let i = 1;
  while (i < topLevel && xpAt(i + 1) <= xp) i++;
  return i;
}
function eligible(s: Data, f: Data) {
  const n = s.needs;
  return (
    s.owner &&
    s.vet &&
    s.plan &&
    !s.emergency &&
    n[0] >= 75 &&
    Math.min(n[1], n[2], n[3], n[4]) >= 60 &&
    f.allowed &&
    f.safe &&
    !f.allergy &&
    f.capacity >= s.count &&
    f.together &&
    f.support &&
    fit(f.ratings) >= 70
  );
}
function family(i: number) {
  return {
    allowed: true,
    safe: true,
    allergy: false,
    capacity: 4,
    together: true,
    support: true,
    ratings: i === 0 ? [100, 80, 90, 80, 100] : [80, 90, 80, 90, 80],
  };
}
function draw(s: Data, now: number, random: () => number) {
  const home = family(0);
  if (!eligible(s, home)) throw Error("SAFETY");
  // The fourth visit always ends with an offer. Saves from before had animals that came back and were stuck here.
  if (s.round >= 4 && !s.offered) s.round = 3;
  while (s.round < 4 && now >= s.next && !s.offered) {
    s.round++;
    s.next += 1200 - effect(s, "visit");
    s.offered =
      s.caseNo % 10 === 3 ||
      s.caseNo === 0 ||
      s.round === 4 ||
      random() <
        chance(quality(s.needs), fit(home.ratings), (s.clues.length * 100) / 3);
  }
}
function credit(s: Data, key: string, delta: number, now: number) {
  // "gem:<price>:<action>" pays any coin price with diamonds instead.
  if (s.swap !== undefined && delta < 0) {
    pay(s, inGems(-delta), s.swap);
    s.swap = 0;
    return;
  }
  if (s.coins + delta < 0) throw Error("FUNDS");
  s.ledger.push({
    key: key,
    delta: delta,
    opening: s.coins,
    closing: s.coins + delta,
    at: now,
  });
  s.coins += delta;
  earned(s, key, delta);
  // The newest entries are enough to explain a balance; older ones would only slow the save down.
  if (s.ledger.length > 240) s.ledger.splice(0, s.ledger.length - 200);
}
// Everything the shelter has brought in since it opened, for the list everybody can see. Money that only comes back, and
// goods that were bought to be sold again, are not earned.
function earned(s: Data, key: string, delta: number) {
  const what = key.split(":")[0];
  if (delta > 0 ? what === "refund" || what === "wageback" : what !== "grocer" && what !== "family") return;
  s.gained = Math.max(0, (s.gained || 0) + delta);
}
function award(s: Data, xp: number) {
  const before = level(s.xp);
  s.xp += xp;
  const after = level(s.xp);
  for (let i = before + 1; i <= after; i++) {
    if (i % 5 === 0) s.gems += 1;
    const gift = groundData.gifts[i];
    if (gift && s.items) s.items[gift] = (s.items[gift] || 0) + 1;
  }
}
function observe(s: Data, key: string, now: number) {
  const card =
    key === "comfort"
      ? s.caseNo % 40
      : key === "rest"
        ? s.care === "bed"
          ? 40
          : 41
        : 42 + (s.caseNo % 8);
  s.clues.push({ key, card, at: now, step: s.step });
  award(s, 5);
}
function settle(s: Data, now: number) {
  const f = family(s.home);
  if (s.mine || !eligible(s, f) || !s.offered) throw Error("SAFETY");
  const q = quality(s.needs),
    score = fit(f.ratings),
    kind = kindOf(s.caseNo, s.home),
    // A memory book is a quiet ending. No coins, XP, diamonds, reputation or badges.
    quiet = kind === "memory",
    chosen = s.suitors ? s.suitors[s.home] : null,
    money = quiet
      ? 0
      : chosen
        ? Math.round(payout(q, fit(family(0).ratings)) * s.count * rateOf(s, chosen))
        : payout(q, score) * s.count;
  if (!quiet) {
    credit(s, "home:" + s.animal, money, now);
    award(s, 55);
    s.rep += 2 + (score >= 85 ? 1 : 0);
    if (kind === "foster") s.rep += effect(s, "foster");
    if (feline(s.caseNo)) s.rep += effect(s, "catrep");
  }
  const day = Math.floor(now / 86400);
  if (s.day !== day) {
    s.day = day;
    s.dailyGems = 0;
  }
  const placed = s.album.filter((r: Data) => r.kind !== "memory" && r.kind !== "mine").length + 1;
  if (!quiet && effect(s, "mastery")) {
    s.mastery = (s.mastery || 0) + 1;
    s.marks = Math.floor(s.mastery / 10);
  }
  if (!quiet && placed % 5 === 0 && s.dailyGems < 1) {
    s.gems++;
    s.dailyGems++;
  }
  if (s.farm) {
    count(s, "home");
    count(s, feline(s.caseNo) ? "homecat" : "homedog");
    count(s, "earned", money);
  }
  s.album.push({
    name: s.life ? s.life.name : "",
    ...(s.born
      ? { born: { b: s.born.b, mix: s.born.mix, coat: s.born.coat, tint: s.born.tint || 0 } }
      : {}),
    animal: s.animal,
    index: s.caseNo,
    kind: kind,
    clues: s.clues,
    familyIndex: (s.caseNo * 2 + s.home) % 60,
    home: s.home,
    q: q,
    f: score,
    paid: s.paid,
    money: money,
    care: s.care,
    food: s.food,
    species: feline(s.caseNo) ? "cat" : "dog",
    choice: s.choice,
    at: now,
    send: now + (s.caseNo === 0 ? 0 : 86400),
    later: now + 604800,
    read: false,
  });
  if (chosen) {
    const c: Data = {};
    for (const k of caseFields) if (s[k] !== undefined) c[k] = s[k];
    delete c.suitors;
    c.home = 0;
    moved(s, chosen, s.album[s.album.length - 1], c, now);
    homeHeart(s, chosen, s.suitors, [c], payout(q, fit(family(0).ratings)) * s.count, now);
  }
}
// Each helper builds one thing at a time, all at once if there are enough of them.
function construction(s: Data, a: string, now: number) {
  const parts = a.split(":"),
    id = Number(parts[1]);
  if (parts[0] === "build") {
    const r = levels[id - 1],
      tier = (s.built[id] || 0) + 1;
    if (
      !r ||
      !r.cost ||
      tier > 6 ||
      s.jobs.some((j: Data) => j.id === id) ||
      level(s.xp) < tierLevel(id, tier)
    )
      throw Error("LOCKED");
    if (houseFor(id, tier) > (s.house || 1)) throw Error("HOUSE");
    if (handsBusy(s) >= crew(s)) throw Error("CREW");
    const cost = buildCost(id, tier);
    credit(s, "build:" + id + ":" + tier, -cost, now);
    s.jobs.push({
      id: id,
      tier: tier,
      // What was paid in coins. A building bought with diamonds gives nothing back.
      cost: s.swap === undefined ? cost : 0,
      start: now,
      end: now + buildTime(id, tier),
      version: 2,
    });
  } else if (parts[0] === "cancel" && s.jobs.length) {
    const at = parts[1]
        ? s.jobs.map((j: Data) => j.id).indexOf(id)
        : s.jobs.length - 1,
      last = s.jobs.splice(at, 1)[0];
    if (at < 0 || !last) throw Error("JOB");
    if (last.cost)
      credit(
        s,
        "refund:" + last.id,
        now < last.start ? last.cost : Math.floor(last.cost / 2),
        now,
      );
  } else if (parts[0] === "finish" && s.jobs.length) {
    // finish:<most diamonds>[:<building>]. Without a building: the one that is done first.
    const want = parts[2],
      job = s.jobs
        .filter((j: Data) => want === undefined || j.id === Number(want))
        .sort((x: Data, y: Data) => x.end - y.end)[0];
    if (!job) throw Error("JOB");
    if (!gratis(s, id)) pay(s, price(job.end - now), id);
    if (job.id) s.built[job.id] = job.tier;
    else {
      s.house = job.tier;
      award(s, 40 * job.tier * job.tier);
    }
    s.jobs.splice(s.jobs.indexOf(job), 1);
    transfer(s);
  } else throw Error("JOB");
}
const steps = [
  ["sit", "rug"],
  ["blanket"],
  ["id"],
  ["exam"],
  ["vet"],
  ["dry"],
  ["bowl", "meal"],
  ["bed", "nest"],
  ["corner"],
  ["ready"],
  ["play"],
  ["ask"],
  ["left", "right"],
  ["confirm"],
  ["post"],
  ["next"],
];
// A new friend settles in before the first game. Minutes for the first ones, so a new player sees how a story ends.
// Later it takes days to get to know somebody, and longer the more places there are: a big shelter is a full one.
// When the houses fill up, families come sooner (roomSoon). Never for sale: no diamonds for trust.
const stayFrom = 8;
function rest(s: Data): number {
  const n = s.caseNo;
  if (n === 0) return 15;
  if (n <= stayFrom) return Math.min(14400, 600 * (n - 1));
  const total = capacity(s),
    places = total.dog + total.cat + total.any;
  // Up to a day for each place, four weeks at most. Some charm a family within days, others live here for weeks.
  return Math.round(
    86400 *
      Math.min(28, places) *
      (0.1 + 0.9 * (s.farm ? dice(s, "stay", n) : 0.5)),
  );
}
// Every fulfilled wish makes it a fifth shorter, half an hour at most.
function sooner(left: number): number {
  return Math.min(1800, Math.ceil(left / 5));
}
// Whoever has welcomed ten animals knows how it is done. After that Daria and the crew can do the check-in: the same
// papers, examination, vaccine, bath, meal and bed. Only the player learns from doing it, so it gives no experience.
const crewFrom = 10;
function welcome(s: Data, now: number) {
  if (s.album.length + (s.residents || []).filter((c: Data) => !c.mine).length < crewFrom)
    throw Error("LOCKED");
  intake(s, now);
  // The health card first, so that the vaccine is written down.
  s.life = newLife(s, s.caseNo, now);
  const xp = s.xp,
    gems = s.gems;
  while (s.step < 9) change(s, steps[s.step][0], now);
  s.xp = xp;
  s.gems = gems;
  park(s);
}
function change(s: Data, a: string, now: number) {
  if (/^mine:[0-9]+$/.test(a) && s.farm) {
    adoptHere(s, Number(a.slice(5)), now);
    return;
  }
  if (a.indexOf("gem:") === 0) {
    const most = Number(a.split(":")[1]);
    if (!(most >= 1) || s.swap !== undefined) throw Error("PRICE");
    // Everything that is bought once, and haircuts. Care packages, seeds, food and wages stay in coins.
    const inner = a.split(":").slice(2).join(":");
    if (
      !/^(build|house|star|style|station|newbed|get|map|buytoy|buywear|robe|hire|newbowl|clear|trip|clip):/.test(
        inner,
      )
    )
      throw Error("ACTION");
    s.swap = most;
    try {
      change(s, inner, now);
      if (s.swap !== 0) throw Error("PRICE");
    } finally {
      delete s.swap;
    }
    return;
  }
  // Daily work is possible at any time after the first minutes, whatever else is going on.
  if ((s.step === 15 || s.caseNo > 0) && s.farm && shelterAction(s, a, now))
    return;
  if ((s.step === 15 || s.caseNo > 0) && s.bowls && lifeAction(s, a, now))
    return;
  if ((s.step === 15 || s.caseNo > 0) && s.nests && dayAction(s, a, now))
    return;
  if ((s.step === 15 || s.caseNo > 0) && s.farm && robeAction(s, a, now))
    return;
  if ((s.step === 15 || s.caseNo > 0) && s.ground && tourAction(s, a, now))
    return;
  if (s.step === 15 && a.indexOf("ground:") === 0) {
    saveGround(s, a.slice(7), now);
    return;
  }
  if ((s.step === 15 || s.caseNo > 0) && s.farm && homeAction(s, a, now))
    return;
  if ((s.step === 15 || s.caseNo > 0) && s.ground && siteAction(s, a, now))
    return;
  if ((s.step === 15 || s.caseNo > 0) && s.farm && heartAction(s, a, now))
    return;
  if (s.step === 15 && a.indexOf("clear:") === 0) {
    clearWild(s, a, now);
    return;
  }
  if (s.step === 15 && a.indexOf("get:") === 0) {
    buyItem(s, a, now);
    return;
  }
  if (s.step === 15 && a.indexOf("map:") === 0) {
    chooseIsland(s, a, now);
    return;
  }
  if (level(s.xp) >= 2 && (a === "daily" || a === "weekly")) {
    quest(s, now, a);
    return;
  }
  if (s.step === 15 && a.indexOf("buy:") === 0) {
    const pair = a.split(":");
    if (pair[1] !== "bow") throw Error("LOCKED");
    purchase(s, pair[1], Number(pair[2]));
    s.wearing = true;
    return;
  }
  if (a === "toggle" && s.owned && s.owned.indexOf("bow") >= 0) {
    s.wearing = !s.wearing;
    return;
  }
  if (a === "skip" && s.caseNo === 0 && s.step < 15) {
    while (s.step < 15) {
      if (s.step === 9) s.until = now;
      change(s, steps[s.step][0], now);
    }
    return;
  }
  if (s.step === 15 && /^(offer|swap):[0-9]+$/.test(a)) {
    offerAction(s, a, now);
    return;
  }
  if (/^collar:[0-5]$/.test(a)) {
    if (!effect(s, "collar")) throw Error("LOCKED");
    s.collar = Number(a.slice(7));
    return;
  }
  if (a.indexOf("read:") === 0) {
    const letter = s.album[Number(a.slice(5))];
    if (!letter || letter.read || now < letter.send) throw Error("MAIL");
    letter.read = true;
    if (s.farm) count(s, "letters");
    if (letter.kind !== "memory") s.rep += 1 + effect(s, "mail");
    // A letter from somebody who lives well warms the heart.
    if (letter.match >= 75) hearts(s, 1, "letter", now, letter.index);
    return;
  }
  if (s.step === 15 && /^(build|finish|cancel):/.test(a)) {
    construction(s, a, now);
    return;
  }
  if (s.step === 13 && a === "back") {
    s.step = 12;
    return;
  }
  if (s.step === 15 && tripAction(s, a, now)) return;
  if (s.step === 15 && /^den:[0-9]+:(-1|[0-9]+)$/.test(a)) {
    const [, id, index] = a.split(":").map(Number);
    const c = (s.residents || []).filter((r: Data) => r.caseNo === id && !r.partner)[0];
    if (!c) throw Error("ACTION");
    if (index === -1) {
      delete c.den;
      return;
    }
    const t = s.ground.decor[index];
    const h = t && has(lifeData.homes, t[0]) && lifeData.homes[t[0]];
    if (!h || !suits(c, h[0]) || siteAt(s, t[1], t[2])) throw Error("ITEM");
    let used = heads(id);
    for (const other of s.residents)
      if (other !== c && other.den && other.den[1] === t[1] && other.den[2] === t[2])
        used += heads(other.caseNo);
    if (used > h[1]) throw Error("FULL");
    c.den = t.slice(0, 3);
    return;
  }
  if (s.step === 15 && a === "welcome") {
    welcome(s, now);
    return;
  }
  if (a === "harbor") {
    park(s);
    return;
  }
  if (a === "tend") {
    tend(s, now);
    return;
  }
  if (s.step === 15 && /^open:[0-9]+$/.test(a)) {
    resume(s, Number(a.slice(5)));
    return;
  }
  if (steps[s.step].indexOf(a) < 0) throw Error("ACTION");
  evaluate(s, now);
  const n = s.needs;
  switch (s.step) {
    case 0:
      s.choice = a;
      n[3] += 12;
      break;
    case 1:
      s.count = heads(s.caseNo);
      observe(s, "comfort", now);
      break;
    case 2:
      s.owner = true;
      break;
    case 3:
      s.exam = now;
      break;
    case 4:
      s.vet = true;
      n[0] = 84;
      improve(s, 0, 0);
      if (s.life) {
        // The first vaccine is given on the first visit to Daria.
        if (!s.life.shots) {
          s.life.shots = 1;
          // It counts for the goal too. The next one is days away, and by then many have found a home.
          count(s, "groom:vax");
        }
        s.life.vaxAt = now + 3 * 86400;
      }
      award(s, 10);
      // A bath in the care room still counts if the intake was put on hold.
      if (!s.life || !s.life.washed || s.life.coat < 60) break;
      s.step++;
      // fall through
    case 5:
      improve(s, 2, 30);
      improve(s, 3, 0);
      n[3] = Math.min(100, n[3] + 4);
      if (s.life) {
        s.life.coat = Math.max(s.life.coat, 95);
        s.life.washed = now;
      }
      award(s, 10);
      break;
    case 6:
      if (s.life) s.life.food = s.life.water = 95;
      improve(s, 1, 30);
      s.food = a;
      break;
    case 7:
      improve(s, 4, 25);
      n[3] += 8;
      s.care = a;
      award(s, 10);
      observe(s, "rest", now);
      break;
    case 8:
      s.until = now + rest(s);
      break;
    case 9:
      // The very first play corner can be finished at once, to show how it is done.
      if (now < s.until && s.caseNo) throw Error("WAIT");
      s.built[1] = 1;
      break;
    case 10:
      if (!s.plan) {
        improve(s, 5, 22);
        n[3] += 6;
        observe(s, "play", now);
        s.plan = true;
        s.round = 0;
        s.next = now;
      }
      draw(s, now, Math.random);
      if (!s.offered) return;
      // Choose the visitors before they walk in. Also fill in old saves waiting at the door.
      // fall through
    case 11:
      if (s.step === 11) s.asked = true;
      if (
        s.farm && !s.suitors &&
        kindOf(s.caseNo, 0) !== "reunion" &&
        kindOf(s.caseNo, 0) !== "comfort"
      ) {
        s.suitors = offersFor(s, [s], "case", s.caseNo);
        // Both visitors have names, routines and reasons, including the first pair.
        if (!s.caseNo || s.suitors.length < 2)
          s.suitors = storyHomes(s);
      }
      break;
    case 12:
      if (s.caseNo % 10 === 3 && a === "right") throw Error("OWNER");
      s.home = a === "left" ? 0 : 1;
      break;
    case 13:
      settle(s, now);
      // Back to the owner, or lasting care for somebody who needs it. Nothing to choose between, but good all the same.
      if (!s.suitors && s.heart && s.caseNo && s.album[s.album.length - 1].kind !== "memory") {
        s.heart.homes++;
        hearts(s, 6, s.album[s.album.length - 1].kind === "reunion" ? "owner" : "care", now, s.caseNo);
      }
      transfer(s);
      break;
    case 14:
      if (s.caseNo === 0 && s.album[0].kind !== "mine") {
        s.album[0].read = true;
        s.rep++;
      }
      break;
    case 15:
      intake(s, now);
      return;
  }
  s.step++;
  s.tended = s.evaluated = now;
}
function rpc(ctx: Data, logger: any, nk: any, body: string) {
  if (!legalAccepted(ctx, nk)) return '{"code":"TERMS"}';
  const req = JSON.parse(body),
    userId = ctx.userId;
  if (!userId || req.protocol !== 1) throw Error("AUTH");
  const key = { collection: "shelter", key: "main", userId: userId };
  const record = nk.storageRead([key])[0];
  const s = record
    ? JSON.parse(JSON.stringify(record.value))
    : begin(nk.uuidv4());
  s.friendCode = userId;
  const now = Math.floor(Date.now() / 1000);
  // Minutes from UTC on the player's phone, so nights are nights. Nothing is paid by it.
  if (typeof req.tz === "number" && Math.abs(req.tz) <= 840)
    s.tz = Math.round(req.tz);
  s.app = knows(req);
  refresh(s, now);
  purse(s, now);
  let code = "OK";
  const write = req.action !== "load";
  if (write) {
    if (typeof req.command_id !== "string" || !req.command_id) code = "ID";
    else if (s.history.indexOf(req.command_id) >= 0) code = "REPLAY";
    else if (req.expected_revision !== s.revision) code = "CONFLICT";
    else {
      try {
        change(s, req.action, now);
      } catch (e) {
        return JSON.stringify({
          code: String(e),
          state: record ? shownTo(req, record.value) : null,
          server_time: now,
        });
      }
      refresh(s, now);
      s.history.push(req.command_id);
      if (s.history.length > 64) s.history.shift();
      s.revision++;
    }
  }
  if (!record || (write && code === "OK")) {
    try {
      nk.storageWrite([
        {
          collection: key.collection,
          key: key.key,
          userId: userId,
          value: s,
          version: record ? record.version : "*",
          permissionRead: 0,
          permissionWrite: 0,
        },
      ]);
    } catch (e) {
      code = "CONFLICT";
      return JSON.stringify({
        code: code,
        server_time: now,
        state: shownTo(req, nk.storageRead([key])[0].value),
      });
    }
  }
  if (write && code === "OK") boardNote(ctx, nk, logger, userId, s, false);
  return JSON.stringify({ code: code, state: shownTo(req, s), server_time: now });
}
function InitModule(ctx: Data, logger: any, nk: any, initializer: any) {
  if (["local", "sandbox"].indexOf(ctx.env.MODE) < 0)
    throw Error(
      "Only local development or private sandbox testing is configured",
    );
  initializer.registerRpc("legal", acceptLegal);
  initializer.registerRpc("harbor", rpc);
  initializer.registerRpc("volunteer", volunteer);
  initializer.registerRpc("community", community);
  initializer.registerRpc("online", online);
  initializer.registerRpc("numbers", numbers);
  initializer.registerRpc("office", office);
  initializer.registerPurchaseNotificationApple(shopNews);
  initializer.registerPurchaseNotificationGoogle(shopNews);
  initializer.registerBeforeAuthenticateGoogle(oursOnly);
  initializer.registerBeforeLinkGoogle(oursOnly);
  initializer.registerBeforeAuthenticateEmail(knownOnly);
  initializer.registerBeforeLinkEmail(notUsed);
  initializer.registerBeforeUpdateAccount(notUsed);
  // The game asks its own server program, which knows who has said yes. The doors that come with the server do not.
  // They have to stand here: the server reads this function to find them.
  initializer.registerBeforeListLeaderboardRecords(notUsed);
  initializer.registerBeforeListLeaderboardRecordsAroundOwner(notUsed);
  initializer.registerBeforeWriteLeaderboardRecord(notUsed);
  initializer.registerBeforeDeleteLeaderboardRecord(notUsed);
  openBoards(nk);
}
