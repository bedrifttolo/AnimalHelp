// The player's own character. Everybody chooses skin, hair and eyes freely; clothes are bought once and kept.
// A look travels as its values in a fixed order, so nothing else can be stored by the client.
function ownsPiece(s: Data, k: string) {
  const it = robeData.pieces[k];
  return (!it.price && !it.gems) || !!(s.robe && s.robe[k]);
}
// An app has no drawing of things that came after it was made. It says which round it knows, and later things are left
// out when it looks at somebody else's shelter or character. Apps from before this say nothing.
function knows(req: Data): number {
  return typeof req.knows === "number" ? req.knows : 13;
}
function wornFor(req: Data, me: Data | undefined): Data {
  const out: Data = {},
    since = knows(req),
    all = Object.keys(robeData.start);
  // Before round 15 a look had fewer parts and fewer colours. Each new colour becomes the nearest of those.
  for (const k of since < 15 ? all.slice(0, robeData.first) : all) {
    if (!me || me[k] === undefined) continue;
    const v = me[k],
      it = robeData.pieces[v];
    if (it && it.since > since) out[k] = robeData.start[k];
    else if (since < 15 && typeof v === "number")
      out[k] = k === "freckles" || k === "lash" ? Math.min(1, v) : (robeData.former[k] || robeData.former.cloth)[v] || 0;
    else out[k] = v;
  }
  return out;
}
// The player's own save, as an app from before can read it.
function shownTo(req: Data, s: Data): Data {
  if (!s || knows(req) >= 16) return s;
  const t = olderTasks(s);
  return knows(req) >= 15 ? t : { ...olderBreeds(t), ...(s.me ? { me: wornFor(req, s.me) } : {}) };
}
function groundFor(req: Data, ground: Data): Data {
  return {
    ...ground,
    decor: ground.decor.filter((t: any[]) => !(groundData.catalog[t[0]].since > knows(req))),
  };
}
function robeAction(s: Data, a: string, now: number): boolean {
  if (a.indexOf("robe:") === 0) {
    const p = a.split(":"),
      it = spare(robeData.pieces, p[1]);
    if (ownsPiece(s, p[1])) throw Error("OWNED");
    shop(s, it, "robe:" + p[1], p[2], now);
    if (!s.robe) s.robe = {};
    s.robe[p[1]] = 1;
    count(s, "robe");
    return true;
  }
  if (a.indexOf("me:") !== 0) return false;
  const all = Object.keys(robeData.start),
    v = a.slice(3).split(".");
  // Apps from before round 15 send only the first part; what they do not know about stays as it was.
  if (v.length !== all.length && v.length !== robeData.first) throw Error("SHAPE");
  const look: Data = { ...robeData.start, ...(s.me || {}) };
  all.slice(0, v.length).forEach((k, i) => {
    if (typeof robeData.start[k] === "number") {
      if (!/^\d{1,3}$/.test(v[i]) || !(Number(v[i]) < robeData.most[k])) throw Error("SHAPE");
      look[k] = Number(v[i]);
      return;
    }
    if (v[i] === "") {
      if (k === "top" || k === "low" || k === "shoe") throw Error("SHAPE");
      look[k] = "";
      return;
    }
    const it = spare(robeData.pieces, v[i]);
    if (it.slot !== k) throw Error("SHAPE");
    if (!ownsPiece(s, v[i])) throw Error("STOCK");
    look[k] = v[i];
  });
  s.me = look;
  return true;
}
