// Hourly offers. A pure function of stored state and server time, so a load without a write
// always shows the same offers that a later write will store.
function activities(s: Data): number[] {
  const list: number[] = [];
  for (const b of buildings)
    if (s.built[b.id] && b.effects.some((e: Data) => e.type === "activity"))
      list.push(b.id);
  return list;
}
function offers(s: Data, now: number) {
  if (!s.built[8]) return;
  const hour = Math.floor(now / 3600),
    pool = activities(s),
    limit = 6 + effect(s, "pool");
  if (!s.offers) {
    s.offers = [];
    s.offerHour = hour - 1;
  }
  // A clock moved backwards never hands out the same hour twice.
  for (
    let h = Math.max(s.offerHour + 1, hour - limit + 1);
    h <= hour && s.offers.length < limit;
    h++
  )
    s.offers.push({ hour: h, id: pool[(h * 7) % pool.length] });
  s.offerHour = Math.max(s.offerHour, hour);
}
function offerAction(s: Data, a: string, now: number) {
  const parts = a.split(":"),
    hour = Number(parts[1]);
  let i = 0;
  while (s.offers && i < s.offers.length && s.offers[i].hour !== hour) i++;
  if (!s.offers || i === s.offers.length) throw Error("OFFER");
  const o = s.offers[i];
  if (parts[0] === "swap") {
    const pool = activities(s);
    o.id = pool[(pool.indexOf(o.id) + 1) % pool.length];
    return;
  }
  s.offers.splice(i, 1);
  credit(s, "offer:" + hour, 12 + 8 * (s.built[o.id] - 1), now);
  award(s, 5 + 2 * (s.built[o.id] - 1));
}
// Sum of a simple effect over finished buildings, or automatic ones reached by level.
function effect(s: Data, type: string): number {
  let sum = 0;
  for (const b of buildings)
    if (s.built[b.id] || (b.shape === "none" && level(s.xp) >= b.id))
      for (const e of b.effects) if (e.type === type) sum += e.n;
  return sum;
}
function kindOf(caseNo: number, home: number) {
  const k = caseNo % 10;
  if (k === 3) return "reunion";
  if (k === 8) return "foster";
  if (k === 9) return home === 1 ? "memory" : "comfort";
  return "home";
}
