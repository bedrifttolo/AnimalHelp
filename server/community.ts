// Internal server. No access to animal records through the visit interface.
function graph(s: Data) {
  if (!s.social)
    s.social = {
      friends: [],
      incoming: [],
      blocked: [],
      mail: [],
      sent: [],
      day: -1,
      joined: false,
    };
  return s.social;
}
const reportWhy = ["name", "look", "bother", "other"];
function community(ctx: Data, logger: any, nk: any, body: string) {
  if (!legalAccepted(ctx, nk)) return '{"code":"TERMS"}';
  const req = JSON.parse(body),
    me = ctx.userId,
    peer = req.peer;
  if (
    !me ||
    peer === me ||
    req.protocol !== 1 ||
    !/^([a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12})$/.test(
      peer,
    )
  )
    return '{"code":"INVALID"}';
  const key = (userId: string) => ({
    collection: "shelter",
    key: "main",
    userId: userId,
  });
  const rows = JSON.parse(JSON.stringify(nk.storageRead([key(me), key(peer)])));
  if (rows.length !== 2) return '{"code":"PRIVATE"}';
  const mine = rows[0].userId === me ? rows[0] : rows[1],
    other = rows[0].userId === peer ? rows[0] : rows[1];
  const a = mine.value,
    b = other.value,
    x = graph(a),
    y = graph(b);
  const now = Math.floor(Date.now() / 1000),
    day = Math.floor(now / 86400);
  const remove = (v: string[], k: string) => v.filter((i) => i !== k);
  if (x.blocked.indexOf(peer) >= 0 || y.blocked.indexOf(me) >= 0)
    return '{"code":"PRIVATE"}';
  const linked = x.friends.indexOf(peer) >= 0 && y.friends.indexOf(me) >= 0;
  if (req.action === "visit") {
    // Friends, the one house whose door is open to all, and those who have said yes to being seen on the lists.
    if (hostOf(nk) === peer) dressForVisit(nk, other, now);
    else if (!linked && !(b.shown === 1 && b.user)) return '{"code":"PRIVATE"}';
    return JSON.stringify({
      code: "OK",
      snapshot: {
        ground: groundFor(req, b.ground),
        map: b.map || "fjord",
        built: b.built,
        // Stars and paint, so friends see the shelter the way it was made.
        looks: b.looks || {},
        stars: Object.keys(b.farm ? b.farm.posts : {}).reduce(
          (all: Data, k) => {
            all[k] = b.farm.posts[k].star || 1;
            return all;
          },
          {},
        ),
        // What grows in the beds: which crop, and how far it has come.
        beds: ((b.farm && b.farm.beds) || []).map((bed: any) =>
          bed ? "c_" + bed.g + "_" + (now >= bed.end ? 3 : now - bed.at > 0.42 * (bed.end - bed.at) ? 2 : 1) : "",
        ),
        // Only mark pets that the visitor can see. Never share the account's arrival counter.
        classicPets: (b.residents || [])
          .filter((c: Data) => !c.partner)
          .slice(0, 40)
          .filter(
            (c: Data) => b.breedFrom === undefined || c.caseNo < b.breedFrom,
          )
          .map((c: Data) => c.caseNo),
        earlierPets: (b.residents || [])
          .filter((c: Data) => !c.partner)
          .slice(0, 40)
          .filter(
            (c: Data) => b.wideFrom === undefined || c.caseNo < b.wideFrom,
          )
          .map((c: Data) => c.caseNo),
        pets: (b.residents || [])
          .filter((c: Data) => !c.partner)
          .slice(0, 40)
          .map((c: Data) => c.caseNo),
        // How old the visible ones are, and what the ones born here look like. Nothing about who the parents were.
        folk: (b.residents || [])
          .filter((c: Data) => !c.partner)
          .slice(0, 40)
          .map((c: Data) => ({
            n: c.caseNo,
            m: c.age ? c.age.months : 24,
            ...(c.born
              ? {
                  b: knows(req) < 15 ? lifeData.roster.like[c.born.b] || c.born.b : c.born.b,
                  mix: c.born.mix.map((x: string) => (knows(req) < 15 ? lifeData.roster.like[x] || x : x)),
                  coat: c.born.coat,
                  tint: c.born.tint || 0,
                }
              : {}),
          })),
        level: level(b.xp),
        house: b.house || 1,
        name: b.user || "",
        nation: b.nation || "",
        me: wornFor(req, b.me),
        at: other.updateTime,
      },
    });
  }
  if (!req.command_id || typeof req.command_id !== "string")
    return '{"code":"INVALID"}';
  if (a.history.indexOf(req.command_id) >= 0) return '{"code":"REPLAY"}';
  if (req.expected_revision !== a.revision) return '{"code":"CONFLICT"}';
  const more: Data[] = [];
  switch (req.action) {
    case "invite":
      if (linked || y.incoming.indexOf(me) >= 0 || y.incoming.length >= 20)
        return '{"code":"LIMIT"}';
      // Everybody can visit already, and nobody could answer that many.
      if (hostOf(nk) === peer) return '{"code":"PRIVATE"}';
      y.incoming.push(me);
      break;
    case "accept":
      if (linked || x.incoming.indexOf(peer) < 0) return '{"code":"PRIVATE"}';
      x.incoming = remove(x.incoming, peer);
      y.incoming = remove(y.incoming, me);
      x.friends.push(peer);
      y.friends.push(me);
      break;
    case "report":
      // Kept with the one it is about, so it goes when that account goes. Who told is only a scrambled number.
      if (reportWhy.indexOf(req.why) < 0) return '{"code":"INVALID"}';
      // Also a name somebody has chosen to show on the lists.
      if (!linked && x.incoming.indexOf(peer) < 0 && b.shown !== 1) return '{"code":"PRIVATE"}';
      if (!x.told || x.told.day !== day) x.told = { day: day, n: 0 };
      if (x.told.n >= 5) return '{"code":"LIMIT"}';
      x.told.n++;
      more.push({
        collection: "reports",
        key: nk.sha256Hash("report:" + me + ":" + peer).slice(0, 40),
        userId: peer,
        value: { why: req.why, name: b.user || "", at: now },
        permissionRead: 0,
        permissionWrite: 0,
      });
    // Whoever is reported is also blocked at once.
    case "block":
    case "remove":
      if (req.action !== "remove") x.blocked.push(peer);
      x.friends = remove(x.friends, peer);
      y.friends = remove(y.friends, me);
      x.incoming = remove(x.incoming, peer);
      y.incoming = remove(y.incoming, me);
      break;
    case "heart":
      if (!linked) return '{"code":"PRIVATE"}';
      if (x.day !== day) {
        x.day = day;
        x.sent = [];
      }
      if (x.sent.length >= 5 || x.sent.indexOf(peer) >= 0)
        return '{"code":"LIMIT"}';
      x.sent.push(peer);
      y.mail.push({ from: me, at: now, kind: "heart" });
      // Hearts make room for new ones, unopened gifts stay.
      if (y.mail.length > 20)
        y.mail.splice(
          Math.max(0, y.mail.map((m: Data) => m.kind).indexOf("heart")),
          1,
        );
      break;
    case "gift": {
      // Something from the own storage, once a day to each friend and five a day in all.
      if (!linked) return '{"code":"PRIVATE"}';
      const g = has(goodsData.goods, req.good)
          ? goodsData.goods[req.good]
          : null,
        n = req.n;
      if (!g || g.kind === "special" || !(n >= 1 && n <= 5) || n % 1)
        return '{"code":"INVALID"}';
      if (!a.farm || (a.farm.store[req.good] || 0) < n)
        return '{"code":"GOODS"}';
      if (!x.given || x.given.day !== day) x.given = { day: day, to: [] };
      if (x.given.to.length >= 5 || x.given.to.indexOf(peer) >= 0)
        return '{"code":"LIMIT"}';
      if (y.mail.filter((m: Data) => m.kind === "gift").length >= 10)
        return '{"code":"FULL"}';
      stock(a, req.good, -n);
      x.given.to.push(peer);
      y.mail.push({ from: me, at: now, kind: "gift", g: req.good, n: n });
      count(a, "gift");
      break;
    }
    default:
      return '{"code":"INVALID"}';
  }
  a.history.push(req.command_id);
  if (a.history.length > 64) a.history.shift();
  a.revision++;
  b.revision++;
  try {
    nk.storageWrite(
      [mine, other]
        .map(
          (r): Data => ({
            collection: "shelter",
            key: "main",
            userId: r.userId,
            value: r.value,
            version: r.version,
            permissionRead: 0,
            permissionWrite: 0,
          }),
        )
        .concat(more),
    );
  } catch (e) {
    return '{"code":"CONFLICT"}';
  }
  return '{"code":"OK"}';
}
