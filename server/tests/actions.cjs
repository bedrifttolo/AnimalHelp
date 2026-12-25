// Everything a player can ask the server for, right or wrong. Shared by limits.cjs and odd.cjs.
// get() is the shelter as it is now, since the tests keep replacing it.
// Looks have many numbers. They come from a row of their own, so the other things happen in the same order as before.
let turn = 11;
const own = () => ((turn = (turn * 16807) % 2147483647) / 2147483647);
module.exports = (box, get, random) => {
  const { goodsData, lifeData, robeData, steps } = box,
    keys = Object.keys,
    pick = (list) => list[Math.floor(random() * list.length)],
    meals = keys(lifeData.meals),
    pet = () => pick(get().residents).caseNo,
    bed = () => Math.floor(random() * get().farm.beds.length),
    any = {
      fill: () => `fill:${pick(keys(get().bowls))}:${pick(meals)}`,
      waterall: () => "waterall",
      feed: () => `feed:${pet()}:${pick(meals)}`,
      feedall: () => `feedall:${pick(meals)}`,
      bath: () => `bath:${pet()}:${pick(["", "shampoo", ...meals])}`,
      comb: () => `comb:${pet()}`,
      clip: () => `clip:${pet()}:${pick(keys(lifeData.styles))}`,
      nails: () => `nails:${pet()}`,
      warm: () => `warm:${pet()}`,
      vax: () => `vax:${pet()}`,
      teeth: () => `teeth:${pet()}`,
      ears: () => `ears:${pet()}`,
      exam: () => `exam:${pet()}`,
      worm: () => `worm:${pet()}`,
      nip: () => `nip:${pet()}`,
      treat: () => {
        const ill = get().clinic && get().clinic.hurt;
        return `treat:${ill && random() < 0.8 ? ill.no : Math.floor(random() * 5)}`;
      },
      playdate: () => `playdate:${[pet(), pet(), pet()].slice(0, 2 + Math.floor(random() * 2)).join()}`,
      buygear: () => {
        const k = pick(keys(lifeData.clinic.gear));
        return `buygear:${k}:${lifeData.clinic.gear[k].price}`;
      },
      buycure: () => {
        const k = pick(keys(lifeData.clinic.stock)),
          n = 1 + Math.floor(random() * 11);
        return `buycure:${k}:${n}:${n * lifeData.clinic.stock[k].price}`;
      },
      romp: () => `romp:${pet()}:${pick(keys(lifeData.toys))}`,
      wear: () => {
        const k = pick(keys(lifeData.wear));
        return `wear:${pet()}:${lifeData.wear[k].slot}:${random() < 0.3 ? "" : k}`;
      },
      name: () => `name:${pet()}:${pick(["Bo", "Pia", "Lun"])}`,
      tuck: () => `tuck:${pet()}`,
      wake: () => `wake:${pet()}`,
      care: () => `care:${pet()}`,
      keep: () => `keep:${pet()}`,
      den: () => `den:${pet()}:${Math.floor(random() * 12) - 1}`,
      sow: () => `sow:${pick(keys(goodsData.goods).filter((k) => goodsData.goods[k].kind === "crop"))}:${bed()}`,
      sprinkle: () => `sprinkle:x:${bed()}`,
      reap: () => `reap:x:${bed()}`,
      make: () => `make:${pick(keys(goodsData.goods))}`,
      take: () => `take:${pick(keys(get().farm.posts))}`,
      sell: () => `sell:${pick(keys(get().farm.store))}:1`,
      grocer: () => {
        const k = pick(keys(goodsData.goods).filter((g) => goodsData.goods[g].kind === "bought"));
        return `grocer:${k}:1:${goodsData.goods[k].cost}`;
      },
      parcel: () => `parcel:${Math.floor(random() * get().farm.tickets.length)}`,
      pass: () => `pass:${Math.floor(random() * get().farm.tickets.length)}`,
      guest: () => `guest:${get().farm.guests.length ? pick(get().farm.guests).no : 0}`,
      sorry: () => `sorry:${get().farm.guests.length ? pick(get().farm.guests).no : 0}`,
      crate: () => `crate:${Math.floor(random() * 9)}`,
      sail: () => "sail:",
      goal: () => `goal:${get().farm.goal.i}`,
      badge: () => `badge:${Math.floor(random() * goodsData.badges.length)}`,
      today: () => `today:${Math.floor(random() * 4)}`,
      quick: () => `quick:${Math.floor(random() * 3)}${random() < 0.3 ? ":swap" : ""}`,
      dig: () => "dig:",
      daily: () => pick(["daily", "weekly"]),
      offer: () => `offer:${get().offers && get().offers.length ? pick(get().offers).hour : 0}`,
      swap: () => `swap:${get().offers && get().offers.length ? pick(get().offers).hour : 0}`,
      read: () => `read:${Math.floor(random() * get().album.length)}`,
      event: () => `event:${get().event ? get().event.no : 0}:${Math.floor(random() * 3)}`,
      greet: () => "greet",
      calmly: () => "calmly:",
      pair: () => `pair:${pet()}:${pick(["m0", "m1", "m2", "m3", String(pet())])}`,
      hello: () => `hello:${get().nests.length ? pick(get().nests).no : 0}`,
      wean: () => `wean:${get().nests.length ? pick(get().nests).no : 0}`,
      shift: () => `shift:${Math.floor(random() * 6)}:0`,
      welcome: () => "welcome",
      next: () => "next",
      story: () => pick(steps[get().step]),
      harbor: () => "harbor",
      tend: () => "tend",
      open: () => `open:${pet()}`,
      back: () => "back",
      adopt: () => `adopt:${get().family ? get().family.no : 0}:0`,
      later: () => `later:${get().family ? get().family.no : 0}`,
      mine: () => `mine:${pet()}`,
      thanks: () => "thanks:",
      share: () => `share:${pick(meals)}`,
      heartgift: () => "heartgift:",
      haggle: () => `haggle:${get().family ? get().family.no : 0}:${Math.floor(random() * 2)}`,
      me: () => "me:" + keys(robeData.start).map((k) => (typeof robeData.start[k] === "number" && own() < 0.3 ? Math.floor(own() * robeData.most[k]) : robeData.start[k])).join("."),
      style: () => {
        const y = goodsData.style;
        return `style:${pick(["w_orders", "w_barn", "h0"])}:${Math.floor(random() * 3)}:0:0`;
      },
      nation: () => `nation:${random() < 0.5 ? "" : "flag_no"}`,
      toggle: () => "toggle",
      collar: () => `collar:${Math.floor(random() * 6)}`,
      build: () => `build:${1 + Math.floor(random() * 50)}`,
      cancel: () => `cancel:${get().jobs.length ? pick(get().jobs).id : 0}`,
    };
  return any;
};
