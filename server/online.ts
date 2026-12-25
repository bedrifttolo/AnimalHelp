// Names, friends by name and diamonds for money. A username belongs to one player only: the account
// database refuses a second one, so two players can never get the same.
const reservedNames =
  /^(admin|moderator|support|staff|official|system|nakama|root|potehavn|pawharbor|hjertehavn|t[o0][l1i][o0](_*owner.*|_*eier.*|[_0-9]*)$)/;
const rudeNames = /(fuck|shit|cunt|nigg|fitte|hore|nazi|hitler|porn|rape|kuk$)/;
function nameError(name: any): string {
  if (typeof name !== "string" || !/^[A-Za-z][A-Za-z0-9_]{2,14}$/.test(name))
    return "NAME";
  const low = name.toLowerCase();
  return reservedNames.test(low) || rudeNames.test(low) ? "NAME" : "";
}
const mainKey = (userId: string) => ({
  collection: "shelter",
  key: "main",
  userId: userId,
});
function saveMain(
  nk: any,
  userId: string,
  value: Data,
  version: string,
  more?: Data[],
) {
  value.revision++;
  const all: Data[] = [
    {
      collection: "shelter",
      key: "main",
      userId: userId,
      value: value,
      version: version,
      permissionRead: 0,
      permissionWrite: 0,
    },
  ];
  nk.storageWrite(all.concat(more || []));
}
function online(ctx: Data, logger: any, nk: any, body: string) {
  const req = JSON.parse(body),
    me = ctx.userId,
    say = (code: string, more?: Data) => {
      const out: Data = more || {};
      out.code = code;
      return JSON.stringify(out);
    };
  if (!me || req.protocol !== 1) return say("INVALID");
  if (req.action !== "erase" && !legalAccepted(ctx, nk)) return say("TERMS");
  const now = Math.floor(Date.now() / 1000);
  if (req.action === "find") {
    if (nameError(req.name)) return say("NAME");
    const hit = nk.usersGetUsername([req.name.toLowerCase()])[0];
    if (!hit || (hit.userId || hit.id) === me) return say("NOBODY");
    return say("OK", { id: hit.userId || hit.id, name: hit.displayName });
  }
  const row = nk.storageRead([mainKey(me)])[0];
  if (!row) return say("PRIVATE");
  const s = JSON.parse(JSON.stringify(row.value));
  if (req.action === "people") {
    // Only people already in the player's own lists.
    const x = graph(s),
      ids = x.friends.concat(x.incoming),
      host = hostOf(nk),
      open = host && host !== me;
    if (!ids.length)
      return say("OK", { people: [], host: open ? hostCard(req, nk.storageRead([mainKey(host)])[0]) : null });
    const names: Data = {},
      levelsOf: Data = {},
      nationsOf: Data = {},
      looksOf: Data = {};
    for (const u of nk.usersGetId(ids)) names[u.userId || u.id] = u.displayName;
    let first: Data | null = null;
    for (const r of nk.storageRead(x.friends.concat(open && x.friends.indexOf(host) < 0 ? [host] : []).map(mainKey))) {
      if (open && r.userId === host) first = hostCard(req, r);
      levelsOf[r.userId] = level(r.value.xp);
      nationsOf[r.userId] = r.value.nation || "";
      looksOf[r.userId] = r.value.me || {};
    }
    return say("OK", {
      host: first,
      people: ids.map((id: string) => ({
        id: id,
        name: names[id] || "",
        level: levelsOf[id] || 0,
        nation: nationsOf[id] || "",
        me: wornFor(req, looksOf[id]),
        friend: x.friends.indexOf(id) >= 0,
      })),
    });
  }
  if (req.action === "name") {
    if (nameError(req.name)) return say("NAME");
    // The open house is known by its name.
    if (hostOf(nk) === me) return say("OWNER");
    // The first choice is free at any time. After that once every thirty days.
    if (s.user && s.user !== req.name && now - s.userAt < 30 * 86400)
      return say("WAIT");
    try {
      nk.accountUpdateId(me, req.name.toLowerCase(), req.name);
    } catch (e) {
      return say("TAKEN");
    }
    s.user = req.name;
    s.userAt = now;
    try {
      saveMain(nk, me, s, row.version);
    } catch (e) {
      return say("CONFLICT");
    }
    return say("OK", { name: req.name });
  }
  if (req.action === "erase") {
    // The player asked for it twice. Name, animals, friends and sign-ins all go, and cannot be brought back.
    if (req.sure !== "erase") return say("INVALID");
    // Everybody visits this one, so it takes more than two taps to remove it.
    if (hostOf(nk) === me) return say("OWNER");
    nk.accountDeleteId(me, false);
    return say("OK");
  }
  if (req.action === "buy") return buyGems(ctx, logger, nk, s, row, req, say);
  if (req.action === "may") return say(mayBuy(s, req.sku, now));
  if (req.action === "limit") {
    const code = setLimit(s, req.limit, now);
    if (code !== "OK") return say(code);
    try {
      saveMain(nk, me, s, row.version);
    } catch (e) {
      return say("CONFLICT");
    }
    return say("OK", { purse: s.purse });
  }
  if (req.action === "ads") return say("OK", { ads: adView(s, now) });
  if (req.action === "ad_start" || req.action === "ad_seen") {
    const ticket = req.action === "ad_start" ? nk.uuidv4() : req.ticket;
    let gems = 0;
    if (req.action === "ad_start") {
      const code = adStart(s, ticket, now);
      if (code !== "OK") return say(code, { ads: adView(s, now) });
    } else {
      // Google's practice films send no signed message, so here the phone is believed, and only on test servers.
      if (["local", "sandbox"].indexOf((ctx.env || {}).MODE) < 0) return say("INVALID");
      gems = adSeen(s, ticket, now);
      if (gems < 0) return say("USED", { ads: adView(s, now) });
    }
    try {
      saveMain(nk, me, s, row.version);
    } catch (e) {
      return say("CONFLICT");
    }
    return say("OK", { ticket: ticket, user: me, gems: gems, ads: adView(s, now) });
  }
  if (req.action === "board") {
    const now_ = Math.floor(Date.now() / 1000);
    refresh(s, now_);
    boardNote(ctx, nk, logger, me, s, true);
    const out = boardList(nk, req, me, s);
    return out ? say("OK", out) : say("INVALID");
  }
  if (req.action === "shown") {
    // May other players see the name, figure and flag on the lists? Can be changed at any time.
    if (req.yes !== true && req.yes !== false) return say("INVALID");
    s.shown = req.yes ? 1 : 0;
    try {
      saveMain(nk, me, s, row.version);
    } catch (e) {
      return say("CONFLICT");
    }
    boardNote(ctx, nk, logger, me, s, true);
    return say("OK", { shown: s.shown });
  }
  if (req.action === "partner")
    return partnerData.active
      ? say("OK", {
          name: partnerData.name,
          url: partnerData.url,
          percent: partnerData.percent,
          given: partnerData.handed_over_nok,
          animals: partnerData.animals,
        })
      : say("NOBODY");
  return say("INVALID");
}
// A Google proof must be made for this game. One made for another app is refused.
function oursOnly(ctx: Data, logger: any, nk: any, data: any) {
  const token = String((data.account || data).token || ""),
    mine = String((ctx.env || {}).GOOGLE_CLIENT_IDS || "").split(",");
  let aud = "";
  try {
    aud = JSON.parse(
      nk.binaryToString(nk.base64UrlDecode(token.split(".")[1], false)),
    ).aud;
  } catch (e) {}
  if (!aud || mine.indexOf(aud) < 0) throw Error("Not made for this game");
  return data;
}
// The shop on the phone sells, this server asks Apple or Google whether the receipt is real, and every
// receipt is worth diamonds exactly once. Without keys nothing can be bought.
function buyGems(
  ctx: Data,
  logger: any,
  nk: any,
  s: Data,
  row: Data,
  req: Data,
  say: (code: string, more?: Data) => string,
) {
  const env = ctx.env || {};
  let found: Data[] = [];
  try {
    if (req.platform === "apple" && env.APPLE_IAP_SECRET)
      found = nk.purchaseValidateApple(
        ctx.userId,
        req.receipt,
        true,
        env.APPLE_IAP_SECRET,
      ).validatedPurchases;
    else if (req.platform === "google" && env.GOOGLE_IAP_EMAIL)
      found = nk.purchaseValidateGoogle(
        ctx.userId,
        req.receipt,
        true,
        env.GOOGLE_IAP_EMAIL,
        env.GOOGLE_IAP_KEY,
      ).validatedPurchases;
    else if (req.platform === "test" && env.MODE === "local")
      // Development only: no money, and refused by every other server.
      found = [
        { productId: req.sku, transactionId: "local-" + req.command_id },
      ];
    else return say("SETUP");
  } catch (e) {
    // A forged receipt and a wrong key look the same to the player. Only the owner's log tells them apart.
    logger.warn(
      "receipt not accepted by " + req.platform + ": " + String(e).slice(0, 160),
    );
    return say("RECEIPT");
  }
  const now = Math.floor(Date.now() / 1000);
  let sum = 0,
    used = 0;
  const receipts: Data[] = [];
  if (!s.orders) s.orders = {};
  for (const p of found) {
    if (env.MODE === "sandbox" && (p.environment !== "SANDBOX" ||
        p.userId !== ctx.userId || p.store !== (req.platform === "apple" ? "APPLE_APP_STORE" : "GOOGLE_PLAY_STORE") ||
        p.refundTime > 0)) return say("RECEIPT");
    const pack = packOf(p.productId),
      id = String(p.transactionId);
    if (!pack || !p.transactionId || !id) continue;
    // Our own list decides, not whether the shop's check has been run before: a payment that was checked but
    // never saved must still be delivered the next time. The list belongs to nobody, so no other account can
    // use the same receipt.
    const key = nk.sha256Hash(req.platform + ":" + id),
      at = {
        collection: "receipts",
        key: key,
        userId: nobody,
      };
    const previous = nk.storageRead([at])[0];
    if (previous && previous.value.user !== ctx.userId) return say("RECEIPT");
    if (
      has(s.orders, id) ||
      receipts.some((r: Data) => r.key === key) ||
      previous
    ) {
      used++;
      continue;
    }
    receipts.push({
      collection: at.collection,
      key: at.key,
      userId: at.userId,
      value: {
        user: ctx.userId,
        sku: p.productId,
        at: now,
      },
      // Only if it is not there yet. Saved together with the diamonds, both or neither.
      version: "*",
      permissionRead: 0,
      permissionWrite: 0,
    });
    receipts.push(shareRow(key, pack, now, req.platform === "test" || p.environment === "SANDBOX", req.platform));
    purse(s, now).spent += pack.nok;
    s.orders[id] = { amount: pack.gems, refunded: false };
    sum += pack.gems;
  }
  // A paid thing this version does not know stays with the shop until it is understood.
  if (!sum) return say(used ? "USED" : "RECEIPT");
  s.gems += sum;
  s.purchased = (s.purchased || 0) + sum;
  try {
    saveMain(nk, ctx.userId, s, row.version, receipts);
  } catch (e) {
    return say("CONFLICT");
  }
  return say("OK", { gems: sum });
}
