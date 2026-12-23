// Derive non-rewarding rehearsal states at build time. Never a writable account.
const fs = require("fs"),
  vm = require("vm");
const ctx = vm.createContext({});
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8"), ctx);
const state = ctx.begin("practice"),
  frames = [];
for (let i = 0; i <= 13; i++) {
  frames.push(
    structuredClone({ ...state, coins: 0, xp: 0, gems: 0, until: 0 }),
  );
  if (i < 13) ctx.change(state, ctx.steps[i][0], 1700000000 + i * 20);
}
fs.writeFileSync(
  "client/domain/practice.gd",
  "extends RefCounted\nconst FRAMES=" +
    JSON.stringify(frames) +
    "\nconst ACTIONS=" +
    JSON.stringify(ctx.steps) +
    "\n",
);
