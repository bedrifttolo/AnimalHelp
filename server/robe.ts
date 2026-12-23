// The player's own character. Everybody chooses skin, hair and eyes freely; clothes are bought once and kept.
// A look travels as its values in a fixed order, so nothing else can be stored by the client.
function ownsPiece(s: Data, k: string) {
  const it = robeData.pieces[k];
  return (!it.price && !it.gems) || !!(s.robe && s.robe[k]);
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
  const v = a.slice(3).split("."),
    lookOrder = Object.keys(robeData.start);
  if (v.length !== lookOrder.length) throw Error("SHAPE");
  const look: Data = {};
  lookOrder.forEach((k, i) => {
    if (typeof robeData.start[k] === "number") {
      const most =
        k === "freckles" || k === "lash"
          ? 2
          : k === "skin" || k === "eyes" || k === "tint"
            ? robeData[k]
            : robeData.cloth;
      const n = Number(v[i]);
      if (!/^\d+$/.test(v[i]) || !(n < most)) throw Error("SHAPE");
      look[k] = n;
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
