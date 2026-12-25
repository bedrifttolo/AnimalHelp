const legalVersion = "2026-12-25",
  // The notice from before the leaderboards. Apps from then still work, but nobody who has only read this one is put on a list.
  legalBefore = "2026-12-23-2";
function legalRead(ctx: Data, nk: any): string {
  const row = nk.storageRead([{collection: "legal", key: "accepted", userId: ctx.userId}])[0];
  return row && row.value.terms === row.value.privacy ? row.value.terms : "";
}
function legalAccepted(ctx: Data, nk: any): boolean {
  if ((ctx.env || {}).MODE !== "sandbox") return true;
  if (!ctx.userId) return false;
  return [legalVersion, legalBefore].indexOf(legalRead(ctx, nk)) >= 0;
}
// Has read about the leaderboards and visits.
function legalNewest(ctx: Data, nk: any): boolean {
  return (ctx.env || {}).MODE !== "sandbox" || legalRead(ctx, nk) === legalVersion;
}
function acceptLegal(ctx: Data, logger: any, nk: any, body: string): string {
  const req = JSON.parse(body);
  if (!ctx.userId || req.protocol !== 1 || req.terms !== req.privacy || [legalVersion, legalBefore].indexOf(req.terms) < 0)
    return '{"code":"INVALID"}';
  const old = legalRead(ctx, nk);
  // An older app on another device never takes a newer yes away.
  if (old === legalVersion || old === req.terms) return '{"code":"OK"}';
  nk.storageWrite([{collection: "legal", key: "accepted", userId: ctx.userId,
    value: {terms: req.terms, privacy: req.privacy, at: Math.floor(Date.now()/1000)},
    permissionRead: 0, permissionWrite: 0}]);
  return '{"code":"OK"}';
}
