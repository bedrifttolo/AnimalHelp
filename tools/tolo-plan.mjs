// The finished shelter that everybody can visit: what stands where, and what changes with the season.
// Positions are the left and top cell of a thing, not its middle. The game's own rules check every season and feast.
import { createRequire } from "node:module";
import { readFileSync } from "node:fs";
const vm = createRequire(import.meta.url)("node:vm");
export const game = vm.createContext({});
vm.runInContext(
  readFileSync(new URL("../server/runtime/main.js", import.meta.url), "utf8") +
    "\nthis.lifeData=lifeData;this.goodsData=goodsData;this.groundData=groundData;this.robeData=robeData;this.calendar=calendar;this.steps=steps",
  game,
);
const { groundData, goodsData, groundError, footprint, stationSize, buildingWidth } = game;
const all = groundData.catalog;
const { roads } = JSON.parse(readFileSync(new URL("../content/ground.json", import.meta.url)));

// ---------------------------------------------------------------- colours: walls, roof and surroundings by area
const names = (list) => Object.fromEntries(list.map((x, i) => [x[1], i]));
const wall = names(goodsData.style.walls), roof = names(goodsData.style.roofs);
const paint = [
  [["Pearl", "Gold", 0], ["Cream", "Copper green", 0], ["Rose", "Gold", 0], ["Champagne", "Brick red", 0]],
  [["Chalk white", "Fjord", 1], ["Sky", "Snow", 1], ["Seafoam", "Slate", 1], ["Pearl", "Copper green", 1]],
  [["Sunshine", "Brick red", 0], ["Cream", "Forest", 0], ["Champagne", "Honey", 0], ["Chalk white", "Brick red", 0]],
  [["Lavender", "Plum", 0], ["Sage", "Forest", 0], ["Pearl", "Night", 0], ["Rose", "Plum", 0]],
  [["Pearl", "Gold", 2], ["Midnight", "Gold", 2], ["Champagne", "Night", 2], ["Chalk white", "Gold", 2]],
];

export function looks(spots) {
  const out = {}, seen = {};
  for (const id in spots) {
    if (/^[fw]/.test(id)) continue;
    const area = id[0] === "h" ? 0 : groundData.areaof[id], n = (seen[area] = (seen[area] ?? -1) + 1), [a, b, kit] = paint[area][n % 4];
    out[id] = [wall[a], roof[b], kit];
    if (out[id].includes(undefined)) throw Error("No such paint: " + a + ", " + b);
  }
  return out;
}

