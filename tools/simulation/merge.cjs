// Turns raw numbers into p10, p50 and p90. As a program it first joins the slices of one group:
// node merge.cjs <seed> <scenario> <result.csv> <slice files...>
const fs = require("fs");
const VERSION = 5;
const HEAD = "version,seed,scenario,group,accounts,metric,p10,p50,p90";
const groups = ["short", "normal", "active", "weekends", "return", "control"];
function summary(out, rows, seed, scenario) {
  rows.forEach((row, g) =>
    Object.entries(row).forEach(([k, v]) => {
      v.sort((a, b) => a - b);
      out.push(
        [
          VERSION,
          seed,
          scenario,
          groups[g],
          v.length,
          k,
          ...[0.1, 0.5, 0.9].map((q) => v[Math.floor(v.length * q)]),
        ].join(","),
      );
    }),
  );
}
if (require.main === module) {
  const [seed, scenario, result, ...files] = process.argv.slice(2);
  const rows = groups.map(() => ({})),
    out = [HEAD];
  for (const f of files)
    JSON.parse(fs.readFileSync(f, "utf8")).forEach((row, g) =>
      Object.entries(row).forEach(([k, v]) => {
        rows[g][k] = (rows[g][k] || []).concat(v);
      }),
    );
  summary(out, rows, seed, scenario);
  fs.writeFileSync(result, out.join("\n") + "\n");
}
module.exports = { summary, HEAD, groups };
