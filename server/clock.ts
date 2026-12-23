function age(birth: number, at: number, cat: boolean, senior = 96) {
  const from = new Date(birth * 1000),
    to = new Date(at * 1000);
  let months =
    12 * (to.getUTCFullYear() - from.getUTCFullYear()) +
    to.getUTCMonth() -
    from.getUTCMonth();
  const last = new Date(
    Date.UTC(to.getUTCFullYear(), to.getUTCMonth() + 1, 0),
  ).getUTCDate();
  if (to.getUTCDate() < Math.min(last, from.getUTCDate())) months--;
  months = Math.max(0, months);
  return {
    months: months,
    weeks: Math.max(0, Math.floor((at - birth) / 604800)),
    stage:
      months < 12
        ? 0
        : months < (cat ? 84 : 36)
          ? 1
          : months < (cat ? 132 : senior)
            ? 2
            : 3,
  };
}
function attributes(s: Data, now: number) {
  const index = s.caseNo % 10;
  const months = [7, 139, 3, 32, 72, 10, 44, 24, 146, 172][index];
  if (!s.birth) {
    const date = new Date(now * 1000);
    date.setUTCDate(Math.min(28, date.getUTCDate()));
    date.setUTCMonth(date.getUTCMonth() - months);
    s.birth = Math.floor(date.getTime() / 1000);
    s.since = now;
    s.traits = [68, 72, 63, 55, 46].map(
      (x, i) => (x + (i + 1) * s.caseNo * 13) % 101,
    );
  }
  // Animals from before the faster clock start growing from today.
  if (!s.since) s.since = now;
  const at = lifeClock(s, now);
  s.age = age(s.birth, at, [1, 2, 5, 7, 9].indexOf(index) >= 0);
  // The kitten that came with its mother.
  if (index === 7)
    s.age.kid = Math.min(s.age.months, 3 + Math.floor((now - s.since) / 86400));
}
function quest(s: Data, now: number, event: string) {
  const day = Math.floor(now / 86400),
    week = Math.floor((day + 3) / 7);
  if (!s.tasks || s.tasks.week !== week)
    s.tasks = { week: week, days: 0, bonus: false };
  const t = s.tasks;
  if (t.day !== day) {
    t.day = day;
    t.events = [];
    t.claimed = false;
  }
  if (event === "daily") {
    if (t.claimed || t.events.length < 3) throw Error("TASK");
    t.claimed = true;
    t.days++;
    credit(s, "daily:" + day, 45 + 9 * (level(s.xp) - 1), now);
    // Every day something to build with. Diamonds are for the whole week.
    if (s.farm)
      stock(
        s,
        ["plank", "nail", "paint"][Math.floor(dice(s, "chest", day) * 3)],
        1,
        true,
      );
    award(s, 25);
  } else if (event === "weekly") {
    if (t.bonus || t.days < 5) throw Error("TASK");
    t.bonus = true;
    credit(s, "weekly:" + week, 200 + 40 * (level(s.xp) - 1), now);
    s.gems += 3;
    award(s, 150);
  } else if (t.events.indexOf(event) < 0) t.events.push(event);
}
