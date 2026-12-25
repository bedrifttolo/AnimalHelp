// Nothing can be done without end. The clock stands still while a tireless player tries everything again and again, in
// any order: experience, coins, diamonds and what counts for tasks must come to a stop, and a full animal says no.
// node server/tests/limits.cjs [level]   Without a level: three levels side by side.
const assert = require("node:assert"),
  fs = require("node:fs"),
  vm = require("node:vm"),
  { spawn } = require("node:child_process");
if (!process.argv[2]) {
  const started = Date.now();
  Promise.all(
    ["3", "18", "46"].map(
      (l) =>
        new Promise((done) => {
          const p = spawn(process.execPath, [__filename, l], { stdio: ["ignore", "pipe", "pipe"] });
          let text = "";
          p.stdout.on("data", (d) => (text += d));
          p.stderr.on("data", (d) => (text += d));
          p.on("close", (code) => done([code, text]));
        }),
    ),
  ).then((all) => {
    for (const [, text] of all) process.stdout.write(text);
    if (all.some(([code]) => code)) process.exit(1);
    console.log(`PASS limits • ${((Date.now() - started) / 1000).toFixed(1)} s`);
  });
  return;
}
const now = Date.UTC(2027, 5, 9, 12) / 1000,
  lvl = Number(process.argv[2]);
class Clock extends Date {
  static now() {
    return now * 1000;
  }
}
const box = { Date: Clock, Math: Object.create(Math), JSON, console };
Object.getOwnPropertyNames(Math).forEach((k) => (box.Math[k] = Math[k]));
let seed = 7 + lvl;
const random = () => ((seed = (seed * 48271) % 2147483647) / 2147483647);
box.Math.random = random;
vm.createContext(box);
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8") + "\nObject.assign(this,{begin,change,refresh,steps,xpAt,lifeData,goodsData,groundData,robeData,level})", box);
const { begin, change, refresh, steps, xpAt, lifeData, goodsData, robeData } = box;
let s = begin("limits" + lvl);
const then = now - 30 * 3600,
  act = (a, at = then) => {
    change(s, a, at);
    refresh(s, at);
  };
change(s, "skip", then);
s.xp = xpAt(lvl) + 1;
s.coins = 9e6;
s.house = Math.max(1, lifeData.house.filter((h) => h.level <= lvl).length);
refresh(s, then);
for (let id = 1; id <= Math.min(50, lvl); id++) s.built[id] = 1 + (id % 3);
for (let i = 0; i < 8; i++) {
  try {
    s.pier.n = 3;
    act("next");
    for (let n = 0; s.step < 9 && n < 20; n++) act(steps[s.step][0]);
    act("harbor");
    s.residents[s.residents.length - 1].until = then;
  } catch (e) {
    break;
  }
}
s.farm.barn = 40;
for (const k in goodsData.goods) if (goodsData.goods[k].level <= lvl) s.farm.store[k] = 3;
for (const k in lifeData.toys) if (lifeData.toys[k].level <= lvl) s.toys[k] = 1;
for (const k in lifeData.wear) if (lifeData.wear[k].level <= lvl) s.closet[k] = 1;
s.coins = 4e6;
s.gems = 0;
refresh(s, now);
assert.ok(s.residents.length >= 3, "somebody lives here");

// Everything a player can ask for (actions.cjs). No diamonds: skipping a wait is paid for.
const pick = (list) => list[Math.floor(random() * list.length)],
  keys = Object.keys,
  any = require("./actions.cjs")(box, () => s, random),
  names = keys(any);
const start = JSON.stringify(s),
  rounds = 13000,
  late = {},
  gains = {},
  done = {},
  last = Math.floor(rounds * 0.6);
