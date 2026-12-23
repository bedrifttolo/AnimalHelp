// The guided start. The player walks through the shelter with Ada, chooses three things for free and puts
// them where they like. Progress is stored, so the tour goes on where it stopped on any phone.
const tourLast = 13;
const kitChoices: Record<string, string[]> = {
  home: ["doghouse", "cathouse", "doghouse2"],
  play: ["seesaw", "dogpool", "ballpit"],
  green: ["bubblegum", "lilactree", "mintmaple"],
};
function tourState(s: Data) {
  // Players from before the tour already know their way around.
  if (s.tour === undefined) s.tour = 99;
  if (!s.kit) s.kit = {};
}
function tourAction(s: Data, a: string, now: number): boolean {
  const p = a.split(":");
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
    s.gridRevision = (s.gridRevision || 0) + 1;
    award(s, 5);
    return true;
  }
  if (p[0] !== "tour") return false;
  const n = Number(p[1]);
  if (s.tour >= 99) throw Error("ACTION");
  if (n === 99) {
    // Skipped: what was not chosen yet waits in the shed, so nobody loses anything.
    for (const k in kitChoices)
      if (!has(s.kit, k)) {
        const it = kitChoices[k][0];
        s.items[it] = (s.items[it] || 0) + 1;
        s.kit[k] = it;
      }
    s.tour = 99;
    return true;
  }
  if (n !== s.tour + 1 || n > tourLast) throw Error("ACTION");
  s.tour = n;
  // Ada brings the first bag of food, so the bowl can really be filled.
  if (n === 3) s.farm.store.dryfood = (s.farm.store.dryfood || 0) + 6;
  // The beds she points at are ripe, and what was picked is enough for the first mash.
  if (n === 6)
    for (let i = 0; i < s.farm.beds.length; i++)
      if (s.farm.beds[i] === 0)
        s.farm.beds[i] = {
          g: "carrot",
          at: now - goodsData.goods.carrot.time,
          end: now,
        };
  if (n === tourLast) {
    s.tour = 99;
    credit(s, "tour", 150, now);
    s.gems += 3;
    award(s, 15);
  }
  return true;
}
