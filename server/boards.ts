// Lists everybody can see: how far, how kind, how much earned, how many homes. Only the server writes them, from the saved
// shelter, so a tampered app cannot put a number there. Everybody has a place, but a name is only shown after a yes.
const boardIds = ["level", "heart", "money", "homes"],
  boardTop = 25,
  boardWait = 120;
function boardScores(s: Data): Data {
  return {
    level: s.xp || 0,
    heart: s.heart ? s.heart.n : 0,
    money: Math.floor(s.gained || 0),
    homes: s.heart ? s.heart.homes : 0,
  };
}
// What others may see beside the number. Nothing at all unless the player has said yes. The same yes opens the gate for visits.
function boardFace(s: Data): Data {
  return s.shown === 1 && s.user ? { n: s.user, f: s.nation || "", me: s.me || {}, l: level(s.xp) } : { l: level(s.xp) };
}
// now_: at once, otherwise at most every other minute. Never written when nothing has changed, or before the player has
// read the notice that tells about the lists.
function boardNote(ctx: Data, nk: any, logger: any, id: string, s: Data, now_: boolean) {
  if (s.unlisted || !s.farm || !s.heart || (s.step !== 15 && !s.caseNo)) return;
  const brake = "board:" + id,
    last = "boardlast:" + id;
  if (!now_ && nk.localcacheGet(brake)) return;
  nk.localcachePut(brake, 1, boardWait);
  const score = boardScores(s),
    face = boardFace(s),
    line = JSON.stringify([score, face]),
    old = nk.localcacheGet(last);
  if (old === line) return;
  // The open house is made by whoever makes the game, and does not compete.
  if (hostOf(nk) === id || !legalNewest(ctx, nk)) return;
  try {
    // The server leaves a row alone when the number is the same, also if the name beside it has changed. A player who
    // takes the name back must not wait for the next coin, so then the row is taken out first.
    const same = old && JSON.stringify(JSON.parse(old)[1]) === JSON.stringify(face);
    for (const k of boardIds) {
      if (!same) nk.leaderboardRecordDelete(k, id);
      nk.leaderboardRecordWrite(k, id, "", score[k], 0, face, "set");
    }
    nk.localcachePut(last, line, 86400);
  } catch (e) {
    // A list that is late must never stop a game.
    logger.warn("board: " + String(e).slice(0, 160));
  }
}
function boardGone(nk: any, id: string) {
  for (const k of boardIds) nk.leaderboardRecordDelete(k, id);
  nk.localcacheDelete("boardlast:" + id);
  nk.localcacheDelete("board:" + id);
}
// board: the list, and the player's own place. who: "" everybody, "friends" only friends.
function boardList(nk: any, req: Data, me: string, s: Data): Data | null {
  if (boardIds.indexOf(req.which) < 0) return null;
  const x = graph(s),
    friends = req.who === "friends",
    ids = friends ? x.friends.concat([me]) : [me],
    got = nk.leaderboardRecordsList(req.which, ids, friends ? 1 : boardTop, "", 0),
    own = (got.ownerRecords || []).slice(),
    list: Data[] = friends ? own.sort((a: Data, b: Data) => a.rank - b.rank).slice(0, boardTop) : got.records || [],
    row = (r: Data, place: number): Data => {
      const m = r.metadata || {},
        id = r.ownerId,
        // Friends know each other already, and the game has their names. Whoever is blocked has no name here.
        friend = x.friends.indexOf(id) >= 0,
        named = m.n && x.blocked.indexOf(id) < 0;
      return {
        place: place,
        n: Number(r.score),
        level: m.l || 1,
        you: id === me,
        ...(id !== me && (named || friend) ? { id: id, friend: friend } : {}),
        ...(id !== me && named ? { name: m.n, nation: m.f || "", me: wornFor(req, m.me || {}) } : {}),
      };
    },
    mine = own.filter((r: Data) => r.ownerId === me)[0];
  return {
    which: req.which,
    who: friends ? "friends" : "",
    list: list.map((r, i) => row(r, friends ? i + 1 : Number(r.rank))),
    mine: mine ? row(mine, friends ? list.indexOf(mine) + 1 : Number(mine.rank)) : null,
    shown: s.shown === undefined ? -1 : s.shown,
  };
}
function openBoards(nk: any) {
  for (const k of boardIds) nk.leaderboardCreate(k, true, "descending", "set", null, {}, true);
}
