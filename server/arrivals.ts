// Who turns up on the pier, and when. Nobody orders an animal: they come when they come, a few hours apart.
// A trip fetches one that waits somewhere else. The journey costs the same whoever it is for.
function gap(s: Data): number {
  const a = lifeData.arrivals,
    // The lighthouse shows more of them the way.
    share = 1 - effect(s, "arrive") / 100;
  return Math.round(
    (a.soon + (a.late - a.soon) * dice(s, "pier", s.pier ? s.pier.k : 0)) *
      share,
  );
}
function arrivals(s: Data, now: number) {
  const a = lifeData.arrivals;
  if (!s.fetched) s.fetched = [];
  if (!s.pier) {
    s.pier = { n: 1, k: 0, at: 0 };
    s.pier.at = now + gap(s);
  }
  const p = s.pier;
  if (s.trip && s.trip.end <= now) {
    const id = s.trip.id || upcoming(s);
    bring(s, id);
    s.fetched.push(id);
    p.n++;
    delete s.trip;
  }
  // Only as many wait as there are places for. When one is taken, the last to come find shelter elsewhere. They keep
  // their number and are the next to be asked.
  const here = queue(s, p.n),
    stay: number[] = [];
  for (const id of here)
    if (s.fetched.indexOf(id) >= 0 || seats(s, others(s, stay).concat(id)))
      stay.push(id);
  if (stay.length < here.length) {
    lineUp(s, stay.concat(here.filter((id) => stay.indexOf(id) < 0)));
    p.n = stay.length;
  }
  // The first friends never keep a new player waiting, and neither does a surprise on the doorstep. If the shelter is
  // full, they stay with a partner shelter.
  const early = upcoming(s) <= a.first;
  if (
    (early || (s.event && eventOf(s.event.id).how === "intake")) &&
    (fits(s, upcoming(s)) || !partnerFull(s))
  ) {
    p.n = Math.max(1, p.n);
    if (early) {
      p.at = Math.max(p.at, now + gap(s));
      return;
    }
  }
  while (p.n < a.most && p.at <= now) {
    const next = whoComes(s, "any", queue(s, p.n));
    if (!next) break;
    lineUp(s, queue(s, p.n).concat(next));
    p.n++;
    p.k++;
    p.at += gap(s);
  }
  // Full: nobody is on the way. After that it takes a few hours again.
  if (p.at <= now) p.at = now + gap(s);
}
// The first in line, as many as asked for.
function queue(s: Data, many: number): number[] {
  const line = [upcoming(s)].concat(s.line || []);
  while (line.length < many) line.push(line[line.length - 1] + 1);
  return line.slice(0, many);
}
function lineUp(s: Data, ids: number[]) {
  for (let i = ids.length - 1; i >= 0; i--) bring(s, ids[i]);
}
// Those on the pier who came by themselves. The others already have a place kept for them.
function others(s: Data, ids: number[]): number[] {
  return ids.filter((id) => s.fetched.indexOf(id) < 0);
}
function welcomed(s: Data, now: number) {
  const p = s.pier;
  if (!p) return;
  if (p.n < 1 && upcoming(s) > lifeData.arrivals.first) throw Error("NOBODY");
  // Nobody was on the way while the pier was full.
  if (p.n >= lifeData.arrivals.most) p.at = Math.max(p.at, now + gap(s));
  p.k++;
  p.n = Math.max(0, p.n - 1);
}
// The next one of the kind asked for who is not on the pier yet and has a place to go to, or 0 when it is full.
function whoComes(s: Data, who: string, beside: number[] = []): number {
  const n = s.pier ? s.pier.n : 0;
  for (const id of queue(s, n + 24).slice(n))
    if (
      (who === "any" || feline(id) === (who === "cat")) &&
      seats(s, others(s, beside).concat(id))
    )
      return id;
  return 0;
}
// Lets one animal go first. The others keep their places behind, so nobody is ever lost.
// The last number in the line is always one nobody has used yet.
function bring(s: Data, caseNo: number) {
  const line = [upcoming(s)].concat(s.line || []);
  while (line[line.length - 1] <= caseNo) line.push(line[line.length - 1] + 1);
  s.line = line.filter((n: number) => n !== caseNo);
  s.seq = caseNo;
}
function nextInLine(s: Data, n: number): number {
  return s.line && s.line.length ? s.line.shift() : n + 1;
}
function tripCost(s: Data, who: string): number {
  const t = lifeData.arrivals.trip,
    full = t.base + t.each * level(s.xp);
  // Whoever needs it most is always the cheapest journey: other shelters help to pay.
  return Math.round(full * (who === "any" ? 0.05 : 0.1)) * 10;
}
function tripTime(s: Data): number {
  return lifeData.arrivals.trip.time - 60 * effect(s, "trip");
}
function tripAction(s: Data, a: string, now: number): boolean {
  const p = a.split(":");
  if (p[0] === "trip") {
    // trip:<dog, cat or any>:<price>
    if (["dog", "cat", "any"].indexOf(p[1]) < 0) throw Error("ACTION");
    if (level(s.xp) < lifeData.arrivals.trip.level) throw Error("LOCKED");
    if (s.trip) throw Error("AWAY");
    const id = whoComes(s, p[1]);
    if (!id) throw Error("FULL");
    const cost = tripCost(s, p[1]);
    if (Number(p[2]) !== cost) throw Error("PRICE");
    credit(s, "trip:" + s.revision, -cost, now);
    // Out of the line and into the van: a place is kept from now on.
    bring(s, id);
    s.seq = nextInLine(s, id);
    s.trip = { who: p[1], id: id, start: now, end: now + tripTime(s) };
    if (s.farm) count(s, "trip");
    // Somebody nobody else went out for.
    hearts(s, 2, "trip", now);
    return true;
  }
  if (p[0] === "first") {
    // first:<animal>: another of those on the pier comes in before the rest.
    const id = Number(p[1]),
      here = [upcoming(s)].concat(s.line || []);
    while (here.length < s.pier.n) here.push(here[here.length - 1] + 1);
    if (here.slice(0, s.pier.n).indexOf(id) < 0) throw Error("ACTION");
    bring(s, id);
    return true;
  }
  if (p[0] === "home" && p[1] === "trip") {
    if (!s.trip) throw Error("ACTION");
    pay(s, price(s.trip.end - now), Number(p[2]));
    s.trip.end = now;
    return true;
  }
  return false;
}
