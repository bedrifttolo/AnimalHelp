// What the server says about 400 animals in a home like the island. client/tests/match.gd reads it and compares:
// the player's own card must be measured by the same rule as every family.
const vm = require("vm"), fs = require("fs"), path = require("path");
const ctx = vm.createContext({});
vm.runInContext(
  fs.readFileSync(path.join(__dirname, "../runtime/main.js"), "utf8") + "\nthis.homesData=homesData;this.suit=suit",
  ctx,
);
const h = ctx.homesData;
h.work.push({ home: 95, old: 0 });
h.home.push({ yard: 1, calm: 22 });
h.with.push({ kids: 0, pets: 1, n: 1 });
h.day.push({ pace: 60, skill: 90, likes: "any" });
const p = { w: h.work.length - 1, h: h.home.length - 1, c: h.with.length - 1, d: h.day.length - 1 };
let x = 7;
const roll = () => (x = (x * 48271) % 2147483647) / 2147483647;
const out = [];
for (let i = 0; i < 400; i++) {
  const c = { caseNo: i % 40, traits: [0, 0, 0, 0, 0].map(() => Math.floor(roll() * 100)), age: { stage: i % 4 } };
  out.push([c, ctx.suit(c, p)]);
}
console.log(JSON.stringify(out));
