// The good heart: what the player does for the animals when money pulls the other way. It has levels of its own beside
// experience. Money makes a shelter rich at once; a good heart is slow, and pays back over weeks. Families who got the friend
// that suits them keep sending a little, more of them the bigger the heart, and good homes hear about the shelter.
const heartTop = 30,
  thanksDays = 28,
  // What a happy family sends a day, as a share of what a home normally brings in. Four weeks make it a quarter more than one gift.
  thanksShare = 0.045,
  // The jar by the door holds three days. Whoever looks in now and then loses nothing.
  jarDays = 3;
// Hearts needed for a level: a handful at first, about thirteen thousand for the last one.
function heartAt(l: number): number {
  const k = l - 1;
  return 6 * k * k + Math.floor((k * k * k) / 3);
}
function heartLevel(n: number): number {
  let l = 1;
  while (l < heartTop && heartAt(l + 1) <= n) l++;
  return l;
}
// How many families can be sending something at the same time.
function thankers(l: number): number {
  return Math.min(16, 4 + l);
}
// What choosing this home says about the player. all: every home that could be chosen just now, o among them.
// The match itself counts most. Turning down more money for a clearly better home counts extra, and so does the opposite.
function heartsFor(o: Data, all: Data[], heads_ = 1): number {
  const f = o.fit;
  let n = f >= 90 ? 12 : f >= 80 ? 9 : f >= 70 ? 6 : f >= 58 ? 3 : -(3 + Math.round((58 - f) / 4));
  for (const other of all || []) {
    if (other === o) continue;
    const more = other.rate / Math.max(0.1, o.rate);
    if (f - other.fit >= 8 && more >= 1.1 && f >= 58)
      // The better home, although the other one paid more.
      n += Math.min(8, 2 + Math.round((more - 1) * 5));
    else if (other.fit - f >= 14 && more < 1) n -= Math.min(6, 2 + Math.round((1 / more - 1) * 4));
  }
  // Two or three friends at once count for more, but not for all of them.
  return n > 0 ? Math.round(n * (1 + (heads_ - 1) * 0.5)) : n;
}
function newHeart(now: number): Data {
  // paid: the last level whose gift has been opened.
  return { n: 0, top: 1, paid: 1, jar: 0, at: now, from: [], sum: 0, good: 0, homes: 0, news: [] };
}
// Older shelters have been good for a long time already. Their homes count, but there has to be something left to do.
function firstHeart(s: Data, now: number): Data {
  const h = newHeart(now);
  for (const page of s.album || []) {
    if (page.kind === "memory" || page.kind === "mine") continue;
    h.homes++;
    if (page.match === undefined) h.n += 4;
    else {
      h.n = Math.max(0, h.n + heartsFor({ fit: page.match, rate: 1 }, []));
      if (page.match >= 75) h.good++;
    }
  }
  h.n = Math.min(h.n, heartAt(8));
  h.top = heartLevel(h.n);
  for (const page of (s.album || []).slice(-12)) {
    if (page.match >= 75 && page.fam && page.at + thanksDays * DAY > now && h.from.length < 5)
      h.from.push(thanksFrom(page.index, page.fam, page.match, Math.min(page.money || 0, 900) || 180, page.at));
  }
  return h;
}
function thanksFrom(no: number, p: Data, fit_: number, base: number, at: number): Data {
  return {
    n: no,
    p: p,
    c: Math.max(3, Math.round(base * thanksShare * Math.max(0.6, Math.min(1.25, (fit_ - 55) / 32)))),
    at: at,
    end: at + thanksDays * DAY,
  };
}
// Hearts won or lost. why is one word the client has a sentence for.
function hearts(s: Data, n: number, why: string, now: number, no = -1) {
  const h = s.heart;
  if (!h || !n) return;
  h.n = Math.max(0, h.n + n);
  h.news = [[why, n, now, no]].concat(h.news).slice(0, 12);
  // The highest ever reached. Falling back and climbing again gives no new gifts.
  h.top = Math.max(h.top, heartLevel(h.n));
}
// Something for the yard on the way, all of it things that belong to a kind place.
const heartGifts: Data = { 3: "heartbed", 6: "lovebench", 10: "hearttree", 15: "heartgarden", 20: "goldroses", 25: "catstatue", 30: "pawfountain" };
// Friends have moved. o is the home, all were the choices, base what these friends normally bring in.
function homeHeart(s: Data, o: Data, all: Data[], friends: Data[], base: number, now: number) {
  const h = s.heart;
  if (!h) return;
  const no = friends[0].caseNo;
  hearts(s, heartsFor(o, all, friends.length), o.fit < 58 ? "poor" : o.fit >= 80 ? "right" : "fair", now, no);
  h.homes += friends.length;
  // Six stamps in the passport: a new family gets a friend in the best of health.
  for (const c of friends) if (healthy(s, c, now)) hearts(s, 2, "passport", now, c.caseNo);
  if (o.fit < 75) return;
  h.good += friends.length;
  for (const c of friends) {
    // A second chance, and somebody old who still found a sofa.
    if (c.again) hearts(s, 6, "again", now, c.caseNo);
    if (c.age && c.age.stage === 3) hearts(s, 4, "old", now, c.caseNo);
  }
  h.from.push(thanksFrom(no, o.p, o.fit, base, now));
  const most = thankers(heartLevel(h.n));
  if (h.from.length > most) {
    // No room for one more. The one with least left to give has done its part.
    h.from.sort((a: Data, b: Data) => a.c * (a.end - now) - b.c * (b.end - now));
    h.from = h.from.slice(h.from.length - most);
    h.from.sort((a: Data, b: Data) => a.at - b.at);
  }
}
// What this home would send a day, for the card. Only homes that suit the friend do.
function laterFrom(o: Data, base: number): number {
  return o.fit < 75 ? 0 : thanksFrom(0, null as any, o.fit, base, 0).c;
}
// On every request: what has come in since last time, and the numbers the client shows.
function heartState(s: Data, now: number) {
  if (!s.farm) return;
  if (!s.heart) s.heart = firstHeart(s, now);
  const h = s.heart;
  let day = 0,
    sent = 0;
  for (const g of h.from) {
    const span = Math.min(now, g.end) - Math.max(h.at, g.at);
    if (span > 0) {
      h.jar += (g.c * span) / DAY;
      sent += g.c;
    }
    if (g.end > now) day += g.c;
  }
  h.at = Math.max(h.at, now);
  h.from = h.from.filter((g: Data) => g.end > now);
  // Three days from everybody who sent something. What came in before some of them stopped stays.
  h.room = Math.max(h.room || 0, Math.max(day, sent) * jarDays);
  if (h.jar > h.room) h.jar = h.room;
  h.day = day;
  h.level = heartLevel(h.n);
  h.low = heartAt(h.level);
  h.next = h.level < heartTop ? heartAt(h.level + 1) : 0;
  h.most = thankers(h.level);
  // The next gift: is it waiting, how many coins, and which thing.
  const g = Math.min(heartTop, h.paid + 1);
  h.gift = h.paid < heartTop ? [g, giftCoins(s, g), heartGifts[g] || ""] : [];
  h.meal = h.fed === Math.floor(now / DAY) ? 0 : mealSize(s);
}
function giftCoins(s: Data, i: number): number {
  return 40 * i + 8 * level(s.xp);
}
// A meal for strays and neighbours who have little: some food from the storehouse, once a day. Nothing diamonds can buy.
function mealSize(s: Data): number {
  return Math.min(12, 3 + Math.floor(level(s.xp) / 10));
}
function heartAction(s: Data, a: string, now: number): boolean {
  const p = a.split(":"),
    h = s.heart;
  if (!h) return false;
  if (p[0] === "thanks") {
    const coins = Math.floor(h.jar);
    if (coins < 1) throw Error("EMPTY");
    credit(s, "thanks:" + s.revision, coins, now);
    h.jar -= coins;
    h.room = 0;
    h.sum += coins;
    count(s, "thanks");
    return true;
  }
  if (p[0] === "share") {
    // share:<food>
    const meal = Object.prototype.hasOwnProperty.call(lifeData.meals, p[1]) ? lifeData.meals[p[1]] : null,
      day = Math.floor(now / DAY);
    if (!meal || meal.kind !== "food") throw Error("ITEM");
    if (h.fed === day) throw Error("OWNED");
    stock(s, p[1], -mealSize(s));
    h.fed = day;
    hearts(s, 2, "meal", now);
    count(s, "share");
    return true;
  }
  if (p[0] === "heartgift") {
    // One level at a time, opened by hand.
    if (h.paid >= h.top) throw Error("EMPTY");
    const i = ++h.paid;
    credit(s, "heart:" + i, giftCoins(s, i), now);
    if (i % 5 === 0) s.gems++;
    const thing = heartGifts[i];
    if (thing) s.items[thing] = (s.items[thing] || 0) + 1;
    return true;
  }
  return false;
}
// The bigger the heart, the more people are willing to give: a little for every level.
function goodName(s: Data): number {
  return s.heart ? 1 + 0.005 * (heartLevel(s.heart.n) - 1) : 1;
}