export function plan() {
  const spots = {}, decor = [], full = new Set(), notes = [];
  const cells = (b) => { const out = []; for (let x = b[0]; x < b[0] + b[2]; x++) for (let z = b[1]; z < b[1] + b[3]; z++) out.push(x + "," + z); return out; };
  const free = (b) => cells(b).every((c) => !full.has(c) && /[a-j]/.test(game.tile(...c.split(",").map(Number))));
  // Houses keep the places the game gives them. The step in front of each door stays open.
  const homes = groundData.homes.map((p) => p.slice()), lots = [];
  homes.forEach((p, i) => { spots["h" + i] = p; lots.push(["h" + i, p, 0]); });
  for (const id in groundData.plots) if (!groundData.docks.includes(Number(id))) { spots[id] = groundData.plots[id].slice(); lots.push([id, spots[id], groundData.areaof[id]]); }
  for (const [id, p] of lots) {
    const b = footprint(p[0], p[1], buildingWidth(id), 4, p[2]);
    cells(b).forEach((c) => full.add(c));
    full.add(p[0] + "," + (b[1] + b[3])); full.add(p[0] - 1 + "," + (b[1] + b[3]));
  }
  // Nothing may stand on a road.
  for (const [x, z, w, d] of roads) cells([x, z, w, d]).forEach((c) => full.add(c));
  const seat = (left, top, w, d, r) => { const [a, b] = r % 2 ? [d, w] : [w, d]; return { box: [left, top, a, b], p: [left + Math.floor(a / 2), top + Math.floor(b / 2), r] }; };
  function thing(k, left, top, r = 0, quiet = false) {
    const c = all[k]; if (!c) throw Error("No such thing: " + k);
    const s = seat(left, top, c.w, c.d, r);
    if (!free(s.box)) { if (!quiet) notes.push(`${k} at ${left},${top} has no room`); return false; }
    cells(s.box).forEach((x) => full.add(x));
    decor.push([k, ...s.p]);
    return true;
  }
  function station(k, left, top, r = 0) {
    const size = stationSize(k), s = seat(left, top, size[0], size[1], r);
    if (!free(s.box)) { notes.push(`${k} at ${left},${top} has no room`); return; }
    cells(s.box).forEach((x) => full.add(x));
    spots[k] = s.p;
  }
  // Places that change with the season: C centrepiece and T tree 2x2, B bed 2x1, S small 1x1, L large 3x2, A arch 3x1 to walk through.
  const slots = [], size = { C: [2, 2], T: [2, 2], B: [2, 1], S: [1, 1], L: [3, 2], A: [3, 1] };
  function slot(kind, left, top, r = 0) {
    const s = seat(left, top, ...size[kind], r);
    if (!free(s.box)) { notes.push(`slot ${kind} at ${left},${top} has no room`); return; }
    cells(s.box).forEach((x) => full.add(x));
    slots.push([kind, ...s.p]);
  }

  const put = (list) => { for (const [k, ...at] of list) for (const [x, z, r] of at) thing(k, x, z, r ?? 0); };
  const slotsAt = (kind, ...at) => at.forEach(([x, z, r]) => slot(kind, x, z, r ?? 0));
  const work = (list) => { for (const [k, x, z, r] of list) station(k, x, z, r ?? 0); };

  // The yard: roses and gold, with the big fountain on one side of the pier and the farm on the other.
  slotsAt("A", [3, 3], [8, 3]);
  slotsAt("S", [1, 3], [-2, 3], [2, 3], [11, 3], [1, 6], [2, 6], [5, 6], [8, 6], [11, 6]);
  slotsAt("B", [1, 4, 1], [-2, 4, 1], [-5, 0], [-3, 0], [1, 0], [3, 0]);
  slotsAt("C", [3, 4]);
  slotsAt("L", [9, 4]);
  slotsAt("T", [-10, -4], [-4, -4], [2, -4], [8, -4]);
  put([
    ["crystalfount", [6, 4]], ["goldcat", [5, 5]], ["golddog", [8, 5]], ["moonbed", [5, 4], [8, 4]], ["rainbowbed", [6, 3], [6, 6]],
    ["starlamp", [-2, 7], [1, 7], [-10, 0], [9, 0], [-13, 0]], ["bench", [3, 7], [8, 7]], ["pinkhydrangea", [5, 7], [-9, 0], [7, 0]], ["goldroses", [10, 7]],
    ["minilight", [-4, 3]], ["bench", [-4, 5]], ["whiteroses", [-10, -2], [-4, -2], [2, -2], [8, -2]],
    ["topiarydog", [-10, -1], [3, -1]], ["topiarycat", [-4, -1], [9, -1]], ["lamp", [-9, -1], [-3, -1], [2, -1], [8, -1]],
    ["peonies", [-12, -15], [-8, -15], [5, -15]], ["goldroses", [1, -15], [7, -15]], ["redroses", [-12, -8], [-3, -8], [5, -8]], ["whiteroses", [-8, -8], [1, -8], [10, -8]],
    ["dogcastle", [8, -18]], ["rainbowtree", [6, -20]], ["butterfly", [9, -20]], ["musicbox", [9, -16]], ["fountain", [6, -18]],
  ]);
  // The farm by the shore. Beds, the barn and the kitchens in two tidy rows.
  [[-23, 3], [-21, 3], [-19, 3], [-23, 5], [-21, 5], [-19, 5], [-34, 3], [-32, 3]].forEach(([x, z], i) => station("f" + i, x, z));
  work([["w_barn", -16, 3], ["w_orders", -12, 3], ["w_hens", -16, 6], ["w_goat", -12, 5], ["w_pot", -30, 3], ["w_oven", -27, 3], ["w_juicebar", -33, 5], ["w_goldoven", -30, 6], ["w_cannery", -27, 6]]);
  put([["sunbed", [-23, 7], [-21, 7], [-19, 7]], ["lamp", [-13, 7], [-9, 3], [-17, 7]]]);
  station("w_dish0", -9, 5); station("w_tank0", -9, 6); station("w_box", -28, 5);

  // East harbor: blue and white by the stream.
  work([["w_net", 15, 6], ["w_drift", 18, 6]]);
  slotsAt("T", [20, -17], [33, -4]);
  slotsAt("B", [19, 0], [31, 0]);
  put([
    ["gazebo", [16, -19]], ["bluehydrangea", [15, 3], [16, -15], [21, 0], [33, 0], [19, -10], [31, -10]], ["icetulips", [18, 3], [18, -15], [15, 0], [21, -10], [33, -10]],
    ["bluebells", [15, 5], [18, 5], [15, -10], [20, -15], [28, -15], [30, -15]], ["bluebells", [25, 3]], ["starlamp", [15, -16], [21, -19], [25, 0], [28, 0], [25, -10], [28, -10], [26, 5]],
    ["pirate", [15, -6]], ["aquarium", [19, -5]], ["wishwell", [23, -6]], ["hotspring", [31, -7]], ["bench", [28, -5]], ["bluebells", [19, -7], [21, -7]], ["waterfall", [28, -7]],
    ["bluejacaranda", [32, -20], [32, -17], [32, -13], [33, -2]], ["northlantern", [21, -3], [21, -13], [33, -15]], ["icecart", [32, 3]], ["telescope", [33, 4]],
  ]);

  // South meadow: sunshine colours, the craft row and the big play park.
  work([["w_tea", -26, -7], ["w_spa", -23, -7], ["w_aid", -20, -7], ["w_bench", -17, -7]]);
  slotsAt("T", [-22, -14], [-15, -4]);
  slotsAt("B", [-23, 0], [-34, 0]);
  put([
    ["agilitystart", [-22, -15]], ["podium", [-17, -15]], ["aframe", [-22, -18]], ["seesaw", [-22, -16]], ["weave", [-18, -17]], ["slide", [-22, -20]], ["trampoline", [-18, -20]], ["ballpit", [-15, -20]],
    ["hurdle", [-18, -16], [-15, -18]], ["launcher", [-14, -15]], ["ringjump", [-15, -16]],
    ["poppies", [-21, 0], [-36, 0], [-23, -10], [-35, -10]], ["sunsettulips", [-21, -10], [-16, -10], [-33, -10]], ["cosmos", [-26, -5], [-24, -5], [-22, -5], [-20, -5]], ["sunbed", [-18, -5], [-22, -12], [-16, -5]],
    ["goldenrain", [-16, -14], [-15, -2], [-37, -14], [-37, -19]], ["lemontree", [-35, -16], [-35, -20], [-35, -12], [-37, -3]], ["peachtree", [-16, -12], [-37, -10]],
    ["swing", [-36, -6]], ["picnic", [-33, -7]], ["firepit", [-30, -7]], ["lemonade", [-34, -5]], ["bikes", [-31, -5]], ["windmill", [-37, -17]],
    ["lamp", [-32, 0], [-26, 0], [-22, -11], [-26, -10], [-29, -10], [-14, -10]],
  ]);

  // Fjord hill: water, wisteria and a tree house in the quiet woods, with the workshops below.
  work([["w_sew", 20, -28], ["w_silk", 23, -28], ["w_loom", 26, -28], ["w_toys", 29, -28], ["w_soap", 32, -28], ["w_print", 21, -25], ["w_atelier", 24, -25], ["w_jeweler", 27, -25], ["w_clayshop", 30, -25], ["w_clay", 19, -25]]);
  slotsAt("T", [14, -30], [31, -34]);
  put([
    ["pond", [16, -36]], ["waterfall", [21, -37]], ["koipond", [21, -34]], ["treehouse", [27, -37]], ["mushring", [25, -34]], ["firepit", [28, -33]], ["balloon", [31, -31]], ["fairylights", [24, -31]], ["swing", [28, -31]], ["bench", [26, -32]],
    ["wisteria", [25, -37], [31, -37], [14, -35], [19, -31], [-23, -36], [2, -36]], ["lilactree", [14, -33], [22, -31], [-13, -36], [11, -28]], ["pinkwillow", [17, -31], [-4, -36]],
    ["mushtree", [24, -36], [30, -35], [25, -35], [20, -33]], ["foxgloves", [16, -32], [18, -32], [-24, -33], [-15, -33], [-5, -33], [11, -33], [-23, -24], [11, -24]],
    ["lavbed", [16, -29], [18, -29], [20, -29], [22, -29], [24, -29], [26, -29], [28, -29], [30, -29], [32, -29]],
    ["lupin", [30, -33], [30, -32], [33, -35], [-21, -33], [-12, -33], [3, -33], [14, -24], [-13, -24], [-4, -24]],
    ["peonies", [-24, -21], [-14, -21], [-6, -21], [2, -24]], ["wisteria", [-13, -27], [-4, -27], [2, -27]], ["starlamp", [-2, -24], [1, -24], [-2, -33], [1, -33], [13, -30]],
  ]);

  // North beach: the grand hotel front, with a carousel and a stage.
  work([["w_shell", -26, -50], ["w_spring", -23, -50]]);
  slotsAt("T", [-23, -46], [12, -46]);
  slotsAt("B", [-3, -50], [1, -50]);
  put([
    ["carousel", [25, -49]], ["stage", [20, -46]], ["hallfame", [20, -49]], ["rocket", [30, -46]], ["crystalfount", [30, -49]], ["rainbowtree", [32, -47], [24, -44]], ["photowall", [27, -44]],
    ["fountain", [-5, -50], [3, -50]], ["redroses", [19, -43], [21, -43], [30, -43], [32, -43], [-23, -43], [-14, -43], [-5, -43], [11, -43], [2, -43]], ["moonflowers", [-7, -50], [5, -50], [-12, -50], [10, -50], [-17, -50], [15, -50], [19, -50], [22, -50]],
    ["palm", [-14, -46], [-5, -46], [2, -46], [-30, -46], [-32, -50]], ["moontree", [11, -56], [16, -56], [-4, -56]], ["windmill", [13, -56]], ["snowglobe", [18, -55]], ["starlamp", [-2, -53], [1, -53], [-2, -43], [1, -43], [29, -43]], ["whiteroses", [12, -53], [16, -53], [-14, -53], [-5, -53], [3, -53]],
    ["cafe", [26, -54]], ["musicbox", [14, -54]], ["northlantern", [-2, -48], [1, -48], [29, -49]], ["goldcat", [19, -49]], ["golddog", [24, -49]],
  ]);

  // Clover Field: for puppies.
  put([
    ["puppypen", [-49, -11]], ["cloverden", [-44, -11]], ["dogpool", [-49, -7]], ["digbox", [-46, -7]], ["dogsofa", [-43, -8]], ["dogbunk", [-40, -11]], ["hammock", [-42, -6]], ["hydrant", [-46, -9]], ["treatbar", [-40, -9]], ["sprinkler", [-39, -6]], ["bubblegum", [-51, -13]],
    ["daisies", [-49, -13], [-46, -13], [-43, -13], [-47, -5], [-44, -5], [-41, -5]], ["snuffle", [-44, -9], [-45, -8]], ["balls", [-47, -8]], ["starlamp", [-41, -7]],
  ]);
  // Bumblebee Hill: hives, a glass house and flowers in rows.
  work([["w_alpaca", -44, -20], ["w_hive", -46, -14]]);
  put([
    ["honeyhaven", [-52, -22], [-49, -22]], ["greenhouse", [-46, -22]], ["herbspiral", [-42, -22]], ["pawgarden", [-52, -19]], ["koipond", [-48, -19]], ["beehives", [-54, -17]], ["wishwell", [-44, -17]],
    ["sunbed", [-52, -15], [-50, -15]], ["bubbletulips", [-48, -15], [-39, -22]], ["poppies", [-52, -23], [-50, -23], [-48, -23]], ["tulips", [-46, -23], [-44, -23], [-42, -23]], ["cherry", [-39, -17]], ["bench", [-46, -16]],
  ]);
  // Catkin Grove: everything that can be climbed.
  put([
    ["catloft", [-51, -32], [-41, -32]], ["catgarden", [-47, -32]], ["catbridge", [-51, -29]], ["catwheel", [-47, -29]], ["cattree2", [-44, -29], [-44, -32]], ["cattunnel", [-41, -29]], ["boxfort", [-51, -27]], ["perch", [-48, -27]], ["mushtree", [-45, -27], [-52, -30], [-38, -30]],
    ["cathammock", [-43, -27]], ["yarn", [-41, -27], [-46, -30]], ["catnip", [-51, -25], [-48, -25], [-45, -25]], ["fishfount", [-45, -30]], ["mintmaple", [-39, -26]], ["scratcher", [-42, -30]], ["catstatue", [-43, -25]],
  ]);
  // Sunny Hollow: long afternoons.
  put([
    ["sunseat", [-51, -42], [-41, -42]], ["hotspring", [-47, -42]], ["gazebo", [-48, -38]], ["hammock", [-51, -39]], ["goldenrain", [-43, -39], [-52, -36]], ["lemontree", [-40, -36]], ["goldroses", [-44, -37], [-42, -36], [-51, -34]], ["sunbed", [-44, -35], [-49, -34]], ["cathammock", [-44, -41]], ["dogsofa", [-41, -37]], ["lamp", [-44, -36]],
  ]);
  // West Point: the lighthouse, the stars and the view.
  put([
    ["westlight", [-47, -50]], ["telescope", [-50, -48], [-43, -48]], ["northlantern", [-48, -48], [-44, -48], [-48, -51], [-44, -50]], ["moontree", [-51, -47], [-42, -47]], ["moonflowers", [-49, -46], [-46, -46], [-44, -46]], ["bench", [-47, -45], [-44, -45]], ["lookout", [-51, -45]], ["starlamp", [-49, -45], [-42, -45]], ["rainbow", [-41, -45]],
  ]);

  // Groves and flower corners in the wide meadows behind the houses, never closer than one step to anything else.
  // The dice are the same every time, so the plan is too.
  let dice = 7;
  const roll = (n) => (dice = (dice * 48271) % 2147483647) % n;
  function grove(x, z, w, d, most, kinds) {
    for (let i = 0, n = 0; i < 400 && n < most; i++) {
      const k = kinds[n % kinds.length], c = all[k], left = x + roll(w - c.w + 1), top = z + roll(d - c.d + 1);
      if (cells([left - 1, top - 1, c.w + 2, c.d + 2]).some((e) => full.has(e) && !path.has(e))) continue;
      if (thing(k, left, top, 0, true)) n++;
    }
  }
  const path = new Set(roads.flatMap((r) => cells(r)));
  // The newest things, each in the area it belongs to: as close to the wish as there is room, with a step around it.
  function near(k, x, z) {
    const c = all[k];
    let best = null;
    for (let left = x - 14; left <= x + 14; left++)
      for (let top = z - 9; top <= z + 9; top++) {
        const far = Math.hypot(left - x, (top - z) * 1.4);
        if (best && far >= best[0]) continue;
        if (cells([left - 1, top - 1, c.w + 2, c.d + 2]).some((e) => full.has(e) && !path.has(e))) continue;
        if (free([left, top, c.w, c.d])) best = [far, left, top];
      }
    if (!best) notes.push(`${k} finds no room near ${x},${z}`);
    else thing(k, best[1], best[2]);
  }
  for (const [x, z, ...list] of [
    [-20, -58, "ferriswheel", "cinema", "foodtruck", "clocktower"], [4, -58, "orangery", "peacockbush", "elephantbush", "bunnybush"],
    [20, -61, "observatory", "oldtram", "crystaltree"], [-32, -56, "goldenpaw", "familystatue", "swanbench"],
    [-12, -38, "catpagoda", "zengarden", "teapothouse", "bonsai"], [4, -38, "butterflyhouse", "heartgarden"],
    [-32, -27, "hillden", "grandtree", "readingnook"], [-32, -16, "bonehunt"], [-30, -44, "racetrack", "hopscotch", "secretgarden"], [-6, -58, "flowerstairs"],
    [-46, -39, "teacup", "pawfountain", "carpkites"], [-47, -46, "fishboat", "glasstree"], [-46, -9, "rampkennel", "frisbeegoal"],
    [22, -39, "starfountain", "moonbridge"],
  ])
    for (const k of list) near(k, x, z);
  // Homes first, so every one of the forty places is there.
  grove(-22, -41, 34, 8, 2, ["catcastle", "kennels"]);
  grove(-37, -59, 14, 24, 2, ["kennels", "doghouse5"]);
  grove(-24, -60, 38, 8, 3, ["doghouse5", "catio", "cathouse"]);
  grove(-38, -34, 13, 12, 1, ["catio"]);
  grove(-38, -34, 13, 12, 5, ["wisteria", "foxgloves", "lilactree", "mushtree", "bluebells", "pinkwillow", "lupin"]);
  grove(-38, -58, 13, 22, 6, ["moontree", "moonflowers", "palm", "whiteroses", "bluejacaranda", "northlantern"]);
  grove(-24, -60, 26, 8, 4, ["palm", "moonflowers", "moontree", "whiteroses"]);
  grove(-22, -41, 34, 8, 4, ["wisteria", "peonies", "cherry", "lavbed"]);
  grove(-36, -20, 9, 20, 5, ["peachtree", "cosmos", "goldenrain", "daisies"]);
  grove(-58, -58, 20, 56, 6, ["cherry", "daisies", "peachtree", "tulips", "goldenrain", "poppies"]);

  return { spots, decor, slots, notes, cells };
}

