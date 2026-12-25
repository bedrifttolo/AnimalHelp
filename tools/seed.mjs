// Local pictures and tests only: puts one synthetic test account at a chosen level in the development
// database on this computer. node tools/seed.mjs <user id> <level> [animals | their numbers, as 14,24,...]
// With numbers there is also a litter in the nursery and another one on the way.
// A fifth word is an event on the island, with ripe, growing and empty beds beside it and a visitor.
// A fourth word, fine, shows every stage, star and style at once. Empty: nobody on the pier, three at home. Full: every place taken.
import { execFileSync } from "node:child_process";
import { createRequire } from "node:module";
import { readFileSync } from "node:fs";
const vm = createRequire(import.meta.url)("node:vm");
const [user, want = "12", animals = "6", fine = "", event = ""] =
  process.argv.slice(2);
if (!/^[0-9a-f-]{36}$/.test(user || "")) throw Error("user id");
const ctx = vm.createContext({});
vm.runInContext(
  readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.lifeData=lifeData;this.goodsData=goodsData;this.groundData=groundData",
  ctx,
);
const { begin, change, refresh, steps, lifeData, goodsData, xpAt } = ctx;
const lvl = Number(want),
  now = Math.floor(Date.now() / 1000),
  who = animals.includes(",") ? animals.split(",").map(Number) : [],
  many = who.length || Number(animals),
  then = now - (who.length ? 80 : 9) * 3600;
const s = begin("seed" + user.slice(0, 8));
const act = (a, at = then) => {
  change(s, a, at);
  refresh(s, at);
};
s.friendCode = user;
change(s, "skip", then);
s.xp = xpAt(lvl);
s.coins = 9e6;
s.house = Math.max(1, lifeData.house.filter((h) => h.level <= lvl).length);
refresh(s, then);
// Everything that can stand by now, at a stage that fits the level.
for (let id = 1; id <= 50; id++)
  if (id <= lvl)
    s.built[id] = Math.max(1, Math.min(3, 1 + Math.floor((lvl - id) / 8)));
for (let i = 0; i < many; i++) {
  try {
    if (who.length) {
      s.seq = who[i];
      delete s.line;
    }
    s.pier.n = 3;
    act("next");
    for (let n = 0; s.step < 9 && n < 20; n++) act(steps[s.step][0]);
    act("harbor");
    const c = s.residents[s.residents.length - 1];
    c.until = then;
    c.step = Math.max(10, c.step);
  } catch (e) {
    console.log("animals stopped:", String(e));
    break;
  }
}
refresh(s, then);
s.farm.barn = Math.min(20, 3 + Math.floor(lvl / 4));
for (const k in goodsData.goods)
  if (goodsData.goods[k].level <= lvl)
    s.farm.store[k] = 2 + (goodsData.goods[k].level % 4);
for (const k in lifeData.toys) if (lifeData.toys[k].level < lvl) s.toys[k] = 1;
for (const k in lifeData.wear)
  if (lifeData.wear[k].level < lvl / 2) s.closet[k] = 1;
