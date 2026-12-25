// Tolo's finished shelter, which every player can visit.
//   node tools/tolo.mjs plan      draws it as text, checks every season and feast
//   node tools/tolo.mjs preview   writes what a visitor gets to .local/tolo, one file for each season and feast
//   node tools/tolo.mjs create    makes the account and opens the door. The password is made here and kept in .env.tolo
//   node tools/tolo.mjs replace   sets the shelter back to this plan. Whatever has been changed by hand in it is lost
// Another server: SERVER=https://... OFFICE_KEY=<the server's secret http key>
import { randomInt } from "node:crypto";
import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { game, plan, looks, scenes, shut, draw } from "./tolo-plan.mjs";
const { groundData, lifeData, goodsData, robeData } = game;
const [what = ""] = process.argv.slice(2);
// One day in each season and in each feast.
export const days = { winter: "2027-01-20", newyear: "2027-01-01", valentine: "2027-02-12", spring: "2027-04-20", summer: "2027-07-10", autumn: "2027-09-10", christmas: "2026-12-24" };
for (let d = Date.UTC(2027, 0, 1); d < Date.UTC(2028, 0, 1); d += 864e5) {
  const f = game.calendar(d / 1000 + 43200).feast;
  if (f && !days[f]) days[f] = new Date(d + 864e5).toISOString().slice(0, 10);
}
const at = (day) => Date.parse(day + "T12:00:00Z") / 1000;

// The whole account as it is stored: level 120, everything built, forty animals and full shelves. Made with the game's
// own functions, so nothing in it could not have been reached by playing.
export function shelter(now) {
  const p = plan();
  if (p.notes.length) throw Error(p.notes.join("\n"));
  const then = now - 9 * 3600, s = game.begin("tolo"), { posts, goods } = goodsData;
  const act = (a) => { game.change(s, a, then); game.refresh(s, then); };
  game.change(s, "skip", then);
  Object.assign(s, { xp: game.xpAt(120), coins: 5000000, gems: 9999, house: lifeData.house.length, nation: "f_no" });
  game.refresh(s, then);
  for (let id = 1; id <= 50; id++) s.built[id] = 6;
  s.ground = { spots: p.spots, decor: p.decor };
  s.cleared = Object.fromEntries(groundData.wild.map((_, i) => [i, 1]));
  s.items = {};
  for (const k in groundData.catalog) s.items[k] = 1;
  s.open = { on: "", put: [], slots: p.slots, scenes };
  s.looks = looks(p.spots);
  for (const id in p.spots) {
    const k = id.slice(2);
    if (id.startsWith("w_") && posts[k]) s.farm.posts[k] = { ...(posts[k].gives ? { next: now } : { q: [], slots: 6, open: 0 }), star: 5 };
  }
  s.farm.barn = 20;
  s.farm.goal = { i: goodsData.goals.length, from: 0, v: 3 };
  for (const k in goods) if (goods[k].kind !== "special") s.farm.store[k] = 25;
  const grown = ["carrot", "pumpkin", "blueberry", "carrot", "pumpkin", "blueberry", "pumpkin", "carrot"];
  s.farm.beds = grown.map((g) => ({ g, at: then - goods[g].time, end: then }));
  for (const k in lifeData.toys) s.toys[k] = 1;
  for (const k in lifeData.wear) s.closet[k] = 1;
  s.robe = Object.fromEntries(Object.keys(robeData.pieces).map((k) => [k, 1]));
  s.me = { ...robeData.start, skin: 2, eyes: 3, hair: "r_short", tint: 3, top: "r_knit", top1: 9, low: "r_jeans", low1: 4, shoe: "r_boots", shoe1: 7, extra: "r_scarf", extra1: 1 };
  game.dressHouse(s, now);
  game.refresh(s, then);
  // Animals until every place is taken, then six of them become the shelter's own.
  for (let no = 40; no < 110 && (s.residents || []).length < 40; no++) {
    s.seq = no;
    delete s.line;
    s.pier.n = 3;
    try {
      act("next");
      for (let n = 0; s.step < 9 && n < 20; n++) act(game.steps[s.step][0]);
      act("harbor");
    } catch (e) {
      if (process.env.DEBUG) console.log(no, String(e));
      s.step = 14;
      continue;
    }
    const c = s.residents[s.residents.length - 1];
    c.until = then;
    c.step = Math.max(10, c.step);
    if (s.residents.filter((x) => x.mine).length < 6 && no % 5 === 0) c.mine = then;
  }
  game.refresh(s, now);
  for (const c of s.residents) if (c.life) Object.assign(c.life, { coat: 95, food: 95, water: 95, temp: 95, hair: 5, nails: 5, shots: 3 });
  game.refresh(s, now);
  s.history = [];
  return s;
}
if (what === "plan" || what === "preview") {
  const p = plan();
  console.log(draw(p));
  console.log(p.decor.length, "things that stay,", p.slots.length, "that change");
  if (p.notes.length) console.log("NO ROOM\n" + p.notes.join("\n"));
  const wrong = game.groundError({ spots: p.spots, decor: p.decor }, 120);
  if (wrong) throw Error(wrong + " " + shut(p));
  mkdirSync(".local/tolo", { recursive: true });
  for (const k in days) {
    const now = at(days[k]), s = shelter(now);
    game.dressHouse(s, now);
    console.log(k.padEnd(11), s.open.on.padEnd(13), s.open.put.length, "of", p.slots.length, "places dressed,", s.ground.decor.length, "in all");
    if (s.open.put.length < p.slots.length - 6) console.log("  look at this one");
    const built = {}; for (let i = 1; i <= 50; i++) built[i] = 6;
    writeFileSync(`.local/tolo/${k}.json`, JSON.stringify({
      beds: s.farm.beds.map((b) => "c_" + b.g + "_3"),
      ground: s.ground, map: "fjord", built, looks: looks(p.spots), level: 120, house: 12, name: "Tolo (Owner)", nation: "f_no",
      stars: Object.fromEntries(Object.keys(p.spots).filter((x) => x.startsWith("w_")).map((x) => [x.slice(2), 5])),
      pets: Array.from({ length: 30 }, (_, i) => 40 + i), classicPets: [], folk: [], me: {}, season: s.open.on[0], feast: game.calendar(now).feast,
    }));
  }
}

