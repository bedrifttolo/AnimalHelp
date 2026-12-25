// A permanent home here. These are the very same cases, still living in the yard,
// with their own beds outside the rescue quota. Pairs move together and use two beds.
function petBeds(s: Data) {
  const lvl = level(s.xp);
  let used = 0;
  for (const c of s.residents || [])
    if (c.mine) used += heads(c.caseNo);
  return {
    used,
    total: 3 + Number(lvl >= 10) + Number(lvl >= 25) + Number(lvl >= 50),
  };
}

function withdrawVisit(s: Data, no: number, now: number) {
  // A group offer was made for this exact group. Don't silently change its price or members.
  if (s.family && s.family.picks.indexOf(no) >= 0) {
    delete s.family;
    s.familyAt = now + HOUR;
  }
}

function adoptHere(s: Data, no: number, now: number) {
  const story = s.step === 12 && s.caseNo === no;
  if (!story && s.step !== 15) throw Error("ACTION");
  const c = story ? s : resident(s, String(no));
  if (
    c.mine || c.partner || c.step < 9 || c.step > 13 ||
    !c.owner || !c.vet || c.emergency || kindOf(no, 0) !== "home"
  ) throw Error("ACTION");
  const beds = petBeds(s);
  if (beds.used + heads(no) > beds.total) throw Error("PETFULL");
  if (story ? !eligible(s, family(0)) : !groomed(c)) throw Error("CARE");

  const pet: Data = {};
  for (const k of caseFields) if (c[k] !== undefined) pet[k] = c[k];
  if (!pet.life) {
    // The introduction predates the daily care record.
    pet.life = newLife(s, no, now);
    pet.life.name = "";
    pet.life.food = pet.life.water = pet.life.coat = 95;
    pet.life.shots = 1;
    pet.life.vaxAt = now + 3 * 86400;
  }
  pet.mine = now;
  pet.step = 15;
  pet.kept = true;
  pet.offered = false;
  delete pet.suitors;
  delete pet.home;
  withdrawVisit(s, no, now);
  if (!s.residents) s.residents = [];
  if (story) {
    s.residents.push(pet);
    delete s.suitors;
    s.step = 14;
    s.seq = upcoming(s);
    // Same first level even if the player never takes a family's contribution.
    if (!c.again) award(s, 55);
  } else s.residents[s.residents.indexOf(c)] = pet;
  s.album.push({
    kind: "mine", index: no, animal: pet.animal, name: pet.life.name,
    species: feline(no) ? "cat" : "dog", clues: pet.clues, care: pet.care || "bed",
    at: now, send: now, later: now + 7 * 86400, read: true, money: 0, paid: pet.paid || 0,
  });
  transfer(s);
  hearts(s, 6, "mine", now, no);
}
