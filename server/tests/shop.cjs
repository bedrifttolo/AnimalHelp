// Diamonds for money with a stand-in for Nakama and the shops: every payment is delivered exactly once,
// also when saving fails, the answer is lost or somebody else sends the same receipt.
const assert = require("node:assert");
const { createHash } = require("node:crypto");
const fs = require("node:fs"),
  vm = require("node:vm");
const box = { Date, Math, JSON, console };
vm.createContext(box);
vm.runInContext(
  fs.readFileSync("server/runtime/main.js", "utf8") +
    "\nthis.buyGems=buyGems;this.packs=lifeData.packs",
  box,
);
const [small, big] = box.packs;
// Storage like Nakama's: a write has the version it read, "*" means only if new, and all or nothing.
const store = new Map();
let broken = false,
  checked = {};
const at = (k) => [k.collection, k.key, k.userId].join("/");
const nk = {
  sha256Hash: (x) => createHash("sha256").update(x).digest("hex"),
  storageRead: (keys) => keys.map((k) => store.get(at(k))).filter(Boolean),
  storageWrite(rows) {
    if (broken) throw Error("database is away");
    for (const r of rows) {
      const old = store.get(at(r));
      assert(r.key.length <= 128, "key fits");
      if (r.version === "*" ? old : (old && old.version) !== r.version)
        throw Error("version");
    }
    for (const r of rows)
      store.set(at(r), {
        value: JSON.parse(JSON.stringify(r.value)),
        version: String(Math.random()),
      });
  },
  // Remembers every check at once, just as the real one does.
  purchaseValidateApple(user, receipt) {
    if (receipt === "forged") throw Error("not from the shop");
    return {
      validatedPurchases: JSON.parse(receipt).map(([productId, id]) => {
        const seenBefore = !!checked[id];
        checked[id] = true;
        return { productId, transactionId: id, seenBefore };
      }),
    };
  },
};
nk.purchaseValidateGoogle = nk.purchaseValidateApple;
const env = {
  APPLE_IAP_SECRET: "x",
  GOOGLE_IAP_EMAIL: "x",
  GOOGLE_IAP_KEY: "x",
};
const main = (userId) => ({ collection: "shelter", key: "main", userId });
for (const u of ["liv", "ben"])
  store.set(at(main(u)), { value: { gems: 5, revision: 1 }, version: "1" });
const gems = (u) => store.get(at(main(u))).value.gems;
function buy(u, platform, receipt, e = env) {
  const row = store.get(at(main(u))),
    s = JSON.parse(JSON.stringify(row.value));
  return box.buyGems(
    { userId: u, env: e },
    { warn() {} },
    nk,
    s,
    row,
    { platform, receipt, sku: small.sku, command_id: "c" },
    (code, more) => ({ ...more, code }),
  );
}
const paid = (...list) => JSON.stringify(list);

// Paid, checked, and then the database is away. The next try delivers, the one after does not.
broken = true;
assert.equal(buy("liv", "apple", paid([small.sku, "a1"])).code, "CONFLICT");
assert.equal(gems("liv"), 5);
broken = false;
assert.equal(buy("liv", "apple", paid([small.sku, "a1"])).code, "OK");
assert.equal(gems("liv"), 5 + small.gems);
assert.equal(buy("liv", "apple", paid([small.sku, "a1"])).code, "USED");
// The same receipt from another account.
assert.equal(buy("ben", "apple", paid([small.sku, "a1"])).code, "RECEIPT");
assert.equal(gems("ben"), 5);
// An Apple receipt lists several payments. Only the new one counts, and one listed twice counts once.
const several = paid([small.sku, "a1"], [big.sku, "a2"], [big.sku, "a2"]);
assert.equal(buy("liv", "apple", several).gems, big.gems);
assert.equal(gems("liv"), 5 + small.gems + big.gems);
// Google's names for payments are longer than a storage key may be.
const long = "g".repeat(400);
assert.equal(buy("ben", "google", paid([big.sku, long])).gems, big.gems);
assert.equal(buy("ben", "google", paid([big.sku, long])).code, "USED");
// Forged, unknown, empty, without keys, and the test shop on a public server.
const before = [gems("liv"), gems("ben")];
assert.equal(buy("ben", "apple", "forged").code, "RECEIPT");
assert.equal(
  buy("ben", "apple", paid(["other.app.gold", "z"])).code,
  "RECEIPT",
);
assert.equal(buy("ben", "apple", paid()).code, "RECEIPT");
assert.equal(buy("ben", "apple", paid([big.sku, "n"]), {}).code, "SETUP");
assert.equal(buy("ben", "test", "").code, "SETUP");
assert.equal(buy("ben", "test", "", { MODE: "public" }).code, "SETUP");
assert.deepEqual([gems("liv"), gems("ben")], before);
console.log(
  "PASS shop • paid once, delivered once, after a failed save, twice, by others, forged, unknown, without keys",
);