if (what === "create" || what === "replace") {
  const file = ".env.tolo", server = process.env.SERVER || "http://127.0.0.1:7350", key = process.env.OFFICE_KEY || "defaulthttpkey";
  if (!/^(https:|http:\/\/(127\.0\.0\.1|localhost)[:/])/.test(server + "/")) throw Error("A password is only sent over https");
  // Never write the password anywhere git could pick it up.
  execFileSync("git", ["check-ignore", "-q", file]);
  if (!existsSync(file)) {
    const letters = "abcdefghjkmnpqrstuvwxyz23456789", four = () => Array.from({ length: 4 }, () => letters[randomInt(letters.length)]).join("");
    writeFileSync(file, `# The shelter everybody can visit. Secret: never commit, send or show this file.
# In the game: Settings, Account, Sign in with a password.
TOLO_NAME="Tolo (Owner)"
TOLO_LOGIN=tolo_owner
TOLO_PASSWORD=${[1, 2, 3, 4, 5].map(four).join("-")}
# Only a label the server needs. Nothing can be sent to it, and it is not a real address.
TOLO_EMAIL=tolo@paw-rescue.invalid
`, { mode: 0o600, flag: "wx" });
  }
  const secret = Object.fromEntries(readFileSync(file, "utf8").split("\n").map((l) => l.match(/^(TOLO_\w+)="?(.*?)"?$/)).filter(Boolean).map((m) => [m[1], m[2]]));
  const r = await fetch(`${server}/v2/rpc/office?unwrap=true&http_key=${encodeURIComponent(key)}`, {
    method: "POST",
    body: JSON.stringify({ action: "open", email: secret.TOLO_EMAIL, password: secret.TOLO_PASSWORD, replace: what === "replace", state: shelter(Math.floor(Date.now() / 1000)) }),
  });
  if (!r.ok) throw Error("The server said " + r.status);
  const got = await r.json();
  console.log({ OK: "Tolo (Owner) is open for visits. Login and password are in " + file, EXISTS: "Tolo (Owner) is already there, and nothing was changed. Use replace to set it back to the plan." }[got.code] || "Not done: " + got.code);
  if (!["OK", "EXISTS"].includes(got.code)) process.exitCode = 1;
}