// What stands in the changing places. A feast that has no list of its own shows the season behind it.
export const scenes = {
  w: { T: ["silverfir", "snowcherry"], C: ["snowglobe"], B: ["whiteroses", "icetulips"], S: ["lamp", "northlantern"], L: ["waterfall"] },
  s: { T: ["cherry", "peachtree", "lilactree"], C: ["butterfly"], B: ["tulips", "bubbletulips", "bluebells"], S: ["mushtree", "lamp"], L: ["waterfall"] },
  u: { T: ["lemontree", "wisteria", "bluejacaranda"], C: ["sprinkler"], B: ["sunbed", "poppies", "peonies", "cosmos"], S: ["starlamp", "topiarydog"], L: ["waterfall"] },
  a: { T: ["rubymaple", "sunsetmaple", "maple"], C: ["firepit"], B: ["pumpkins", "goldroses"], S: ["lamp", "mushtree"], L: ["waterfall"] },
  christmas: { A: ["xmasarch"], T: ["xmastree", "silverfir"], C: ["gingerhouse"], B: ["poinsettia"], S: ["candycane", "nutcracker", "xmasgifts", "reindeer"], L: ["sleigh"] },
  newyear: { T: ["confettitree", "silverfir"], C: ["confettitree"], B: ["fireworks", "partytable"], S: ["midnight", "icedogart"] },
  valentine: { A: ["heartarch"], T: ["hearttree", "snowcherry"], C: ["lovefount"], B: ["heartbed", "lovebench"] },
  lunar: { A: ["redlanterns"], T: ["plumtree"], C: ["plumtree"], S: ["mandarins"], L: ["waterfall"], B: ["redroses", "icetulips"] },
  easter: { T: ["eggtree", "cherry"], C: ["bunnyhouse"], B: ["daffodils", "chickcart"], S: ["eggbasket", "bunnystatue"] },
  may: { A: ["ribbonarch"], T: ["ribbonpole", "snowcherry"], C: ["brassstage"], B: ["springbed", "waffles"] },
  midsummer: { T: ["flowerpole", "oak"], C: ["bonfire"], B: ["meadowbed", "strawtable"], L: ["saunaraft"] },
  animals: { A: ["petarch"], C: ["petcake"], S: ["petflag", "petstatue"], T: ["petkennel", "sunsetmaple"] },
  halloween: { A: ["batarch"], T: ["spidertree", "rubymaple"], C: ["spookhouse"], B: ["pumpkins"], S: ["jack", "ghostlamp", "cauldron", "mooncat"] },
  harvest: { A: ["cornarch"], T: ["haystack", "maple"], B: ["asters", "harvestcart", "cornucopia"], S: ["scarecrow", "lamp"] },
};
// Doors nobody can walk to from the pier, for the one who draws the plan.
export function shut(p) {
  const bad = [];
  for (const id in p.spots) {
    if (/^[fw]/.test(id)) continue;
    if (groundError({ spots: { [id]: p.spots[id], ...Object.fromEntries(Object.entries(p.spots).filter(([k]) => /^[fw]/.test(k))) }, decor: p.decor }, 120)) bad.push(id);
  }
  return bad;
}
export function draw(p) {
  const g = groundData.map.map((r) => [...r]), [ox, oz] = groundData.origin;
  const lay = (b, c) => p.cells(b).forEach((k) => { const [x, z] = k.split(",").map(Number); g[z - oz][x - ox] = c; });
  for (const id in p.spots) { const q = p.spots[id], w = /^[fw]/.test(id) ? stationSize(id) : [buildingWidth(id), 4]; lay(footprint(q[0], q[1], w[0], w[1], q[2]), /^[fw]/.test(id) ? "w" : "B"); }
  for (const t of p.decor) { const c = all[t[0]]; lay(footprint(t[1], t[2], c.w, c.d, t[3]), c.walk ? "-" : "+"); }
  return g.map((r, i) => String(i + oz).padStart(4) + "  " + r.join("")).join("\n");
}