const counted = {};
for (let i = 0; i < rounds; i++) {
  const kind = pick(names);
  const copy = JSON.stringify(s),
    before = [s.xp, s.coins, s.gems, JSON.stringify(s.farm.stats)];
  let a;
  try {
    a = any[kind]();
    change(s, a, now);
    refresh(s, now);
  } catch (e) {
    s = JSON.parse(copy);
    continue;
  }
  done[kind] = (done[kind] || 0) + 1;
  const xp = s.xp - before[0],
    coins = s.coins - before[1],
    gems = s.gems - before[2];
  if (i > last)
    for (const k of ["care", "dress", "named", "fill", "groom:clip", "groom:feed", "groom:bath", "groom:play"]) if ((s.farm.stats[k] || 0) > (JSON.parse(before[3])[k] || 0)) counted[k] = (counted[k] || 0) + 1;
  if (xp > 0 || gems > 0) {
    const g = (gains[kind] = gains[kind] || { n: 0, xp: 0, gems: 0 });
    g.n++;
    g.xp += xp;
    g.gems += gems;
    if (i > last) {
      const l = (late[kind] = late[kind] || { n: 0, xp: 0, gems: 0, coins: 0, eg: a });
      l.n++;
      l.xp += xp;
      l.gems += gems;
      l.coins += coins;
    }
  }
}
if (process.argv[3]) console.log("level", lvl, "worked", done, "\ngains", gains);
console.log(`level ${lvl}: ${Object.values(done).reduce((a, b) => a + b)} things done, ${keys(done).length} kinds; still paying at the end:`, JSON.stringify(late), JSON.stringify(counted));
// What is left at the end are single things that had not come up before: a badge, a story that ends, the last treat of
// the day. Nothing may keep on paying.
for (const k in late) assert.ok(k === "badge" || late[k].n <= 8, `${k} pays for ever: ${JSON.stringify(late[k])}`);
assert.ok(Object.values(late).reduce((n, l) => n + l.n, 0) <= 24, "too much is still paying at the end");
for (const k in counted) assert.ok(counted[k] <= 12, `${k} counts for ever: ${counted[k]}`);
// Straight to the point: the same thing thirty times in a row on one animal.
{
  s = JSON.parse(start);
  const c = s.residents.filter((x) => !x.partner && x.life && !x.mine)[0],
    cat = [1, 2, 5, 7, 9].includes(c.caseNo % 10),
    stats = () => [s.xp, s.farm.stats.care || 0, s.farm.stats.fill || 0, s.farm.stats.dress || 0, s.farm.stats.named || 0].join(),
    again = (list) => {
      let ok = 0, at = [], before = "";
      for (let i = 0; i < 30; i++) {
        const copy = JSON.stringify(s);
        if (i === 20) before = stats();
        try {
          change(s, list[i % list.length], now);
          refresh(s, now);
          ok++;
        } catch (e) {
          at.push(String(e).replace("Error: ", ""));
          s = JSON.parse(copy);
        }
      }
      assert.equal(stats(), before, list[0] + " still pays after twenty times");
      return [ok, at.pop() || ""];
    };
  Object.assign(c.life, { food: 20, water: 20, coat: 20, hair: 90, nails: 90, temp: 20, energy: 100, treats: [0, 0] });
  for (const k of ["dryfood", "wetdog", "wetcat", "biscuit", "crunch", "soap"]) s.farm.store[k] = 50;
  const id = c.caseNo,
    // Read again every time: the answers are copies.
    treat = Object.keys(lifeData.meals).find((k) => lifeData.meals[k].kind === "treat" && lifeData.meals[k].who === "any" && goodsData.goods[k]);
  s.farm.store[treat] = 50;
  const fed = again([`feed:${id}:dryfood`]);
  assert.ok(fed[0] >= 1 && fed[0] <= 3 && fed[1] === "FULLUP", "a full animal says no: " + fed);
  assert.deepEqual(again([`feed:${id}:${treat}`]), [3, "TREATS"], "three treats a day");
  assert.deepEqual(again([`bath:${id}:`]), [1, "CLEAN"], "rinsed once");
  assert.deepEqual(again([`bath:${id}:soap`]), [1, "CLEAN"], "washed once");
  assert.deepEqual(again([`comb:${id}`]), [1, "CLEAN"]);
  again([`warm:${id}`]);
  again([`tuck:${id}`, `wake:${id}`]);
  again([`care:${id}`]);
  assert.deepEqual(again([`nails:${id}`]), [1, "CLEAN"]);
  assert.ok(again([`romp:${id}:${cat ? "feather" : "tennis"}`])[0] <= 2, "tired after two games");
  again([`clip:${id}:natural`]);
  again([`clip:${id}:natural`, `clip:${id}:neat`]);
  again(["fill:w_dish0:dryfood", "fill:w_dish0:" + (cat ? "wetcat" : "wetdog")]);
  again(["fill:w_tank0:"]);
  again(["waterall"]);
  again(["feedall:dryfood"]);
  again(["fill:w_tank0:", "waterall"]);
  again([`name:${id}:Bo`, `name:${id}:Pia`]);
  const wear = Object.keys(lifeData.wear).filter((k) => lifeData.wear[k].slot === "neck").slice(0, 2);
  for (const k of wear) s.closet[k] = 9;
  again(wear.map((k) => `wear:${id}:neck:${k}`));
}
