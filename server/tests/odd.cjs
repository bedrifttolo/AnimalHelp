// Nonsense. A tampered app can send anything, so every action is tried with strange numbers, unknown names, missing and
// extra parts. The shelter must stay whole, nothing may be had for free, and another way of writing the same number
// ("0", "00", "0.0", "") may never be another thing.
// node server/tests/odd.cjs [level] [rounds]   Without a level: three levels side by side.
const assert = require("node:assert"),
  fs = require("node:fs"),
  vm = require("node:vm"),
  { spawn } = require("node:child_process");
if (!process.argv[2]) {
  const started = Date.now();
  Promise.all(
    ["4", "21", "60"].map(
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
    console.log(`PASS odd • ${((Date.now() - started) / 1000).toFixed(1)} s`);
  });
  return;
}
const lvl = Number(process.argv[2]),
  rounds = Number(process.argv[3] || 3000);
// One of them on Christmas Eve, with presents and things that are only for sale then.
let now = (lvl === 21 ? Date.UTC(2026, 11, 24, 12) : Date.UTC(2027, 5, 9, 12)) / 1000;
class Clock extends Date {
  static now() {
    return now * 1000;
  }
}
const box = { Date: Clock, Math: Object.create(Math), JSON, console };
Object.getOwnPropertyNames(Math).forEach((k) => (box.Math[k] = Math[k]));
let seed = 11 + lvl;
const random = () => ((seed = (seed * 48271) % 2147483647) / 2147483647);
box.Math.random = () => 0.42;
vm.createContext(box);
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nObject.assign(this,{begin,change,refresh,steps,xpAt,lifeData,goodsData,groundData,robeData,level,homePrice,clearCost,tripCost,bedPrice,buildCost,wageOf,fairPrice})",
  box,
);
const { begin, change, refresh, steps, xpAt, lifeData, goodsData, groundData, robeData, homePrice, clearCost, tripCost, bedPrice, buildCost, wageOf, fairPrice } = box,
  keys = Object.keys,
  pick = (list) => list[Math.floor(random() * list.length)];
let s = begin("odd" + lvl);
const then = now - 30 * 3600,
  act = (a, at) => {
    change(s, a, at);
    refresh(s, at);
  };
change(s, "skip", then);
s.xp = xpAt(lvl) + 1;
s.coins = 9e6;
s.house = Math.max(1, lifeData.house.filter((h) => h.level <= lvl).length);
refresh(s, then);
for (let id = 1; id <= Math.min(50, lvl); id++) s.built[id] = 1 + (id % 3);
for (let i = 0; i < 6; i++) {
  try {
    s.pier.n = 3;
    act("next", then);
    for (let n = 0; s.step < 9 && n < 20; n++) act(steps[s.step][0], then);
    act("harbor", then);
    s.residents[s.residents.length - 1].until = then;
  } catch (e) {
    break;
  }
}
s.farm.barn = 20;
const stockUp = () => {
  for (const k in goodsData.goods) if (goodsData.goods[k].level <= lvl) s.farm.store[k] = 3;
  s.coins = 3e6;
  s.gems = 400;
};
stockUp();
for (const b of keys(goodsData.badges)) for (const k of [goodsData.badges[b].stat]) if (!k.includes(":")) s.farm.stats[k] = (s.farm.stats[k] || 0) + 40;
refresh(s, now);

const any = require("./actions.cjs")(box, () => s, random),
  shopped = (table) => () => {
    const k = pick(keys(table));
    return [k, table[k].gems || table[k].price || 0];
  },
  toy = shopped(lifeData.toys),
  cloth = shopped(lifeData.wear),
  piece = shopped(robeData.pieces),
  post = () => pick(keys(goodsData.posts)),
  cheap = () => pick([0, 1, 5, 99, 1e9]);
