// What the owner can read from the game's own server. No names, except the player name in a report.
//   node tools/insight.mjs steps            where new players stop in the first ten minutes
//   node tools/insight.mjs use              what is opened, how long people play, who comes back
//   node tools/insight.mjs faults           crashes and errors, the most common first
//   node tools/insight.mjs reports          players reported by others
//   node tools/insight.mjs share            what is set aside for the shelter, month by month
//   node tools/insight.mjs rename|settle <player id>   take a name away, or close a report without doing anything
//   node tools/insight.mjs unlist|relist <player name or id>   no place on the leaderboards for whoever has asked for it
//   node tools/insight.mjs tidy             delete counts older than a year and crash reports older than three months
// Another server: SERVER=https://... OFFICE_KEY=<the server's secret http key>
const server = process.env.SERVER || "http://127.0.0.1:7350",
  key = process.env.OFFICE_KEY || "defaulthttpkey";
const [what = "steps", about] = process.argv.slice(2);
async function ask(body) {
  const r = await fetch(
    `${server}/v2/rpc/office?unwrap=true&http_key=${encodeURIComponent(key)}`,
    { method: "POST", body: JSON.stringify(body) },
  );
  if (!r.ok) throw Error("The server said " + r.status);
  return r.json();
}
async function book(name) {
  const rows = [];
  let cursor = "";
  do {
    const got = await ask({ action: "list", book: name, cursor });
    rows.push(...got.rows);
    cursor = got.cursor;
  } while (cursor);
  return rows;
}
async function counts() {
  const all = {};
  for (const row of await book("numbers"))
    for (const k in row) if (k.includes(":")) all[k] = (all[k] || 0) + row[k];
  return all;
}
const pad = (t, n) => String(t).padEnd(n),
  left = (t, n) => String(t).padStart(n);
if (what === "steps") {
  // The order a new player meets them. Later goals can be done in another order, so a small rise is normal.
  const c = await counts(),
    order = Object.keys(c)
      .filter((k) => k.startsWith("step:"))
      .map((k) => k.slice(5))
      .sort();
  if (!order.length) console.log("Nobody has said yes to being counted yet.");
  else
    console.log(
      pad("step", 26) + "reached  of all  kept  after  put away here\n",
    );
  const first = c["step:" + order[0]];
  order.forEach((k, i) => {
    const n = c["step:" + k],
      before = i ? c["step:" + order[i - 1]] : n,
      time = Math.round((c["time:" + k] || 0) / n);
    console.log(
      pad(k, 26) +
        left(n, 7) +
        left(Math.round((100 * n) / first) + " %", 8) +
        left(Math.round((100 * n) / before) + " %", 7) +
        left(
          Math.floor(time / 60) + ":" + String(time % 60).padStart(2, "0"),
          7,
        ) +
        left(c["left:" + k] || 0, 11),
    );
  });
  console.log(
    '\n"kept" is how many of those at the step before came this far. "after" is playing time on average.\n"put away here" counts how often the game was closed at that step in the first ten minutes; some come back.',
  );
} else if (what === "use") {
  const c = await counts();
  for (const group of ["play", "back", "slow", "open"]) {
    console.log("\n" + group);
    Object.keys(c)
      .filter((k) => k.startsWith(group + ":"))
      .sort((a, b) => c[b] - c[a])
      .forEach((k) =>
        console.log("  " + pad(k.slice(group.length + 1), 24) + left(c[k], 7)),
      );
  }
} else if (what === "faults") {
  const rows = (await book("faults")).sort((a, b) => b.n - a.n);
  if (!rows.length) console.log("No crash reports.");
  for (const f of rows)
    console.log(
      `${f.n} × ${f.version} ${f.system}, ${f.first} to ${f.last}, at "${f.where}"\n    ${f.text.replace(/\n/g, "\n    ")}\n`,
    );
} else if (what === "reports") {
  const by = {};
  for (const r of await book("reports")) (by[r.about] ??= []).push(r);
  const all = Object.entries(by).sort((a, b) => b[1].length - a[1].length);
  if (!all.length) console.log("Nobody has been reported.");
  for (const [id, list] of all) {
    const why = {};
    for (const r of list) why[r.why] = (why[r.why] || 0) + 1;
    console.log(
      `${id}  "${list.at(-1).name}"  ${Object.entries(why)
        .map(([k, n]) => k + " × " + n)
        .join(", ")}`,
    );
  }
} else if (what === "share") {
  const months = {};
  for (const r of await book("share")) {
    const m = (months[new Date(r.at * 1000).toISOString().slice(0, 7)] ??= {
      n: 0,
      nok: 0,
      ore: 0,
      back: 0,
      test: 0,
    });
    if (r.test) m.test++;
    else if (r.back) m.back++;
    else {
      m.n++;
      m.nok += r.nok;
      m.ore += r.ore;
    }
  }
  if (!Object.keys(months).length) console.log("No payments yet.");
  for (const k of Object.keys(months).sort()) {
    const m = months[k];
    console.log(
      `${k}: ${m.n} payments, ${m.nok} NOK. Set aside ${(m.ore / 100).toFixed(2)} NOK. Given back: ${m.back}. Tests, not counted: ${m.test}.`,
    );
  }
  console.log(
    "\nAn estimate from content/partner.json. Check against the shops' own statements before paying. This tool moves no money.",
  );
} else if (["rename", "settle", "unlist", "relist"].includes(what) && about)
  console.log(await ask({ action: what, about }));
else if (what === "tidy") console.log(await ask({ action: "tidy" }));
else {
  console.log(
    "steps | use | faults | reports | share | rename <id> | settle <id> | unlist <name> | tidy",
  );
  process.exitCode = 1;
}
