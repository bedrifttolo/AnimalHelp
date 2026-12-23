// One local harbor, reset at Monday 00:00 UTC. Scores are anonymous.
const correctChoice = [0, 1, 1, 0, 1, 0, 0, 1, 0, 1];
function volunteer(ctx: Data, logger: any, nk: any, body: string) {
  if (!legalAccepted(ctx, nk)) return '{"code":"TERMS"}';
  const req = JSON.parse(body),
    id = ctx.userId;
  if (!id || req.protocol !== 1) return '{"code":"AUTH"}';
  const now = Math.floor(Date.now() / 1000),
    week = Math.floor((Math.floor(now / 86400) + 3) / 7);
  const board = {
    collection: "club",
    key: "harbor-" + week,
    userId: "00000000-0000-0000-0000-000000000000",
  };
  const row = nk.storageRead([board])[0];
  const data: Data = row
    ? JSON.parse(JSON.stringify(row.value))
    : { revision: 0, players: {}, goal: 500, total: 0 };
  const members: Data = data.players;
  let player = members[id];
  const active = () => Object.keys(members).filter((k) => members[k].joined);
  function view(code: string) {
    const list = active();
    const score = player ? player.score : 0;
    return JSON.stringify({
      code,
      revision: data.revision,
      week,
      joined: !!player && player.joined,
      total: data.total,
      goal: data.goal,
      count: list.length,
      score,
      turn: player ? player.turn : 0,
      rank:
        player && player.joined
          ? 1 + list.filter((k) => members[k].score > score).length
          : 0,
    });
  }
  if (req.action === "show") return view("OK");
  if (
    !req.command_id ||
    typeof req.command_id !== "string" ||
    req.week !== week
  )
    return view("INVALID");
  if (player && req.command_id === player.last) return view("REPLAY");
  if (req.expected_revision !== data.revision) return view("CONFLICT");
  if (req.action === "join") {
    if (active().length >= 20) return view("FULL");
    if (!player) player = members[id] = { score: 0, turn: 0 };
    player.joined = true;
    if (!data.total) data.goal = 500 * active().length;
  } else if (!player || !player.joined) return view("PRIVATE");
  else if (req.action === "leave") player.joined = false;
  else if (req.action === "answer") {
    if (
      player.turn >= 10 ||
      player.turn !== req.turn ||
      [0, 1].indexOf(req.choice) < 0
    )
      return view("INVALID");
    if (correctChoice[player.turn] === req.choice) {
      player.score += 100;
      data.total += 100;
    }
    player.turn++;
  } else return view("INVALID");
  player.last = req.command_id;
  data.revision++;
  try {
    nk.storageWrite([
      {
        collection: board.collection,
        key: board.key,
        userId: board.userId,
        version: row ? row.version : "*",
        value: data,
        permissionRead: 0,
        permissionWrite: 0,
      },
    ]);
  } catch (e) {
    return '{"code":"CONFLICT"}';
  }
  return view("OK");
}
