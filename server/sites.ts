// Under construction. Houses, play things, trees and other large pieces take a while to put up. A piece is unbuilt
// from the day it is bought until its first site is finished; afterwards it can be moved and stored freely.
// Gifts and everything in the guided start can be finished at once for free.
const instant = ["path", "flag"];
function siteTime(kind: string): number {
  const c = has(groundData.catalog, kind) ? groundData.catalog[kind] : null;
  if (!c || !c.layer || c.walk || instant.indexOf(c.group) >= 0) return 0;
  if (!has(lifeData.homes, kind) && c.w * c.d < 2) return 0;
  const t = c.gems ? 1800 : Math.min(14400, 60 + 1.2 * c.price);
  return Math.round(t / 30) * 30;
}
function bought(s: Data, kind: string, free = false) {
  if (!siteTime(kind)) return;
  if (!s.raw) s.raw = {};
  if (!s.raw[kind]) s.raw[kind] = [0, 0];
  s.raw[kind][0]++;
  if (free) s.raw[kind][1]++;
}
function siteAt(s: Data, x: number, z: number): Data | null {
  for (const j of s.sites || []) if (j.x === x && j.z === z) return j;
  return null;
}
// Compares the plan before and after. Moved sites keep their clock, stored ones go back to the shed unbuilt.
function siteWork(s: Data, before: any[][], after: any[][], now: number) {
  if (!s.raw && !s.sites) return;
  const kinds: Data = {};
  for (const k in s.raw || {}) kinds[k] = 1;
  for (const j of s.sites || []) kinds[j.k] = 1;
  for (const k in kinds) {
    const at = (list: any[][]) =>
        list.filter((t) => t[0] === k).map((t) => t.slice(1)),
      same = (a: any[], b: any[]) => a[0] === b[0] && a[1] === b[1],
      old = at(before),
      now_ = at(after),
      fresh = now_.filter((a) => !old.some((b) => same(a, b))),
      gone = old.filter((a) => !now_.some((b) => same(a, b)));
    for (const j of (s.sites || []).filter((x: Data) => x.k === k)) {
      if (!gone.some((b) => same(b, [j.x, j.z]))) continue;
      gone.splice(gone.map((b) => same(b, [j.x, j.z])).indexOf(true), 1);
      const to = fresh.shift();
      if (to) {
        j.x = to[0];
        j.z = to[1];
      } else {
        s.sites.splice(s.sites.indexOf(j), 1);
        bought(s, k, !!j.free);
      }
    }
    const left = s.raw && s.raw[k];
    let more = fresh.length - gone.length;
    while (left && left[0] > 0 && more > 0) {
      const to = fresh.pop()!;
      startSite(s, k, to[0], to[1], left[1] > 0, now);
      left[0]--;
      if (left[1] > 0) left[1]--;
      more--;
    }
    if (left && !left[0]) delete s.raw[k];
  }
}
function startSite(
  s: Data,
  kind: string,
  x: number,
  z: number,
  free: boolean,
  now: number,
) {
  if (!s.sites) s.sites = [];
  s.sites.push({
    k: kind,
    x: x,
    z: z,
    start: now,
    end: now + siteTime(kind),
    free: free ? 1 : 0,
  });
}
function sitesDone(s: Data, now: number) {
  if (!s.sites) return;
  const n = s.sites.length;
  s.sites = s.sites.filter((j: Data) => j.end > now);
  if (n !== s.sites.length) count(s, "raised", n - s.sites.length);
}
// During the guided start a few waits can be skipped for nothing, so everybody learns what the lightning does.
const freeSkips = 6;
function gratis(s: Data, confirmed: number): boolean {
  if (confirmed !== 0 || !(s.tour < 99) || (s.skips || 0) >= freeSkips)
    return false;
  s.skips = (s.skips || 0) + 1;
  return true;
}
function siteAction(s: Data, a: string, now: number): boolean {
  // raise:<x>:<z>:<most diamonds>
  const p = a.split(":");
  if (p[0] !== "raise") return false;
  const j = siteAt(s, Number(p[1]), Number(p[2]));
  if (!j) throw Error("JOB");
  if (!j.free && !gratis(s, Number(p[3])))
    pay(s, price(j.end - now), Number(p[3]));
  j.end = now;
  sitesDone(s, now);
  transfer(s);
  return true;
}
