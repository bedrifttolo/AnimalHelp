// Test harness only. No client-supplied payment assertions accepted by RPC.
const catalog: Data = { bow: 3, raincoat: 6, bed: 12, outfit: 18, garden: 30 };
function purchase(s: Data, item: string, confirmed: number) {
  if (
    !Object.prototype.hasOwnProperty.call(catalog, item) ||
    confirmed !== catalog[item] ||
    s.gems < confirmed
  )
    throw Error("PRICE");
  if (!s.owned) s.owned = [];
  if (s.owned.indexOf(item) >= 0) throw Error("OWNED");
  s.owned.push(item);
  s.gems -= confirmed;
}
function testReceipt(s: Data, r: Data) {
  if (
    r.environment !== "local" ||
    r.owner !== s.animal.split("/")[0] ||
    [30, 90, 180].indexOf(r.amount) < 0 ||
    !r.id ||
    !/^local-[0-9]+$/.test(r.id)
  )
    throw Error("INVALID");
  if (!s.orders) s.orders = {};
  if (!s.purchased) s.purchased = 0;
  const old = s.orders[r.id];
  if (r.status === "verified" && !old) {
    s.orders[r.id] = { amount: r.amount, refunded: false };
    s.purchased += r.amount;
    s.gems += r.amount;
  } else if (r.status === "refund" && old && !old.refunded) {
    old.refunded = true;
    const take = Math.min(old.amount, s.gems, s.purchased);
    s.gems -= take;
    s.purchased -= take;
    s.support = take < old.amount;
  }
}
// What a grown-up allows in a calendar month, in Norwegian kroner by our own price list. Lowering it counts at once,
// raising it takes a day, so nobody raises it in the heat of the moment.
const purseSteps = [0, 200, 700, 1500, 5000];
const purseWait = 86400;
function purse(s: Data, now: number): Data {
  const p = (s.purse = s.purse || { limit: 700, month: "", spent: 0 }),
    month = new Date(now * 1000).toISOString().slice(0, 7);
  if (p.month !== month) {
    p.month = month;
    p.spent = 0;
  }
  if (p.next && p.next.at <= now) {
    p.limit = p.next.limit;
    delete p.next;
  }
  return p;
}
function setLimit(s: Data, limit: any, now: number): string {
  const p = purse(s, now);
  if (purseSteps.indexOf(limit) < 0) return "INVALID";
  delete p.next;
  if (limit > p.limit) p.next = { limit: limit, at: now + purseWait };
  else p.limit = limit;
  return "OK";
}
function packOf(sku: any): Data | undefined {
  return lifeData.packs.filter((q: Data) => q.sku === sku)[0];
}
// Asked before the phone's shop opens. What has been paid for is always delivered, whatever the limit says.
function mayBuy(s: Data, sku: any, now: number): string {
  const pack = packOf(sku),
    p = purse(s, now);
  if (!pack) return "INVALID";
  return p.spent + pack.nok > p.limit ? "LIMIT" : "OK";
}
// The part of a payment that is set aside for a real shelter, in øre: a share of what is left after tax and the
// shop's cut. The sums are estimates until the shop's own statement is here, and are kept for the owner only.
function shareOf(nok: number): number {
  const d = partnerData;
  return Math.round(
    ((nok * 100) / (1 + d.vat / 100)) *
      (1 - d.shop_cut / 100) *
      (d.percent / 100),
  );
}
const nobody = "00000000-0000-0000-0000-000000000000";
function shareRow(key: string, pack: Data, now: number, test: boolean, platform?: string): Data {
  return {
    collection: "share",
    key: key,
    userId: nobody,
    value: {
      at: now,
      sku: pack.sku,
      nok: pack.nok,
      ore: shareOf(pack.nok),
      percent: partnerData.percent,
      platform: platform || "unknown",
      status: test ? "test" : "awaiting_statement",
      estimated: true,
      ...(test ? { test: true } : {}),
    },
    version: "*",
    permissionRead: 0,
    permissionWrite: 0,
  };
}

// Store statements report the developer's actual proceeds after store commission and transaction taxes.
// This records an obligation only. It cannot send money or activate a public charity claim.
function settleProceeds(nk: any, req: Data): string {
  const line = req.line;
  if (!line || !/^[A-Za-z0-9_.:-]{1,100}$/.test(line.id) ||
      ["apple", "google"].indexOf(line.platform) < 0 ||
      !/^20[0-9]{2}-(0[1-9]|1[0-2])$/.test(line.period) ||
      !/^[A-Z]{3}$/.test(line.currency) ||
      typeof line.net_minor !== "number" || !isFinite(line.net_minor) ||
      Math.floor(line.net_minor) !== line.net_minor || Math.abs(line.net_minor) > 1e12)
    return "INVALID";
  const value = {
    platform: line.platform, statement: line.id, period: line.period,
    currency: line.currency, net_minor: line.net_minor,
    percent: partnerData.percent,
    contribution_minor: (line.net_minor < 0 ? -1 : 1) *
      Math.round(Math.abs(line.net_minor) * partnerData.percent / 100),
    status: "recorded_not_paid",
  };
  const at = {collection: "settlements", key: nk.sha256Hash(line.platform + ":" + line.id), userId: nobody};
  const old = nk.storageRead([at])[0];
  if (old) return JSON.stringify(old.value) === JSON.stringify(value) ? "USED" : "CONFLICT";
  try {
    nk.storageWrite([{collection: at.collection, key: at.key, userId: at.userId,
      value: value, version: "*", permissionRead: 0, permissionWrite: 0}]);
  } catch (e) { return "CONFLICT"; }
  return "OK";
}
// Apple and Google tell the server when money is given back. The diamonds that are left go back too, never below
// zero, and the shelter's share is crossed out.
function givenBack(nk: any, transactionId: string, now: number): string {
  for (const platform of ["apple", "google", "test"]) {
    const key = nk.sha256Hash(platform + ":" + transactionId),
      paid = nk.storageRead([
        { collection: "receipts", key: key, userId: nobody },
      ])[0];
    if (!paid) continue;
    const row = nk.storageRead([mainKey(paid.value.user)])[0],
      share = nk.storageRead([
        { collection: "share", key: key, userId: nobody },
      ])[0],
      more: Data[] = [];
    if (share && !share.value.back) {
      const v = JSON.parse(JSON.stringify(share.value));
      v.back = now;
      more.push({
        collection: "share",
        key: key,
        userId: nobody,
        value: v,
        version: share.version,
        permissionRead: 0,
        permissionWrite: 0,
      });
    }
    const s = row ? JSON.parse(JSON.stringify(row.value)) : null,
      order = s && s.orders ? s.orders[transactionId] : null;
    if (order && !order.refunded) {
      order.refunded = true;
      const take = Math.min(order.amount, s.gems);
      s.gems -= take;
      s.purchased = Math.max(0, (s.purchased || 0) - order.amount);
      const pack = packOf(paid.value.sku),
        p = purse(s, now);
      if (
        pack &&
        new Date(paid.value.at * 1000).toISOString().slice(0, 7) === p.month
      )
        p.spent = Math.max(0, p.spent - pack.nok);
      saveMain(nk, paid.value.user, s, row.version, more);
    } else if (more.length) nk.storageWrite(more);
    else return "BEFORE";
    return "OK";
  }
  return "UNKNOWN";
}
function shopNews(
  ctx: Data,
  logger: any,
  nk: any,
  purchase: Data,
  payload: string,
) {
  if (purchase && purchase.refundTime)
    givenBack(
      nk,
      String(purchase.transactionId),
      Math.floor(Date.now() / 1000),
    );
}
