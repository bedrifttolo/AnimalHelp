// Ads the player chooses to watch: a few films give a small, fixed number of diamonds. The server counts, never the
// phone. One round is a little less than what the films are likely to pay, so the packs keep their value.
const adDeal = { need: 3, gems: 2, pause: 4 * 3600, rounds: 3, level: 3 };
function adBook(s: Data, now: number): Data {
  const a = (s.ads = s.ads || { n: 0, paid: [], open: [] });
  a.paid = a.paid.filter((t: number) => t > now - 86400);
  // A film that was started an hour ago is not coming back.
  a.open = a.open.filter((o: Data) => o.at > now - 3600);
  return a;
}
// When the next round opens: four hours after the last one, and never more than three in any 24 hours. It counts
// from when they were paid, so changing the clock or waiting for midnight gives nothing.
function adNext(a: Data): number {
  const p = a.paid;
  if (!p.length) return 0;
  const rest = p[p.length - 1] + adDeal.pause;
  return p.length < adDeal.rounds
    ? rest
    : Math.max(rest, p[p.length - adDeal.rounds] + 86400);
}
function adView(s: Data, now: number): Data {
  const a = adBook(s, now);
  return {
    n: a.n,
    need: adDeal.need,
    gems: adDeal.gems,
    level: adDeal.level,
    left: Math.max(0, adDeal.rounds - a.paid.length),
    rounds: adDeal.rounds,
    next: adNext(a) > now ? adNext(a) : 0,
  };
}
function adStart(s: Data, id: string, now: number): string {
  const a = adBook(s, now);
  if (level(s.xp) < adDeal.level) return "LEVEL";
  if (adNext(a) > now) return "REST";
  a.open.push({ id: id, at: now });
  if (a.open.length > 3) a.open.shift();
  return "OK";
}
// One ticket is one film, once. Returns the diamonds that were paid out, or -1 for a ticket we do not know.
function adSeen(s: Data, id: any, now: number): number {
  const a = adBook(s, now),
    at = a.open.map((o: Data) => o.id).indexOf(id);
  if (at < 0) return -1;
  a.open.splice(at, 1);
  a.n++;
  if (a.n < adDeal.need) return 0;
  a.n = 0;
  // Tickets from before the reward cannot start the next round during the pause.
  a.open = [];
  a.paid.push(now);
  s.gems += adDeal.gems;
  return adDeal.gems;
}
// Google tells tools/ad-gate.mjs, which checks the signature and passes it on through the owner's channel.
function adNews(nk: any, req: Data): string {
  if (typeof req.user !== "string" || !/^[0-9a-f-]{36}$/.test(req.user))
    return "INVALID";
  for (let i = 0; i < 4; i++) {
    const row = nk.storageRead([mainKey(req.user)])[0];
    if (!row) return "NOBODY";
    const s = JSON.parse(JSON.stringify(row.value));
    if (adSeen(s, req.ticket, Math.floor(Date.now() / 1000)) < 0) return "USED";
    try {
      saveMain(nk, req.user, s, row.version);
      return "OK";
    } catch (e) {}
  }
  return "CONFLICT";
}