// A life with something to do in it: one muddy, one with long hair, and so on.
s.residents.forEach((c, i) => {
  if (!c.life) return;
  c.life.coat = [18, 82, 55, 90, 30, 70][i % 6];
  c.life.hair = [40, 96, 70, 20, 85, 50][i % 6];
  c.life.nails = [80, 20, 60, 35, 10, 90][i % 6];
  c.life.food = [70, 25, 88, 60, 45, 90][i % 6];
  c.life.water = [22, 80, 60, 90, 40, 75][i % 6];
});
if (who.length) {
  const well = () => {
    refresh(s, now - 50 * 3600);
    for (const c of s.residents)
      if (c.life)
        (Object.assign(c.life, { coat: 95, food: 95, water: 95, temp: 95 }),
          (c.life.hair = c.life.nails = 5),
          (c.life.shots = 3));
    refresh(s, now - 50 * 3600);
  };
  s.farm.store.wool = s.farm.store.oats = 20;
  s.built[16] = 1;
  well();
  change(s, `pair:${who[0]}:${who[1]}`, now - 50 * 3600);
  change(s, `pair:${who[2]}:${who[3]}`, now - 50 * 3600);
  s.nests[1].due = now + 5 * 3600;
  // Labrador and poodle, so the book gets its first page.
  s.nests[0].mom.b = "labrador";
  s.nests[0].dad.b = "poodle";
  s.house = Math.max(s.house, 8);
  refresh(s, now);
  for (const c of s.residents.slice(-2)) {
    Object.assign(c.life, { coat: 95, food: 95, water: 95, temp: 95 });
    c.life.hair = c.life.nails = 5;
  }
}
if (fine) {
  // Extra stations, stars from one to five, and paint of all kinds.
  const { posts, style } = goodsData;
  Object.keys(posts).forEach((k, i) => {
    if (posts[k].level > lvl) return;
    if (!s.farm.posts[k])
      s.farm.posts[k] = posts[k].gives
        ? { next: now + 900 }
        : { q: [], slots: 2, open: 0 };
    s.farm.posts[k].star = fine !== "fine" ? 1 : 1 + (i % 5);
  });
  s.looks = {};
  Object.keys(s.built).forEach((id, i) => {
    s.built[id] = fine !== "fine" ? 1 : 1 + ((i * 5) % 6);
    if (fine === "fine" && i % 3)
      s.looks[id] = [i % style.walls.length, (i * 7) % 12, i % 3];
  });
  refresh(s, now);
}
if (event) {
  const e = lifeData.events.find((x) => x.id === event);
  s.eventNo = (s.eventNo || 0) + 1;
  s.event = {
    id: event,
    no: s.eventNo,
    left: Number(e.how.split(":")[1]),
    until: now + 7 * 3600,
  };
  const bed = (g, share) => ({
    g,
    at: Math.round(now - goodsData.goods[g].time * share),
    end: Math.round(now + goodsData.goods[g].time * (1 - share)),
  });
  s.farm.beds = s.farm.beds.map((_, i) =>
    i < 2
      ? bed(["carrot", "pumpkin"][i], 2)
      : i < 4
        ? bed(["pumpkin", "blueberry"][i - 2], 0.5)
        : 0,
  );
  for (const k in s.farm.store) s.farm.store[k] = 2;
  if (!s.farm.guests.length)
    s.farm.guests.push({ no: 900, who: 3, want: ["carrot", 2], coins: 40, xp: 6 });
}
if (fine === "full") {
  // Every place taken: animals, and a litter on the way.
  delete s.event;
  s.eventAt = now + 9e5;
  refresh(s, now);
  const free = () => s.places.total - s.places.used - s.places.kept;
  if (free() < 2) s.residents.splice(-2);
  refresh(s, now);
  const mom = s.residents.find((c) => c.life);
  ctx.newNest(
    s,
    ctx.feline(mom.caseNo),
    ctx.someone(s, mom),
    { id: "m1", b: ctx.breedOf(s, mom), name: "Sol" },
    now + 80000,
  );
  refresh(s, now);
  for (let i = 0; free() > 0 && i < 20; i++) {
    s.residents.push({
      ...JSON.parse(JSON.stringify(s.residents[i])),
      caseNo: 300 + 10 * i + (i % 2 ? 1 : 4),
    });
    refresh(s, now);
  }
}
// HURT=thorn (or another one from tools/health.py): somebody needs help the moment the shelter opens. TEETH=1: everybody's teeth and ears are due.
if (process.env.TEETH) for (const c of s.residents) if (c.life && c.life.health) c.life.health.teeth = c.life.health.ears = 90;
if (process.env.HURT) {
  refresh(s, now);
  const who = s.residents.find((c) => !c.partner && c.life);
  s.clinic.no++;
  s.clinic.hurt = { no: s.clinic.no, who: who.caseNo, k: process.env.HURT, at: now, until: now + 20 * 3600 };
} else if (s.clinic) s.clinic.next = now + 9e5;
if (fine === "empty") {
  s.residents.length = Math.min(3, s.residents.length);
  s.pier = { n: 0, k: 9, at: now + 7200 };
  delete s.event;
  s.eventAt = now + 9e5;
}
s.coins = 4000 + lvl * 900;
s.gems = 60 + lvl * 4;
refresh(s, now);
const sql = `update storage set value=$seed$${JSON.stringify(s)}$seed$::jsonb, version=md5(random()::text) where collection='shelter' and key='main' and user_id='${user}';`;
const psql = ["exec", "-i", "potehavn-db-1", "psql", "-U", "postgres", "-d", "postgres", "-qAt", "-v", "ON_ERROR_STOP=1", "-f", "-"];
// Docker now and then never passes a command on. Written twice does no harm, waiting for ever does.
const ask = () => execFileSync("docker", psql, { input: sql, timeout: 20000, killSignal: "SIGKILL" });
try {
  ask();
} catch (e) {
  if (e.code !== "ETIMEDOUT") throw e;
  ask();
}
console.log("seeded level", lvl, "animals", s.residents.length);
