// The player's own shelter: where every building stands and every item they have placed.
// The client applies the same rules while planning; this file decides.
interface Ground {
  spots: Record<string, number[]>;
  decor: any[][];
}
const itemLimit = 480;
function tile(x: number, z: number): string {
  const line = groundData.map[z - groundData.origin[1]];
  return (line && line.charAt(x - groundData.origin[0])) || " ";
}
function zoneOf(id: number): number {
  return groundData.areaof[id];
}
function footprint(
  x: number,
  z: number,
  w: number,
  d: number,
  r: number,
): number[] {
  const a = r % 2 ? d : w,
    b = r % 2 ? w : d;
  return [x - Math.floor(a / 2), z - Math.floor(b / 2), a, b];
}
function buildingWidth(id: string): number {
  return groundData.wide.indexOf(Number(id)) >= 0 ? 6 : 4;
}
// Every plot in an open area has a place, built or not. New areas start from the plan.
function plan(lvl: number, saved: Data): Record<string, number[]> {
  const spots: Record<string, number[]> = {};
  groundData.homes.forEach((p: number[], i: number) => {
    spots["h" + i] = saved["h" + i] || p;
  });
  for (const id in groundData.plots)
    if (
      groundData.docks.indexOf(Number(id)) < 0 &&
      lvl >= groundData.zones[zoneOf(Number(id))][0]
    )
      spots[id] = saved[id] || groundData.plots[id];
  return spots;
}
// Cells are numbered row by row; typed lists keep this quick inside the game server.
// Uncleared stumps and rocks fill one cell each. Clearing gets dearer further from the pier.
function clearCost(zone: number): number {
  return [60, 220, 800, 2400, 6000][zone];
}
function groundError(
  g: Ground,
  lvl: number,
  cleared?: Record<string, number>,
): string {
  let open = 0;
  while (
    open + 1 < groundData.zones.length &&
    lvl >= groundData.zones[open + 1][0]
  )
    open++;
  const left = groundData.origin[0],
    top = groundData.origin[1],
    wide = groundData.map[0].length,
    high = groundData.map.length,
    used: boolean[][] = [[], []],
    solid: boolean[] = [];
  const lay = (box: number[], layer: number, walk: boolean): string => {
    for (let z = box[1]; z < box[1] + box[3]; z++)
      for (let x = box[0]; x < box[0] + box[2]; x++) {
        const area = "abcdefghij".indexOf(tile(x, z)),
          at = (z - top) * wide + x - left;
        if (area < 0 || area > open) return "LAND";
        if (used[layer][at]) return "OVERLAP";
        used[layer][at] = true;
        if (layer && !walk) solid[at] = true;
      }
    return "";
  };
  const valid = (p: any[]) =>
    p.every((n) => typeof n === "number" && isFinite(n) && n % 1 === 0) &&
    p[2] >= 0 &&
    p[2] < 4;
  if (cleared)
    groundData.wild.forEach((w: number[], i: number) => {
      if (cleared[i] || w[3] > open) return;
      const at = (w[2] - top) * wide + w[1] - left;
      used[0][at] = used[1][at] = solid[at] = true;
    });
  const doors: number[] = [];
  for (const id in g.spots) {
    const p = g.spots[id];
    if (p.length !== 3 || !valid(p)) return "SHAPE";
    // Garden beds (f0, f1 ...) can be walked on; workshops (w_...) have no door to keep clear.
    const own = /^[fw]/.test(id) ? stationSize(id) : null,
      b = footprint(
        p[0],
        p[1],
        own ? own[0] : buildingWidth(id),
        own ? own[1] : 4,
        p[2],
      ),
      bad = lay(b, 1, id.charAt(0) === "f");
    if (bad) return bad;
    if (own) continue;
    const door = [
      [p[0], b[1] + b[3]],
      [b[0] + b[2], p[1]],
      [p[0], b[1] - 1],
      [b[0] - 1, p[1]],
    ][p[2]];
    doors.push((door[1] - top) * wide + door[0] - left);
  }
  for (const t of g.decor) {
    const c = Object.prototype.hasOwnProperty.call(groundData.catalog, t[0])
      ? groundData.catalog[t[0]]
      : null;
    if (t.length !== 4 || !c || !valid(t.slice(1))) return "SHAPE";
    const bad = lay(footprint(t[1], t[2], c.w, c.d, t[3]), c.layer, !!c.walk);
    if (bad) return bad;
  }
  // Staff and animals must be able to walk from the pier to every door.
  const land: string = groundData.map.join(""),
    seen: boolean[] = [],
    queue = [(7 - top) * wide - left];
  while (queue.length) {
    const at = queue.pop()!;
    if (at < 0 || at >= wide * high || seen[at] || solid[at]) continue;
    const c = land.charAt(at);
    if (c === " " || c === "#") continue;
    seen[at] = true;
    // The outer columns are sea, so rows never run into each other.
    queue.push(at - 1, at + 1, at - wide, at + wide);
  }
  return doors.every((at) => seen[at]) ? "" : "DOOR";
}
// Nearest free place, ring by ring. Used for new stations and for shelters from before they existed.
function freeSpot(
  g: Ground,
  lvl: number,
  w: number,
  d: number,
  x0: number,
  z0: number,
  cleared?: Record<string, number>,
): number[] {
  const used: Record<string, boolean> = {},
    fill = (b: number[]) => {
      for (let x = b[0]; x < b[0] + b[2]; x++)
        for (let z = b[1]; z < b[1] + b[3]; z++) used[x + "," + z] = true;
    };
  let open = 0;
  while (
    open + 1 < groundData.zones.length &&
    lvl >= groundData.zones[open + 1][0]
  )
    open++;
  for (const id in g.spots) {
    const p = g.spots[id],
      own = /^[fw]/.test(id) ? stationSize(id) : [buildingWidth(id), 4],
      b = footprint(p[0], p[1], own[0], own[1], p[2]);
    fill(b);
    // Leave the step in front of a door free.
    if (!/^[fw]/.test(id)) {
      used[p[0] + "," + (b[1] + b[3])] = true;
      used[p[0] - 1 + "," + (b[1] + b[3])] = true;
    }
  }
  for (const t of g.decor) {
    const c = groundData.catalog[t[0]];
    if (c && c.layer) fill(footprint(t[1], t[2], c.w, c.d, t[3]));
  }
  if (cleared)
    groundData.wild.forEach((c: number[], i: number) => {
      if (!cleared[i]) used[c[1] + "," + c[2]] = true;
    });
  for (let ring = 0; ring < 60; ring++)
    for (let dz = -ring; dz <= ring; dz++)
      for (let dx = -ring; dx <= ring; dx++) {
        if (Math.max(Math.abs(dx), Math.abs(dz)) !== ring) continue;
        const b = footprint(x0 + dx, z0 + dz, w, d, 0);
        let ok = true;
        for (let x = b[0]; ok && x < b[0] + b[2]; x++)
          for (let z = b[1]; ok && z < b[1] + b[3]; z++) {
            const area = "abcdefghij".indexOf(tile(x, z));
            ok = area >= 0 && area <= open && !used[x + "," + z];
          }
        if (ok) return [x0 + dx, z0 + dz, 0];
      }
  throw Error("LAND");
}
function placed(g: Ground): Record<string, number> {
  const n: Record<string, number> = {};
  for (const t of g.decor) n[t[0]] = (n[t[0]] || 0) + 1;
  return n;
}
// Shelters from before the wild ground: whatever already stands somewhere has been cleared.
function wild(s: Data) {
  if (s.cleared) return;
  s.cleared = {};
  const busy: Record<string, boolean> = {},
    fill = (b: number[]) => {
      for (let x = b[0]; x < b[0] + b[2]; x++)
        for (let z = b[1]; z < b[1] + b[3]; z++) busy[x + "," + z] = true;
    };
  for (const id in s.ground.spots) {
    const p = s.ground.spots[id],
      own = /^[fw]/.test(id) ? stationSize(id) : [buildingWidth(id), 4];
    fill(footprint(p[0], p[1], own[0], own[1], p[2]));
  }
  for (const t of s.ground.decor) {
    const c = groundData.catalog[t[0]];
    if (c) fill(footprint(t[1], t[2], c.w, c.d, t[3]));
  }
  groundData.wild.forEach((w: number[], i: number) => {
    if (busy[w[1] + "," + w[2]]) s.cleared[i] = 1;
  });
  if (groundError(s.ground, level(s.xp), s.cleared))
    // A doorway would be blocked by something new. Then the old shelter keeps all of its ground.
    groundData.wild.forEach((w: number[], i: number) => {
      s.cleared[i] = 1;
    });
}
function clearWild(s: Data, a: string, now: number) {
  const p = a.split(":"),
    n = Number(p[1]),
    w = groundData.wild[n];
  if (!w || !s.cleared || s.cleared[n]) throw Error("ACTION");
  if (level(s.xp) < groundData.zones[w[3]][0]) throw Error("LOCKED");
  const cost = clearCost(w[3]);
  if (Number(p[2]) !== cost) throw Error("PRICE");
  credit(s, "clear:" + n, -cost, now);
  s.cleared[n] = 1;
  award(s, 6 + 10 * w[3]);
  count(s, "clear");
  luck(s, "clear");
  // Under every seventh one something shiny.
  if (dice(s, "under", String(n)) < 0.15) s.gems++;
  s.gridRevision = (s.gridRevision || 0) + 1;
}
// Runs on every request. Opens the plan for new areas and hands over their first items.
// Nobody can build on closed ground, so a new area always has room for its own set
// (tools/ground.py proves the full plan). Only saves from before this rule can clash.
function grounds(s: Data) {
  const lvl = level(s.xp),
    moved = !s.ground && s.layout;
  if (!s.ground) {
    const saved: Data = {};
    (s.layout || []).forEach((p: Data, i: number) => {
      saved["h" + i] = [p.x, p.z, p.r];
    });
    s.ground = { spots: plan(1, saved), decor: [] };
    if (moved && groundError(s.ground, 1)) s.ground.spots = plan(1, {});
    delete s.layout;
    s.items = {};
    s.areas = 0;
  }
  while (
    s.areas < groundData.zones.length &&
    lvl >= groundData.zones[s.areas][0]
  ) {
    const kept = s.ground.spots;
    s.ground.spots = plan(groundData.zones[s.areas][0], kept);
    for (const id in kept) if (/^[fw]/.test(id)) s.ground.spots[id] = kept[id];
    const set = groundData.sets[s.areas];
    for (const t of set) {
      s.items[t[0]] = (s.items[t[0]] || 0) + 1;
      const more = s.ground.decor.concat([t]);
      if (
        !moved ||
        s.areas ||
        !groundError({ spots: s.ground.spots, decor: more }, lvl)
      )
        s.ground.decor = more;
    }
    s.areas++;
  }
}
function saveGround(s: Data, text: string, now: number) {
  if (text.length > 28000) throw Error("LAYOUT");
  const g = JSON.parse(text);
  if (!g || !g.spots || !Array.isArray(g.decor) || g.decor.length > itemLimit)
    throw Error("LAYOUT");
  const lvl = level(s.xp),
    want = Object.keys(plan(lvl, {})).concat(stations(s)).sort().join();
  if (Object.keys(g.spots).sort().join() !== want) throw Error("LAYOUT");
  for (const id in g.spots)
    if (!Array.isArray(g.spots[id])) throw Error("LAYOUT");
  for (const t of g.decor) if (!Array.isArray(t)) throw Error("LAYOUT");
  const bad = groundError(g, lvl, s.cleared);
  if (bad) throw Error(bad);
  const count = placed(g);
  for (const k in count) if (count[k] > (s.items[k] || 0)) throw Error("STOCK");
  const before = s.ground.decor;
  s.ground = { spots: g.spots, decor: g.decor };
  siteWork(s, before, g.decor, now);
  // Keep occupied houses through rotation, reordering and moves. Stored homes release their residents.
  const matches = (a: any[], b: any[]) => a[0] === b[0] && a[1] === b[1] && a[2] === b[2];
  const moves: Data = {};
  for (const c of s.residents || []) {
    if (!c.den || g.decor.some((t: any[]) => matches(t, c.den))) continue;
    const kind = c.den[0];
    if (!moves[kind]) {
      const gone = before.filter((t: any[]) => t[0] === kind && !g.decor.some((u: any[]) => matches(t, u)));
      const fresh = g.decor.filter((t: any[]) => t[0] === kind && !before.some((u: any[]) => matches(t, u)) && !siteAt(s, t[1], t[2]));
      moves[kind] = {};
      for (let i = 0; i < gone.length && i < fresh.length; i++)
        moves[kind][gone[i].slice(0, 3).join()] = fresh[i].slice(0, 3);
    }
    c.den = moves[kind][c.den.join()];
    if (!c.den) delete c.den;
  }
  s.gridRevision = (s.gridRevision || 0) + 1;
}
// Items cost ordinary coins and never change care results. The price is confirmed by the client.
function buyItem(s: Data, a: string, now: number) {
  const part = a.split(":"),
    k = part[1];
  if (!Object.prototype.hasOwnProperty.call(groundData.catalog, k))
    throw Error("ITEM");
  const c = groundData.catalog[k];
  if (level(s.xp) < c.level) throw Error("LOCKED");
  onSale(c, now);
  const cost = homePrice(s, k);
  if (Number(part[2]) !== cost) throw Error("PRICE");
  let total = 0;
  for (const i in s.items) total += s.items[i];
  if (total >= itemLimit * 5) throw Error("LIMIT");
  if (c.gems) {
    pay(s, cost, cost);
    if (s.farm) count(s, "rare");
  } else credit(s, "item:" + k + ":" + s.revision, -cost, now);
  if (s.farm) count(s, "decor");
  s.items[k] = (s.items[k] || 0) + 1;
  bought(s, k);
}
// Another nature for the same island. Bought once, then free to switch between. Nothing that is built ever moves.
function chooseIsland(s: Data, a: string, now: number) {
  const part = a.split(":"),
    id = part[1];
  if (!Object.prototype.hasOwnProperty.call(groundData.islands, id))
    throw Error("ITEM");
  const it = groundData.islands[id];
  if (!s.maps) s.maps = ["fjord"];
  if (s.maps.indexOf(id) < 0) {
    if (level(s.xp) < it[2] || groundData.seasons.indexOf(id) >= 0)
      throw Error("LOCKED");
    const cost = it[4] || it[3];
    if (Number(part[2]) !== cost) throw Error("PRICE");
    if (it[4]) pay(s, cost, cost);
    else credit(s, "map:" + id, -cost, now);
    s.maps.push(id);
  }
  s.map = id;
}
