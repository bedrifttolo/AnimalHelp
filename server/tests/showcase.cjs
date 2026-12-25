// The shelter everybody can visit: dressed by itself for every day of the year, open without being friends, closed for
// everything else, and only the owner's side can set it up.
const assert = require("node:assert"),
  fs = require("node:fs"),
  vm = require("node:vm");
let now = Date.UTC(2027, 0, 1, 12) / 1000;
class Clock extends Date {
  static now() {
    return now * 1000;
  }
}
const box = { Date: Clock, Math, JSON, console };
vm.createContext(box);
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8") + "\nObject.assign(this,{online,office,community,dressHouse,groundError,groundData,calendar,placed,begin,change,refresh,xpAt,knownOnly})", box);
const plain = (x) => JSON.parse(JSON.stringify(x));

(async () => {
  const { shelter } = await import("../../tools/tolo.mjs");
  // ------------------------------------------------ a whole year, day by day, with things the owner has done by hand
  // Built once and copied: it takes a second or two to fill forty places.
  const fresh = plain(shelter(now)),
    s = plain(fresh),
    put = () => plain(s.open.put).map((t) => t[0]);
  assert.equal(box.groundError(s.ground, 120, s.cleared), "", "nothing stands in the way");
  assert.ok(s.residents.length >= 38 && s.ground.decor.length > 400, "full of life");
  const own = s.ground.decor.find((t) => t[0] === "carousel"),
    moved = s.ground.decor.find((t) => plain(s.open.put).some((p) => p.join() === t.join()));
  // Moved by the owner: from now on it is theirs and stays, whatever the season.
  const before = moved.join();
  s.ground.decor = s.ground.decor.filter((t) => t !== moved);
  let spot;
  for (let x = -30; x < 30 && !spot; x += 4)
    for (let z = -58; z < 5 && !spot; z += 3) if (!box.groundError({ spots: s.ground.spots, decor: s.ground.decor.concat([[moved[0], x, z, 0]]) }, 120, s.cleared)) spot = [moved[0], x, z, 0];
  s.ground.decor.push(spot);
  assert.equal(box.groundError(s.ground, 120, s.cleared), "");
  const seen = {}, first = {};
  let changes = 0;
  for (let day = 0; day < 365; day++, now += 86400) {
    const cal = box.calendar(now), key = cal.season + ":" + cal.feast;
    if (box.dressHouse(s, now)) changes++;
    assert.equal(s.open.on, key);
    assert.equal(box.dressHouse(s, now), false, "once is enough");
    seen[key] = put();
    if (first[key]) assert.deepEqual(seen[key], first[key], "the same every time");
    first[key] = seen[key];
    assert.ok(seen[key].length >= 34, key + " leaves too many places empty");
  }
  assert.ok(changes >= 14 && changes < 40, "changes with the seasons only: " + changes);
  for (const f of ["newyear", "valentine", "lunar", "easter", "may", "midsummer", "animals", "halloween", "harvest", "christmas"]) {
    const key = Object.keys(seen).find((k) => k.endsWith(":" + f));
    assert.ok(key, f + " never came");
    assert.ok(seen[key].some((k) => box.groundData.catalog[k].feast === f), f + " looks like any other day");
  }
  assert.equal(box.groundError(s.ground, 120, s.cleared), "");
  assert.ok(s.ground.decor.some((t) => t.join() === spot.join()) && s.ground.decor.some((t) => t.join() === own.join()), "what the owner did stays");
  assert.equal(s.ground.decor.filter((t) => t.join() === before).length <= 1, true);
  for (const [k, n] of Object.entries(box.placed(s.ground))) assert.ok(s.items[k] >= n, k + " is owned");

  // ------------------------------------------------ strangers, the host and the owner's side
  const id = (n) => `${String(n).repeat(8)}-2222-4333-8444-555555555555`,
    me = id(1), host = id(2), store = new Map(), at = (k) => k.collection + "/" + k.key + "/" + k.userId;
  let writes = 0, broken = false, password = "";
  const nk = {
    storageRead: (keys) => keys.map((k) => store.get(at(k))).filter(Boolean).map(plain),
    storageWrite(rows) {
      if (broken) throw Error("version");
      writes++;
      for (const r of rows) store.set(at(r), { ...plain(r), version: String(writes) });
    },
    usersGetId: (ids) => ids.map((i) => ({ id: i, displayName: "Somebody" })),
    authenticateEmail(mail, word) {
      if (password && word !== password) throw Error("no");
      password = word;
      return { userId: host };
    },
    accountUpdateId() {}, accountDeleteId() { throw Error("must not happen"); }, sha256Hash: (x) => x, uuidv4: () => "u" + Math.random(),
  };
  const run = (what, who, body) => JSON.parse(box[what]({ userId: who, env: { MODE: "local" } }, { warn() {} }, nk, JSON.stringify({ protocol: 1, ...body })));
  const player = box.begin("p");
  box.change(player, "skip", now);
  box.refresh(player, now);
  store.set(`shelter/main/${me}`, { collection: "shelter", key: "main", userId: me, value: plain(player), version: "1" });
  assert.deepEqual(run("online", me, { action: "people" }), { people: [], host: null, code: "OK" }, "nothing pinned before it is open");
  const open = (more = {}, who = "") => run("office", who, { action: "open", email: "a@b.invalid", password: "long enough for this", state: plain(fresh), ...more }).code;
  assert.equal(open({}, me), "PRIVATE", "never from a phone");
  assert.equal(open({ password: "short" }), "INVALID");
  const shut = plain(fresh);
  shut.ground.decor.push(["oak", 0, -3, 0]);
  assert.equal(open({ state: shut }), "SHAPE", "a plan that breaks the rules is not taken");
  assert.equal(open(), "OK");
  assert.equal(open(), "EXISTS", "never replaced by accident");
  assert.equal(open({ replace: true, password: "another long password" }), "PASSWORD");
  store.get(`shelter/main/${host}`).value.social = { friends: [id(3)], incoming: [], blocked: [], mail: [], sent: [], day: -1, joined: false };
  assert.equal(open({ replace: true }), "OK");
  assert.deepEqual(store.get(`shelter/main/${host}`).value.social.friends, [id(3)], "friends stay when the plan is set back");
  const list = run("online", me, { action: "people" });
  assert.equal(list.host.name, "Tolo (Owner)");
  assert.equal(list.host.id, host);
  assert.equal(run("online", host, { action: "people" }).host || null, null, "not on top of its own list");
  // The first visitor of a new season sees it at once, and saves it once.
  now = Date.UTC(2028, 6, 12, 12) / 1000;
  writes = 0;
  broken = true;
  const visit = () => run("community", me, { action: "visit", peer: host });
  assert.equal(visit().code, "OK", "somebody else was saving just then");
  broken = false;
  const seen_ = visit().snapshot;
  visit();
  assert.equal(writes, 1);
  assert.equal(store.get(`shelter/main/${host}`).value.open.on, "u:");
  assert.ok(seen_.ground.decor.some((t) => t[0] === "topiarydog") && !seen_.ground.decor.some((t) => /^xmas/.test(t[0])), "summer in July");
  assert.equal(seen_.beds.length, 8);
  // An app made before the newest things came is not shown them, neither on the ground nor on the host.
  const isNew = (k) => (box.groundData.catalog[k] || box.robeData.pieces[k] || {}).since > 13;
  assert.ok(Object.keys(box.robeData.pieces).some(isNew));
  store.get(`shelter/main/${host}`).value.me = { ...plain(box.robeData.start), hat: Object.keys(box.robeData.pieces).find((k) => isNew(k) && box.robeData.pieces[k].slot === "hat") };
  const old_ = visit().snapshot, new_ = run("community", me, { action: "visit", peer: host, knows: 14 }).snapshot;
  assert.ok(!old_.ground.decor.some((t) => isNew(t[0])) && !isNew(old_.me.hat) && old_.me.top === box.robeData.start.top, "older apps");
  assert.ok(new_.ground.decor.filter((t) => isNew(t[0])).length > 30 && isNew(new_.me.hat), "this app");
  assert.equal(store.get(`shelter/main/${host}`).value.ground.decor.length, new_.ground.decor.length, "nothing is taken away for good");
  const cards = (knows) => run("online", me, { action: "people", knows }).host.me.hat;
  assert.ok(!isNew(cards()) && isNew(cards(14)));
  for (const secret of ["coins", "gems", "social", "orders", "farm", "open", "purse", "ledger"]) assert.ok(!(secret in seen_), secret + " is nobody's business");
  for (const action of ["invite", "heart", "gift", "report", "accept"])
    assert.equal(run("community", me, { action, peer: host, command_id: action, expected_revision: 0, why: "name", good: "carrot", n: 1 }).code, "PRIVATE", action);
  assert.equal(run("community", me, { action: "visit", peer: id(4) }).code, "PRIVATE");
  store.set(`shelter/main/${id(4)}`, { ...plain(store.get(`shelter/main/${me}`)), userId: id(4) });
  assert.equal(run("community", me, { action: "visit", peer: id(4) }).code, "PRIVATE", "everybody else is still for friends only");
  for (const name of ["Tolo", "tolo", "ToIo", "T0L0", "Tolo_Owner", "toloowner1", "Tolo_", "tolo99"]) assert.equal(run("online", me, { action: "name", name }).code, "NAME", name);
  for (const name of ["Tolouse", "Tolomeo", "Bartolo"]) assert.equal(run("online", me, { action: "name", name }).code, "OK", name), delete store.get(`shelter/main/${me}`).value.user;
  assert.equal(run("online", host, { action: "name", name: "Nora" }).code, "OWNER");
  assert.equal(run("online", host, { action: "erase", sure: "erase" }).code, "OWNER", "not deleted by two taps");
  assert.equal(box.knownOnly({}, {}, {}, { create: true }).create, false, "nobody makes an account with an address");
  console.log(`PASS showcase: a year of ${changes} changes, ${Object.keys(seen).length} looks, ${s.ground.decor.length} things`);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
