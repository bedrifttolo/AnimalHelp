// One shelter that belongs to whoever makes the game. It is finished, and everybody may look around in it without being
// friends. Which account it is stands in a row only the server can write, so a name alone never opens anything.
const openHouse = () => ({ collection: "house", key: "open", userId: nobody });
const hostName = "Tolo (Owner)",
  hostLogin = "tolo_owner";
function hostOf(nk: any): string {
  const row = nk.storageRead([openHouse()])[0];
  return row ? row.value.user : "";
}
// The feast of the day decides, then the season. Each kind of place takes its things from the first list that has any.
function sceneFor(s: Data, now: number) {
  const cal = calendar(now);
  return { key: cal.season + ":" + cal.feast, from: [cal.feast, cal.season] };
}
// Puts away what belonged to the last season and sets out the new. Whatever the owner has placed or moved stays, and a
// place somebody has built on is simply left out. Returns whether anything changed.
function dressHouse(s: Data, now: number): boolean {
  const o = s.open;
  if (!o || !s.ground) return false;
  const scene = sceneFor(s, now);
  if (o.on === scene.key) return false;
  const same = (a: any[], b: any[]) => a.join() === b.join(),
    decor = s.ground.decor.filter((t: any[]) => !(o.put || []).some((p: any[]) => same(p, t))),
    put: any[][] = [],
    nth: Record<string, number> = {},
    used: Record<string, boolean> = {},
    cells = (t: any[]) => {
      const c = groundData.catalog[t[0]],
        b = footprint(t[1], t[2], c.w, c.d, t[3]),
        out: string[] = [];
      for (let x = b[0]; x < b[0] + b[2]; x++)
        for (let z = b[1]; z < b[1] + b[3]; z++) out.push(x + "," + z);
      return out;
    };
  for (const t of decor)
    if (groundData.catalog[t[0]].layer) for (const c of cells(t)) used[c] = true;
  for (const place of o.slots) {
    const kind = place[0],
      name = scene.from.filter((k) => k && o.scenes[k] && o.scenes[k][kind])[0],
      list = name ? o.scenes[name][kind] : [];
    if (!list.length || decor.length + put.length >= itemLimit) continue;
    nth[kind] = (nth[kind] || 0) + 1;
    const k = list[(nth[kind] - 1) % list.length];
    if (!k || !has(groundData.catalog, k)) continue;
    const t = [k, place[1], place[2], place[3]],
      on = cells(t);
    if (on.some((c) => used[c])) continue;
    on.forEach((c) => (used[c] = true));
    put.push(t);
  }
  // A door must never be blocked by a snowman. Only the thing that is in the way is left out.
  const lvl = level(s.xp),
    stands = (more: any[][]) => !groundError({ spots: s.ground.spots, decor: decor.concat(more) }, lvl, s.cleared);
  o.put = put;
  if (!stands(put)) {
    o.put = [];
    for (const t of put) if (stands(o.put.concat([t]))) o.put.push(t);
  }
  s.ground.decor = decor.concat(o.put);
  o.on = scene.key;
  // Everything on show is owned, or the shelter could not be rearranged.
  const count = placed(s.ground);
  for (const k in count) s.items[k] = Math.max(s.items[k] || 0, count[k]);
  for (const c of s.residents || [])
    if (c.den && !s.ground.decor.some((t: any[]) => same(t.slice(0, 3), c.den))) delete c.den;
  s.gridRevision = (s.gridRevision || 0) + 1;
  return true;
}
// What a visitor sees is dressed for today. The first visitor of a new season also saves it, so the work is done once.
// Two at the same moment, or the owner playing just then, is fine: the next visitor saves it instead.
function dressForVisit(nk: any, row: Data, now: number) {
  const s = row.value;
  if (!dressHouse(s, now)) return;
  try {
    saveMain(nk, row.userId, s, row.version);
  } catch (e) {}
}
// The name on the pinned row, for everyone who opens the list of friends. "" and nothing pinned without an open house.
function hostCard(req: Data, row: Data | undefined): Data | null {
  if (!row) return null;
  const s = row.value;
  return { id: row.userId, name: s.user || hostName, level: level(s.xp), nation: s.nation || "", me: wornFor(req, s.me) };
}
// Owner's side only, through office(). Makes the account the first time. After that it takes a clear "replace" to change
// what stands there, and friends, letters and purchases stay with the account.
function openDoors(nk: any, req: Data): Data {
  const user = hostOf(nk);
  if (user && !req.replace) return { code: "EXISTS", id: user };
  if (!req.state || !req.state.ground || !req.email || String(req.password || "").length < 16) return { code: "INVALID" };
  if (groundError(req.state.ground, level(req.state.xp), req.state.cleared)) return { code: "SHAPE" };
  let id = "";
  try {
    id = nk.authenticateEmail(req.email, req.password, hostLogin, true).userId;
  } catch (e) {
    return { code: "PASSWORD" };
  }
  if (user && user !== id) return { code: "OTHER", id: user };
  nk.accountUpdateId(id, hostLogin, hostName);
  const s = req.state,
    old = nk.storageRead([mainKey(id)])[0];
  s.friendCode = id;
  s.user = hostName;
  s.userAt = 0;
  if (old) for (const k of ["social", "orders", "purse", "purchased", "history", "revision"]) if (old.value[k] !== undefined) s[k] = old.value[k];
  const at = openHouse();
  saveMain(nk, id, s, old ? old.version : "*", [
    { collection: at.collection, key: at.key, userId: at.userId, value: { user: id }, permissionRead: 0, permissionWrite: 0 },
  ]);
  return { code: "OK", id: id };
}
// Signing in with a password is for accounts made on the owner's side. Nobody can make one from outside, so the game
// never collects a player's e-mail address.
function knownOnly(ctx: Data, logger: any, nk: any, data: any) {
  data.create = false;
  return data;
}
// Doors the server program has from before and the game never uses. Left open, a tampered app could add an address, or
// show itself to children under any name at all, past the rules in online().
function notUsed(): any {
  throw Error("Not used in this game");
}
