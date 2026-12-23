// Films for diamonds: three give two, four hours of rest, three rounds in any 24 hours, one ticket once, and only
// test servers believe the phone.
const assert = require("node:assert"),
  fs = require("node:fs"),
  vm = require("node:vm");
let now = 1800000000;
class Clock extends Date {
  static now() {
    return now * 1000;
  }
}
const box = { Date: Clock, Math, JSON, console };
vm.createContext(box);
vm.runInContext(fs.readFileSync("server/runtime/main.js", "utf8") + "\nthis.online=online;this.office=office;this.level=level", box);
const me = "11111111-2222-4333-8444-555555555555";
let xp = 0;
while (box.level(xp) < 3) xp += 5;
let save, count = 0, broken = 0;
const fresh = (points) => (save = { value: { xp: points, gems: 10, revision: 1 }, version: "1" });
const nk = {
  uuidv4: () => "ticket-" + ++count,
  storageRead: (keys) => (keys[0].userId === me ? [save] : []),
  storageWrite(rows) {
    if (broken-- > 0) throw Error("version");
    assert.equal(rows[0].version, save.version);
    save = { value: JSON.parse(JSON.stringify(rows[0].value)), version: String(+save.version + 1) };
  },
};
const ask = (action, more, mode = "local") =>
  JSON.parse(box.online({ userId: me, env: { MODE: mode } }, console, nk, JSON.stringify({ protocol: 1, action, ...more })));
const google = (ticket, user = me) =>
  JSON.parse(box.office({ env: {} }, console, nk, JSON.stringify({ action: "ad", user, ticket }))).code;
const film = () => {
  const t = ask("ad_start");
  return t.code === "OK" ? ask("ad_seen", { ticket: t.ticket }) : t;
};
fresh(0);
assert.equal(film().code, "LEVEL");
fresh(xp);
assert.deepEqual([film().gems, film().gems, film().gems], [0, 0, 2]);
assert.equal(save.value.gems, 12);
assert.equal(film().code, "REST");
now += 4 * 3600 - 1;
assert.equal(film().code, "REST", "one second early");
now += 1;
film(), film(), film();
now += 4 * 3600;
film(), film(), film();
assert.equal(save.value.gems, 16);
now += 4 * 3600;
assert.equal(film().code, "REST", "three rounds are enough for one day");
assert.equal(ask("ads").ads.left, 0);
now = ask("ads").ads.next;
assert.equal(film().code, "OK", "24 hours after the first round");
// Thirty days of trying every minute can never give more than six a day.
fresh(xp);
const from = now;
while (now < from + 30 * 86400) {
  film();
  now += 60;
}
assert(save.value.gems - 10 <= 180, "at most six a day: " + save.value.gems);
assert(save.value.gems - 10 >= 160, "and close to it for the most eager: " + save.value.gems);
// A ticket works once, an unknown or old one never, and a stack of them gives no second round.
fresh(xp);
const t = ask("ad_start").ticket;
assert.equal(ask("ad_seen", { ticket: t }).code, "OK");
assert.equal(ask("ad_seen", { ticket: t }).code, "USED");
assert.equal(ask("ad_seen", { ticket: "made-up" }).code, "USED");
const old = ask("ad_start").ticket;
now += 3601;
assert.equal(ask("ad_seen", { ticket: old }).code, "USED");
const many = [1, 2, 3, 4, 5, 6].map(() => ask("ad_start").ticket);
assert.equal(many.filter((x) => ask("ad_seen", { ticket: x }).code === "OK").length, 2);
assert.equal(save.value.gems, 12);
// The real thing: the phone is not believed, Google is, also when the player saved at the same moment.
now += 86400;
const real = ask("ad_start").ticket;
assert.equal(ask("ad_seen", { ticket: real }, "live").code, "INVALID");
broken = 2;
assert.equal(google(real), "OK");
assert.equal(save.value.ads.n, 1);
assert.equal(google(real), "USED", "Google may say it twice");
assert.equal(google(real, "00000000-1111-4222-8333-444444444444"), "NOBODY");
assert.equal(google(real, "x"), "INVALID");
assert.equal(JSON.parse(box.office({ userId: me, env: {} }, console, nk, JSON.stringify({ action: "ad", user: me, ticket: real }))).code, "PRIVATE", "players cannot use the owner's channel");
console.log("PASS ads: three films two diamonds, four hours of rest, six a day at most, one ticket once, phones not believed");
