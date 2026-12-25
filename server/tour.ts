// The guided start. The player walks through the shelter with Daria, chooses three things for free and puts
// them where they like. Progress is stored, so the tour goes on where it stopped on any phone.
const tourLast = 13;
// The longer walk of newer apps. Each stop has a name; the number beside it is where an older app would be.
const guideStops: any[][] = [
  ["hello", 0],
  ["home", 1],
  ["raise", 2],
  ["intake", 2],
  ["fill", 3],
  ["wash", 4],
  ["cuddle", 5],
  ["play", 5],
  ["romp", 6],
  ["reap", 6],
  ["sow", 7],
  ["make", 7],
  ["take", 8],
  ["parcel", 8],
  ["house", 9],
  ["family", 10],
  ["green", 10],
  ["goals", 11],
  ["me", 11],
  ["name", 12],
];
const kitChoices: Record<string, string[]> = {
  home: ["doghouse", "cathouse", "doghouse2"],
  play: ["seesaw", "dogpool", "ballpit"],
  green: ["bubblegum", "lilactree", "mintmaple"],
};
function tourState(s: Data) {
  // Players from before the tour already know their way around.
  if (s.tour === undefined) s.tour = 99;
  if (!s.kit) s.kit = {};
  // Where an older app left off.
  if (s.tour >= 99) s.guide = 99;
  else if (s.guide === undefined || guideStops[s.guide][1] < s.tour) {
    s.guide = 0;
    while (guideStops[s.guide][1] < s.tour) s.guide++;
  }
}
// What Daria has ready at each stop, so that whoever owns nothing yet can really do it.
function tourGift(s: Data, name: string, now: number) {
  if (name === "fill") {
    s.farm.store.dryfood = (s.farm.store.dryfood || 0) + 6;
    const guest = housemates(s).filter(c => !c.mine).pop() || housemates(s).pop();
    if (guest) s.guidePet = guest.caseNo;
  }
  // The beds she points at are ripe, and what was picked is enough for the first mash.
  if (name === "reap")
    for (let i = 0; i < s.farm.beds.length; i++)
      if (s.farm.beds[i] === 0)
        s.farm.beds[i] = {
          g: "carrot",
          at: now - goodsData.goods.carrot.time,
          end: now,
        };
  for (const c of s.residents || []) {
    if (c.partner || (s.guidePet !== undefined && c.caseNo !== s.guidePet)) continue;
    if (name === "cuddle") c.wish = { k: "cuddle", g: "", at: now };
    if (name === "romp" && c.life) c.life.energy = Math.max(c.life.energy, 70);
  }
  if (name === "parcel") {
    // A first parcel that asks for just what came out of the pot.
    const t = s.farm.tickets[0];
    t.want = [["mash", 1]];
    t.coins = 26;
    t.xp = 8;
    t.who = 0;
    t.ready = now;
  }
}
function tourAction(s: Data, a: string, now: number): boolean {
  // Things in the playroom are play too.
  const p = a.replace(/^frolic:/, "romp:").split(":");
  if (p[0] === "kit") {
    if (s.tour >= 99 || !has(kitChoices, p[1]) || has(s.kit, p[1]))
      throw Error("ACTION");
    if (kitChoices[p[1]].indexOf(p[2]) < 0) throw Error("ITEM");
    const at = [Number(p[3]), Number(p[4]), Number(p[5])];
    for (const n of at)
      if (n % 1 || !(n > -100 && n < 100)) throw Error("PLAN");
    const next = JSON.parse(JSON.stringify(s.ground));
    next.decor.push([p[2], at[0], at[1], at[2]]);
    const bad = groundError(next, level(s.xp), s.cleared);
    if (bad) throw Error(bad);
    s.ground = next;
    s.items[p[2]] = (s.items[p[2]] || 0) + 1;
    s.kit[p[1]] = p[2];
    // It has to be put up first, like everything else. This one can be finished at once for free.
    if (siteTime(p[2])) startSite(s, p[2], at[0], at[1], true, now);
    s.gridRevision = (s.gridRevision || 0) + 1;
    award(s, 5);
    return true;
  }
  if (p[0] === "guide" && Number(p[1]) !== 99) {
    const n = Number(p[1]);
    if (s.tour >= 99 || n !== s.guide + 1 || n > guideStops.length)
      throw Error("ACTION");
    s.guide = n;
    if (n < guideStops.length) {
      s.tour = guideStops[n][1];
      tourGift(s, guideStops[n][0], now);
    } else finishTour(s, now);
    return true;
  }
  if (p[0] !== "tour" && p[0] !== "guide") return false;
  const n = Number(p[1]);
  if (s.tour >= 99) throw Error("ACTION");
  if (n === 99) {
    // Skipped: what was not chosen yet waits in the shed, so nobody loses anything.
    for (const k in kitChoices)
      if (!has(s.kit, k)) {
        const it = kitChoices[k][0];
        s.items[it] = (s.items[it] || 0) + 1;
        s.kit[k] = it;
        bought(s, it, true);
      }
    s.tour = s.guide = 99;
    return true;
  }
  if (n !== s.tour + 1 || n > tourLast) throw Error("ACTION");
  s.tour = n;
  // Daria brings the first bag of food, so the bowl can really be filled.
  if (n === 3) tourGift(s, "fill", now);
  if (n === 6) tourGift(s, "reap", now);
  if (n === tourLast) finishTour(s, now);
  return true;
}
function finishTour(s: Data, now: number) {
  s.tour = s.guide = 99;
  credit(s, "tour", 150, now);
  s.gems += 3;
  award(s, 15);
}
