// The families: who they are, how well an animal would suit them, what they offer, and what happens afterwards.
// A home is always approved by Daria first. The number shown is about character: energy, company, children, peace.
// Money pays for the rescue work, never for the animal, and a poor match may bring a friend back for a new try.
function person(s: Data, ...tag: any[]): Data {
  const d = (k: string) => dice(s, "person", k, ...tag),
    pick = (k: string, list: any[]) => Math.floor(d(k) * list.length),
    she = d("she") < 0.5,
    work = pick("work", homesData.work),
    old = homesData.work[work].old,
    faces = homesData.looks[(old ? "old" : "") + (she ? "she" : "he")];
  return {
    // The first name: 1000 and up is a he.
    n: she
      ? Math.floor(d("n") * homesData.she)
      : 1000 + Math.floor(d("n") * homesData.he),
    f: Math.floor(d("f") * homesData.family),
    m: faces[Math.floor(d("m") * faces.length)],
    w: work,
    h: pick("home", homesData.home),
    c: pick("with", homesData.with),
    d: pick("day", homesData.day),
    q: Math.floor(d("q") * homesData.habit),
  };
}
// How well an animal and a home go together, 20 to 98, and the two or three things that count most.
function suit(c: Data, p: Data): Data {
  const work = homesData.work[p.w],
    home = homesData.home[p.h],
    have = homesData.with[p.c],
    day = homesData.day[p.d],
    t = c.traits || [50, 50, 50, 50, 50],
    stage = c.age ? c.age.stage : 1,
    pace = Math.max(
      5,
      Math.min(95, t[1] + (stage === 0 ? 14 : stage === 3 ? -34 : 0)),
    ),
    why: any[][] = [],
    say = (k: string, n: number) => {
      if (n) why.push([k + (n > 0 ? "+" : "-"), n]);
    },
    apart = Math.abs(pace - day.pace);
  say("pace", apart <= 20 ? 11 : apart >= 45 ? -17 : apart >= 32 ? -8 : 0);
  if (t[4] >= 50 || stage === 0)
    say("home", work.home >= 70 ? 9 : work.home <= 30 ? -15 : 0);
  if (have.kids) say("kids", t[0] >= 50 ? 7 : t[0] < 32 ? -14 : 0);
  if (have.pets) say("pets", t[0] >= 55 ? 6 : t[0] < 36 ? -12 : 0);
  if (t[3] >= 55) say("yard", home.yard ? 8 : -9);
  if (stage === 3 || pace < 35)
    say("calm", home.calm >= 65 ? 8 : home.calm <= 25 ? -11 : 0);
  if (stage === 0 && day.skill < 20) say("skill", -10);
  else if (day.skill >= 85) say("skill", 7);
  if (day.likes !== "any")
    say("kind", day.likes === (feline(c.caseNo) ? "cat" : "dog") ? 5 : -13);
  let sum = 66;
  for (const w of why) sum += w[1];
  // What counts most first, and always both sides when there are two.
  why.sort((a, b) => Math.abs(b[1]) - Math.abs(a[1]));
  const good = why.filter((w) => w[1] > 0).map((w) => w[0]),
    bad = why.filter((w) => w[1] < 0).map((w) => w[0]);
  return {
    fit: Math.max(20, Math.min(98, Math.round(sum))),
    why: good.slice(0, 2).concat(bad.slice(0, 2)),
  };
}
function suitAll(cases: Data[], p: Data): Data {
  let fit = 0,
    why: string[] = [];
  for (const c of cases) {
    const one = suit(c, p);
    fit += one.fit;
    why = why.concat(one.why.filter((k: string) => why.indexOf(k) < 0));
  }
  return { fit: Math.round(fit / cases.length), why: why.slice(0, 4) };
}
// One or two homes for the same friend. Money and match are drawn on their own, so neither tells about the other: the home that
// pays most is sometimes the wrong one, sometimes the very best, and sometimes the best one has little to give.
function offersFor(s: Data, cases: Data[], ...tag: any[]): Data[] {
  const all: Data[] = [],
    // A shelter with a good name is heard of by more people.
    many = 14 + (s.heart ? Math.floor(heartLevel(s.heart.n) / 3) : 0),
    tenths = (k: string, from: number, to: number) =>
      Math.round((from + (to - from) * dice(s, k, ...tag)) * 20) / 20;
  for (let i = 0; i < many; i++) {
    const p = person(s, ...tag, i),
      it = suitAll(cases, p);
    // Somebody there is nothing to say about, for or against, gives the player nothing to choose by.
    if (it.why.length) all.push({ p: p, fit: it.fit, why: it.why, rate: 1 });
  }
  all.sort((a, b) => b.fit - a.fit);
  const roll = dice(s, "offers", ...tag),
    // Not always the same kind of people, but somebody good always comes.
    third = all[Math.floor(dice(s, "best", ...tag) * 3)],
    best = third.fit < 62 ? all[0] : third,
    others = all.filter((o) => o !== best && o.p.m !== best.p.m),
    one = (list: Data[]) =>
      list.length ? list[Math.floor(dice(s, "other", ...tag) * list.length)] : null,
    lesser = others.filter((o) => o.fit <= best.fit - 8 && o.fit >= 40);
  let other: Data | null = null;
  if (roll < 0.3) {
    // More money, and the wrong life for this one.
    other = one(others.filter((o) => o.fit <= Math.min(58, best.fit - 14)));
    if (other) {
      other.rate = tenths("rate", 1.45, 2.25);
      other.rich = 1;
    }
  } else if (roll < 0.56) {
    // The best home is also the one with most to give. Being good is not always a sacrifice.
    other = one(lesser);
    if (other) {
      best.rate = tenths("rate", 1.2, 1.7);
      other.rate = tenths("less", 0.8, 1.05);
    }
  } else if (roll < 0.76) {
    // The best home has little to give, and an ordinary one a little more.
    other = one(lesser.filter((o) => o.fit > 50));
    if (other) {
      best.rate = tenths("rate", 0.6, 0.85);
      other.rate = tenths("less", 1, 1.25);
    }
  }
  if (!other && roll < 0.9) {
    // Two that are nearly as good. Then it is the small things that count.
    other = one(others.filter((o) => o.fit > 50));
    if (other) {
      other.rate = tenths("near", 0.9, 1.3);
      best.rate = tenths("rate", 0.9, 1.2);
    }
  }
  if (!other) return [best];
  return dice(s, "side", ...tag) < 0.5 ? [best, other] : [other, best];
}
// What friends bring in for the shelter, before a family adds more or less. The same sum the move itself pays.
function gifts(s: Data, cases: Data[]): number {
  let sum = 0,
    extra = 0;
  for (const c of cases) {
    const needs = c.needs.map((v: number, i: number) =>
        Math.max(v, i ? 70 : 84),
      ),
      home = c.caseNo % 2 && kindOf(c.caseNo, 1) !== "memory" ? 1 : 0,
      money =
        payout(quality(needs), fit(family(home).ratings)) * (c.count || 1);
    sum += money;
    extra += Math.round(
      money * ((c.well || welfare(c.life)) / 100) * (0.2 + level(s.xp) / 30),
    );
  }
  return sum + (themed(s, 4) ? Math.round(extra * 1.25) : extra);
}
// Their own offer, and what the shelter's good name adds to it.
function rateOf(s: Data, o: Data): number {
  return o.rate * goodName(s);
}
// Runs on every request, so the sums on the screen are the sums that are paid.
function priceOffers(s: Data) {
  if (s.family && s.family.offers) {
    const sum = gifts(
      s,
      housemates(s).filter((c) => s.family.picks.indexOf(c.caseNo) >= 0),
    );
    for (const o of s.family.offers) {
      o.coins = Math.round(sum * rateOf(s, o));
      o.hearts = heartsFor(o, s.family.offers, s.family.picks.length);
      o.thanks = laterFrom(o, sum);
    }
  }
  if (s.suitors && s.step < 14) {
    const base =
      payout(quality(s.needs), fit(family(0).ratings)) * (s.count || 1);
    for (const o of s.suitors) {
      o.coins = Math.round(base * rateOf(s, o));
      o.hearts = heartsFor(o, s.suitors);
      o.thanks = laterFrom(o, base);
    }
  }
}
// "Could you give a little more?" Asked once. Nobody walks away because of it.
function haggle(s: Data, o: Data | undefined, ...tag: any[]) {
  if (!o || o.asked) throw Error("ACTION");
  // Whoever has already stretched far has less left to give.
  if (dice(s, "haggle", ...tag) < (o.rate > 1.4 ? 0.45 : 0.72) + goodName(s) - 1) {
    o.rate =
      Math.round(o.rate * (1.08 + 0.17 * dice(s, "more", ...tag)) * 100) / 100;
    o.asked = 1;
  } else o.asked = 2;
}
// After the move. A home that fits is remembered; one that does not may end with a gentle "it did not work out".
function moved(s: Data, o: Data, page: Data, c: Data, now: number) {
  page.fam = o.p;
  page.match = o.fit;
  if (c.caseNo === 0) return;
  if (o.fit >= 85) {
    s.rep++;
    count(s, "match");
  }
  if (o.fit > 58 || c.partner || c.again) return;
  if (dice(s, "back", c.caseNo) > 0.2 + (58 - o.fit) / 60) return;
  if (!s.trials) s.trials = [];
  const copy = JSON.parse(JSON.stringify(c));
  copy.again = 1;
  s.trials.push({
    c: copy,
    at: now + Math.round((20 + 20 * dice(s, "days", c.caseNo)) * HOUR),
  });
}
function comeBack(s: Data, now: number) {
  if (!s.trials) return;
  for (const t of s.trials.slice()) {
    if (t.at > now) continue;
    s.trials.splice(s.trials.indexOf(t), 1);
    const c = t.c;
    c.partner = !fits(s, c.caseNo);
    c.step = 9;
    c.until = now;
    c.asked = c.offered = false;
    // New families have to come by. Without this the four visits from last time counted, and nobody ever came.
    c.plan = false;
    c.round = 0;
    c.tended = c.evaluated = now;
    if (c.life) {
      c.life.at = now;
      c.life.food = c.life.water = 70;
    }
    for (const page of s.album) if (page.index === c.caseNo) page.back = true;
    delete c.asks;
    // Perhaps nobody else lives here just now.
    if (!s.residents) s.residents = [];
    s.residents.push(c);
    if (!s.backs) s.backs = [];
    s.backs.push(c.caseNo);
  }
}
function homeAction(s: Data, a: string, now: number): boolean {
  const p = a.split(":");
  if (p[0] === "haggle") {
    // haggle:<visit>:<which>, or haggle:0:<which> for the friend in hand
    const story = Number(p[1]) === 0 && s.step === 12,
      list = story ? s.suitors : s.family ? s.family.offers : null;
    if (!list || (!story && Number(p[1]) !== s.family.no))
      throw Error("ACTION");
    haggle(s, list[Number(p[2])], story ? "case" + s.caseNo : p[1], p[2]);
    priceOffers(s);
    return true;
  }
  if (p[0] === "backhome") {
    // Welcome home again.
    const n = Number(p[1]);
    if (!s.backs || s.backs.indexOf(n) < 0) throw Error("ACTION");
    s.backs.splice(s.backs.indexOf(n), 1);
    for (const c of s.residents)
      if (c.caseNo === n) c.needs[3] = Math.min(100, c.needs[3] + 6);
    award(s, 6);
    return true;
  }
  return false;
}

// Two different, well-matched visitors for the introduction, also used when
// the ordinary draw for a story produced only one candidate.
function storyHomes(s: Data): Data[] {
  const all: Data[] = [];
  for (let i = 0; i < 48; i++) {
    const p = person(s, "story", s.caseNo, i);
    const match = suit(s, p);
    if (match.why.length) all.push({ p, fit: match.fit, why: match.why, rate: 1 });
  }
  all.sort((a, b) => b.fit - a.fit);
  const first = all[0];
  const other = all.filter(o => o.p.m !== first.p.m && o.p.n !== first.p.n);
  const second = other.filter(o => o.fit <= first.fit - 9 && o.fit >= 72 && o.p.h !== first.p.h && o.p.d !== first.p.d);
  return [first, second[0] || other[0] || all[1]];
}
