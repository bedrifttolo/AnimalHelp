const assert = require("node:assert/strict"), vm = require("node:vm"), fs = require("node:fs");
const game = vm.createContext({});
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8"), game);
let now = 1798000000, s = game.begin("tilly");
function load(seconds = 0) {
  s = JSON.parse(JSON.stringify(s));
  game.refresh(s, now += seconds);
}
function act(name) {
  game.change(s, name, ++now);
  load();
}
function reach(n) {
  while (s.step < n) {
    if (s.step === 9) now = Math.max(now, s.until);
    if (s.step === 10 && s.next) now = Math.max(now, s.next);
    act(game.steps[s.step][0]);
  }
}
load();
assert.throws(() => act("mine:0"));
reach(12);
assert.equal(s.suitors.length, 2);
assert.notEqual(s.suitors[0].p.m, s.suitors[1].p.m);
assert.ok(s.suitors[0].fit >= 70);
const before = s.coins;
act("mine:0");
assert.equal(s.album[0].kind, "mine");
assert.equal(s.coins, before);
assert.equal(s.xp, 100);
act("post");
assert.equal(s.places.used, 0);
assert.equal(s.pets.used, 1);
assert.equal(s.residents[0].animal, "tilly");
act("name:0:Maisie");
act("romp:0:tennis");
for (const a of ["open:0","keep:0","mine:0","skip"]) assert.throws(() => act(a));
act("next");
assert.equal(s.caseNo, 1);
reach(9);
act("harbor");
s.familyAt = now;
load();
assert.deepEqual([...s.family.picks],[1]);
const old = s.family.no;
act("keep:1");
assert(!s.family);
assert.throws(() => act("adopt:" + old));
act("keep:1");
s.familyAt = now;
load();
const visit = s.family.no;
act("mine:1");
assert.throws(() => act("adopt:" + visit));
assert.equal(s.pets.used, 2);
assert.equal(s.places.used, 0);
act("next");
reach(9);
act("harbor");
assert.equal(s.caseNo, 2);
s.residents[2].partner = false;
assert.throws(() => act("mine:2"), /PETFULL/);
s.xp = game.xpAt(10);
load();
act("mine:2");
assert.equal(s.pets.used, 4);
assert.equal(s.pets.total, 4);
assert.equal(s.places.used, 0);
load(86400 * 30);
assert(!s.family);
assert.deepEqual(s.residents.map(c => c.animal),["tilly","tilly/1","tilly/2"]);
assert.equal(s.residents[0].life.name,"Maisie");
assert.equal(s.residents[0].life.favoriteToy,"tennis");
assert(s.residents.every(c => c.mine && c.life && c.age));
act("next");
reach(12);
assert.throws(() => act("mine:3"), /ACTION/);
assert.equal(s.album.length,3);
console.log("PASS companions • first pet, visits withdrawn, pairs, 30 days, play, name, reunion");