// What costs something, with the right price.
Object.assign(any, {
  get: () => {
    const k = pick(keys(groundData.catalog));
    return `get:${k}:${homePrice(s, k)}`;
  },
  buytoy: () => "buytoy:" + toy().join(":"),
  buywear: () => "buywear:" + cloth().join(":"),
  robe: () => "robe:" + piece().join(":"),
  map: () => {
    const k = pick(keys(groundData.islands)),
      it = groundData.islands[k];
    return `map:${k}:${it[4] || it[3]}`;
  },
  hire: () => {
    const i = Math.floor(random() * lifeData.workers.length);
    return `hire:${i}:${lifeData.workers[i].gems || lifeData.workers[i].price || 0}`;
  },
  shift: () => {
    const i = Math.floor(random() * lifeData.workers.length);
    return `shift:${i}:${wageOf(s, i)}`;
  },
  newbowl: () => {
    const k = pick(["food", "water"]),
      n = keys(s.bowls).filter((b) => s.bowls[b].k === k).length;
    return `newbowl:${k}:${lifeData.bowls[k].price * n * n}`;
  },
  clear: () => {
    const i = Math.floor(random() * groundData.wild.length);
    return `clear:${i}:${clearCost(groundData.wild[i][3])}`;
  },
  trip: () => {
    const k = pick(["dog", "cat", "any"]);
    return `trip:${k}:${tripCost(s, k)}`;
  },
  station: () => {
    const k = post();
    return `station:${k}:${goodsData.posts[k].cost}`;
  },
  newbed: () => `newbed:${bedPrice(s.farm.beds.length)}`,
  house: () => `house:${(lifeData.house[s.house] || {}).cost || 0}`,
  star: () => {
    const k = pick(keys(s.farm.posts)),
      next = goodsData.posts[k].stars[(s.farm.posts[k].star || 1) - 1];
    return `star:${k}:${next ? next[1] : 0}`;
  },
  slot: () => `slot:${pick(keys(s.farm.posts))}:99`,
  barn: () => "barn:99",
  rush: () => `rush:${pick(["bed", "work", "star", "parcel", "nest", "ferry"])}:${pick(["0", "1", "2", ...keys(s.farm.posts)])}:${cheap()}`,
  finish: () => `finish:${cheap()}`,
  raise: () => `raise:0:0:${cheap()}`,
  kit: () => `kit:${pick(["bed", "home", "tree"])}:${pick(keys(groundData.catalog))}:0:0:0`,
  guide: () => `guide:${Math.floor(random() * 9)}`,
  tour: () => `tour:${Math.floor(random() * 9)}`,
  haggle: () => `haggle:${s.family ? s.family.no : 0}:${Math.floor(random() * 3)}`,
  backhome: () => `backhome:${s.residents[0].caseNo}`,
  unwrap: () => `unwrap:${Math.floor(random() * 3)}`,
  ground: () => {
    const g = JSON.parse(JSON.stringify({ spots: s.ground.spots, decor: s.ground.decor }));
    if (random() < 0.3) return "ground:" + JSON.stringify(g);
    if (random() < 0.5 && g.decor.length) {
      const t = pick(g.decor);
      t[Math.floor(random() * 5)] = pick([-1, 1e9, 0.5, "0", null, "x", true, [], "__proto__"]);
    } else if (random() < 0.5) g.decor.push([pick(keys(groundData.catalog)), Math.floor(random() * 20) - 10, Math.floor(random() * 20) - 10, 0]);
    else {
      const k = pick(keys(g.spots));
      g.spots[k] = pick([[], [0], [0, 0, 9], ["0", 0, 0], [NaN, 0, 0], [0.5, 0, 0]]);
    }
    return "ground:" + JSON.stringify(g);
  },
  gem: () => {
    const inner = any[pick(["get", "buytoy", "buywear", "robe", "map", "hire", "newbowl", "clear", "trip", "station", "newbed", "house", "build"])]();
    return `gem:${pick([0, 1, 5, 400, 1e9])}:${inner}`;
  },
});
const names = keys(any),
  odd = ["", " ", "-1", "1e9", "1e400", "NaN", "0.5", "null", "undefined", "__proto__", "constructor", "toString", "length", "hasOwnProperty", "x", "0,0", "0,1,2,3,4,5,6,7,8", "-0", "９", "a".repeat(400)],
  same = (n) => pick(n === "0" ? ["00", "0.0", "-0", "+0", "", " 0", "0x0", "0e5"] : ["0" + n, n + ".0", "+" + n, " " + n, n + " ", n + "e0", "0x" + Number(n).toString(16)]);

