const assert = require("node:assert/strict");
const vm = require("node:vm"), fs = require("node:fs");
const g = vm.createContext({});
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8") + "\nthis.gifts=groundData.gifts", g);
let now = 1798000000, s = g.begin("yard");
function act(a) {
  g.change(s, a, ++now);
  s = JSON.parse(JSON.stringify(s));
  g.refresh(s, now);
}
g.refresh(s, now);
for (const a of ["skip", "next", "sit", "harbor"]) act(a);
const at = k => s.ground.decor.findIndex(t => t[0] === k);
const cat = at("cathouse"), dog = at("doghouse");
assert.ok(cat >= 0 && dog >= 0);
assert.throws(() => act("den:1:" + dog), /ITEM/);
assert.throws(() => act("den:999:" + cat), /ACTION/);
const t = s.ground.decor[cat];
s.sites = [{k:t[0],x:t[1],z:t[2],end:now+90}];
assert.throws(() => act("den:1:" + cat), /ITEM/);
s.sites = [];
act("den:1:" + cat);
act("open:1");
act("harbor");
assert.deepEqual(s.residents[0].den, t.slice(0,3));
s.residents.push({...s.residents[0],caseNo:5,den:undefined});
assert.throws(() => act("den:5:" + cat), /FULL/);
s.residents.pop();
const plan = JSON.parse(JSON.stringify(s.ground));
plan.decor.reverse();
act("ground:" + JSON.stringify(plan));
assert.deepEqual(s.residents[0].den, t.slice(0,3));
const moved = plan.decor[at("cathouse")];
for (let x = -15; x < 15; x++) {
  moved[1] = x;
  if (x !== t[1] && !g.groundError(plan, g.level(s.xp), s.cleared)) break;
}
act("ground:" + JSON.stringify(plan));
assert.notEqual(moved[1], t[1]);
assert.deepEqual(s.residents[0].den, moved.slice(0,3));
plan.decor.splice(at("cathouse"),1);
act("ground:" + JSON.stringify(plan));
assert.ok(!s.residents[0].den);
const before = {...s.items};
g.award(s, g.xpAt(120)-s.xp);
g.award(s, 1);
for (const item of Object.values(g.gifts)) assert.equal(s.items[item], (before[item] || 0) + 1);
console.log("PASS den • species, construction, capacity, resume, move, store, level gifts once");
