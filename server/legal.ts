const legalVersion = "2026-12-23-2";
function legalAccepted(ctx: Data, nk: any): boolean {
  if ((ctx.env || {}).MODE !== "sandbox") return true;
  if (!ctx.userId) return false;
  const row = nk.storageRead([{collection: "legal", key: "accepted", userId: ctx.userId}])[0];
  return !!row && row.value.terms === legalVersion && row.value.privacy === legalVersion;
}
function acceptLegal(ctx: Data, logger: any, nk: any, body: string): string {
  const req = JSON.parse(body);
  if (!ctx.userId || req.protocol !== 1 || req.terms !== legalVersion || req.privacy !== legalVersion)
    return '{"code":"INVALID"}';
  const old = nk.storageRead([{collection: "legal", key: "accepted", userId: ctx.userId}])[0];
  if (old && old.value.terms === legalVersion && old.value.privacy === legalVersion)
    return '{"code":"OK"}';
  nk.storageWrite([{collection: "legal", key: "accepted", userId: ctx.userId,
    value: {terms: legalVersion, privacy: legalVersion, at: Math.floor(Date.now()/1000)},
    permissionRead: 0, permissionWrite: 0}]);
  return '{"code":"OK"}';
}