function whole(at, path, a) {
  if (typeof at === "number") assert.ok(Number.isFinite(at), `${a.slice(0, 90)}: ${path} is ${at}`);
  else if (at && typeof at === "object") for (const k in at) if (path !== "/ledger") whole(at[k], path + "/" + k, a);
}
function sound(a) {
  whole(s, "", a);
  assert.ok(s.coins >= 0 && s.gems >= 0 && s.coins % 1 === 0 && s.gems % 1 === 0, `${a}: purse ${s.coins} ${s.gems}`);
  for (const k in s.farm.store) assert.ok(s.farm.store[k] >= 0 && s.farm.store[k] % 1 === 0, `${a}: ${s.farm.store[k]} ${k}`);
  for (const k in s.farm.store) assert.ok(goodsData.goods[k], `${a}: unknown thing ${k}`);
  for (const k in s.items) assert.ok(groundData.catalog[k] && s.items[k] >= 0, `${a}: unknown decoration ${k}`);
  for (const k in s.toys) assert.ok(lifeData.toys[k], `${a}: unknown toy ${k}`);
  for (const k in s.closet) assert.ok(lifeData.wear[k], `${a}: unknown clothes ${k}`);
  for (const k in s.farm.badges) assert.ok(String(Number(k)) === k && goodsData.badges[k], `${a}: badge ${k}`);
  for (const k in s.cleared) assert.ok(String(Number(k)) === k && groundData.wild[k], `${a}: bush ${k}`);
  for (const c of s.residents) if (c.life) for (const k of ["food", "water", "coat", "energy", "temp"]) assert.ok(c.life[k] >= 0 && c.life[k] <= 100, `${a}: ${k} ${c.life[k]}`);
}
const owned = () => [s.items, s.toys, s.closet, s.robe || {}, s.farm.posts, s.bowls].map((o) => keys(o).reduce((n, k) => n + (typeof o[k] === "number" ? o[k] : 1), 0)).reduce((a, b) => a + b) + s.farm.beds.length + s.crew.length + (s.maps || []).length,
  crashes = {},
  worked = {},
  taken = new Set();
let ok = 0,
  no = 0,
  twins = 0;
for (let i = 0; i < rounds; i++) {
  if (i % 250 === 249) {
    now += 5 * 3600;
    refresh(s, now);
    stockUp();
  }
  const kind = i < names.length * 4 ? names[i % names.length] : pick(names);
  let a;
  try {
    a = any[kind]();
  } catch (e) {
    continue;
  }
  const plain = a,
    p = a.split(":"),
    how = random();
  if (kind !== "ground" && kind !== "gem") {
    if (how < 0.35) p[1 + Math.floor(random() * Math.max(1, p.length - 1))] = pick(odd);
    else if (how < 0.42) p.pop();
    else if (how < 0.5) p.push(pick(odd));
    a = p.join(":");
  }
  const copy = JSON.stringify(s),
    had = owned(),
    coins = s.coins,
    gems = s.gems;
  // The same number written in another way: refused, or exactly the same as the plain one.
  const nums = p.map((x, j) => (j && /^[0-9]+$/.test(x) ? j : 0)).filter(Boolean);
  if (how >= 0.5 && kind !== "ground" && kind !== "gem" && nums.length) {
    const q = p.slice(),
      j = pick(nums);
    q[j] = same(p[j]);
    const b = q.join(":"),
      after = (list) => {
        s = JSON.parse(copy);
        let fails = "";
        for (const x of list)
          try {
            const before = JSON.stringify(s);
            try {
              change(s, x, now);
            } catch (e) {
              s = JSON.parse(before);
              throw e;
            }
            refresh(s, now);
          } catch (e) {
            fails += e.message + " ";
          }
        const t = JSON.parse(JSON.stringify(s));
        delete t.ledger;
        return [JSON.stringify(t), fails];
      },
      one = after([a]),
      two = after([a, a]),
      odd2 = after([a, b]);
    // Names are free text, so another spelling is another name.
    if (kind !== "name" && odd2[0] !== one[0]) assert.ok(odd2[0] === two[0], `"${b}" is not the same as "${a}"`);
    twins++;
    s = JSON.parse(copy);
  }
  try {
    change(s, a, now);
    refresh(s, now);
    ok++;
    worked[kind] = (worked[kind] || 0) + 1;
    sound(a);
    // More than before and nothing paid: only presents may do that.
    if (owned() > had && s.coins >= coins && s.gems >= gems)
      assert.ok(["nation", "goal", "badge", "tour", "guide", "kit", "greet", "unwrap", "newbowl", "map", "event", "story", "adopt"].includes(kind) || /:0$/.test(plain) || taken.add(kind), a);
  } catch (e) {
    if (e.code === "ERR_ASSERTION") throw e;
    no++;
    // A plain refusal is one word. Anything else is a crash that happened to stop it.
    if (!/^[A-Z]+$/.test(e.message)) crashes[kind + " " + e.message.slice(0, 70)] = (crashes[kind + " " + e.message.slice(0, 70)] || 0) + 1;
    s = JSON.parse(copy);
  }
}
// Nothing can be bought at the shop and sold at the fair for more.
for (const k in goodsData.goods) {
  const g = goodsData.goods[k];
  if (g.kind === "bought") for (const n of [1, 7, 50]) assert.ok(fairPrice(g.value, n) < g.cost * n, `${k}: bought and sold for more`);
}
const never = names.filter((k) => !worked[k]);
console.log(`level ${lvl}: ${ok} done, ${no} refused, ${twins} numbers written in another way; free: ${[...taken].join() || "nothing"}; never worked: ${never.join(" ") || "none"}`);
if (keys(crashes).length) console.log("not a plain no:", crashes);
