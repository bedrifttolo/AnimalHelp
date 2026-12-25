// Which steps players reach and what goes wrong, counted for everyone together. The game only sends this when the player
// has said yes. No name, account, device or address is written down, so nothing here can be traced to a person.
const countKey = /^(step|time|left|open|back|play|slow|fault):[a-z0-9_]{1,24}$/;
const countShards = 8;
function numbers(ctx: Data, logger: any, nk: any, body: string) {
  if (!legalAccepted(ctx, nk)) return '{"code":"TERMS"}';
  const req = JSON.parse(body);
  if (!ctx.userId || req.protocol !== 1 || req.yes !== true)
    return '{"code":"INVALID"}';
  // A brake against misuse. Only in memory, and gone within the hour.
  const brake = "numbers:" + ctx.userId,
    sent = Number(nk.localcacheGet(brake) || 0);
  if (sent >= 40) return '{"code":"LIMIT"}';
  nk.localcachePut(brake, sent + 1, 3600);
  const day = new Date().toISOString().slice(0, 10),
    add: Data = {};
  let many = 0;
  for (const k in req.counts || {}) {
    const n = req.counts[k];
    if (!countKey.test(k) || !(n >= 1 && n <= 3600) || n % 1 || ++many > 60)
      return '{"code":"INVALID"}';
    add[k] = n;
  }
  const faults = (req.faults || []).slice(0, 5).map(cleanFault);
  if (many)
    tally(
      nk,
      "numbers",
      day + "." + Math.floor(Math.random() * countShards),
      (v) => {
        for (const k in add)
          if (has(v, k) || Object.keys(v).length < 500)
            v[k] = (v[k] || 0) + add[k];
      },
    );
  for (const f of faults)
    if (f.text)
      tally(
        nk,
        "faults",
        nk.sha256Hash([f.version, f.system, f.text].join("|")).slice(0, 40),
        (v) => {
          v.n = (v.n || 0) + 1;
          v.first = v.first || day;
          v.last = day;
          v.text = f.text;
          v.where = f.where;
          v.version = f.version;
          v.system = f.system;
        },
      );
  return '{"code":"OK"}';
}
// Anything that might point at a person is taken out, also if the game forgot to.
function cleanFault(f: Data): Data {
  const tidy = (v: any, n: number) =>
    String(v || "")
      .replace(/[^ -~\n]/g, "?")
      .replace(/[0-9a-f]{8}-[0-9a-f-]{27}/gi, "<id>")
      .replace(/[0-9a-f]{24,}/gi, "<id>")
      .replace(/[^\s@"']+@[^\s@"']+/g, "<mail>")
      .replace(/\/(Users|home|var|data|private)\/[^\s"']*/g, "<path>")
      .slice(0, n);
  return {
    text: tidy(f && f.text, 400),
    where: tidy(f && f.where, 60),
    version: tidy(f && f.version, 20),
    system: tidy(f && f.system, 20),
  };
}
// Reads, changes and writes one shared row. Two at the same moment: the second tries again.
function tally(
  nk: any,
  collection: string,
  key: string,
  change: (v: Data) => void,
) {
  const at = { collection: collection, key: key, userId: nobody };
  for (let i = 0; i < 4; i++) {
    const old = nk.storageRead([at])[0],
      v = old ? JSON.parse(JSON.stringify(old.value)) : {};
    change(v);
    try {
      nk.storageWrite([
        {
          collection: collection,
          key: key,
          userId: nobody,
          value: v,
          version: old ? old.version : "*",
          permissionRead: 0,
          permissionWrite: 0,
        },
      ]);
      return;
    } catch (e) {}
  }
}
// For the owner only: called from the server's own side with its secret key, never by a player.
const officeBooks = ["numbers", "faults", "reports", "share", "settlements"];
function office(ctx: Data, logger: any, nk: any, body: string) {
  if (ctx.userId) return '{"code":"PRIVATE"}';
  const req = JSON.parse(body);
  if (req.action === "reconcile")
    return JSON.stringify({code: settleProceeds(nk, req)});
  if (req.action === "open") return JSON.stringify(openDoors(nk, req));
  if (req.action === "ad") return JSON.stringify({ code: adNews(nk, req) });
  if (req.action === "list" && officeBooks.indexOf(req.book) >= 0) {
    // Reports lie with the one they are about, the rest belongs to nobody.
    const got = nk.storageList(
      req.book === "reports" ? null : nobody,
      req.book,
      100,
      req.cursor || "",
    );
    return JSON.stringify({
      code: "OK",
      cursor: got.cursor || "",
      rows: (got.objects || []).map((o: Data) => ({
        key: o.key,
        ...(req.book === "reports" ? { about: o.userId } : {}),
        ...o.value,
      })),
    });
  }
  if (req.action === "tidy") {
    // Counts are kept for a year, crash reports for three months.
    const day = (n: number) =>
      new Date(Date.now() - n * 86400000).toISOString().slice(0, 10);
    let gone = 0;
    for (const book of ["numbers", "faults"]) {
      let cursor = "";
      do {
        const got = nk.storageList(nobody, book, 100, cursor),
          old = (got.objects || []).filter((o: Data) =>
            book === "numbers"
              ? o.key.slice(0, 10) < day(365)
              : o.value.last < day(90),
          );
        if (old.length)
          nk.storageDelete(
            old.map((o: Data) => ({
              collection: book,
              key: o.key,
              userId: nobody,
            })),
          );
        gone += old.length;
        cursor = got.cursor || "";
      } while (cursor);
    }
    return JSON.stringify({ code: "OK", gone: gone });
  }
  if (req.action === "settle" || req.action === "rename") {
    // The report has been looked at. "rename" also takes the name away; the player chooses a new one.
    if (req.action === "rename") {
      const row = nk.storageRead([mainKey(req.about)])[0];
      if (!row) return '{"code":"NOBODY"}';
      const s = JSON.parse(JSON.stringify(row.value)),
        plain = "friend" + nk.sha256Hash(req.about).slice(0, 12);
      nk.accountUpdateId(req.about, plain, "");
      delete s.user;
      delete s.userAt;
      saveMain(nk, req.about, s, row.version);
      // The name also leaves the lists now, not the next time that player plays.
      boardGone(nk, req.about);
    }
    const got = nk.storageList(req.about, "reports", 100, "");
    if ((got.objects || []).length)
      nk.storageDelete(
        got.objects.map((o: Data) => ({
          collection: "reports",
          key: o.key,
          userId: req.about,
        })),
      );
    return JSON.stringify({ code: "OK", gone: (got.objects || []).length });
  }
  if (req.action === "unlist" || req.action === "relist") {
    // Somebody has written that they want no place on the leaderboards, not even without a name. The player name or the id.
    const hit = typeof req.about === "string" && !nameError(req.about) ? nk.usersGetUsername([req.about.toLowerCase()])[0] : null,
      id = hit ? hit.userId || hit.id : req.about,
      row = /^[a-f0-9-]{36}$/.test(String(id)) ? nk.storageRead([mainKey(id)])[0] : null;
    if (!row) return '{"code":"NOBODY"}';
    const s = JSON.parse(JSON.stringify(row.value));
    if (req.action === "unlist") s.unlisted = 1;
    else delete s.unlisted;
    saveMain(nk, id, s, row.version);
    boardGone(nk, id);
    return '{"code":"OK","gone":1}';
  }
  return '{"code":"INVALID"}';
}
