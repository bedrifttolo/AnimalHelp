// Teeth, ears, check-ups, vaccines and the small mishaps of an ordinary life. The vet's corner has things that last (gear)
// and things that are used up (stock). They cost coins, but nobody is ever turned away: when the purse is empty the vet
// takes the bill herself. Nothing gets worse by being away. What the player does not get round to, the vet does.
// An app from before this round has no picture of any of it. While it is in use nothing new is asked for.
function newApp(s: Data): boolean {
  return s.app === undefined || s.app >= 16;
}
const tartar = 0.3,
  wax = 0.24,
  // From here on an animal asks for it.
  overdue = 78,
  passDays = 14,
  wormDays = 30,
  // Something bought in the middle of a treatment comes out of the vet's own bag and costs a little more.
  bagShare = 1.25,
  nipLasts = 480,
  nipRest = 7200;
function clinicOf(s: Data, now: number): Data {
  if (!s.clinic) {
    s.clinic = { gear: {}, stock: {}, no: 0, next: 0 };
    // Those who have built for a while find the first things in the cupboard. New ones get them as they grow.
  }
  const v = s.clinic;
  if (!v.first && level(s.xp) >= 4) {
    v.first = now;
    for (const k of lifeData.clinic.first.gear) v.gear[k] = 1;
    for (const k in lifeData.clinic.first.stock)
      v.stock[k] = (v.stock[k] || 0) + lifeData.clinic.first.stock[k];
  }
  return v;
}
// An animal's own card: how much tartar and wax, when it last had a check-up and a tablet.
function healthOf(s: Data, c: Data, now: number): Data {
  if (!c.life.health)
    c.life.health = {
      at: now,
      teeth: Math.round(15 + 45 * dice(s, "teeth", c.caseNo)),
      ears: Math.round(10 + 45 * dice(s, "ears", c.caseNo)),
      exam: 0,
      worm: 0,
    };
  return c.life.health;
}
function healthDrift(s: Data, now: number) {
  const v = clinicOf(s, now),
    all = housemates(s),
    share = Math.min(1, flock / Math.max(1, all.length));
  for (const c of all) {
    const h = healthOf(s, c, now),
      hours = (now - h.at) / HOUR;
    if (hours <= 0) continue;
    h.at = now;
    h.teeth = Math.min(100, h.teeth + tartar * (v.gear.sonic ? 0.6 : 1) * share * hours);
    h.ears = Math.min(100, h.ears + wax * share * hours);
    if (c.life.sore && c.life.sore.until <= now) delete c.life.sore;
  }
}
// What the vet's corner adds to what an animal asks for. A check-up and playing are never in the way of a new home.
function healthAsks(s: Data, c: Data, list: string[], now: number) {
  if (!newApp(s)) return;
  const h = c.life.health,
    lvl = level(s.xp),
    ill = s.clinic && s.clinic.hurt;
  if (ill && ill.who === c.caseNo) list.unshift("hurt");
  if (!h) return;
  if (h.teeth > overdue && lvl >= 7) list.push("teeth");
  if (h.ears > overdue && lvl >= 9) list.push("ears");
}
function passes(s: Data): number {
  return passDays * DAY * (s.clinic && s.clinic.gear.microscope ? 2 : 1);
}
// The health passport: six stamps. A friend who leaves with all of them has had the best start it could get.
function stamps(s: Data, c: Data, now: number): number[] {
  const l = c.life,
    h = l.health || {};
  return [
    l.shots >= 3 ? 1 : 0,
    h.exam && now - h.exam < passes(s) ? 1 : 0,
    h.teeth <= 45 ? 1 : 0,
    h.ears <= 45 ? 1 : 0,
    h.worm && now - h.worm < wormDays * DAY ? 1 : 0,
    l.nails <= 45 ? 1 : 0,
  ];
}
function healthy(s: Data, c: Data, now: number): boolean {
  return !!c.life && stamps(s, c, now).every((n) => n === 1);
}
// A bigger shelter buys better medicine and looks after more animals, so what is used up costs more level by level.
// It stops at level forty: players who only have a few minutes a day do not earn more after that.
// The client has the same rule in domain/life.gd.
function curePrice(s: Data, price: number): number {
  return Math.round(price * (1 + Math.min(30, Math.max(0, level(s.xp) - 10)) / 20));
}
// One of something from the cupboard, or straight out of the vet's bag. Never a reason to stop.
function useUp(s: Data, k: string, now: number, bag = bagShare) {
  if (!k) return;
  const v = s.clinic;
  if (v.stock[k] > 0) {
    v.stock[k]--;
    return;
  }
  const cost = Math.min(s.coins, Math.round(curePrice(s, lifeData.clinic.stock[k].price) * bag));
  if (cost > 0) credit(s, "vet:" + k + ":" + s.revision, -cost, now);
}
// The vet lends out her own. As much as there is in the purse, and otherwise for nothing.
function borrow(s: Data, k: string, now: number) {
  const cost = Math.min(s.coins, curePrice(s, lifeData.clinic.borrow[k]));
  if (cost > 0) credit(s, "borrow:" + k + ":" + s.revision, -cost, now);
}
function hurtOf(id: string): Data {
  return lifeData.clinic.hurts.filter((h: Data) => h.id === id)[0];
}
// Days go by, and now and then somebody steps on something. One at a time, at no fixed hour, and not often.
function nextMishap(s: Data, now: number): number {
  const v = s.clinic,
    gap = 28 + 56 * dice(s, "mishapgap", v.no);
  return now + Math.round(gap * (v.gear.xray ? 1.45 : 1) * HOUR);
}
function mishaps(s: Data, now: number) {
  const v = s.clinic,
    season = s.season;
  if (v.hurt) {
    const here = housemates(s).some((c) => c.caseNo === v.hurt.who);
    if (!here) {
      delete v.hurt;
      v.next = nextMishap(s, now);
    } else if (v.hurt.until <= now) {
      // The player was away. The vet has seen to it, and the animal is on its feet again.
      const c = resident(s, String(v.hurt.who));
      v.last = { k: v.hurt.k, who: v.hurt.who, at: v.hurt.until, vet: 1 };
      bandageOn(s, c, hurtOf(v.hurt.k), v.hurt.until);
      delete v.hurt;
      v.next = nextMishap(s, now);
    }
    return;
  }
  if (level(s.xp) < 5 || !newApp(s)) return;
  // The first one comes the same day the shelter is big enough for it.
  if (!v.next) v.next = now + Math.round((2 + 4 * dice(s, "mishapfirst", 0)) * HOUR);
  if (v.next > now) return;
  const all = housemates(s).filter((c) => !c.nap && !(c.life.sore && c.life.sore.until > now));
  if (all.length < 2) {
    v.next = now + 6 * HOUR;
    return;
  }
  v.no++;
  const c = all[Math.floor(dice(s, "mishapwho", v.no) * all.length)],
    kind = feline(c.caseNo) ? "cat" : "dog",
    pool = lifeData.clinic.hurts.filter(
      (h: Data) => h.when.indexOf(season) >= 0 && (h.who === "any" || h.who === kind) && !(v.last && v.last.k === h.id),
    );
  let left = dice(s, "mishap", v.no) * pool.reduce((n: number, h: Data) => n + h.weight, 0),
    of = pool[0];
  for (const h of pool) {
    of = h;
    if ((left -= h.weight) < 0) break;
  }
  v.hurt = { no: v.no, who: c.caseNo, k: of.id, at: now, until: now + 20 * HOUR };
}
function bandageOn(s: Data, c: Data, of: Data, at: number) {
  if (of.rest)
    c.life.sore = {
      k: of.id,
      spot: of.spot,
      wrap: of.steps.some((q: any[]) => q[0] === "wrap") ? 1 : 0,
      until: at + Math.round(of.rest * (s.clinic.gear.healinglamp ? 0.5 : 1) * HOUR),
    };
}
// On every request, before anybody says what they need.
function health(s: Data, now: number) {
  if (!s.farm || !s.bowls) return;
  clinicOf(s, now);
  healthDrift(s, now);
  if (s.caseNo >= 1) mishaps(s, now);
  for (const c of housemates(s)) {
    if (s.clinic.hurt && s.clinic.hurt.who === c.caseNo) c.life.ill = s.clinic.hurt.k;
    else delete c.life.ill;
    // Whether this one cares for catnip. It shows when somebody tries.
    if (feline(c.caseNo)) c.life.keen = noNip(s, c.caseNo) ? 0 : 1;
  }
  if (s.pals) friendsOf(s);
}
// Friends are made by playing together. Older ones who have moved out are forgotten here, not by each other.
function friendsOf(s: Data): Data {
  if (!s.pals) s.pals = {};
  const here: Data = {};
  for (const c of housemates(s)) here[c.caseNo] = 1;
  for (const k in s.pals) {
    const two = k.split("-");
    if (!here[two[0]] || !here[two[1]]) delete s.pals[k];
  }
  return s.pals;
}
const bestAt = 6;
// Some cats do not care for catnip at all, and that is as it should be.
function noNip(s: Data, no: number): boolean {
  return dice(s, "nip", no) < 0.17;
}
function healthAction(s: Data, a: string, now: number): boolean {
  const p = a.split(":"),
    lvl = level(s.xp);
  if (["teeth", "ears", "exam", "worm", "treat", "buygear", "buycure", "nip", "playdate"].indexOf(p[0]) < 0 || p.length < 2)
    return false;
  const v = clinicOf(s, now),
    done = (c: Data, stat: string, xp: number) => {
      c.tended = now;
      if (c.nap) c.woke = napSlot(now);
      c.needs[3] = Math.min(100, c.needs[3] + 2);
      award(s, xp * (stat === "nip" || stat === "pals" ? (themed(s, 2) ? 2 : 1) : 1));
      count(s, "care");
      count(s, "groom:" + stat);
    };
  switch (p[0]) {
    case "buygear": {
      const it = spare(lifeData.clinic.gear, p[1]);
      if (v.gear[p[1]]) throw Error("OWNED");
      if (it.level > lvl) throw Error("LOCKED");
      if (Number(p[2]) !== it.price) throw Error("PRICE");
      credit(s, "gear:" + p[1], -it.price, now);
      v.gear[p[1]] = 1;
      return true;
    }
    case "buycure": {
      const it = spare(lifeData.clinic.stock, p[1]),
        n = Number(p[2]);
      if (!(n >= 1 && n <= 10) || n % 1) throw Error("ACTION");
      if (it.level > lvl) throw Error("LOCKED");
      if ((v.stock[p[1]] || 0) + n > 50) throw Error("LIMIT");
      const cost = curePrice(s, it.price) * n;
      if (Number(p[3]) !== cost) throw Error("PRICE");
      credit(s, "cure:" + p[1] + ":" + s.revision, -cost, now);
      v.stock[p[1]] = (v.stock[p[1]] || 0) + n;
      return true;
    }
    case "teeth": {
      const c = resident(s, p[1]),
        h = healthOf(s, c, now);
      if (h.teeth < 25) throw Error("CLEAN");
      const due = h.teeth >= 50;
      if (!v.gear.brush && !v.gear.sonic) borrow(s, "brush", now);
      useUp(s, "paste", now, 1);
      h.teeth = 0;
      c.needs[0] = Math.min(100, c.needs[0] + 3);
      done(c, "teeth", due ? 7 : 2);
      return true;
    }
    case "ears": {
      const c = resident(s, p[1]),
        h = healthOf(s, c, now);
      if (h.ears < 25) throw Error("CLEAN");
      const due = h.ears >= 50;
      if (!v.gear.earlight) borrow(s, "earlight", now);
      useUp(s, "drops", now, 1);
      h.ears = 0;
      c.needs[0] = Math.min(100, c.needs[0] + 3);
      done(c, "ears", due ? 7 : 2);
      return true;
    }
    case "worm": {
      const c = resident(s, p[1]),
        h = healthOf(s, c, now);
      if (lvl < lifeData.clinic.stock.wormtab.level) throw Error("LOCKED");
      if (h.worm && now - h.worm < wormDays * DAY) throw Error("WAIT");
      useUp(s, "wormtab", now, 1);
      h.worm = now;
      c.needs[0] = Math.min(100, c.needs[0] + 4);
      done(c, "worm", 6);
      return true;
    }
    case "exam": {
      const c = resident(s, p[1]),
        h = healthOf(s, c, now);
      if (!v.gear.stetho || !v.gear.thermo) throw Error("GEAR");
      if (h.exam && now - h.exam < passes(s)) throw Error("WAIT");
      h.exam = now;
      c.needs[0] = Math.min(100, c.needs[0] + 6);
      done(c, "exam", 10);
      return true;
    }
    case "treat": {
      // treat:<mishap>. Sent when the finger has done every step, so nobody loses anything by putting the phone down halfway.
      const ill = v.hurt;
      if (!ill || Number(p[1]) !== ill.no) throw Error("ACTION");
      const of = hurtOf(ill.k),
        c = resident(s, String(ill.who));
      for (const step of of.steps) useUp(s, step[1], now);
      bandageOn(s, c, of, now);
      v.last = { k: ill.k, who: ill.who, at: now, vet: 0 };
      delete v.hurt;
      v.next = nextMishap(s, now);
      c.needs[0] = Math.min(100, c.needs[0] + 8);
      c.needs[3] = Math.min(100, c.needs[3] + 6);
      hearts(s, 2, "nurse", now, c.caseNo);
      done(c, "heal", 14);
      return true;
    }
    case "nip": {
      const c = resident(s, p[1]);
      if (!feline(c.caseNo)) throw Error("TASTE");
      if (c.age && c.age.months < 6) throw Error("KITTEN");
      if (c.life.nip && now - c.life.nip < nipRest) throw Error("FULLUP");
      if (noNip(s, c.caseNo)) throw Error("SHRUG");
      stock(s, "catnip", -1);
      c.life.nip = now;
      c.needs[5] = Math.min(100, c.needs[5] + 12);
      done(c, "play", 4);
      eventCheck(s, now);
      return true;
    }
    case "playdate": {
      const who: Data[] = [];
      for (const no of p[1].split(",").slice(0, 4)) {
        const c = resident(s, no);
        if (who.indexOf(c) < 0 && !c.partner) who.push(c);
      }
      if (who.length < 2) throw Error("ACTION");
      const fresh = who.filter((c) => c.life.energy >= 25);
      if (fresh.length < 2) throw Error("TIRED");
      const known = friendsOf(s);
      for (const c of fresh) {
        c.life.energy = Math.max(0, c.life.energy - 30);
        c.life.coat = Math.max(floorAt, c.life.coat - 2);
        c.needs[5] = Math.min(100, c.needs[5] + 10);
        done(c, "pals", 2);
      }
      for (let i = 0; i < fresh.length; i++)
        for (let j = i + 1; j < fresh.length; j++) {
          const k = Math.min(fresh[i].caseNo, fresh[j].caseNo) + "-" + Math.max(fresh[i].caseNo, fresh[j].caseNo);
          known[k] = (known[k] || 0) + 1;
          // Friends for life, and somebody saw to it that they met.
          if (known[k] === bestAt) hearts(s, 2, "friends", now, fresh[i].caseNo);
        }
      return true;
    }
  }
  return false;
}
