// Thirty made-up players for ninety days each: nobody may crash, run out of ways on or stop halfway.
// The full run with the tables in docs/BALANCE.md is tools/simulate.sh.
const { spawn } = require("node:child_process"),
  fs = require("node:fs"),
  os = require("node:os"),
  path = require("node:path");
const names = ["short", "normal", "active", "weekends", "return", "control"],
  dir = fs.mkdtempSync(path.join(os.tmpdir(), "weeks-")),
  usual = {};
for (const line of fs.readFileSync("docs/economy.csv", "utf8").split("\n")) {
  const [, , scenario, group, , metric, , p50] = line.split(",");
  if (scenario === "base" && metric === "placements") usual[group] = Number(p50);
}
const one = (g) =>
  new Promise((done) => {
    const file = path.join(dir, String(g));
    let said = "";
    const p = spawn("node", ["tools/simulation/run.cjs", "221226", "30", "base", String(g)], {
      env: { ...process.env, DAYS: "90", SLICE: "0/1", CSV: file },
    });
    p.stderr.on("data", (d) => (said += d));
    p.on("close", (code) => {
      if (code) return done(names[g] + " stopped: " + said.slice(0, 900));
      const row = JSON.parse(fs.readFileSync(file, "utf8")).find((x) => x && x.placements);
      const low = row.placements.filter((n) => n < usual[names[g]] * 0.65);
      if (row.placements.length !== 5) return done(names[g] + ": " + row.placements.length + " players");
      if (low.length) return done(names[g] + " got stuck: " + row.placements + " homes, usually " + usual[names[g]]);
      if (row.stuck_visits.concat(row.poor_days).some((n) => n)) return done(names[g] + " had no way on");
      done("");
    });
  });
Promise.all(names.map((_, g) => one(g))).then((wrong) => {
  fs.rmSync(dir, { recursive: true });
  wrong = wrong.filter(Boolean);
  if (wrong.length) {
    console.error(wrong.join("\n"));
    process.exit(1);
  }
  console.log("PASS weeks • 30 players for 90 days, nobody stuck");
});
