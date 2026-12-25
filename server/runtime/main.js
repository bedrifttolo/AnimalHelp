"use strict";
// Ads the player chooses to watch: a few films give a small, fixed number of diamonds. The server counts, never the
// phone. One round is a little less than what the films are likely to pay, so the packs keep their value.
var adDeal = { need: 3, gems: 2, pause: 4 * 3600, rounds: 3, level: 3 };
function adBook(s, now) {
    var a = (s.ads = s.ads || { n: 0, paid: [], open: [] });
    a.paid = a.paid.filter(function (t) { return t > now - 86400; });
    // A film that was started an hour ago is not coming back.
    a.open = a.open.filter(function (o) { return o.at > now - 3600; });
    return a;
}
// When the next round opens: four hours after the last one, and never more than three in any 24 hours. It counts
// from when they were paid, so changing the clock or waiting for midnight gives nothing.
function adNext(a) {
    var p = a.paid;
    if (!p.length)
        return 0;
    var rest = p[p.length - 1] + adDeal.pause;
    return p.length < adDeal.rounds
        ? rest
        : Math.max(rest, p[p.length - adDeal.rounds] + 86400);
}
function adView(s, now) {
    var a = adBook(s, now);
    return {
        n: a.n,
        need: adDeal.need,
        gems: adDeal.gems,
        level: adDeal.level,
        left: Math.max(0, adDeal.rounds - a.paid.length),
        rounds: adDeal.rounds,
        next: adNext(a) > now ? adNext(a) : 0,
    };
}
function adStart(s, id, now) {
    var a = adBook(s, now);
    if (level(s.xp) < adDeal.level)
        return "LEVEL";
    if (adNext(a) > now)
        return "REST";
    a.open.push({ id: id, at: now });
    if (a.open.length > 3)
        a.open.shift();
    return "OK";
}
// One ticket is one film, once. Returns the diamonds that were paid out, or -1 for a ticket we do not know.
function adSeen(s, id, now) {
    var a = adBook(s, now), at = a.open.map(function (o) { return o.id; }).indexOf(id);
    if (at < 0)
        return -1;
    a.open.splice(at, 1);
    a.n++;
    if (a.n < adDeal.need)
        return 0;
    a.n = 0;
    // Tickets from before the reward cannot start the next round during the pause.
    a.open = [];
    a.paid.push(now);
    s.gems += adDeal.gems;
    return adDeal.gems;
}
// Google tells tools/ad-gate.mjs, which checks the signature and passes it on through the owner's channel.
function adNews(nk, req) {
    if (typeof req.user !== "string" || !/^[0-9a-f-]{36}$/.test(req.user))
        return "INVALID";
    for (var i = 0; i < 4; i++) {
        var row = nk.storageRead([mainKey(req.user)])[0];
        if (!row)
            return "NOBODY";
        var s = JSON.parse(JSON.stringify(row.value));
        if (adSeen(s, req.ticket, Math.floor(Date.now() / 1000)) < 0)
            return "USED";
        try {
            saveMain(nk, req.user, s, row.version);
            return "OK";
        }
        catch (e) { }
    }
    return "CONFLICT";
}
// Who turns up on the pier, and when. Nobody orders an animal: they come when they come, a few hours apart.
// A trip fetches one that waits somewhere else. The journey costs the same whoever it is for.
function gap(s) {
    var a = lifeData.arrivals, 
    // The lighthouse shows more of them the way.
    share = 1 - effect(s, "arrive") / 100;
    return Math.round((a.soon + (a.late - a.soon) * dice(s, "pier", s.pier ? s.pier.k : 0)) *
        share);
}
function arrivals(s, now) {
    var a = lifeData.arrivals;
    if (!s.fetched)
        s.fetched = [];
    if (!s.pier) {
        s.pier = { n: 1, k: 0, at: 0 };
        s.pier.at = now + gap(s);
    }
    var p = s.pier;
    if (s.trip && s.trip.end <= now) {
        var id = s.trip.id || upcoming(s);
        bring(s, id);
        s.fetched.push(id);
        p.n++;
        delete s.trip;
    }
    // Only as many wait as there are places for. When one is taken, the last to come find shelter elsewhere. They keep
    // their number and are the next to be asked.
    var here = queue(s, p.n), stay = [];
    for (var _i = 0, here_1 = here; _i < here_1.length; _i++) {
        var id = here_1[_i];
        if (s.fetched.indexOf(id) >= 0 || seats(s, others(s, stay).concat(id)))
            stay.push(id);
    }
    if (stay.length < here.length) {
        lineUp(s, stay.concat(here.filter(function (id) { return stay.indexOf(id) < 0; })));
        p.n = stay.length;
    }
    // The first friends never keep a new player waiting, and neither does a surprise on the doorstep. If the shelter is
    // full, they stay with a partner shelter.
    var early = upcoming(s) <= a.first;
    if ((early || (s.event && eventOf(s.event.id).how === "intake")) &&
        (fits(s, upcoming(s)) || !partnerFull(s))) {
        p.n = Math.max(1, p.n);
        if (early) {
            p.at = Math.max(p.at, now + gap(s));
            return;
        }
    }
    while (p.n < a.most && p.at <= now) {
        var next = whoComes(s, "any", queue(s, p.n));
        if (!next)
            break;
        lineUp(s, queue(s, p.n).concat(next));
        p.n++;
        p.k++;
        p.at += gap(s);
    }
    // Full: nobody is on the way. After that it takes a few hours again.
    if (p.at <= now)
        p.at = now + gap(s);
}
// The first in line, as many as asked for.
function queue(s, many) {
    var line = [upcoming(s)].concat(s.line || []);
    while (line.length < many)
        line.push(line[line.length - 1] + 1);
    return line.slice(0, many);
}
function lineUp(s, ids) {
    for (var i = ids.length - 1; i >= 0; i--)
        bring(s, ids[i]);
}
// Those on the pier who came by themselves. The others already have a place kept for them.
function others(s, ids) {
    return ids.filter(function (id) { return s.fetched.indexOf(id) < 0; });
}
function welcomed(s, now) {
    var p = s.pier;
    if (!p)
        return;
    if (p.n < 1 && upcoming(s) > lifeData.arrivals.first)
        throw Error("NOBODY");
    // Nobody was on the way while the pier was full.
    if (p.n >= lifeData.arrivals.most)
        p.at = Math.max(p.at, now + gap(s));
    p.k++;
    p.n = Math.max(0, p.n - 1);
}
// The next one of the kind asked for who is not on the pier yet and has a place to go to, or 0 when it is full.
function whoComes(s, who, beside) {
    if (beside === void 0) { beside = []; }
    var n = s.pier ? s.pier.n : 0;
    for (var _i = 0, _a = queue(s, n + 24).slice(n); _i < _a.length; _i++) {
        var id = _a[_i];
        if ((who === "any" || feline(id) === (who === "cat")) &&
            seats(s, others(s, beside).concat(id)))
            return id;
    }
    return 0;
}
// Lets one animal go first. The others keep their places behind, so nobody is ever lost.
// The last number in the line is always one nobody has used yet.
function bring(s, caseNo) {
    var line = [upcoming(s)].concat(s.line || []);
    while (line[line.length - 1] <= caseNo)
        line.push(line[line.length - 1] + 1);
    s.line = line.filter(function (n) { return n !== caseNo; });
    s.seq = caseNo;
}
function nextInLine(s, n) {
    return s.line && s.line.length ? s.line.shift() : n + 1;
}
function tripCost(s, who) {
    var t = lifeData.arrivals.trip, full = t.base + t.each * level(s.xp);
    // Whoever needs it most is always the cheapest journey: other shelters help to pay.
    return Math.round(full * (who === "any" ? 0.05 : 0.1)) * 10;
}
function tripTime(s) {
    return lifeData.arrivals.trip.time - 60 * effect(s, "trip");
}
function tripAction(s, a, now) {
    var p = a.split(":");
    if (p[0] === "trip") {
        // trip:<dog, cat or any>:<price>
        if (["dog", "cat", "any"].indexOf(p[1]) < 0)
            throw Error("ACTION");
        if (level(s.xp) < lifeData.arrivals.trip.level)
            throw Error("LOCKED");
        if (s.trip)
            throw Error("AWAY");
        var id = whoComes(s, p[1]);
        if (!id)
            throw Error("FULL");
        var cost = tripCost(s, p[1]);
        if (Number(p[2]) !== cost)
            throw Error("PRICE");
        credit(s, "trip:" + s.revision, -cost, now);
        // Out of the line and into the van: a place is kept from now on.
        bring(s, id);
        s.seq = nextInLine(s, id);
        s.trip = { who: p[1], id: id, start: now, end: now + tripTime(s) };
        if (s.farm)
            count(s, "trip");
        // Somebody nobody else went out for.
        hearts(s, 2, "trip", now);
        return true;
    }
    if (p[0] === "first") {
        // first:<animal>: another of those on the pier comes in before the rest.
        var id = Number(p[1]), here = [upcoming(s)].concat(s.line || []);
        while (here.length < s.pier.n)
            here.push(here[here.length - 1] + 1);
        if (here.slice(0, s.pier.n).indexOf(id) < 0)
            throw Error("ACTION");
        bring(s, id);
        return true;
    }
    if (p[0] === "home" && p[1] === "trip") {
        if (!s.trip)
            throw Error("ACTION");
        pay(s, price(s.trip.end - now), Number(p[2]));
        s.trip.end = now;
        return true;
    }
    return false;
}
var __assign = (this && this.__assign) || function () {
    __assign = Object.assign || function(t) {
        for (var s, i = 1, n = arguments.length; i < n; i++) {
            s = arguments[i];
            for (var p in s) if (Object.prototype.hasOwnProperty.call(s, p))
                t[p] = s[p];
        }
        return t;
    };
    return __assign.apply(this, arguments);
};
// Lists everybody can see: how far, how kind, how much earned, how many homes. Only the server writes them, from the saved
// shelter, so a tampered app cannot put a number there. Everybody has a place, but a name is only shown after a yes.
var boardIds = ["level", "heart", "money", "homes"], boardTop = 25, boardWait = 120;
function boardScores(s) {
    return {
        level: s.xp || 0,
        heart: s.heart ? s.heart.n : 0,
        money: Math.floor(s.gained || 0),
        homes: s.heart ? s.heart.homes : 0,
    };
}
// What others may see beside the number. Nothing at all unless the player has said yes. The same yes opens the gate for visits.
function boardFace(s) {
    return s.shown === 1 && s.user ? { n: s.user, f: s.nation || "", me: s.me || {}, l: level(s.xp) } : { l: level(s.xp) };
}
// now_: at once, otherwise at most every other minute. Never written when nothing has changed, or before the player has
// read the notice that tells about the lists.
function boardNote(ctx, nk, logger, id, s, now_) {
    if (s.unlisted || !s.farm || !s.heart || (s.step !== 15 && !s.caseNo))
        return;
    var brake = "board:" + id, last = "boardlast:" + id;
    if (!now_ && nk.localcacheGet(brake))
        return;
    nk.localcachePut(brake, 1, boardWait);
    var score = boardScores(s), face = boardFace(s), line = JSON.stringify([score, face]), old = nk.localcacheGet(last);
    if (old === line)
        return;
    // The open house is made by whoever makes the game, and does not compete.
    if (hostOf(nk) === id || !legalNewest(ctx, nk))
        return;
    try {
        // The server leaves a row alone when the number is the same, also if the name beside it has changed. A player who
        // takes the name back must not wait for the next coin, so then the row is taken out first.
        var same = old && JSON.stringify(JSON.parse(old)[1]) === JSON.stringify(face);
        for (var _i = 0, boardIds_1 = boardIds; _i < boardIds_1.length; _i++) {
            var k = boardIds_1[_i];
            if (!same)
                nk.leaderboardRecordDelete(k, id);
            nk.leaderboardRecordWrite(k, id, "", score[k], 0, face, "set");
        }
        nk.localcachePut(last, line, 86400);
    }
    catch (e) {
        // A list that is late must never stop a game.
        logger.warn("board: " + String(e).slice(0, 160));
    }
}
function boardGone(nk, id) {
    for (var _i = 0, boardIds_2 = boardIds; _i < boardIds_2.length; _i++) {
        var k = boardIds_2[_i];
        nk.leaderboardRecordDelete(k, id);
    }
    nk.localcacheDelete("boardlast:" + id);
    nk.localcacheDelete("board:" + id);
}
// board: the list, and the player's own place. who: "" everybody, "friends" only friends.
function boardList(nk, req, me, s) {
    if (boardIds.indexOf(req.which) < 0)
        return null;
    var x = graph(s), friends = req.who === "friends", ids = friends ? x.friends.concat([me]) : [me], got = nk.leaderboardRecordsList(req.which, ids, friends ? 1 : boardTop, "", 0), own = (got.ownerRecords || []).slice(), list = friends ? own.sort(function (a, b) { return a.rank - b.rank; }).slice(0, boardTop) : got.records || [], row = function (r, place) {
        var m = r.metadata || {}, id = r.ownerId, 
        // Friends know each other already, and the game has their names. Whoever is blocked has no name here.
        friend = x.friends.indexOf(id) >= 0, named = m.n && x.blocked.indexOf(id) < 0;
        return __assign(__assign({ place: place, n: Number(r.score), level: m.l || 1, you: id === me }, (id !== me && (named || friend) ? { id: id, friend: friend } : {})), (id !== me && named ? { name: m.n, nation: m.f || "", me: wornFor(req, m.me || {}) } : {}));
    }, mine = own.filter(function (r) { return r.ownerId === me; })[0];
    return {
        which: req.which,
        who: friends ? "friends" : "",
        list: list.map(function (r, i) { return row(r, friends ? i + 1 : Number(r.rank)); }),
        mine: mine ? row(mine, friends ? list.indexOf(mine) + 1 : Number(mine.rank)) : null,
        shown: s.shown === undefined ? -1 : s.shown,
    };
}
function openBoards(nk) {
    for (var _i = 0, boardIds_3 = boardIds; _i < boardIds_3.length; _i++) {
        var k = boardIds_3[_i];
        nk.leaderboardCreate(k, true, "descending", "set", null, {}, true);
    }
}
var buildings = [{ "id": 1, "shape": "home", "nb": "Mottaket. Her får alle nye dyr ro, mat og en lekekrok.", "en": "The first stop for every new animal: calm, food and a corner to play in.", "effects": [] }, { "id": 2, "shape": "cabin", "nb": "Kattene klatrer og leker her. Lek gir dem mer.", "en": "Cats climb and play here, and get more out of every game.", "effects": [{ "type": "care", "who": "cat", "need": 5, "gain": 6 }] }, { "id": 3, "shape": "cabin", "nb": "Et lunt rom med plass til én hund til.", "en": "A snug room with a place for one more dog.", "effects": [{ "type": "place", "who": "dog", "n": 1 }] }, { "id": 4, "shape": "none", "nb": "Venner kommer innom og hilser på dyrene dine.", "en": "Friends drop by here to meet your animals.", "effects": [{ "type": "social", "n": 1 }] }, { "id": 5, "shape": "cabin", "nb": "Et rolig rom med plass til én katt til.", "en": "A quiet room with a place for one more cat.", "effects": [{ "type": "place", "who": "cat", "n": 1 }] }, { "id": 6, "shape": "cabin", "nb": "Dyrene bades og børstes her. Pelsstell hjelper mer.", "en": "Animals are bathed and brushed here. Grooming helps more.", "effects": [{ "type": "care", "who": "any", "need": 2, "gain": 8 }] }, { "id": 7, "shape": "cabin", "nb": "Daria undersøker dyrene her. De blir friskere av hvert besøk.", "en": "Daria examines the animals here. Every visit does them more good.", "effects": [{ "type": "care", "who": "any", "need": 0, "gain": 6 }] }, { "id": 8, "shape": "garden", "nb": "Hundene snuser i urtene. De får mer ut av leken, og nye oppdrag åpnes.", "en": "Dogs sniff their way through the herbs, play better, and open new tasks.", "effects": [{ "type": "care", "who": "dog", "need": 5, "gain": 6 }, { "type": "activity", "game": 0, "nb": "Snus i hagen", "en": "Garden sniff" }] }, { "id": 9, "shape": "cabin", "nb": "Kattene sover høyt oppe her og hviler bedre.", "en": "Cats sleep up high here and rest better.", "effects": [{ "type": "care", "who": "cat", "need": 4, "gain": 6 }] }, { "id": 10, "shape": "cabin", "nb": "To lune rom til hunder eller katter ved vannet.", "en": "Two cozy rooms by the water, for dogs or cats.", "effects": [{ "type": "place", "who": "any", "n": 2 }] }, { "id": 11, "shape": "cabin", "nb": "Maten til dyrene lages her og metter bedre.", "en": "The animals’ meals are cooked here and keep them full longer.", "effects": [{ "type": "care", "who": "any", "need": 1, "gain": 8 }] }, { "id": 12, "shape": "stage", "nb": "Dyr som søker hjem, blir fotografert her. Gir nye oppdrag.", "en": "Animals looking for a home have their picture taken here. Brings new tasks.", "effects": [{ "type": "activity", "game": 2, "nb": "Fine portretter", "en": "Pet portraits" }] }, { "id": 13, "shape": "van", "nb": "Henter dyr som trenger oss. Turene går 15 minutter raskere.", "en": "Picks up animals who need us. Rescue trips take 15 minutes less.", "effects": [{ "type": "activity", "game": 3, "nb": "Kjør skogsruta", "en": "Forest route" }, { "type": "trip", "n": 15 }] }, { "id": 14, "shape": "cabin", "nb": "To skjermede plasser til dyr som trenger ro.", "en": "Two sheltered places for animals who need peace.", "effects": [{ "type": "place", "who": "any", "n": 2 }] }, { "id": 15, "shape": "cabin", "nb": "Hjelperne bor her og pakker esker til fosterhjem.", "en": "The helpers live here and pack boxes for foster homes.", "effects": [{ "type": "activity", "game": 0, "nb": "Pakk en fostereske", "en": "Pack a foster box" }] }, { "id": 16, "shape": "cabin", "nb": "Mødre med små og bestevenner bor trygt sammen her.", "en": "Mothers, little ones and best friends stay safely together here.", "effects": [{ "type": "care", "who": "pair", "need": 3, "gain": 8 }] }, { "id": 17, "shape": "none", "nb": "Holder øye med dyrene som bor i fosterhjem.", "en": "Keeps an eye on the animals staying in foster homes.", "effects": [{ "type": "foster", "n": 1 }] }, { "id": 18, "shape": "yard", "nb": "Hundene løper fritt her og får mer mosjon.", "en": "Dogs run free here and get more exercise.", "effects": [{ "type": "care", "who": "dog", "need": 5, "gain": 6 }] }, { "id": 19, "shape": "shelter", "nb": "Leker lages og prøves av dem som kan det best: dyrene.", "en": "Toys are made here and tested by the experts: the animals.", "effects": [{ "type": "activity", "game": 0, "nb": "Finn gjemte leker", "en": "Find hidden toys" }] }, { "id": 20, "shape": "yard", "nb": "Tre plasser i små hus på enga.", "en": "Three places in little houses on the meadow.", "effects": [{ "type": "place", "who": "any", "n": 3 }] }, { "id": 21, "shape": "cabin", "nb": "Gamle dyr har ramper og myke senger her og hviler bedre.", "en": "Older animals have ramps and soft beds here, and rest better.", "effects": [{ "type": "care", "who": "senior", "need": 4, "gain": 10 }] }, { "id": 22, "shape": "tunnel", "nb": "Kattene lister seg over tunet i sin egen tunnel.", "en": "Cats sneak across the yard in a tunnel of their own.", "effects": [{ "type": "activity", "game": 1, "nb": "Lek i tunnelen", "en": "Tunnel play" }] }, { "id": 23, "shape": "cabin", "nb": "Hundene lærer med lek og godbiter og blir tryggere.", "en": "Dogs learn with games and treats, and grow braver.", "effects": [{ "type": "care", "who": "dog", "need": 3, "gain": 6 }] }, { "id": 24, "shape": "cabin", "nb": "Dyr som har vært skadet, trener seg friske her.", "en": "Animals who have been hurt get their strength back here.", "effects": [{ "type": "care", "who": "recovery", "need": 0, "gain": 10 }] }, { "id": 25, "shape": "dock", "nb": "Hundene bader her om sommeren, og familier kommer for å se.", "en": "Dogs swim here in summer, and families come to watch.", "effects": [{ "type": "activity", "game": 3, "nb": "Vis vei på åpen dag", "en": "Guide the open day" }] }, { "id": 26, "shape": "cabin", "nb": "Klipp og føn for alle pelser. Stell hjelper enda mer.", "en": "A trim and blow-dry for every coat. Grooming helps even more.", "effects": [{ "type": "care", "who": "any", "need": 2, "gain": 6 }] }, { "id": 27, "shape": "cabin", "nb": "Familier overnatter her og blir kjent med dyret sitt. De kommer oftere.", "en": "Families stay the night here to get to know their animal. They come more often.", "effects": [{ "type": "visit", "n": 300 }] }, { "id": 28, "shape": "trail", "nb": "Hundene følger spor mellom trærne. Gir nye oppdrag.", "en": "Dogs follow a trail between the trees. Brings new tasks.", "effects": [{ "type": "activity", "game": 0, "nb": "Følg søksløypa", "en": "Search trail" }] }, { "id": 29, "shape": "glass", "nb": "Varme senger under glass når det er kaldt. Alle hviler bedre.", "en": "Warm beds under glass when it’s cold. Everyone rests better.", "effects": [{ "type": "care", "who": "any", "need": 4, "gain": 6 }] }, { "id": 30, "shape": "garden", "nb": "Tre plasser i små hytter mot skogen.", "en": "Three places in little cabins by the woods.", "effects": [{ "type": "place", "who": "any", "n": 3 }] }, { "id": 31, "shape": "garden", "nb": "Dufter, lyder og myke stier for dyr som ser dårlig.", "en": "Scents, sounds and soft paths for animals who can’t see well.", "effects": [{ "type": "activity", "game": 0, "nb": "Finn duftsporet", "en": "Find the scent" }] }, { "id": 32, "shape": "van", "nb": "Daria kjører ut til dyr som ikke kan komme hit.", "en": "Daria drives out to animals who can’t come to us.", "effects": [{ "type": "care", "who": "any", "need": 0, "gain": 4 }] }, { "id": 33, "shape": "trail", "nb": "Turen går hit når hundene vil se langt.", "en": "This is where the walk goes when dogs want a view.", "effects": [{ "type": "activity", "game": 3, "nb": "Gå til utsikten", "en": "Lookout walk" }] }, { "id": 34, "shape": "shelter", "nb": "Tørt og godt å leke her når det regner.", "en": "A dry spot to play in when it rains.", "effects": [{ "type": "activity", "game": 1, "nb": "Lek i regnet", "en": "Rainy play" }] }, { "id": 35, "shape": "dock", "nb": "Båter fra andre dyresentre legger til her. Gir én partnerplass til.", "en": "Boats from other shelters dock here. Gives one more partner place.", "effects": [{ "type": "partner", "n": 1 }] }, { "id": 36, "shape": "cabin", "nb": "Vi leser høyt for dyrene. Rolige stemmer gjør dem trygge.", "en": "We read aloud to the animals. Calm voices help them feel safe.", "effects": [{ "type": "care", "who": "any", "need": 3, "gain": 5 }] }, { "id": 37, "shape": "cabin", "nb": "Alle får et halsbånd i sin farge her.", "en": "Everyone gets a collar in their own color here.", "effects": [{ "type": "collar", "n": 1 }] }, { "id": 38, "shape": "cabin", "nb": "Kattene velger selv hvem de vil sitte hos. De som får hjem, gir mer omdømme.", "en": "Cats pick whose lap to sit on. Those who find a home earn more reputation.", "effects": [{ "type": "catrep", "n": 1 }] }, { "id": 39, "shape": "yard", "nb": "To skjermede plasser for dyr som bor sammen.", "en": "Two sheltered places for animals who live together.", "effects": [{ "type": "place", "who": "any", "n": 2 }] }, { "id": 40, "shape": "dock", "nb": "Lange turer i sanda for hunder med mye energi.", "en": "Long walks in the sand for dogs with energy to spare.", "effects": [{ "type": "activity", "game": 3, "nb": "Gå kyststien", "en": "Coastal path" }] }, { "id": 41, "shape": "cabin", "nb": "Tepper og senger til nye dyr. Velkomstpakken koster 10 mindre.", "en": "Blankets and beds for new arrivals. Welcome packs cost 10 coins less.", "effects": [{ "type": "pack", "n": 10 }] }, { "id": 42, "shape": "yard", "nb": "Lave hinder og ramper, så alle dyr kan leke.", "en": "Low jumps and ramps, so every animal can play.", "effects": [{ "type": "care", "who": "senior", "need": 5, "gain": 10 }] }, { "id": 43, "shape": "cabin", "nb": "Barn lærer å møte dyr på en god måte her.", "en": "Children learn how to meet animals kindly here.", "effects": [{ "type": "activity", "game": 2, "nb": "Ta klassebildet", "en": "Class photo" }] }, { "id": 44, "shape": "trail", "nb": "Rolige kveldsturer for dyr som er redde om dagen.", "en": "Quiet evening walks for animals who are shy by day.", "effects": [{ "type": "activity", "game": 0, "nb": "Snus i skumringen", "en": "Twilight sniff" }] }, { "id": 45, "shape": "stage", "nb": "Dyrene viser hva de kan, og nye familier ser på.", "en": "The animals show off their tricks to families looking for a friend.", "effects": [{ "type": "activity", "game": 2, "nb": "Fang festivalen", "en": "Festival photo" }] }, { "id": 46, "shape": "shelter", "nb": "Hjelperne spiser her og rekker to oppdrag til for dyrene.", "en": "The helpers eat here and have time for two more animal tasks.", "effects": [{ "type": "pool", "n": 2 }] }, { "id": 47, "shape": "dock", "nb": "Redningsbåten. Turene etter dyr går 10 minutter raskere.", "en": "Home of the rescue boat. Rescue trips take 10 minutes less.", "effects": [{ "type": "activity", "game": 3, "nb": "Seil øyruta", "en": "Island route" }, { "type": "trip", "n": 10 }] }, { "id": 48, "shape": "garden", "nb": "Tre plasser med hage og utsikt.", "en": "Three places with a garden and a view.", "effects": [{ "type": "place", "who": "any", "n": 3 }] }, { "id": 49, "shape": "wall", "nb": "Bilder av alle som har fått et hjem. Brev gir mer omdømme.", "en": "Pictures of everyone who found a home. Letters earn more reputation.", "effects": [{ "type": "mail", "n": 1 }] }, { "id": 50, "shape": "tower", "nb": "Lyset viser dyr på bortveier hit. Flere kommer til brygga.", "en": "The light guides lost animals here. They reach the pier more often.", "effects": [{ "type": "mastery", "n": 1 }, { "type": "arrive", "n": 20 }] }];
function age(birth, at, cat, senior) {
    if (senior === void 0) { senior = 96; }
    var from = new Date(birth * 1000), to = new Date(at * 1000);
    var months = 12 * (to.getUTCFullYear() - from.getUTCFullYear()) +
        to.getUTCMonth() -
        from.getUTCMonth();
    var last = new Date(Date.UTC(to.getUTCFullYear(), to.getUTCMonth() + 1, 0)).getUTCDate();
    if (to.getUTCDate() < Math.min(last, from.getUTCDate()))
        months--;
    months = Math.max(0, months);
    return {
        months: months,
        weeks: Math.max(0, Math.floor((at - birth) / 604800)),
        stage: months < 12
            ? 0
            : months < (cat ? 84 : 36)
                ? 1
                : months < (cat ? 132 : senior)
                    ? 2
                    : 3,
    };
}
function attributes(s, now) {
    var index = s.caseNo % 10;
    var months = [7, 139, 3, 32, 72, 10, 44, 24, 146, 172][index];
    if (!s.birth) {
        var date = new Date(now * 1000);
        date.setUTCDate(Math.min(28, date.getUTCDate()));
        date.setUTCMonth(date.getUTCMonth() - months);
        s.birth = Math.floor(date.getTime() / 1000);
        s.since = now;
        s.traits = [68, 72, 63, 55, 46].map(function (x, i) { return (x + (i + 1) * s.caseNo * 13) % 101; });
    }
    // Animals from before the faster clock start growing from today.
    if (!s.since)
        s.since = now;
    var at = lifeClock(s, now);
    s.age = age(s.birth, at, [1, 2, 5, 7, 9].indexOf(index) >= 0);
    // The kitten that came with its mother.
    if (index === 7)
        s.age.kid = Math.min(s.age.months, 3 + Math.floor((now - s.since) / 86400));
}
function quest(s, now, event) {
    var day = Math.floor(now / 86400), week = Math.floor((day + 3) / 7);
    if (!s.tasks || s.tasks.week !== week)
        s.tasks = { week: week, days: 0, bonus: false };
    var t = s.tasks;
    if (t.day !== day) {
        t.day = day;
        t.events = [];
        t.claimed = false;
    }
    if (event === "daily") {
        if (t.claimed || t.events.length < 3)
            throw Error("TASK");
        t.claimed = true;
        t.days++;
        credit(s, "daily:" + day, 45 + 9 * (level(s.xp) - 1), now);
        // Every day something to build with. Diamonds are for the whole week.
        if (s.farm)
            stock(s, ["plank", "nail", "paint"][Math.floor(dice(s, "chest", day) * 3)], 1, true);
        award(s, 25);
    }
    else if (event === "weekly") {
        if (t.bonus || t.days < 5)
            throw Error("TASK");
        t.bonus = true;
        credit(s, "weekly:" + week, 200 + 40 * (level(s.xp) - 1), now);
        s.gems += 3;
        award(s, 150);
    }
    else if (t.events.indexOf(event) < 0)
        t.events.push(event);
}
// Internal server. No access to animal records through the visit interface.
function graph(s) {
    if (!s.social)
        s.social = {
            friends: [],
            incoming: [],
            blocked: [],
            mail: [],
            sent: [],
            day: -1,
            joined: false,
        };
    return s.social;
}
var reportWhy = ["name", "look", "bother", "other"];
function community(ctx, logger, nk, body) {
    if (!legalAccepted(ctx, nk))
        return '{"code":"TERMS"}';
    var req = JSON.parse(body), me = ctx.userId, peer = req.peer;
    if (!me ||
        peer === me ||
        req.protocol !== 1 ||
        !/^([a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12})$/.test(peer))
        return '{"code":"INVALID"}';
    var key = function (userId) { return ({
        collection: "shelter",
        key: "main",
        userId: userId,
    }); };
    var rows = JSON.parse(JSON.stringify(nk.storageRead([key(me), key(peer)])));
    if (rows.length !== 2)
        return '{"code":"PRIVATE"}';
    var mine = rows[0].userId === me ? rows[0] : rows[1], other = rows[0].userId === peer ? rows[0] : rows[1];
    var a = mine.value, b = other.value, x = graph(a), y = graph(b);
    var now = Math.floor(Date.now() / 1000), day = Math.floor(now / 86400);
    var remove = function (v, k) { return v.filter(function (i) { return i !== k; }); };
    if (x.blocked.indexOf(peer) >= 0 || y.blocked.indexOf(me) >= 0)
        return '{"code":"PRIVATE"}';
    var linked = x.friends.indexOf(peer) >= 0 && y.friends.indexOf(me) >= 0;
    if (req.action === "visit") {
        // Friends, the one house whose door is open to all, and those who have said yes to being seen on the lists.
        if (hostOf(nk) === peer)
            dressForVisit(nk, other, now);
        else if (!linked && !(b.shown === 1 && b.user))
            return '{"code":"PRIVATE"}';
        return JSON.stringify({
            code: "OK",
            snapshot: {
                ground: groundFor(req, b.ground),
                map: b.map || "fjord",
                built: b.built,
                // Stars and paint, so friends see the shelter the way it was made.
                looks: b.looks || {},
                stars: Object.keys(b.farm ? b.farm.posts : {}).reduce(function (all, k) {
                    all[k] = b.farm.posts[k].star || 1;
                    return all;
                }, {}),
                // What grows in the beds: which crop, and how far it has come.
                beds: ((b.farm && b.farm.beds) || []).map(function (bed) {
                    return bed ? "c_" + bed.g + "_" + (now >= bed.end ? 3 : now - bed.at > 0.42 * (bed.end - bed.at) ? 2 : 1) : "";
                }),
                // Only mark pets that the visitor can see. Never share the account's arrival counter.
                classicPets: (b.residents || [])
                    .filter(function (c) { return !c.partner; })
                    .slice(0, 40)
                    .filter(function (c) { return b.breedFrom === undefined || c.caseNo < b.breedFrom; })
                    .map(function (c) { return c.caseNo; }),
                earlierPets: (b.residents || [])
                    .filter(function (c) { return !c.partner; })
                    .slice(0, 40)
                    .filter(function (c) { return b.wideFrom === undefined || c.caseNo < b.wideFrom; })
                    .map(function (c) { return c.caseNo; }),
                pets: (b.residents || [])
                    .filter(function (c) { return !c.partner; })
                    .slice(0, 40)
                    .map(function (c) { return c.caseNo; }),
                // How old the visible ones are, and what the ones born here look like. Nothing about who the parents were.
                folk: (b.residents || [])
                    .filter(function (c) { return !c.partner; })
                    .slice(0, 40)
                    .map(function (c) { return (__assign({ n: c.caseNo, m: c.age ? c.age.months : 24 }, (c.born
                    ? {
                        b: knows(req) < 15 ? lifeData.roster.like[c.born.b] || c.born.b : c.born.b,
                        mix: c.born.mix.map(function (x) { return (knows(req) < 15 ? lifeData.roster.like[x] || x : x); }),
                        coat: c.born.coat,
                        tint: c.born.tint || 0,
                    }
                    : {}))); }),
                level: level(b.xp),
                house: b.house || 1,
                name: b.user || "",
                nation: b.nation || "",
                me: wornFor(req, b.me),
                at: other.updateTime,
            },
        });
    }
    if (!req.command_id || typeof req.command_id !== "string")
        return '{"code":"INVALID"}';
    if (a.history.indexOf(req.command_id) >= 0)
        return '{"code":"REPLAY"}';
    if (req.expected_revision !== a.revision)
        return '{"code":"CONFLICT"}';
    var more = [];
    switch (req.action) {
        case "invite":
            if (linked || y.incoming.indexOf(me) >= 0 || y.incoming.length >= 20)
                return '{"code":"LIMIT"}';
            // Everybody can visit already, and nobody could answer that many.
            if (hostOf(nk) === peer)
                return '{"code":"PRIVATE"}';
            y.incoming.push(me);
            break;
        case "accept":
            if (linked || x.incoming.indexOf(peer) < 0)
                return '{"code":"PRIVATE"}';
            x.incoming = remove(x.incoming, peer);
            y.incoming = remove(y.incoming, me);
            x.friends.push(peer);
            y.friends.push(me);
            break;
        case "report":
            // Kept with the one it is about, so it goes when that account goes. Who told is only a scrambled number.
            if (reportWhy.indexOf(req.why) < 0)
                return '{"code":"INVALID"}';
            // Also a name somebody has chosen to show on the lists.
            if (!linked && x.incoming.indexOf(peer) < 0 && b.shown !== 1)
                return '{"code":"PRIVATE"}';
            if (!x.told || x.told.day !== day)
                x.told = { day: day, n: 0 };
            if (x.told.n >= 5)
                return '{"code":"LIMIT"}';
            x.told.n++;
            more.push({
                collection: "reports",
                key: nk.sha256Hash("report:" + me + ":" + peer).slice(0, 40),
                userId: peer,
                value: { why: req.why, name: b.user || "", at: now },
                permissionRead: 0,
                permissionWrite: 0,
            });
        // Whoever is reported is also blocked at once.
        case "block":
        case "remove":
            if (req.action !== "remove")
                x.blocked.push(peer);
            x.friends = remove(x.friends, peer);
            y.friends = remove(y.friends, me);
            x.incoming = remove(x.incoming, peer);
            y.incoming = remove(y.incoming, me);
            break;
        case "heart":
            if (!linked)
                return '{"code":"PRIVATE"}';
            if (x.day !== day) {
                x.day = day;
                x.sent = [];
            }
            if (x.sent.length >= 5 || x.sent.indexOf(peer) >= 0)
                return '{"code":"LIMIT"}';
            x.sent.push(peer);
            y.mail.push({ from: me, at: now, kind: "heart" });
            // Hearts make room for new ones, unopened gifts stay.
            if (y.mail.length > 20)
                y.mail.splice(Math.max(0, y.mail.map(function (m) { return m.kind; }).indexOf("heart")), 1);
            break;
        case "gift": {
            // Something from the own storage, once a day to each friend and five a day in all.
            if (!linked)
                return '{"code":"PRIVATE"}';
            var g = has(goodsData.goods, req.good)
                ? goodsData.goods[req.good]
                : null, n = req.n;
            if (!g || g.kind === "special" || !(n >= 1 && n <= 5) || n % 1)
                return '{"code":"INVALID"}';
            if (!a.farm || (a.farm.store[req.good] || 0) < n)
                return '{"code":"GOODS"}';
            if (!x.given || x.given.day !== day)
                x.given = { day: day, to: [] };
            if (x.given.to.length >= 5 || x.given.to.indexOf(peer) >= 0)
                return '{"code":"LIMIT"}';
            if (y.mail.filter(function (m) { return m.kind === "gift"; }).length >= 10)
                return '{"code":"FULL"}';
            stock(a, req.good, -n);
            x.given.to.push(peer);
            y.mail.push({ from: me, at: now, kind: "gift", g: req.good, n: n });
            count(a, "gift");
            break;
        }
        default:
            return '{"code":"INVALID"}';
    }
    a.history.push(req.command_id);
    if (a.history.length > 64)
        a.history.shift();
    a.revision++;
    b.revision++;
    try {
        nk.storageWrite([mine, other]
            .map(function (r) { return ({
            collection: "shelter",
            key: "main",
            userId: r.userId,
            value: r.value,
            version: r.version,
            permissionRead: 0,
            permissionWrite: 0,
        }); })
            .concat(more));
    }
    catch (e) {
        return '{"code":"CONFLICT"}';
    }
    return '{"code":"OK"}';
}
// A permanent home here. These are the very same cases, still living in the yard,
// with their own beds outside the rescue quota. Pairs move together and use two beds.
function petBeds(s) {
    var lvl = level(s.xp);
    var used = 0;
    for (var _i = 0, _a = s.residents || []; _i < _a.length; _i++) {
        var c = _a[_i];
        if (c.mine)
            used += heads(c.caseNo);
    }
    return {
        used: used,
        total: 3 + Number(lvl >= 10) + Number(lvl >= 25) + Number(lvl >= 50),
    };
}
function withdrawVisit(s, no, now) {
    // A group offer was made for this exact group. Don't silently change its price or members.
    if (s.family && s.family.picks.indexOf(no) >= 0) {
        delete s.family;
        s.familyAt = now + HOUR;
    }
}
function adoptHere(s, no, now) {
    var story = s.step === 12 && s.caseNo === no;
    if (!story && s.step !== 15)
        throw Error("ACTION");
    var c = story ? s : resident(s, String(no));
    if (c.mine || c.partner || c.step < 9 || c.step > 13 ||
        !c.owner || !c.vet || c.emergency || kindOf(no, 0) !== "home")
        throw Error("ACTION");
    var beds = petBeds(s);
    if (beds.used + heads(no) > beds.total)
        throw Error("PETFULL");
    if (story ? !eligible(s, family(0)) : !groomed(c))
        throw Error("CARE");
    var pet = {};
    for (var _i = 0, caseFields_1 = caseFields; _i < caseFields_1.length; _i++) {
        var k = caseFields_1[_i];
        if (c[k] !== undefined)
            pet[k] = c[k];
    }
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
    if (!s.residents)
        s.residents = [];
    if (story) {
        s.residents.push(pet);
        delete s.suitors;
        s.step = 14;
        s.seq = upcoming(s);
        // Same first level even if the player never takes a family's contribution.
        if (!c.again)
            award(s, 55);
    }
    else
        s.residents[s.residents.indexOf(c)] = pet;
    s.album.push({
        kind: "mine", index: no, animal: pet.animal, name: pet.life.name,
        species: feline(no) ? "cat" : "dog", clues: pet.clues, care: pet.care || "bed",
        at: now, send: now, later: now + 7 * 86400, read: true, money: 0, paid: pet.paid || 0,
    });
    transfer(s);
    hearts(s, 6, "mine", now, no);
}
var levels = [{ "id": 1, "xp": 0, "nb": "Mottak, to plasser, klinikkpartner, lekekrok", "cost": 0, "time": 15, "en": "Play corner" }, { "id": 2, "xp": 100, "nb": "Kattehylle og dagsoppdrag", "cost": 300, "time": 120, "en": "Cat shelf" }, { "id": 3, "xp": 222, "nb": "Ekstra hunderom, +1 plass", "cost": 500, "time": 300, "en": "Extra dog room" }, { "id": 4, "xp": 370, "nb": "Vennekode, besøkssti og postkasse", "cost": 0, "time": 0, "en": "Visiting trail" }, { "id": 5, "xp": 548, "nb": "Ekstra katterom, +1 plass", "cost": 650, "time": 600, "en": "Extra cat room" }, { "id": 6, "xp": 760, "nb": "Badet", "cost": 800, "time": 900, "en": "Bath house" }, { "id": 7, "xp": 1010, "nb": "Dyreklinikken", "cost": 1100, "time": 1800, "en": "Pet clinic" }, { "id": 8, "xp": 1302, "nb": "Snusehage og timeoppdrag", "cost": 1300, "time": 2700, "en": "Scent garden" }, { "id": 9, "xp": 1640, "nb": "Klatrerom og vindusplasser", "cost": 1500, "time": 3600, "en": "Climbing room" }, { "id": 10, "xp": 2028, "nb": "Havnekennelen", "cost": 2000, "time": 5400, "en": "Harbor kennels" }, { "id": 11, "xp": 2470, "nb": "Dyrekjøkkenet", "cost": 1700, "time": 7200, "en": "Pet kitchen" }, { "id": 12, "xp": 2970, "nb": "Fotohjørne og minnealbumtema", "cost": 1800, "time": 7200, "en": "Photo nook" }, { "id": 13, "xp": 3532, "nb": "Redningsbil og skogsrute", "cost": 2300, "time": 10800, "en": "Rescue van" }, { "id": 14, "xp": 4160, "nb": "Stilleavdeling, +2 plasser", "cost": 2700, "time": 10800, "en": "Quiet wing" }, { "id": 15, "xp": 4858, "nb": "Hjelperhuset", "cost": 3000, "time": 14400, "en": "Helpers’ house" }, { "id": 16, "xp": 5630, "nb": "Barnerommet", "cost": 3200, "time": 14400, "en": "Mother and baby room" }, { "id": 17, "xp": 6480, "nb": "Fosterhjemskart og oppfølging", "cost": 0, "time": 0, "en": "Foster map" }, { "id": 18, "xp": 7412, "nb": "Inngjerdet luftegård", "cost": 3600, "time": 18000, "en": "Exercise yard" }, { "id": 19, "xp": 8430, "nb": "Verksted for leker", "cost": 3900, "time": 18000, "en": "Toy workshop" }, { "id": 20, "xp": 9538, "nb": "Engkennelen", "cost": 4800, "time": 21600, "en": "Meadow kennels" }, { "id": 21, "xp": 10740, "nb": "Seniorstue med ramper", "cost": 4300, "time": 21600, "en": "Senior lounge" }, { "id": 22, "xp": 12040, "nb": "Kattetunnel over tunet", "cost": 4600, "time": 25200, "en": "Cat tunnel" }, { "id": 23, "xp": 13442, "nb": "Treningshall og signaløvelser", "cost": 4900, "time": 25200, "en": "Training hall" }, { "id": 24, "xp": 14950, "nb": "Rehabiliteringsrom", "cost": 5300, "time": 28800, "en": "Rehab room" }, { "id": 25, "xp": 16568, "nb": "Badebrygga", "cost": 5800, "time": 28800, "en": "Paddling pier" }, { "id": 26, "xp": 18300, "nb": "Stellestudio og nye antrekk", "cost": 5500, "time": 28800, "en": "Grooming studio" }, { "id": 27, "xp": 20150, "nb": "Familiestua", "cost": 5900, "time": 32400, "en": "Family guest room" }, { "id": 28, "xp": 22122, "nb": "Søksløype i skogen", "cost": 6200, "time": 32400, "en": "Forest trail" }, { "id": 29, "xp": 24220, "nb": "Vinterhage med lune senger", "cost": 6500, "time": 36000, "en": "Winter garden" }, { "id": 30, "xp": 26448, "nb": "Skoghyttene til dyra", "cost": 7800, "time": 36000, "en": "Hillside kennels" }, { "id": 31, "xp": 28810, "nb": "Sansehage med duftspor", "cost": 7200, "time": 36000, "en": "Sensory garden" }, { "id": 32, "xp": 31310, "nb": "Mobil klinikk", "cost": 7600, "time": 39600, "en": "Mobile clinic" }, { "id": 33, "xp": 33952, "nb": "Tursti til utsiktspunkt", "cost": 8000, "time": 39600, "en": "Lookout trail" }, { "id": 34, "xp": 36740, "nb": "Værskjul og regnværslek", "cost": 8400, "time": 43200, "en": "Rain shelter" }, { "id": 35, "xp": 39678, "nb": "Redningskaia", "cost": 9000, "time": 43200, "en": "Rescue dock" }, { "id": 36, "xp": 42770, "nb": "Lesestua", "cost": 8800, "time": 43200, "en": "Reading nook" }, { "id": 37, "xp": 46020, "nb": "Halsbåndverkstedet", "cost": 9200, "time": 46800, "en": "Collar studio" }, { "id": 38, "xp": 49432, "nb": "Kattekafé med besøksregler", "cost": 9600, "time": 46800, "en": "Cat café" }, { "id": 39, "xp": 53010, "nb": "Vennetunet", "cost": 10200, "time": 50400, "en": "Buddy courtyard" }, { "id": 40, "xp": 56758, "nb": "Strandstien", "cost": 12000, "time": 50400, "en": "Beach run" }, { "id": 41, "xp": 60680, "nb": "Teppeloftet", "cost": 10800, "time": 54000, "en": "Blanket loft" }, { "id": 42, "xp": 64780, "nb": "Spesialtilpasset lekepark", "cost": 11400, "time": 54000, "en": "Accessible playground" }, { "id": 43, "xp": 69062, "nb": "Dyreskolen", "cost": 12000, "time": 57600, "en": "Meet-the-pets hall" }, { "id": 44, "xp": 73530, "nb": "Sansesti i skumringen", "cost": 12600, "time": 57600, "en": "Twilight trail" }, { "id": 45, "xp": 78188, "nb": "Dyrescenen", "cost": 13500, "time": 64800, "en": "Paws on stage" }, { "id": 46, "xp": 83040, "nb": "Hjelpernes utekjøkken", "cost": 13200, "time": 64800, "en": "Helpers’ kitchen" }, { "id": 47, "xp": 88090, "nb": "Redningsbåthuset", "cost": 14000, "time": 72000, "en": "Rescue boathouse" }, { "id": 48, "xp": 93342, "nb": "Utsiktskennelen", "cost": 15000, "time": 72000, "en": "Garden kennels" }, { "id": 49, "xp": 98800, "nb": "Minneveggen", "cost": 16000, "time": 79200, "en": "Happy homes wall" }, { "id": 50, "xp": 104468, "nb": "Fyret som viser vei", "cost": 18000, "time": 86400, "en": "Homecoming lighthouse" }];
var __spreadArray = (this && this.__spreadArray) || function (to, from, pack) {
    if (pack || arguments.length === 2) for (var i = 0, l = from.length, ar; i < l; i++) {
        if (ar || !(i in from)) {
            if (!ar) ar = Array.prototype.slice.call(from, 0, i);
            ar[i] = from[i];
        }
    }
    return to.concat(ar || Array.prototype.slice.call(from));
};
// The daily work of the shelter: garden beds, workshops, storage, parcels, ferry, visitors, wishes,
// goals and badges. Everything is a pure function of the stored state and the server clock, so
// looking at the shelter never changes what a later action will find.
var has = function (o, k) { return Object.prototype.hasOwnProperty.call(o, k); };
// 32-bit multiplication, the same in every script engine.
var times = function (a, b) {
    return ((a & 65535) * b + ((((a >>> 16) * b) & 65535) << 16)) | 0;
};
// Same seed and same words always give the same number from 0 up to 1.
function dice(s) {
    var words = [];
    for (var _i = 1; _i < arguments.length; _i++) {
        words[_i - 1] = arguments[_i];
    }
    var h = 2166136261;
    var text = s.farm.seed + "|" + words.join("|");
    for (var i = 0; i < text.length; i++)
        h = times(h ^ text.charCodeAt(i), 16777619);
    h = times(h ^ (h >>> 15), 2246822507);
    h = times(h ^ (h >>> 13), 3266489909);
    return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}
function rush(left) {
    return left <= 0 ? 0 : Math.max(1, Math.ceil(Math.sqrt(left / 60) / 1.6));
}
function count(s, stat, n) {
    if (n === void 0) { n = 1; }
    var all = s.farm.stats;
    all[stat] = (all[stat] || 0) + n;
}
function barnRoom(s) {
    return 60 + 20 * s.farm.barn + 25 * ((s.house || 1) - 1);
}
function stored(s) {
    var n = 0;
    for (var k in s.farm.store)
        if (goodsData.goods[k].kind !== "special")
            n += s.farm.store[k];
    return n;
}
// Harvest needs room. Small thanks and refunds may go over, so nothing is ever lost.
function stock(s, k, n, force) {
    if (force === void 0) { force = false; }
    if (!force && n > 0 && stored(s) + n > barnRoom(s))
        throw Error("STORAGE");
    var left = (s.farm.store[k] || 0) + n;
    if (left < 0)
        throw Error("GOODS");
    if (left)
        s.farm.store[k] = left;
    else
        delete s.farm.store[k];
}
// Now and then a plank, a nail or a tin of paint turns up. They make the storage bigger.
function luck(s, what) {
    var f = s.farm;
    f.rolls = (f.rolls || 0) + 1;
    if (dice(s, "luck", f.rolls) > (themed(s, 6) ? 0.18 : 0.09))
        return;
    var k = ["plank", "nail", "paint"][Math.floor(dice(s, what, f.rolls) * 3)];
    stock(s, k, 1, true);
    f.found = { k: k, n: f.rolls };
}
// Experience grows slower than price, so late goods fill the purse and stories still carry the level.
function worth(sum) {
    return sum <= 20 ? sum : 20 * Math.pow(sum / 20, 0.5);
}
function fairPrice(value, n) {
    return Math.max(1, Math.floor((value * n * 4) / 10));
}
function bedLimit(lvl) {
    return Math.min(goodsData.beds.most, 3 + lvl);
}
function bedPrice(n) {
    return 15 + 12 * (n - goodsData.beds.start) * (n - goodsData.beds.start + 1);
}
// Where a new station would like to stand. More beds continue on the western side of the garden.
function wanted(id) {
    return id.charAt(0) === "f"
        ? groundData.beds[Number(id.slice(1))] || [-28, 4]
        : /^w_(dish|tank)/.test(id)
            ? [Number(id.slice(6)) - 5, 6]
            : groundData.stand[id.slice(2).replace(/[23]$/, "")] || [-16, 0];
}
// "oven2" is a second oven: it makes what the first one makes.
var baseOf = function (k) { return goodsData.posts[k].of || k; };
var starOf = function (w) { return w.star || 1; };
// Stars make a station quicker and roomier, and finer buildings lend it a hand.
function pace(s, k) {
    var help = 0;
    for (var _i = 0, _a = goodsData.help[baseOf(k)]; _i < _a.length; _i++) {
        var id = _a[_i];
        if (s.built[id])
            help += s.built[id] - 1;
    }
    return goodsData.star.speed[starOf(s.farm.posts[k]) - 1] * (1 - help / 100);
}
var slotsOf = function (w) {
    return w.slots + goodsData.star.slots[starOf(w) - 1];
};
var givesOf = function (k, w) {
    return goodsData.posts[k].amount + goodsData.star.more[starOf(w) - 1];
};
// The builders put up houses and improve stations. Everyone does one thing at a time.
function handsBusy(s) {
    var n = s.jobs.length;
    for (var k in s.farm ? s.farm.posts : {})
        if (s.farm.posts[k].up)
            n++;
    return n;
}
// How far a place has come, for the finer paints.
function stageOf(s, key) {
    if (/^w_(orders|barn)$/.test(key) || /^h[0-4]$/.test(key))
        return Math.min(5, 1 + Math.floor((s.house || 1) / 2));
    if (/^w_/.test(key))
        return has(s.farm.posts, key.slice(2))
            ? starOf(s.farm.posts[key.slice(2)])
            : 0;
    return has(s.built, key) ? s.built[key] : 0;
}
function stationSize(id) {
    var k = id.slice(2);
    if (id.charAt(0) === "f")
        return [2, 2];
    if (/^(dish|tank)/.test(k))
        return [1, 1];
    if (goodsData.fixed[k])
        return goodsData.fixed[k].slice(3);
    return [goodsData.posts[k].w, goodsData.posts[k].d];
}
function stations(s) {
    var list = ["w_orders", "w_barn"];
    for (var i = 0; i < s.farm.beds.length; i++)
        list.push("f" + i);
    for (var k in s.farm.posts)
        list.push("w_" + k);
    for (var k in s.bowls || {})
        list.push(k);
    return list;
}
// Every station has a place. A new one stands where the player asked, or on the nearest free ground.
function settleStations(s) {
    for (var _i = 0, _a = stations(s); _i < _a.length; _i++) {
        var id = _a[_i];
        if (!s.ground.spots[id]) {
            var want = wanted(id), size = stationSize(id);
            s.ground.spots[id] = freeSpot(s.ground, level(s.xp), size[0], size[1], want[0], want[1], s.cleared);
        }
    }
}
function farm(s, now) {
    if (!s.farm)
        s.farm = {
            seed: String(s.animal).split("/")[0],
            store: { carrot: 6 },
            beds: [0, 0, 0, 0],
            posts: { pot: { q: [], slots: 2, open: 0 } },
            barn: 0,
            stats: {},
            tickets: [],
            goal: { i: 0, from: 0 },
            badges: {},
            guests: [],
            guestAt: now + 60,
            guestNo: 0,
            rolls: 0,
        };
    var f = s.farm, lvl = level(s.xp);
    // Goals were added in between. Everyone goes on with the goal they had.
    if (f.goal.v !== 3) {
        var had = f.goal.v || 1;
        var left = f.goal.i, i = 0;
        if (left || Object.keys(f.stats).length)
            for (; i < goodsData.goals.length; i++)
                if (!(goodsData.goals[i].new >= had) && left-- === 0)
                    break;
        f.goal.i = i;
        f.goal.v = 3;
    }
    // A star that was being earned is there now.
    for (var k in f.posts) {
        var w = f.posts[k];
        if (w.up && w.up <= now) {
            delete w.up;
            w.star = starOf(w) + 1;
            award(s, 15 * w.star * w.star);
        }
    }
    settleStations(s);
    wild(s);
    // Parcels: more places on the board as the shelter grows.
    var places = Math.min(9, 3 + Math.floor(lvl / 3));
    while (f.tickets.length < places)
        f.tickets.push({ no: 0, ready: 0 });
    f.tickets.forEach(function (t, i) {
        if (!t.want && t.ready <= now)
            writeTicket(s, t, i, lvl);
    });
    // Visitors come every ten minutes and wait. Three at most, so nobody queues in vain.
    while (f.guests.length < 3 && f.guestAt <= now) {
        f.guests.push(writeGuest(s, f.guestNo++, lvl));
        f.guestAt = Math.max(f.guestAt + 600, now - 1200);
    }
    if (f.guests.length >= 3 && f.guestAt <= now)
        f.guestAt = now + 300;
    ferry(s, now, lvl);
    wishes(s, now, lvl);
    f.room = barnRoom(s);
    f.used = stored(s);
}
// What the player can make or gather right now.
function reachable(s, lvl) {
    return Object.keys(goodsData.goods).filter(function (k) {
        var g = goodsData.goods[k];
        if (g.kind === "special" || g.kind === "bought" || g.level > lvl)
            return false;
        if (g.from && !(s.farm.posts[g.from] && s.farm.posts[g.from].open !== -1))
            return false;
        for (var i in g.needs || {})
            if (goodsData.goods[i].level > lvl ||
                (goodsData.goods[i].from && !s.farm.posts[goodsData.goods[i].from]))
                return false;
        return true;
    });
}
function pickGoods(s, lvl, kinds) {
    var tag = [];
    for (var _i = 3; _i < arguments.length; _i++) {
        tag[_i - 3] = arguments[_i];
    }
    // Newer goods come up a little more often, so there is always a use for what just opened.
    var pool = reachable(s, lvl).sort(function (a, b) { return goodsData.goods[b].level - goodsData.goods[a].level; }), want = [];
    for (var i = 0; i < kinds && pool.length; i++) {
        var at = Math.floor(Math.pow(dice.apply(void 0, __spreadArray(__spreadArray([s], tag, false), [i], false)), 1.35) * pool.length), k = pool.splice(at, 1)[0], g = goodsData.goods[k], most = g.kind === "made"
            ? 1 + Math.min(3, Math.floor(lvl / 9))
            : 3 + Math.min(7, Math.floor(lvl / 4));
        want.push([k, 1 + Math.floor(dice.apply(void 0, __spreadArray(__spreadArray([s], tag, false), ["n", i], false)) * most)]);
    }
    return want;
}
var sumOf = function (want) {
    return want.reduce(function (t, w) { return t + goodsData.goods[w[0]].value * w[1]; }, 0);
};
function writeTicket(s, t, i, lvl) {
    var kinds = 1 + Math.floor(dice(s, "kinds", i, t.no) * (lvl < 3 ? 1 : lvl < 8 ? 2 : 3));
    t.want = pickGoods(s, lvl, kinds, "ticket", i, t.no);
    var sum = sumOf(t.want);
    t.coins = Math.round(sum * (1.15 + dice(s, "coins", i, t.no) * 0.3)) + 6;
    t.xp = Math.round(worth(sum) * 0.16) + 4;
    t.who = Math.floor(dice(s, "who", i, t.no) * 60);
}
function writeGuest(s, no, lvl) {
    var want = pickGoods(s, lvl, 1, "guest", no)[0], sum = sumOf([want]), all = goodsData.guests.length;
    // Never the same face twice at once.
    var who = Math.floor(dice(s, "face", no) * all);
    for (var i = 0; i < all; i++)
        if ((s.farm.guests || []).some(function (g) { return g.who === who; }))
            who = (who + 1) % all;
    return {
        no: no,
        who: who,
        want: want,
        coins: Math.round(sum * (1.0 + dice(s, "tip", no) * 0.7)) + 4,
        xp: Math.round(worth(sum) * 0.1) + 3,
    };
}
// The ferry docks from level 9. Ten hours to fill it, two hours until the next.
function ferry(s, now, lvl) {
    var f = s.farm;
    if (lvl < 9)
        return;
    if (!f.ferry)
        f.ferry = { no: 0, at: now, leave: 0 };
    var b = f.ferry;
    if (b.leave && b.leave <= now) {
        b.no++;
        b.at = Math.max(b.leave + 7200, now - 1);
        b.leave = 0;
        delete b.crates;
    }
    if (!b.leave && b.at <= now) {
        var kinds = lvl < 16 ? 2 : 3, want = pickGoods(s, lvl, kinds, "ferry", b.no);
        b.crates = [];
        want.forEach(function (w, i) {
            var n = 2 + Math.floor(dice(s, "crates", b.no, i) * 2);
            for (var j = 0; j < n; j++)
                b.crates.push({ g: w[0], n: w[1], done: false });
        });
        var sum = 0;
        for (var _i = 0, _a = b.crates; _i < _a.length; _i++) {
            var c = _a[_i];
            sum += goodsData.goods[c.g].value * c.n;
        }
        b.coins = Math.round(sum * 0.5) + 20;
        b.xp = Math.round(worth(sum) * 0.08) + 10;
        b.leave = now + 36000;
    }
}
// A few animals wish for something at a time, however many live here. Whoever has waited longest is next.
function wishes(s, now, lvl) {
    var all = (s.residents || []).slice();
    var open = all.filter(function (c) { return c.wish && !c.partner; }).length;
    all.sort(function (a, b) { return (a.wishAt || 0) - (b.wishAt || 0); });
    for (var _i = 0, all_1 = all; _i < all_1.length; _i++) {
        var c = all_1[_i];
        if (c.partner)
            delete c.wish;
        else if (!c.wish && open < 6 + Math.floor(lvl / 15)) {
            wishFor(s, c, now, lvl);
            open++;
        }
    }
}
// One wish at a time for each animal on the grounds. Never urgent, never a loss.
function wishFor(s, c, now, lvl) {
    c.wishes = c.wishes || 0;
    var cat = feline(c.caseNo), able = reachable(s, lvl), options = [];
    for (var k in goodsData.wishes) {
        var list = goodsData.wishes[k][cat ? "cat" : "dog"].filter(function (g) { return able.indexOf(g) >= 0; });
        if (["cuddle", "play"].indexOf(k) >= 0)
            options.push([k, ""]);
        else if (list.length)
            options.push([
                k,
                list[Math.floor(dice(s, "gift", c.caseNo, c.wishes) * list.length)],
            ], [k, list[list.length - 1]]);
    }
    var o = options[Math.floor(dice(s, "wish", c.caseNo, c.wishes) * options.length)];
    c.wish = { k: o[0], g: o[1], at: c.wishAt || now };
}
function care(s, caseNo, now) {
    for (var _i = 0, _a = s.residents || []; _i < _a.length; _i++) {
        var c = _a[_i];
        if (c.caseNo === caseNo) {
            if (!c.wish || c.wish.at > now)
                throw Error("WAIT");
            var w = goodsData.wishes[c.wish.k];
            var sum = 0;
            if (c.wish.g) {
                stock(s, c.wish.g, -1);
                sum = goodsData.goods[c.wish.g].value;
            }
            c.needs[w.need] = Math.min(100, c.needs[w.need] + w.gain);
            c.needs[3] = Math.min(100, c.needs[3] + 2);
            c.tended = c.evaluated = now;
            if (c.step === 9 && c.until > now)
                c.until -= sooner(c.until - now);
            award(s, 3 + Math.round(worth(sum) * 0.2));
            if (sum)
                credit(s, "care:" + c.animal + ":" + c.wishes, Math.round(sum * 0.9) + 2, now);
            count(s, "care");
            count(s, "wish:" + c.wish.k);
            luck(s, "care");
            c.wishes++;
            c.wishAt = now + w.wait;
            delete c.wish;
            return;
        }
    }
    throw Error("ACTION");
}
function goalStat(s, stat) {
    var f = s.farm, part = stat.split(":");
    if (part[0] === "built") {
        if (part[1])
            return s.built[part[1]] ? 1 : 0;
        return Object.keys(s.built).length;
    }
    if (part[0] === "own")
        return f.posts[part[1]] ? 1 : 0;
    if (stat === "beds")
        return f.beds.length;
    if (stat === "barn")
        return f.barn;
    if (stat === "level")
        return level(s.xp);
    if (stat === "works")
        return Object.keys(f.posts).filter(function (k) { return goodsData.posts[k].makes && !goodsData.posts[k].of; }).length;
    if (stat === "stars")
        return Object.keys(f.posts).reduce(function (n, k) { return n + starOf(f.posts[k]) - 1; }, 0);
    if (stat === "twins")
        return Object.keys(f.posts).filter(function (k) { return goodsData.posts[k].of; }).length;
    if (stat === "painted")
        return Object.keys(s.looks || {}).length;
    if (stat === "tier3")
        return Object.keys(s.built).filter(function (k) { return s.built[k] >= 3; }).length;
    if (stat === "maps")
        return (s.maps || ["fjord"]).length;
    if (stat === "house")
        return s.house - 1;
    if (stat === "toys")
        return Object.keys(s.toys).length;
    if (stat === "clear")
        return Object.keys(s.cleared).length;
    return f.stats[stat] || 0;
}
// States are read as they are; everything that is counted starts when the goal appears.
function goalNow(s) {
    var g = goodsData.goals[s.farm.goal.i];
    if (!g)
        return null;
    var fixed = /^(built|own|beds|barn|level|works|stars|twins|painted|tier3|maps|house|toys|clear|dig|litter|mix|grown)/.test(g.stat);
    var got = goalStat(s, g.stat) - (fixed ? 0 : s.farm.goal.from);
    return { need: g.n, got: Math.min(g.n, got) };
}
function shelterAction(s, a, now) {
    var p = a.split(":"), f = s.farm, lvl = level(s.xp), list = function () {
        return (p[2] || "none")
            .split(",")
            .map(Number)
            .filter(function (n, i, all) { return all.indexOf(n) === i; });
    };
    if (p[0] === "sow") {
        var g = has(goodsData.goods, p[1]) ? goodsData.goods[p[1]] : null;
        if (!g || g.kind !== "crop")
            throw Error("ACTION");
        if (g.level > lvl)
            throw Error("LOCKED");
        var beds = list();
        for (var _i = 0, beds_1 = beds; _i < beds_1.length; _i++) {
            var i = beds_1[_i];
            if (f.beds[i] !== 0)
                throw Error("BUSY");
        }
        credit(s, "sow:" + p[1] + ":" + s.revision, -g.cost * beds.length, now);
        for (var _a = 0, beds_2 = beds; _a < beds_2.length; _a++) {
            var i = beds_2[_a];
            f.beds[i] = { g: p[1], at: now, end: now + g.time };
        }
        count(s, "sow", beds.length);
    }
    else if (p[0] === "sprinkle") {
        // Once for each crop the can takes a tenth off the time it needs.
        var some = 0;
        for (var _b = 0, _c = list(); _b < _c.length; _b++) {
            var i = _c[_b];
            var b = f.beds[i];
            if (!b || b.end <= now || b.w)
                continue;
            b.w = 1;
            b.end = Math.max(now, b.end - Math.round((b.end - b.at) * 0.1));
            some++;
        }
        if (!some)
            throw Error("WAIT");
        count(s, "sprinkle", some);
    }
    else if (p[0] === "reap") {
        var some = 0;
        for (var _d = 0, _e = list(); _d < _e.length; _d++) {
            var i = _e[_d];
            var b = f.beds[i];
            if (!b || b.end > now)
                continue;
            if (stored(s) + 2 > barnRoom(s)) {
                if (!some)
                    throw Error("STORAGE");
                break;
            }
            stock(s, b.g, 2);
            f.beds[i] = 0;
            award(s, Math.max(1, Math.round(worth(goodsData.goods[b.g].value) * 0.16)));
            count(s, "reap", 2);
            count(s, "reap:" + b.g, 2);
            luck(s, "reap");
            some++;
        }
        if (!some)
            throw Error("WAIT");
    }
    else if (p[0] === "make") {
        var g = has(goodsData.goods, p[1]) ? goodsData.goods[p[1]] : null, 
        // make:<thing>[:<station>]
        at = p[2] || (g ? g.from : ""), w = g && g.kind === "made" && has(f.posts, at) && baseOf(at) === g.from
            ? f.posts[at]
            : null;
        if (!g || !w || g.level > lvl || w.open > now)
            throw Error("LOCKED");
        if (w.q.filter(function (j) { return j.end > now; }).length >= slotsOf(w) ||
            w.q.length >= slotsOf(w) + 6)
            throw Error("QUEUE");
        for (var k in g.needs)
            stock(s, k, -g.needs[k]);
        var last = w.q.length ? w.q[w.q.length - 1].end : 0, start = Math.max(now, last);
        w.q.push({
            g: p[1],
            at: start,
            end: start + Math.round(g.time * pace(s, at)),
        });
    }
    else if (p[0] === "take") {
        var w = has(f.posts, p[1]) ? f.posts[p[1]] : null, post = goodsData.posts[p[1]];
        if (!w)
            throw Error("ACTION");
        if (post.gives) {
            if (w.next > now)
                throw Error("WAIT");
            var n = givesOf(p[1], w);
            stock(s, post.gives, n);
            w.next = now + Math.round(post.every * pace(s, p[1]));
            award(s, 1 + Math.round(worth(goodsData.goods[post.gives].value * n) * 0.1));
            count(s, "take", n);
            count(s, "take:" + post.gives, n);
            luck(s, "take");
        }
        else {
            var done = w.q.filter(function (j) { return j.end <= now; });
            if (!done.length)
                throw Error("WAIT");
            var some = 0;
            for (var _f = 0, done_1 = done; _f < done_1.length; _f++) {
                var j = done_1[_f];
                if (stored(s) + 1 > barnRoom(s))
                    break;
                stock(s, j.g, 1);
                w.q.splice(w.q.indexOf(j), 1);
                award(s, (1 + Math.round(worth(goodsData.goods[j.g].value) * 0.12)) *
                    (themed(s, 5) ? 2 : 1));
                count(s, "make");
                count(s, "make:" + j.g);
                luck(s, "make");
                some++;
            }
            if (!some)
                throw Error("STORAGE");
        }
    }
    else if (p[0] === "newbed") {
        if (f.beds.length >= bedLimit(lvl))
            throw Error("LOCKED");
        var cost = bedPrice(f.beds.length);
        if (Number(p[1]) !== cost)
            throw Error("PRICE");
        credit(s, "bed:" + f.beds.length, -cost, now);
        place(s, "f" + f.beds.length, p.slice(2));
        f.beds.push(0);
    }
    else if (p[0] === "station") {
        var post = has(goodsData.posts, p[1]) ? goodsData.posts[p[1]] : null;
        if (!post || f.posts[p[1]])
            throw Error("ACTION");
        if (lvl < post.level)
            throw Error("LOCKED");
        if (Number(p[2]) !== post.cost)
            throw Error("PRICE");
        credit(s, "station:" + p[1], -post.cost, now);
        place(s, "w_" + p[1], p.slice(3));
        f.posts[p[1]] = post.gives
            ? { next: now }
            : { q: [], slots: 2, open: now + post.time };
    }
    else if (p[0] === "star") {
        // star:<station>:<price>
        var w = has(f.posts, p[1]) ? f.posts[p[1]] : null, next = w ? goodsData.posts[p[1]].stars[starOf(w) - 1] : null;
        if (!next || w.up)
            throw Error("ACTION");
        if (lvl < next[0] || w.open > now)
            throw Error("LOCKED");
        if (handsBusy(s) >= crew(s))
            throw Error("CREW");
        if (Number(p[2]) !== next[1])
            throw Error("PRICE");
        credit(s, "star:" + p[1] + ":" + (starOf(w) + 1), -next[1], now);
        w.up = now + next[2];
        // For the bar on the sign; the length never changes while they work.
        w.upAt = now;
    }
    else if (p[0] === "style") {
        // style:<place>:<walls>:<roof>:<garden, seaside or hotel>
        var y = goodsData.style, pick_1 = [Number(p[2]), Number(p[3]), Number(p[4])], stage_1 = stageOf(s, p[1]);
        if (!stage_1)
            throw Error("ACTION");
        [y.walls, y.roofs, y.kits].forEach(function (list, i) {
            var it = pick_1[i] % 1 === 0 ? list[pick_1[i]] : null;
            if (!it)
                throw Error("ACTION");
            if ((it[3] || 1) > stage_1)
                throw Error("LOCKED");
        });
        var old = (s.looks || {})[p[1]] || [0, 0, 0];
        if (old.join() === pick_1.join())
            throw Error("ACTION");
        credit(s, "style:" + p[1], -(y.price[0] + y.price[1] * lvl), now);
        if (!s.looks)
            s.looks = {};
        if (pick_1.join() === "0,0,0")
            delete s.looks[p[1]];
        else
            s.looks[p[1]] = pick_1;
    }
    else if (p[0] === "slot") {
        var w = has(f.posts, p[1]) ? f.posts[p[1]] : null;
        if (!w || !w.q || w.slots >= 6)
            throw Error("ACTION");
        // Lasts for good, so it costs more than hurrying once.
        pay(s, 6 * (w.slots - 1), Number(p[2]));
        w.slots++;
    }
    else if (p[0] === "barn") {
        var n = 1 + Math.floor(f.barn / 2);
        if (f.barn >= 40)
            throw Error("LOCKED");
        var missing = 0;
        for (var _g = 0, _h = ["plank", "nail", "paint"]; _g < _h.length; _g++) {
            var k = _h[_g];
            missing += Math.max(0, n - (f.store[k] || 0));
        }
        pay(s, missing * 2, Number(p[1]));
        for (var _j = 0, _k = ["plank", "nail", "paint"]; _j < _k.length; _j++) {
            var k = _k[_j];
            stock(s, k, -Math.min(n, f.store[k] || 0));
        }
        f.barn++;
    }
    else if (p[0] === "sell") {
        // Village fair: anything left over can go, for much less than a parcel pays.
        var g = has(goodsData.goods, p[1]) ? goodsData.goods[p[1]] : null, n = Number(p[2]);
        if (!g || g.kind === "special" || !(n >= 1) || n % 1)
            throw Error("ACTION");
        stock(s, p[1], -n);
        var coins = fairPrice(g.value, n);
        credit(s, "sell:" + p[1] + ":" + s.revision, coins, now);
        count(s, "earned", coins);
    }
    else if (p[0] === "parcel" || p[0] === "pass") {
        var t = f.tickets[Number(p[1])];
        if (!t || !t.want)
            throw Error("WAIT");
        if (p[0] === "parcel") {
            for (var _l = 0, _m = t.want; _l < _m.length; _l++) {
                var w = _m[_l];
                stock(s, w[0], -w[1]);
            }
            var coins = Math.round(t.coins * (themed(s, 0) ? 1.25 : 1));
            credit(s, "parcel:" + p[1] + ":" + t.no, coins, now);
            award(s, t.xp);
            count(s, "ticket");
            count(s, "earned", coins);
            luck(s, "parcel");
        }
        delete t.want;
        t.no++;
        t.ready = now + (p[0] === "parcel" ? 90 : 900);
    }
    else if (p[0] === "guest" || p[0] === "sorry") {
        var i = f.guests.map(function (g) { return g.no; }).indexOf(Number(p[1]));
        if (i < 0)
            throw Error("ACTION");
        var g = f.guests[i];
        if (p[0] === "guest") {
            stock(s, g.want[0], -g.want[1]);
            credit(s, "guest:" + g.no, g.coins, now);
            award(s, g.xp);
            count(s, "guest");
            count(s, "earned", g.coins);
            luck(s, "guest");
        }
        f.guests.splice(i, 1);
        f.guestAt = Math.max(f.guestAt, now + 240);
    }
    else if (p[0] === "crate") {
        var b = f.ferry, c = b && b.leave > now && b.crates ? b.crates[Number(p[1])] : null;
        if (!c || c.done)
            throw Error("ACTION");
        stock(s, c.g, -c.n);
        c.done = true;
        var sum = goodsData.goods[c.g].value * c.n;
        credit(s, "crate:" + b.no + ":" + p[1], Math.round((Math.round(sum * 0.9) + 2) * (themed(s, 3) ? 1.25 : 1)), now);
        award(s, Math.round(worth(sum) * 0.14) + 2);
        count(s, "crate");
    }
    else if (p[0] === "sail") {
        var b = f.ferry;
        if (!b || !b.crates || !b.leave || b.leave <= now)
            throw Error("ACTION");
        if (b.crates.every(function (c) { return c.done; })) {
            credit(s, "ferry:" + b.no, b.coins, now);
            award(s, b.xp);
            // First full sailing, then one for each set of three. Partial departures never advance it.
            if ((f.stats.ferry || 0) % 3 === 0)
                s.gems += 1;
            count(s, "ferry");
            count(s, "earned", b.coins);
            luck(s, "ferry");
            stock(s, ["plank", "nail", "paint"][b.no % 3], 1, true);
        }
        b.leave = now;
    }
    else if (p[0] === "care")
        care(s, Number(p[1]), now);
    else if (p[0] === "goal") {
        var g = goodsData.goals[f.goal.i], at = goalNow(s);
        if (!g || !at || Number(p[1]) !== f.goal.i || at.got < at.need)
            throw Error("TASK");
        credit(s, "goal:" + f.goal.i, g.coins, now);
        s.gems += g.gems;
        award(s, g.xp);
        f.goal.i++;
        var next = goodsData.goals[f.goal.i];
        f.goal.from = next ? goalStat(s, next.stat) : 0;
    }
    else if (p[0] === "badge") {
        // The number itself is the key: 0, 00 and 0.0 are the same badge, and it is only given once.
        var n = Number(p[1]), b = goodsData.badges[n], got = f.badges[n] || 0;
        if (!b || got >= 3 || goalStat(s, b.stat) < b.n[got])
            throw Error("TASK");
        f.badges[n] = got + 1;
        s.gems += [1, 1, 2][got];
        award(s, [15, 80, 300][got]);
    }
    else if (p[0] === "rush") {
        var cost = Number(p[3]);
        var left = 0;
        if (p[1] === "bed") {
            var b = f.beds[Number(p[2])];
            if (!b)
                throw Error("ACTION");
            left = b.end - now;
            hurry(s, rush(left), cost);
            b.end = Math.min(b.end, now);
        }
        else if (p[1] === "work") {
            var w = has(f.posts, p[2]) ? f.posts[p[2]] : null;
            if (!w)
                throw Error("ACTION");
            if (w.next) {
                hurry(s, rush(w.next - now), cost);
                w.next = Math.min(w.next, now);
            }
            else if (w.open > now) {
                hurry(s, rush(w.open - now), cost);
                w.open = now;
            }
            else {
                var j = w.q.filter(function (q) { return q.end > now; })[0];
                if (!j)
                    throw Error("ACTION");
                left = j.end - now;
                hurry(s, rush(left), cost);
                for (var _o = 0, _p = w.q; _o < _p.length; _o++) {
                    var q = _p[_o];
                    if (q.end > now) {
                        q.end -= left;
                        q.at -= left;
                    }
                }
            }
        }
        else if (p[1] === "star") {
            var w = has(f.posts, p[2]) ? f.posts[p[2]] : null;
            if (!w || !w.up)
                throw Error("ACTION");
            // The same price as for any other building work.
            hurry(s, price(w.up - now), cost);
            w.up = now;
            farm(s, now);
        }
        else if (p[1] === "parcel") {
            var t = f.tickets[Number(p[2])];
            if (!t || t.want)
                throw Error("ACTION");
            hurry(s, rush(t.ready - now), cost);
            t.ready = now;
        }
        else if (p[1] === "nest") {
            var x = s.nests.filter(function (n) { return n.no === Number(p[2]); })[0];
            if (!x)
                throw Error("ACTION");
            left = (x.pups ? x.out : x.due) - now;
            if (left <= 0)
                throw Error("ACTION");
            hurry(s, rush(left), cost);
            if (x.pups) {
                x.out = now;
                // They really are eight weeks old when they move out.
                x.due = Math.min(x.due, now - lifeData.nest.nurse);
            }
            else
                x.due = now;
        }
        else if (p[1] === "ferry") {
            if (!f.ferry || f.ferry.leave)
                throw Error("ACTION");
            hurry(s, rush(f.ferry.at - now), cost);
            f.ferry.at = now;
        }
        else
            throw Error("ACTION");
    }
    else
        return false;
    return true;
}
// Skipping a wait. During the guided start a few of them are free.
function hurry(s, price, confirmed) {
    if (!gratis(s, confirmed))
        pay(s, price, confirmed);
}
// The price falls every second, so the player never pays more than they confirmed.
function pay(s, price, confirmed) {
    if (!(price <= confirmed) || price > s.gems)
        throw Error("PRICE");
    s.gems -= price;
}
function place(s, id, at) {
    var size = stationSize(id), lvl = level(s.xp);
    if (at.length < 2) {
        var want = wanted(id);
        s.ground.spots[id] = freeSpot(s.ground, lvl, size[0], size[1], want[0], want[1], s.cleared);
        return;
    }
    var spot = [Number(at[0]), Number(at[1]), Number(at[2] || 0)], spots = {};
    for (var k in s.ground.spots)
        spots[k] = s.ground.spots[k];
    spots[id] = spot;
    var bad = groundError({ spots: spots, decor: s.ground.decor }, lvl, s.cleared);
    if (bad)
        throw Error(bad);
    s.ground.spots = spots;
}
function begin(id) {
    return {
        schema_version: 1,
        revision: 0,
        animal: id,
        step: 0,
        choice: "",
        coins: 650,
        gems: 15,
        xp: 0,
        rep: 0,
        clues: [],
        needs: [50, 40, 45, 40, 50, 50],
        album: [],
        ledger: [],
        jobs: [],
        built: {},
        history: [],
        caseNo: 0,
        breedFrom: 0,
        wideFrom: 0,
        paid: 0,
        tour: 0,
    };
}
function quality(n) {
    return ((25 * n[0] + 15 * n[1] + 10 * n[2] + 20 * n[3] + 15 * n[4] + 15 * n[5]) /
        100);
}
function fit(v) {
    return (30 * v[0] + 25 * v[1] + 20 * v[2] + 15 * v[3] + 10 * v[4]) / 100;
}
function chance(q, f, k) {
    return Math.min(0.9, Math.max(0.35, 0.2 + 0.007 * (0.45 * q + 0.45 * f + 0.1 * k)));
}
function payout(q, f) {
    return 105 + Math.floor(0.6 * q) + Math.floor(0.4 * f);
}
function price(t) {
    return t <= 60 ? 0 : Math.ceil(2 * Math.sqrt((t - 60) / 60));
}
// Experience needed for a level. The first fifty are the table in data.ts; the same curve goes on.
var topLevel = 120;
function xpAt(l) {
    var n = l - 1;
    return 100 * n + 10 * n * (n - 1) + (n * (n - 1) * (2 * n - 1)) / 3;
}
function level(xp) {
    var i = 1;
    while (i < topLevel && xpAt(i + 1) <= xp)
        i++;
    return i;
}
function eligible(s, f) {
    var n = s.needs;
    return (s.owner &&
        s.vet &&
        s.plan &&
        !s.emergency &&
        n[0] >= 75 &&
        Math.min(n[1], n[2], n[3], n[4]) >= 60 &&
        f.allowed &&
        f.safe &&
        !f.allergy &&
        f.capacity >= s.count &&
        f.together &&
        f.support &&
        fit(f.ratings) >= 70);
}
function family(i) {
    return {
        allowed: true,
        safe: true,
        allergy: false,
        capacity: 4,
        together: true,
        support: true,
        ratings: i === 0 ? [100, 80, 90, 80, 100] : [80, 90, 80, 90, 80],
    };
}
function draw(s, now, random) {
    var home = family(0);
    if (!eligible(s, home))
        throw Error("SAFETY");
    // The fourth visit always ends with an offer. Saves from before had animals that came back and were stuck here.
    if (s.round >= 4 && !s.offered)
        s.round = 3;
    while (s.round < 4 && now >= s.next && !s.offered) {
        s.round++;
        s.next += 1200 - effect(s, "visit");
        s.offered =
            s.caseNo % 10 === 3 ||
                s.caseNo === 0 ||
                s.round === 4 ||
                random() <
                    chance(quality(s.needs), fit(home.ratings), (s.clues.length * 100) / 3);
    }
}
function credit(s, key, delta, now) {
    // "gem:<price>:<action>" pays any coin price with diamonds instead.
    if (s.swap !== undefined && delta < 0) {
        pay(s, inGems(-delta), s.swap);
        s.swap = 0;
        return;
    }
    if (s.coins + delta < 0)
        throw Error("FUNDS");
    s.ledger.push({
        key: key,
        delta: delta,
        opening: s.coins,
        closing: s.coins + delta,
        at: now,
    });
    s.coins += delta;
    earned(s, key, delta);
    // The newest entries are enough to explain a balance; older ones would only slow the save down.
    if (s.ledger.length > 240)
        s.ledger.splice(0, s.ledger.length - 200);
}
// Everything the shelter has brought in since it opened, for the list everybody can see. Money that only comes back, and
// goods that were bought to be sold again, are not earned.
function earned(s, key, delta) {
    var what = key.split(":")[0];
    if (delta > 0 ? what === "refund" || what === "wageback" : what !== "grocer" && what !== "family")
        return;
    s.gained = Math.max(0, (s.gained || 0) + delta);
}
function award(s, xp) {
    var before = level(s.xp);
    s.xp += xp;
    var after = level(s.xp);
    for (var i = before + 1; i <= after; i++) {
        if (i % 5 === 0)
            s.gems += 1;
        var gift = groundData.gifts[i];
        if (gift && s.items)
            s.items[gift] = (s.items[gift] || 0) + 1;
    }
}
function observe(s, key, now) {
    var card = key === "comfort"
        ? s.caseNo % 40
        : key === "rest"
            ? s.care === "bed"
                ? 40
                : 41
            : 42 + (s.caseNo % 8);
    s.clues.push({ key: key, card: card, at: now, step: s.step });
    award(s, 5);
}
function settle(s, now) {
    var f = family(s.home);
    if (s.mine || !eligible(s, f) || !s.offered)
        throw Error("SAFETY");
    var q = quality(s.needs), score = fit(f.ratings), kind = kindOf(s.caseNo, s.home), 
    // A memory book is a quiet ending. No coins, XP, diamonds, reputation or badges.
    quiet = kind === "memory", chosen = s.suitors ? s.suitors[s.home] : null, money = quiet
        ? 0
        : chosen
            ? Math.round(payout(q, fit(family(0).ratings)) * s.count * rateOf(s, chosen))
            : payout(q, score) * s.count;
    if (!quiet) {
        credit(s, "home:" + s.animal, money, now);
        award(s, 55);
        s.rep += 2 + (score >= 85 ? 1 : 0);
        if (kind === "foster")
            s.rep += effect(s, "foster");
        if (feline(s.caseNo))
            s.rep += effect(s, "catrep");
    }
    var day = Math.floor(now / 86400);
    if (s.day !== day) {
        s.day = day;
        s.dailyGems = 0;
    }
    var placed = s.album.filter(function (r) { return r.kind !== "memory" && r.kind !== "mine"; }).length + 1;
    if (!quiet && effect(s, "mastery")) {
        s.mastery = (s.mastery || 0) + 1;
        s.marks = Math.floor(s.mastery / 10);
    }
    if (!quiet && placed % 5 === 0 && s.dailyGems < 1) {
        s.gems++;
        s.dailyGems++;
    }
    if (s.farm) {
        count(s, "home");
        count(s, feline(s.caseNo) ? "homecat" : "homedog");
        count(s, "earned", money);
    }
    s.album.push(__assign(__assign({ name: s.life ? s.life.name : "" }, (s.born
        ? { born: { b: s.born.b, mix: s.born.mix, coat: s.born.coat, tint: s.born.tint || 0 } }
        : {})), { animal: s.animal, index: s.caseNo, kind: kind, clues: s.clues, familyIndex: (s.caseNo * 2 + s.home) % 60, home: s.home, q: q, f: score, paid: s.paid, money: money, care: s.care, food: s.food, species: feline(s.caseNo) ? "cat" : "dog", choice: s.choice, at: now, send: now + (s.caseNo === 0 ? 0 : 86400), later: now + 604800, read: false }));
    if (chosen) {
        var c = {};
        for (var _i = 0, caseFields_2 = caseFields; _i < caseFields_2.length; _i++) {
            var k = caseFields_2[_i];
            if (s[k] !== undefined)
                c[k] = s[k];
        }
        delete c.suitors;
        c.home = 0;
        moved(s, chosen, s.album[s.album.length - 1], c, now);
        homeHeart(s, chosen, s.suitors, [c], payout(q, fit(family(0).ratings)) * s.count, now);
    }
}
// Each helper builds one thing at a time, all at once if there are enough of them.
function construction(s, a, now) {
    var parts = a.split(":"), id = Number(parts[1]);
    if (parts[0] === "build") {
        var r = levels[id - 1], tier = (s.built[id] || 0) + 1;
        if (!r ||
            !r.cost ||
            tier > 6 ||
            s.jobs.some(function (j) { return j.id === id; }) ||
            level(s.xp) < tierLevel(id, tier))
            throw Error("LOCKED");
        if (houseFor(id, tier) > (s.house || 1))
            throw Error("HOUSE");
        if (handsBusy(s) >= crew(s))
            throw Error("CREW");
        var cost = buildCost(id, tier);
        credit(s, "build:" + id + ":" + tier, -cost, now);
        s.jobs.push({
            id: id,
            tier: tier,
            // What was paid in coins. A building bought with diamonds gives nothing back.
            cost: s.swap === undefined ? cost : 0,
            start: now,
            end: now + buildTime(id, tier),
            version: 2,
        });
    }
    else if (parts[0] === "cancel" && s.jobs.length) {
        var at = parts[1]
            ? s.jobs.map(function (j) { return j.id; }).indexOf(id)
            : s.jobs.length - 1, last = s.jobs.splice(at, 1)[0];
        if (at < 0 || !last)
            throw Error("JOB");
        if (last.cost)
            credit(s, "refund:" + last.id, now < last.start ? last.cost : Math.floor(last.cost / 2), now);
    }
    else if (parts[0] === "finish" && s.jobs.length) {
        // finish:<most diamonds>[:<building>]. Without a building: the one that is done first.
        var want_1 = parts[2], job = s.jobs
            .filter(function (j) { return want_1 === undefined || j.id === Number(want_1); })
            .sort(function (x, y) { return x.end - y.end; })[0];
        if (!job)
            throw Error("JOB");
        if (!gratis(s, id))
            pay(s, price(job.end - now), id);
        if (job.id)
            s.built[job.id] = job.tier;
        else {
            s.house = job.tier;
            award(s, 40 * job.tier * job.tier);
        }
        s.jobs.splice(s.jobs.indexOf(job), 1);
        transfer(s);
    }
    else
        throw Error("JOB");
}
var steps = [
    ["sit", "rug"],
    ["blanket"],
    ["id"],
    ["exam"],
    ["vet"],
    ["dry"],
    ["bowl", "meal"],
    ["bed", "nest"],
    ["corner"],
    ["ready"],
    ["play"],
    ["ask"],
    ["left", "right"],
    ["confirm"],
    ["post"],
    ["next"],
];
// A new friend settles in before the first game. Minutes for the first ones, so a new player sees how a story ends.
// Later it takes days to get to know somebody, and longer the more places there are: a big shelter is a full one.
// When the houses fill up, families come sooner (roomSoon). Never for sale: no diamonds for trust.
var stayFrom = 8;
function rest(s) {
    var n = s.caseNo;
    if (n === 0)
        return 15;
    if (n <= stayFrom)
        return Math.min(14400, 600 * (n - 1));
    var total = capacity(s), places = total.dog + total.cat + total.any;
    // Up to a day for each place, four weeks at most. Some charm a family within days, others live here for weeks.
    return Math.round(86400 *
        Math.min(28, places) *
        (0.1 + 0.9 * (s.farm ? dice(s, "stay", n) : 0.5)));
}
// Every fulfilled wish makes it a fifth shorter, half an hour at most.
function sooner(left) {
    return Math.min(1800, Math.ceil(left / 5));
}
// Whoever has welcomed ten animals knows how it is done. After that Daria and the crew can do the check-in: the same
// papers, examination, vaccine, bath, meal and bed. Only the player learns from doing it, so it gives no experience.
var crewFrom = 10;
function welcome(s, now) {
    if (s.album.length + (s.residents || []).filter(function (c) { return !c.mine; }).length < crewFrom)
        throw Error("LOCKED");
    intake(s, now);
    // The health card first, so that the vaccine is written down.
    s.life = newLife(s, s.caseNo, now);
    var xp = s.xp, gems = s.gems;
    while (s.step < 9)
        change(s, steps[s.step][0], now);
    s.xp = xp;
    s.gems = gems;
    park(s);
}
function change(s, a, now) {
    if (/^mine:[0-9]+$/.test(a) && s.farm) {
        adoptHere(s, Number(a.slice(5)), now);
        return;
    }
    if (a.indexOf("gem:") === 0) {
        var most = Number(a.split(":")[1]);
        if (!(most >= 1) || s.swap !== undefined)
            throw Error("PRICE");
        // Everything that is bought once, and haircuts. Care packages, seeds, food and wages stay in coins.
        var inner = a.split(":").slice(2).join(":");
        if (!/^(build|house|star|style|station|newbed|get|map|buytoy|buywear|robe|hire|newbowl|clear|trip|clip):/.test(inner))
            throw Error("ACTION");
        s.swap = most;
        try {
            change(s, inner, now);
            if (s.swap !== 0)
                throw Error("PRICE");
        }
        finally {
            delete s.swap;
        }
        return;
    }
    // Daily work is possible at any time after the first minutes, whatever else is going on.
    if ((s.step === 15 || s.caseNo > 0) && s.farm && shelterAction(s, a, now))
        return;
    if ((s.step === 15 || s.caseNo > 0) && s.bowls && lifeAction(s, a, now))
        return;
    if ((s.step === 15 || s.caseNo > 0) && s.nests && dayAction(s, a, now))
        return;
    if ((s.step === 15 || s.caseNo > 0) && s.farm && robeAction(s, a, now))
        return;
    if ((s.step === 15 || s.caseNo > 0) && s.ground && tourAction(s, a, now))
        return;
    if (s.step === 15 && a.indexOf("ground:") === 0) {
        saveGround(s, a.slice(7), now);
        return;
    }
    if ((s.step === 15 || s.caseNo > 0) && s.farm && homeAction(s, a, now))
        return;
    if ((s.step === 15 || s.caseNo > 0) && s.ground && siteAction(s, a, now))
        return;
    if ((s.step === 15 || s.caseNo > 0) && s.farm && heartAction(s, a, now))
        return;
    if (s.step === 15 && a.indexOf("clear:") === 0) {
        clearWild(s, a, now);
        return;
    }
    if (s.step === 15 && a.indexOf("get:") === 0) {
        buyItem(s, a, now);
        return;
    }
    if (s.step === 15 && a.indexOf("map:") === 0) {
        chooseIsland(s, a, now);
        return;
    }
    if (level(s.xp) >= 2 && (a === "daily" || a === "weekly")) {
        quest(s, now, a);
        return;
    }
    if (s.step === 15 && a.indexOf("buy:") === 0) {
        var pair = a.split(":");
        if (pair[1] !== "bow")
            throw Error("LOCKED");
        purchase(s, pair[1], Number(pair[2]));
        s.wearing = true;
        return;
    }
    if (a === "toggle" && s.owned && s.owned.indexOf("bow") >= 0) {
        s.wearing = !s.wearing;
        return;
    }
    if (a === "skip" && s.caseNo === 0 && s.step < 15) {
        while (s.step < 15) {
            if (s.step === 9)
                s.until = now;
            change(s, steps[s.step][0], now);
        }
        return;
    }
    if (s.step === 15 && /^(offer|swap):[0-9]+$/.test(a)) {
        offerAction(s, a, now);
        return;
    }
    if (/^collar:[0-5]$/.test(a)) {
        if (!effect(s, "collar"))
            throw Error("LOCKED");
        s.collar = Number(a.slice(7));
        return;
    }
    if (a.indexOf("read:") === 0) {
        var letter = s.album[Number(a.slice(5))];
        if (!letter || letter.read || now < letter.send)
            throw Error("MAIL");
        letter.read = true;
        if (s.farm)
            count(s, "letters");
        if (letter.kind !== "memory")
            s.rep += 1 + effect(s, "mail");
        // A letter from somebody who lives well warms the heart.
        if (letter.match >= 75)
            hearts(s, 1, "letter", now, letter.index);
        return;
    }
    if (s.step === 15 && /^(build|finish|cancel):/.test(a)) {
        construction(s, a, now);
        return;
    }
    if (s.step === 13 && a === "back") {
        s.step = 12;
        return;
    }
    if (s.step === 15 && tripAction(s, a, now))
        return;
    if (s.step === 15 && /^den:[0-9]+:(-1|[0-9]+)$/.test(a)) {
        var _a = a.split(":").map(Number), id_1 = _a[1], index = _a[2];
        var c = (s.residents || []).filter(function (r) { return r.caseNo === id_1 && !r.partner; })[0];
        if (!c)
            throw Error("ACTION");
        if (index === -1) {
            delete c.den;
            return;
        }
        var t = s.ground.decor[index];
        var h = t && has(lifeData.homes, t[0]) && lifeData.homes[t[0]];
        if (!h || !suits(c, h[0]) || siteAt(s, t[1], t[2]))
            throw Error("ITEM");
        var used = heads(id_1);
        for (var _i = 0, _b = s.residents; _i < _b.length; _i++) {
            var other = _b[_i];
            if (other !== c && other.den && other.den[1] === t[1] && other.den[2] === t[2])
                used += heads(other.caseNo);
        }
        if (used > h[1])
            throw Error("FULL");
        c.den = t.slice(0, 3);
        return;
    }
    if (s.step === 15 && a === "welcome") {
        welcome(s, now);
        return;
    }
    if (a === "harbor") {
        park(s);
        return;
    }
    if (a === "tend") {
        tend(s, now);
        return;
    }
    if (s.step === 15 && /^open:[0-9]+$/.test(a)) {
        resume(s, Number(a.slice(5)));
        return;
    }
    if (steps[s.step].indexOf(a) < 0)
        throw Error("ACTION");
    evaluate(s, now);
    var n = s.needs;
    switch (s.step) {
        case 0:
            s.choice = a;
            n[3] += 12;
            break;
        case 1:
            s.count = heads(s.caseNo);
            observe(s, "comfort", now);
            break;
        case 2:
            s.owner = true;
            break;
        case 3:
            s.exam = now;
            break;
        case 4:
            s.vet = true;
            n[0] = 84;
            improve(s, 0, 0);
            if (s.life) {
                // The first vaccine is given on the first visit to Daria.
                if (!s.life.shots) {
                    s.life.shots = 1;
                    // It counts for the goal too. The next one is days away, and by then many have found a home.
                    count(s, "groom:vax");
                }
                s.life.vaxAt = now + 3 * 86400;
            }
            award(s, 10);
            // A bath in the care room still counts if the intake was put on hold.
            if (!s.life || !s.life.washed || s.life.coat < 60)
                break;
            s.step++;
        // fall through
        case 5:
            improve(s, 2, 30);
            improve(s, 3, 0);
            n[3] = Math.min(100, n[3] + 4);
            if (s.life) {
                s.life.coat = Math.max(s.life.coat, 95);
                s.life.washed = now;
            }
            award(s, 10);
            break;
        case 6:
            if (s.life)
                s.life.food = s.life.water = 95;
            improve(s, 1, 30);
            s.food = a;
            break;
        case 7:
            improve(s, 4, 25);
            n[3] += 8;
            s.care = a;
            award(s, 10);
            observe(s, "rest", now);
            break;
        case 8:
            s.until = now + rest(s);
            break;
        case 9:
            // The very first play corner can be finished at once, to show how it is done.
            if (now < s.until && s.caseNo)
                throw Error("WAIT");
            s.built[1] = 1;
            break;
        case 10:
            if (!s.plan) {
                improve(s, 5, 22);
                n[3] += 6;
                observe(s, "play", now);
                s.plan = true;
                s.round = 0;
                s.next = now;
            }
            draw(s, now, Math.random);
            if (!s.offered)
                return;
        // Choose the visitors before they walk in. Also fill in old saves waiting at the door.
        // fall through
        case 11:
            if (s.step === 11)
                s.asked = true;
            if (s.farm && !s.suitors &&
                kindOf(s.caseNo, 0) !== "reunion" &&
                kindOf(s.caseNo, 0) !== "comfort") {
                s.suitors = offersFor(s, [s], "case", s.caseNo);
                // Both visitors have names, routines and reasons, including the first pair.
                if (!s.caseNo || s.suitors.length < 2)
                    s.suitors = storyHomes(s);
            }
            break;
        case 12:
            if (s.caseNo % 10 === 3 && a === "right")
                throw Error("OWNER");
            s.home = a === "left" ? 0 : 1;
            break;
        case 13:
            settle(s, now);
            // Back to the owner, or lasting care for somebody who needs it. Nothing to choose between, but good all the same.
            if (!s.suitors && s.heart && s.caseNo && s.album[s.album.length - 1].kind !== "memory") {
                s.heart.homes++;
                hearts(s, 6, s.album[s.album.length - 1].kind === "reunion" ? "owner" : "care", now, s.caseNo);
            }
            transfer(s);
            break;
        case 14:
            if (s.caseNo === 0 && s.album[0].kind !== "mine") {
                s.album[0].read = true;
                s.rep++;
            }
            break;
        case 15:
            intake(s, now);
            return;
    }
    s.step++;
    s.tended = s.evaluated = now;
}
function rpc(ctx, logger, nk, body) {
    if (!legalAccepted(ctx, nk))
        return '{"code":"TERMS"}';
    var req = JSON.parse(body), userId = ctx.userId;
    if (!userId || req.protocol !== 1)
        throw Error("AUTH");
    var key = { collection: "shelter", key: "main", userId: userId };
    var record = nk.storageRead([key])[0];
    var s = record
        ? JSON.parse(JSON.stringify(record.value))
        : begin(nk.uuidv4());
    s.friendCode = userId;
    var now = Math.floor(Date.now() / 1000);
    // Minutes from UTC on the player's phone, so nights are nights. Nothing is paid by it.
    if (typeof req.tz === "number" && Math.abs(req.tz) <= 840)
        s.tz = Math.round(req.tz);
    s.app = knows(req);
    refresh(s, now);
    purse(s, now);
    var code = "OK";
    var write = req.action !== "load";
    if (write) {
        if (typeof req.command_id !== "string" || !req.command_id)
            code = "ID";
        else if (s.history.indexOf(req.command_id) >= 0)
            code = "REPLAY";
        else if (req.expected_revision !== s.revision)
            code = "CONFLICT";
        else {
            try {
                change(s, req.action, now);
            }
            catch (e) {
                return JSON.stringify({
                    code: String(e),
                    state: record ? shownTo(req, record.value) : null,
                    server_time: now,
                });
            }
            refresh(s, now);
            s.history.push(req.command_id);
            if (s.history.length > 64)
                s.history.shift();
            s.revision++;
        }
    }
    if (!record || (write && code === "OK")) {
        try {
            nk.storageWrite([
                {
                    collection: key.collection,
                    key: key.key,
                    userId: userId,
                    value: s,
                    version: record ? record.version : "*",
                    permissionRead: 0,
                    permissionWrite: 0,
                },
            ]);
        }
        catch (e) {
            code = "CONFLICT";
            return JSON.stringify({
                code: code,
                server_time: now,
                state: shownTo(req, nk.storageRead([key])[0].value),
            });
        }
    }
    if (write && code === "OK")
        boardNote(ctx, nk, logger, userId, s, false);
    return JSON.stringify({ code: code, state: shownTo(req, s), server_time: now });
}
function InitModule(ctx, logger, nk, initializer) {
    if (["local", "sandbox"].indexOf(ctx.env.MODE) < 0)
        throw Error("Only local development or private sandbox testing is configured");
    initializer.registerRpc("legal", acceptLegal);
    initializer.registerRpc("harbor", rpc);
    initializer.registerRpc("volunteer", volunteer);
    initializer.registerRpc("community", community);
    initializer.registerRpc("online", online);
    initializer.registerRpc("numbers", numbers);
    initializer.registerRpc("office", office);
    initializer.registerPurchaseNotificationApple(shopNews);
    initializer.registerPurchaseNotificationGoogle(shopNews);
    initializer.registerBeforeAuthenticateGoogle(oursOnly);
    initializer.registerBeforeLinkGoogle(oursOnly);
    initializer.registerBeforeAuthenticateEmail(knownOnly);
    initializer.registerBeforeLinkEmail(notUsed);
    initializer.registerBeforeUpdateAccount(notUsed);
    // The game asks its own server program, which knows who has said yes. The doors that come with the server do not.
    // They have to stand here: the server reads this function to find them.
    initializer.registerBeforeListLeaderboardRecords(notUsed);
    initializer.registerBeforeListLeaderboardRecordsAroundOwner(notUsed);
    initializer.registerBeforeWriteLeaderboardRecord(notUsed);
    initializer.registerBeforeDeleteLeaderboardRecord(notUsed);
    openBoards(nk);
}
var goodsData = { "goods": { "carrot": { "nb": "Gulrot", "en": "Carrot", "level": 1, "time": 120, "value": 4, "kind": "crop", "cost": 1 }, "oats": { "nb": "Havre", "en": "Oats", "level": 2, "time": 300, "value": 6, "kind": "crop", "cost": 2 }, "peas": { "nb": "Erter", "en": "Peas", "level": 4, "time": 600, "value": 7, "kind": "crop", "cost": 2 }, "catnip": { "nb": "Kattemynte", "en": "Catnip", "level": 5, "time": 900, "value": 9, "kind": "crop", "cost": 3 }, "potato": { "nb": "Søtpotet", "en": "Sweet potato", "level": 7, "time": 1200, "value": 10, "kind": "crop", "cost": 3 }, "chamomile": { "nb": "Kamille", "en": "Chamomile", "level": 9, "time": 1800, "value": 13, "kind": "crop", "cost": 4 }, "pumpkin": { "nb": "Gresskar", "en": "Pumpkin", "level": 12, "time": 3600, "value": 18, "kind": "crop", "cost": 5 }, "blueberry": { "nb": "Blåbær", "en": "Blueberry", "level": 15, "time": 5400, "value": 23, "kind": "crop", "cost": 7 }, "lavender": { "nb": "Lavendel", "en": "Lavender", "level": 18, "time": 7200, "value": 27, "kind": "crop", "cost": 8 }, "flax": { "nb": "Lin", "en": "Flax", "level": 21, "time": 10800, "value": 35, "kind": "crop", "cost": 10 }, "rosehip": { "nb": "Nype", "en": "Rosehip", "level": 25, "time": 14400, "value": 41, "kind": "crop", "cost": 12 }, "kale": { "nb": "Grønnkål", "en": "Kale", "level": 29, "time": 18000, "value": 47, "kind": "crop", "cost": 14 }, "cloudberry": { "nb": "Multe", "en": "Cloudberry", "level": 33, "time": 28800, "value": 62, "kind": "crop", "cost": 19 }, "sunflower": { "nb": "Solsikke", "en": "Sunflower", "level": 39, "time": 36000, "value": 71, "kind": "crop", "cost": 21 }, "seaberry": { "nb": "Tindved", "en": "Sea buckthorn", "level": 43, "time": 43200, "value": 79, "kind": "crop", "cost": 24 }, "ricefield": { "nb": "Ris", "en": "Rice", "level": 52, "time": 5400, "value": 23, "kind": "crop", "cost": 7 }, "strawberry": { "nb": "Jordbær", "en": "Strawberry", "level": 55, "time": 7200, "value": 27, "kind": "crop", "cost": 8 }, "mint": { "nb": "Mynte", "en": "Mint", "level": 58, "time": 3600, "value": 18, "kind": "crop", "cost": 5 }, "beet": { "nb": "Rødbet", "en": "Beetroot", "level": 62, "time": 10800, "value": 35, "kind": "crop", "cost": 10 }, "coco": { "nb": "Kokos", "en": "Coconut", "level": 66, "time": 21600, "value": 52, "kind": "crop", "cost": 16 }, "ginger": { "nb": "Ingefær", "en": "Ginger", "level": 71, "time": 14400, "value": 41, "kind": "crop", "cost": 12 }, "melon": { "nb": "Melon", "en": "Melon", "level": 76, "time": 28800, "value": 62, "kind": "crop", "cost": 19 }, "rose": { "nb": "Rose", "en": "Rose", "level": 82, "time": 18000, "value": 47, "kind": "crop", "cost": 14 }, "mushroom": { "nb": "Sopp", "en": "Mushroom", "level": 88, "time": 36000, "value": 71, "kind": "crop", "cost": 21 }, "goldwheat": { "nb": "Gullhvete", "en": "Golden wheat", "level": 96, "time": 43200, "value": 79, "kind": "crop", "cost": 24 }, "fish": { "nb": "Fisk", "en": "Fish", "level": 3, "time": 1200, "value": 9, "kind": "raw", "from": "net" }, "wood": { "nb": "Drivved", "en": "Driftwood", "level": 6, "time": 2400, "value": 12, "kind": "raw", "from": "drift" }, "wool": { "nb": "Ull", "en": "Wool", "level": 8, "time": 3600, "value": 15, "kind": "raw", "from": "box" }, "egg": { "nb": "Egg", "en": "Egg", "level": 13, "time": 5400, "value": 15, "kind": "raw", "from": "hens" }, "honey": { "nb": "Honning", "en": "Honey", "level": 19, "time": 7200, "value": 22, "kind": "raw", "from": "hive" }, "milk": { "nb": "Geitemelk", "en": "Goat milk", "level": 23, "time": 10800, "value": 27, "kind": "raw", "from": "goat" }, "clay": { "nb": "Leire", "en": "Clay", "level": 36, "time": 10800, "value": 21, "kind": "raw", "from": "clay" }, "shell": { "nb": "Skjell", "en": "Shells", "level": 54, "time": 7200, "value": 17, "kind": "raw", "from": "shell" }, "fleece": { "nb": "Alpakkaull", "en": "Alpaca fleece", "level": 61, "time": 14400, "value": 32, "kind": "raw", "from": "alpaca" }, "mineral": { "nb": "Kildevann", "en": "Spring water", "level": 69, "time": 10800, "value": 21, "kind": "raw", "from": "spring" }, "silk": { "nb": "Silke", "en": "Silk", "level": 79, "time": 21600, "value": 40, "kind": "raw", "from": "silk" }, "mash": { "nb": "Gulrotmos", "en": "Carrot mash", "level": 1, "time": 120, "value": 13, "kind": "made", "from": "pot", "needs": { "carrot": 2 } }, "kibble": { "nb": "Tørrfôr", "en": "Kibble", "level": 2, "time": 300, "value": 25, "kind": "made", "from": "pot", "needs": { "carrot": 1, "oats": 2 } }, "catfood": { "nb": "Kattemat", "en": "Cat dinner", "level": 4, "time": 600, "value": 39, "kind": "made", "from": "pot", "needs": { "fish": 2, "peas": 1 } }, "stew": { "nb": "Seniorgryte", "en": "Senior stew", "level": 8, "time": 1800, "value": 62, "kind": "made", "from": "pot", "needs": { "potato": 2, "fish": 1, "peas": 1 } }, "pumpkinpot": { "nb": "Gresskargryte", "en": "Pumpkin pot", "level": 14, "time": 3600, "value": 84, "kind": "made", "from": "pot", "needs": { "pumpkin": 1, "oats": 2, "egg": 1 } }, "biscuit": { "nb": "Hundekjeks", "en": "Dog biscuits", "level": 3, "time": 600, "value": 29, "kind": "made", "from": "oven", "needs": { "oats": 2, "carrot": 1 } }, "fishbite": { "nb": "Fiskebiter", "en": "Fish bites", "level": 4, "time": 900, "value": 41, "kind": "made", "from": "oven", "needs": { "fish": 2, "oats": 1 } }, "cookie": { "nb": "Gresskarkake", "en": "Pumpkin cookies", "level": 13, "time": 1800, "value": 73, "kind": "made", "from": "oven", "needs": { "pumpkin": 1, "oats": 2, "egg": 1 } }, "muffin": { "nb": "Blåbærmuffins", "en": "Berry muffins", "level": 16, "time": 2700, "value": 111, "kind": "made", "from": "oven", "needs": { "blueberry": 2, "oats": 2, "egg": 1 } }, "cake": { "nb": "Bursdagskake", "en": "Birthday cake", "level": 24, "time": 7200, "value": 194, "kind": "made", "from": "oven", "needs": { "honey": 1, "egg": 2, "blueberry": 2, "milk": 1 } }, "catnipbag": { "nb": "Kattemyntepute", "en": "Catnip pillow", "level": 5, "time": 900, "value": 44, "kind": "made", "from": "toys", "needs": { "catnip": 3 } }, "chew": { "nb": "Tyggepinne", "en": "Chew stick", "level": 6, "time": 1200, "value": 44, "kind": "made", "from": "toys", "needs": { "wood": 2 } }, "mouse": { "nb": "Ullmus", "en": "Woolly mouse", "level": 9, "time": 1800, "value": 59, "kind": "made", "from": "toys", "needs": { "wool": 1, "catnip": 2 } }, "ball": { "nb": "Ullball", "en": "Wool ball", "level": 10, "time": 1800, "value": 56, "kind": "made", "from": "toys", "needs": { "wool": 2 } }, "puzzle": { "nb": "Snusebrett", "en": "Scent puzzle", "level": 17, "time": 3600, "value": 107, "kind": "made", "from": "toys", "needs": { "wood": 3, "biscuit": 1 } }, "rope": { "nb": "Tauleke", "en": "Rope toy", "level": 21, "time": 3600, "value": 154, "kind": "made", "from": "toys", "needs": { "flax": 3 } }, "soap": { "nb": "Havresåpe", "en": "Oat soap", "level": 9, "time": 1800, "value": 64, "kind": "made", "from": "soap", "needs": { "oats": 2, "chamomile": 2 } }, "shampoo": { "nb": "Pelssjampo", "en": "Fur shampoo", "level": 18, "time": 2700, "value": 89, "kind": "made", "from": "soap", "needs": { "lavender": 1, "chamomile": 2 } }, "balm": { "nb": "Potekrem", "en": "Paw balm", "level": 20, "time": 3600, "value": 121, "kind": "made", "from": "soap", "needs": { "lavender": 2, "honey": 1 } }, "oil": { "nb": "Pelsolje", "en": "Coat oil", "level": 40, "time": 5400, "value": 292, "kind": "made", "from": "soap", "needs": { "sunflower": 3 } }, "salve": { "nb": "Tindvedsalve", "en": "Sea salve", "level": 44, "time": 5400, "value": 257, "kind": "made", "from": "soap", "needs": { "seaberry": 2, "honey": 1 } }, "blanket": { "nb": "Pledd", "en": "Blanket", "level": 11, "time": 3600, "value": 83, "kind": "made", "from": "loom", "needs": { "wool": 3 } }, "scarf": { "nb": "Skjerf", "en": "Scarf", "level": 12, "time": 2700, "value": 62, "kind": "made", "from": "loom", "needs": { "wool": 2 } }, "linen": { "nb": "Lintøy", "en": "Linen", "level": 22, "time": 3600, "value": 154, "kind": "made", "from": "loom", "needs": { "flax": 3 } }, "bed": { "nb": "Dyreseng", "en": "Pet bed", "level": 23, "time": 7200, "value": 180, "kind": "made", "from": "loom", "needs": { "blanket": 1, "wool": 2 } }, "tea": { "nb": "Kamillete", "en": "Chamomile tea", "level": 14, "time": 1800, "value": 67, "kind": "made", "from": "tea", "needs": { "chamomile": 3 } }, "calm": { "nb": "Ropose", "en": "Calming sachet", "level": 19, "time": 2700, "value": 105, "kind": "made", "from": "tea", "needs": { "lavender": 2, "chamomile": 1 } }, "rosetea": { "nb": "Nypete", "en": "Rosehip tea", "level": 25, "time": 3600, "value": 154, "kind": "made", "from": "tea", "needs": { "rosehip": 2, "honey": 1 } }, "basket": { "nb": "Fjordkurv", "en": "Fjord basket", "level": 50, "time": 14400, "value": 679, "kind": "made", "from": "tea", "needs": { "tea": 1, "cake": 1, "salve": 1 } }, "sign": { "nb": "Navneskilt", "en": "Name sign", "level": 16, "time": 1800, "value": 50, "kind": "made", "from": "bench", "needs": { "wood": 2 } }, "bowl": { "nb": "Treskål", "en": "Wooden bowl", "level": 17, "time": 2700, "value": 70, "kind": "made", "from": "bench", "needs": { "wood": 3 } }, "post": { "nb": "Klorestolpe", "en": "Scratching post", "level": 22, "time": 5400, "value": 245, "kind": "made", "from": "bench", "needs": { "wood": 2, "rope": 1 } }, "house": { "nb": "Hundehus", "en": "Dog house kit", "level": 27, "time": 10800, "value": 296, "kind": "made", "from": "bench", "needs": { "wood": 4, "linen": 1 } }, "bandage": { "nb": "Myk bandasje", "en": "Soft bandage", "level": 20, "time": 1800, "value": 70, "kind": "made", "from": "aid", "needs": { "wool": 1, "chamomile": 2 } }, "cone": { "nb": "Myk krage", "en": "Soft collar", "level": 24, "time": 3600, "value": 226, "kind": "made", "from": "aid", "needs": { "linen": 1, "wool": 1 } }, "kit": { "nb": "Førstehjelpsskrin", "en": "First aid kit", "level": 26, "time": 5400, "value": 333, "kind": "made", "from": "aid", "needs": { "bandage": 1, "balm": 1, "soap": 1 } }, "bow": { "nb": "Sløyfe", "en": "Bow", "level": 28, "time": 2700, "value": 205, "kind": "made", "from": "sew", "needs": { "linen": 1 } }, "coat": { "nb": "Regndekken", "en": "Raincoat", "level": 30, "time": 5400, "value": 394, "kind": "made", "from": "sew", "needs": { "linen": 2 } }, "harness": { "nb": "Sele", "en": "Harness", "level": 32, "time": 7200, "value": 403, "kind": "made", "from": "sew", "needs": { "linen": 1, "rope": 1 } }, "sweater": { "nb": "Strikkegenser", "en": "Knitted sweater", "level": 35, "time": 7200, "value": 127, "kind": "made", "from": "sew", "needs": { "wool": 4 } }, "smoothie": { "nb": "Bærsmoothie", "en": "Berry smoothie", "level": 31, "time": 5400, "value": 156, "kind": "made", "from": "press", "needs": { "milk": 1, "blueberry": 2, "honey": 1 } }, "greens": { "nb": "Grønn mos", "en": "Green mash", "level": 32, "time": 3600, "value": 161, "kind": "made", "from": "press", "needs": { "kale": 2, "peas": 2 } }, "juice": { "nb": "Multesaft", "en": "Cloudberry juice", "level": 34, "time": 5400, "value": 241, "kind": "made", "from": "press", "needs": { "cloudberry": 2, "blueberry": 2 } }, "seedbar": { "nb": "Frøbar", "en": "Seed bar", "level": 39, "time": 7200, "value": 259, "kind": "made", "from": "press", "needs": { "sunflower": 2, "honey": 1, "oats": 2 } }, "card": { "nb": "Postkort", "en": "Postcards", "level": 34, "time": 3600, "value": 119, "kind": "made", "from": "print", "needs": { "flax": 2 } }, "poster": { "nb": "Hjem søkes-plakat", "en": "Homes wanted poster", "level": 38, "time": 5400, "value": 222, "kind": "made", "from": "print", "needs": { "flax": 3, "blueberry": 2 } }, "album": { "nb": "Minnealbum", "en": "Memory album", "level": 42, "time": 7200, "value": 386, "kind": "made", "from": "print", "needs": { "card": 2, "sign": 1 } }, "dish": { "nb": "Keramikkskål", "en": "Ceramic bowl", "level": 37, "time": 5400, "value": 99, "kind": "made", "from": "clayshop", "needs": { "clay": 2 } }, "mug": { "nb": "Krus", "en": "Mug", "level": 41, "time": 5400, "value": 180, "kind": "made", "from": "clayshop", "needs": { "clay": 2, "sunflower": 1 } }, "figure": { "nb": "Dyrefigur", "en": "Pet figurine", "level": 46, "time": 10800, "value": 286, "kind": "made", "from": "clayshop", "needs": { "clay": 3, "card": 1 } }, "lamp": { "nb": "Fyrlykt", "en": "Lighthouse lamp", "level": 48, "time": 14400, "value": 521, "kind": "made", "from": "clayshop", "needs": { "clay": 2, "honey": 2, "oil": 1 } }, "pate": { "nb": "Fiskepaté", "en": "Fish pâté", "level": 27, "time": 3600, "value": 85, "kind": "made", "from": "cannery", "needs": { "fish": 3, "egg": 1 } }, "terrine": { "nb": "Grønnsaksterrine", "en": "Garden terrine", "level": 29, "time": 4500, "value": 111, "kind": "made", "from": "cannery", "needs": { "potato": 3, "egg": 2 } }, "gravy": { "nb": "Gryte med saus", "en": "Stew in gravy", "level": 33, "time": 5400, "value": 172, "kind": "made", "from": "cannery", "needs": { "stew": 1, "kale": 1 } }, "salmonpot": { "nb": "Laksegryte", "en": "Salmon pot", "level": 39, "time": 7200, "value": 148, "kind": "made", "from": "cannery", "needs": { "fish": 4, "milk": 1, "peas": 2 } }, "feast": { "nb": "Festmåltid", "en": "Holiday feast", "level": 47, "time": 10800, "value": 342, "kind": "made", "from": "cannery", "needs": { "pumpkinpot": 1, "pate": 1, "cloudberry": 1 } }, "icecube": { "nb": "Fjordisbiter", "en": "Fjord ice cubes", "level": 18, "time": 900, "value": 34, "kind": "made", "from": "freezer", "needs": { "fish": 1, "peas": 1 } }, "berryice": { "nb": "Bæris", "en": "Berry ice", "level": 21, "time": 2700, "value": 107, "kind": "made", "from": "freezer", "needs": { "blueberry": 2, "honey": 1 } }, "fishice": { "nb": "Fiskeis", "en": "Fish ice", "level": 24, "time": 2700, "value": 92, "kind": "made", "from": "freezer", "needs": { "fish": 3, "milk": 1 } }, "puppybrew": { "nb": "Hundebrygg", "en": "Puppy brew", "level": 30, "time": 5400, "value": 108, "kind": "made", "from": "freezer", "needs": { "oats": 3, "chamomile": 1, "honey": 1 } }, "catnipbrew": { "nb": "Mynteskum", "en": "Catnip foam", "level": 34, "time": 5400, "value": 111, "kind": "made", "from": "freezer", "needs": { "catnip": 3, "milk": 1 } }, "pizza": { "nb": "Hundepizza", "en": "Dog pizza", "level": 51, "time": 5400, "value": 148, "kind": "made", "from": "party", "needs": { "oats": 3, "egg": 1, "kale": 1 } }, "sushiroll": { "nb": "Kattesushi", "en": "Cat sushi", "level": 53, "time": 5400, "value": 131, "kind": "made", "from": "party", "needs": { "ricefield": 2, "fish": 2 } }, "pancake": { "nb": "Jordbærpannekaker", "en": "Strawberry pancakes", "level": 56, "time": 4500, "value": 179, "kind": "made", "from": "party", "needs": { "strawberry": 2, "egg": 2, "milk": 1 } }, "bento": { "nb": "Turboks", "en": "Hiking bento", "level": 63, "time": 9000, "value": 270, "kind": "made", "from": "party", "needs": { "ricefield": 2, "beet": 1, "pate": 1 } }, "towercake": { "nb": "Tårnkake", "en": "Tower cake", "level": 74, "time": 14400, "value": 484, "kind": "made", "from": "party", "needs": { "cake": 1, "strawberry": 3, "coco": 1 } }, "bubble": { "nb": "Boblebad", "en": "Bubble bath", "level": 58, "time": 3600, "value": 161, "kind": "made", "from": "spa", "needs": { "mint": 2, "soap": 1 } }, "mask": { "nb": "Pelsmaske", "en": "Coat mask", "level": 67, "time": 5400, "value": 203, "kind": "made", "from": "spa", "needs": { "coco": 1, "honey": 2, "lavender": 1 } }, "perfume": { "nb": "Rosenduft", "en": "Rose mist", "level": 82, "time": 7200, "value": 266, "kind": "made", "from": "spa", "needs": { "rose": 3, "mineral": 1 } }, "scrub": { "nb": "Ingefærskrubb", "en": "Ginger scrub", "level": 72, "time": 5400, "value": 179, "kind": "made", "from": "spa", "needs": { "ginger": 2, "shell": 1 } }, "spaset": { "nb": "Spakurv", "en": "Spa basket", "level": 86, "time": 10800, "value": 814, "kind": "made", "from": "spa", "needs": { "bubble": 1, "mask": 1, "perfume": 1 } }, "fleecehat": { "nb": "Alpakkalue", "en": "Alpaca hat", "level": 61, "time": 5400, "value": 134, "kind": "made", "from": "atelier", "needs": { "fleece": 2 } }, "poncho": { "nb": "Poncho", "en": "Poncho", "level": 65, "time": 7200, "value": 356, "kind": "made", "from": "atelier", "needs": { "fleece": 3, "linen": 1 } }, "silkbow": { "nb": "Silkesløyfe", "en": "Silk bow", "level": 79, "time": 5400, "value": 160, "kind": "made", "from": "atelier", "needs": { "silk": 2 } }, "gown": { "nb": "Festkappe", "en": "Gala cape", "level": 85, "time": 14400, "value": 366, "kind": "made", "from": "atelier", "needs": { "silk": 3, "rose": 2 } }, "boots": { "nb": "Potesokker", "en": "Paw boots", "level": 68, "time": 7200, "value": 321, "kind": "made", "from": "atelier", "needs": { "fleece": 2, "rope": 1 } }, "mintwater": { "nb": "Myntevann", "en": "Mint water", "level": 69, "time": 2700, "value": 89, "kind": "made", "from": "juicebar", "needs": { "mineral": 1, "mint": 1 } }, "melonwater": { "nb": "Melonvann", "en": "Melon water", "level": 76, "time": 3600, "value": 149, "kind": "made", "from": "juicebar", "needs": { "mineral": 1, "melon": 1 } }, "gingertea": { "nb": "Ingefærte", "en": "Ginger tea", "level": 73, "time": 3600, "value": 149, "kind": "made", "from": "juicebar", "needs": { "ginger": 1, "honey": 1, "mineral": 1 } }, "cocoshake": { "nb": "Kokosshake", "en": "Coconut shake", "level": 70, "time": 5400, "value": 186, "kind": "made", "from": "juicebar", "needs": { "coco": 1, "milk": 2 } }, "goldbroth": { "nb": "Gyllen buljong", "en": "Golden broth", "level": 97, "time": 10800, "value": 386, "kind": "made", "from": "juicebar", "needs": { "goldwheat": 1, "mushroom": 2, "mineral": 1 } }, "shelltag": { "nb": "Skjellskilt", "en": "Shell tag", "level": 77, "time": 5400, "value": 127, "kind": "made", "from": "jeweler", "needs": { "shell": 3 } }, "charm": { "nb": "Lykkepote", "en": "Lucky paw charm", "level": 81, "time": 9000, "value": 180, "kind": "made", "from": "jeweler", "needs": { "shell": 2, "clay": 2 } }, "bellset": { "nb": "Bjellesett", "en": "Bell set", "level": 87, "time": 9000, "value": 200, "kind": "made", "from": "jeweler", "needs": { "shell": 3, "silk": 1 } }, "tiara": { "nb": "Tiara", "en": "Tiara", "level": 92, "time": 14400, "value": 409, "kind": "made", "from": "jeweler", "needs": { "shell": 4, "charm": 1 } }, "trophy": { "nb": "Vandrepokal", "en": "Champion trophy", "level": 100, "time": 21600, "value": 807, "kind": "made", "from": "jeweler", "needs": { "tiara": 1, "goldwheat": 2 } }, "goldbiscuit": { "nb": "Gullkjeks", "en": "Golden biscuits", "level": 96, "time": 7200, "value": 293, "kind": "made", "from": "goldoven", "needs": { "goldwheat": 2, "honey": 1 } }, "goldbread": { "nb": "Gullbrød", "en": "Golden loaf", "level": 98, "time": 9000, "value": 404, "kind": "made", "from": "goldoven", "needs": { "goldwheat": 3, "egg": 2 } }, "mushpie": { "nb": "Sopp-pai", "en": "Mushroom pie", "level": 99, "time": 10800, "value": 395, "kind": "made", "from": "goldoven", "needs": { "mushroom": 2, "goldwheat": 1, "milk": 1 } }, "goldfeast": { "nb": "Gullmiddag", "en": "Golden dinner", "level": 104, "time": 21600, "value": 794, "kind": "made", "from": "goldoven", "needs": { "goldbread": 1, "salmonpot": 1 } }, "dreamcake": { "nb": "Drømmekake", "en": "Dream cake", "level": 110, "time": 28800, "value": 1188, "kind": "made", "from": "goldoven", "needs": { "towercake": 1, "goldbiscuit": 1, "rose": 2 } }, "dryfood": { "nb": "Tørrfôr basis", "en": "Everyday dry food", "level": 1, "time": 0, "value": 6, "kind": "bought", "cost": 6 }, "puppyfood": { "nb": "Valpefôr", "en": "Puppy food", "level": 2, "time": 0, "value": 9, "kind": "bought", "cost": 9 }, "kittenfood": { "nb": "Kattungefôr", "en": "Kitten food", "level": 2, "time": 0, "value": 9, "kind": "bought", "cost": 9 }, "wetdog": { "nb": "Våtfôr med okse", "en": "Wet food with beef", "level": 3, "time": 0, "value": 14, "kind": "bought", "cost": 14 }, "wetcat": { "nb": "Våtfôr med tunfisk", "en": "Wet food with tuna", "level": 3, "time": 0, "value": 14, "kind": "bought", "cost": 14 }, "kittenmilk": { "nb": "Kattungemelk", "en": "Kitten milk", "level": 4, "time": 0, "value": 10, "kind": "bought", "cost": 10 }, "puppymilk": { "nb": "Valpemelk", "en": "Puppy milk", "level": 4, "time": 0, "value": 10, "kind": "bought", "cost": 10 }, "wetchick": { "nb": "Våtfôr med kylling", "en": "Wet food with chicken", "level": 6, "time": 0, "value": 16, "kind": "bought", "cost": 16 }, "broth": { "nb": "Beinbuljong", "en": "Bone broth", "level": 7, "time": 0, "value": 12, "kind": "bought", "cost": 12 }, "catsoup": { "nb": "Fiskesuppe til katt", "en": "Creamy fish soup", "level": 7, "time": 0, "value": 12, "kind": "bought", "cost": 12 }, "dental": { "nb": "Tannpinne", "en": "Dental stick", "level": 8, "time": 0, "value": 10, "kind": "bought", "cost": 10 }, "crunch": { "nb": "Katteknas", "en": "Cat crunchies", "level": 8, "time": 0, "value": 10, "kind": "bought", "cost": 10 }, "seniordog": { "nb": "Seniorfôr hund", "en": "Senior dog food", "level": 9, "time": 0, "value": 18, "kind": "bought", "cost": 18 }, "seniorcat": { "nb": "Seniorfôr katt", "en": "Senior cat food", "level": 9, "time": 0, "value": 18, "kind": "bought", "cost": 18 }, "wetlamb": { "nb": "Våtfôr med lam", "en": "Wet food with lamb", "level": 12, "time": 0, "value": 20, "kind": "bought", "cost": 20 }, "jelly": { "nb": "Laks i gelé", "en": "Salmon in jelly", "level": 12, "time": 0, "value": 20, "kind": "bought", "cost": 20 }, "liver": { "nb": "Frysetørket lever", "en": "Freeze-dried liver", "level": 14, "time": 0, "value": 16, "kind": "bought", "cost": 16 }, "shrimp": { "nb": "Tørkede reker", "en": "Dried shrimp", "level": 14, "time": 0, "value": 16, "kind": "bought", "cost": 16 }, "gentle": { "nb": "Skånefôr", "en": "Gentle stomach food", "level": 16, "time": 0, "value": 24, "kind": "bought", "cost": 24 }, "icedog": { "nb": "Hundeis", "en": "Dog ice cream", "level": 18, "time": 0, "value": 22, "kind": "bought", "cost": 22 }, "icecat": { "nb": "Katteis", "en": "Cat ice cream", "level": 18, "time": 0, "value": 22, "kind": "bought", "cost": 22 }, "rawmix": { "nb": "Fersk kjøttmiks", "en": "Fresh meat mix", "level": 22, "time": 0, "value": 30, "kind": "bought", "cost": 30 }, "sushi": { "nb": "Fjordtallerken", "en": "Fjord platter", "level": 22, "time": 0, "value": 30, "kind": "bought", "cost": 30 }, "hairball": { "nb": "Hårballpasta", "en": "Hairball paste", "level": 24, "time": 0, "value": 20, "kind": "bought", "cost": 20 }, "joint": { "nb": "Leddstyrker", "en": "Joint chews", "level": 26, "time": 0, "value": 26, "kind": "bought", "cost": 26 }, "coconut": { "nb": "Kokosvann", "en": "Coconut water", "level": 28, "time": 0, "value": 24, "kind": "bought", "cost": 24 }, "basicsoap": { "nb": "Mild sjampo", "en": "Mild shampoo", "level": 1, "time": 0, "value": 5, "kind": "bought", "cost": 5 }, "gingerbone": { "nb": "Pepperkakebein", "en": "Gingerbread bones", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "christmas" }, "salmonstar": { "nb": "Laksestjerner", "en": "Salmon stars", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "christmas" }, "yuledinner": { "nb": "Julemiddag", "en": "Christmas dinner", "level": 4, "time": 0, "value": 18, "kind": "bought", "cost": 18, "feast": "christmas" }, "yulemilk": { "nb": "Julemelk", "en": "Warm Christmas milk", "level": 3, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "christmas" }, "sparkles": { "nb": "Boblevann", "en": "Party sparkle water", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "newyear" }, "midnightbite": { "nb": "Midnattsbiter", "en": "Midnight bites", "level": 3, "time": 0, "value": 12, "kind": "bought", "cost": 12, "feast": "newyear" }, "heartcookie": { "nb": "Hjertekjeks", "en": "Heart cookies", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "valentine" }, "rosemousse": { "nb": "Rosa mousse", "en": "Pink salmon mousse", "level": 2, "time": 0, "value": 12, "kind": "bought", "cost": 12, "feast": "valentine" }, "luckydump": { "nb": "Lykkeboller", "en": "Lucky dumplings", "level": 3, "time": 0, "value": 16, "kind": "bought", "cost": 16, "feast": "lunar" }, "goldtea": { "nb": "Gyllen buljong", "en": "Golden broth", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "lunar" }, "easterlamb": { "nb": "Påskelam", "en": "Easter lamb stew", "level": 4, "time": 0, "value": 18, "kind": "bought", "cost": 18, "feast": "easter" }, "eggdrops": { "nb": "Eggedrops", "en": "Egg drops", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "easter" }, "paradehot": { "nb": "Hundepølse", "en": "Parade sausage", "level": 2, "time": 0, "value": 12, "kind": "bought", "cost": 12, "feast": "may" }, "paradeice": { "nb": "Fiskeis", "en": "Parade fish ice", "level": 2, "time": 0, "value": 12, "kind": "bought", "cost": 12, "feast": "may" }, "berrycream": { "nb": "Jordbær og fløte", "en": "Strawberries and cream", "level": 3, "time": 0, "value": 14, "kind": "bought", "cost": 14, "feast": "midsummer" }, "grillmix": { "nb": "Grillmiks", "en": "Barbecue mix", "level": 4, "time": 0, "value": 18, "kind": "bought", "cost": 18, "feast": "midsummer" }, "petdaycake": { "nb": "Dyredagskake", "en": "Animal day cake", "level": 2, "time": 0, "value": 12, "kind": "bought", "cost": 12, "feast": "animals" }, "petdaymix": { "nb": "Festblanding", "en": "Celebration mix", "level": 3, "time": 0, "value": 16, "kind": "bought", "cost": 16, "feast": "animals" }, "pumpkinbite": { "nb": "Gresskarbiter", "en": "Pumpkin bites", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "halloween" }, "witchbrew": { "nb": "Heksebrygg", "en": "Friendly witch brew", "level": 3, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "halloween" }, "turkeyplate": { "nb": "Kalkunfat", "en": "Turkey platter", "level": 3, "time": 0, "value": 18, "kind": "bought", "cost": 18, "feast": "harvest" }, "applecrisp": { "nb": "Eplechips", "en": "Apple crisps", "level": 2, "time": 0, "value": 10, "kind": "bought", "cost": 10, "feast": "harvest" }, "plank": { "nb": "Planker", "en": "Planks", "level": 1, "time": 0, "value": 20, "kind": "special" }, "nail": { "nb": "Spiker", "en": "Nails", "level": 1, "time": 0, "value": 20, "kind": "special" }, "paint": { "nb": "Maling", "en": "Paint", "level": 1, "time": 0, "value": 20, "kind": "special" } }, "posts": { "net": { "nb": "Fiskegarnet", "en": "Fishing net", "level": 3, "cost": 60, "time": 0, "gives": "fish", "amount": 3, "every": 1200, "w": 2, "d": 2, "stars": [[7, 1100, 600], [17, 4800, 6600], [31, 18000, 29700], [48, 60000, 99300]] }, "drift": { "nb": "Drivvedbua", "en": "Driftwood rack", "level": 6, "cost": 180, "time": 0, "gives": "wood", "amount": 3, "every": 2400, "w": 2, "d": 2, "stars": [[10, 1200, 900], [20, 5300, 7200], [34, 20000, 33600], [51, 63000, 112200]] }, "box": { "nb": "Gavekassen", "en": "Donation box", "level": 8, "cost": 260, "time": 0, "gives": "wool", "amount": 3, "every": 3600, "w": 2, "d": 1, "stars": [[12, 1400, 900], [22, 5700, 7800], [36, 21000, 36000], [53, 65000, 120900]] }, "hens": { "nb": "Reddede høner", "en": "Rescued hens", "level": 13, "cost": 900, "time": 0, "gives": "egg", "amount": 4, "every": 5400, "w": 3, "d": 2, "stars": [[17, 1700, 900], [27, 6600, 9300], [41, 23000, 42600], [58, 70000, 142500]] }, "hive": { "nb": "Bikubene", "en": "Beehives", "level": 19, "cost": 1500, "time": 0, "gives": "honey", "amount": 3, "every": 7200, "w": 2, "d": 1, "stars": [[23, 2100, 1200], [33, 7700, 11100], [47, 26000, 50400], [64, 76000, 168300]] }, "goat": { "nb": "Reddede geiter", "en": "Rescued goats", "level": 23, "cost": 2400, "time": 0, "gives": "milk", "amount": 3, "every": 10800, "w": 3, "d": 3, "stars": [[27, 2400, 1500], [37, 8400, 12300], [51, 27000, 55500], [68, 76000, 185700]] }, "clay": { "nb": "Leirtaket", "en": "Clay bank", "level": 36, "cost": 4200, "time": 0, "gives": "clay", "amount": 4, "every": 10800, "w": 2, "d": 2, "stars": [[40, 3200, 1800], [50, 11000, 15900], [64, 33000, 72300], [81, 76000, 241800]] }, "shell": { "nb": "Skjellbukta", "en": "Shell cove", "level": 54, "cost": 9000, "time": 0, "gives": "shell", "amount": 4, "every": 7200, "w": 2, "d": 2, "stars": [[58, 4400, 2100], [68, 13000, 17100], [82, 33000, 77700], [99, 76000, 259200]] }, "alpaca": { "nb": "Reddede alpakkaer", "en": "Rescued alpacas", "level": 61, "cost": 16000, "time": 0, "gives": "fleece", "amount": 3, "every": 14400, "w": 3, "d": 3, "stars": [[65, 4800, 2100], [75, 13000, 17100], [89, 33000, 77700], [106, 76000, 259200]] }, "spring": { "nb": "Fjellkilden", "en": "Mountain spring", "level": 69, "cost": 24000, "time": 0, "gives": "mineral", "amount": 4, "every": 10800, "w": 2, "d": 2, "stars": [[73, 4800, 2100], [83, 13000, 17100], [97, 33000, 77700], [114, 76000, 259200]] }, "silk": { "nb": "Silkehagen", "en": "Silk garden", "level": 79, "cost": 38000, "time": 0, "gives": "silk", "amount": 3, "every": 21600, "w": 2, "d": 2, "stars": [[83, 4800, 2100], [93, 13000, 17100], [107, 33000, 77700], [118, 76000, 259200]] }, "pot": { "nb": "Fôrkjøkkenet", "en": "Feed kitchen", "level": 1, "cost": 0, "time": 0, "makes": ["mash", "kibble", "catfood", "stew", "pumpkinpot"], "w": 2, "d": 2, "stars": [[5, 920, 600], [15, 4400, 6000], [29, 17000, 27000], [46, 57000, 90600]] }, "oven": { "nb": "Godbitovnen", "en": "Treat oven", "level": 3, "cost": 120, "time": 120, "makes": ["biscuit", "fishbite", "cookie", "muffin", "cake"], "w": 2, "d": 2, "stars": [[7, 1100, 600], [17, 4800, 6600], [31, 18000, 29700], [48, 60000, 99300]] }, "toys": { "nb": "Lekebenken", "en": "Toy bench", "level": 5, "cost": 300, "time": 600, "makes": ["catnipbag", "chew", "mouse", "ball", "puzzle", "rope"], "w": 2, "d": 2, "stars": [[9, 1200, 900], [19, 5100, 7200], [33, 19000, 32400], [50, 62000, 108000]] }, "soap": { "nb": "Såpekokeriet", "en": "Soap kitchen", "level": 9, "cost": 600, "time": 1200, "makes": ["soap", "shampoo", "balm", "oil", "salve"], "w": 2, "d": 2, "stars": [[13, 1400, 900], [23, 5900, 8100], [37, 21000, 37500], [54, 66000, 125100]] }, "loom": { "nb": "Vevstua", "en": "Weaving room", "level": 11, "cost": 900, "time": 2400, "makes": ["blanket", "scarf", "linen", "bed"], "w": 2, "d": 2, "stars": [[15, 1600, 900], [25, 6200, 8700], [39, 22000, 39900], [56, 68000, 133800]] }, "tea": { "nb": "Urtestua", "en": "Herb room", "level": 14, "cost": 1300, "time": 3600, "makes": ["tea", "calm", "rosetea", "basket"], "w": 2, "d": 2, "stars": [[18, 1800, 1200], [28, 6800, 9600], [42, 23000, 43800], [59, 71000, 146700]] }, "bench": { "nb": "Snekkerboden", "en": "Carpentry shed", "level": 16, "cost": 1900, "time": 5400, "makes": ["sign", "bowl", "post", "house"], "w": 2, "d": 2, "stars": [[20, 1900, 1200], [30, 7100, 10200], [44, 24000, 46500], [61, 73000, 155400]] }, "aid": { "nb": "Førstehjelpen", "en": "First aid room", "level": 20, "cost": 2600, "time": 7200, "makes": ["bandage", "cone", "kit"], "w": 2, "d": 2, "stars": [[24, 2200, 1200], [34, 7900, 11400], [48, 26000, 51600], [65, 76000, 172800]] }, "sew": { "nb": "Systua", "en": "Sewing room", "level": 28, "cost": 3600, "time": 10800, "makes": ["bow", "coat", "harness", "sweater"], "w": 2, "d": 2, "stars": [[32, 2700, 1500], [42, 9300, 13800], [56, 30000, 62100], [73, 76000, 207300]] }, "press": { "nb": "Safteriet", "en": "Juice press", "level": 31, "cost": 4400, "time": 14400, "makes": ["smoothie", "greens", "juice", "seedbar"], "w": 2, "d": 2, "stars": [[35, 2900, 1800], [45, 9900, 14400], [59, 31000, 66000], [76, 76000, 220200]] }, "print": { "nb": "Trykkeriet", "en": "Print shop", "level": 34, "cost": 5400, "time": 18000, "makes": ["card", "poster", "album"], "w": 2, "d": 2, "stars": [[38, 3100, 1800], [48, 10000, 15300], [62, 32000, 69900], [79, 76000, 233100]] }, "clayshop": { "nb": "Keramikkverkstedet", "en": "Pottery", "level": 37, "cost": 6800, "time": 21600, "makes": ["dish", "mug", "figure", "lamp"], "w": 2, "d": 2, "stars": [[41, 3300, 1800], [51, 11000, 16200], [65, 33000, 73800], [82, 76000, 246000]] }, "cannery": { "nb": "Hermetikkjøkkenet", "en": "Cannery", "level": 27, "cost": 3400, "time": 10800, "makes": ["pate", "terrine", "gravy", "salmonpot", "feast"], "w": 2, "d": 2, "stars": [[31, 2600, 1500], [41, 9100, 13500], [55, 29000, 60900], [72, 76000, 202800]] }, "freezer": { "nb": "Isbaren", "en": "Ice bar", "level": 18, "cost": 2200, "time": 5400, "makes": ["icecube", "berryice", "fishice", "puppybrew", "catnipbrew"], "w": 2, "d": 2, "stars": [[22, 2000, 1200], [32, 7500, 10800], [46, 25000, 49200], [63, 75000, 164100]] }, "party": { "nb": "Festkjøkkenet", "en": "Party kitchen", "level": 51, "cost": 12000, "time": 28800, "makes": ["pizza", "sushiroll", "pancake", "bento", "towercake"], "w": 2, "d": 2, "stars": [[55, 4200, 2100], [65, 13000, 17100], [79, 33000, 77700], [96, 76000, 259200]] }, "spa": { "nb": "Spaet", "en": "Pet spa", "level": 57, "cost": 18000, "time": 43200, "makes": ["bubble", "mask", "perfume", "scrub", "spaset"], "w": 2, "d": 2, "stars": [[61, 4600, 2100], [71, 13000, 17100], [85, 33000, 77700], [102, 76000, 259200]] }, "atelier": { "nb": "Motehuset", "en": "Fashion house", "level": 61, "cost": 24000, "time": 57600, "makes": ["fleecehat", "poncho", "silkbow", "gown", "boots"], "w": 2, "d": 2, "stars": [[65, 4800, 2100], [75, 13000, 17100], [89, 33000, 77700], [106, 76000, 259200]] }, "juicebar": { "nb": "Vannbaren", "en": "Water bar", "level": 69, "cost": 32000, "time": 72000, "makes": ["mintwater", "melonwater", "gingertea", "cocoshake", "goldbroth"], "w": 2, "d": 2, "stars": [[73, 4800, 2100], [83, 13000, 17100], [97, 33000, 77700], [114, 76000, 259200]] }, "jeweler": { "nb": "Skjellsmia", "en": "Shell jeweler", "level": 77, "cost": 45000, "time": 86400, "makes": ["shelltag", "charm", "bellset", "tiara", "trophy"], "w": 2, "d": 2, "stars": [[81, 4800, 2100], [91, 13000, 17100], [105, 33000, 77700], [118, 76000, 259200]] }, "goldoven": { "nb": "Gullbakeriet", "en": "Golden bakery", "level": 96, "cost": 70000, "time": 129600, "makes": ["goldbiscuit", "goldbread", "mushpie", "goldfeast", "dreamcake"], "w": 2, "d": 2, "stars": [[100, 4800, 2100], [110, 13000, 17100], [118, 33000, 77700], [118, 76000, 259200]] }, "net2": { "nb": "Fiskegarnet", "en": "Fishing net", "level": 14, "cost": 4500, "time": 4800, "gives": "fish", "amount": 3, "every": 1200, "w": 2, "d": 2, "stars": [[18, 1800, 1200], [28, 6800, 9600], [42, 23000, 43800], [59, 71000, 146700]], "of": "net", "n": 2 }, "net3": { "nb": "Fiskegarnet", "en": "Fishing net", "level": 25, "cost": 16000, "time": 26400, "gives": "fish", "amount": 3, "every": 1200, "w": 2, "d": 2, "stars": [[29, 2500, 1500], [39, 8800, 12900], [53, 28000, 58200], [70, 76000, 194400]], "of": "net", "n": 3 }, "drift2": { "nb": "Drivvedbua", "en": "Driftwood rack", "level": 17, "cost": 5100, "time": 5400, "gives": "wood", "amount": 3, "every": 2400, "w": 2, "d": 2, "stars": [[21, 2000, 1200], [31, 7300, 10500], [45, 25000, 47700], [62, 74000, 159600]], "of": "drift", "n": 2 }, "drift3": { "nb": "Drivvedbua", "en": "Driftwood rack", "level": 28, "cost": 17000, "time": 27600, "gives": "wood", "amount": 3, "every": 2400, "w": 2, "d": 2, "stars": [[32, 2700, 1500], [42, 9300, 13800], [56, 30000, 62100], [73, 76000, 207300]], "of": "drift", "n": 3 }, "box2": { "nb": "Gavekassen", "en": "Donation box", "level": 19, "cost": 5500, "time": 5400, "gives": "wool", "amount": 3, "every": 3600, "w": 2, "d": 1, "stars": [[23, 2100, 1200], [33, 7700, 11100], [47, 26000, 50400], [64, 76000, 168300]], "of": "box", "n": 2 }, "box3": { "nb": "Gavekassen", "en": "Donation box", "level": 30, "cost": 18000, "time": 28800, "gives": "wool", "amount": 3, "every": 3600, "w": 2, "d": 1, "stars": [[34, 2800, 1800], [44, 9700, 14400], [58, 31000, 64800], [75, 76000, 216000]], "of": "box", "n": 3 }, "hens2": { "nb": "Reddede høner", "en": "Rescued hens", "level": 24, "cost": 6500, "time": 6000, "gives": "egg", "amount": 4, "every": 5400, "w": 3, "d": 2, "stars": [[28, 2400, 1500], [38, 8600, 12600], [52, 28000, 57000], [69, 76000, 189900]], "of": "hens", "n": 2 }, "hens3": { "nb": "Reddede høner", "en": "Rescued hens", "level": 35, "cost": 20000, "time": 31200, "gives": "egg", "amount": 4, "every": 5400, "w": 3, "d": 2, "stars": [[39, 3100, 1800], [49, 11000, 15600], [63, 33000, 71100], [80, 76000, 237600]], "of": "hens", "n": 3 }, "hive2": { "nb": "Bikubene", "en": "Beehives", "level": 30, "cost": 7600, "time": 7200, "gives": "honey", "amount": 3, "every": 7200, "w": 2, "d": 1, "stars": [[34, 2800, 1800], [44, 9700, 14400], [58, 31000, 64800], [75, 76000, 216000]], "of": "hive", "n": 2 }, "hive3": { "nb": "Bikubene", "en": "Beehives", "level": 41, "cost": 23000, "time": 33600, "gives": "honey", "amount": 3, "every": 7200, "w": 2, "d": 1, "stars": [[45, 3500, 2100], [55, 12000, 17100], [69, 33000, 77700], [86, 76000, 259200]], "of": "hive", "n": 3 }, "goat2": { "nb": "Reddede geiter", "en": "Rescued goats", "level": 34, "cost": 8400, "time": 7200, "gives": "milk", "amount": 3, "every": 10800, "w": 3, "d": 3, "stars": [[38, 3100, 1800], [48, 10000, 15300], [62, 32000, 69900], [79, 76000, 233100]], "of": "goat", "n": 2 }, "goat3": { "nb": "Reddede geiter", "en": "Rescued goats", "level": 45, "cost": 25000, "time": 36000, "gives": "milk", "amount": 3, "every": 10800, "w": 3, "d": 3, "stars": [[49, 3800, 2100], [59, 12000, 17100], [73, 33000, 77700], [90, 76000, 259200]], "of": "goat", "n": 3 }, "clay2": { "nb": "Leirtaket", "en": "Clay bank", "level": 47, "cost": 11000, "time": 9000, "gives": "clay", "amount": 4, "every": 10800, "w": 2, "d": 2, "stars": [[51, 3900, 2100], [61, 13000, 17100], [75, 33000, 77700], [92, 76000, 259200]], "of": "clay", "n": 2 }, "clay3": { "nb": "Leirtaket", "en": "Clay bank", "level": 58, "cost": 31000, "time": 42000, "gives": "clay", "amount": 4, "every": 10800, "w": 2, "d": 2, "stars": [[62, 4600, 2100], [72, 13000, 17100], [86, 33000, 77700], [103, 76000, 259200]], "of": "clay", "n": 3 }, "shell2": { "nb": "Skjellbukta", "en": "Shell cove", "level": 65, "cost": 22000, "time": 11400, "gives": "shell", "amount": 4, "every": 7200, "w": 2, "d": 2, "stars": [[69, 4800, 2100], [79, 13000, 17100], [93, 33000, 77700], [110, 76000, 259200]], "of": "shell", "n": 2 }, "shell3": { "nb": "Skjellbukta", "en": "Shell cove", "level": 76, "cost": 45000, "time": 50400, "gives": "shell", "amount": 4, "every": 7200, "w": 2, "d": 2, "stars": [[80, 4800, 2100], [90, 13000, 17100], [104, 33000, 77700], [118, 76000, 259200]], "of": "shell", "n": 3 }, "alpaca2": { "nb": "Reddede alpakkaer", "en": "Rescued alpacas", "level": 72, "cost": 40000, "time": 12000, "gives": "fleece", "amount": 3, "every": 14400, "w": 3, "d": 3, "stars": [[76, 4800, 2100], [86, 13000, 17100], [100, 33000, 77700], [117, 76000, 259200]], "of": "alpaca", "n": 2 }, "spring2": { "nb": "Fjellkilden", "en": "Mountain spring", "level": 80, "cost": 60000, "time": 13200, "gives": "mineral", "amount": 4, "every": 10800, "w": 2, "d": 2, "stars": [[84, 4800, 2100], [94, 13000, 17100], [108, 33000, 77700], [118, 76000, 259200]], "of": "spring", "n": 2 }, "silk2": { "nb": "Silkehagen", "en": "Silk garden", "level": 90, "cost": 95000, "time": 14400, "gives": "silk", "amount": 3, "every": 21600, "w": 2, "d": 2, "stars": [[94, 4800, 2100], [104, 13000, 17100], [118, 33000, 77700], [118, 76000, 259200]], "of": "silk", "n": 2 }, "pot2": { "nb": "Fôrkjøkkenet", "en": "Feed kitchen", "level": 18, "cost": 5300, "time": 5400, "makes": ["mash", "kibble", "catfood", "stew", "pumpkinpot"], "w": 2, "d": 2, "stars": [[22, 2000, 1200], [32, 7500, 10800], [46, 25000, 49200], [63, 75000, 164100]], "of": "pot", "n": 2 }, "pot3": { "nb": "Fôrkjøkkenet", "en": "Feed kitchen", "level": 39, "cost": 22000, "time": 33000, "makes": ["mash", "kibble", "catfood", "stew", "pumpkinpot"], "w": 2, "d": 2, "stars": [[43, 3400, 2100], [53, 11000, 16800], [67, 33000, 76200], [84, 76000, 254700]], "of": "pot", "n": 3 }, "oven2": { "nb": "Godbitovnen", "en": "Treat oven", "level": 20, "cost": 5700, "time": 5400, "makes": ["biscuit", "fishbite", "cookie", "muffin", "cake"], "w": 2, "d": 2, "stars": [[24, 2200, 1200], [34, 7900, 11400], [48, 26000, 51600], [65, 76000, 172800]], "of": "oven", "n": 2 }, "oven3": { "nb": "Godbitovnen", "en": "Treat oven", "level": 41, "cost": 23000, "time": 33600, "makes": ["biscuit", "fishbite", "cookie", "muffin", "cake"], "w": 2, "d": 2, "stars": [[45, 3500, 2100], [55, 12000, 17100], [69, 33000, 77700], [86, 76000, 259200]], "of": "oven", "n": 3 }, "toys2": { "nb": "Lekebenken", "en": "Toy bench", "level": 22, "cost": 6100, "time": 6000, "makes": ["catnipbag", "chew", "mouse", "ball", "puzzle", "rope"], "w": 2, "d": 2, "stars": [[26, 2300, 1500], [36, 8200, 12000], [50, 27000, 54300], [67, 76000, 181200]], "of": "toys", "n": 2 }, "toys3": { "nb": "Lekebenken", "en": "Toy bench", "level": 43, "cost": 24000, "time": 34800, "makes": ["catnipbag", "chew", "mouse", "ball", "puzzle", "rope"], "w": 2, "d": 2, "stars": [[47, 3700, 2100], [57, 12000, 17100], [71, 33000, 77700], [88, 76000, 259200]], "of": "toys", "n": 3 }, "soap2": { "nb": "Såpekokeriet", "en": "Soap kitchen", "level": 26, "cost": 6900, "time": 6600, "makes": ["soap", "shampoo", "balm", "oil", "salve"], "w": 2, "d": 2, "stars": [[30, 2600, 1500], [40, 9000, 13200], [54, 29000, 59400], [71, 76000, 198600]], "of": "soap", "n": 2 }, "soap3": { "nb": "Såpekokeriet", "en": "Soap kitchen", "level": 47, "cost": 26000, "time": 36600, "makes": ["soap", "shampoo", "balm", "oil", "salve"], "w": 2, "d": 2, "stars": [[51, 3900, 2100], [61, 13000, 17100], [75, 33000, 77700], [92, 76000, 259200]], "of": "soap", "n": 3 }, "loom2": { "nb": "Vevstua", "en": "Weaving room", "level": 28, "cost": 7300, "time": 6600, "makes": ["blanket", "scarf", "linen", "bed"], "w": 2, "d": 2, "stars": [[32, 2700, 1500], [42, 9300, 13800], [56, 30000, 62100], [73, 76000, 207300]], "of": "loom", "n": 2 }, "loom3": { "nb": "Vevstua", "en": "Weaving room", "level": 49, "cost": 26000, "time": 37800, "makes": ["blanket", "scarf", "linen", "bed"], "w": 2, "d": 2, "stars": [[53, 4000, 2100], [63, 13000, 17100], [77, 33000, 77700], [94, 76000, 259200]], "of": "loom", "n": 3 }, "tea2": { "nb": "Urtestua", "en": "Herb room", "level": 31, "cost": 7800, "time": 7200, "makes": ["tea", "calm", "rosetea", "basket"], "w": 2, "d": 2, "stars": [[35, 2900, 1800], [45, 9900, 14400], [59, 31000, 66000], [76, 76000, 220200]], "of": "tea", "n": 2 }, "tea3": { "nb": "Urtestua", "en": "Herb room", "level": 52, "cost": 28000, "time": 39000, "makes": ["tea", "calm", "rosetea", "basket"], "w": 2, "d": 2, "stars": [[56, 4200, 2100], [66, 13000, 17100], [80, 33000, 77700], [97, 76000, 259200]], "of": "tea", "n": 3 }, "bench2": { "nb": "Snekkerboden", "en": "Carpentry shed", "level": 33, "cost": 8200, "time": 7200, "makes": ["sign", "bowl", "post", "house"], "w": 2, "d": 2, "stars": [[37, 3000, 1800], [47, 10000, 15000], [61, 32000, 68400], [78, 76000, 228900]], "of": "bench", "n": 2 }, "bench3": { "nb": "Snekkerboden", "en": "Carpentry shed", "level": 54, "cost": 29000, "time": 40200, "makes": ["sign", "bowl", "post", "house"], "w": 2, "d": 2, "stars": [[58, 4400, 2100], [68, 13000, 17100], [82, 33000, 77700], [99, 76000, 259200]], "of": "bench", "n": 3 }, "aid2": { "nb": "Førstehjelpen", "en": "First aid room", "level": 37, "cost": 9000, "time": 7800, "makes": ["bandage", "cone", "kit"], "w": 2, "d": 2, "stars": [[41, 3300, 1800], [51, 11000, 16200], [65, 33000, 73800], [82, 76000, 246000]], "of": "aid", "n": 2 }, "aid3": { "nb": "Førstehjelpen", "en": "First aid room", "level": 58, "cost": 31000, "time": 42000, "makes": ["bandage", "cone", "kit"], "w": 2, "d": 2, "stars": [[62, 4600, 2100], [72, 13000, 17100], [86, 33000, 77700], [103, 76000, 259200]], "of": "aid", "n": 3 }, "sew2": { "nb": "Systua", "en": "Sewing room", "level": 45, "cost": 11000, "time": 10800, "makes": ["bow", "coat", "harness", "sweater"], "w": 2, "d": 2, "stars": [[49, 3800, 2100], [59, 12000, 17100], [73, 33000, 77700], [90, 76000, 259200]], "of": "sew", "n": 2 }, "sew3": { "nb": "Systua", "en": "Sewing room", "level": 66, "cost": 33000, "time": 45600, "makes": ["bow", "coat", "harness", "sweater"], "w": 2, "d": 2, "stars": [[70, 4800, 2100], [80, 13000, 17100], [94, 33000, 77700], [111, 76000, 259200]], "of": "sew", "n": 3 }, "press2": { "nb": "Safteriet", "en": "Juice press", "level": 48, "cost": 11000, "time": 14400, "makes": ["smoothie", "greens", "juice", "seedbar"], "w": 2, "d": 2, "stars": [[52, 4000, 2100], [62, 13000, 17100], [76, 33000, 77700], [93, 76000, 259200]], "of": "press", "n": 2 }, "press3": { "nb": "Safteriet", "en": "Juice press", "level": 69, "cost": 33000, "time": 47400, "makes": ["smoothie", "greens", "juice", "seedbar"], "w": 2, "d": 2, "stars": [[73, 4800, 2100], [83, 13000, 17100], [97, 33000, 77700], [114, 76000, 259200]], "of": "press", "n": 3 }, "print2": { "nb": "Trykkeriet", "en": "Print shop", "level": 51, "cost": 14000, "time": 18000, "makes": ["card", "poster", "album"], "w": 2, "d": 2, "stars": [[55, 4200, 2100], [65, 13000, 17100], [79, 33000, 77700], [96, 76000, 259200]], "of": "print", "n": 2 }, "print3": { "nb": "Trykkeriet", "en": "Print shop", "level": 72, "cost": 33000, "time": 48600, "makes": ["card", "poster", "album"], "w": 2, "d": 2, "stars": [[76, 4800, 2100], [86, 13000, 17100], [100, 33000, 77700], [117, 76000, 259200]], "of": "print", "n": 3 }, "clayshop2": { "nb": "Keramikkverkstedet", "en": "Pottery", "level": 54, "cost": 17000, "time": 21600, "makes": ["dish", "mug", "figure", "lamp"], "w": 2, "d": 2, "stars": [[58, 4400, 2100], [68, 13000, 17100], [82, 33000, 77700], [99, 76000, 259200]], "of": "clayshop", "n": 2 }, "clayshop3": { "nb": "Keramikkverkstedet", "en": "Pottery", "level": 75, "cost": 34000, "time": 50400, "makes": ["dish", "mug", "figure", "lamp"], "w": 2, "d": 2, "stars": [[79, 4800, 2100], [89, 13000, 17100], [103, 33000, 77700], [118, 76000, 259200]], "of": "clayshop", "n": 3 }, "cannery2": { "nb": "Hermetikkjøkkenet", "en": "Cannery", "level": 44, "cost": 10000, "time": 10800, "makes": ["pate", "terrine", "gravy", "salmonpot", "feast"], "w": 2, "d": 2, "stars": [[48, 3700, 2100], [58, 12000, 17100], [72, 33000, 77700], [89, 76000, 259200]], "of": "cannery", "n": 2 }, "cannery3": { "nb": "Hermetikkjøkkenet", "en": "Cannery", "level": 65, "cost": 33000, "time": 45600, "makes": ["pate", "terrine", "gravy", "salmonpot", "feast"], "w": 2, "d": 2, "stars": [[69, 4800, 2100], [79, 13000, 17100], [93, 33000, 77700], [110, 76000, 259200]], "of": "cannery", "n": 3 }, "freezer2": { "nb": "Isbaren", "en": "Ice bar", "level": 35, "cost": 8600, "time": 7800, "makes": ["icecube", "berryice", "fishice", "puppybrew", "catnipbrew"], "w": 2, "d": 2, "stars": [[39, 3100, 1800], [49, 11000, 15600], [63, 33000, 71100], [80, 76000, 237600]], "of": "freezer", "n": 2 }, "freezer3": { "nb": "Isbaren", "en": "Ice bar", "level": 56, "cost": 30000, "time": 40800, "makes": ["icecube", "berryice", "fishice", "puppybrew", "catnipbrew"], "w": 2, "d": 2, "stars": [[60, 4500, 2100], [70, 13000, 17100], [84, 33000, 77700], [101, 76000, 259200]], "of": "freezer", "n": 3 }, "party2": { "nb": "Festkjøkkenet", "en": "Party kitchen", "level": 68, "cost": 30000, "time": 28800, "makes": ["pizza", "sushiroll", "pancake", "bento", "towercake"], "w": 2, "d": 2, "stars": [[72, 4800, 2100], [82, 13000, 17100], [96, 33000, 77700], [113, 76000, 259200]], "of": "party", "n": 2 }, "party3": { "nb": "Festkjøkkenet", "en": "Party kitchen", "level": 89, "cost": 60000, "time": 57000, "makes": ["pizza", "sushiroll", "pancake", "bento", "towercake"], "w": 2, "d": 2, "stars": [[93, 4800, 2100], [103, 13000, 17100], [117, 33000, 77700], [118, 76000, 259200]], "of": "party", "n": 3 }, "spa2": { "nb": "Spaet", "en": "Pet spa", "level": 74, "cost": 45000, "time": 43200, "makes": ["bubble", "mask", "perfume", "scrub", "spaset"], "w": 2, "d": 2, "stars": [[78, 4800, 2100], [88, 13000, 17100], [102, 33000, 77700], [118, 76000, 259200]], "of": "spa", "n": 2 }, "spa3": { "nb": "Spaet", "en": "Pet spa", "level": 95, "cost": 90000, "time": 59400, "makes": ["bubble", "mask", "perfume", "scrub", "spaset"], "w": 2, "d": 2, "stars": [[99, 4800, 2100], [109, 13000, 17100], [118, 33000, 77700], [118, 76000, 259200]], "of": "spa", "n": 3 }, "atelier2": { "nb": "Motehuset", "en": "Fashion house", "level": 78, "cost": 60000, "time": 57600, "makes": ["fleecehat", "poncho", "silkbow", "gown", "boots"], "w": 2, "d": 2, "stars": [[82, 4800, 2100], [92, 13000, 17100], [106, 33000, 77700], [118, 76000, 259200]], "of": "atelier", "n": 2 }, "juicebar2": { "nb": "Vannbaren", "en": "Water bar", "level": 86, "cost": 80000, "time": 72000, "makes": ["mintwater", "melonwater", "gingertea", "cocoshake", "goldbroth"], "w": 2, "d": 2, "stars": [[90, 4800, 2100], [100, 13000, 17100], [114, 33000, 77700], [118, 76000, 259200]], "of": "juicebar", "n": 2 }, "jeweler2": { "nb": "Skjellsmia", "en": "Shell jeweler", "level": 94, "cost": 110000, "time": 86400, "makes": ["shelltag", "charm", "bellset", "tiara", "trophy"], "w": 2, "d": 2, "stars": [[98, 4800, 2100], [108, 13000, 17100], [118, 33000, 77700], [118, 76000, 259200]], "of": "jeweler", "n": 2 }, "goldoven2": { "nb": "Gullbakeriet", "en": "Golden bakery", "level": 113, "cost": 180000, "time": 129600, "makes": ["goldbiscuit", "goldbread", "mushpie", "goldfeast", "dreamcake"], "w": 2, "d": 2, "stars": [[117, 4800, 2100], [118, 13000, 17100], [118, 33000, 77700], [118, 76000, 259200]], "of": "goldoven", "n": 2 } }, "wishes": { "food": { "nb": "drømmer om hjemmelaget mat", "en": "dreams of home cooking", "need": 1, "gain": 22, "wait": 2400, "dog": ["mash", "kibble", "stew", "pumpkinpot", "greens"], "cat": ["mash", "catfood", "stew", "pumpkinpot"] }, "treat": { "nb": "lukter en godbit", "en": "smells a treat", "need": 3, "gain": 10, "wait": 1800, "dog": ["biscuit", "cookie", "muffin", "seedbar"], "cat": ["fishbite", "smoothie"] }, "toy": { "nb": "vil leke med noe nytt", "en": "wants a new toy", "need": 5, "gain": 24, "wait": 3600, "dog": ["chew", "ball", "puzzle", "rope"], "cat": ["catnipbag", "mouse", "ball"] }, "cozy": { "nb": "vil ha det lunt", "en": "wants something cozy", "need": 4, "gain": 20, "wait": 5400, "dog": ["blanket", "bed", "scarf"], "cat": ["blanket", "bed"] }, "cuddle": { "nb": "vil kose", "en": "wants a cuddle", "need": 3, "gain": 12, "wait": 600, "dog": [], "cat": [] }, "play": { "nb": "vil leke", "en": "wants to play", "need": 5, "gain": 14, "wait": 900, "dog": [], "cat": [] } }, "goals": [{ "stat": "reap:carrot", "n": 4, "nb": "Høst 4 gulrøtter", "en": "Pick 4 carrots", "coins": 10, "xp": 6, "gems": 0, "go": "f0" }, { "stat": "make:mash", "n": 1, "nb": "Lag gulrotmos på fôrkjøkkenet", "en": "Make carrot mash in the feed kitchen", "coins": 15, "xp": 8, "gems": 0, "go": "w_pot" }, { "stat": "ticket", "n": 1, "nb": "Send den første pakken til et fosterhjem", "en": "Send your first parcel to a foster home", "coins": 25, "xp": 10, "gems": 1, "go": "w_orders" }, { "stat": "intake", "n": 1, "nb": "Ta imot et nytt dyr", "en": "Welcome a new animal", "coins": 20, "xp": 10, "gems": 0, "go": "pier" }, { "stat": "care", "n": 2, "nb": "Gi to dyr det de ber om", "en": "Give two animals what they ask for", "coins": 20, "xp": 10, "gems": 0, "go": "pet" }, { "stat": "dig", "n": 1, "nb": "Se hva et av dyrene har gravd fram", "en": "See what one of the animals has dug up", "coins": 15, "xp": 8, "gems": 0, "go": "finder", "new": 1 }, { "stat": "fill", "n": 1, "nb": "Fyll fellesskåla", "en": "Fill the shared food bowl", "coins": 20, "xp": 10, "gems": 0, "go": "w_dish0" }, { "stat": "sow", "n": 8, "nb": "Så i 8 bed", "en": "Plant 8 beds", "coins": 20, "xp": 10, "gems": 0, "go": "f0" }, { "stat": "make:kibble", "n": 3, "nb": "Lag 3 poser tørrfôr", "en": "Make 3 bags of kibble", "coins": 30, "xp": 12, "gems": 0, "go": "w_pot" }, { "stat": "built:2", "n": 1, "nb": "Bygg kattehylla", "en": "Build the cat shelf", "coins": 40, "xp": 15, "gems": 1, "go": "2" }, { "stat": "groom:bath", "n": 1, "nb": "Bad et skittent dyr", "en": "Bathe a dirty animal", "coins": 30, "xp": 12, "gems": 0, "go": "pet" }, { "stat": "own:net", "n": 1, "nb": "Sett ut fiskegarnet", "en": "Set out the fishing net", "coins": 20, "xp": 10, "gems": 0, "go": "shop:work" }, { "stat": "own:oven", "n": 1, "nb": "Bygg godbitovnen", "en": "Build the treat oven", "coins": 30, "xp": 12, "gems": 0, "go": "shop:work" }, { "stat": "make:biscuit", "n": 2, "nb": "Bak 2 porsjoner hundekjeks", "en": "Bake 2 batches of dog biscuits", "coins": 35, "xp": 14, "gems": 0, "go": "w_oven" }, { "stat": "guest", "n": 1, "nb": "Hjelp en besøkende", "en": "Help a visitor", "coins": 30, "xp": 12, "gems": 0, "go": "guest" }, { "stat": "home", "n": 2, "nb": "Finn hjem til 2 dyr", "en": "Find homes for 2 animals", "coins": 60, "xp": 25, "gems": 1, "go": "pet" }, { "stat": "house", "n": 1, "nb": "Oppgrader hovedhuset til nivå 2", "en": "Upgrade the main house to level 2", "coins": 60, "xp": 25, "gems": 1, "go": "h0" }, { "stat": "groom:vax", "n": 1, "nb": "Gi et dyr en vaksine", "en": "Give an animal a vaccine", "coins": 30, "xp": 12, "gems": 0, "go": "pet" }, { "stat": "beds", "n": 6, "nb": "Ha 6 bed i kjøkkenhagen", "en": "Own 6 garden beds", "coins": 30, "xp": 12, "gems": 0, "go": "shop:work" }, { "stat": "quick", "n": 3, "nb": "Gjør 3 hasteoppgaver", "en": "Finish 3 quick tasks", "coins": 45, "xp": 18, "gems": 0, "go": "tasks", "new": 1 }, { "stat": "ticket", "n": 4, "nb": "Send 4 pakker", "en": "Send 4 parcels", "coins": 50, "xp": 20, "gems": 0, "go": "w_orders" }, { "stat": "built:3", "n": 1, "nb": "Bygg et hunderom til", "en": "Build another dog room", "coins": 60, "xp": 25, "gems": 1, "go": "3" }, { "stat": "make:catfood", "n": 3, "nb": "Lag 3 porsjoner kattemat", "en": "Make 3 cat dinners", "coins": 50, "xp": 20, "gems": 0, "go": "w_pot" }, { "stat": "care", "n": 8, "nb": "Gi dyrene det de ber om, 8 ganger", "en": "Give animals what they ask for, 8 times", "coins": 50, "xp": 20, "gems": 0, "go": "pet" }, { "stat": "decor", "n": 2, "nb": "Kjøp 2 pynteting", "en": "Buy 2 decorations", "coins": 40, "xp": 15, "gems": 0, "go": "shop:dog" }, { "stat": "clear", "n": 3, "nb": "Rydd 3 steder på øya", "en": "Clear 3 spots on the island", "coins": 50, "xp": 20, "gems": 0, "go": "wild" }, { "stat": "toys", "n": 4, "nb": "Ha 4 ulike leker", "en": "Own 4 different toys", "coins": 50, "xp": 20, "gems": 0, "go": "shop:toys" }, { "stat": "own:toys", "n": 1, "nb": "Bygg lekebenken", "en": "Build the toy bench", "coins": 50, "xp": 20, "gems": 0, "go": "shop:work" }, { "stat": "today", "n": 3, "nb": "Gjør 3 av dagens oppgaver", "en": "Finish 3 tasks of the day", "coins": 50, "xp": 20, "gems": 0, "go": "tasks", "new": 1 }, { "stat": "make:catnipbag", "n": 2, "nb": "Sy 2 kattemynteputer", "en": "Sew 2 catnip pillows", "coins": 55, "xp": 22, "gems": 0, "go": "w_toys" }, { "stat": "built:5", "n": 1, "nb": "Bygg et katterom til", "en": "Build another cat room", "coins": 80, "xp": 30, "gems": 1, "go": "5" }, { "stat": "barn", "n": 1, "nb": "Gjør lageret større", "en": "Make the storage bigger", "coins": 60, "xp": 25, "gems": 1, "go": "w_barn" }, { "stat": "groom:tuck", "n": 2, "nb": "Bre et pledd over 2 som sover", "en": "Tuck in 2 sleeping animals", "coins": 55, "xp": 22, "gems": 0, "go": "sleeper", "new": 1 }, { "stat": "reap", "n": 60, "nb": "Høst 60 råvarer", "en": "Harvest 60 crops", "coins": 70, "xp": 28, "gems": 0, "go": "f0" }, { "stat": "own:drift", "n": 1, "nb": "Sett opp drivvedbua", "en": "Put up the driftwood rack", "coins": 50, "xp": 20, "gems": 0, "go": "shop:work" }, { "stat": "built:6", "n": 1, "nb": "Bygg vaskerommet", "en": "Build the washroom", "coins": 90, "xp": 35, "gems": 0, "go": "6" }, { "stat": "make:chew", "n": 3, "nb": "Lag 3 tyggepinner", "en": "Make 3 chew sticks", "coins": 70, "xp": 28, "gems": 0, "go": "w_toys" }, { "stat": "built:7", "n": 1, "nb": "Bygg Darias veterinærstue", "en": "Build Daria’s clinic", "coins": 110, "xp": 45, "gems": 2, "go": "7" }, { "stat": "ticket", "n": 10, "nb": "Send 10 pakker", "en": "Send 10 parcels", "coins": 110, "xp": 45, "gems": 0, "go": "w_orders" }, { "stat": "home", "n": 4, "nb": "Finn hjem til 4 dyr", "en": "Find homes for 4 animals", "coins": 140, "xp": 60, "gems": 1, "go": "pet" }, { "stat": "groom:comb", "n": 6, "nb": "Børst 6 ganger", "en": "Brush 6 times", "coins": 90, "xp": 36, "gems": 0, "go": "pet" }, { "stat": "dress", "n": 1, "nb": "Kle på et dyr", "en": "Dress an animal", "coins": 60, "xp": 24, "gems": 0, "go": "shop:wear" }, { "stat": "event", "n": 3, "nb": "Ordne opp i 3 hendelser", "en": "Sort out 3 surprises", "coins": 100, "xp": 40, "gems": 1, "go": "event" }, { "stat": "built:8", "n": 1, "nb": "Plant snusehagen", "en": "Plant the scent garden", "coins": 130, "xp": 50, "gems": 0, "go": "8" }, { "stat": "own:box", "n": 1, "nb": "Sett ut gavekassen", "en": "Set out the donation box", "coins": 70, "xp": 28, "gems": 0, "go": "shop:work" }, { "stat": "own:soap", "n": 1, "nb": "Bygg såpekokeriet", "en": "Build the soap kitchen", "coins": 110, "xp": 45, "gems": 0, "go": "shop:work" }, { "stat": "make:soap", "n": 3, "nb": "Kok 3 havresåper", "en": "Make 3 oat soaps", "coins": 110, "xp": 45, "gems": 0, "go": "w_soap" }, { "stat": "make:mouse", "n": 2, "nb": "Lag 2 ullmus", "en": "Make 2 woolly mice", "coins": 110, "xp": 45, "gems": 0, "go": "w_toys" }, { "stat": "level", "n": 10, "nb": "Nå nivå 10 og åpne havna øst", "en": "Reach level 10 and open the east harbor", "coins": 200, "xp": 80, "gems": 3, "go": "10" }, { "stat": "litter", "n": 1, "nb": "La det komme et kull i barnestua", "en": "Welcome a litter in the nursery", "coins": 220, "xp": 90, "gems": 1, "go": "nest", "new": 1 }, { "stat": "today", "n": 12, "nb": "Gjør 12 av dagens oppgaver", "en": "Finish 12 tasks of the day", "coins": 220, "xp": 90, "gems": 0, "go": "tasks", "new": 1 }, { "stat": "house", "n": 2, "nb": "Oppgrader hovedhuset til nivå 3", "en": "Upgrade the main house to level 3", "coins": 240, "xp": 95, "gems": 2, "go": "h0" }, { "stat": "adopted", "n": 6, "nb": "La familier adoptere 6 dyr", "en": "Let families adopt 6 animals", "coins": 260, "xp": 105, "gems": 1, "go": "family" }, { "stat": "built:10", "n": 1, "nb": "Bygg i havna øst", "en": "Build in the east harbor", "coins": 220, "xp": 90, "gems": 1, "go": "10" }, { "stat": "painted", "n": 1, "nb": "Mal et bygg i dine egne farger", "en": "Paint a building in your own colors", "coins": 200, "xp": 80, "gems": 1, "go": "style", "new": 2 }, { "stat": "own:loom", "n": 1, "nb": "Bygg vevstua", "en": "Build the weaving room", "coins": 170, "xp": 70, "gems": 0, "go": "shop:work" }, { "stat": "make:blanket", "n": 3, "nb": "Vev 3 pledd", "en": "Weave 3 blankets", "coins": 180, "xp": 75, "gems": 0, "go": "w_loom" }, { "stat": "ferry", "n": 1, "nb": "Last én hel ferge", "en": "Fill one whole ferry", "coins": 250, "xp": 100, "gems": 2, "go": "ferry" }, { "stat": "own:hens", "n": 1, "nb": "Gi de reddede hønene et hjem", "en": "Give the rescued hens a home", "coins": 180, "xp": 75, "gems": 0, "go": "shop:work" }, { "stat": "make:cookie", "n": 4, "nb": "Bak 4 gresskarkaker", "en": "Bake 4 pumpkin cookies", "coins": 190, "xp": 80, "gems": 0, "go": "w_oven" }, { "stat": "stars", "n": 1, "nb": "Gi en stasjon sin andre stjerne", "en": "Give a station its second star", "coins": 240, "xp": 95, "gems": 1, "go": "star", "new": 2 }, { "stat": "care", "n": 40, "nb": "Gi dyrene det de ber om, 40 ganger", "en": "Give animals what they ask for, 40 times", "coins": 220, "xp": 90, "gems": 1, "go": "pet" }, { "stat": "own:tea", "n": 1, "nb": "Bygg urtestua", "en": "Build the herb room", "coins": 220, "xp": 90, "gems": 0, "go": "shop:work" }, { "stat": "beds", "n": 14, "nb": "Ha 14 bed i kjøkkenhagen", "en": "Own 14 garden beds", "coins": 220, "xp": 90, "gems": 0, "go": "shop:work" }, { "stat": "mix", "n": 1, "nb": "Oppdag en ny blandingsrase", "en": "Discover a new cross", "coins": 300, "xp": 120, "gems": 1, "go": "nest", "new": 1 }, { "stat": "home", "n": 8, "nb": "Finn hjem til 8 dyr", "en": "Find homes for 8 animals", "coins": 320, "xp": 130, "gems": 2, "go": "pet" }, { "stat": "own:bench", "n": 1, "nb": "Bygg snekkerboden", "en": "Build the carpentry shed", "coins": 260, "xp": 105, "gems": 0, "go": "shop:work" }, { "stat": "make:sign", "n": 4, "nb": "Lag 4 navneskilt", "en": "Make 4 name signs", "coins": 260, "xp": 105, "gems": 0, "go": "w_bench" }, { "stat": "guest", "n": 25, "nb": "Hjelp 25 besøkende", "en": "Help 25 visitors", "coins": 280, "xp": 115, "gems": 1, "go": "guest" }, { "stat": "decor", "n": 15, "nb": "Kjøp 15 pynteting", "en": "Buy 15 decorations", "coins": 280, "xp": 115, "gems": 1, "go": "shop:green" }, { "stat": "own:aid", "n": 1, "nb": "Bygg førstehjelpen", "en": "Build the first aid room", "coins": 320, "xp": 130, "gems": 0, "go": "shop:work" }, { "stat": "dig", "n": 20, "nb": "Finn noe hver dag, 20 ganger", "en": "Find something each day, 20 times", "coins": 340, "xp": 130, "gems": 0, "go": "finder", "new": 1 }, { "stat": "level", "n": 20, "nb": "Nå nivå 20 og åpne Sørenga", "en": "Reach level 20 and open the south meadow", "coins": 400, "xp": 160, "gems": 4, "go": "20" }, { "stat": "clear", "n": 15, "nb": "Rydd 15 steder på øya", "en": "Clear 15 spots on the island", "coins": 360, "xp": 145, "gems": 1, "go": "wild" }, { "stat": "twins", "n": 1, "nb": "Skaff nummer to av en stasjon", "en": "Get a second one of any station", "coins": 400, "xp": 160, "gems": 2, "go": "shop:work", "new": 2 }, { "stat": "make:balm", "n": 5, "nb": "Lag 5 potekremer", "en": "Make 5 paw balms", "coins": 340, "xp": 140, "gems": 0, "go": "w_soap" }, { "stat": "own:goat", "n": 1, "nb": "Ta imot de reddede geitene", "en": "Welcome the rescued goats", "coins": 360, "xp": 145, "gems": 0, "go": "shop:work" }, { "stat": "mix", "n": 3, "nb": "Oppdag 3 blandingsraser", "en": "Discover 3 crosses", "coins": 420, "xp": 170, "gems": 1, "go": "nest", "new": 1 }, { "stat": "ferry", "n": 6, "nb": "Last 6 hele ferger", "en": "Fill 6 whole ferries", "coins": 420, "xp": 170, "gems": 2, "go": "ferry" }, { "stat": "make:cake", "n": 2, "nb": "Bak 2 bursdagskaker", "en": "Bake 2 birthday cakes", "coins": 400, "xp": 160, "gems": 1, "go": "w_oven" }, { "stat": "tier3", "n": 1, "nb": "Oppgrader et bygg til trinn 3", "en": "Upgrade a building to stage 3", "coins": 420, "xp": 170, "gems": 2, "go": "2" }, { "stat": "ticket", "n": 60, "nb": "Send 60 pakker", "en": "Send 60 parcels", "coins": 480, "xp": 190, "gems": 2, "go": "w_orders" }, { "stat": "today", "n": 50, "nb": "Gjør 50 av dagens oppgaver", "en": "Finish 50 tasks of the day", "coins": 500, "xp": 200, "gems": 1, "go": "tasks", "new": 1 }, { "stat": "own:sew", "n": 1, "nb": "Bygg systua", "en": "Build the sewing room", "coins": 460, "xp": 185, "gems": 0, "go": "shop:work" }, { "stat": "level", "n": 30, "nb": "Nå nivå 30 og åpne Fjordlia", "en": "Reach level 30 and open Fjord hill", "coins": 600, "xp": 240, "gems": 5, "go": "30" }, { "stat": "stars", "n": 8, "nb": "Samle 8 nye stjerner på stasjonene", "en": "Earn 8 new stars on your stations", "coins": 700, "xp": 280, "gems": 2, "go": "star", "new": 2 }, { "stat": "make:harness", "n": 4, "nb": "Sy 4 seler", "en": "Sew 4 harnesses", "coins": 560, "xp": 220, "gems": 0, "go": "w_sew" }, { "stat": "quick", "n": 60, "nb": "Gjør 60 hasteoppgaver", "en": "Finish 60 quick tasks", "coins": 560, "xp": 220, "gems": 0, "go": "tasks", "new": 1 }, { "stat": "home", "n": 20, "nb": "Finn hjem til 20 dyr", "en": "Find homes for 20 animals", "coins": 800, "xp": 320, "gems": 4, "go": "pet" }, { "stat": "own:print", "n": 1, "nb": "Bygg trykkeriet", "en": "Build the print shop", "coins": 620, "xp": 250, "gems": 0, "go": "shop:work" }, { "stat": "litter", "n": 8, "nb": "Ta imot 8 kull", "en": "Welcome 8 litters", "coins": 760, "xp": 300, "gems": 1, "go": "nest", "new": 1 }, { "stat": "own:clayshop", "n": 1, "nb": "Bygg keramikkverkstedet", "en": "Build the pottery", "coins": 680, "xp": 270, "gems": 0, "go": "shop:work" }, { "stat": "level", "n": 40, "nb": "Nå nivå 40 og åpne Nordstranda", "en": "Reach level 40 and open North beach", "coins": 900, "xp": 360, "gems": 6, "go": "40" }, { "stat": "care", "n": 400, "nb": "Gi dyrene det de ber om, 400 ganger", "en": "Give animals what they ask for, 400 times", "coins": 900, "xp": 360, "gems": 4, "go": "pet" }, { "stat": "make:lamp", "n": 3, "nb": "Lag 3 fyrlykter", "en": "Make 3 lighthouse lamps", "coins": 1000, "xp": 400, "gems": 2, "go": "w_clayshop" }, { "stat": "mix", "n": 5, "nb": "Oppdag 5 blandingsraser", "en": "Discover 5 crosses", "coins": 1400, "xp": 560, "gems": 2, "go": "nest", "new": 1 }, { "stat": "twins", "n": 6, "nb": "Skaff 6 ekstra stasjoner", "en": "Get 6 extra stations", "coins": 1600, "xp": 640, "gems": 3, "go": "shop:work", "new": 2 }, { "stat": "built:50", "n": 1, "nb": "Bygg fyrtårnet", "en": "Build the lighthouse", "coins": 2000, "xp": 800, "gems": 10, "go": "50" }, { "stat": "house", "n": 5, "nb": "Oppgrader hovedhuset til nivå 6", "en": "Upgrade the main house to level 6", "coins": 2000, "xp": 800, "gems": 6, "go": "h0" }, { "stat": "own:cannery", "n": 1, "nb": "Bygg hermetikkjøkkenet", "en": "Build the cannery", "coins": 1800, "xp": 720, "gems": 0, "go": "shop:work" }, { "stat": "dress", "n": 40, "nb": "Kle på dyrene 40 ganger", "en": "Dress animals 40 times", "coins": 1500, "xp": 600, "gems": 3, "go": "shop:wear" }, { "stat": "make:pizza", "n": 5, "nb": "Lag 5 hundepizzaer", "en": "Make 5 dog pizzas", "coins": 1700, "xp": 680, "gems": 0, "go": "w_party", "new": 1 }, { "stat": "home", "n": 60, "nb": "Finn hjem til 60 dyr", "en": "Find homes for 60 animals", "coins": 2400, "xp": 960, "gems": 8, "go": "pet" }, { "stat": "level", "n": 60, "nb": "Nå nivå 60", "en": "Reach level 60", "coins": 3000, "xp": 1200, "gems": 10, "go": "badges" }, { "stat": "stars", "n": 30, "nb": "Samle 30 nye stjerner på stasjonene", "en": "Earn 30 new stars on your stations", "coins": 3200, "xp": 1280, "gems": 3, "go": "star", "new": 2 }, { "stat": "make:bento", "n": 6, "nb": "Lag 6 turbokser", "en": "Make 6 hiking bentos", "coins": 2600, "xp": 1040, "gems": 0, "go": "w_party", "new": 1 }, { "stat": "today", "n": 200, "nb": "Gjør 200 av dagens oppgaver", "en": "Finish 200 tasks of the day", "coins": 3000, "xp": 1200, "gems": 2, "go": "tasks", "new": 1 }, { "stat": "own:freezer", "n": 1, "nb": "Bygg frysehuset", "en": "Build the freezer house", "coins": 2600, "xp": 1040, "gems": 0, "go": "shop:work" }, { "stat": "house", "n": 7, "nb": "Oppgrader hovedhuset til nivå 8", "en": "Upgrade the main house to level 8", "coins": 4000, "xp": 1600, "gems": 10, "go": "h0" }, { "stat": "own:spa", "n": 1, "nb": "Bygg dyrespaet", "en": "Build the pet spa", "coins": 3200, "xp": 1280, "gems": 0, "go": "shop:work" }, { "stat": "event", "n": 40, "nb": "Ordne opp i 40 hendelser", "en": "Sort out 40 surprises", "coins": 2000, "xp": 800, "gems": 3, "go": "event" }, { "stat": "make:poncho", "n": 5, "nb": "Sy 5 ponchoer", "en": "Sew 5 ponchos", "coins": 3800, "xp": 1500, "gems": 0, "go": "w_atelier", "new": 1 }, { "stat": "clear", "n": 50, "nb": "Rydd 50 steder på øya", "en": "Clear 50 spots on the island", "coins": 4200, "xp": 1680, "gems": 8, "go": "wild" }, { "stat": "ticket", "n": 400, "nb": "Send 400 pakker", "en": "Send 400 parcels", "coins": 5000, "xp": 2000, "gems": 10, "go": "w_orders" }, { "stat": "level", "n": 80, "nb": "Nå nivå 80", "en": "Reach level 80", "coins": 8000, "xp": 3200, "gems": 20, "go": "badges" }, { "stat": "stars", "n": 80, "nb": "Samle 80 nye stjerner på stasjonene", "en": "Earn 80 new stars on your stations", "coins": 9000, "xp": 3600, "gems": 5, "go": "star", "new": 2 }, { "stat": "make:charm", "n": 6, "nb": "Lag 6 lykkepoter", "en": "Make 6 lucky paw charms", "coins": 6000, "xp": 2400, "gems": 0, "go": "w_jeweler", "new": 1 }, { "stat": "make:perfume", "n": 6, "nb": "Lag 6 flasker rosenduft", "en": "Make 6 bottles of rose mist", "coins": 7000, "xp": 2800, "gems": 0, "go": "w_spa", "new": 1 }, { "stat": "own:jeweler", "n": 1, "nb": "Bygg gullsmeden", "en": "Build the jeweler", "coins": 6000, "xp": 2400, "gems": 0, "go": "shop:work" }, { "stat": "house", "n": 9, "nb": "Oppgrader hovedhuset til nivå 10", "en": "Upgrade the main house to level 10", "coins": 10000, "xp": 4000, "gems": 20, "go": "h0" }, { "stat": "home", "n": 100, "nb": "Finn hjem til 100 dyr", "en": "Find homes for 100 animals", "coins": 6000, "xp": 2400, "gems": 8, "go": "pet" }, { "stat": "make:goldbread", "n": 4, "nb": "Bak 4 gullbrød", "en": "Bake 4 golden loaves", "coins": 15000, "xp": 6000, "gems": 0, "go": "w_goldoven", "new": 1 }, { "stat": "level", "n": 100, "nb": "Nå nivå 100", "en": "Reach level 100", "coins": 16000, "xp": 6400, "gems": 40, "go": "badges" }, { "stat": "make:trophy", "n": 2, "nb": "Lag 2 vandrepokaler", "en": "Make 2 champion trophies", "coins": 20000, "xp": 8000, "gems": 0, "go": "w_jeweler", "new": 1 }, { "stat": "house", "n": 11, "nb": "Bygg det fineste hovedhuset", "en": "Build the finest main house", "coins": 25000, "xp": 10000, "gems": 50, "go": "h0" }, { "stat": "make:dreamcake", "n": 1, "nb": "Bak drømmekaka", "en": "Bake the dream cake", "coins": 30000, "xp": 12000, "gems": 0, "go": "w_goldoven", "new": 1 }, { "stat": "level", "n": 120, "nb": "Nå nivå 120", "en": "Reach level 120", "coins": 50000, "xp": 0, "gems": 100, "go": "badges" }], "badges": [{ "stat": "home", "nb": "Hjemfinner", "en": "Matchmaker", "line_nb": "Finn hjem til %d dyr", "line_en": "Find homes for %d animals", "n": [5, 40, 150] }, { "stat": "homecat", "nb": "Kattevenn", "en": "Cat friend", "line_nb": "Finn hjem til %d katter", "line_en": "Find homes for %d cats", "n": [3, 20, 75] }, { "stat": "homedog", "nb": "Hundevenn", "en": "Dog friend", "line_nb": "Finn hjem til %d hunder", "line_en": "Find homes for %d dogs", "n": [3, 20, 75] }, { "stat": "intake", "nb": "Åpen dør", "en": "Open door", "line_nb": "Ta imot %d dyr", "line_en": "Welcome %d animals", "n": [6, 45, 160] }, { "stat": "care", "nb": "Ser deg", "en": "I see you", "line_nb": "Gi dyrene det de ber om %d ganger", "line_en": "Give animals what they ask for %d times", "n": [30, 400, 2500] }, { "stat": "wish:cuddle", "nb": "Kosekroken", "en": "Cuddle corner", "line_nb": "Kos %d ganger", "line_en": "Cuddle %d times", "n": [15, 150, 900] }, { "stat": "groom:comb", "nb": "Blank pels", "en": "Shiny coat", "line_nb": "Børst %d ganger", "line_en": "Brush %d times", "n": [12, 120, 700] }, { "stat": "wish:play", "nb": "Lekesjef", "en": "Head of play", "line_nb": "Lek %d ganger", "line_en": "Play %d times", "n": [12, 120, 700] }, { "stat": "wish:food", "nb": "Full skål", "en": "Full bowl", "line_nb": "Server %d måltider", "line_en": "Serve %d meals", "n": [10, 120, 800] }, { "stat": "wish:toy", "nb": "Leketøysdag", "en": "Toy day", "line_nb": "Gi bort %d leker", "line_en": "Give %d toys", "n": [5, 60, 400] }, { "stat": "wish:cozy", "nb": "Lunt og godt", "en": "Snug", "line_nb": "Gi bort %d pledd og senger", "line_en": "Give %d blankets and beds", "n": [4, 50, 300] }, { "stat": "groom:bath", "nb": "Badedag", "en": "Bath day", "line_nb": "Vask %d dyr", "line_en": "Bathe %d animals", "n": [4, 50, 300] }, { "stat": "wish:treat", "nb": "Godbitsjef", "en": "Treat time", "line_nb": "Gi %d godbiter", "line_en": "Give %d treats", "n": [6, 80, 500] }, { "stat": "reap", "nb": "Grønne fingre", "en": "Green fingers", "line_nb": "Høst %d råvarer", "line_en": "Harvest %d crops", "n": [100, 1500, 9000] }, { "stat": "reap:carrot", "nb": "Gulrotkongen", "en": "Carrot royalty", "line_nb": "Høst %d gulrøtter", "line_en": "Harvest %d carrots", "n": [50, 400, 2000] }, { "stat": "reap:catnip", "nb": "Mynteekspert", "en": "Catnip expert", "line_nb": "Høst %d kattemynte", "line_en": "Harvest %d catnip", "n": [20, 200, 900] }, { "stat": "reap:pumpkin", "nb": "Gresskartid", "en": "Pumpkin time", "line_nb": "Høst %d gresskar", "line_en": "Harvest %d pumpkins", "n": [10, 120, 600] }, { "stat": "reap:lavender", "nb": "Lilla åker", "en": "Purple field", "line_nb": "Høst %d lavendel", "line_en": "Harvest %d lavender", "n": [10, 100, 500] }, { "stat": "reap:cloudberry", "nb": "Multemyra", "en": "Cloudberry bog", "line_nb": "Høst %d multer", "line_en": "Harvest %d cloudberries", "n": [6, 60, 300] }, { "stat": "make", "nb": "Flittige poter", "en": "Busy paws", "line_nb": "Lag %d varer", "line_en": "Make %d goods", "n": [30, 500, 3000] }, { "stat": "make:biscuit", "nb": "Bakemester", "en": "Master baker", "line_nb": "Bak %d hundekjeks", "line_en": "Bake %d dog biscuits", "n": [10, 100, 500] }, { "stat": "make:blanket", "nb": "Vevmester", "en": "Master weaver", "line_nb": "Vev %d pledd", "line_en": "Weave %d blankets", "n": [5, 60, 300] }, { "stat": "make:cake", "nb": "Hipp hurra", "en": "Hip hooray", "line_nb": "Bak %d bursdagskaker", "line_en": "Bake %d birthday cakes", "n": [2, 20, 100] }, { "stat": "make:kit", "nb": "Trygge hender", "en": "Safe hands", "line_nb": "Pakk %d førstehjelpsskrin", "line_en": "Pack %d first aid kits", "n": [2, 20, 100] }, { "stat": "take", "nb": "Fjordens gaver", "en": "Gifts of the fjord", "line_nb": "Hent %d ting fra garn, kasser og kuber", "line_en": "Collect %d things from nets, boxes and hives", "n": [30, 400, 2500] }, { "stat": "take:fish", "nb": "Garnmester", "en": "Net master", "line_nb": "Hent %d fisk", "line_en": "Collect %d fish", "n": [20, 250, 1200] }, { "stat": "take:egg", "nb": "Hønsevakt", "en": "Hen keeper", "line_nb": "Hent %d egg", "line_en": "Collect %d eggs", "n": [12, 150, 800] }, { "stat": "ticket", "nb": "På veien", "en": "On the road", "line_nb": "Send %d pakker", "line_en": "Send %d parcels", "n": [10, 120, 700] }, { "stat": "ferry", "nb": "Fergemann", "en": "Ferry crew", "line_nb": "Last %d hele ferger", "line_en": "Fill %d whole ferries", "n": [2, 20, 100] }, { "stat": "crate", "nb": "Kassestabler", "en": "Crate stacker", "line_nb": "Fyll %d kasser", "line_en": "Fill %d crates", "n": [12, 150, 800] }, { "stat": "guest", "nb": "God vert", "en": "Good host", "line_nb": "Hjelp %d besøkende", "line_en": "Help %d visitors", "n": [10, 120, 600] }, { "stat": "decor", "nb": "Innredningsglad", "en": "Decorator", "line_nb": "Kjøp %d pynteting", "line_en": "Buy %d decorations", "n": [5, 40, 150] }, { "stat": "rare", "nb": "Skattejeger", "en": "Treasure hunter", "line_nb": "Skaff %d sjeldne ting", "line_en": "Own %d rare items", "n": [1, 6, 18] }, { "stat": "beds", "nb": "Storbonde", "en": "Big garden", "line_nb": "Ha %d bed", "line_en": "Own %d garden beds", "n": [8, 18, 30] }, { "stat": "built", "nb": "Byggmester", "en": "Master builder", "line_nb": "Reis %d bygg", "line_en": "Put up %d buildings", "n": [5, 20, 44] }, { "stat": "tier3", "nb": "Ferdig pusset", "en": "Polished", "line_nb": "Ha %d bygg på trinn 3", "line_en": "Have %d buildings at stage 3", "n": [1, 10, 30] }, { "stat": "works", "nb": "Verkstedsgate", "en": "Workshop street", "line_nb": "Ha %d verksteder", "line_en": "Own %d workshops", "n": [3, 7, 12] }, { "stat": "barn", "nb": "Plass til alt", "en": "Room for it all", "line_nb": "Utvid lageret %d ganger", "line_en": "Extend the storage %d times", "n": [2, 8, 20] }, { "stat": "level", "nb": "Fjordhelt", "en": "Fjord hero", "line_nb": "Nå nivå %d", "line_en": "Reach level %d", "n": [10, 25, 50] }, { "stat": "letters", "nb": "Brevvenn", "en": "Pen friend", "line_nb": "Les %d brev", "line_en": "Read %d letters", "n": [3, 25, 100] }, { "stat": "earned", "nb": "Sparegris", "en": "Piggy bank", "line_nb": "Tjen %d mynter", "line_en": "Earn %d coins", "n": [2000, 30000, 250000] }, { "stat": "maps", "nb": "Verdensvant", "en": "Traveler", "line_nb": "Ha %d kart", "line_en": "Own %d maps", "n": [2, 4, 6] }, { "stat": "groom:clip", "nb": "Dyrefrisør", "en": "Pet stylist", "line_nb": "Klipp %d pelser", "line_en": "Trim %d coats", "n": [4, 60, 350] }, { "stat": "groom:nails", "nb": "Kloklipper", "en": "Nail artist", "line_nb": "Klipp klør %d ganger", "line_en": "Trim nails %d times", "n": [4, 60, 350] }, { "stat": "groom:vax", "nb": "Friske dyr", "en": "Healthy friends", "line_nb": "Gi %d vaksiner", "line_en": "Give %d vaccines", "n": [6, 90, 450] }, { "stat": "fill", "nb": "Aldri tomt", "en": "Never empty", "line_nb": "Fyll skålene %d ganger", "line_en": "Fill the bowls %d times", "n": [10, 150, 900] }, { "stat": "event", "nb": "Alltid klar", "en": "Always ready", "line_nb": "Ordne opp i %d hendelser", "line_en": "Sort out %d surprises", "n": [5, 80, 500] }, { "stat": "adopted", "nb": "Familiekveld", "en": "Family matters", "line_nb": "La familier adoptere %d dyr", "line_en": "Let families adopt %d animals", "n": [5, 60, 300] }, { "stat": "dress", "nb": "Garderobesjef", "en": "Head of style", "line_nb": "Kle på dyr %d ganger", "line_en": "Dress animals %d times", "n": [5, 60, 300] }, { "stat": "toys", "nb": "Lekekassa", "en": "Toy box", "line_nb": "Ha %d ulike leker", "line_en": "Own %d different toys", "n": [4, 15, 30] }, { "stat": "clear", "nb": "Ryddegjengen", "en": "Clearing crew", "line_nb": "Rydd %d steder på øya", "line_en": "Clear %d spots on the island", "n": [8, 30, 60] }, { "stat": "house", "nb": "Drømmehuset", "en": "Dream house", "line_nb": "Oppgrader hovedhuset %d ganger", "line_en": "Upgrade the main house %d times", "n": [2, 6, 11] }, { "stat": "gift", "nb": "Raus venn", "en": "Generous friend", "line_nb": "Gi venner %d gaver", "line_en": "Give friends %d gifts", "n": [3, 40, 200] }, { "stat": "named", "nb": "Navnedag", "en": "Name day", "line_nb": "Gi %d dyr et nytt navn", "line_en": "Give %d animals a new name", "n": [2, 20, 80] }, { "stat": "litter", "nb": "Barnestua", "en": "The nursery", "line_nb": "Ta imot %d kull", "line_en": "Welcome %d litters", "n": [1, 12, 50] }, { "stat": "mix", "nb": "Raseboka", "en": "Book of crosses", "line_nb": "Oppdag %d blandingsraser", "line_en": "Discover %d crosses", "n": [2, 12, 28] }, { "stat": "grown", "nb": "Hvor ble tiden av", "en": "They grow up so fast", "line_nb": "Følg %d små til de er voksne", "line_en": "See %d little ones grow up", "n": [2, 20, 100] }, { "stat": "groom:tuck", "nb": "God natt", "en": "Sweet dreams", "line_nb": "Bre pledd over %d som sover", "line_en": "Tuck in %d sleeping animals", "n": [5, 80, 500] }, { "stat": "stars", "nb": "Fem stjerner", "en": "Five-star shelter", "line_nb": "Samle %d nye stjerner", "line_en": "Earn %d new stars", "n": [5, 40, 160] }, { "stat": "twins", "nb": "Dobbelt opp", "en": "Double up", "line_nb": "Ha %d ekstra stasjoner", "line_en": "Own %d extra stations", "n": [2, 12, 35] }, { "stat": "today", "nb": "Hver dag teller", "en": "Every day counts", "line_nb": "Gjør %d av dagens oppgaver", "line_en": "Finish %d tasks of the day", "n": [12, 150, 900] }, { "stat": "quick", "nb": "Rask i svingene", "en": "Quick on your paws", "line_nb": "Gjør %d hasteoppgaver", "line_en": "Finish %d quick tasks", "n": [20, 300, 2000] }, { "stat": "dig", "nb": "Snusehelten", "en": "Super sniffer", "line_nb": "Finn noe %d dager", "line_en": "Find something on %d days", "n": [7, 60, 300] }], "guests": [["Solveig", "Sally"], ["Olav", "Oliver"], ["Ingrid", "Iris"], ["Magne", "Magnus"], ["Aisha", "Aisha"], ["Leif", "Leo"], ["Tuva", "Tessa"], ["Minh", "Minh"], ["Ragnhild", "Rose"], ["Jonas", "Jonah"], ["Selma", "Selma"], ["Anders", "Andy"], ["Amina", "Amina"], ["Samuel", "Samuel"], ["Arne", "Arnold"], ["Mei", "Mei"], ["Kenji", "Kenji"], ["Sunniva", "Summer"], ["Priya", "Priya"], ["Bjørn", "Ben"], ["Leila", "Leila"], ["Mateo", "Mateo"], ["Astrid", "Astrid"], ["Kwame", "Kwame"], ["Camila", "Camila"], ["Tomasz", "Tomasz"], ["Naomi", "Naomi"], ["Oskar", "Oskar"], ["Greta", "Greta"], ["Omar", "Omar"], ["Imani", "Imani"], ["Felix", "Felix"], ["Freya", "Freya"], ["Rafael", "Rafael"], ["Linh", "Linh"], ["Viktor", "Viktor"], ["Dalia", "Dalia"], ["Hugo", "Hugo"], ["Zofia", "Zofia"], ["Emre", "Emre"], ["Vilde", "Vilde"], ["Kofi", "Kofi"], ["Ximena", "Ximena"], ["Stefan", "Stefan"]], "beds": { "start": 4, "most": 30 }, "fixed": { "orders": [-3, 4, 0, 3, 2], "barn": [-15, 5, 0, 3, 3] }, "star": { "speed": [1, 0.95, 0.9, 0.85, 0.8], "slots": [0, 0, 1, 1, 2], "more": [0, 0, 1, 1, 2] }, "help": { "pot": [11, 1], "oven": [38, 9], "toys": [19, 2], "soap": [6, 26], "loom": [16, 21], "tea": [8, 24], "bench": [15, 34], "freezer": [46, 44], "aid": [7, 32], "cannery": [43, 35], "sew": [37, 12], "press": [29, 31], "print": [36, 17], "clayshop": [49, 39], "party": [45, 41], "spa": [14], "atelier": [27], "juicebar": [42], "jeweler": [33], "goldoven": [50], "net": [25], "drift": [47, 10], "box": [13, 3], "hens": [18], "hive": [48], "goat": [28], "clay": [30], "shell": [40], "alpaca": [23], "spring": [22], "silk": [20, 5] }, "style": { "walls": [["Som ny", "Original", "", 1], ["Fløte", "Cream", "fbeed2", 1], ["Sjøgrønn", "Seafoam", "6fb3ad", 1], ["Rose", "Rose", "e79d9c", 1], ["Sol", "Sunshine", "f1c35c", 1], ["Salvie", "Sage", "a3bd84", 1], ["Himmel", "Sky", "93c1e2", 1], ["Lavendel", "Lavender", "b9a6dc", 2], ["Kalkhvit", "Chalk white", "f8f4ea", 2], ["Midnatt", "Midnight", "3a5179", 3], ["Perle", "Pearl", "efe6e4", 4], ["Champagne", "Champagne", "ecd3a0", 5]], "roofs": [["Som ny", "Original", "", 1], ["Teglrød", "Brick red", "c9573f", 1], ["Skifer", "Slate", "5a6670", 1], ["Fjord", "Fjord", "3d8c93", 1], ["Skog", "Forest", "4f7f49", 1], ["Plomme", "Plum", "80598a", 1], ["Honning", "Honey", "dc9c3b", 1], ["Rosa", "Blush", "dd8f98", 2], ["Natt", "Night", "31405c", 2], ["Snø", "Snow", "f1ede4", 3], ["Irr", "Copper green", "86bda9", 4], ["Gull", "Gold", "f0b63e", 5]], "kits": [["Hage", "Garden"], ["Kyst", "Seaside"], ["Hotell", "Grand hotel"]], "price": [40, 10] } };
var itemLimit = 480;
function tile(x, z) {
    var line = groundData.map[z - groundData.origin[1]];
    return (line && line.charAt(x - groundData.origin[0])) || " ";
}
function zoneOf(id) {
    return groundData.areaof[id];
}
function footprint(x, z, w, d, r) {
    var a = r % 2 ? d : w, b = r % 2 ? w : d;
    return [x - Math.floor(a / 2), z - Math.floor(b / 2), a, b];
}
function buildingWidth(id) {
    return groundData.wide.indexOf(Number(id)) >= 0 ? 6 : 4;
}
// Every plot in an open area has a place, built or not. New areas start from the plan.
function plan(lvl, saved) {
    var spots = {};
    groundData.homes.forEach(function (p, i) {
        spots["h" + i] = saved["h" + i] || p;
    });
    for (var id in groundData.plots)
        if (groundData.docks.indexOf(Number(id)) < 0 &&
            lvl >= groundData.zones[zoneOf(Number(id))][0])
            spots[id] = saved[id] || groundData.plots[id];
    return spots;
}
// Cells are numbered row by row; typed lists keep this quick inside the game server.
// Uncleared stumps and rocks fill one cell each. Clearing gets dearer further from the pier.
function clearCost(zone) {
    return [60, 220, 800, 2400, 6000][zone];
}
function groundError(g, lvl, cleared) {
    var open = 0;
    while (open + 1 < groundData.zones.length &&
        lvl >= groundData.zones[open + 1][0])
        open++;
    var left = groundData.origin[0], top = groundData.origin[1], wide = groundData.map[0].length, high = groundData.map.length, used = [[], []], solid = [];
    var lay = function (box, layer, walk) {
        for (var z = box[1]; z < box[1] + box[3]; z++)
            for (var x = box[0]; x < box[0] + box[2]; x++) {
                var area = "abcdefghij".indexOf(tile(x, z)), at = (z - top) * wide + x - left;
                if (area < 0 || area > open)
                    return "LAND";
                if (used[layer][at])
                    return "OVERLAP";
                used[layer][at] = true;
                if (layer && !walk)
                    solid[at] = true;
            }
        return "";
    };
    var valid = function (p) {
        return p.every(function (n) { return typeof n === "number" && isFinite(n) && n % 1 === 0; }) &&
            p[2] >= 0 &&
            p[2] < 4;
    };
    if (cleared)
        groundData.wild.forEach(function (w, i) {
            if (cleared[i] || w[3] > open)
                return;
            var at = (w[2] - top) * wide + w[1] - left;
            used[0][at] = used[1][at] = solid[at] = true;
        });
    var doors = [];
    for (var id in g.spots) {
        var p = g.spots[id];
        if (p.length !== 3 || !valid(p))
            return "SHAPE";
        // Garden beds (f0, f1 ...) can be walked on; workshops (w_...) have no door to keep clear.
        var own = /^[fw]/.test(id) ? stationSize(id) : null, b = footprint(p[0], p[1], own ? own[0] : buildingWidth(id), own ? own[1] : 4, p[2]), bad = lay(b, 1, id.charAt(0) === "f");
        if (bad)
            return bad;
        if (own)
            continue;
        var door = [
            [p[0], b[1] + b[3]],
            [b[0] + b[2], p[1]],
            [p[0], b[1] - 1],
            [b[0] - 1, p[1]],
        ][p[2]];
        doors.push((door[1] - top) * wide + door[0] - left);
    }
    for (var _i = 0, _a = g.decor; _i < _a.length; _i++) {
        var t = _a[_i];
        var c = Object.prototype.hasOwnProperty.call(groundData.catalog, t[0])
            ? groundData.catalog[t[0]]
            : null;
        if (t.length !== 4 || !c || !valid(t.slice(1)))
            return "SHAPE";
        var bad = lay(footprint(t[1], t[2], c.w, c.d, t[3]), c.layer, !!c.walk);
        if (bad)
            return bad;
    }
    // Staff and animals must be able to walk from the pier to every door.
    var land = groundData.map.join(""), seen = [], queue = [(7 - top) * wide - left];
    while (queue.length) {
        var at = queue.pop();
        if (at < 0 || at >= wide * high || seen[at] || solid[at])
            continue;
        var c = land.charAt(at);
        if (c === " " || c === "#")
            continue;
        seen[at] = true;
        // The outer columns are sea, so rows never run into each other.
        queue.push(at - 1, at + 1, at - wide, at + wide);
    }
    return doors.every(function (at) { return seen[at]; }) ? "" : "DOOR";
}
// Nearest free place, ring by ring. Used for new stations and for shelters from before they existed.
function freeSpot(g, lvl, w, d, x0, z0, cleared) {
    var used = {}, fill = function (b) {
        for (var x = b[0]; x < b[0] + b[2]; x++)
            for (var z = b[1]; z < b[1] + b[3]; z++)
                used[x + "," + z] = true;
    };
    var open = 0;
    while (open + 1 < groundData.zones.length &&
        lvl >= groundData.zones[open + 1][0])
        open++;
    for (var id in g.spots) {
        var p = g.spots[id], own = /^[fw]/.test(id) ? stationSize(id) : [buildingWidth(id), 4], b = footprint(p[0], p[1], own[0], own[1], p[2]);
        fill(b);
        // Leave the step in front of a door free.
        if (!/^[fw]/.test(id)) {
            used[p[0] + "," + (b[1] + b[3])] = true;
            used[p[0] - 1 + "," + (b[1] + b[3])] = true;
        }
    }
    for (var _i = 0, _a = g.decor; _i < _a.length; _i++) {
        var t = _a[_i];
        var c = groundData.catalog[t[0]];
        if (c && c.layer)
            fill(footprint(t[1], t[2], c.w, c.d, t[3]));
    }
    if (cleared)
        groundData.wild.forEach(function (c, i) {
            if (!cleared[i])
                used[c[1] + "," + c[2]] = true;
        });
    for (var ring = 0; ring < 60; ring++)
        for (var dz = -ring; dz <= ring; dz++)
            for (var dx = -ring; dx <= ring; dx++) {
                if (Math.max(Math.abs(dx), Math.abs(dz)) !== ring)
                    continue;
                var b = footprint(x0 + dx, z0 + dz, w, d, 0);
                var ok = true;
                for (var x = b[0]; ok && x < b[0] + b[2]; x++)
                    for (var z = b[1]; ok && z < b[1] + b[3]; z++) {
                        var area = "abcdefghij".indexOf(tile(x, z));
                        ok = area >= 0 && area <= open && !used[x + "," + z];
                    }
                if (ok)
                    return [x0 + dx, z0 + dz, 0];
            }
    throw Error("LAND");
}
function placed(g) {
    var n = {};
    for (var _i = 0, _a = g.decor; _i < _a.length; _i++) {
        var t = _a[_i];
        n[t[0]] = (n[t[0]] || 0) + 1;
    }
    return n;
}
// Shelters from before the wild ground: whatever already stands somewhere has been cleared.
function wild(s) {
    if (s.cleared)
        return;
    s.cleared = {};
    var busy = {}, fill = function (b) {
        for (var x = b[0]; x < b[0] + b[2]; x++)
            for (var z = b[1]; z < b[1] + b[3]; z++)
                busy[x + "," + z] = true;
    };
    for (var id in s.ground.spots) {
        var p = s.ground.spots[id], own = /^[fw]/.test(id) ? stationSize(id) : [buildingWidth(id), 4];
        fill(footprint(p[0], p[1], own[0], own[1], p[2]));
    }
    for (var _i = 0, _a = s.ground.decor; _i < _a.length; _i++) {
        var t = _a[_i];
        var c = groundData.catalog[t[0]];
        if (c)
            fill(footprint(t[1], t[2], c.w, c.d, t[3]));
    }
    groundData.wild.forEach(function (w, i) {
        if (busy[w[1] + "," + w[2]])
            s.cleared[i] = 1;
    });
    if (groundError(s.ground, level(s.xp), s.cleared))
        // A doorway would be blocked by something new. Then the old shelter keeps all of its ground.
        groundData.wild.forEach(function (w, i) {
            s.cleared[i] = 1;
        });
}
function clearWild(s, a, now) {
    var p = a.split(":"), n = Number(p[1]), w = groundData.wild[n];
    if (!w || !s.cleared || s.cleared[n])
        throw Error("ACTION");
    if (level(s.xp) < groundData.zones[w[3]][0])
        throw Error("LOCKED");
    var cost = clearCost(w[3]);
    if (Number(p[2]) !== cost)
        throw Error("PRICE");
    credit(s, "clear:" + n, -cost, now);
    s.cleared[n] = 1;
    award(s, 6 + 10 * w[3]);
    count(s, "clear");
    luck(s, "clear");
    // Under every seventh one something shiny.
    if (dice(s, "under", String(n)) < 0.15)
        s.gems++;
    s.gridRevision = (s.gridRevision || 0) + 1;
}
// Runs on every request. Opens the plan for new areas and hands over their first items.
// Nobody can build on closed ground, so a new area always has room for its own set
// (tools/ground.py proves the full plan). Only saves from before this rule can clash.
function grounds(s) {
    var lvl = level(s.xp), moved = !s.ground && s.layout;
    if (!s.ground) {
        var saved_1 = {};
        (s.layout || []).forEach(function (p, i) {
            saved_1["h" + i] = [p.x, p.z, p.r];
        });
        s.ground = { spots: plan(1, saved_1), decor: [] };
        if (moved && groundError(s.ground, 1))
            s.ground.spots = plan(1, {});
        delete s.layout;
        s.items = {};
        s.areas = 0;
    }
    while (s.areas < groundData.zones.length &&
        lvl >= groundData.zones[s.areas][0]) {
        var kept_1 = s.ground.spots;
        s.ground.spots = plan(groundData.zones[s.areas][0], kept_1);
        for (var id in kept_1)
            if (/^[fw]/.test(id))
                s.ground.spots[id] = kept_1[id];
        var set = groundData.sets[s.areas];
        for (var _i = 0, set_1 = set; _i < set_1.length; _i++) {
            var t = set_1[_i];
            s.items[t[0]] = (s.items[t[0]] || 0) + 1;
            var more = s.ground.decor.concat([t]);
            if (!moved ||
                s.areas ||
                !groundError({ spots: s.ground.spots, decor: more }, lvl))
                s.ground.decor = more;
        }
        s.areas++;
    }
}
function saveGround(s, text, now) {
    if (text.length > 28000)
        throw Error("LAYOUT");
    var g = JSON.parse(text);
    if (!g || !g.spots || !Array.isArray(g.decor) || g.decor.length > itemLimit)
        throw Error("LAYOUT");
    var lvl = level(s.xp), want = Object.keys(plan(lvl, {})).concat(stations(s)).sort().join();
    if (Object.keys(g.spots).sort().join() !== want)
        throw Error("LAYOUT");
    for (var id in g.spots)
        if (!Array.isArray(g.spots[id]))
            throw Error("LAYOUT");
    for (var _i = 0, _a = g.decor; _i < _a.length; _i++) {
        var t = _a[_i];
        if (!Array.isArray(t))
            throw Error("LAYOUT");
    }
    var bad = groundError(g, lvl, s.cleared);
    if (bad)
        throw Error(bad);
    var count = placed(g);
    for (var k in count)
        if (count[k] > (s.items[k] || 0))
            throw Error("STOCK");
    var before = s.ground.decor;
    s.ground = { spots: g.spots, decor: g.decor };
    siteWork(s, before, g.decor, now);
    // Keep occupied houses through rotation, reordering and moves. Stored homes release their residents.
    var matches = function (a, b) { return a[0] === b[0] && a[1] === b[1] && a[2] === b[2]; };
    var moves = {};
    var _loop_1 = function (c) {
        if (!c.den || g.decor.some(function (t) { return matches(t, c.den); }))
            return "continue";
        var kind = c.den[0];
        if (!moves[kind]) {
            var gone = before.filter(function (t) { return t[0] === kind && !g.decor.some(function (u) { return matches(t, u); }); });
            var fresh = g.decor.filter(function (t) { return t[0] === kind && !before.some(function (u) { return matches(t, u); }) && !siteAt(s, t[1], t[2]); });
            moves[kind] = {};
            for (var i = 0; i < gone.length && i < fresh.length; i++)
                moves[kind][gone[i].slice(0, 3).join()] = fresh[i].slice(0, 3);
        }
        c.den = moves[kind][c.den.join()];
        if (!c.den)
            delete c.den;
    };
    for (var _b = 0, _c = s.residents || []; _b < _c.length; _b++) {
        var c = _c[_b];
        _loop_1(c);
    }
    s.gridRevision = (s.gridRevision || 0) + 1;
}
// Items cost ordinary coins and never change care results. The price is confirmed by the client.
function buyItem(s, a, now) {
    var part = a.split(":"), k = part[1];
    if (!Object.prototype.hasOwnProperty.call(groundData.catalog, k))
        throw Error("ITEM");
    var c = groundData.catalog[k];
    if (level(s.xp) < c.level)
        throw Error("LOCKED");
    onSale(c, now);
    var cost = homePrice(s, k);
    if (Number(part[2]) !== cost)
        throw Error("PRICE");
    var total = 0;
    for (var i in s.items)
        total += s.items[i];
    if (total >= itemLimit * 5)
        throw Error("LIMIT");
    if (c.gems) {
        pay(s, cost, cost);
        if (s.farm)
            count(s, "rare");
    }
    else
        credit(s, "item:" + k + ":" + s.revision, -cost, now);
    if (s.farm)
        count(s, "decor");
    s.items[k] = (s.items[k] || 0) + 1;
    bought(s, k);
}
// Another nature for the same island. Bought once, then free to switch between. Nothing that is built ever moves.
function chooseIsland(s, a, now) {
    var part = a.split(":"), id = part[1];
    if (!Object.prototype.hasOwnProperty.call(groundData.islands, id))
        throw Error("ITEM");
    var it = groundData.islands[id];
    if (!s.maps)
        s.maps = ["fjord"];
    if (s.maps.indexOf(id) < 0) {
        if (level(s.xp) < it[2] || groundData.seasons.indexOf(id) >= 0)
            throw Error("LOCKED");
        var cost = it[4] || it[3];
        if (Number(part[2]) !== cost)
            throw Error("PRICE");
        if (it[4])
            pay(s, cost, cost);
        else
            credit(s, "map:" + id, -cost, now);
        s.maps.push(id);
    }
    s.map = id;
}
var groundData = { "gifts": { "59": "dogbed", "60": "cushion", "64": "snuffle", "83": "catbridge", "84": "cattree2", "91": "dogpool", "93": "ballpit", "101": "agilitystart", "102": "hurdle", "103": "weave", "105": "tube", "106": "seesaw", "107": "aframe", "108": "tires", "109": "podium", "111": "rosearch", "112": "whiteroses", "114": "pinkhydrangea", "115": "willow", "116": "wishwell", "117": "fairylights", "118": "gazebo", "119": "goldroses" }, "zones": [[1, "Tunet", "The yard", "Velkomst", "Welcome", [0, -20], [-13, -20, 26, 28]], [10, "Havna øst", "East harbor", "Stell og ro", "Care and calm", [18, 4.5], [13, -20, 24, 30]], [20, "Sørenga", "South meadow", "Aktivitetspark", "Activity park", [-15, 0.5], [-37, -20, 24, 30]], [30, "Fjordlia", "Fjord hill", "Rolig skog", "Quiet woods", [4, -20.5], [-37, -38, 74, 18]], [40, "Nordstranda", "North beach", "Møteplassen", "Meeting place", [4, -39.5], [-37, -63, 74, 25]], [55, "Kløverenga", "Clover Field", "Valpetreff", "Puppy playdates", [-39, -8], [-57, -13, 20, 10]], [70, "Humlebakken", "Bumblebee Hill", "Blomsterhage", "Flower garden", [-39, -18], [-57, -23, 20, 10]], [85, "Kattekrattet", "Catkin Grove", "Klatrepark", "Climbing park", [-39, -28], [-57, -33, 20, 10]], [100, "Solgløtt", "Sunny Hollow", "Hvileplass", "Quiet corner", [-39, -38], [-57, -43, 20, 10]], [120, "Vestpynten", "West Point", "Utsikt over fjorden", "Fjord lookout", [-39, -48], [-57, -53, 20, 10]]], "plots": { "2": [-9, -10, 0], "3": [-4, -10, 0], "5": [4, -10, 0], "6": [9, -10, 0], "7": [-9, -17, 0], "8": [-4, -17, 0], "9": [4, -17, 0], "10": [18, -2, 0], "11": [24, -2, 0], "13": [30, -2, 0], "14": [18, -12, 0], "15": [24, -12, 0], "16": [30, -12, 0], "12": [23, 6, 0], "18": [29, 5, 0], "19": [24, -18, 0], "20": [-18, -2, 0], "21": [-24, -2, 0], "23": [-30, -2, 0], "24": [-18, -12, 0], "26": [-24, -12, 0], "27": [-30, -12, 0], "22": [30, -18, 0], "28": [-24, -18, 0], "29": [-30, -18, 0], "25": [-24, 10.2, 0], "30": [-26, -26, 0], "31": [-17, -26, 0], "32": [-8, -26, 0], "33": [8, -26, 0], "34": [17, -26, 0], "36": [-26, -35, 0], "37": [-17, -35, 0], "38": [-8, -35, 0], "39": [8, -35, 0], "35": [36.4, -22, 1], "41": [-26, -45, 0], "42": [-17, -45, 0], "43": [-8, -45, 0], "44": [8, -45, 0], "45": [17, -45, 0], "46": [-18, -55, 0], "48": [-9, -55, 0], "49": [8, -55, 0], "50": [22, -55, 0], "40": [-5, -62.2, 2], "47": [8, -61.8, 2] }, "docks": [25, 35, 40, 47], "wide": [10, 14, 20, 30, 39, 48], "homes": [[0, -2, 0], [-6, -2, 0], [6, -2, 0], [-6, 5, 0]], "garden": [-34, 3, 21, 6], "areaof": { "2": 0, "3": 0, "5": 0, "6": 0, "7": 0, "8": 0, "9": 0, "10": 1, "11": 1, "13": 1, "14": 1, "15": 1, "16": 1, "12": 1, "18": 1, "19": 1, "20": 2, "21": 2, "23": 2, "24": 2, "26": 2, "27": 2, "22": 1, "28": 2, "29": 2, "25": 2, "30": 3, "31": 3, "32": 3, "33": 3, "34": 3, "36": 3, "37": 3, "38": 3, "39": 3, "35": 3, "41": 4, "42": 4, "43": 4, "44": 4, "45": 4, "46": 4, "48": 4, "49": 4, "50": 4, "40": 4, "47": 4 }, "stand": { "orders": [-3, 4], "barn": [-15, 5], "pot": [-18, 4], "net": [11, 7], "oven": [-18, 6], "drift": [-12, 7] }, "beds": [[-22, 4], [-20, 4], [-22, 6], [-20, 6]], "islands": { "fjord": ["Fjordøya", "Fjord island", 1, 0, 0], "cherry": ["Kirsebærøya", "Cherry island", 5, 900, 0], "autumn": ["Høstøya", "Autumn island", 8, 1500, 0], "winter": ["Snøøya", "Snow island", 12, 2500, 0], "palm": ["Palmeøya", "Palm island", 17, 4000, 0], "lavender": ["Lavendeløya", "Lavender island", 22, 6000, 0], "canyon": ["Kaktusøya", "Cactus island", 28, 8000, 0], "aurora": ["Nordlysøya", "Northern lights island", 10, 0, 45], "crystal": ["Krystalløya", "Crystal island", 20, 0, 70] }, "seasons": ["cherry", "autumn", "winter"], "wild": [[0, 8, -2, 0], [5, -12, -18, 0], [4, -32, 4, 0], [3, 2, -3, 0], [2, -13, -12, 0], [1, 11, -18, 0], [0, -7, -16, 0], [5, -27, 5, 0], [4, -3, -20, 0], [1, 21, -3, 1], [0, 33, -14, 1], [5, 18, -20, 1], [4, 22, -6, 1], [3, 16, 5, 1], [2, 32, -3, 1], [1, 25, 7, 1], [0, 18, -6, 1], [5, 31, 6, 1], [4, 21, -19, 1], [3, 19, 8, 1], [2, 32, -19, 1], [1, 29, -5, 1], [2, -21, -11, 2], [1, -14, -7, 2], [0, -24, -5, 2], [5, -34, -2, 2], [4, -15, -3, 2], [3, -34, -17, 2], [2, -15, -18, 2], [1, -21, -19, 2], [0, -17, -15, 2], [5, -34, -11, 2], [4, -35, -8, 2], [3, -35, -20, 2], [2, -27, -20, 2], [3, 32, -38, 3], [2, 15, -35, 3], [1, -18, -38, 3], [0, -4, -37, 3], [5, 3, -25, 3], [4, -3, -34, 3], [3, -15, -34, 3], [2, 10, -38, 3], [1, -5, -28, 3], [0, 18, -33, 3], [5, 23, -35, 3], [4, 30, -28, 3], [3, 2, -36, 3], [2, 10, -28, 3], [1, -30, -36, 3], [4, 7, -49, 4], [3, 5, -54, 4], [2, -16, -61, 4], [1, 34, -39, 4], [0, -6, -48, 4], [5, -5, -61, 4], [4, 24, -49, 4], [3, -24, -57, 4], [2, 32, -44, 4], [1, -14, -46, 4], [0, -20, -48, 4], [5, -20, -58, 4], [4, -11, -44, 4], [3, 17, -57, 4], [2, 15, -49, 4], [1, 28, -48, 4]], "origin": [-57, -63], "map": ["                                                                                              ", "                                         eeeeeeeee                                            ", "                                    eeeeeeeeeeeeeeeeee           eeeeeeeeee                   ", "                                 eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee               ", "                               eeeeeeeeeeeeeeeee...................eeeeeeeeeeeeeee            ", "                             eeeeeeeeeeeeeeeeeee...................eeeeeeeeeeeeeeeee          ", "                            eeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeee         ", "                          eeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeee        ", "                         eeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeee       ", "                        eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeee       ", "                      eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeee      ", "         jjjjj        eeeeeeeee....................................................eeeeee     ", "       jjjjjjjj       eeeeeeeee....................................................eeeeee     ", "      jjjjjjjjjj      eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee    ", "     jjjjjjjjjjjj     eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee    ", "     jjjjjjjjjjj####  eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee    ", "    jjjjjjjjjjjjjjjjeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee   ", "    jjjjjjjjjjjjjjjjeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee   ", "    jjjjjjjjjjjjjjjjeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee   ", "    jjjjjjjjjjjjjjjjeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee   ", "    iiiiiiiiiiiiiiiieeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee  ", "    iiiiiiiiiiiiiiiieeeeee..............................................................eeee  ", "    iiiiiiiiiiiiiiiieeeeee..............................................................eeee  ", "    iiiiiiiiiiiiiiiieeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..e####eeeeeeeeeeeeeeeeeeeeeeeeeeeee  ", "    iiiiiiiiiiiiiiiieeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee..eeeeeeeeeeee##################eeee  ", "    iiiiiiiiiiii####dddddddddddddddddddddddddddddddddddd..dddddddddddd##################dddd  ", "    iiiiiiiiiiiiiiiidddddddddddddddddddddddddddddddddddd..ddddddddddddddddddddddddddddddddd   ", "    iiiiiiiiiiiiiiiidddddddddddddddddddddddddddddddddddd..ddddddddddddddddddddddddddddddddd   ", "    iiiiiiiiiiiiiiiidddddddddddddddddddddddddddddddddddd..ddddddddddddddddddddddddddddddddd   ", "    iiiiiiiiiiiiiiiidddddddddddddddddddddddddddddddddddd..ddddddddddddddddddddddddddddddddd   ", "    hhhhhhhhhhhhhhhhdddddddddddddddddddddddddddddddddddd..dddddddddddddddddddddddddddddddd    ", "    hhhhhhhhhhhhhhhhdddddd............................................dddddddddddddddddddd    ", "    hhhhhhhhhhhhhhhhdddddd............................................dddddddddddddddddddd    ", "    hhhhhhhhhhhhhhhhdddddddddddddddddddddddddddddddddddd..dddddddddddddddddddddddddddddddd    ", "    hhhhhhhhhhhhhhhhdddddddddddddddddddddddddddddddddddd..ddddddddddddddddddddddddddddddddd   ", "    hhhhhhhhhhhh####dddddddddddddddddddddddddddddddddddd..ddddddddddddddddddddddddddddddddd   ", "    hhhhhhhhhhhhhhhhdddddddddddddddddddddddddddddddddddd..ddddddddddddddddddddddddddddddddd   ", "    hhhhhhhhhhhhhhhhdddddddddddddddddddddddddddddddddddd..dddddddddddddddddddddddddddddddddd  ", "    hhhhhhhhhhhhhhhhdddddddddddddddddddddddddddddddddddd..dddddddddddddddddddddddddddddddddd  ", "   hhhhhhhhhhhhhhhhhdddddddddddddddddddddddddddddddddddd..dddddddddddddddddddddddddddddddddd  ", "   gggggggggggggggggdddddd.................................................................d  ", "   gggggggggggggggggdddddd.................................................................d  ", "   gggggggggggggggggdddddddddddddddddddddddddddddddddddd..d####ddddd#####ddddddddddddddddddd  ", "   gggggggggggggggggccccccccccccccccccccccccaaaaaaaaaaaa..aaaaaaaaaa#####bbbbbbbbbbbbbbbbbbb  ", "  ggggggggggggggggggccccccccccccccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbbbbbbbbbbb  ", "  gggggggggggggg####ccccccccccccccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbbbbbbbbbbb  ", "  ggggggggggggggggggccccccccccccccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbbbbbbbbbbb  ", "   gggggggggggggggggccccccccc..cccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbb..bbbbbb   ", "   gggggggggggggggggccccccccc..cccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbb..bbbbbb   ", "   gggggggggggggggggccccccccc..cccccccccccccaa......................a###bbbbbbbbbbb..bbbbbb   ", "   fffffffffffffffffccccccccc..cccccccccccccaa......................a###bbbbbbbbbbb..bbbbbb   ", "   fffffffffffffffffccccccccc..cccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbb..bbbbbb   ", "   fffffffffffffffffccccccccc..cccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbb..bbbbbb   ", "   fffffffffffffffffccccccccc..cccccccccccccaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbb..bbbbbbb  ", "    ffffffffffffffffcccc..................ccaaaaaaaaaaaa..aaaaaaaaaaa###..................bb  ", "    ffffffffffff####cccc..................ccaaaaaaaaaaaa..aaaaaaaaaaa###..................bb  ", "     fffffffffffffffccccccccc..ccccccccccccca........................###bbbbbbbbbbb..bbbbbbb  ", "     fffffffffffffffccccccccc..ccccccccccccca........................###bbbbbbbbbbb..bbbbbbb  ", "      ffffffffffffffccccccccc..ccccccccccccca..aaaaaaaaaaaaaaaaaaaa..###bbbbbbbbbbb..bbbbbbb  ", "       fffffffffffffccccccccc..ccccccccccccca..aaaaaaaaaaaaaaaaaaaa..###bbbbbbbbbbb..bbbbbbb  ", "                    ccccccccc..ccccccccccccca..aaaaaaaaaaaaaaaaaaaa..###bbbbbbbbbbb..bbbbbbb  ", "                    ccccccccc..ccccccccccccca..aaaaaaaaaaaaaaaaaaaa..###bbbbbbbbbbb..bbbbbbb  ", "                    ccccccccc..ccccccccccccca..aaaaaaaaaaaaaaaaaaaa..###bbbbbbbbbbb..bbbbbbb  ", "                     cccccccc..ccccccccc####a..aaaaaaaaaaaaaaaaaaaa..###bbbbbbbbbbb..bbbbbbb  ", "                     ccc..................................................................bb  ", "                     ccc..................................................................b   ", "                     ccaaaaaaaaa..aaaaaaaaaaaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbbbbbbbbbb   ", "                    cccaaaaaaaaa..aaaaaaaaaaaaaaaaaaaaaa..aaaaaaaaaaa###b####bbbbbbbbbbbbbb   ", "                      caaaaaaaaa..aaaaaaaaaaaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbbbbbbbbb    ", "                        aaaaaaaa..aaaaaaaaaaaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbbbbbbbb     ", "                          aaaaaa..aaaaaaaaaaaaaaaaaaaaaa..aaaaaaaaaaa###bbbbbbbbbbbbbbb       ", "                             aaa..aaaaa                                    bbbbbbbbb          ", "                                                                                              "], "catalog": { "cloverden": { "nb": "Kløverhiet", "en": "Clover Cottage", "group": "dog", "w": 3, "d": 2, "price": 8500, "level": 55, "use": "dog:rest", "walk": 0, "layer": 1 }, "honeyhaven": { "nb": "Bikuber i blomsterenga", "en": "Wildflower Hives", "group": "green", "w": 2, "d": 2, "price": 15500, "level": 70, "use": "", "walk": 0, "layer": 1 }, "catloft": { "nb": "Katteloftet", "en": "Treetop Loft", "group": "cat", "w": 3, "d": 2, "price": 23500, "level": 85, "use": "cat:play", "walk": 0, "layer": 1 }, "sunseat": { "nb": "Solkroken", "en": "Sunset Seat", "group": "people", "w": 3, "d": 2, "price": 38000, "level": 100, "use": "any:sit", "walk": 0, "layer": 1 }, "westlight": { "nb": "Fyret på Vestpynten", "en": "West Point Light", "group": "people", "w": 3, "d": 3, "price": 65000, "level": 120, "use": "", "walk": 0, "layer": 1 }, "doghouse": { "nb": "Hundehus med blått tak", "en": "Blue-roof kennel", "group": "dog", "w": 2, "d": 2, "price": 60, "level": 1, "use": "dog:rest", "walk": 0, "layer": 1 }, "doghouse2": { "nb": "Gult hundehus", "en": "Yellow doghouse", "group": "dog", "w": 2, "d": 2, "price": 60, "level": 2, "use": "dog:rest", "walk": 0, "layer": 1 }, "doghouse3": { "nb": "Blått hundehus", "en": "Blue doghouse", "group": "dog", "w": 2, "d": 2, "price": 60, "level": 3, "use": "dog:rest", "walk": 0, "layer": 1 }, "kennels": { "nb": "Hunderekke", "en": "Kennel row", "group": "dog", "w": 6, "d": 3, "price": 240, "level": 5, "use": "dog:rest", "walk": 0, "layer": 1 }, "dogbed": { "nb": "Hundeseng", "en": "Dog bed", "group": "dog", "w": 1, "d": 1, "price": 20, "level": 1, "use": "dog:sleep", "walk": 1, "layer": 1 }, "bowls": { "nb": "Mat og vann", "en": "Food and water", "group": "dog", "w": 1, "d": 1, "price": 15, "level": 1, "use": "any:eat", "walk": 0, "layer": 1 }, "digbox": { "nb": "Gravekasse", "en": "Digging box", "group": "dog", "w": 2, "d": 2, "price": 70, "level": 4, "use": "dog:play", "walk": 1, "layer": 1 }, "dogpool": { "nb": "Plaskebasseng", "en": "Splash pool", "group": "dog", "w": 2, "d": 2, "price": 100, "level": 6, "use": "dog:play", "walk": 0, "layer": 1 }, "cattree": { "nb": "Klatretre", "en": "Cat tree", "group": "cat", "w": 1, "d": 1, "price": 50, "level": 1, "use": "cat:rest", "walk": 0, "layer": 1 }, "cathouse": { "nb": "Kattekasser", "en": "Cat cubbies", "group": "cat", "w": 2, "d": 1, "price": 60, "level": 2, "use": "cat:rest", "walk": 0, "layer": 1 }, "catio": { "nb": "Kattegård", "en": "Catio", "group": "cat", "w": 4, "d": 3, "price": 260, "level": 5, "use": "cat:rest", "walk": 0, "layer": 1 }, "catbridge": { "nb": "Kattebro", "en": "Cat bridge", "group": "cat", "w": 3, "d": 1, "price": 110, "level": 7, "use": "cat:play", "walk": 0, "layer": 1 }, "cushion": { "nb": "Solpute", "en": "Sun cushion", "group": "cat", "w": 1, "d": 1, "price": 20, "level": 1, "use": "cat:sleep", "walk": 1, "layer": 1 }, "scratcher": { "nb": "Klorestolpe", "en": "Scratching post", "group": "cat", "w": 1, "d": 1, "price": 25, "level": 1, "use": "cat:play", "walk": 0, "layer": 1 }, "catnip": { "nb": "Kattemyntebed", "en": "Catnip bed", "group": "cat", "w": 2, "d": 1, "price": 40, "level": 3, "use": "cat:play", "walk": 0, "layer": 1 }, "balls": { "nb": "Ballkasse", "en": "Ball box", "group": "play", "w": 1, "d": 1, "price": 25, "level": 1, "use": "dog:play", "walk": 0, "layer": 1 }, "hurdle": { "nb": "Hinder", "en": "Hurdle", "group": "play", "w": 2, "d": 1, "price": 35, "level": 4, "use": "dog:play", "walk": 0, "layer": 1 }, "weave": { "nb": "Slalåm", "en": "Weave poles", "group": "play", "w": 3, "d": 1, "price": 60, "level": 8, "use": "dog:play", "walk": 0, "layer": 1 }, "seesaw": { "nb": "Vippe", "en": "Seesaw", "group": "play", "w": 3, "d": 1, "price": 95, "level": 10, "use": "dog:play", "walk": 0, "layer": 1 }, "aframe": { "nb": "Mønebro", "en": "A-frame", "group": "play", "w": 3, "d": 2, "price": 145, "level": 12, "use": "dog:play", "walk": 0, "layer": 1 }, "tube": { "nb": "Leketunnel", "en": "Play tunnel", "group": "play", "w": 3, "d": 1, "price": 60, "level": 6, "use": "any:play", "walk": 0, "layer": 1 }, "tires": { "nb": "Dekkløype", "en": "Tire steps", "group": "play", "w": 3, "d": 1, "price": 105, "level": 14, "use": "dog:play", "walk": 0, "layer": 1 }, "bench": { "nb": "Benk", "en": "Bench", "group": "people", "w": 2, "d": 1, "price": 30, "level": 1, "use": "any:sit", "walk": 0, "layer": 1 }, "picnic": { "nb": "Rasteplass", "en": "Picnic table", "group": "people", "w": 2, "d": 2, "price": 60, "level": 3, "use": "", "walk": 0, "layer": 1 }, "cafe": { "nb": "Bord med parasoll", "en": "Parasol table", "group": "people", "w": 2, "d": 2, "price": 70, "level": 5, "use": "", "walk": 0, "layer": 1 }, "board": { "nb": "Hjem søkes-tavle", "en": "Homes wanted board", "group": "people", "w": 2, "d": 1, "price": 60, "level": 1, "use": "", "walk": 0, "layer": 1 }, "arch": { "nb": "Adopsjonsportal", "en": "Adoption arch", "group": "people", "w": 3, "d": 1, "price": 135, "level": 6, "use": "", "walk": 0, "layer": 1 }, "bags": { "nb": "Posestativ", "en": "Bag station", "group": "people", "w": 1, "d": 1, "price": 20, "level": 1, "use": "", "walk": 0, "layer": 1 }, "pawsign": { "nb": "Poteskilt", "en": "Paw sign", "group": "people", "w": 1, "d": 1, "price": 30, "level": 1, "use": "", "walk": 0, "layer": 1 }, "lamp": { "nb": "Lykt", "en": "Lantern", "group": "people", "w": 1, "d": 1, "price": 25, "level": 1, "use": "", "walk": 0, "layer": 1 }, "blankets": { "nb": "Teppesnor", "en": "Blanket line", "group": "people", "w": 3, "d": 1, "price": 45, "level": 6, "use": "", "walk": 0, "layer": 1 }, "pump": { "nb": "Vannpost", "en": "Water pump", "group": "people", "w": 1, "d": 1, "price": 45, "level": 3, "use": "any:eat", "walk": 0, "layer": 1 }, "oak": { "nb": "Skyggetre", "en": "Shade tree", "group": "green", "w": 2, "d": 2, "price": 45, "level": 1, "use": "any:rest", "walk": 0, "layer": 1 }, "birch": { "nb": "Bjørk", "en": "Birch", "group": "green", "w": 1, "d": 1, "price": 30, "level": 1, "use": "", "walk": 0, "layer": 1 }, "pine1": { "nb": "Furu", "en": "Pine", "group": "green", "w": 1, "d": 1, "price": 25, "level": 1, "use": "", "walk": 0, "layer": 1 }, "apple": { "nb": "Epletre", "en": "Apple tree", "group": "green", "w": 2, "d": 2, "price": 50, "level": 3, "use": "", "walk": 0, "layer": 1 }, "bush": { "nb": "Busk", "en": "Bush", "group": "green", "w": 1, "d": 1, "price": 12, "level": 1, "use": "", "walk": 0, "layer": 1 }, "berry": { "nb": "Bærbusk", "en": "Berry bush", "group": "green", "w": 1, "d": 1, "price": 15, "level": 2, "use": "", "walk": 0, "layer": 1 }, "flowerbed": { "nb": "Blomsterbed", "en": "Flower bed", "group": "green", "w": 2, "d": 1, "price": 20, "level": 1, "use": "", "walk": 0, "layer": 1 }, "lupin": { "nb": "Lupiner", "en": "Lupins", "group": "green", "w": 1, "d": 1, "price": 12, "level": 1, "use": "", "walk": 1, "layer": 1 }, "hedge": { "nb": "Hekk", "en": "Hedge", "group": "green", "w": 2, "d": 1, "price": 18, "level": 2, "use": "", "walk": 0, "layer": 1 }, "pond": { "nb": "Dam", "en": "Pond", "group": "green", "w": 4, "d": 4, "price": 240, "level": 8, "use": "any:sit", "walk": 0, "layer": 1 }, "fountain": { "nb": "Fontene", "en": "Fountain", "group": "green", "w": 2, "d": 2, "price": 330, "level": 15, "use": "any:sit", "walk": 0, "layer": 1 }, "rock2": { "nb": "Mosestein", "en": "Mossy rock", "group": "green", "w": 2, "d": 2, "price": 25, "level": 1, "use": "cat:sit", "walk": 0, "layer": 1 }, "mesh": { "nb": "Luftegårdsgjerde", "en": "Dog yard fence", "group": "path", "w": 2, "d": 1, "price": 12, "level": 1, "use": "", "walk": 0, "layer": 1 }, "meshgate": { "nb": "Port", "en": "Run gate", "group": "path", "w": 2, "d": 1, "price": 20, "level": 1, "use": "", "walk": 1, "layer": 1 }, "fence": { "nb": "Hvitt stakitt", "en": "White fence", "group": "path", "w": 2, "d": 1, "price": 10, "level": 1, "use": "", "walk": 0, "layer": 1 }, "rail": { "nb": "Tregjerde", "en": "Wooden fence", "group": "path", "w": 2, "d": 1, "price": 10, "level": 1, "use": "", "walk": 0, "layer": 1 }, "stonewall": { "nb": "Steingjerde", "en": "Stone wall", "group": "path", "w": 2, "d": 1, "price": 16, "level": 4, "use": "", "walk": 0, "layer": 1 }, "gravel": { "nb": "Grussti", "en": "Gravel path", "group": "path", "w": 2, "d": 2, "price": 6, "level": 1, "use": "", "walk": 1, "layer": 0 }, "slabs": { "nb": "Hellesti", "en": "Stone path", "group": "path", "w": 2, "d": 2, "price": 9, "level": 2, "use": "", "walk": 1, "layer": 0 }, "doghouse4": { "nb": "Grønt hundehus", "en": "Green doghouse", "group": "dog", "w": 2, "d": 2, "price": 85, "level": 7, "use": "dog:rest", "walk": 0, "layer": 1 }, "doghouse5": { "nb": "Rosa hundehus", "en": "Pink doghouse", "group": "dog", "w": 2, "d": 2, "price": 140, "level": 11, "use": "dog:rest", "walk": 0, "layer": 1 }, "snuffle": { "nb": "Snusematte", "en": "Snuffle mat", "group": "dog", "w": 1, "d": 1, "price": 30, "level": 3, "use": "dog:play", "walk": 1, "layer": 1 }, "sticks": { "nb": "Pinnehaug", "en": "Stick pile", "group": "dog", "w": 1, "d": 1, "price": 15, "level": 2, "use": "dog:play", "walk": 0, "layer": 1 }, "hydrant": { "nb": "Rød brannpost", "en": "Red hydrant", "group": "dog", "w": 1, "d": 1, "price": 60, "level": 8, "use": "dog:play", "walk": 0, "layer": 1 }, "dogsofa": { "nb": "Hundesofa", "en": "Dog sofa", "group": "dog", "w": 2, "d": 1, "price": 220, "level": 13, "use": "dog:rest", "walk": 0, "layer": 1 }, "treatbar": { "nb": "Godbitautomat", "en": "Treat machine", "group": "dog", "w": 1, "d": 1, "price": 280, "level": 16, "use": "dog:eat", "walk": 0, "layer": 1 }, "dogshower": { "nb": "Hundedusj", "en": "Dog shower", "group": "dog", "w": 2, "d": 2, "price": 410, "level": 18, "use": "dog:play", "walk": 0, "layer": 1 }, "hammock": { "nb": "Hengekøye", "en": "Dog hammock", "group": "dog", "w": 3, "d": 1, "price": 460, "level": 22, "use": "dog:rest", "walk": 0, "layer": 1 }, "dogbunk": { "nb": "Køyeseng for hunder", "en": "Dog bunk bed", "group": "dog", "w": 3, "d": 1, "price": 690, "level": 27, "use": "dog:rest", "walk": 0, "layer": 1 }, "puppypen": { "nb": "Valpegård", "en": "Puppy pen", "group": "dog", "w": 3, "d": 3, "price": 1400, "level": 33, "use": "dog:rest", "walk": 0, "layer": 1 }, "yarn": { "nb": "Garnnøster", "en": "Yarn balls", "group": "cat", "w": 1, "d": 1, "price": 25, "level": 2, "use": "cat:play", "walk": 0, "layer": 1 }, "mushtree": { "nb": "Soppkrakk", "en": "Mushroom perch", "group": "cat", "w": 1, "d": 1, "price": 80, "level": 6, "use": "cat:rest", "walk": 0, "layer": 1 }, "cattunnel": { "nb": "Kattetunnel", "en": "Cat tunnel", "group": "cat", "w": 3, "d": 1, "price": 125, "level": 9, "use": "cat:play", "walk": 0, "layer": 1 }, "boxfort": { "nb": "Pappslott", "en": "Box fort", "group": "cat", "w": 2, "d": 1, "price": 130, "level": 11, "use": "cat:rest", "walk": 0, "layer": 1 }, "cathammock": { "nb": "Kattekøye", "en": "Cat hammock", "group": "cat", "w": 1, "d": 1, "price": 165, "level": 14, "use": "cat:rest", "walk": 0, "layer": 1 }, "perch": { "nb": "Vindusplass", "en": "Window perch", "group": "cat", "w": 2, "d": 1, "price": 320, "level": 17, "use": "cat:rest", "walk": 0, "layer": 1 }, "fishfount": { "nb": "Fiskefontene", "en": "Fish fountain", "group": "cat", "w": 1, "d": 1, "price": 410, "level": 21, "use": "cat:eat", "walk": 0, "layer": 1 }, "cattree2": { "nb": "Stort klatretre", "en": "Tall cat tree", "group": "cat", "w": 2, "d": 1, "price": 590, "level": 24, "use": "cat:rest", "walk": 0, "layer": 1 }, "catwheel": { "nb": "Kattehjul", "en": "Cat wheel", "group": "cat", "w": 2, "d": 1, "price": 810, "level": 29, "use": "cat:play", "walk": 0, "layer": 1 }, "catgarden": { "nb": "Kattehage", "en": "Cat garden", "group": "cat", "w": 3, "d": 2, "price": 1300, "level": 36, "use": "cat:rest", "walk": 0, "layer": 1 }, "tugrope": { "nb": "Drakamptau", "en": "Tug ropes", "group": "play", "w": 2, "d": 1, "price": 40, "level": 5, "use": "dog:play", "walk": 0, "layer": 1 }, "beam": { "nb": "Balansebom", "en": "Balance beam", "group": "play", "w": 3, "d": 1, "price": 80, "level": 9, "use": "dog:play", "walk": 0, "layer": 1 }, "ringjump": { "nb": "Hoppering", "en": "Jump ring", "group": "play", "w": 2, "d": 1, "price": 110, "level": 11, "use": "dog:play", "walk": 0, "layer": 1 }, "sprinkler": { "nb": "Froskespreder", "en": "Frog sprinkler", "group": "play", "w": 2, "d": 2, "price": 260, "level": 15, "use": "dog:play", "walk": 0, "layer": 1 }, "launcher": { "nb": "Ballkaster", "en": "Ball launcher", "group": "play", "w": 1, "d": 1, "price": 350, "level": 19, "use": "dog:play", "walk": 0, "layer": 1 }, "trampoline": { "nb": "Trampoline", "en": "Trampoline", "group": "play", "w": 2, "d": 2, "price": 540, "level": 23, "use": "dog:play", "walk": 0, "layer": 1 }, "ballpit": { "nb": "Ballbasseng", "en": "Ball pit", "group": "play", "w": 2, "d": 2, "price": 670, "level": 26, "use": "any:play", "walk": 0, "layer": 1 }, "slide": { "nb": "Sklie med tårn", "en": "Tower slide", "group": "play", "w": 3, "d": 1, "price": 950, "level": 31, "use": "dog:play", "walk": 0, "layer": 1 }, "podium": { "nb": "Seierspall", "en": "Winners podium", "group": "play", "w": 3, "d": 1, "price": 1150, "level": 37, "use": "any:sit", "walk": 0, "layer": 1 }, "agilitystart": { "nb": "Startbue", "en": "Start gate", "group": "play", "w": 3, "d": 1, "price": 1100, "level": 43, "use": "", "walk": 0, "layer": 1 }, "mailbox": { "nb": "Rød postkasse", "en": "Red mailbox", "group": "people", "w": 1, "d": 1, "price": 40, "level": 4, "use": "", "walk": 0, "layer": 1 }, "bookbox": { "nb": "Byttebibliotek", "en": "Little library", "group": "people", "w": 1, "d": 1, "price": 105, "level": 7, "use": "", "walk": 0, "layer": 1 }, "firepit": { "nb": "Bålplass", "en": "Fire pit", "group": "people", "w": 2, "d": 2, "price": 175, "level": 10, "use": "any:sit", "walk": 0, "layer": 1 }, "flag": { "nb": "Poteflagg", "en": "Paw flag", "group": "people", "w": 1, "d": 1, "price": 140, "level": 12, "use": "", "walk": 0, "layer": 1 }, "bikes": { "nb": "Sykkelstativ", "en": "Bike rack", "group": "people", "w": 2, "d": 1, "price": 185, "level": 13, "use": "", "walk": 0, "layer": 1 }, "lemonade": { "nb": "Saftbod", "en": "Lemonade stand", "group": "people", "w": 2, "d": 1, "price": 320, "level": 16, "use": "", "walk": 0, "layer": 1 }, "swing": { "nb": "Hagehuske", "en": "Garden swing", "group": "people", "w": 2, "d": 1, "price": 430, "level": 19, "use": "any:sit", "walk": 0, "layer": 1 }, "photowall": { "nb": "Fotovegg", "en": "Photo wall", "group": "people", "w": 2, "d": 1, "price": 440, "level": 21, "use": "", "walk": 0, "layer": 1 }, "telescope": { "nb": "Stjernekikkert", "en": "Telescope", "group": "people", "w": 1, "d": 1, "price": 560, "level": 24, "use": "", "walk": 0, "layer": 1 }, "clock": { "nb": "Parkklokke", "en": "Park clock", "group": "people", "w": 1, "d": 1, "price": 560, "level": 26, "use": "", "walk": 0, "layer": 1 }, "fairylights": { "nb": "Lyslenker", "en": "Fairy lights", "group": "people", "w": 3, "d": 1, "price": 550, "level": 28, "use": "", "walk": 0, "layer": 1 }, "icecart": { "nb": "Isvogn", "en": "Ice cream cart", "group": "people", "w": 2, "d": 1, "price": 880, "level": 30, "use": "", "walk": 0, "layer": 1 }, "wishwell": { "nb": "Ønskebrønn", "en": "Wishing well", "group": "people", "w": 2, "d": 2, "price": 1100, "level": 32, "use": "", "walk": 0, "layer": 1 }, "dogstatue": { "nb": "Hundestatue", "en": "Dog statue", "group": "people", "w": 1, "d": 1, "price": 1250, "level": 34, "use": "", "walk": 0, "layer": 1 }, "catstatue": { "nb": "Kattestatue", "en": "Cat statue", "group": "people", "w": 1, "d": 1, "price": 1300, "level": 35, "use": "", "walk": 0, "layer": 1 }, "gazebo": { "nb": "Lysthus", "en": "Gazebo", "group": "people", "w": 4, "d": 4, "price": 2600, "level": 38, "use": "any:sit", "walk": 0, "layer": 1 }, "stage": { "nb": "Friluftsscene", "en": "Open-air stage", "group": "people", "w": 4, "d": 3, "price": 3500, "level": 44, "use": "", "walk": 0, "layer": 1 }, "tulips": { "nb": "Tulipanbed", "en": "Tulip bed", "group": "green", "w": 2, "d": 1, "price": 28, "level": 4, "use": "", "walk": 0, "layer": 1 }, "lavbed": { "nb": "Lavendelbed", "en": "Lavender bed", "group": "green", "w": 2, "d": 1, "price": 35, "level": 6, "use": "", "walk": 0, "layer": 1 }, "cherry": { "nb": "Kirsebærtre", "en": "Cherry tree", "group": "green", "w": 2, "d": 2, "price": 110, "level": 8, "use": "any:rest", "walk": 0, "layer": 1 }, "sunbed": { "nb": "Solsikkebed", "en": "Sunflower bed", "group": "green", "w": 2, "d": 1, "price": 55, "level": 9, "use": "", "walk": 0, "layer": 1 }, "mushring": { "nb": "Soppring", "en": "Mushroom ring", "group": "green", "w": 2, "d": 2, "price": 70, "level": 10, "use": "", "walk": 1, "layer": 1 }, "maple": { "nb": "Lønnetre", "en": "Maple tree", "group": "green", "w": 2, "d": 2, "price": 165, "level": 12, "use": "any:rest", "walk": 0, "layer": 1 }, "pumpkins": { "nb": "Gresskar", "en": "Pumpkin patch", "group": "green", "w": 2, "d": 1, "price": 115, "level": 14, "use": "", "walk": 0, "layer": 1 }, "bamboo": { "nb": "Bambus", "en": "Bamboo", "group": "green", "w": 1, "d": 1, "price": 130, "level": 15, "use": "", "walk": 0, "layer": 1 }, "cactus": { "nb": "Kaktus i krukke", "en": "Potted cactus", "group": "green", "w": 1, "d": 1, "price": 120, "level": 17, "use": "", "walk": 0, "layer": 1 }, "beehives": { "nb": "Halmkuber", "en": "Straw beehives", "group": "green", "w": 2, "d": 1, "price": 310, "level": 18, "use": "", "walk": 0, "layer": 1 }, "willow": { "nb": "Hengepil", "en": "Weeping willow", "group": "green", "w": 2, "d": 2, "price": 420, "level": 20, "use": "any:rest", "walk": 0, "layer": 1 }, "herbspiral": { "nb": "Urtespiral", "en": "Herb spiral", "group": "green", "w": 2, "d": 2, "price": 440, "level": 23, "use": "", "walk": 0, "layer": 1 }, "topiarydog": { "nb": "Hundebusk", "en": "Dog topiary", "group": "green", "w": 1, "d": 1, "price": 580, "level": 25, "use": "", "walk": 0, "layer": 1 }, "topiarycat": { "nb": "Kattebusk", "en": "Cat topiary", "group": "green", "w": 1, "d": 1, "price": 1400, "level": 42, "use": "", "walk": 0, "layer": 1 }, "palm": { "nb": "Palme", "en": "Palm tree", "group": "green", "w": 2, "d": 2, "price": 680, "level": 28, "use": "any:rest", "walk": 0, "layer": 1 }, "rosearch": { "nb": "Rosebue", "en": "Rose arch", "group": "green", "w": 2, "d": 1, "price": 760, "level": 30, "use": "", "walk": 0, "layer": 1 }, "koipond": { "nb": "Karpedam", "en": "Koi pond", "group": "green", "w": 3, "d": 3, "price": 1850, "level": 39, "use": "cat:sit", "walk": 0, "layer": 1 }, "greenhouse": { "nb": "Drivhus", "en": "Greenhouse", "group": "green", "w": 3, "d": 2, "price": 2500, "level": 40, "use": "", "walk": 0, "layer": 1 }, "hotspring": { "nb": "Varm kilde", "en": "Hot spring", "group": "people", "w": 3, "d": 3, "price": 3850, "level": 47, "use": "any:rest", "walk": 0, "layer": 1 }, "pawgarden": { "nb": "Potehagen", "en": "Paw garden", "group": "green", "w": 3, "d": 3, "price": 4100, "level": 48, "use": "", "walk": 0, "layer": 1 }, "lookout": { "nb": "Utsiktstårn", "en": "Lookout tower", "group": "people", "w": 2, "d": 2, "price": 4400, "level": 49, "use": "", "walk": 0, "layer": 1 }, "hallfame": { "nb": "Æresport", "en": "Hall of fame", "group": "people", "w": 4, "d": 1, "price": 5500, "level": 50, "use": "", "walk": 0, "layer": 1 }, "ropefence": { "nb": "Taugjerde", "en": "Rope fence", "group": "path", "w": 2, "d": 1, "price": 14, "level": 3, "use": "", "walk": 0, "layer": 1 }, "logfence": { "nb": "Laftegjerde", "en": "Log fence", "group": "path", "w": 2, "d": 1, "price": 18, "level": 5, "use": "", "walk": 0, "layer": 1 }, "brick": { "nb": "Teglsti", "en": "Brick path", "group": "path", "w": 2, "d": 2, "price": 15, "level": 6, "use": "", "walk": 1, "layer": 0 }, "steplight": { "nb": "Stilampe", "en": "Path light", "group": "path", "w": 1, "d": 1, "price": 40, "level": 8, "use": "", "walk": 0, "layer": 1 }, "deck": { "nb": "Plankesti", "en": "Boardwalk", "group": "path", "w": 2, "d": 2, "price": 30, "level": 12, "use": "", "walk": 1, "layer": 0 }, "flowerfence": { "nb": "Blomstergjerde", "en": "Flower fence", "group": "path", "w": 2, "d": 1, "price": 55, "level": 14, "use": "", "walk": 0, "layer": 1 }, "bamboofence": { "nb": "Bambusgjerde", "en": "Bamboo fence", "group": "path", "w": 2, "d": 1, "price": 60, "level": 18, "use": "", "walk": 0, "layer": 1 }, "ironfence": { "nb": "Smijernsgjerde", "en": "Iron fence", "group": "path", "w": 2, "d": 1, "price": 105, "level": 22, "use": "", "walk": 0, "layer": 1 }, "petals": { "nb": "Kronbladsti", "en": "Petal path", "group": "path", "w": 2, "d": 2, "price": 130, "level": 45, "use": "", "walk": 1, "layer": 0 }, "hedgearch": { "nb": "Hekkbue", "en": "Hedge arch", "group": "path", "w": 2, "d": 1, "price": 610, "level": 33, "use": "", "walk": 1, "layer": 1 }, "starlamp": { "nb": "Stjernelampe", "en": "Star lamp", "group": "rare", "w": 1, "d": 1, "price": 0, "level": 3, "use": "", "walk": 0, "layer": 1, "gems": 8 }, "moonbed": { "nb": "Månelenke", "en": "Moon bed", "group": "rare", "w": 1, "d": 1, "price": 0, "level": 5, "use": "cat:rest", "walk": 0, "layer": 1, "gems": 12 }, "butterfly": { "nb": "Sommerfugleng", "en": "Butterfly meadow", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 7, "use": "", "walk": 0, "layer": 1, "gems": 14 }, "northlantern": { "nb": "Nordlyslykt", "en": "Northern lantern", "group": "rare", "w": 1, "d": 1, "price": 0, "level": 9, "use": "", "walk": 0, "layer": 1, "gems": 14 }, "rainbow": { "nb": "Regnbueport", "en": "Rainbow gate", "group": "rare", "w": 3, "d": 1, "price": 0, "level": 12, "use": "", "walk": 0, "layer": 1, "gems": 18 }, "minilight": { "nb": "Lite fyr", "en": "Little lighthouse", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 14, "use": "", "walk": 0, "layer": 1, "gems": 20 }, "waterfall": { "nb": "Fossefall", "en": "Waterfall", "group": "rare", "w": 3, "d": 2, "price": 0, "level": 16, "use": "any:sit", "walk": 0, "layer": 1, "gems": 22 }, "goldcat": { "nb": "Gullkatt", "en": "Golden cat", "group": "rare", "w": 1, "d": 1, "price": 0, "level": 18, "use": "", "walk": 0, "layer": 1, "gems": 25 }, "golddog": { "nb": "Gullhund", "en": "Golden dog", "group": "rare", "w": 1, "d": 1, "price": 0, "level": 18, "use": "", "walk": 0, "layer": 1, "gems": 25 }, "windmill": { "nb": "Vindmølle", "en": "Windmill", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 20, "use": "", "walk": 0, "layer": 1, "gems": 26 }, "musicbox": { "nb": "Spilledåse", "en": "Music box", "group": "rare", "w": 2, "d": 1, "price": 0, "level": 22, "use": "", "walk": 0, "layer": 1, "gems": 26 }, "snowglobe": { "nb": "Snøkule", "en": "Snow globe", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 24, "use": "", "walk": 0, "layer": 1, "gems": 28 }, "dogcastle": { "nb": "Hundeslott", "en": "Dog castle", "group": "rare", "w": 3, "d": 2, "price": 0, "level": 25, "use": "dog:rest", "walk": 0, "layer": 1, "gems": 30 }, "catcastle": { "nb": "Katteslott", "en": "Cat castle", "group": "rare", "w": 3, "d": 2, "price": 0, "level": 25, "use": "cat:rest", "walk": 0, "layer": 1, "gems": 30 }, "aquarium": { "nb": "Akvarium", "en": "Aquarium", "group": "rare", "w": 3, "d": 1, "price": 0, "level": 28, "use": "cat:sit", "walk": 0, "layer": 1, "gems": 30 }, "crystalfount": { "nb": "Krystallfontene", "en": "Crystal fountain", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 30, "use": "any:sit", "walk": 0, "layer": 1, "gems": 34 }, "rocket": { "nb": "Lekerakett", "en": "Play rocket", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 32, "use": "any:play", "walk": 0, "layer": 1, "gems": 35 }, "balloon": { "nb": "Luftballong", "en": "Hot-air balloon", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 35, "use": "", "walk": 0, "layer": 1, "gems": 38 }, "treehouse": { "nb": "Trehytte", "en": "Treehouse", "group": "rare", "w": 3, "d": 2, "price": 0, "level": 38, "use": "any:rest", "walk": 0, "layer": 1, "gems": 40 }, "pirate": { "nb": "Sjørøverskute", "en": "Pirate ship", "group": "rare", "w": 3, "d": 2, "price": 0, "level": 41, "use": "any:play", "walk": 0, "layer": 1, "gems": 42 }, "carousel": { "nb": "Karusell", "en": "Carousel", "group": "rare", "w": 4, "d": 4, "price": 0, "level": 46, "use": "any:sit", "walk": 0, "layer": 1, "gems": 50 }, "bubblegum": { "nb": "Bobletyggetre", "en": "Bubblegum tree", "group": "green", "w": 2, "d": 2, "price": 60, "level": 3, "use": "any:rest", "walk": 0, "layer": 1 }, "peachtree": { "nb": "Ferskentre", "en": "Peach tree", "group": "green", "w": 2, "d": 2, "price": 75, "level": 5, "use": "any:rest", "walk": 0, "layer": 1 }, "snowcherry": { "nb": "Snøkirsebær", "en": "Snow cherry", "group": "green", "w": 2, "d": 2, "price": 105, "level": 7, "use": "any:rest", "walk": 0, "layer": 1 }, "lilactree": { "nb": "Syrintre", "en": "Lilac tree", "group": "green", "w": 2, "d": 2, "price": 140, "level": 9, "use": "any:rest", "walk": 0, "layer": 1 }, "lemontree": { "nb": "Sitrontre", "en": "Lemon tree", "group": "green", "w": 2, "d": 2, "price": 190, "level": 11, "use": "any:rest", "walk": 0, "layer": 1 }, "sunsetmaple": { "nb": "Solnedgangslønn", "en": "Sunset maple", "group": "green", "w": 2, "d": 2, "price": 270, "level": 14, "use": "any:rest", "walk": 0, "layer": 1 }, "mintmaple": { "nb": "Myntelønn", "en": "Mint maple", "group": "green", "w": 2, "d": 2, "price": 350, "level": 16, "use": "any:rest", "walk": 0, "layer": 1 }, "rubymaple": { "nb": "Rubinlønn", "en": "Ruby maple", "group": "green", "w": 2, "d": 2, "price": 460, "level": 19, "use": "any:rest", "walk": 0, "layer": 1 }, "pinkwillow": { "nb": "Rosa hengepil", "en": "Pink willow", "group": "green", "w": 2, "d": 2, "price": 720, "level": 24, "use": "any:rest", "walk": 0, "layer": 1 }, "bluejacaranda": { "nb": "Blå jakaranda", "en": "Blue jacaranda", "group": "green", "w": 2, "d": 2, "price": 1100, "level": 29, "use": "any:rest", "walk": 0, "layer": 1 }, "wisteria": { "nb": "Blåregntre", "en": "Wisteria tree", "group": "green", "w": 2, "d": 2, "price": 1500, "level": 34, "use": "any:rest", "walk": 0, "layer": 1 }, "goldenrain": { "nb": "Gullregn", "en": "Golden rain tree", "group": "green", "w": 2, "d": 2, "price": 2550, "level": 44, "use": "any:rest", "walk": 0, "layer": 1 }, "daisies": { "nb": "Prestekrager", "en": "Daisies", "group": "green", "w": 2, "d": 1, "price": 24, "level": 2, "use": "", "walk": 0, "layer": 1 }, "bubbletulips": { "nb": "Bobletulipaner", "en": "Bubblegum tulips", "group": "green", "w": 2, "d": 1, "price": 30, "level": 3, "use": "", "walk": 0, "layer": 1 }, "poppies": { "nb": "Valmuer", "en": "Poppies", "group": "green", "w": 2, "d": 1, "price": 34, "level": 5, "use": "", "walk": 0, "layer": 1 }, "sunsettulips": { "nb": "Solnedgangstulipaner", "en": "Sunset tulips", "group": "green", "w": 2, "d": 1, "price": 45, "level": 7, "use": "", "walk": 0, "layer": 1 }, "bluebells": { "nb": "Blåklokker", "en": "Bluebells", "group": "green", "w": 2, "d": 1, "price": 55, "level": 8, "use": "", "walk": 0, "layer": 1 }, "peonies": { "nb": "Peoner", "en": "Peonies", "group": "green", "w": 2, "d": 1, "price": 75, "level": 10, "use": "", "walk": 0, "layer": 1 }, "cosmos": { "nb": "Pyntekorg", "en": "Cosmos", "group": "green", "w": 2, "d": 1, "price": 110, "level": 13, "use": "", "walk": 0, "layer": 1 }, "redroses": { "nb": "Røde roser", "en": "Red roses", "group": "green", "w": 2, "d": 1, "price": 140, "level": 15, "use": "", "walk": 0, "layer": 1 }, "icetulips": { "nb": "Istulipaner", "en": "Ice tulips", "group": "green", "w": 2, "d": 1, "price": 190, "level": 18, "use": "", "walk": 0, "layer": 1 }, "foxgloves": { "nb": "Revebjeller", "en": "Foxgloves", "group": "green", "w": 2, "d": 1, "price": 250, "level": 21, "use": "", "walk": 0, "layer": 1 }, "whiteroses": { "nb": "Hvite roser", "en": "White roses", "group": "green", "w": 2, "d": 1, "price": 330, "level": 25, "use": "", "walk": 0, "layer": 1 }, "bluehydrangea": { "nb": "Blå hortensia", "en": "Blue hydrangea", "group": "green", "w": 2, "d": 1, "price": 520, "level": 31, "use": "", "walk": 0, "layer": 1 }, "pinkhydrangea": { "nb": "Rosa hortensia", "en": "Pink hydrangea", "group": "green", "w": 2, "d": 1, "price": 730, "level": 37, "use": "", "walk": 0, "layer": 1 }, "goldroses": { "nb": "Gullroser", "en": "Golden roses", "group": "green", "w": 2, "d": 1, "price": 1450, "level": 55, "use": "", "walk": 0, "layer": 1 }, "rainbowtree": { "nb": "Regnbuetre", "en": "Rainbow tree", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 16, "use": "any:rest", "walk": 0, "layer": 1, "gems": 28 }, "moontree": { "nb": "Månetre", "en": "Moonlight tree", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 26, "use": "any:rest", "walk": 0, "layer": 1, "gems": 34 }, "moonflowers": { "nb": "Måneblomster", "en": "Moonflowers", "group": "rare", "w": 2, "d": 1, "price": 0, "level": 12, "use": "", "walk": 0, "layer": 1, "gems": 14 }, "rainbowbed": { "nb": "Regnbuebed", "en": "Rainbow bed", "group": "rare", "w": 2, "d": 1, "price": 0, "level": 18, "use": "", "walk": 0, "layer": 1, "gems": 16 }, "xmastree": { "nb": "Stort juletre", "en": "Big Christmas tree", "group": "feast", "w": 2, "d": 2, "price": 320, "level": 2, "use": "", "walk": 0, "layer": 1, "feast": "christmas" }, "xmasgifts": { "nb": "Gavehaug", "en": "Pile of presents", "group": "feast", "w": 1, "d": 1, "price": 60, "level": 1, "use": "any:play", "walk": 0, "layer": 1, "feast": "christmas" }, "candycane": { "nb": "Sukkerstang", "en": "Candy cane", "group": "feast", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "christmas" }, "xmasarch": { "nb": "Juleport", "en": "Christmas arch", "group": "feast", "w": 3, "d": 1, "price": 190, "level": 4, "use": "", "walk": 1, "layer": 1, "feast": "christmas" }, "xmaskennel": { "nb": "Julehundehus", "en": "Christmas doghouse", "group": "feast", "w": 2, "d": 2, "price": 210, "level": 3, "use": "dog:rest", "walk": 0, "layer": 1, "feast": "christmas" }, "gingerhouse": { "nb": "Pepperkakehus", "en": "Gingerbread house", "group": "feast", "w": 2, "d": 2, "price": 350, "level": 8, "use": "cat:rest", "walk": 0, "layer": 1, "feast": "christmas" }, "nutcracker": { "nb": "Nøtteknekker", "en": "Nutcracker", "group": "feast", "w": 1, "d": 1, "price": 95, "level": 5, "use": "", "walk": 0, "layer": 1, "feast": "christmas" }, "reindeer": { "nb": "Halmrein", "en": "Straw reindeer", "group": "feast", "w": 1, "d": 1, "price": 135, "level": 6, "use": "", "walk": 0, "layer": 1, "feast": "christmas" }, "silverfir": { "nb": "Sølvgran", "en": "Silver fir", "group": "feast", "w": 2, "d": 2, "price": 185, "level": 7, "use": "any:rest", "walk": 0, "layer": 1, "feast": "christmas" }, "poinsettia": { "nb": "Julestjerner", "en": "Poinsettias", "group": "feast", "w": 2, "d": 1, "price": 50, "level": 2, "use": "", "walk": 0, "layer": 1, "feast": "christmas" }, "sleigh": { "nb": "Julenissens slede", "en": "Santa's sleigh", "group": "feast", "w": 3, "d": 2, "price": 0, "level": 5, "use": "any:sit", "walk": 0, "layer": 1, "feast": "christmas", "gems": 28 }, "fireworks": { "nb": "Fyrverkeri", "en": "Fireworks", "group": "feast", "w": 2, "d": 1, "price": 130, "level": 3, "use": "", "walk": 0, "layer": 1, "feast": "newyear" }, "midnight": { "nb": "Midnattsuret", "en": "Midnight clock", "group": "feast", "w": 1, "d": 1, "price": 330, "level": 8, "use": "", "walk": 0, "layer": 1, "feast": "newyear" }, "partytable": { "nb": "Festbord", "en": "Party table", "group": "feast", "w": 2, "d": 1, "price": 140, "level": 5, "use": "any:eat", "walk": 0, "layer": 1, "feast": "newyear" }, "confettitree": { "nb": "Konfettitre", "en": "Confetti tree", "group": "feast", "w": 2, "d": 2, "price": 180, "level": 6, "use": "any:rest", "walk": 0, "layer": 1, "feast": "newyear" }, "icedogart": { "nb": "Ishund", "en": "Ice sculpture dog", "group": "feast", "w": 1, "d": 1, "price": 0, "level": 4, "use": "", "walk": 0, "layer": 1, "feast": "newyear", "gems": 16 }, "heartarch": { "nb": "Hjerteport", "en": "Heart arch", "group": "feast", "w": 3, "d": 1, "price": 180, "level": 4, "use": "", "walk": 1, "layer": 1, "feast": "valentine" }, "lovebench": { "nb": "Vennebenk", "en": "Friendship bench", "group": "feast", "w": 2, "d": 1, "price": 110, "level": 3, "use": "any:sit", "walk": 0, "layer": 1, "feast": "valentine" }, "hearttree": { "nb": "Hjertetre", "en": "Heart tree", "group": "feast", "w": 2, "d": 2, "price": 200, "level": 7, "use": "any:rest", "walk": 0, "layer": 1, "feast": "valentine" }, "heartbed": { "nb": "Rosehjerte", "en": "Rose heart", "group": "feast", "w": 2, "d": 1, "price": 60, "level": 2, "use": "", "walk": 0, "layer": 1, "feast": "valentine" }, "lovefount": { "nb": "Hjertefontene", "en": "Heart fountain", "group": "feast", "w": 2, "d": 2, "price": 0, "level": 8, "use": "any:sit", "walk": 0, "layer": 1, "feast": "valentine", "gems": 22 }, "redlanterns": { "nb": "Røde lykter", "en": "Red lanterns", "group": "feast", "w": 3, "d": 1, "price": 150, "level": 3, "use": "", "walk": 1, "layer": 1, "feast": "lunar" }, "moongate": { "nb": "Måneport", "en": "Moon gate", "group": "feast", "w": 3, "d": 1, "price": 400, "level": 9, "use": "", "walk": 1, "layer": 1, "feast": "lunar" }, "plumtree": { "nb": "Plommetre", "en": "Plum blossom tree", "group": "feast", "w": 2, "d": 2, "price": 140, "level": 5, "use": "any:rest", "walk": 0, "layer": 1, "feast": "lunar" }, "mandarins": { "nb": "Mandarintre", "en": "Mandarin tree", "group": "feast", "w": 1, "d": 1, "price": 70, "level": 2, "use": "", "walk": 0, "layer": 1, "feast": "lunar" }, "luckdragon": { "nb": "Lykkedragen", "en": "Lucky dragon", "group": "feast", "w": 3, "d": 1, "price": 0, "level": 6, "use": "any:play", "walk": 0, "layer": 1, "feast": "lunar", "gems": 26 }, "eggbasket": { "nb": "Eggekurv", "en": "Egg basket", "group": "feast", "w": 1, "d": 1, "price": 60, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "easter" }, "eggtree": { "nb": "Påsketre", "en": "Easter egg tree", "group": "feast", "w": 2, "d": 2, "price": 150, "level": 5, "use": "any:rest", "walk": 0, "layer": 1, "feast": "easter" }, "bunnystatue": { "nb": "Påskehare", "en": "Easter bunny", "group": "feast", "w": 1, "d": 1, "price": 120, "level": 4, "use": "", "walk": 0, "layer": 1, "feast": "easter" }, "bunnyhouse": { "nb": "Kaninhus", "en": "Bunny house", "group": "feast", "w": 2, "d": 2, "price": 260, "level": 7, "use": "any:rest", "walk": 0, "layer": 1, "feast": "easter" }, "daffodils": { "nb": "Påskeliljer", "en": "Daffodils", "group": "feast", "w": 2, "d": 1, "price": 45, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "easter" }, "chickcart": { "nb": "Kyllingvogn", "en": "Chick cart", "group": "feast", "w": 2, "d": 1, "price": 0, "level": 3, "use": "any:play", "walk": 0, "layer": 1, "feast": "easter", "gems": 18 }, "ribbonpole": { "nb": "Båndstang", "en": "Ribbon pole", "group": "feast", "w": 2, "d": 2, "price": 160, "level": 4, "use": "any:play", "walk": 0, "layer": 1, "feast": "may" }, "brassstage": { "nb": "Korpsscene", "en": "Marching band stage", "group": "feast", "w": 2, "d": 2, "price": 360, "level": 9, "use": "", "walk": 0, "layer": 1, "feast": "may" }, "ribbonarch": { "nb": "Sløyfeport", "en": "Rosette arch", "group": "feast", "w": 3, "d": 1, "price": 150, "level": 3, "use": "", "walk": 1, "layer": 1, "feast": "may" }, "waffles": { "nb": "Vaffelbod", "en": "Waffle stand", "group": "feast", "w": 2, "d": 1, "price": 200, "level": 6, "use": "any:eat", "walk": 0, "layer": 1, "feast": "may" }, "springbed": { "nb": "Nasjonalbedet", "en": "Parade flowers", "group": "feast", "w": 2, "d": 1, "price": 45, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "may" }, "bonfire": { "nb": "Sankthansbål", "en": "Midsummer bonfire", "group": "feast", "w": 2, "d": 2, "price": 170, "level": 5, "use": "any:sit", "walk": 0, "layer": 1, "feast": "midsummer" }, "flowerpole": { "nb": "Midtsommerstang", "en": "Midsummer pole", "group": "feast", "w": 2, "d": 2, "price": 240, "level": 7, "use": "", "walk": 0, "layer": 1, "feast": "midsummer" }, "strawtable": { "nb": "Jordbærbord", "en": "Strawberry table", "group": "feast", "w": 2, "d": 1, "price": 130, "level": 4, "use": "any:eat", "walk": 0, "layer": 1, "feast": "midsummer" }, "meadowbed": { "nb": "Markblomster", "en": "Meadow flowers", "group": "feast", "w": 2, "d": 1, "price": 45, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "midsummer" }, "saunaraft": { "nb": "Badstue", "en": "Little sauna", "group": "feast", "w": 3, "d": 2, "price": 0, "level": 8, "use": "any:rest", "walk": 0, "layer": 1, "feast": "midsummer", "gems": 28 }, "petarch": { "nb": "Potepallongport", "en": "Paw balloon arch", "group": "feast", "w": 3, "d": 1, "price": 170, "level": 3, "use": "", "walk": 1, "layer": 1, "feast": "animals" }, "petcake": { "nb": "Kjempekake", "en": "Giant pet cake", "group": "feast", "w": 2, "d": 2, "price": 210, "level": 6, "use": "any:eat", "walk": 0, "layer": 1, "feast": "animals" }, "petflag": { "nb": "Dyrevennflagg", "en": "Animal friend flag", "group": "feast", "w": 1, "d": 1, "price": 60, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "animals" }, "petkennel": { "nb": "Regnbuehytta", "en": "Rainbow kennel", "group": "feast", "w": 2, "d": 2, "price": 300, "level": 8, "use": "any:rest", "walk": 0, "layer": 1, "feast": "animals" }, "petstatue": { "nb": "Bestevenner", "en": "Best friends statue", "group": "feast", "w": 1, "d": 1, "price": 0, "level": 5, "use": "", "walk": 0, "layer": 1, "feast": "animals", "gems": 24 }, "jack": { "nb": "Gresskarlykt", "en": "Jack-o'-lantern", "group": "feast", "w": 1, "d": 1, "price": 50, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "halloween" }, "spookhouse": { "nb": "Spøkelseshuset", "en": "Haunted doghouse", "group": "feast", "w": 2, "d": 2, "price": 290, "level": 7, "use": "dog:rest", "walk": 0, "layer": 1, "feast": "halloween" }, "ghostlamp": { "nb": "Lite spøkelse", "en": "Little ghost", "group": "feast", "w": 1, "d": 1, "price": 90, "level": 3, "use": "", "walk": 0, "layer": 1, "feast": "halloween" }, "cauldron": { "nb": "Heksegryte", "en": "Bubbling cauldron", "group": "feast", "w": 1, "d": 1, "price": 110, "level": 4, "use": "", "walk": 0, "layer": 1, "feast": "halloween" }, "batarch": { "nb": "Flaggermusport", "en": "Bat arch", "group": "feast", "w": 3, "d": 1, "price": 175, "level": 5, "use": "", "walk": 1, "layer": 1, "feast": "halloween" }, "spidertree": { "nb": "Skrekktre", "en": "Spooky tree", "group": "feast", "w": 2, "d": 2, "price": 170, "level": 6, "use": "cat:rest", "walk": 0, "layer": 1, "feast": "halloween" }, "mooncat": { "nb": "Månekatten", "en": "Moonlight cat", "group": "feast", "w": 1, "d": 1, "price": 0, "level": 4, "use": "", "walk": 0, "layer": 1, "feast": "halloween", "gems": 18 }, "haystack": { "nb": "Høystakk", "en": "Haystack", "group": "feast", "w": 2, "d": 2, "price": 95, "level": 2, "use": "cat:rest", "walk": 0, "layer": 1, "feast": "harvest" }, "scarecrow": { "nb": "Fugleskremsel", "en": "Scarecrow", "group": "feast", "w": 1, "d": 1, "price": 80, "level": 3, "use": "", "walk": 0, "layer": 1, "feast": "harvest" }, "harvestcart": { "nb": "Høstvogn", "en": "Harvest cart", "group": "feast", "w": 2, "d": 1, "price": 165, "level": 5, "use": "", "walk": 0, "layer": 1, "feast": "harvest" }, "cornarch": { "nb": "Maisport", "en": "Corn arch", "group": "feast", "w": 3, "d": 1, "price": 145, "level": 4, "use": "", "walk": 1, "layer": 1, "feast": "harvest" }, "asters": { "nb": "Høstasters", "en": "Autumn asters", "group": "feast", "w": 2, "d": 1, "price": 45, "level": 1, "use": "", "walk": 0, "layer": 1, "feast": "harvest" }, "cornucopia": { "nb": "Overflødighetshorn", "en": "Horn of plenty", "group": "feast", "w": 2, "d": 1, "price": 0, "level": 6, "use": "any:eat", "walk": 0, "layer": 1, "feast": "harvest", "gems": 20 }, "f_ad": { "nb": "Andorra", "en": "Andorra", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 0 }, "f_ae": { "nb": "De forente arabiske emirater", "en": "United Arab Emirates", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 1 }, "f_af": { "nb": "Afghanistan", "en": "Afghanistan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 2 }, "f_ag": { "nb": "Antigua og Barbuda", "en": "Antigua & Barbuda", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 3 }, "f_ai": { "nb": "Anguilla", "en": "Anguilla", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 4 }, "f_al": { "nb": "Albania", "en": "Albania", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 5 }, "f_am": { "nb": "Armenia", "en": "Armenia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 6 }, "f_ao": { "nb": "Angola", "en": "Angola", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 7 }, "f_ar": { "nb": "Argentina", "en": "Argentina", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 8 }, "f_as": { "nb": "Amerikansk Samoa", "en": "American Samoa", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 9 }, "f_at": { "nb": "Østerrike", "en": "Austria", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 10 }, "f_au": { "nb": "Australia", "en": "Australia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 11 }, "f_aw": { "nb": "Aruba", "en": "Aruba", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 12 }, "f_ax": { "nb": "Åland", "en": "Åland Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 13 }, "f_az": { "nb": "Aserbajdsjan", "en": "Azerbaijan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 14 }, "f_ba": { "nb": "Bosnia-Hercegovina", "en": "Bosnia & Herzegovina", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 15 }, "f_bb": { "nb": "Barbados", "en": "Barbados", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 16 }, "f_bd": { "nb": "Bangladesh", "en": "Bangladesh", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 17 }, "f_be": { "nb": "Belgia", "en": "Belgium", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 18 }, "f_bf": { "nb": "Burkina Faso", "en": "Burkina Faso", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 19 }, "f_bg": { "nb": "Bulgaria", "en": "Bulgaria", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 20 }, "f_bh": { "nb": "Bahrain", "en": "Bahrain", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 21 }, "f_bi": { "nb": "Burundi", "en": "Burundi", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 22 }, "f_bj": { "nb": "Benin", "en": "Benin", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 23 }, "f_bl": { "nb": "Saint-Barthélemy", "en": "St. Barthélemy", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 24 }, "f_bm": { "nb": "Bermuda", "en": "Bermuda", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 25 }, "f_bn": { "nb": "Brunei", "en": "Brunei", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 26 }, "f_bo": { "nb": "Bolivia", "en": "Bolivia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 27 }, "f_bq": { "nb": "Karibisk Nederland", "en": "Caribbean Netherlands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 28 }, "f_br": { "nb": "Brasil", "en": "Brazil", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 29 }, "f_bs": { "nb": "Bahamas", "en": "Bahamas", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 30 }, "f_bt": { "nb": "Bhutan", "en": "Bhutan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 31 }, "f_bw": { "nb": "Botswana", "en": "Botswana", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 32 }, "f_by": { "nb": "Belarus", "en": "Belarus", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 33 }, "f_bz": { "nb": "Belize", "en": "Belize", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 34 }, "f_ca": { "nb": "Canada", "en": "Canada", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 35 }, "f_cc": { "nb": "Kokosøyene", "en": "Cocos (Keeling) Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 36 }, "f_cd": { "nb": "DR Kongo", "en": "DR Congo", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 37 }, "f_cf": { "nb": "Den sentralafrikanske republikk", "en": "Central African Republic", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 38 }, "f_cg": { "nb": "Kongo", "en": "Congo", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 39 }, "f_ch": { "nb": "Sveits", "en": "Switzerland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 40 }, "f_ci": { "nb": "Elfenbenskysten", "en": "Côte d’Ivoire", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 41 }, "f_ck": { "nb": "Cookøyene", "en": "Cook Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 42 }, "f_cl": { "nb": "Chile", "en": "Chile", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 43 }, "f_cm": { "nb": "Kamerun", "en": "Cameroon", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 44 }, "f_cn": { "nb": "Kina", "en": "China", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 45 }, "f_co": { "nb": "Colombia", "en": "Colombia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 46 }, "f_cr": { "nb": "Costa Rica", "en": "Costa Rica", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 47 }, "f_cu": { "nb": "Cuba", "en": "Cuba", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 48 }, "f_cv": { "nb": "Kapp Verde", "en": "Cape Verde", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 49 }, "f_cw": { "nb": "Curaçao", "en": "Curaçao", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 50 }, "f_cx": { "nb": "Christmasøya", "en": "Christmas Island", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 51 }, "f_cy": { "nb": "Kypros", "en": "Cyprus", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 52 }, "f_cz": { "nb": "Tsjekkia", "en": "Czechia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 53 }, "f_de": { "nb": "Tyskland", "en": "Germany", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 54 }, "f_dj": { "nb": "Djibouti", "en": "Djibouti", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 55 }, "f_dk": { "nb": "Danmark", "en": "Denmark", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 56 }, "f_dm": { "nb": "Dominica", "en": "Dominica", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 57 }, "f_do": { "nb": "Den dominikanske republikk", "en": "Dominican Republic", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 58 }, "f_dz": { "nb": "Algerie", "en": "Algeria", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 59 }, "f_ec": { "nb": "Ecuador", "en": "Ecuador", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 60 }, "f_ee": { "nb": "Estland", "en": "Estonia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 61 }, "f_eg": { "nb": "Egypt", "en": "Egypt", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 62 }, "f_eh": { "nb": "Vest-Sahara", "en": "Western Sahara", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 63 }, "f_er": { "nb": "Eritrea", "en": "Eritrea", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 64 }, "f_es": { "nb": "Spania", "en": "Spain", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 65 }, "f_et": { "nb": "Etiopia", "en": "Ethiopia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 66 }, "f_fi": { "nb": "Finland", "en": "Finland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 67 }, "f_fj": { "nb": "Fiji", "en": "Fiji", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 68 }, "f_fk": { "nb": "Falklandsøyene", "en": "Falkland Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 69 }, "f_fm": { "nb": "Mikronesiaføderasjonen", "en": "Micronesia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 70 }, "f_fo": { "nb": "Færøyene", "en": "Faroe Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 71 }, "f_fr": { "nb": "Frankrike", "en": "France", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 72 }, "f_ga": { "nb": "Gabon", "en": "Gabon", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 73 }, "f_gb": { "nb": "Storbritannia", "en": "United Kingdom", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 74 }, "f_gbeng": { "nb": "England", "en": "England", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 75 }, "f_gbnir": { "nb": "Nord-Irland", "en": "Northern Ireland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 76 }, "f_gbsct": { "nb": "Skottland", "en": "Scotland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 77 }, "f_gbwls": { "nb": "Wales", "en": "Wales", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 78 }, "f_gd": { "nb": "Grenada", "en": "Grenada", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 79 }, "f_ge": { "nb": "Georgia", "en": "Georgia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 80 }, "f_gf": { "nb": "Fransk Guyana", "en": "French Guiana", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 81 }, "f_gg": { "nb": "Guernsey", "en": "Guernsey", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 82 }, "f_gh": { "nb": "Ghana", "en": "Ghana", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 83 }, "f_gi": { "nb": "Gibraltar", "en": "Gibraltar", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 84 }, "f_gl": { "nb": "Grønland", "en": "Greenland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 85 }, "f_gm": { "nb": "Gambia", "en": "Gambia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 86 }, "f_gn": { "nb": "Guinea", "en": "Guinea", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 87 }, "f_gp": { "nb": "Guadeloupe", "en": "Guadeloupe", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 88 }, "f_gq": { "nb": "Ekvatorial-Guinea", "en": "Equatorial Guinea", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 89 }, "f_gr": { "nb": "Hellas", "en": "Greece", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 90 }, "f_gt": { "nb": "Guatemala", "en": "Guatemala", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 91 }, "f_gu": { "nb": "Guam", "en": "Guam", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 92 }, "f_gw": { "nb": "Guinea-Bissau", "en": "Guinea-Bissau", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 93 }, "f_gy": { "nb": "Guyana", "en": "Guyana", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 94 }, "f_hk": { "nb": "Hongkong", "en": "Hong Kong", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 95 }, "f_hn": { "nb": "Honduras", "en": "Honduras", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 96 }, "f_hr": { "nb": "Kroatia", "en": "Croatia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 97 }, "f_ht": { "nb": "Haiti", "en": "Haiti", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 98 }, "f_hu": { "nb": "Ungarn", "en": "Hungary", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 99 }, "f_id": { "nb": "Indonesia", "en": "Indonesia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 100 }, "f_ie": { "nb": "Irland", "en": "Ireland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 101 }, "f_il": { "nb": "Israel", "en": "Israel", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 102 }, "f_im": { "nb": "Isle of Man", "en": "Isle of Man", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 103 }, "f_in": { "nb": "India", "en": "India", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 104 }, "f_iq": { "nb": "Irak", "en": "Iraq", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 105 }, "f_ir": { "nb": "Iran", "en": "Iran", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 106 }, "f_is": { "nb": "Island", "en": "Iceland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 107 }, "f_it": { "nb": "Italia", "en": "Italy", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 108 }, "f_je": { "nb": "Jersey", "en": "Jersey", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 109 }, "f_jm": { "nb": "Jamaica", "en": "Jamaica", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 110 }, "f_jo": { "nb": "Jordan", "en": "Jordan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 111 }, "f_jp": { "nb": "Japan", "en": "Japan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 112 }, "f_ke": { "nb": "Kenya", "en": "Kenya", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 113 }, "f_kg": { "nb": "Kirgisistan", "en": "Kyrgyzstan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 114 }, "f_kh": { "nb": "Kambodsja", "en": "Cambodia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 115 }, "f_ki": { "nb": "Kiribati", "en": "Kiribati", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 116 }, "f_km": { "nb": "Komorene", "en": "Comoros", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 117 }, "f_kn": { "nb": "Saint Kitts og Nevis", "en": "St. Kitts & Nevis", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 118 }, "f_kp": { "nb": "Nord-Korea", "en": "North Korea", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 119 }, "f_kr": { "nb": "Sør-Korea", "en": "South Korea", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 120 }, "f_kw": { "nb": "Kuwait", "en": "Kuwait", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 121 }, "f_ky": { "nb": "Caymanøyene", "en": "Cayman Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 122 }, "f_kz": { "nb": "Kasakhstan", "en": "Kazakhstan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 123 }, "f_la": { "nb": "Laos", "en": "Laos", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 124 }, "f_lb": { "nb": "Libanon", "en": "Lebanon", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 125 }, "f_lc": { "nb": "St. Lucia", "en": "St. Lucia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 126 }, "f_li": { "nb": "Liechtenstein", "en": "Liechtenstein", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 127 }, "f_lk": { "nb": "Sri Lanka", "en": "Sri Lanka", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 128 }, "f_lr": { "nb": "Liberia", "en": "Liberia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 129 }, "f_ls": { "nb": "Lesotho", "en": "Lesotho", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 130 }, "f_lt": { "nb": "Litauen", "en": "Lithuania", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 131 }, "f_lu": { "nb": "Luxemburg", "en": "Luxembourg", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 132 }, "f_lv": { "nb": "Latvia", "en": "Latvia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 133 }, "f_ly": { "nb": "Libya", "en": "Libya", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 134 }, "f_ma": { "nb": "Marokko", "en": "Morocco", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 135 }, "f_mc": { "nb": "Monaco", "en": "Monaco", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 136 }, "f_md": { "nb": "Moldova", "en": "Moldova", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 137 }, "f_me": { "nb": "Montenegro", "en": "Montenegro", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 138 }, "f_mg": { "nb": "Madagaskar", "en": "Madagascar", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 139 }, "f_mh": { "nb": "Marshalløyene", "en": "Marshall Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 140 }, "f_mk": { "nb": "Nord-Makedonia", "en": "North Macedonia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 141 }, "f_ml": { "nb": "Mali", "en": "Mali", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 142 }, "f_mm": { "nb": "Myanmar", "en": "Myanmar", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 143 }, "f_mn": { "nb": "Mongolia", "en": "Mongolia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 144 }, "f_mo": { "nb": "Macao", "en": "Macao", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 145 }, "f_mp": { "nb": "Nord-Marianene", "en": "Northern Mariana Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 146 }, "f_mq": { "nb": "Martinique", "en": "Martinique", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 147 }, "f_mr": { "nb": "Mauritania", "en": "Mauritania", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 148 }, "f_ms": { "nb": "Montserrat", "en": "Montserrat", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 149 }, "f_mt": { "nb": "Malta", "en": "Malta", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 150 }, "f_mu": { "nb": "Mauritius", "en": "Mauritius", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 151 }, "f_mv": { "nb": "Maldivene", "en": "Maldives", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 152 }, "f_mw": { "nb": "Malawi", "en": "Malawi", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 153 }, "f_mx": { "nb": "Mexico", "en": "Mexico", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 154 }, "f_my": { "nb": "Malaysia", "en": "Malaysia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 155 }, "f_mz": { "nb": "Mosambik", "en": "Mozambique", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 156 }, "f_na": { "nb": "Namibia", "en": "Namibia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 157 }, "f_nc": { "nb": "Ny-Caledonia", "en": "New Caledonia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 158 }, "f_ne": { "nb": "Niger", "en": "Niger", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 159 }, "f_nf": { "nb": "Norfolkøya", "en": "Norfolk Island", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 160 }, "f_ng": { "nb": "Nigeria", "en": "Nigeria", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 161 }, "f_ni": { "nb": "Nicaragua", "en": "Nicaragua", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 162 }, "f_nl": { "nb": "Nederland", "en": "Netherlands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 163 }, "f_no": { "nb": "Norge", "en": "Norway", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 164 }, "f_np": { "nb": "Nepal", "en": "Nepal", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 165 }, "f_nr": { "nb": "Nauru", "en": "Nauru", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 166 }, "f_nu": { "nb": "Niue", "en": "Niue", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 167 }, "f_nz": { "nb": "New Zealand", "en": "New Zealand", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 168 }, "f_om": { "nb": "Oman", "en": "Oman", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 169 }, "f_pa": { "nb": "Panama", "en": "Panama", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 170 }, "f_pe": { "nb": "Peru", "en": "Peru", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 171 }, "f_pf": { "nb": "Fransk Polynesia", "en": "French Polynesia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 172 }, "f_pg": { "nb": "Papua Ny-Guinea", "en": "Papua New Guinea", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 173 }, "f_ph": { "nb": "Filippinene", "en": "Philippines", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 174 }, "f_pk": { "nb": "Pakistan", "en": "Pakistan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 175 }, "f_pl": { "nb": "Polen", "en": "Poland", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 176 }, "f_pm": { "nb": "Saint-Pierre-et-Miquelon", "en": "St. Pierre & Miquelon", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 177 }, "f_pn": { "nb": "Pitcairnøyene", "en": "Pitcairn Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 178 }, "f_pr": { "nb": "Puerto Rico", "en": "Puerto Rico", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 179 }, "f_ps": { "nb": "Palestina", "en": "Palestine", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 180 }, "f_pt": { "nb": "Portugal", "en": "Portugal", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 181 }, "f_pw": { "nb": "Palau", "en": "Palau", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 182 }, "f_py": { "nb": "Paraguay", "en": "Paraguay", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 183 }, "f_qa": { "nb": "Qatar", "en": "Qatar", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 184 }, "f_re": { "nb": "Réunion", "en": "Réunion", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 185 }, "f_ro": { "nb": "Romania", "en": "Romania", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 186 }, "f_rs": { "nb": "Serbia", "en": "Serbia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 187 }, "f_ru": { "nb": "Russland", "en": "Russia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 188 }, "f_rw": { "nb": "Rwanda", "en": "Rwanda", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 189 }, "f_sa": { "nb": "Saudi-Arabia", "en": "Saudi Arabia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 190 }, "f_sb": { "nb": "Salomonøyene", "en": "Solomon Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 191 }, "f_sc": { "nb": "Seychellene", "en": "Seychelles", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 192 }, "f_sd": { "nb": "Sudan", "en": "Sudan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 193 }, "f_se": { "nb": "Sverige", "en": "Sweden", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 194 }, "f_sg": { "nb": "Singapore", "en": "Singapore", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 195 }, "f_sh": { "nb": "St. Helena", "en": "St. Helena", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 196 }, "f_si": { "nb": "Slovenia", "en": "Slovenia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 197 }, "f_sk": { "nb": "Slovakia", "en": "Slovakia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 198 }, "f_sl": { "nb": "Sierra Leone", "en": "Sierra Leone", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 199 }, "f_sm": { "nb": "San Marino", "en": "San Marino", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 200 }, "f_sn": { "nb": "Senegal", "en": "Senegal", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 201 }, "f_so": { "nb": "Somalia", "en": "Somalia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 202 }, "f_sr": { "nb": "Surinam", "en": "Suriname", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 203 }, "f_ss": { "nb": "Sør-Sudan", "en": "South Sudan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 204 }, "f_st": { "nb": "São Tomé og Príncipe", "en": "São Tomé & Príncipe", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 205 }, "f_sv": { "nb": "El Salvador", "en": "El Salvador", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 206 }, "f_sx": { "nb": "Sint Maarten", "en": "Sint Maarten", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 207 }, "f_sy": { "nb": "Syria", "en": "Syria", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 208 }, "f_sz": { "nb": "Eswatini", "en": "Eswatini", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 209 }, "f_tc": { "nb": "Turks- og Caicosøyene", "en": "Turks & Caicos Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 210 }, "f_td": { "nb": "Tsjad", "en": "Chad", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 211 }, "f_tg": { "nb": "Togo", "en": "Togo", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 212 }, "f_th": { "nb": "Thailand", "en": "Thailand", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 213 }, "f_tj": { "nb": "Tadsjikistan", "en": "Tajikistan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 214 }, "f_tk": { "nb": "Tokelau", "en": "Tokelau", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 215 }, "f_tl": { "nb": "Øst-Timor", "en": "Timor-Leste", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 216 }, "f_tm": { "nb": "Turkmenistan", "en": "Turkmenistan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 217 }, "f_tn": { "nb": "Tunisia", "en": "Tunisia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 218 }, "f_to": { "nb": "Tonga", "en": "Tonga", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 219 }, "f_tr": { "nb": "Tyrkia", "en": "Türkiye", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 220 }, "f_tt": { "nb": "Trinidad og Tobago", "en": "Trinidad & Tobago", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 221 }, "f_tv": { "nb": "Tuvalu", "en": "Tuvalu", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 222 }, "f_tw": { "nb": "Taiwan", "en": "Taiwan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 223 }, "f_tz": { "nb": "Tanzania", "en": "Tanzania", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 224 }, "f_ua": { "nb": "Ukraina", "en": "Ukraine", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 225 }, "f_ug": { "nb": "Uganda", "en": "Uganda", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 226 }, "f_us": { "nb": "USA", "en": "USA", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 227 }, "f_uy": { "nb": "Uruguay", "en": "Uruguay", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 228 }, "f_uz": { "nb": "Usbekistan", "en": "Uzbekistan", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 229 }, "f_va": { "nb": "Vatikanstaten", "en": "Vatican City", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 230 }, "f_vc": { "nb": "St. Vincent og Grenadinene", "en": "St. Vincent & Grenadines", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 231 }, "f_ve": { "nb": "Venezuela", "en": "Venezuela", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 232 }, "f_vg": { "nb": "De britiske jomfruøyene", "en": "British Virgin Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 233 }, "f_vi": { "nb": "De amerikanske jomfruøyene", "en": "U.S. Virgin Islands", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 234 }, "f_vn": { "nb": "Vietnam", "en": "Vietnam", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 235 }, "f_vu": { "nb": "Vanuatu", "en": "Vanuatu", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 236 }, "f_wf": { "nb": "Wallis og Futuna", "en": "Wallis & Futuna", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 237 }, "f_ws": { "nb": "Samoa", "en": "Samoa", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 238 }, "f_xk": { "nb": "Kosovo", "en": "Kosovo", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 239 }, "f_ye": { "nb": "Jemen", "en": "Yemen", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 240 }, "f_yt": { "nb": "Mayotte", "en": "Mayotte", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 241 }, "f_za": { "nb": "Sør-Afrika", "en": "South Africa", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 242 }, "f_zm": { "nb": "Zambia", "en": "Zambia", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 243 }, "f_zw": { "nb": "Zimbabwe", "en": "Zimbabwe", "group": "flag", "w": 1, "d": 1, "price": 40, "level": 1, "use": "", "walk": 0, "layer": 1, "flag": 244 }, "rampkennel": { "nb": "Hundehus med takterrasse", "en": "Rooftop kennel", "group": "dog", "w": 3, "d": 2, "price": 220, "level": 13, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "logden": { "nb": "Tømmerhiet", "en": "Log den", "group": "dog", "w": 2, "d": 2, "price": 320, "level": 17, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "bonebed": { "nb": "Kjøttbeinseng", "en": "Bone bed", "group": "dog", "w": 2, "d": 1, "price": 230, "level": 19, "use": "dog:sleep", "walk": 0, "layer": 1, "since": 14 }, "railkennel": { "nb": "Togvognhuset", "en": "Railway kennel", "group": "dog", "w": 3, "d": 2, "price": 1000, "level": 28, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "dogjetty": { "nb": "Badebrygge for hunder", "en": "Splash jetty", "group": "dog", "w": 3, "d": 2, "price": 1350, "level": 34, "use": "dog:play", "walk": 0, "layer": 1, "since": 14 }, "igloo": { "nb": "Iglohiet", "en": "Igloo den", "group": "dog", "w": 2, "d": 2, "price": 2150, "level": 41, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "dogvilla": { "nb": "Hundevillaen", "en": "Veranda villa", "group": "dog", "w": 4, "d": 3, "price": 12500, "level": 62, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "dogspa": { "nb": "Hundespa", "en": "Dog hot tub", "group": "dog", "w": 2, "d": 2, "price": 12000, "level": 74, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "shepherdwagon": { "nb": "Gjetervogna", "en": "Shepherd's wagon", "group": "dog", "w": 3, "d": 2, "price": 25000, "level": 90, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "hillden": { "nb": "Jordhiet", "en": "Hillside den", "group": "dog", "w": 3, "d": 3, "price": 47000, "level": 108, "use": "dog:rest", "walk": 0, "layer": 1, "since": 14 }, "laundrynest": { "nb": "Vaskekurven", "en": "Laundry basket nest", "group": "cat", "w": 1, "d": 1, "price": 85, "level": 12, "use": "cat:sleep", "walk": 0, "layer": 1, "since": 14 }, "teapothouse": { "nb": "Tekannehuset", "en": "Teapot house", "group": "cat", "w": 2, "d": 2, "price": 280, "level": 16, "use": "cat:rest", "walk": 0, "layer": 1, "since": 14 }, "eggchair": { "nb": "Hengekurv", "en": "Hanging basket chair", "group": "cat", "w": 1, "d": 1, "price": 310, "level": 20, "use": "cat:sleep", "walk": 0, "layer": 1, "since": 14 }, "catshelf": { "nb": "Bokhylle for katter", "en": "Bookshelf perch", "group": "cat", "w": 2, "d": 1, "price": 550, "level": 26, "use": "cat:rest", "walk": 0, "layer": 1, "since": 14 }, "fishboat": { "nb": "Den lille fiskebåten", "en": "Little fishing boat", "group": "cat", "w": 2, "d": 2, "price": 1000, "level": 32, "use": "cat:rest", "walk": 0, "layer": 1, "since": 14 }, "climbwall": { "nb": "Klatreveggen", "en": "Climbing wall", "group": "cat", "w": 3, "d": 1, "price": 2050, "level": 44, "use": "cat:play", "walk": 0, "layer": 1, "since": 14 }, "catcafe": { "nb": "Værhårkafeen", "en": "Whisker café", "group": "cat", "w": 3, "d": 2, "price": 5750, "level": 52, "use": "cat:rest", "walk": 0, "layer": 1, "since": 14 }, "moonswing": { "nb": "Månehusken", "en": "Moon swing", "group": "cat", "w": 2, "d": 1, "price": 7900, "level": 66, "use": "cat:rest", "walk": 0, "layer": 1, "since": 14 }, "cattower": { "nb": "Kattetårnet", "en": "Sky-high cat tower", "group": "cat", "w": 2, "d": 2, "price": 18500, "level": 80, "use": "cat:rest", "walk": 0, "layer": 1, "since": 14 }, "catpagoda": { "nb": "Kattepagoden", "en": "Cat pagoda", "group": "cat", "w": 3, "d": 3, "price": 55000, "level": 112, "use": "cat:rest", "walk": 0, "layer": 1, "since": 14 }, "hopscotch": { "nb": "Potehopp", "en": "Paw hopscotch", "group": "play", "w": 3, "d": 1, "price": 60, "level": 11, "use": "any:play", "walk": 1, "layer": 0, "since": 14 }, "bonehunt": { "nb": "Skattesand", "en": "Treasure sandpit", "group": "play", "w": 2, "d": 2, "price": 240, "level": 18, "use": "dog:play", "walk": 0, "layer": 1, "since": 14 }, "logbridge": { "nb": "Stokkebrua", "en": "Log bridge", "group": "play", "w": 3, "d": 1, "price": 280, "level": 21, "use": "dog:play", "walk": 0, "layer": 1, "since": 14 }, "frisbeegoal": { "nb": "Frisbeekurv", "en": "Frisbee basket", "group": "play", "w": 1, "d": 1, "price": 330, "level": 25, "use": "dog:play", "walk": 0, "layer": 1, "since": 14 }, "watersteps": { "nb": "Vanntrappa", "en": "Water steps", "group": "play", "w": 3, "d": 2, "price": 1250, "level": 36, "use": "any:play", "walk": 0, "layer": 1, "since": 14 }, "bouncycastle": { "nb": "Hoppeslottet", "en": "Bouncy castle", "group": "play", "w": 3, "d": 3, "price": 4250, "level": 47, "use": "any:play", "walk": 0, "layer": 1, "since": 14 }, "hedgemaze": { "nb": "Labyrinten", "en": "Hedge maze", "group": "play", "w": 4, "d": 4, "price": 9650, "level": 57, "use": "any:play", "walk": 0, "layer": 1, "since": 14 }, "splashtower": { "nb": "Plasketårnet", "en": "Splash tower", "group": "play", "w": 2, "d": 2, "price": 8900, "level": 65, "use": "any:play", "walk": 0, "layer": 1, "since": 14 }, "racetrack": { "nb": "Poteløpet", "en": "Paw racetrack", "group": "play", "w": 4, "d": 3, "price": 14500, "level": 76, "use": "any:play", "walk": 0, "layer": 1, "since": 14 }, "zipline": { "nb": "Taubanen", "en": "Ball cableway", "group": "play", "w": 4, "d": 1, "price": 18000, "level": 88, "use": "any:play", "walk": 0, "layer": 1, "since": 14 }, "adventurefort": { "nb": "Eventyrborgen", "en": "Adventure fort", "group": "play", "w": 4, "d": 3, "price": 44500, "level": 104, "use": "any:play", "walk": 0, "layer": 1, "since": 14 }, "album": { "nb": "Adopsjonsalbumet", "en": "Adoption scrapbook", "group": "people", "w": 1, "d": 1, "price": 140, "level": 15, "use": "", "walk": 0, "layer": 1, "since": 14 }, "coffeecart": { "nb": "Kaffevogna", "en": "Coffee cart", "group": "people", "w": 2, "d": 1, "price": 480, "level": 22, "use": "", "walk": 0, "layer": 1, "since": 14 }, "rockers": { "nb": "Gyngestolene", "en": "Rocking chairs", "group": "people", "w": 2, "d": 1, "price": 410, "level": 24, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "photobooth": { "nb": "Fotoboksen", "en": "Photo booth", "group": "people", "w": 2, "d": 1, "price": 680, "level": 27, "use": "", "walk": 0, "layer": 1, "since": 14 }, "pawwall": { "nb": "Veggen med poteavtrykk", "en": "Paw print wall", "group": "people", "w": 3, "d": 1, "price": 950, "level": 33, "use": "", "walk": 0, "layer": 1, "since": 14 }, "readingnook": { "nb": "Historiekroken", "en": "Story corner", "group": "people", "w": 3, "d": 2, "price": 2050, "level": 39, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "foodtruck": { "nb": "Matvogna", "en": "Food truck", "group": "people", "w": 3, "d": 2, "price": 3750, "level": 46, "use": "", "walk": 0, "layer": 1, "since": 14 }, "pawfountain": { "nb": "Potefontenen", "en": "Grand paw fountain", "group": "people", "w": 3, "d": 3, "price": 11000, "level": 60, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "cinema": { "nb": "Utekinoen", "en": "Outdoor cinema", "group": "people", "w": 4, "d": 3, "price": 11500, "level": 64, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "clocktower": { "nb": "Klokketårnet", "en": "Clock tower", "group": "people", "w": 2, "d": 2, "price": 14500, "level": 72, "use": "", "walk": 0, "layer": 1, "since": 14 }, "oldtram": { "nb": "Den gamle trikken", "en": "The old tram", "group": "people", "w": 4, "d": 2, "price": 21500, "level": 82, "use": "any:rest", "walk": 0, "layer": 1, "since": 14 }, "observatory": { "nb": "Observatoriet", "en": "Observatory", "group": "people", "w": 3, "d": 3, "price": 31500, "level": 94, "use": "", "walk": 0, "layer": 1, "since": 14 }, "familystatue": { "nb": "Statuen «Endelig hjemme»", "en": "Forever Home statue", "group": "people", "w": 2, "d": 2, "price": 26000, "level": 99, "use": "", "walk": 0, "layer": 1, "since": 14 }, "swanbench": { "nb": "Svanebenken", "en": "Swan bench", "group": "people", "w": 2, "d": 1, "price": 21500, "level": 105, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "carpkites": { "nb": "Vindfiskene", "en": "Carp streamers", "group": "people", "w": 2, "d": 1, "price": 20500, "level": 107, "use": "", "walk": 0, "layer": 1, "since": 14 }, "ferriswheel": { "nb": "Pariserhjulet", "en": "Ferris wheel", "group": "people", "w": 4, "d": 2, "price": 62500, "level": 115, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "goldenpaw": { "nb": "Den store gullpoten", "en": "The great golden paw", "group": "people", "w": 2, "d": 2, "price": 55500, "level": 118, "use": "", "walk": 0, "layer": 1, "since": 14 }, "dreamgate": { "nb": "Drømmeporten", "en": "Dream gate", "group": "people", "w": 4, "d": 1, "price": 60000, "level": 119, "use": "", "walk": 0, "layer": 1, "since": 14 }, "flowerbarrow": { "nb": "Trillebår med blomster", "en": "Flower wheelbarrow", "group": "green", "w": 2, "d": 1, "price": 90, "level": 10, "use": "", "walk": 0, "layer": 1, "since": 14 }, "bootplant": { "nb": "Støvler med blomster", "en": "Rain-boot planters", "group": "green", "w": 1, "d": 1, "price": 60, "level": 11, "use": "", "walk": 0, "layer": 1, "since": 14 }, "flowerball": { "nb": "Blomsterkuler", "en": "Flower ball stand", "group": "green", "w": 1, "d": 1, "price": 85, "level": 13, "use": "", "walk": 0, "layer": 1, "since": 14 }, "birdhouse": { "nb": "Fuglehuset", "en": "Birdhouse", "group": "green", "w": 1, "d": 1, "price": 100, "level": 14, "use": "", "walk": 0, "layer": 1, "since": 14 }, "teacup": { "nb": "Tekopp med roser", "en": "Teacup of roses", "group": "green", "w": 1, "d": 1, "price": 160, "level": 17, "use": "", "walk": 0, "layer": 1, "since": 14 }, "giantsun": { "nb": "Kjempesolsikker", "en": "Giant sunflowers", "group": "green", "w": 2, "d": 1, "price": 540, "level": 29, "use": "", "walk": 0, "layer": 1, "since": 14 }, "bunnybush": { "nb": "Kaninbusk", "en": "Bunny topiary", "group": "green", "w": 1, "d": 1, "price": 570, "level": 31, "use": "", "walk": 0, "layer": 1, "since": 14 }, "frogpond": { "nb": "Froskedammen", "en": "Frog pond", "group": "green", "w": 2, "d": 2, "price": 1050, "level": 35, "use": "cat:sit", "walk": 0, "layer": 1, "since": 14 }, "zengarden": { "nb": "Steinhagen", "en": "Quiet stone garden", "group": "green", "w": 3, "d": 2, "price": 1750, "level": 40, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "bonsai": { "nb": "Bonsaitre", "en": "Bonsai", "group": "green", "w": 1, "d": 1, "price": 1400, "level": 43, "use": "", "walk": 0, "layer": 1, "since": 14 }, "heartgarden": { "nb": "Hjertebedet", "en": "Heart flower bed", "group": "green", "w": 2, "d": 2, "price": 2950, "level": 49, "use": "", "walk": 0, "layer": 1, "since": 14 }, "butterflyhouse": { "nb": "Sommerfuglhuset", "en": "Butterfly house", "group": "green", "w": 3, "d": 3, "price": 6700, "level": 53, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "flowerstairs": { "nb": "Blomstertrappa", "en": "Flower staircase", "group": "green", "w": 3, "d": 2, "price": 6700, "level": 58, "use": "cat:sit", "walk": 0, "layer": 1, "since": 14 }, "orangery": { "nb": "Orangeriet", "en": "Orangery", "group": "green", "w": 4, "d": 3, "price": 20500, "level": 78, "use": "", "walk": 0, "layer": 1, "since": 14 }, "peacockbush": { "nb": "Påfuglbusken", "en": "Peacock topiary", "group": "green", "w": 2, "d": 1, "price": 12500, "level": 84, "use": "", "walk": 0, "layer": 1, "since": 14 }, "secretgarden": { "nb": "Den hemmelige hagen", "en": "Secret garden", "group": "green", "w": 4, "d": 4, "price": 35000, "level": 96, "use": "any:rest", "walk": 0, "layer": 1, "since": 14 }, "flamingos": { "nb": "Flamingoer", "en": "Flamingos", "group": "green", "w": 2, "d": 1, "price": 12000, "level": 97, "use": "", "walk": 0, "layer": 1, "since": 14 }, "glasstree": { "nb": "Glasstreet", "en": "Glass tree", "group": "green", "w": 2, "d": 2, "price": 24000, "level": 102, "use": "any:rest", "walk": 0, "layer": 1, "since": 14 }, "grandtree": { "nb": "Bestemortreet", "en": "Grandmother tree", "group": "green", "w": 4, "d": 4, "price": 52000, "level": 110, "use": "any:rest", "walk": 0, "layer": 1, "since": 14 }, "moonbridge": { "nb": "Buebrua", "en": "Moon bridge", "group": "green", "w": 3, "d": 2, "price": 44500, "level": 114, "use": "any:sit", "walk": 0, "layer": 1, "since": 14 }, "elephantbush": { "nb": "Elefantbusken", "en": "Elephant topiary", "group": "green", "w": 2, "d": 2, "price": 35000, "level": 116, "use": "", "walk": 0, "layer": 1, "since": 14 }, "pawpath": { "nb": "Potesti", "en": "Paw print path", "group": "path", "w": 2, "d": 2, "price": 30, "level": 16, "use": "", "walk": 1, "layer": 0, "since": 14 }, "mosaic": { "nb": "Mosaikksti", "en": "Mosaic path", "group": "path", "w": 2, "d": 2, "price": 105, "level": 30, "use": "", "walk": 1, "layer": 0, "since": 14 }, "lanternfence": { "nb": "Lyktegjerde", "en": "Lantern fence", "group": "path", "w": 2, "d": 1, "price": 135, "level": 37, "use": "", "walk": 0, "layer": 1, "since": 14 }, "rosefence": { "nb": "Rosegjerde", "en": "Rose fence", "group": "path", "w": 2, "d": 1, "price": 260, "level": 50, "use": "", "walk": 0, "layer": 1, "since": 14 }, "shellpath": { "nb": "Skjellsti", "en": "Seashell path", "group": "path", "w": 2, "d": 2, "price": 310, "level": 54, "use": "", "walk": 1, "layer": 0, "since": 14 }, "marble": { "nb": "Marmorsti", "en": "Marble path", "group": "path", "w": 2, "d": 2, "price": 570, "level": 68, "use": "", "walk": 1, "layer": 0, "since": 14 }, "balustrade": { "nb": "Hvit balustrade", "en": "White balustrade", "group": "path", "w": 2, "d": 1, "price": 690, "level": 74, "use": "", "walk": 0, "layer": 1, "since": 14 }, "grandgate": { "nb": "Slottsporten", "en": "Grand gate", "group": "path", "w": 2, "d": 1, "price": 7300, "level": 86, "use": "", "walk": 1, "layer": 1, "since": 14 }, "cloudbed": { "nb": "Skysenga", "en": "Cloud bed", "group": "rare", "w": 2, "d": 1, "price": 0, "level": 15, "use": "any:sleep", "walk": 0, "layer": 1, "gems": 16, "since": 14 }, "rockinghorse": { "nb": "Gyngehesten", "en": "Starlight rocking horse", "group": "rare", "w": 1, "d": 1, "price": 0, "level": 22, "use": "", "walk": 0, "layer": 1, "gems": 18, "since": 14 }, "crystaltree": { "nb": "Krystalltreet", "en": "Crystal tree", "group": "rare", "w": 2, "d": 2, "price": 0, "level": 36, "use": "any:rest", "walk": 0, "layer": 1, "gems": 32, "since": 14 }, "auroraarch": { "nb": "Nordlysbuen", "en": "Aurora arch", "group": "rare", "w": 3, "d": 1, "price": 0, "level": 56, "use": "", "walk": 0, "layer": 1, "gems": 38, "since": 14 }, "dragonslide": { "nb": "Dragesklia", "en": "Dragon slide", "group": "rare", "w": 3, "d": 2, "price": 0, "level": 71, "use": "any:play", "walk": 0, "layer": 1, "gems": 45, "since": 14 }, "starfountain": { "nb": "Stjernefontenen", "en": "Star fountain", "group": "rare", "w": 3, "d": 3, "price": 0, "level": 92, "use": "any:sit", "walk": 0, "layer": 1, "gems": 52, "since": 14 }, "moonpavilion": { "nb": "Månepaviljongen", "en": "Moon pavilion", "group": "rare", "w": 3, "d": 3, "price": 0, "level": 113, "use": "any:rest", "walk": 0, "layer": 1, "gems": 60, "since": 14 } }, "sets": [[["mesh", 2, 3, 0], ["meshgate", 5, 3, 0], ["mesh", 7, 3, 0], ["mesh", 9, 3, 0], ["mesh", 3, 6, 0], ["mesh", 5, 6, 0], ["mesh", 7, 6, 0], ["mesh", 9, 6, 0], ["mesh", 9, 5, 1], ["mesh", 1, 5, 1], ["doghouse", 7, 5, 0], ["balls", 5, 5, 0], ["bowls", 4, 5, 0], ["dogbed", 3, 5, 0], ["bench", 9, 0, 0], ["cattree", -11, 4, 0], ["cathouse", -10, 6, 0], ["cushion", -9, 4, 0], ["scratcher", -10, 4, 0], ["bush", -4, 6, 0], ["board", 3, -1, 0], ["bags", 2, 0, 0], ["pawsign", -3, 0, 0], ["flowerbed", -3, -3, 1], ["flowerbed", 3, -4, 0], ["lamp", -9, 0, 0], ["birch", 9, -4, 0], ["birch", -10, -3, 0], ["birch", -7, -11, 0], ["berry", -2, -10, 0], ["birch", 6, -11, 0], ["berry", 1, -17, 0], ["catio", 9, -17, 0], ["bush", -7, -17, 0], ["bench", -6, -15, 0], ["lamp", 6, -15, 0], ["cushion", 6, -17, 0]], [["kennels", 18, -17, 0], ["dogbed", 16, -15, 0], ["bowls", 20, -15, 0], ["fountain", 24, -5, 0], ["bench", 21, -5, 0], ["blankets", 31, -15, 0], ["oak", 33, -16, 0], ["birch", 21, -14, 0], ["flowerbed", 17, -5, 0], ["flowerbed", 19, -5, 0], ["cushion", 29, -6, 0], ["cushion", 31, -6, 0], ["cattree", 30, -6, 0], ["scratcher", 32, -6, 0], ["birch", 33, -3, 0], ["birch", 21, -1, 0], ["lamp", 25, 0, 0], ["lamp", 22, -10, 0], ["pawsign", 15, -10, 0], ["hedge", 17, 6, 0], ["hedge", 19, 6, 0], ["bench", 26, 4, 1], ["bush", 32, 4, 0], ["lupin", 32, 0, 0]], [["rail", -20, -20, 0], ["rail", -18, -20, 0], ["rail", -16, -20, 0], ["aframe", -19, -18, 0], ["seesaw", -18, -16, 0], ["hurdle", -16, -17, 1], ["hurdle", -21, -17, 1], ["weave", -18, -6, 0], ["hurdle", -22, -6, 0], ["tires", -31, -6, 0], ["dogpool", -33, -5, 0], ["digbox", -21, -14, 0], ["balls", -22, -5, 0], ["tube", -25, -6, 0], ["bench", -16, -5, 0], ["birch", -22, -2, 0], ["birch", -33, -2, 0], ["birch", -21, -12, 0], ["pump", -16, -10, 0], ["pawsign", -26, 0, 0], ["lamp", -29, 0, 0], ["lamp", -16, -15, 0], ["bench", -31, -15, 0], ["berry", -33, -12, 0]], [["pond", 26, -27, 0], ["bench", 23, -27, 1], ["oak", 29, -26, 0], ["oak", 30, -29, 0], ["doghouse3", 22, -34, 0], ["doghouse2", 25, -34, 0], ["doghouse", 28, -34, 0], ["dogbed", 23, -32, 0], ["dogbed", 26, -32, 0], ["bowls", 29, -32, 0], ["hedge", 21, -37, 0], ["hedge", 23, -37, 0], ["hedge", 25, -37, 0], ["hedge", 27, -37, 0], ["hedge", 29, -37, 0], ["cathouse", 14, -34, 0], ["cushion", 13, -32, 0], ["cushion", 15, -32, 0], ["cattree", 16, -34, 0], ["catnip", 18, -34, 0], ["rock2", 18, -31, 0], ["birch", 12, -26, 0], ["oak", -12, -26, 0], ["birch", -21, -25, 0], ["birch", -22, -34, 0], ["oak", -12, -35, 0], ["berry", 3, -26, 0], ["berry", 3, -35, 0], ["bench", 4, -29, 0], ["bench", -4, -29, 0], ["lamp", 2, -24, 0], ["lamp", 2, -33, 0], ["lupin", -30, -29, 0], ["rock2", -31, -26, 0], ["pine1", 31, -35, 0], ["pine1", 12, -30, 0]], [["arch", 3, -48, 0], ["board", 4, -43, 0], ["board", -3, -43, 0], ["cafe", 24, -44, 0], ["cafe", 27, -46, 0], ["picnic", 24, -47, 0], ["picnic", 29, -43, 0], ["balls", 21, -48, 0], ["doghouse", 14, -55, 0], ["doghouse2", 17, -55, 0], ["dogpool", 12, -47, 0], ["catbridge", -13, -48, 0], ["cattree", -12, -46, 0], ["cushion", -13, -45, 0], ["apple", 29, -49, 0], ["apple", 26, -49, 0], ["apple", -29, -48, 0], ["oak", -22, -46, 0], ["oak", 12, -44, 0], ["birch", 4, -46, 0], ["birch", -4, -46, 0], ["birch", -14, -55, 0], ["flowerbed", 4, -53, 0], ["flowerbed", -3, -53, 0], ["lamp", 2, -49, 0], ["lamp", -3, -49, 0], ["bench", 4, -57, 0], ["bench", -4, -57, 0], ["blankets", -22, -55, 0], ["berry", 27, -55, 0], ["lupin", 11, -55, 0], ["fountain", 21, -46, 0]], [], [], [], [], []] };
// Teeth, ears, check-ups, vaccines and the small mishaps of an ordinary life. The vet's corner has things that last (gear)
// and things that are used up (stock). They cost coins, but nobody is ever turned away: when the purse is empty the vet
// takes the bill herself. Nothing gets worse by being away. What the player does not get round to, the vet does.
// An app from before this round has no picture of any of it. While it is in use nothing new is asked for.
function newApp(s) {
    return s.app === undefined || s.app >= 16;
}
var tartar = 0.3, wax = 0.24, 
// From here on an animal asks for it.
overdue = 78, passDays = 14, wormDays = 30, 
// Something bought in the middle of a treatment comes out of the vet's own bag and costs a little more.
bagShare = 1.25, nipLasts = 480, nipRest = 7200;
function clinicOf(s, now) {
    if (!s.clinic) {
        s.clinic = { gear: {}, stock: {}, no: 0, next: 0 };
        // Those who have built for a while find the first things in the cupboard. New ones get them as they grow.
    }
    var v = s.clinic;
    if (!v.first && level(s.xp) >= 4) {
        v.first = now;
        for (var _i = 0, _a = lifeData.clinic.first.gear; _i < _a.length; _i++) {
            var k = _a[_i];
            v.gear[k] = 1;
        }
        for (var k in lifeData.clinic.first.stock)
            v.stock[k] = (v.stock[k] || 0) + lifeData.clinic.first.stock[k];
    }
    return v;
}
// An animal's own card: how much tartar and wax, when it last had a check-up and a tablet.
function healthOf(s, c, now) {
    if (!c.life.health)
        c.life.health = {
            at: now,
            teeth: Math.round(15 + 45 * dice(s, "teeth", c.caseNo)),
            ears: Math.round(10 + 45 * dice(s, "ears", c.caseNo)),
            exam: 0,
            worm: 0,
        };
    return c.life.health;
}
function healthDrift(s, now) {
    var v = clinicOf(s, now), all = housemates(s), share = Math.min(1, flock / Math.max(1, all.length));
    for (var _i = 0, all_2 = all; _i < all_2.length; _i++) {
        var c = all_2[_i];
        var h = healthOf(s, c, now), hours = (now - h.at) / HOUR;
        if (hours <= 0)
            continue;
        h.at = now;
        h.teeth = Math.min(100, h.teeth + tartar * (v.gear.sonic ? 0.6 : 1) * share * hours);
        h.ears = Math.min(100, h.ears + wax * share * hours);
        if (c.life.sore && c.life.sore.until <= now)
            delete c.life.sore;
    }
}
// What the vet's corner adds to what an animal asks for. A check-up and playing are never in the way of a new home.
function healthAsks(s, c, list, now) {
    if (!newApp(s))
        return;
    var h = c.life.health, lvl = level(s.xp), ill = s.clinic && s.clinic.hurt;
    if (ill && ill.who === c.caseNo)
        list.unshift("hurt");
    if (!h)
        return;
    if (h.teeth > overdue && lvl >= 7)
        list.push("teeth");
    if (h.ears > overdue && lvl >= 9)
        list.push("ears");
}
function passes(s) {
    return passDays * DAY * (s.clinic && s.clinic.gear.microscope ? 2 : 1);
}
// The health passport: six stamps. A friend who leaves with all of them has had the best start it could get.
function stamps(s, c, now) {
    var l = c.life, h = l.health || {};
    return [
        l.shots >= 3 ? 1 : 0,
        h.exam && now - h.exam < passes(s) ? 1 : 0,
        h.teeth <= 45 ? 1 : 0,
        h.ears <= 45 ? 1 : 0,
        h.worm && now - h.worm < wormDays * DAY ? 1 : 0,
        l.nails <= 45 ? 1 : 0,
    ];
}
function healthy(s, c, now) {
    return !!c.life && stamps(s, c, now).every(function (n) { return n === 1; });
}
// A bigger shelter buys better medicine and looks after more animals, so what is used up costs more level by level.
// It stops at level forty: players who only have a few minutes a day do not earn more after that.
// The client has the same rule in domain/life.gd.
function curePrice(s, price) {
    return Math.round(price * (1 + Math.min(30, Math.max(0, level(s.xp) - 10)) / 20));
}
// One of something from the cupboard, or straight out of the vet's bag. Never a reason to stop.
function useUp(s, k, now, bag) {
    if (bag === void 0) { bag = bagShare; }
    if (!k)
        return;
    var v = s.clinic;
    if (v.stock[k] > 0) {
        v.stock[k]--;
        return;
    }
    var cost = Math.min(s.coins, Math.round(curePrice(s, lifeData.clinic.stock[k].price) * bag));
    if (cost > 0)
        credit(s, "vet:" + k + ":" + s.revision, -cost, now);
}
// The vet lends out her own. As much as there is in the purse, and otherwise for nothing.
function borrow(s, k, now) {
    var cost = Math.min(s.coins, curePrice(s, lifeData.clinic.borrow[k]));
    if (cost > 0)
        credit(s, "borrow:" + k + ":" + s.revision, -cost, now);
}
function hurtOf(id) {
    return lifeData.clinic.hurts.filter(function (h) { return h.id === id; })[0];
}
// Days go by, and now and then somebody steps on something. One at a time, at no fixed hour, and not often.
function nextMishap(s, now) {
    var v = s.clinic, gap = 28 + 56 * dice(s, "mishapgap", v.no);
    return now + Math.round(gap * (v.gear.xray ? 1.45 : 1) * HOUR);
}
function mishaps(s, now) {
    var v = s.clinic, season = s.season;
    if (v.hurt) {
        var here = housemates(s).some(function (c) { return c.caseNo === v.hurt.who; });
        if (!here) {
            delete v.hurt;
            v.next = nextMishap(s, now);
        }
        else if (v.hurt.until <= now) {
            // The player was away. The vet has seen to it, and the animal is on its feet again.
            var c_1 = resident(s, String(v.hurt.who));
            v.last = { k: v.hurt.k, who: v.hurt.who, at: v.hurt.until, vet: 1 };
            bandageOn(s, c_1, hurtOf(v.hurt.k), v.hurt.until);
            delete v.hurt;
            v.next = nextMishap(s, now);
        }
        return;
    }
    if (level(s.xp) < 5 || !newApp(s))
        return;
    // The first one comes the same day the shelter is big enough for it.
    if (!v.next)
        v.next = now + Math.round((2 + 4 * dice(s, "mishapfirst", 0)) * HOUR);
    if (v.next > now)
        return;
    var all = housemates(s).filter(function (c) { return !c.nap && !(c.life.sore && c.life.sore.until > now); });
    if (all.length < 2) {
        v.next = now + 6 * HOUR;
        return;
    }
    v.no++;
    var c = all[Math.floor(dice(s, "mishapwho", v.no) * all.length)], kind = feline(c.caseNo) ? "cat" : "dog", pool = lifeData.clinic.hurts.filter(function (h) { return h.when.indexOf(season) >= 0 && (h.who === "any" || h.who === kind) && !(v.last && v.last.k === h.id); });
    var left = dice(s, "mishap", v.no) * pool.reduce(function (n, h) { return n + h.weight; }, 0), of = pool[0];
    for (var _i = 0, pool_1 = pool; _i < pool_1.length; _i++) {
        var h = pool_1[_i];
        of = h;
        if ((left -= h.weight) < 0)
            break;
    }
    v.hurt = { no: v.no, who: c.caseNo, k: of.id, at: now, until: now + 20 * HOUR };
}
function bandageOn(s, c, of, at) {
    if (of.rest)
        c.life.sore = {
            k: of.id,
            spot: of.spot,
            wrap: of.steps.some(function (q) { return q[0] === "wrap"; }) ? 1 : 0,
            until: at + Math.round(of.rest * (s.clinic.gear.healinglamp ? 0.5 : 1) * HOUR),
        };
}
// On every request, before anybody says what they need.
function health(s, now) {
    if (!s.farm || !s.bowls)
        return;
    clinicOf(s, now);
    healthDrift(s, now);
    if (s.caseNo >= 1)
        mishaps(s, now);
    for (var _i = 0, _a = housemates(s); _i < _a.length; _i++) {
        var c = _a[_i];
        if (s.clinic.hurt && s.clinic.hurt.who === c.caseNo)
            c.life.ill = s.clinic.hurt.k;
        else
            delete c.life.ill;
        // Whether this one cares for catnip. It shows when somebody tries.
        if (feline(c.caseNo))
            c.life.keen = noNip(s, c.caseNo) ? 0 : 1;
    }
    if (s.pals)
        friendsOf(s);
}
// Friends are made by playing together. Older ones who have moved out are forgotten here, not by each other.
function friendsOf(s) {
    if (!s.pals)
        s.pals = {};
    var here = {};
    for (var _i = 0, _a = housemates(s); _i < _a.length; _i++) {
        var c = _a[_i];
        here[c.caseNo] = 1;
    }
    for (var k in s.pals) {
        var two = k.split("-");
        if (!here[two[0]] || !here[two[1]])
            delete s.pals[k];
    }
    return s.pals;
}
var bestAt = 6;
// Some cats do not care for catnip at all, and that is as it should be.
function noNip(s, no) {
    return dice(s, "nip", no) < 0.17;
}
function healthAction(s, a, now) {
    var p = a.split(":"), lvl = level(s.xp);
    if (["teeth", "ears", "exam", "worm", "treat", "buygear", "buycure", "nip", "playdate"].indexOf(p[0]) < 0 || p.length < 2)
        return false;
    var v = clinicOf(s, now), done = function (c, stat, xp) {
        c.tended = now;
        if (c.nap)
            c.woke = napSlot(now);
        c.needs[3] = Math.min(100, c.needs[3] + 2);
        award(s, xp * (stat === "nip" || stat === "pals" ? (themed(s, 2) ? 2 : 1) : 1));
        count(s, "care");
        count(s, "groom:" + stat);
    };
    switch (p[0]) {
        case "buygear": {
            var it = spare(lifeData.clinic.gear, p[1]);
            if (v.gear[p[1]])
                throw Error("OWNED");
            if (it.level > lvl)
                throw Error("LOCKED");
            if (Number(p[2]) !== it.price)
                throw Error("PRICE");
            credit(s, "gear:" + p[1], -it.price, now);
            v.gear[p[1]] = 1;
            return true;
        }
        case "buycure": {
            var it = spare(lifeData.clinic.stock, p[1]), n = Number(p[2]);
            if (!(n >= 1 && n <= 10) || n % 1)
                throw Error("ACTION");
            if (it.level > lvl)
                throw Error("LOCKED");
            if ((v.stock[p[1]] || 0) + n > 50)
                throw Error("LIMIT");
            var cost = curePrice(s, it.price) * n;
            if (Number(p[3]) !== cost)
                throw Error("PRICE");
            credit(s, "cure:" + p[1] + ":" + s.revision, -cost, now);
            v.stock[p[1]] = (v.stock[p[1]] || 0) + n;
            return true;
        }
        case "teeth": {
            var c = resident(s, p[1]), h = healthOf(s, c, now);
            if (h.teeth < 25)
                throw Error("CLEAN");
            var due = h.teeth >= 50;
            if (!v.gear.brush && !v.gear.sonic)
                borrow(s, "brush", now);
            useUp(s, "paste", now, 1);
            h.teeth = 0;
            c.needs[0] = Math.min(100, c.needs[0] + 3);
            done(c, "teeth", due ? 7 : 2);
            return true;
        }
        case "ears": {
            var c = resident(s, p[1]), h = healthOf(s, c, now);
            if (h.ears < 25)
                throw Error("CLEAN");
            var due = h.ears >= 50;
            if (!v.gear.earlight)
                borrow(s, "earlight", now);
            useUp(s, "drops", now, 1);
            h.ears = 0;
            c.needs[0] = Math.min(100, c.needs[0] + 3);
            done(c, "ears", due ? 7 : 2);
            return true;
        }
        case "worm": {
            var c = resident(s, p[1]), h = healthOf(s, c, now);
            if (lvl < lifeData.clinic.stock.wormtab.level)
                throw Error("LOCKED");
            if (h.worm && now - h.worm < wormDays * DAY)
                throw Error("WAIT");
            useUp(s, "wormtab", now, 1);
            h.worm = now;
            c.needs[0] = Math.min(100, c.needs[0] + 4);
            done(c, "worm", 6);
            return true;
        }
        case "exam": {
            var c = resident(s, p[1]), h = healthOf(s, c, now);
            if (!v.gear.stetho || !v.gear.thermo)
                throw Error("GEAR");
            if (h.exam && now - h.exam < passes(s))
                throw Error("WAIT");
            h.exam = now;
            c.needs[0] = Math.min(100, c.needs[0] + 6);
            done(c, "exam", 10);
            return true;
        }
        case "treat": {
            // treat:<mishap>. Sent when the finger has done every step, so nobody loses anything by putting the phone down halfway.
            var ill = v.hurt;
            if (!ill || Number(p[1]) !== ill.no)
                throw Error("ACTION");
            var of = hurtOf(ill.k), c = resident(s, String(ill.who));
            for (var _i = 0, _a = of.steps; _i < _a.length; _i++) {
                var step = _a[_i];
                useUp(s, step[1], now);
            }
            bandageOn(s, c, of, now);
            v.last = { k: ill.k, who: ill.who, at: now, vet: 0 };
            delete v.hurt;
            v.next = nextMishap(s, now);
            c.needs[0] = Math.min(100, c.needs[0] + 8);
            c.needs[3] = Math.min(100, c.needs[3] + 6);
            hearts(s, 2, "nurse", now, c.caseNo);
            done(c, "heal", 14);
            return true;
        }
        case "nip": {
            var c = resident(s, p[1]);
            if (!feline(c.caseNo))
                throw Error("TASTE");
            if (c.age && c.age.months < 6)
                throw Error("KITTEN");
            if (c.life.nip && now - c.life.nip < nipRest)
                throw Error("FULLUP");
            if (noNip(s, c.caseNo))
                throw Error("SHRUG");
            stock(s, "catnip", -1);
            c.life.nip = now;
            c.needs[5] = Math.min(100, c.needs[5] + 12);
            done(c, "play", 4);
            eventCheck(s, now);
            return true;
        }
        case "playdate": {
            var who = [];
            for (var _b = 0, _c = p[1].split(",").slice(0, 4); _b < _c.length; _b++) {
                var no = _c[_b];
                var c = resident(s, no);
                if (who.indexOf(c) < 0 && !c.partner)
                    who.push(c);
            }
            if (who.length < 2)
                throw Error("ACTION");
            var fresh = who.filter(function (c) { return c.life.energy >= 25; });
            if (fresh.length < 2)
                throw Error("TIRED");
            var known = friendsOf(s);
            for (var _d = 0, fresh_1 = fresh; _d < fresh_1.length; _d++) {
                var c = fresh_1[_d];
                c.life.energy = Math.max(0, c.life.energy - 30);
                c.life.coat = Math.max(floorAt, c.life.coat - 2);
                c.needs[5] = Math.min(100, c.needs[5] + 10);
                done(c, "pals", 2);
            }
            for (var i = 0; i < fresh.length; i++)
                for (var j = i + 1; j < fresh.length; j++) {
                    var k = Math.min(fresh[i].caseNo, fresh[j].caseNo) + "-" + Math.max(fresh[i].caseNo, fresh[j].caseNo);
                    known[k] = (known[k] || 0) + 1;
                    // Friends for life, and somebody saw to it that they met.
                    if (known[k] === bestAt)
                        hearts(s, 2, "friends", now, fresh[i].caseNo);
                }
            return true;
        }
    }
    return false;
}
// The good heart: what the player does for the animals when money pulls the other way. It has levels of its own beside
// experience. Money makes a shelter rich at once; a good heart is slow, and pays back over weeks. Families who got the friend
// that suits them keep sending a little, more of them the bigger the heart, and good homes hear about the shelter.
var heartTop = 30, thanksDays = 28, 
// What a happy family sends a day, as a share of what a home normally brings in. Four weeks make it a quarter more than one gift.
thanksShare = 0.045, 
// The jar by the door holds three days. Whoever looks in now and then loses nothing.
jarDays = 3;
// Hearts needed for a level: a handful at first, about thirteen thousand for the last one.
function heartAt(l) {
    var k = l - 1;
    return 6 * k * k + Math.floor((k * k * k) / 3);
}
function heartLevel(n) {
    var l = 1;
    while (l < heartTop && heartAt(l + 1) <= n)
        l++;
    return l;
}
// How many families can be sending something at the same time.
function thankers(l) {
    return Math.min(16, 4 + l);
}
// What choosing this home says about the player. all: every home that could be chosen just now, o among them.
// The match itself counts most. Turning down more money for a clearly better home counts extra, and so does the opposite.
function heartsFor(o, all, heads_) {
    if (heads_ === void 0) { heads_ = 1; }
    var f = o.fit;
    var n = f >= 90 ? 12 : f >= 80 ? 9 : f >= 70 ? 6 : f >= 58 ? 3 : -(3 + Math.round((58 - f) / 4));
    for (var _i = 0, _a = all || []; _i < _a.length; _i++) {
        var other = _a[_i];
        if (other === o)
            continue;
        var more = other.rate / Math.max(0.1, o.rate);
        if (f - other.fit >= 8 && more >= 1.1 && f >= 58)
            // The better home, although the other one paid more.
            n += Math.min(8, 2 + Math.round((more - 1) * 5));
        else if (other.fit - f >= 14 && more < 1)
            n -= Math.min(6, 2 + Math.round((1 / more - 1) * 4));
    }
    // Two or three friends at once count for more, but not for all of them.
    return n > 0 ? Math.round(n * (1 + (heads_ - 1) * 0.5)) : n;
}
function newHeart(now) {
    // paid: the last level whose gift has been opened.
    return { n: 0, top: 1, paid: 1, jar: 0, at: now, from: [], sum: 0, good: 0, homes: 0, news: [] };
}
// Older shelters have been good for a long time already. Their homes count, but there has to be something left to do.
function firstHeart(s, now) {
    var h = newHeart(now);
    for (var _i = 0, _a = s.album || []; _i < _a.length; _i++) {
        var page = _a[_i];
        if (page.kind === "memory" || page.kind === "mine")
            continue;
        h.homes++;
        if (page.match === undefined)
            h.n += 4;
        else {
            h.n = Math.max(0, h.n + heartsFor({ fit: page.match, rate: 1 }, []));
            if (page.match >= 75)
                h.good++;
        }
    }
    h.n = Math.min(h.n, heartAt(8));
    h.top = heartLevel(h.n);
    for (var _b = 0, _c = (s.album || []).slice(-12); _b < _c.length; _b++) {
        var page = _c[_b];
        if (page.match >= 75 && page.fam && page.at + thanksDays * DAY > now && h.from.length < 5)
            h.from.push(thanksFrom(page.index, page.fam, page.match, Math.min(page.money || 0, 900) || 180, page.at));
    }
    return h;
}
function thanksFrom(no, p, fit_, base, at) {
    return {
        n: no,
        p: p,
        c: Math.max(3, Math.round(base * thanksShare * Math.max(0.6, Math.min(1.25, (fit_ - 55) / 32)))),
        at: at,
        end: at + thanksDays * DAY,
    };
}
// Hearts won or lost. why is one word the client has a sentence for.
function hearts(s, n, why, now, no) {
    if (no === void 0) { no = -1; }
    var h = s.heart;
    if (!h || !n)
        return;
    h.n = Math.max(0, h.n + n);
    h.news = [[why, n, now, no]].concat(h.news).slice(0, 12);
    // The highest ever reached. Falling back and climbing again gives no new gifts.
    h.top = Math.max(h.top, heartLevel(h.n));
}
// Something for the yard on the way, all of it things that belong to a kind place.
var heartGifts = { 3: "heartbed", 6: "lovebench", 10: "hearttree", 15: "heartgarden", 20: "goldroses", 25: "catstatue", 30: "pawfountain" };
// Friends have moved. o is the home, all were the choices, base what these friends normally bring in.
function homeHeart(s, o, all, friends, base, now) {
    var h = s.heart;
    if (!h)
        return;
    var no = friends[0].caseNo;
    hearts(s, heartsFor(o, all, friends.length), o.fit < 58 ? "poor" : o.fit >= 80 ? "right" : "fair", now, no);
    h.homes += friends.length;
    // Six stamps in the passport: a new family gets a friend in the best of health.
    for (var _i = 0, friends_1 = friends; _i < friends_1.length; _i++) {
        var c = friends_1[_i];
        if (healthy(s, c, now))
            hearts(s, 2, "passport", now, c.caseNo);
    }
    if (o.fit < 75)
        return;
    h.good += friends.length;
    for (var _a = 0, friends_2 = friends; _a < friends_2.length; _a++) {
        var c = friends_2[_a];
        // A second chance, and somebody old who still found a sofa.
        if (c.again)
            hearts(s, 6, "again", now, c.caseNo);
        if (c.age && c.age.stage === 3)
            hearts(s, 4, "old", now, c.caseNo);
    }
    h.from.push(thanksFrom(no, o.p, o.fit, base, now));
    var most = thankers(heartLevel(h.n));
    if (h.from.length > most) {
        // No room for one more. The one with least left to give has done its part.
        h.from.sort(function (a, b) { return a.c * (a.end - now) - b.c * (b.end - now); });
        h.from = h.from.slice(h.from.length - most);
        h.from.sort(function (a, b) { return a.at - b.at; });
    }
}
// What this home would send a day, for the card. Only homes that suit the friend do.
function laterFrom(o, base) {
    return o.fit < 75 ? 0 : thanksFrom(0, null, o.fit, base, 0).c;
}
// On every request: what has come in since last time, and the numbers the client shows.
function heartState(s, now) {
    if (!s.farm)
        return;
    if (!s.heart)
        s.heart = firstHeart(s, now);
    var h = s.heart;
    var day = 0, sent = 0;
    for (var _i = 0, _a = h.from; _i < _a.length; _i++) {
        var g_1 = _a[_i];
        var span = Math.min(now, g_1.end) - Math.max(h.at, g_1.at);
        if (span > 0) {
            h.jar += (g_1.c * span) / DAY;
            sent += g_1.c;
        }
        if (g_1.end > now)
            day += g_1.c;
    }
    h.at = Math.max(h.at, now);
    h.from = h.from.filter(function (g) { return g.end > now; });
    // Three days from everybody who sent something. What came in before some of them stopped stays.
    h.room = Math.max(h.room || 0, Math.max(day, sent) * jarDays);
    if (h.jar > h.room)
        h.jar = h.room;
    h.day = day;
    h.level = heartLevel(h.n);
    h.low = heartAt(h.level);
    h.next = h.level < heartTop ? heartAt(h.level + 1) : 0;
    h.most = thankers(h.level);
    // The next gift: is it waiting, how many coins, and which thing.
    var g = Math.min(heartTop, h.paid + 1);
    h.gift = h.paid < heartTop ? [g, giftCoins(s, g), heartGifts[g] || ""] : [];
    h.meal = h.fed === Math.floor(now / DAY) ? 0 : mealSize(s);
}
function giftCoins(s, i) {
    return 40 * i + 8 * level(s.xp);
}
// A meal for strays and neighbours who have little: some food from the storehouse, once a day. Nothing diamonds can buy.
function mealSize(s) {
    return Math.min(12, 3 + Math.floor(level(s.xp) / 10));
}
function heartAction(s, a, now) {
    var p = a.split(":"), h = s.heart;
    if (!h)
        return false;
    if (p[0] === "thanks") {
        var coins = Math.floor(h.jar);
        if (coins < 1)
            throw Error("EMPTY");
        credit(s, "thanks:" + s.revision, coins, now);
        h.jar -= coins;
        h.room = 0;
        h.sum += coins;
        count(s, "thanks");
        return true;
    }
    if (p[0] === "share") {
        // share:<food>
        var meal = Object.prototype.hasOwnProperty.call(lifeData.meals, p[1]) ? lifeData.meals[p[1]] : null, day = Math.floor(now / DAY);
        if (!meal || meal.kind !== "food")
            throw Error("ITEM");
        if (h.fed === day)
            throw Error("OWNED");
        stock(s, p[1], -mealSize(s));
        h.fed = day;
        hearts(s, 2, "meal", now);
        count(s, "share");
        return true;
    }
    if (p[0] === "heartgift") {
        // One level at a time, opened by hand.
        if (h.paid >= h.top)
            throw Error("EMPTY");
        var i = ++h.paid;
        credit(s, "heart:" + i, giftCoins(s, i), now);
        if (i % 5 === 0)
            s.gems++;
        var thing = heartGifts[i];
        if (thing)
            s.items[thing] = (s.items[thing] || 0) + 1;
        return true;
    }
    return false;
}
// The bigger the heart, the more people are willing to give: a little for every level.
function goodName(s) {
    return s.heart ? 1 + 0.005 * (heartLevel(s.heart.n) - 1) : 1;
}
// The families: who they are, how well an animal would suit them, what they offer, and what happens afterwards.
// A home is always approved by Daria first. The number shown is about character: energy, company, children, peace.
// Money pays for the rescue work, never for the animal, and a poor match may bring a friend back for a new try.
function person(s) {
    var tag = [];
    for (var _i = 1; _i < arguments.length; _i++) {
        tag[_i - 1] = arguments[_i];
    }
    var d = function (k) { return dice.apply(void 0, __spreadArray([s, "person", k], tag, false)); }, pick = function (k, list) { return Math.floor(d(k) * list.length); }, she = d("she") < 0.5, work = pick("work", homesData.work), old = homesData.work[work].old, faces = homesData.looks[(old ? "old" : "") + (she ? "she" : "he")];
    return {
        // The first name: 1000 and up is a he.
        n: she
            ? Math.floor(d("n") * homesData.she)
            : 1000 + Math.floor(d("n") * homesData.he),
        f: Math.floor(d("f") * homesData.family),
        m: faces[Math.floor(d("m") * faces.length)],
        w: work,
        h: pick("home", homesData.home),
        c: pick("with", homesData.with),
        d: pick("day", homesData.day),
        q: Math.floor(d("q") * homesData.habit),
    };
}
// How well an animal and a home go together, 20 to 98, and the two or three things that count most.
function suit(c, p) {
    var work = homesData.work[p.w], home = homesData.home[p.h], have = homesData.with[p.c], day = homesData.day[p.d], t = c.traits || [50, 50, 50, 50, 50], stage = c.age ? c.age.stage : 1, pace = Math.max(5, Math.min(95, t[1] + (stage === 0 ? 14 : stage === 3 ? -34 : 0))), why = [], say = function (k, n) {
        if (n)
            why.push([k + (n > 0 ? "+" : "-"), n]);
    }, apart = Math.abs(pace - day.pace);
    say("pace", apart <= 20 ? 11 : apart >= 45 ? -17 : apart >= 32 ? -8 : 0);
    if (t[4] >= 50 || stage === 0)
        say("home", work.home >= 70 ? 9 : work.home <= 30 ? -15 : 0);
    if (have.kids)
        say("kids", t[0] >= 50 ? 7 : t[0] < 32 ? -14 : 0);
    if (have.pets)
        say("pets", t[0] >= 55 ? 6 : t[0] < 36 ? -12 : 0);
    if (t[3] >= 55)
        say("yard", home.yard ? 8 : -9);
    if (stage === 3 || pace < 35)
        say("calm", home.calm >= 65 ? 8 : home.calm <= 25 ? -11 : 0);
    if (stage === 0 && day.skill < 20)
        say("skill", -10);
    else if (day.skill >= 85)
        say("skill", 7);
    if (day.likes !== "any")
        say("kind", day.likes === (feline(c.caseNo) ? "cat" : "dog") ? 5 : -13);
    var sum = 66;
    for (var _i = 0, why_1 = why; _i < why_1.length; _i++) {
        var w = why_1[_i];
        sum += w[1];
    }
    // What counts most first, and always both sides when there are two.
    why.sort(function (a, b) { return Math.abs(b[1]) - Math.abs(a[1]); });
    var good = why.filter(function (w) { return w[1] > 0; }).map(function (w) { return w[0]; }), bad = why.filter(function (w) { return w[1] < 0; }).map(function (w) { return w[0]; });
    return {
        fit: Math.max(20, Math.min(98, Math.round(sum))),
        why: good.slice(0, 2).concat(bad.slice(0, 2)),
    };
}
function suitAll(cases, p) {
    var fit = 0, why = [];
    for (var _i = 0, cases_1 = cases; _i < cases_1.length; _i++) {
        var c = cases_1[_i];
        var one = suit(c, p);
        fit += one.fit;
        why = why.concat(one.why.filter(function (k) { return why.indexOf(k) < 0; }));
    }
    return { fit: Math.round(fit / cases.length), why: why.slice(0, 4) };
}
// One or two homes for the same friend. Money and match are drawn on their own, so neither tells about the other: the home that
// pays most is sometimes the wrong one, sometimes the very best, and sometimes the best one has little to give.
function offersFor(s, cases) {
    var tag = [];
    for (var _i = 2; _i < arguments.length; _i++) {
        tag[_i - 2] = arguments[_i];
    }
    var all = [], 
    // A shelter with a good name is heard of by more people.
    many = 14 + (s.heart ? Math.floor(heartLevel(s.heart.n) / 3) : 0), tenths = function (k, from, to) {
        return Math.round((from + (to - from) * dice.apply(void 0, __spreadArray([s, k], tag, false))) * 20) / 20;
    };
    for (var i = 0; i < many; i++) {
        var p = person.apply(void 0, __spreadArray(__spreadArray([s], tag, false), [i], false)), it = suitAll(cases, p);
        // Somebody there is nothing to say about, for or against, gives the player nothing to choose by.
        if (it.why.length)
            all.push({ p: p, fit: it.fit, why: it.why, rate: 1 });
    }
    all.sort(function (a, b) { return b.fit - a.fit; });
    var roll = dice.apply(void 0, __spreadArray([s, "offers"], tag, false)), 
    // Not always the same kind of people, but somebody good always comes.
    third = all[Math.floor(dice.apply(void 0, __spreadArray([s, "best"], tag, false)) * 3)], best = third.fit < 62 ? all[0] : third, others = all.filter(function (o) { return o !== best && o.p.m !== best.p.m; }), one = function (list) {
        return list.length ? list[Math.floor(dice.apply(void 0, __spreadArray([s, "other"], tag, false)) * list.length)] : null;
    }, lesser = others.filter(function (o) { return o.fit <= best.fit - 8 && o.fit >= 40; });
    var other = null;
    if (roll < 0.3) {
        // More money, and the wrong life for this one.
        other = one(others.filter(function (o) { return o.fit <= Math.min(58, best.fit - 14); }));
        if (other) {
            other.rate = tenths("rate", 1.45, 2.25);
            other.rich = 1;
        }
    }
    else if (roll < 0.56) {
        // The best home is also the one with most to give. Being good is not always a sacrifice.
        other = one(lesser);
        if (other) {
            best.rate = tenths("rate", 1.2, 1.7);
            other.rate = tenths("less", 0.8, 1.05);
        }
    }
    else if (roll < 0.76) {
        // The best home has little to give, and an ordinary one a little more.
        other = one(lesser.filter(function (o) { return o.fit > 50; }));
        if (other) {
            best.rate = tenths("rate", 0.6, 0.85);
            other.rate = tenths("less", 1, 1.25);
        }
    }
    if (!other && roll < 0.9) {
        // Two that are nearly as good. Then it is the small things that count.
        other = one(others.filter(function (o) { return o.fit > 50; }));
        if (other) {
            other.rate = tenths("near", 0.9, 1.3);
            best.rate = tenths("rate", 0.9, 1.2);
        }
    }
    if (!other)
        return [best];
    return dice.apply(void 0, __spreadArray([s, "side"], tag, false)) < 0.5 ? [best, other] : [other, best];
}
// What friends bring in for the shelter, before a family adds more or less. The same sum the move itself pays.
function gifts(s, cases) {
    var sum = 0, extra = 0;
    for (var _i = 0, cases_2 = cases; _i < cases_2.length; _i++) {
        var c = cases_2[_i];
        var needs = c.needs.map(function (v, i) {
            return Math.max(v, i ? 70 : 84);
        }), home = c.caseNo % 2 && kindOf(c.caseNo, 1) !== "memory" ? 1 : 0, money = payout(quality(needs), fit(family(home).ratings)) * (c.count || 1);
        sum += money;
        extra += Math.round(money * ((c.well || welfare(c.life)) / 100) * (0.2 + level(s.xp) / 30));
    }
    return sum + (themed(s, 4) ? Math.round(extra * 1.25) : extra);
}
// Their own offer, and what the shelter's good name adds to it.
function rateOf(s, o) {
    return o.rate * goodName(s);
}
// Runs on every request, so the sums on the screen are the sums that are paid.
function priceOffers(s) {
    if (s.family && s.family.offers) {
        var sum = gifts(s, housemates(s).filter(function (c) { return s.family.picks.indexOf(c.caseNo) >= 0; }));
        for (var _i = 0, _a = s.family.offers; _i < _a.length; _i++) {
            var o = _a[_i];
            o.coins = Math.round(sum * rateOf(s, o));
            o.hearts = heartsFor(o, s.family.offers, s.family.picks.length);
            o.thanks = laterFrom(o, sum);
        }
    }
    if (s.suitors && s.step < 14) {
        var base = payout(quality(s.needs), fit(family(0).ratings)) * (s.count || 1);
        for (var _b = 0, _c = s.suitors; _b < _c.length; _b++) {
            var o = _c[_b];
            o.coins = Math.round(base * rateOf(s, o));
            o.hearts = heartsFor(o, s.suitors);
            o.thanks = laterFrom(o, base);
        }
    }
}
// "Could you give a little more?" Asked once. Nobody walks away because of it.
function haggle(s, o) {
    var tag = [];
    for (var _i = 2; _i < arguments.length; _i++) {
        tag[_i - 2] = arguments[_i];
    }
    if (!o || o.asked)
        throw Error("ACTION");
    // Whoever has already stretched far has less left to give.
    if (dice.apply(void 0, __spreadArray([s, "haggle"], tag, false)) < (o.rate > 1.4 ? 0.45 : 0.72) + goodName(s) - 1) {
        o.rate =
            Math.round(o.rate * (1.08 + 0.17 * dice.apply(void 0, __spreadArray([s, "more"], tag, false))) * 100) / 100;
        o.asked = 1;
    }
    else
        o.asked = 2;
}
// After the move. A home that fits is remembered; one that does not may end with a gentle "it did not work out".
function moved(s, o, page, c, now) {
    page.fam = o.p;
    page.match = o.fit;
    if (c.caseNo === 0)
        return;
    if (o.fit >= 85) {
        s.rep++;
        count(s, "match");
    }
    if (o.fit > 58 || c.partner || c.again)
        return;
    if (dice(s, "back", c.caseNo) > 0.2 + (58 - o.fit) / 60)
        return;
    if (!s.trials)
        s.trials = [];
    var copy = JSON.parse(JSON.stringify(c));
    copy.again = 1;
    s.trials.push({
        c: copy,
        at: now + Math.round((20 + 20 * dice(s, "days", c.caseNo)) * HOUR),
    });
}
function comeBack(s, now) {
    if (!s.trials)
        return;
    for (var _i = 0, _a = s.trials.slice(); _i < _a.length; _i++) {
        var t = _a[_i];
        if (t.at > now)
            continue;
        s.trials.splice(s.trials.indexOf(t), 1);
        var c = t.c;
        c.partner = !fits(s, c.caseNo);
        c.step = 9;
        c.until = now;
        c.asked = c.offered = false;
        // New families have to come by. Without this the four visits from last time counted, and nobody ever came.
        c.plan = false;
        c.round = 0;
        c.tended = c.evaluated = now;
        if (c.life) {
            c.life.at = now;
            c.life.food = c.life.water = 70;
        }
        for (var _b = 0, _c = s.album; _b < _c.length; _b++) {
            var page = _c[_b];
            if (page.index === c.caseNo)
                page.back = true;
        }
        delete c.asks;
        // Perhaps nobody else lives here just now.
        if (!s.residents)
            s.residents = [];
        s.residents.push(c);
        if (!s.backs)
            s.backs = [];
        s.backs.push(c.caseNo);
    }
}
function homeAction(s, a, now) {
    var p = a.split(":");
    if (p[0] === "haggle") {
        // haggle:<visit>:<which>, or haggle:0:<which> for the friend in hand
        var story = Number(p[1]) === 0 && s.step === 12, list = story ? s.suitors : s.family ? s.family.offers : null;
        if (!list || (!story && Number(p[1]) !== s.family.no))
            throw Error("ACTION");
        haggle(s, list[Number(p[2])], story ? "case" + s.caseNo : p[1], p[2]);
        priceOffers(s);
        return true;
    }
    if (p[0] === "backhome") {
        // Welcome home again.
        var n = Number(p[1]);
        if (!s.backs || s.backs.indexOf(n) < 0)
            throw Error("ACTION");
        s.backs.splice(s.backs.indexOf(n), 1);
        for (var _i = 0, _a = s.residents; _i < _a.length; _i++) {
            var c = _a[_i];
            if (c.caseNo === n)
                c.needs[3] = Math.min(100, c.needs[3] + 6);
        }
        award(s, 6);
        return true;
    }
    return false;
}
// Two different, well-matched visitors for the introduction, also used when
// the ordinary draw for a story produced only one candidate.
function storyHomes(s) {
    var all = [];
    for (var i = 0; i < 48; i++) {
        var p = person(s, "story", s.caseNo, i);
        var match = suit(s, p);
        if (match.why.length)
            all.push({ p: p, fit: match.fit, why: match.why, rate: 1 });
    }
    all.sort(function (a, b) { return b.fit - a.fit; });
    var first = all[0];
    var other = all.filter(function (o) { return o.p.m !== first.p.m && o.p.n !== first.p.n; });
    var second = other.filter(function (o) { return o.fit <= first.fit - 9 && o.fit >= 72 && o.p.h !== first.p.h && o.p.d !== first.p.d; });
    return [first, second[0] || other[0] || all[1]];
}
var homesData = { "she": 60, "he": 60, "family": 50, "looks": { "she": [0, 2, 4, 6, 10, 12, 15, 17, 18, 20, 22, 24, 26, 30, 32, 34, 36, 40, 42], "he": [1, 3, 7, 9, 11, 13, 16, 19, 21, 23, 27, 29, 31, 33, 37, 39, 43], "oldshe": [8, 28, 38], "oldhe": [14, 25, 35, 41] }, "work": [{ "home": 62, "old": 0 }, { "home": 88, "old": 0 }, { "home": 45, "old": 0 }, { "home": 40, "old": 0 }, { "home": 12, "old": 0 }, { "home": 92, "old": 1 }, { "home": 84, "old": 0 }, { "home": 35, "old": 0 }, { "home": 74, "old": 0 }, { "home": 10, "old": 0 }, { "home": 94, "old": 0 }, { "home": 90, "old": 0 }, { "home": 18, "old": 0 }, { "home": 70, "old": 0 }, { "home": 52, "old": 0 }, { "home": 58, "old": 0 }, { "home": 95, "old": 1 }, { "home": 38, "old": 0 }, { "home": 42, "old": 0 }, { "home": 90, "old": 0 }, { "home": 48, "old": 0 }, { "home": 72, "old": 0 }, { "home": 14, "old": 0 }, { "home": 50, "old": 0 }, { "home": 86, "old": 0 }, { "home": 46, "old": 0 }, { "home": 16, "old": 0 }, { "home": 76, "old": 0 }, { "home": 93, "old": 1 }, { "home": 80, "old": 0 }], "home": [{ "yard": 0, "calm": 55 }, { "yard": 1, "calm": 65 }, { "yard": 1, "calm": 70 }, { "yard": 0, "calm": 18 }, { "yard": 1, "calm": 92 }, { "yard": 0, "calm": 60 }, { "yard": 1, "calm": 55 }, { "yard": 0, "calm": 60 }, { "yard": 0, "calm": 45 }, { "yard": 1, "calm": 72 }, { "yard": 1, "calm": 82 }, { "yard": 0, "calm": 12 }], "with": [{ "kids": 0, "pets": 0, "n": 1 }, { "kids": 0, "pets": 0, "n": 1 }, { "kids": 0, "pets": 1, "n": 1 }, { "kids": 0, "pets": 0, "n": 2 }, { "kids": 0, "pets": 1, "n": 2 }, { "kids": 1, "pets": 0, "n": 2 }, { "kids": 1, "pets": 0, "n": 3 }, { "kids": 0, "pets": 0, "n": 3 }, { "kids": 1, "pets": 1, "n": 3 }, { "kids": 1, "pets": 0, "n": 3 }], "day": [{ "pace": 95, "skill": 45, "likes": "dog" }, { "pace": 12, "skill": 50, "likes": "any" }, { "pace": 88, "skill": 62, "likes": "dog" }, { "pace": 22, "skill": 58, "likes": "cat" }, { "pace": 38, "skill": 66, "likes": "dog" }, { "pace": 50, "skill": 8, "likes": "any" }, { "pace": 55, "skill": 95, "likes": "any" }, { "pace": 68, "skill": 74, "likes": "cat" }, { "pace": 60, "skill": 78, "likes": "any" }, { "pace": 58, "skill": 10, "likes": "any" }, { "pace": 15, "skill": 64, "likes": "any" }, { "pace": 90, "skill": 86, "likes": "dog" }, { "pace": 30, "skill": 14, "likes": "cat" }, { "pace": 26, "skill": 96, "likes": "any" }, { "pace": 80, "skill": 55, "likes": "dog" }, { "pace": 66, "skill": 52, "likes": "cat" }], "habit": 30 };
var legalVersion = "2026-12-25", 
// The notice from before the leaderboards. Apps from then still work, but nobody who has only read this one is put on a list.
legalBefore = "2026-12-23-2";
function legalRead(ctx, nk) {
    var row = nk.storageRead([{ collection: "legal", key: "accepted", userId: ctx.userId }])[0];
    return row && row.value.terms === row.value.privacy ? row.value.terms : "";
}
function legalAccepted(ctx, nk) {
    if ((ctx.env || {}).MODE !== "sandbox")
        return true;
    if (!ctx.userId)
        return false;
    return [legalVersion, legalBefore].indexOf(legalRead(ctx, nk)) >= 0;
}
// Has read about the leaderboards and visits.
function legalNewest(ctx, nk) {
    return (ctx.env || {}).MODE !== "sandbox" || legalRead(ctx, nk) === legalVersion;
}
function acceptLegal(ctx, logger, nk, body) {
    var req = JSON.parse(body);
    if (!ctx.userId || req.protocol !== 1 || req.terms !== req.privacy || [legalVersion, legalBefore].indexOf(req.terms) < 0)
        return '{"code":"INVALID"}';
    var old = legalRead(ctx, nk);
    // An older app on another device never takes a newer yes away.
    if (old === legalVersion || old === req.terms)
        return '{"code":"OK"}';
    nk.storageWrite([{ collection: "legal", key: "accepted", userId: ctx.userId,
            value: { terms: req.terms, privacy: req.privacy, at: Math.floor(Date.now() / 1000) },
            permissionRead: 0, permissionWrite: 0 }]);
    return '{"code":"OK"}';
}
// How the animals live between the stories: hunger, thirst, coat, hair, nails, warmth, energy, vaccines,
// names, clothes and toys. Also small events, families who adopt, helpers and the main house.
// Everything follows the server clock and the stored dice, so looking never changes what happens next.
var HOUR = 3600;
// Points per hour. Nothing falls below the floor: an absent player finds hungry friends, never harmed ones.
var lose = { food: 7, water: 9, coat: 1.1, temp: 5 };
var gain = { hair: 0.9, nails: 0.75, energy: 18 };
var floorAt = 12;
var lifeKeys = ["food", "water", "coat", "temp", "hair", "nails", "energy"];
var slots = ["neck", "head", "body"];
// Easter Sunday (Gauss/Butcher), as a day number.
function easterDay(year) {
    var a = year % 19, b = Math.floor(year / 100), c = year % 100, d = Math.floor(b / 4), e = b % 4, g = Math.floor((8 * b + 13) / 25), h = (19 * a + b - d - g + 15) % 30, i = Math.floor(c / 4), k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7, m = Math.floor((a + 11 * h + 22 * l) / 451), n = h + l - 7 * m + 114;
    return Math.floor(Date.UTC(year, Math.floor(n / 31) - 1, (n % 31) + 1) / 86400000);
}
// w winter, s spring, u summer, a autumn, and the feast of the day if there is one.
function calendar(now) {
    var d = new Date(now * 1000), m = d.getUTCMonth(), date = d.getUTCDate(), left = easterDay(d.getUTCFullYear()) - Math.floor(now / 86400);
    var today = Math.floor(now / 86400), moon = lifeData.lunar.filter(function (x) { return today >= x - 3 && today <= x + 6; });
    var feast = "";
    if (m === 11)
        feast = date <= 27 ? "christmas" : "newyear";
    else if (m === 0 && date <= 3)
        feast = "newyear";
    else if (m === 1 && date >= 10 && date <= 15)
        feast = "valentine";
    else if (moon.length)
        feast = "lunar";
    else if (left >= -1 && left <= 13)
        feast = "easter";
    else if (m === 4 && date >= 10 && date <= 18)
        feast = "may";
    else if (m === 5 && date >= 18 && date <= 26)
        feast = "midsummer";
    else if (m === 9 && date <= 7)
        feast = "animals";
    else if (m === 9 && date >= 15)
        feast = "halloween";
    else if (m === 10 && date >= 18 && date <= 28)
        feast = "harvest";
    return { season: "wwsssuuuaaaw".charAt(m), feast: feast };
}
// The feast now with its last moment, and the next one with its first. Worked out once a day.
function feastPlan(s, now) {
    var day = Math.floor(now / 86400), feast = calendar(now).feast;
    if (s.fest && s.fest.day === day && s.fest.now === feast) {
        s.fest.gift = feast !== "" && s.greeted !== feast + s.fest.until;
        return;
    }
    var plan = { day: day, now: feast, until: 0, next: "", at: 0 };
    for (var i = 1; i < 200 && !plan.next; i++) {
        var other = calendar((day + i) * 86400).feast;
        if (feast && !plan.until && other !== feast)
            plan.until = (day + i) * 86400;
        if (other && other !== feast) {
            plan.next = other;
            plan.at = (day + i) * 86400;
        }
    }
    plan.gift = feast !== "" && s.greeted !== feast + plan.until;
    s.fest = plan;
}
// Things for a feast are only sold while it lasts. Whoever has one keeps it.
function onSale(it, now) {
    if (it.feast && it.feast !== calendar(now).feast)
        throw Error("SEASON");
}
// Newcomers bring their own appetite, coat and sometimes a name.
// Nobody here shares a name with a housemate, a newborn or a guest from the village.
function freshName(s, roll) {
    var taken = [];
    for (var _i = 0, _a = [s].concat(s.residents || []); _i < _a.length; _i++) {
        var c = _a[_i];
        if (c.life)
            taken.push(c.life.name);
    }
    for (var _b = 0, _c = s.nests || []; _b < _c.length; _b++) {
        var x = _c[_b];
        for (var _d = 0, _e = x.pups || []; _d < _e.length; _d++) {
            var p = _e[_d];
            taken.push(p.name);
        }
    }
    var free = lifeData.names.filter(function (n) { return taken.indexOf(n) < 0; }), all = free.length ? free : lifeData.names;
    return all[Math.floor(roll * all.length)];
}
function newLife(s, no, now) {
    var d = function (k) { return dice(s, "life", k, no); };
    return {
        at: now,
        food: 62,
        water: 62,
        // The first new guest comes straight from a muddy ditch: the guided start washes it.
        coat: no === 1 ? 28 : 72,
        temp: 100,
        hair: Math.round(25 + 45 * d("hair")),
        nails: Math.round(20 + 50 * d("nails")),
        energy: 40,
        eats: Math.round((0.8 + 0.6 * d("eats")) * 100) / 100,
        name: d("known") < 0.45 ? freshName(s, d("name")) : "",
        style: "natural",
        wear: {},
        shots: 0,
        vaxAt: now,
    };
}
function warmth(l) {
    var n = 0;
    for (var _i = 0, slots_1 = slots; _i < slots_1.length; _i++) {
        var k = slots_1[_i];
        if (l.wear[k] && lifeData.wear[l.wear[k]].warm)
            n += k === "body" ? 2 : 1;
    }
    return n;
}
// In a big flock they groom each other and lie close together: baths, brushing, nails and warmth for the whole yard
// never add up to more than for six. Food and water are as before.
var flock = 6;
var shared = ["coat", "hair", "nails", "temp"];
function drift(l, to, season, many) {
    if (many === void 0) { many = 1; }
    var h = (to - l.at) / HOUR;
    if (h <= 0)
        return;
    var cold = season === "w" ? Math.max(0, 1 - 0.4 * warmth(l)) : 1;
    for (var k in lose) {
        var rate = lose[k];
        if (k === "food")
            rate *= l.eats;
        if (k === "temp")
            rate = season === "w" || season === "u" ? rate * cold : -20;
        if (shared.indexOf(k) >= 0 && rate > 0)
            rate *= Math.min(1, flock / many);
        var next = l[k] - rate * h;
        l[k] = Math.min(100, Math.max(Math.min(l[k], floorAt), next));
    }
    for (var k in gain)
        l[k] = Math.min(100, l[k] +
            gain[k] * h * (shared.indexOf(k) >= 0 ? Math.min(1, flock / many) : 1));
    l.at = to;
}
function mealFits(meal, c) {
    return meal.who === "any" || meal.who === (feline(c.caseNo) ? "cat" : "dog");
}
// Food made for another age still fills, but not as well.
function mealFill(meal, c) {
    var age = c.age ? c.age.stage : 1;
    return meal.stage === -1 || meal.stage === age ? meal.fill : meal.fill * 0.6;
}
function housemates(s) {
    return (s.residents || []).filter(function (c) { return !c.partner && c.life; });
}
// Everyone walks to a common bowl when half empty. Meals happen in the order they fell due, one portion each.
function dine(s, now, season) {
    var all = housemates(s), bowls = Object.keys(s.bowls).map(function (k) { return s.bowls[k]; });
    for (var guard = 0; guard < 800; guard++) {
        var best = null;
        for (var _i = 0, all_3 = all; _i < all_3.length; _i++) {
            var c = all_3[_i];
            var l_1 = c.life;
            for (var _a = 0, bowls_1 = bowls; _a < bowls_1.length; _a++) {
                var b_1 = bowls_1[_a];
                if (b_1.n <= 0 || (b_1.k === "food" && !mealFits(lifeData.meals[b_1.g], c)))
                    continue;
                var rate = lose[b_1.k] * (b_1.k === "food" ? l_1.eats : 1), t = Math.max(l_1.at + Math.max(0, (l_1[b_1.k] - 50) / rate) * HOUR, b_1.at);
                if (t <= now && (!best || t < best.t))
                    best = { t: t, c: c, b: b_1 };
            }
        }
        if (!best)
            return;
        var l = best.c.life, b = best.b;
        drift(l, best.t, season, all.length);
        l[b.k] = Math.min(100, l[b.k] + (b.k === "water" ? 50 : mealFill(lifeData.meals[b.g], best.c)));
        b.n--;
    }
}
// What an animal asks for, most urgent first. The client draws the first one above it.
function asks(s, c, now, season) {
    var l = c.life, list = [], day = Math.floor(now / 86400);
    if (l.water < 38)
        list.push("thirsty");
    if (l.food < 38)
        list.push("hungry");
    else if (l.extra !== day && dice(s, "extra", c.caseNo, day) < 0.18)
        list.push("extra");
    if (l.shots < 3 && l.vaxAt <= now)
        list.push("vaccine");
    if (l.temp < 35)
        list.push(season === "w" ? "cold" : "hot");
    if (l.coat < 40)
        list.push("dirty");
    if (l.hair > 75)
        list.push("hair");
    if (l.nails > 75)
        list.push("nails");
    if (l.energy > 92)
        list.push("zoom");
    healthAsks(s, c, list, now);
    return list;
}
// How well an animal is looked after, from 0 to 100. Families look at this, never at money spent.
function welfare(l) {
    var tidy = function (v) { return (v <= 60 ? 100 : 100 - (v - 60) * 1.6); };
    return Math.round(0.22 * Math.min(100, l.food * 1.6) +
        0.2 * Math.min(100, l.water * 1.6) +
        0.2 * Math.min(100, l.coat * 1.4) +
        0.1 * tidy(l.hair) +
        0.1 * tidy(l.nails) +
        0.08 * Math.min(100, l.temp * 1.6) +
        (l.shots ? 10 : 0));
}
// A family says yes when the friend is well and nothing is waiting to be done.
function groomed(c) {
    return (c.well >= 70 &&
        (c.asks || []).every(function (k) { return k === "zoom" || k === "extra"; }));
}
function crew(s) {
    return (s.crew || [0]).length;
}
function tierLevel(id, tier) {
    return tier <= 3
        ? Math.min(50, id + [0, 0, 2, 5][tier])
        : Math.min(118, id + [22, 42, 68][tier - 4]);
}
var tierCost = [0, 1, 1.6, 2.5, 7, 16, 34];
var tierTime = [0, 1, 1.25, 1.75, 4, 8, 14];
var tierHouse = [0, 1, 1, 1, 7, 9, 11];
function houseFor(id, tier) {
    var h = 1;
    while (id > lifeData.hqfor[h - 1])
        h++;
    return Math.max(h, tierHouse[tier]);
}
function buildCost(id, tier) {
    return Math.round((levels[id - 1].cost * tierCost[tier]) / 10) * 10;
}
function buildTime(id, tier) {
    return Math.min(tier <= 3 ? 86400 : 1209600, Math.round(levels[id - 1].time * tierTime[tier]));
}
// Any coin price can be paid with a few diamonds instead.
function inGems(coins) {
    return Math.max(1, Math.ceil(Math.pow(coins, 0.62) / 4));
}
function eventFor(s, no, now) {
    var cal = calendar(now), lvl = level(s.xp), pool = lifeData.events.filter(function (e) {
        return e.level <= lvl &&
            ((!has(lifeData.feasts, e.when) && e.when.indexOf(cal.season) >= 0) ||
                e.when === cal.feast) &&
            // Never the same twice in a row.
            (s.lastEvents || []).indexOf(e.id) < 0 &&
            (!/^(muddy|groomed|do:groom|do:care)/.test(e.how) ||
                housemates(s).length > 0) &&
            (e.how !== "litter" || sweethearts(s, now) !== null) &&
            (e.how !== "stray" || s.nests.length < nestRoom(s)) &&
            // Nobody is brought to a shelter without a place for them.
            (e.how !== "stray" || (cribs(s, true) > 0 && cribs(s, false) > 0)) &&
            (e.how !== "intake" || fits(s, upcoming(s)) || !partnerFull(s));
    });
    if (!pool.length)
        return null;
    return pool[Math.floor(dice(s, "event", no) * pool.length)];
}
function eventOf(id) {
    return lifeData.events.filter(function (e) { return e.id === id; })[0];
}
// Company, sleep or play for everyone, after a choice that was about the animals.
var moods = { trust: 3, rest: 4, play: 5 };
function closeEvent(s, now, won, pick) {
    var e = pick || eventOf(s.event.id);
    if (won) {
        if (e.coins)
            credit(s, "event:" + s.event.no, Math.round(e.coins * (1 + level(s.xp) / 20)), now);
        award(s, e.xp);
        if (e.bonus === "gem")
            s.gems++;
        else if (e.bonus)
            stock(s, e.bonus, 2, true);
        if (e.mood)
            for (var _i = 0, _a = housemates(s); _i < _a.length; _i++) {
                var c = _a[_i];
                c.needs[moods[e.mood]] = Math.min(100, c.needs[moods[e.mood]] + 8);
            }
        count(s, "event");
    }
    s.lastEvents = [s.event.id].concat(s.lastEvents || []).slice(0, 12);
    s.eventAt = now + Math.round((3 + 4 * dice(s, "gap", s.event.no)) * HOUR);
    delete s.event;
}
// Families look for a friend for life. Mostly one, now and then two, very rarely three.
function familyVisit(s, now) {
    var ready = housemates(s).filter(function (c) {
        // Settled in is enough. A family may fall for somebody before the player has played with them.
        return (c.step === 9 ? c.until <= now : c.step >= 10 && c.step <= 13) &&
            c.caseNo % 10 !== 3 &&
            c.vet &&
            c.owner &&
            !c.kept && !c.mine;
    });
    if (!ready.length) {
        s.familyAt = now + HOUR;
        return;
    }
    var no = (s.familyNo = (s.familyNo || 0) + 1), r = dice(s, "family", no), many = Math.min(ready.length, r < 0.84 ? 1 : r < 0.97 ? 2 : 3), picks = [];
    for (var i = 0; i < many; i++)
        picks.push(ready.splice(Math.floor(dice(s, "pick", no, i) * ready.length), 1)[0]
            .caseNo);
    s.family = {
        no: no,
        who: Math.floor(dice(s, "face2", no) * 60),
        picks: picks,
        until: now + 8 * HOUR,
        offers: offersFor(s, housemates(s).filter(function (c) { return picks.indexOf(c.caseNo) >= 0; }), "visit", no),
    };
}
function life(s, now) {
    var cal = calendar(now), lvl = level(s.xp);
    s.season = cal.season;
    s.feast = cal.feast;
    feastPlan(s, now);
    if (!s.bowls)
        s.bowls = {
            w_dish0: { k: "food", g: "dryfood", n: 6, at: now },
            w_tank0: { k: "water", g: "", n: 10, at: now },
        };
    settleStations(s);
    if (!s.toys)
        s.toys = { tennis: 1, feather: 1 };
    if (!s.closet)
        s.closet = {};
    if (!s.crew)
        s.crew = [0];
    if (!s.house) {
        // Shelters from before the main house keep everything they have built.
        var h = 1;
        for (var id in s.built)
            h = Math.max(h, houseFor(Number(id), 1));
        s.house = h;
    }
    for (var _i = 0, _a = [s].concat(s.residents || []); _i < _a.length; _i++) {
        var c = _a[_i];
        if (!c.life && c.caseNo > 0 && c.step < 14) {
            c.life = newLife(s, c.caseNo, now);
            // Intake, the yard and the care room share one coat even before the first bath.
            if (c.step <= 5)
                c.life.coat = 12;
        }
    }
    helpersWork(s, now, cal.season);
    dine(s, now, cal.season);
    health(s, now);
    var many = housemates(s).length;
    for (var _b = 0, _c = [s].concat(s.residents || []); _b < _c.length; _b++) {
        var c = _c[_b];
        if (c.life) {
            drift(c.life, now, cal.season, many);
            c.asks = c.partner || c === s ? [] : asks(s, c, now, cal.season);
            c.well = welfare(c.life);
            if (c.life.health)
                c.life.stamps = stamps(s, c, now);
        }
    }
    if (s.caseNo < 1)
        return;
    if (s.event && s.event.until <= now)
        closeEvent(s, s.event.until, false);
    if (!s.eventAt)
        s.eventAt = now + HOUR / 2;
    if (!s.event && s.eventAt <= now) {
        var no = (s.eventNo = (s.eventNo || 0) + 1), e = eventFor(s, no, now);
        if (!e)
            s.eventAt = now + HOUR;
        else {
            var how = e.how.split(":");
            s.event = {
                id: e.id,
                no: no,
                left: how[0] === "tap"
                    ? Number(how[1])
                    : how[0] === "do"
                        ? Number(how[how.length - 1])
                        : 1,
                until: now + 8 * HOUR,
            };
            if (how[0] === "do")
                s.event.from = goalStat(s, how.slice(1, -1).join(":"));
            if (e.how === "muddy") {
                var wet = housemates(s).slice(0, 3);
                for (var _d = 0, wet_1 = wet; _d < wet_1.length; _d++) {
                    var c = wet_1[_d];
                    c.life.coat = Math.min(c.life.coat, 20);
                }
                s.event.pets = wet.map(function (c) { return c.caseNo; });
            }
            if (e.how === "hot")
                for (var _e = 0, _f = housemates(s); _e < _f.length; _e++) {
                    var c = _f[_e];
                    c.life.temp = Math.min(c.life.temp, 25);
                }
        }
    }
    if (s.family) {
        var here_2 = housemates(s).filter(function (c) { return !c.kept && !c.mine; }).map(function (c) { return c.caseNo; });
        if (s.family.until <= now || !s.family.picks.length || s.family.picks.some(function (n) { return here_2.indexOf(n) < 0; })) {
            delete s.family;
            s.familyAt = now + HOUR;
        }
    }
    if (!s.familyAt)
        s.familyAt = now + HOUR / 3;
    if (!s.family && s.familyAt <= now && lvl >= 2)
        familyVisit(s, now);
}
// Some events end by themselves when the animals are fine again.
function eventCheck(s, now) {
    if (!s.event)
        return;
    var e = eventOf(s.event.id), all = housemates(s);
    if ((e.how === "muddy" &&
        all.every(function (c) { return s.event.pets.indexOf(c.caseNo) < 0 || c.life.coat >= 60; })) ||
        (e.how === "hot" && all.every(function (c) { return c.life.temp >= 60; })) ||
        (e.how === "groomed" &&
            all.some(function (c) { return c.life.coat >= 80 && c.life.hair <= 45; })))
        closeEvent(s, now, true);
}
function resident(s, no) {
    for (var _i = 0, _a = s.residents || []; _i < _a.length; _i++) {
        var c = _a[_i];
        if (c.caseNo === Number(no) && c.life)
            return c;
    }
    throw Error("ACTION");
}
function spare(o, k) {
    if (!has(o, k))
        throw Error("ITEM");
    return o[k];
}
function shop(s, it, key, confirmed, now) {
    if (level(s.xp) < it.level)
        throw Error("LOCKED");
    onSale(it, now);
    var cost = it.gems || it.price;
    if (Number(confirmed) !== cost)
        throw Error("PRICE");
    if (it.gems)
        pay(s, cost, cost);
    else
        credit(s, key + ":" + s.revision, -cost, now);
}
// Moves one animal's case into the hand, so the ordinary story rules decide, and puts the old one back.
function adopt(s, no, now, o) {
    var kept = {}, before = s.coins;
    for (var _i = 0, caseFields_3 = caseFields; _i < caseFields_3.length; _i++) {
        var k = caseFields_3[_i];
        kept[k] = s[k];
    }
    resume(s, no);
    s.plan = s.offered = true;
    s.home = no % 2;
    // Nobody becomes a memory page because a family came by.
    if (kindOf(no, s.home) === "memory")
        s.home = 0;
    s.needs = s.needs.map(function (v, i) { return Math.max(v, i ? 70 : 84); });
    var well = s.life.well || s.well || welfare(s.life);
    delete s.suitors;
    var c = {};
    for (var _a = 0, caseFields_4 = caseFields; _a < caseFields_4.length; _a++) {
        var k = caseFields_4[_a];
        if (s[k] !== undefined)
            c[k] = s[k];
    }
    settle(s, now);
    var page = s.album[s.album.length - 1];
    page.name = s.life.name;
    if (o)
        moved(s, o, page, c, now);
    for (var _b = 0, caseFields_5 = caseFields; _b < caseFields_5.length; _b++) {
        var k = caseFields_5[_b];
        if (kept[k] === undefined)
            delete s[k];
        else
            s[k] = kept[k];
    }
    return Math.round((s.coins - before) * (well / 100) * (0.2 + level(s.xp) / 30));
}
// Filling a bowl counts when it was needed, or once in a while. Swapping the food back and forth earns nothing.
function filled(s, b, low, now) {
    if (now - (b.paid || 0) < (low ? 600 : 2 * HOUR))
        return;
    b.paid = now;
    count(s, "fill");
    award(s, 2);
}
function lifeAction(s, a, now) {
    if (a.indexOf(":") < 0 && a !== "waterall" && a !== "greet")
        return false;
    if (healthAction(s, a, now))
        return true;
    var p = a.split(":"), lvl = level(s.xp), small = function (c, stat, xp) {
        c.tended = now;
        // Hands on the coat wake the deepest sleeper, gently.
        if (c.nap)
            c.woke = napSlot(now);
        c.needs[3] = Math.min(100, c.needs[3] + 2);
        var lucky = stat === "play"
            ? themed(s, 2)
            : ["bath", "comb", "clip", "nails"].indexOf(stat) >= 0 &&
                themed(s, 1);
        award(s, xp * (lucky ? 2 : 1));
        count(s, "care");
        count(s, "groom:" + stat);
    };
    switch (p[0]) {
        case "grocer": {
            var g = spare(goodsData.goods, p[1]), n = Number(p[2]);
            if (g.kind !== "bought" || !(n >= 1 && n <= 50) || n % 1)
                throw Error("ACTION");
            if (g.level > lvl)
                throw Error("LOCKED");
            onSale(g, now);
            if (Number(p[3]) !== g.cost * n)
                throw Error("PRICE");
            stock(s, p[1], n);
            credit(s, "grocer:" + p[1] + ":" + s.revision, -g.cost * n, now);
            return true;
        }
        case "fill": {
            var b = spare(s.bowls, p[1]), low = b.n <= lifeData.bowls[b.k].cap / 2;
            if (b.k === "water") {
                if (b.n >= lifeData.bowls.water.cap)
                    throw Error("FULLUP");
                b.n = lifeData.bowls.water.cap;
            }
            else {
                var meal = spare(lifeData.meals, p[2]);
                if (meal.kind !== "food")
                    throw Error("TASTE");
                if (b.g !== p[2] && b.n)
                    stock(s, b.g, b.n, true);
                if (b.g !== p[2])
                    b.n = 0;
                var n = Math.min(lifeData.bowls.food.cap - b.n, s.farm.store[p[2]] || 0);
                if (lifeData.bowls.food.cap === b.n)
                    throw Error("FULLUP");
                stock(s, p[2], -Math.max(1, n));
                b.g = p[2];
                b.n += n;
            }
            b.at = now;
            filled(s, b, low, now);
            return true;
        }
        case "waterall": {
            var some = 0;
            for (var k in s.bowls) {
                var b = s.bowls[k], low = b.n <= lifeData.bowls.water.cap / 2;
                if (b.k !== "water" || b.n >= lifeData.bowls.water.cap)
                    continue;
                b.n = lifeData.bowls.water.cap;
                b.at = now;
                filled(s, b, low, now);
                some++;
            }
            if (!some)
                throw Error("FULLUP");
            return true;
        }
        case "newbowl": {
            var rule = has(lifeData.bowls, p[1]) ? lifeData.bowls[p[1]] : null;
            if (!rule)
                throw Error("ITEM");
            var all = Object.keys(s.bowls).filter(function (k) { return s.bowls[k].k === p[1]; }), cost = rule.price * all.length * all.length;
            if (all.length >= Math.min(rule.most, 1 + s.house))
                throw Error("LOCKED");
            if (Number(p[2]) !== cost)
                throw Error("PRICE");
            var id = (p[1] === "food" ? "w_dish" : "w_tank") + all.length;
            credit(s, "bowl:" + id, -cost, now);
            place(s, id, p.slice(3));
            s.bowls[id] = { k: p[1], g: "", n: 0, at: now };
            return true;
        }
        case "feed": {
            var c = resident(s, p[1]), l = c.life, meal = spare(lifeData.meals, p[2]), day = Math.floor(now / 86400);
            if (!mealFits(meal, c))
                throw Error("TASTE");
            if (meal.kind === "wash")
                throw Error("ACTION");
            var stat = meal.kind === "drink" ? "water" : "food", extra = c.asks && c.asks.indexOf("extra") >= 0;
            if (meal.kind === "treat") {
                if (!l.treats || l.treats[0] !== day)
                    l.treats = [day, 0];
                // Three treats a day, as a vet would say.
                if (l.treats[1] >= 3)
                    throw Error("TREATS");
                l.treats[1]++;
                c.needs[3] = Math.min(100, c.needs[3] + 4);
            }
            else if (l[stat] >= 85 && !(extra && stat === "food"))
                throw Error("FULLUP");
            stock(s, p[2], -1);
            if (["icedog", "icecat", "icecube", "berryice", "fishice"].indexOf(p[2]) >=
                0)
                l.temp = 100;
            l[stat] = Math.min(100, l[stat] + mealFill(meal, c));
            if (stat === "food")
                l.extra = day;
            c.needs[1] = Math.max(c.needs[1], 75);
            small(c, "feed", 2 + Math.round(worth(goodsData.goods[p[2]].value) * 0.1));
            eventCheck(s, now);
            return true;
        }
        case "feedall": {
            var meal = spare(lifeData.meals, p[1]);
            if (meal.kind !== "food" && meal.kind !== "drink")
                throw Error("TASTE");
            var stat = meal.kind === "drink" ? "water" : "food";
            var some = 0;
            for (var _i = 0, _a = housemates(s); _i < _a.length; _i++) {
                var c = _a[_i];
                if (!mealFits(meal, c) || c.life[stat] >= 80 || !s.farm.store[p[1]])
                    continue;
                stock(s, p[1], -1);
                c.life[stat] = Math.min(100, c.life[stat] + mealFill(meal, c));
                c.needs[1] = Math.max(c.needs[1], 75);
                c.tended = now;
                some++;
            }
            if (!some)
                throw Error(s.farm.store[p[1]] ? "FULLUP" : "GOODS");
            count(s, "care", some);
            count(s, "groom:feed", some);
            award(s, some);
            return true;
        }
        case "bath": {
            var c = resident(s, p[1]), l = c.life;
            // Plain water takes the dirt off, and a coat that is only rinsed is not washed again before it needs it. Shampoo
            // makes it shine and smells good.
            if (l.coat >= (p[2] ? 85 : 70) && l.temp >= 60)
                throw Error("CLEAN");
            var shine = 78;
            if (p[2]) {
                var soap = spare(lifeData.meals, p[2]);
                if (soap.kind !== "wash")
                    throw Error("ACTION");
                stock(s, p[2], -1);
                shine = 100;
            }
            l.coat = Math.max(l.coat, shine);
            l.washed = now;
            if (s.season === "u")
                l.temp = 100;
            c.needs[2] = Math.max(c.needs[2], shine);
            small(c, "bath", p[2] ? 7 : 4);
            eventCheck(s, now);
            return true;
        }
        case "comb": {
            var c = resident(s, p[1]);
            if (c.life.combed && now - c.life.combed < 4 * HOUR)
                throw Error("CLEAN");
            c.life.combed = now;
            c.life.coat = Math.min(100, c.life.coat + 12);
            small(c, "comb", 3);
            eventCheck(s, now);
            return true;
        }
        case "clip": {
            var c = resident(s, p[1]), cut = spare(lifeData.styles, p[2]);
            if (cut.level > lvl)
                throw Error("LOCKED");
            if (c.life.hair < 30 && c.life.style === p[2])
                throw Error("CLEAN");
            if (cut.price)
                credit(s, "style:" + p[2] + ":" + s.revision, -cut.price, now);
            var hair = c.life.hair;
            c.life.hair = 0;
            c.life.style = p[2];
            // A new look on short hair is only for fun.
            if (hair >= 30)
                small(c, "clip", hair >= 50 ? 7 : 1);
            eventCheck(s, now);
            return true;
        }
        case "nails": {
            var c = resident(s, p[1]);
            if (c.life.nails < 30)
                throw Error("CLEAN");
            var due = c.life.nails >= 50;
            c.life.nails = 0;
            small(c, "nails", due ? 6 : 2);
            return true;
        }
        case "warm": {
            var c = resident(s, p[1]);
            if (c.life.temp >= 60)
                throw Error("CLEAN");
            c.life.temp = 100;
            small(c, "warm", 3);
            eventCheck(s, now);
            return true;
        }
        case "vax": {
            // Three visits, three days and then a month apart. Free for a new shelter, later one dose from the cupboard each time.
            var c = resident(s, p[1]), l = c.life;
            if (l.shots >= 3 || l.vaxAt > now)
                throw Error("WAIT");
            if (clinicOf(s, now).first)
                useUp(s, "dose", now);
            l.shots++;
            l.vaxAt = now + [0, 3, 30, 0][l.shots] * 86400;
            c.needs[0] = Math.min(100, c.needs[0] + 5);
            small(c, "vax", 10);
            return true;
        }
        case "romp": {
            var c = resident(s, p[1]), toy = spare(lifeData.toys, p[2]);
            if (!s.toys[p[2]])
                throw Error("GOODS");
            if (toy.who !== "any" && toy.who !== (feline(c.caseNo) ? "cat" : "dog"))
                throw Error("TASTE");
            if (c.life.energy < 25)
                throw Error("TIRED");
            var zoom = c.life.energy > 92;
            c.life.favoriteToy = p[2];
            c.life.energy = Math.max(0, c.life.energy - 60);
            c.life.coat = Math.max(floorAt, c.life.coat - 4);
            if (toy.how === "splash")
                c.life.temp = 100;
            c.needs[5] = Math.min(100, c.needs[5] + 14);
            small(c, "play", zoom ? 6 : 3);
            eventCheck(s, now);
            return true;
        }
        case "frolic": {
            // Three things in the playroom: free play, a little less tiring and a little less worth than a game with a toy.
            var c = resident(s, p[1]);
            if (c.life.energy < 25)
                throw Error("TIRED");
            var zoom = c.life.energy > 92;
            c.life.energy = Math.max(0, c.life.energy - 45);
            c.life.coat = Math.max(floorAt, c.life.coat - 3);
            c.needs[5] = Math.min(100, c.needs[5] + 10);
            small(c, "play", zoom ? 5 : 2);
            eventCheck(s, now);
            return true;
        }
        case "wear": {
            var c = resident(s, p[1]);
            if (slots.indexOf(p[2]) < 0)
                throw Error("ITEM");
            if (p[3]) {
                var w = spare(lifeData.wear, p[3]);
                if (w.slot !== p[2])
                    throw Error("ITEM");
                var used = 0;
                for (var _b = 0, _c = s.residents; _b < _c.length; _b++) {
                    var r = _c[_b];
                    if (r !== c && r.life && r.life.wear[p[2]] === p[3])
                        used++;
                }
                if (s.step < 14 && s.life && s.life.wear[p[2]] === p[3])
                    used++;
                if (used >= (s.closet[p[3]] || 0))
                    throw Error("STOCK");
                var day = Math.floor(now / 86400);
                // Neck, head and body count once a day each. Trying on everything in the cupboard is allowed, but only for fun.
                if (!c.life.dressed || c.life.dressed[0] !== day)
                    c.life.dressed = [day];
                if (c.life.wear[p[2]] !== p[3] && c.life.dressed.indexOf(p[2]) < 0) {
                    c.life.dressed.push(p[2]);
                    count(s, "dress");
                }
                c.life.wear[p[2]] = p[3];
                if (w.warm && s.season === "w")
                    c.life.temp = 100;
            }
            else
                delete c.life.wear[p[2]];
            eventCheck(s, now);
            return true;
        }
        case "name": {
            var c = resident(s, p[1]), text = p.slice(2).join(":").replace(/\s+/g, " ").trim();
            // Letters of any language, spaces, hyphen and apostrophe. Seen only by the player.
            if (!text ||
                text.length > 14 ||
                /[0-9!-&(-,.\/:-@\[-`{-\u00bf\u2000-\u2fff]/.test(text))
                throw Error("NAME");
            // One animal is one name day, however often it changes.
            if (c.life.name !== text && !c.life.named) {
                c.life.named = 1;
                count(s, "named");
            }
            c.life.name = text;
            return true;
        }
        case "buytoy": {
            if (s.toys[p[1]])
                throw Error("OWNED");
            shop(s, spare(lifeData.toys, p[1]), "toy:" + p[1], p[2], now);
            s.toys[p[1]] = 1;
            count(s, "toys");
            return true;
        }
        case "buywear": {
            if ((s.closet[p[1]] || 0) >= 12)
                throw Error("LIMIT");
            shop(s, spare(lifeData.wear, p[1]), "wear:" + p[1], p[2], now);
            s.closet[p[1]] = (s.closet[p[1]] || 0) + 1;
            return true;
        }
        // Where the player is from, if they want to say. The first flag comes with its pole for free.
        case "nation": {
            if (p[1] === "") {
                s.nation = "";
                return true;
            }
            var f = spare(groundData.catalog, p[1]);
            if (f.group !== "flag")
                throw Error("ITEM");
            if (!s.flagged)
                s.items[p[1]] = (s.items[p[1]] || 0) + 1;
            s.flagged = true;
            s.nation = p[1];
            return true;
        }
        // One small present for each feast, however often the shelter is opened.
        case "greet": {
            if (!s.fest.gift)
                throw Error("OWNED");
            s.greeted = s.fest.now + s.fest.until;
            s.fest.gift = false;
            s.gems += 5;
            return true;
        }
        case "hire": {
            var w = lifeData.workers[Number(p[1])];
            if (!w || s.crew.indexOf(Number(p[1])) >= 0)
                throw Error("OWNED");
            shop(s, w, "hire:" + p[1], p[2], now);
            s.crew.push(Number(p[1]));
            return true;
        }
        case "shift": {
            startShift(s, Number(p[1]), p[2], now);
            return true;
        }
        case "house": {
            var h = lifeData.house[s.house];
            if (!h || s.jobs.some(function (j) { return j.id === 0; }))
                throw Error("LOCKED");
            if (lvl < h.level)
                throw Error("LOCKED");
            if (handsBusy(s) >= crew(s))
                throw Error("CREW");
            if (Number(p[1]) !== h.cost)
                throw Error("PRICE");
            credit(s, "house:" + (s.house + 1), -h.cost, now);
            s.jobs.push({
                id: 0,
                tier: s.house + 1,
                // Paid with diamonds, like any other building: nothing comes back in coins.
                cost: s.swap === undefined ? h.cost : 0,
                start: now,
                end: now + h.time,
                version: 2,
            });
            return true;
        }
        case "event": {
            if (!s.event || Number(p[1]) !== s.event.no)
                throw Error("ACTION");
            var e = eventOf(s.event.id), how = e.how.split(":");
            if (how[0] === "pick") {
                var pick = e.picks[Number(p[2])];
                if (!pick)
                    throw Error("ACTION");
                closeEvent(s, now, true, pick);
                return true;
            }
            if (how[0] === "litter") {
                var two = sweethearts(s, now);
                if (!two)
                    throw Error("CARE");
                startLitter(s, two[0], two[1], now + DAY, now);
            }
            else if (how[0] === "stray") {
                if (s.nests.length >= nestRoom(s))
                    throw Error("NESTS");
                var cat_1 = dice(s, "straycat", s.event.no) < 0.5, of = function (k) {
                    var list = cat_1 ? lifeData.roster.cats : lifeData.roster.dogs;
                    return list[Math.floor(dice(s, k, s.event.no) * list.length)];
                }, mom = of("straymom");
                newNest(s, cat_1, { id: "stray", b: mom, name: "" }, {
                    id: "unknown",
                    b: dice(s, "straydad", s.event.no) < 0.4 ? mom : of("straypa"),
                    name: "",
                }, now + 6 * HOUR);
            }
            else if (how[0] === "good")
                stock(s, how[1], -Number(how[2]));
            else if (how[0] === "tap") {
                if (--s.event.left > 0)
                    return true;
            }
            else
                throw Error("WAIT");
            closeEvent(s, now, true);
            return true;
        }
        case "adopt":
        case "later": {
            var f = s.family;
            if (!f || Number(p[1]) !== f.no)
                throw Error("ACTION");
            if (p[0] === "adopt") {
                for (var _d = 0, _e = f.picks; _d < _e.length; _d++) {
                    var n = _e[_d];
                    if (resident(s, n).kept || resident(s, n).mine || !groomed(resident(s, n)))
                        throw Error("CARE");
                }
                // adopt:<visit>[:<which family>]
                var o = f.offers ? f.offers[Number(p[2] || 0)] : null, start = s.coins, rate = o ? rateOf(s, o) : 1, friends = f.picks.map(function (n) { return JSON.parse(JSON.stringify(resident(s, String(n)))); }), base = gifts(s, friends);
                if (f.offers && !o)
                    throw Error("ACTION");
                var extra = 0;
                for (var _f = 0, _g = f.picks; _f < _g.length; _f++) {
                    var n = _g[_f];
                    extra += adopt(s, n, now, o);
                }
                if (themed(s, 4))
                    extra = Math.round(extra * 1.25);
                // Their own offer, to the coin, as it stood on the screen.
                if (o)
                    extra =
                        Math.round((s.coins - start + extra) * rate) - (s.coins - start);
                if (extra)
                    credit(s, "family:" + f.no, extra, now);
                if (o)
                    homeHeart(s, o, f.offers, friends, base, now);
                count(s, "adopted", f.picks.length);
                transfer(s);
                luck(s, "family");
            }
            // Saying no when nobody was right takes some heart too.
            else if (f.offers && f.offers.every(function (o) { return o.fit < 58; }))
                hearts(s, 2, "wait", now, f.picks[0]);
            delete s.family;
            s.familyAt = now + Math.round((1.5 + 2.5 * dice(s, "next", f.no)) * HOUR);
            return true;
        }
        case "unwrap": {
            var mail = graph(s).mail, m = mail[Number(p[1])];
            if (!m || m.kind !== "gift")
                throw Error("MAIL");
            stock(s, m.g, m.n, true);
            mail.splice(Number(p[1]), 1);
            return true;
        }
        case "keep": {
            // A favourite can be kept back from visiting families.
            var c = resident(s, p[1]);
            if (c.mine)
                throw Error("ACTION");
            c.kept = !c.kept;
            if (c.kept)
                withdrawVisit(s, c.caseNo, now);
            return true;
        }
    }
    return false;
}
var lifeData = { "meals": { "dryfood": { "who": "any", "stage": -1, "kind": "food", "fill": 50 }, "puppyfood": { "who": "dog", "stage": 0, "kind": "food", "fill": 70 }, "kittenfood": { "who": "cat", "stage": 0, "kind": "food", "fill": 70 }, "wetdog": { "who": "dog", "stage": -1, "kind": "food", "fill": 75 }, "wetcat": { "who": "cat", "stage": -1, "kind": "food", "fill": 75 }, "kittenmilk": { "who": "cat", "stage": 0, "kind": "drink", "fill": 60 }, "puppymilk": { "who": "dog", "stage": 0, "kind": "drink", "fill": 60 }, "wetchick": { "who": "any", "stage": -1, "kind": "food", "fill": 78 }, "broth": { "who": "dog", "stage": -1, "kind": "drink", "fill": 55 }, "catsoup": { "who": "cat", "stage": -1, "kind": "drink", "fill": 55 }, "dental": { "who": "dog", "stage": -1, "kind": "treat", "fill": 12 }, "crunch": { "who": "cat", "stage": -1, "kind": "treat", "fill": 12 }, "seniordog": { "who": "dog", "stage": 3, "kind": "food", "fill": 80 }, "seniorcat": { "who": "cat", "stage": 3, "kind": "food", "fill": 80 }, "wetlamb": { "who": "dog", "stage": -1, "kind": "food", "fill": 82 }, "jelly": { "who": "cat", "stage": -1, "kind": "food", "fill": 82 }, "liver": { "who": "dog", "stage": -1, "kind": "treat", "fill": 14 }, "shrimp": { "who": "cat", "stage": -1, "kind": "treat", "fill": 14 }, "gentle": { "who": "any", "stage": -1, "kind": "food", "fill": 85 }, "icedog": { "who": "dog", "stage": -1, "kind": "treat", "fill": 16 }, "icecat": { "who": "cat", "stage": -1, "kind": "treat", "fill": 16 }, "rawmix": { "who": "dog", "stage": -1, "kind": "food", "fill": 92 }, "sushi": { "who": "cat", "stage": -1, "kind": "food", "fill": 92 }, "hairball": { "who": "cat", "stage": -1, "kind": "treat", "fill": 12 }, "joint": { "who": "any", "stage": 3, "kind": "treat", "fill": 18 }, "coconut": { "who": "any", "stage": -1, "kind": "drink", "fill": 70 }, "basicsoap": { "who": "any", "stage": -1, "kind": "wash", "fill": 0 }, "gingerbone": { "who": "dog", "stage": -1, "kind": "treat", "fill": 15 }, "salmonstar": { "who": "cat", "stage": -1, "kind": "treat", "fill": 15 }, "yuledinner": { "who": "any", "stage": -1, "kind": "food", "fill": 90 }, "yulemilk": { "who": "any", "stage": -1, "kind": "drink", "fill": 60 }, "sparkles": { "who": "any", "stage": -1, "kind": "drink", "fill": 60 }, "midnightbite": { "who": "any", "stage": -1, "kind": "treat", "fill": 16 }, "heartcookie": { "who": "dog", "stage": -1, "kind": "treat", "fill": 15 }, "rosemousse": { "who": "cat", "stage": -1, "kind": "treat", "fill": 16 }, "luckydump": { "who": "any", "stage": -1, "kind": "food", "fill": 85 }, "goldtea": { "who": "any", "stage": -1, "kind": "drink", "fill": 60 }, "easterlamb": { "who": "any", "stage": -1, "kind": "food", "fill": 88 }, "eggdrops": { "who": "any", "stage": -1, "kind": "treat", "fill": 15 }, "paradehot": { "who": "dog", "stage": -1, "kind": "treat", "fill": 16 }, "paradeice": { "who": "cat", "stage": -1, "kind": "treat", "fill": 16 }, "berrycream": { "who": "any", "stage": -1, "kind": "treat", "fill": 18 }, "grillmix": { "who": "any", "stage": -1, "kind": "food", "fill": 88 }, "petdaycake": { "who": "any", "stage": -1, "kind": "treat", "fill": 18 }, "petdaymix": { "who": "any", "stage": -1, "kind": "food", "fill": 88 }, "pumpkinbite": { "who": "any", "stage": -1, "kind": "treat", "fill": 15 }, "witchbrew": { "who": "any", "stage": -1, "kind": "drink", "fill": 60 }, "turkeyplate": { "who": "any", "stage": -1, "kind": "food", "fill": 90 }, "applecrisp": { "who": "dog", "stage": -1, "kind": "treat", "fill": 15 }, "mash": { "who": "dog", "stage": -1, "kind": "food", "fill": 45 }, "kibble": { "who": "dog", "stage": -1, "kind": "food", "fill": 62 }, "catfood": { "who": "cat", "stage": -1, "kind": "food", "fill": 68 }, "stew": { "who": "any", "stage": 3, "kind": "food", "fill": 85 }, "pumpkinpot": { "who": "any", "stage": -1, "kind": "food", "fill": 80 }, "greens": { "who": "dog", "stage": -1, "kind": "food", "fill": 85 }, "biscuit": { "who": "dog", "stage": -1, "kind": "treat", "fill": 12 }, "fishbite": { "who": "cat", "stage": -1, "kind": "treat", "fill": 12 }, "cookie": { "who": "dog", "stage": -1, "kind": "treat", "fill": 14 }, "muffin": { "who": "dog", "stage": -1, "kind": "treat", "fill": 15 }, "cake": { "who": "any", "stage": -1, "kind": "treat", "fill": 25 }, "seedbar": { "who": "dog", "stage": -1, "kind": "treat", "fill": 16 }, "smoothie": { "who": "any", "stage": -1, "kind": "drink", "fill": 60 }, "milk": { "who": "any", "stage": 0, "kind": "drink", "fill": 45 }, "soap": { "who": "any", "stage": -1, "kind": "wash", "fill": 0 }, "shampoo": { "who": "any", "stage": -1, "kind": "wash", "fill": 0 }, "pate": { "who": "cat", "stage": -1, "kind": "food", "fill": 88 }, "terrine": { "who": "dog", "stage": -1, "kind": "food", "fill": 88 }, "gravy": { "who": "any", "stage": -1, "kind": "food", "fill": 90 }, "salmonpot": { "who": "cat", "stage": -1, "kind": "food", "fill": 95 }, "feast": { "who": "any", "stage": -1, "kind": "food", "fill": 100 }, "icecube": { "who": "any", "stage": -1, "kind": "treat", "fill": 14 }, "berryice": { "who": "dog", "stage": -1, "kind": "treat", "fill": 18 }, "fishice": { "who": "cat", "stage": -1, "kind": "treat", "fill": 18 }, "puppybrew": { "who": "dog", "stage": -1, "kind": "drink", "fill": 75 }, "catnipbrew": { "who": "cat", "stage": -1, "kind": "drink", "fill": 75 }, "pizza": { "who": "dog", "stage": -1, "kind": "treat", "fill": 22 }, "sushiroll": { "who": "cat", "stage": -1, "kind": "treat", "fill": 22 }, "pancake": { "who": "any", "stage": -1, "kind": "treat", "fill": 20 }, "bento": { "who": "any", "stage": -1, "kind": "food", "fill": 100 }, "bubble": { "who": "any", "stage": -1, "kind": "wash", "fill": 0 } }, "toys": { "tennis": { "nb": "Tennisball", "en": "Tennis ball", "who": "dog", "level": 1, "price": 0, "gems": 0, "how": "chase", "feast": "" }, "feather": { "nb": "Fjærstang", "en": "Feather wand", "who": "cat", "level": 1, "price": 0, "gems": 0, "how": "bat", "feast": "" }, "squeak": { "nb": "Pipebein", "en": "Squeaky bone", "who": "dog", "level": 2, "price": 40, "gems": 0, "how": "chew", "feast": "" }, "bellball": { "nb": "Bjelleball", "en": "Bell ball", "who": "cat", "level": 2, "price": 40, "gems": 0, "how": "chase", "feast": "" }, "tugknot": { "nb": "Knutetau", "en": "Knotted rope", "who": "dog", "level": 3, "price": 60, "gems": 0, "how": "tug", "feast": "" }, "plushmouse": { "nb": "Plysjmus", "en": "Plush mouse", "who": "cat", "level": 3, "price": 60, "gems": 0, "how": "hunt", "feast": "" }, "frisbee": { "nb": "Frisbee", "en": "Frisbee", "who": "dog", "level": 5, "price": 110, "gems": 0, "how": "chase", "feast": "" }, "laser": { "nb": "Lyspekeren", "en": "Light dot", "who": "cat", "level": 5, "price": 120, "gems": 0, "how": "hunt", "feast": "" }, "duck": { "nb": "Badeand", "en": "Rubber duck", "who": "any", "level": 6, "price": 130, "gems": 0, "how": "splash", "feast": "" }, "springy": { "nb": "Fjærspiral", "en": "Bouncy spring", "who": "cat", "level": 7, "price": 150, "gems": 0, "how": "bat", "feast": "" }, "foxplush": { "nb": "Tøyrev", "en": "Plush fox", "who": "dog", "level": 8, "price": 190, "gems": 0, "how": "chew", "feast": "" }, "tunneltoy": { "nb": "Knitretunnel", "en": "Crinkle tunnel", "who": "cat", "level": 9, "price": 220, "gems": 0, "how": "hunt", "feast": "" }, "snufflemat": { "nb": "Snuseteppe", "en": "Snuffle mat", "who": "dog", "level": 10, "price": 260, "gems": 0, "how": "hunt", "feast": "" }, "fishflop": { "nb": "Sprellefisk", "en": "Flopping fish", "who": "cat", "level": 11, "price": 290, "gems": 0, "how": "bat", "feast": "" }, "ring": { "nb": "Gummiring", "en": "Rubber ring", "who": "dog", "level": 12, "price": 320, "gems": 0, "how": "tug", "feast": "" }, "yarnball": { "nb": "Garnnøste", "en": "Ball of yarn", "who": "cat", "level": 13, "price": 350, "gems": 0, "how": "roll", "feast": "" }, "treatball": { "nb": "Godbitball", "en": "Treat ball", "who": "any", "level": 15, "price": 420, "gems": 0, "how": "roll", "feast": "" }, "octopus": { "nb": "Tau-blekksprut", "en": "Rope octopus", "who": "dog", "level": 17, "price": 500, "gems": 0, "how": "tug", "feast": "" }, "butterflytoy": { "nb": "Flagrende sommerfugl", "en": "Fluttering butterfly", "who": "cat", "level": 18, "price": 560, "gems": 0, "how": "bat", "feast": "" }, "bubbles": { "nb": "Såpeboblemaskin", "en": "Bubble machine", "who": "any", "level": 20, "price": 700, "gems": 0, "how": "chase", "feast": "" }, "dino": { "nb": "Gummidino", "en": "Rubber dinosaur", "who": "dog", "level": 22, "price": 820, "gems": 0, "how": "chew", "feast": "" }, "robotmouse": { "nb": "Robotmus", "en": "Robot mouse", "who": "cat", "level": 24, "price": 980, "gems": 0, "how": "hunt", "feast": "" }, "football": { "nb": "Fotball", "en": "Football", "who": "dog", "level": 26, "price": 1100, "gems": 0, "how": "chase", "feast": "" }, "puzzlebox": { "nb": "Skattekiste", "en": "Treasure puzzle", "who": "any", "level": 28, "price": 1300, "gems": 0, "how": "hunt", "feast": "" }, "sprinklertoy": { "nb": "Vannsirkel", "en": "Splash ring", "who": "dog", "level": 30, "price": 1500, "gems": 0, "how": "splash", "feast": "" }, "trackball": { "nb": "Ballbane", "en": "Ball track tower", "who": "cat", "level": 32, "price": 1700, "gems": 0, "how": "bat", "feast": "" }, "kong": { "nb": "Bikubeleke", "en": "Beehive toy", "who": "dog", "level": 35, "price": 2100, "gems": 0, "how": "chew", "feast": "" }, "kicker": { "nb": "Sparkepute", "en": "Kicker pillow", "who": "cat", "level": 38, "price": 2500, "gems": 0, "how": "tug", "feast": "" }, "moonball": { "nb": "Måneball", "en": "Glowing moon ball", "who": "any", "level": 12, "price": 0, "gems": 18, "how": "chase", "feast": "" }, "dragon": { "nb": "Glitterdrage", "en": "Glitter dragon", "who": "any", "level": 20, "price": 0, "gems": 30, "how": "bat", "feast": "" }, "ufo": { "nb": "Svevende ufo", "en": "Hovering saucer", "who": "any", "level": 30, "price": 0, "gems": 45, "how": "chase", "feast": "" }, "boomerang": { "nb": "Bumerang", "en": "Boomerang", "who": "dog", "level": 41, "price": 1200, "gems": 0, "how": "chase", "feast": "" }, "starmobile": { "nb": "Stjerneuro", "en": "Star mobile", "who": "cat", "level": 44, "price": 1500, "gems": 0, "how": "bat", "feast": "" }, "corncob": { "nb": "Tyggemais", "en": "Chewy corn cob", "who": "dog", "level": 48, "price": 2050, "gems": 0, "how": "chew", "feast": "" }, "flutterbird": { "nb": "Flaksefuglen", "en": "Flutter bird", "who": "cat", "level": 51, "price": 2350, "gems": 0, "how": "hunt", "feast": "" }, "whalespout": { "nb": "Sprutehvalen", "en": "Spouting whale", "who": "any", "level": 56, "price": 3550, "gems": 0, "how": "splash", "feast": "" }, "giantball": { "nb": "Kjempeballen", "en": "Giant ball", "who": "dog", "level": 59, "price": 3500, "gems": 0, "how": "roll", "feast": "" }, "fishrod": { "nb": "Lekefiskestang", "en": "Toy fishing rod", "who": "cat", "level": 63, "price": 4100, "gems": 0, "how": "bat", "feast": "" }, "tugsnake": { "nb": "Trekkeslangen", "en": "Tug-along snake", "who": "dog", "level": 67, "price": 4800, "gems": 0, "how": "tug", "feast": "" }, "crabtoy": { "nb": "Dansekrabben", "en": "Dancing crab", "who": "cat", "level": 75, "price": 6250, "gems": 0, "how": "chase", "feast": "" }, "skateboard": { "nb": "Rullebrettet", "en": "Skateboard", "who": "dog", "level": 79, "price": 7950, "gems": 0, "how": "chase", "feast": "" }, "pinata": { "nb": "Godbitpinjata", "en": "Treat piñata", "who": "any", "level": 83, "price": 7800, "gems": 0, "how": "bat", "feast": "" }, "rainbowrings": { "nb": "Regnbueringene", "en": "Rainbow rings", "who": "any", "level": 89, "price": 8000, "gems": 0, "how": "tug", "feast": "" }, "kite": { "nb": "Papirdragen", "en": "Paper kite", "who": "any", "level": 93, "price": 9100, "gems": 0, "how": "chase", "feast": "" }, "robotdog": { "nb": "Robotvalpen", "en": "Robot puppy", "who": "dog", "level": 98, "price": 12500, "gems": 0, "how": "chase", "feast": "" }, "aquaball": { "nb": "Akvarieballen", "en": "Aquarium ball", "who": "cat", "level": 103, "price": 12500, "gems": 0, "how": "roll", "feast": "" }, "starlauncher": { "nb": "Stjernekasteren", "en": "Star launcher", "who": "any", "level": 109, "price": 14500, "gems": 0, "how": "chase", "feast": "" }, "phoenix": { "nb": "Føniksfjæra", "en": "Phoenix feather", "who": "cat", "level": 36, "price": 0, "gems": 40, "how": "bat", "feast": "" }, "compass": { "nb": "Skattekompasset", "en": "Treasure compass", "who": "any", "level": 54, "price": 0, "gems": 50, "how": "hunt", "feast": "" }, "baubleball": { "nb": "Julekule", "en": "Bauble ball", "who": "cat", "level": 2, "price": 90, "gems": 0, "how": "bat", "feast": "christmas" }, "gingerman": { "nb": "Pepperkakemann", "en": "Gingerbread man", "who": "dog", "level": 3, "price": 120, "gems": 0, "how": "chew", "feast": "christmas" }, "rocketwand": { "nb": "Rakettstang", "en": "Rocket wand", "who": "cat", "level": 3, "price": 120, "gems": 0, "how": "bat", "feast": "newyear" }, "confettiball": { "nb": "Konfettiball", "en": "Confetti ball", "who": "dog", "level": 3, "price": 130, "gems": 0, "how": "chase", "feast": "newyear" }, "heartplush": { "nb": "Kosehjerte", "en": "Cuddle heart", "who": "any", "level": 2, "price": 110, "gems": 0, "how": "tug", "feast": "valentine" }, "luckfish": { "nb": "Lykkefisk", "en": "Lucky carp", "who": "any", "level": 3, "price": 140, "gems": 0, "how": "bat", "feast": "lunar" }, "eggroller": { "nb": "Trilleegg", "en": "Rolling egg", "who": "any", "level": 2, "price": 90, "gems": 0, "how": "roll", "feast": "easter" }, "plushbunny": { "nb": "Tøykanin", "en": "Plush bunny", "who": "dog", "level": 3, "price": 130, "gems": 0, "how": "chew", "feast": "easter" }, "drumtoy": { "nb": "Paradetromme", "en": "Parade drum", "who": "any", "level": 3, "price": 120, "gems": 0, "how": "bat", "feast": "may" }, "flowerring": { "nb": "Blomsterring", "en": "Flower ring", "who": "dog", "level": 2, "price": 110, "gems": 0, "how": "tug", "feast": "midsummer" }, "globetoy": { "nb": "Jordkloden", "en": "World ball", "who": "any", "level": 2, "price": 120, "gems": 0, "how": "chase", "feast": "animals" }, "bonerattle": { "nb": "Rasleskjelett", "en": "Rattling bones", "who": "dog", "level": 3, "price": 130, "gems": 0, "how": "chew", "feast": "halloween" }, "batwand": { "nb": "Flaggermusstang", "en": "Bat wand", "who": "cat", "level": 2, "price": 110, "gems": 0, "how": "bat", "feast": "halloween" }, "pumpkinball": { "nb": "Gresskarball", "en": "Pumpkin ball", "who": "any", "level": 2, "price": 100, "gems": 0, "how": "roll", "feast": "harvest" } }, "wear": { "scarfred": { "nb": "Rødt skjerf", "en": "Red scarf", "slot": "neck", "level": 2, "price": 40, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "bandana": { "nb": "Prikkete skaut", "en": "Spotted bandana", "slot": "neck", "level": 2, "price": 35, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "bowblue": { "nb": "Blå sløyfe", "en": "Blue bow", "slot": "neck", "level": 3, "price": 50, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "knitgreen": { "nb": "Grønn strikkegenser", "en": "Green knitted sweater", "slot": "body", "level": 4, "price": 120, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "rainyellow": { "nb": "Gul regnjakke", "en": "Yellow raincoat", "slot": "body", "level": 5, "price": 150, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "beanie": { "nb": "Topplue", "en": "Pompom hat", "slot": "head", "level": 5, "price": 90, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "sunhat": { "nb": "Stråhatt", "en": "Straw hat", "slot": "head", "level": 6, "price": 100, "gems": 0, "warm": 0, "theme": "summer", "feast": "" }, "flowercrown": { "nb": "Blomsterkrans", "en": "Flower crown", "slot": "head", "level": 7, "price": 120, "gems": 0, "warm": 0, "theme": "spring", "feast": "" }, "puffer": { "nb": "Blå boblejakke", "en": "Blue puffer jacket", "slot": "body", "level": 8, "price": 240, "gems": 0, "warm": 1, "theme": "winter", "feast": "" }, "sailor": { "nb": "Matroskrage", "en": "Sailor collar", "slot": "neck", "level": 9, "price": 180, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "hoodie": { "nb": "Hettegenser", "en": "Hoodie", "slot": "body", "level": 10, "price": 260, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "beret": { "nb": "Alpelue", "en": "Beret", "slot": "head", "level": 11, "price": 170, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "denim": { "nb": "Dongerivest", "en": "Denim vest", "slot": "body", "level": 12, "price": 320, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "tartan": { "nb": "Skotskrutet dekken", "en": "Tartan coat", "slot": "body", "level": 14, "price": 380, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "explorer": { "nb": "Oppdagerhatt", "en": "Explorer hat", "slot": "head", "level": 15, "price": 260, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "leafcape": { "nb": "Løvkappe", "en": "Leaf cape", "slot": "body", "level": 16, "price": 420, "gems": 0, "warm": 0, "theme": "autumn", "feast": "" }, "bowtie": { "nb": "Tversoversløyfe", "en": "Bow tie", "slot": "neck", "level": 17, "price": 280, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "bee": { "nb": "Humlekostyme", "en": "Bumblebee suit", "slot": "body", "level": 19, "price": 560, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "pearls": { "nb": "Perlekjede", "en": "Pearl necklace", "slot": "neck", "level": 21, "price": 600, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "fisher": { "nb": "Fiskergenser", "en": "Fisherman sweater", "slot": "body", "level": 23, "price": 700, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "captain": { "nb": "Kapteinslue", "en": "Captain hat", "slot": "head", "level": 25, "price": 640, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "lifevest": { "nb": "Redningsvest", "en": "Life vest", "slot": "body", "level": 27, "price": 820, "gems": 0, "warm": 0, "theme": "summer", "feast": "" }, "bunad": { "nb": "Festdrakt", "en": "Festive folk vest", "slot": "body", "level": 30, "price": 1200, "gems": 0, "warm": 1, "theme": "may", "feast": "may" }, "tux": { "nb": "Finstas", "en": "Dinner jacket", "slot": "body", "level": 33, "price": 1500, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "santahat": { "nb": "Nisselue", "en": "Santa hat", "slot": "head", "level": 2, "price": 80, "gems": 0, "warm": 1, "theme": "christmas", "feast": "christmas" }, "santasuit": { "nb": "Nissedrakt", "en": "Santa suit", "slot": "body", "level": 5, "price": 260, "gems": 0, "warm": 1, "theme": "christmas", "feast": "christmas" }, "antlers": { "nb": "Reinsdyrgevir", "en": "Reindeer antlers", "slot": "head", "level": 4, "price": 140, "gems": 0, "warm": 0, "theme": "christmas", "feast": "christmas" }, "jinglecollar": { "nb": "Bjellehalsbånd", "en": "Jingle collar", "slot": "neck", "level": 3, "price": 90, "gems": 0, "warm": 0, "theme": "christmas", "feast": "christmas" }, "elfvest": { "nb": "Alvevest", "en": "Elf vest", "slot": "body", "level": 9, "price": 320, "gems": 0, "warm": 1, "theme": "christmas", "feast": "christmas" }, "bunnyears": { "nb": "Kaninører", "en": "Bunny ears", "slot": "head", "level": 3, "price": 120, "gems": 0, "warm": 0, "theme": "easter", "feast": "easter" }, "chickhood": { "nb": "Kyllinghette", "en": "Chick hood", "slot": "head", "level": 6, "price": 200, "gems": 0, "warm": 1, "theme": "easter", "feast": "easter" }, "eggvest": { "nb": "Påskevest", "en": "Easter vest", "slot": "body", "level": 8, "price": 300, "gems": 0, "warm": 0, "theme": "easter", "feast": "easter" }, "witchhat": { "nb": "Heksehatt", "en": "Witch hat", "slot": "head", "level": 5, "price": 180, "gems": 0, "warm": 0, "theme": "halloween", "feast": "halloween" }, "pumpkinsuit": { "nb": "Gresskardrakt", "en": "Pumpkin suit", "slot": "body", "level": 9, "price": 340, "gems": 0, "warm": 1, "theme": "halloween", "feast": "halloween" }, "batwings": { "nb": "Flaggermusvinger", "en": "Bat wings", "slot": "body", "level": 12, "price": 420, "gems": 0, "warm": 0, "theme": "halloween", "feast": "halloween" }, "partyhat": { "nb": "Festhatt", "en": "Party hat", "slot": "head", "level": 4, "price": 110, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "crown": { "nb": "Kongekrone", "en": "Royal crown", "slot": "head", "level": 10, "price": 0, "gems": 25, "warm": 0, "theme": "", "feast": "" }, "angelwings": { "nb": "Skyvinger", "en": "Cloud wings", "slot": "body", "level": 14, "price": 0, "gems": 35, "warm": 0, "theme": "", "feast": "" }, "starcape": { "nb": "Stjernekappe", "en": "Starry cape", "slot": "body", "level": 18, "price": 0, "gems": 45, "warm": 1, "theme": "", "feast": "" }, "diamondcollar": { "nb": "Glitterhalsbånd", "en": "Sparkle collar", "slot": "neck", "level": 8, "price": 0, "gems": 15, "warm": 0, "theme": "", "feast": "" }, "aviator": { "nb": "Flygerjakke", "en": "Aviator jacket", "slot": "body", "level": 26, "price": 0, "gems": 55, "warm": 1, "theme": "", "feast": "" }, "yulesweater": { "nb": "Julegenser", "en": "Christmas sweater", "slot": "body", "level": 4, "price": 220, "gems": 0, "warm": 1, "theme": "christmas", "feast": "christmas" }, "starhat": { "nb": "Stjernehatt", "en": "Starry top hat", "slot": "head", "level": 3, "price": 140, "gems": 0, "warm": 0, "theme": "newyear", "feast": "newyear" }, "glittervest": { "nb": "Glittervest", "en": "Glitter vest", "slot": "body", "level": 6, "price": 0, "gems": 18, "warm": 0, "theme": "newyear", "feast": "newyear" }, "heartbow": { "nb": "Hjertesløyfe", "en": "Heart bow", "slot": "neck", "level": 2, "price": 90, "gems": 0, "warm": 0, "theme": "valentine", "feast": "valentine" }, "lovesweater": { "nb": "Hjertegenser", "en": "Heart sweater", "slot": "body", "level": 5, "price": 240, "gems": 0, "warm": 1, "theme": "valentine", "feast": "valentine" }, "silkjacket": { "nb": "Silkejakke", "en": "Silk jacket", "slot": "body", "level": 5, "price": 260, "gems": 0, "warm": 1, "theme": "lunar", "feast": "lunar" }, "luckcollar": { "nb": "Lykkebjelle", "en": "Lucky bell collar", "slot": "neck", "level": 2, "price": 90, "gems": 0, "warm": 0, "theme": "lunar", "feast": "lunar" }, "rosette": { "nb": "17. mai-sløyfe", "en": "Parade rosette", "slot": "neck", "level": 1, "price": 60, "gems": 0, "warm": 0, "theme": "may", "feast": "may" }, "paradehat": { "nb": "Studenterlue", "en": "Parade cap", "slot": "head", "level": 4, "price": 150, "gems": 0, "warm": 0, "theme": "may", "feast": "may" }, "sunwreath": { "nb": "Midtsommerkrans", "en": "Midsummer wreath", "slot": "head", "level": 2, "price": 110, "gems": 0, "warm": 0, "theme": "midsummer", "feast": "midsummer" }, "summershirt": { "nb": "Sommerskjorte", "en": "Summer shirt", "slot": "body", "level": 5, "price": 220, "gems": 0, "warm": 0, "theme": "midsummer", "feast": "midsummer" }, "herocape": { "nb": "Heltedrakt", "en": "Hero suit", "slot": "body", "level": 4, "price": 220, "gems": 0, "warm": 0, "theme": "animals", "feast": "animals" }, "pawscarf": { "nb": "Poteskjerf", "en": "Paw scarf", "slot": "neck", "level": 1, "price": 60, "gems": 0, "warm": 1, "theme": "animals", "feast": "animals" }, "ghostsuit": { "nb": "Spøkelsesdrakt", "en": "Ghost suit", "slot": "body", "level": 4, "price": 200, "gems": 0, "warm": 0, "theme": "halloween", "feast": "halloween" }, "strawhat": { "nb": "Bondehatt", "en": "Farmer hat", "slot": "head", "level": 3, "price": 120, "gems": 0, "warm": 0, "theme": "harvest", "feast": "harvest" }, "harvestknit": { "nb": "Høststrikk", "en": "Harvest sweater", "slot": "body", "level": 5, "price": 230, "gems": 0, "warm": 1, "theme": "harvest", "feast": "harvest" }, "marine": { "nb": "Stripete matrosgenser", "en": "Striped sailor sweater", "slot": "body", "level": 31, "price": 800, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "lei": { "nb": "Blomsterkjede", "en": "Flower garland", "slot": "neck", "level": 35, "price": 570, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "chefhat": { "nb": "Kokkelue", "en": "Chef hat", "slot": "head", "level": 36, "price": 620, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "lumber": { "nb": "Skogsjakke", "en": "Lumberjack jacket", "slot": "body", "level": 37, "price": 1150, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "necktie": { "nb": "Stripete slips", "en": "Striped tie", "slot": "neck", "level": 38, "price": 630, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "medal": { "nb": "Gullmedalje", "en": "Gold medal", "slot": "neck", "level": 42, "price": 1000, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "mushhat": { "nb": "Sopphatt", "en": "Mushroom hat", "slot": "head", "level": 45, "price": 1100, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "piratecoat": { "nb": "Kapteinfrakk", "en": "Captain's coat", "slot": "body", "level": 47, "price": 1900, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "rainbowscarf": { "nb": "Regnbueskjerf", "en": "Rainbow scarf", "slot": "neck", "level": 52, "price": 1600, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "ladybird": { "nb": "Marihønedrakt", "en": "Ladybird suit", "slot": "body", "level": 55, "price": 3000, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "shellneck": { "nb": "Skjellkjede", "en": "Seashell necklace", "slot": "neck", "level": 58, "price": 1900, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "wizardhat": { "nb": "Trollmannshatt", "en": "Wizard hat", "slot": "head", "level": 61, "price": 2700, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "spacesuit": { "nb": "Romdrakt", "en": "Space suit", "slot": "body", "level": 66, "price": 4600, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "pilothat": { "nb": "Flygerhette", "en": "Pilot cap", "slot": "head", "level": 69, "price": 3700, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "rainbowknit": { "nb": "Regnbuestrikk", "en": "Rainbow knit", "slot": "body", "level": 72, "price": 4900, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "tophat": { "nb": "Flosshatt", "en": "Top hat", "slot": "head", "level": 77, "price": 3750, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "locket": { "nb": "Hjertemedaljong", "en": "Heart locket", "slot": "neck", "level": 85, "price": 4700, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "parade": { "nb": "Gallauniform", "en": "Parade uniform", "slot": "body", "level": 87, "price": 7500, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "vikinghat": { "nb": "Vikinghjelm", "en": "Viking helmet", "slot": "head", "level": 91, "price": 5700, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "brocade": { "nb": "Gullbrokade", "en": "Golden brocade", "slot": "body", "level": 106, "price": 13500, "gems": 0, "warm": 1, "theme": "", "feast": "" }, "laurel": { "nb": "Laurbærkrans", "en": "Laurel wreath", "slot": "head", "level": 111, "price": 10000, "gems": 0, "warm": 0, "theme": "", "feast": "" }, "auroracape": { "nb": "Nordlyskappe", "en": "Aurora cape", "slot": "body", "level": 117, "price": 18000, "gems": 0, "warm": 1, "theme": "", "feast": "" } }, "styles": { "natural": { "nb": "Naturlig", "en": "Natural", "level": 1, "price": 0 }, "neat": { "nb": "Pen og kort", "en": "Neat and short", "level": 4, "price": 30 }, "teddy": { "nb": "Bamseklipp", "en": "Teddy cut", "level": 7, "price": 60 }, "fluffy": { "nb": "Luftig føn", "en": "Fluffy blow-dry", "level": 10, "price": 90 }, "lion": { "nb": "Løveklipp", "en": "Lion cut", "level": 14, "price": 140 }, "curls": { "nb": "Krøller", "en": "Curls", "level": 18, "price": 180 }, "mohawk": { "nb": "Hanekam", "en": "Mohawk", "level": 22, "price": 240 }, "braids": { "nb": "Fletter", "en": "Braids", "level": 26, "price": 300 }, "topknot": { "nb": "Toppknute", "en": "Topknot", "level": 30, "price": 360 } }, "events": [{ "id": "box", "nb": "Pappeske på trappa", "en": "Box on the doorstep", "line_nb": "Noen har satt fra seg en eske. Den piper!", "line_en": "Someone left a box. It is squeaking!", "level": 3, "when": "wsua", "how": "intake", "coins": 0, "xp": 30, "bonus": "" }, { "id": "storm", "nb": "Knekt gjerde", "en": "Broken fence", "line_nb": "Vinden tok tre gjerdestolper i natt. Reis dem før noen smetter ut.", "line_en": "The wind took three fence posts last night. Put them up before anyone slips out.", "level": 3, "when": "wsua", "how": "tap:3", "coins": 30, "xp": 14, "bonus": "nail" }, { "id": "mud", "nb": "Gjørmebad", "en": "Mud party", "line_nb": "Hundene fant sølepytten først. Nå trenger flere et bad.", "line_en": "The dogs found the puddle first. Now several need a bath.", "level": 4, "when": "sua", "how": "muddy", "coins": 35, "xp": 16, "bonus": "basicsoap" }, { "id": "crows", "nb": "Kråker i åkeren", "en": "Crows in the field", "line_nb": "Fire kråker forsyner seg i kjøkkenhagen. Klapp i hendene!", "line_en": "Four crows are helping themselves in the garden. Clap your hands!", "level": 3, "when": "sua", "how": "tap:4", "coins": 25, "xp": 12, "bonus": "" }, { "id": "hedgehog", "nb": "Pinnsvin på besøk", "en": "Hedgehog visitor", "line_nb": "Et pinnsvin leter etter et trygt sted. Følg det til hekken.", "line_en": "A hedgehog is looking for a safe spot. Guide it to the hedge.", "level": 4, "when": "sua", "how": "tap:3", "coins": 30, "xp": 14, "bonus": "" }, { "id": "wallet", "nb": "Mistet lommebok", "en": "Lost wallet", "line_nb": "En gjest har mistet lommeboka. Den må ligge her et sted.", "line_en": "A guest lost a wallet. It must be here somewhere.", "level": 4, "when": "wsua", "how": "tap:1", "coins": 60, "xp": 12, "bonus": "" }, { "id": "birthday", "nb": "Bursdag!", "en": "Birthday!", "line_nb": "En av vennene fyller år i dag. Kanskje noe godt fra ovnen?", "line_en": "One of our friends has a birthday today. Something nice from the oven?", "level": 5, "when": "wsua", "how": "good:biscuit:3", "coins": 90, "xp": 30, "bonus": "" }, { "id": "leak", "nb": "Lekkasje", "en": "Leaky pipe", "line_nb": "Vannet spruter fra pumpa. Skru til to koblinger.", "line_en": "Water sprays from the pump. Tighten two joints.", "level": 5, "when": "wsua", "how": "tap:2", "coins": 40, "xp": 16, "bonus": "nail" }, { "id": "snowroof", "nb": "Snø på taket", "en": "Snow on the roofs", "line_nb": "Det har lavet ned. Måk fire tak før det blir tungt.", "line_en": "It snowed all night. Clear four roofs before it gets heavy.", "level": 3, "when": "w", "how": "tap:4", "coins": 45, "xp": 18, "bonus": "" }, { "id": "icepath", "nb": "Glatt på brygga", "en": "Icy pier", "line_nb": "Strø sand på tre glatte steder.", "line_en": "Spread sand on three slippery spots.", "level": 3, "when": "w", "how": "tap:3", "coins": 35, "xp": 14, "bonus": "" }, { "id": "heat", "nb": "Hetebølge", "en": "Heat wave", "line_nb": "Sola steker. Fyll ekstra vann og la dyrene kjøle seg.", "line_en": "The sun is strong. Put out extra water and let the animals cool down.", "level": 4, "when": "u", "how": "hot", "coins": 40, "xp": 18, "bonus": "icedog" }, { "id": "leaves", "nb": "Løv overalt", "en": "Leaves everywhere", "line_nb": "Rak sammen fire løvhauger. Noen kommer til å hoppe i dem.", "line_en": "Rake four piles of leaves. Someone will jump in them.", "level": 3, "when": "a", "how": "tap:4", "coins": 35, "xp": 16, "bonus": "" }, { "id": "blossom", "nb": "Alt blomstrer", "en": "Everything blooms", "line_nb": "Plukk tre buketter til mottaket.", "line_en": "Pick three bouquets for the reception.", "level": 3, "when": "s", "how": "tap:3", "coins": 35, "xp": 16, "bonus": "" }, { "id": "donation", "nb": "Gavebilen", "en": "Donation van", "line_nb": "Butikken i bygda har samlet inn mat til oss.", "line_en": "The village shop has collected food for us.", "level": 4, "when": "wsua", "how": "tap:2", "coins": 20, "xp": 14, "bonus": "dryfood" }, { "id": "school", "nb": "Skoleklassen", "en": "School class", "line_nb": "Tolv barn vil lære hvordan man hilser på en hund.", "line_en": "Twelve children want to learn how to greet a dog.", "level": 6, "when": "sua", "how": "tap:4", "coins": 110, "xp": 34, "bonus": "" }, { "id": "reporter", "nb": "Avisa er her", "en": "The newspaper is here", "line_nb": "De trenger et bilde av en velstelt venn.", "line_en": "They need a picture of a well groomed friend.", "level": 7, "when": "wsua", "how": "groomed", "coins": 140, "xp": 40, "bonus": "" }, { "id": "escape", "nb": "Noen utforsker", "en": "Someone went exploring", "line_nb": "En liten rømling er bak et tre. Blås i fløyta og finn den.", "line_en": "A little runaway is behind a tree. Blow the whistle and find it.", "level": 5, "when": "wsua", "how": "tap:1", "coins": 45, "xp": 18, "bonus": "" }, { "id": "power", "nb": "Strømmen gikk", "en": "Power cut", "line_nb": "Bytt to sikringer så varmelampene virker igjen.", "line_en": "Change two fuses so the heat lamps work again.", "level": 8, "when": "wa", "how": "tap:2", "coins": 60, "xp": 22, "bonus": "plank" }, { "id": "bees", "nb": "Bisverm", "en": "Bee swarm", "line_nb": "En sverm har satt seg i epletreet. Birøkteren trenger lavendel.", "line_en": "A swarm has settled in the apple tree. The beekeeper needs lavender.", "level": 19, "when": "su", "how": "good:lavender:3", "coins": 160, "xp": 50, "bonus": "honey" }, { "id": "sheep", "nb": "Sauer på avveie", "en": "Lost sheep", "line_nb": "Tre sauer har gått seg bort hit. Vis dem hjem.", "line_en": "Three sheep wandered in. Show them home.", "level": 9, "when": "sua", "how": "tap:3", "coins": 70, "xp": 24, "bonus": "wool" }, { "id": "vetday", "nb": "Åpen klinikk", "en": "Open clinic", "line_nb": "Daria tar imot dyr fra hele bygda. Hun trenger såpe.", "line_en": "Daria is seeing animals from the whole village. She needs soap.", "level": 10, "when": "wsua", "how": "good:soap:3", "coins": 220, "xp": 60, "bonus": "" }, { "id": "film", "nb": "Filmteam", "en": "Film crew", "line_nb": "De vil spille inn en scene på brygga og betaler for det.", "line_en": "They want to film a scene on the pier and will pay for it.", "level": 14, "when": "wsua", "how": "tap:5", "coins": 260, "xp": 60, "bonus": "" }, { "id": "sick", "nb": "Slapp i dag", "en": "Under the weather", "line_nb": "En av vennene vil helst ligge. Litt te og ro hjelper.", "line_en": "One of our friends would rather lie down. Some tea and quiet will help.", "level": 14, "when": "wsua", "how": "good:tea:1", "coins": 90, "xp": 40, "bonus": "" }, { "id": "carol", "nb": "Julesangere", "en": "Carol singers", "line_nb": "De synger for dyrene og håper på noe varmt.", "line_en": "They sing for the animals and hope for something warm.", "level": 6, "when": "christmas", "how": "tap:3", "coins": 90, "xp": 30, "bonus": "" }, { "id": "eggs", "nb": "Eggejakt", "en": "Egg hunt", "line_nb": "Seks malte egg er gjemt på øya.", "line_en": "Six painted eggs are hidden on the island.", "level": 3, "when": "easter", "how": "tap:6", "coins": 90, "xp": 30, "bonus": "" }, { "id": "twins", "nb": "To i kurven", "en": "Two in the basket", "line_nb": "Et søskenpar trenger plass sammen i natt.", "line_en": "A pair of siblings needs a place together tonight.", "level": 8, "when": "wsua", "how": "intake", "coins": 0, "xp": 45, "bonus": "" }, { "id": "music", "nb": "Spontan konsert", "en": "Surprise concert", "line_nb": "Korpset øver hos oss. Hundene synger med.", "line_en": "The brass band rehearses here. The dogs sing along.", "level": 11, "when": "sua", "how": "tap:3", "coins": 120, "xp": 34, "bonus": "" }, { "id": "seal", "nb": "Selen på stranda", "en": "Seal on the beach", "line_nb": "En selunge hviler. Hold tre nysgjerrige på avstand.", "line_en": "A seal pup is resting. Keep three curious ones away.", "level": 12, "when": "wsu", "how": "tap:3", "coins": 110, "xp": 34, "bonus": "fish" }, { "id": "comet", "nb": "Stjerneskudd", "en": "Shooting stars", "line_nb": "Tre stjerner falt i natt. Finn dem på tunet.", "line_en": "Three stars fell last night. Find them in the yard.", "level": 10, "when": "wsua", "how": "tap:3", "coins": 80, "xp": 30, "bonus": "gem" }, { "id": "santa", "nb": "Nissen har vært her", "en": "Santa was here", "line_nb": "Fire pakker falt av sleden. Samle dem før hundene åpner alt.", "line_en": "Four presents fell off the sleigh. Gather them before the dogs open everything.", "level": 2, "when": "christmas", "how": "tap:4", "coins": 80, "xp": 28, "bonus": "gingerbone" }, { "id": "rockets", "nb": "Rolige raketter", "en": "Quiet fireworks", "line_nb": "Tenn tre stille stjerneskudd, så ingen dyr blir redde.", "line_en": "Light three silent sparklers, so no animal gets scared.", "level": 2, "when": "newyear", "how": "tap:3", "coins": 80, "xp": 28, "bonus": "sparkles" }, { "id": "letters", "nb": "Hemmelige kort", "en": "Secret cards", "line_nb": "Noen har gjemt fem kort på øya. Hvem er de til?", "line_en": "Someone hid five cards on the island. Who are they for?", "level": 2, "when": "valentine", "how": "tap:5", "coins": 80, "xp": 28, "bonus": "heartcookie" }, { "id": "lanterns", "nb": "Lykter på vandring", "en": "Lanterns adrift", "line_nb": "Fire lykter har blåst av sted. Finn dem før det blir mørkt.", "line_en": "Four lanterns blew away. Find them before dark.", "level": 2, "when": "lunar", "how": "tap:4", "coins": 88, "xp": 28, "bonus": "luckydump" }, { "id": "parade", "nb": "Toget kommer", "en": "Here comes the parade", "line_nb": "Tre musikanter har gått feil. Vis dem veien til brygga.", "line_en": "Three musicians took a wrong turn. Show them to the pier.", "level": 2, "when": "may", "how": "tap:3", "coins": 80, "xp": 28, "bonus": "paradehot" }, { "id": "sevenflowers", "nb": "Sju slags blomster", "en": "Seven kinds of flowers", "line_nb": "Plukk dem på vei hjem, så drømmer du fint i natt.", "line_en": "Pick them on the way home and you will dream sweetly tonight.", "level": 2, "when": "midsummer", "how": "tap:7", "coins": 90, "xp": 30, "bonus": "berrycream" }, { "id": "petday", "nb": "Dyrenes dag", "en": "Animal day", "line_nb": "Barna i bygda har tegnet dyrene. Heng opp fire tegninger.", "line_en": "The village children drew the animals. Hang up four drawings.", "level": 2, "when": "animals", "how": "tap:4", "coins": 90, "xp": 30, "bonus": "petdaycake" }, { "id": "tricks", "nb": "Knask eller knep", "en": "Trick or treat", "line_nb": "Seks små gresskar er gjemt på tunet.", "line_en": "Six little pumpkins are hidden in the yard.", "level": 2, "when": "halloween", "how": "tap:6", "coins": 90, "xp": 30, "bonus": "pumpkinbite" }, { "id": "gleaning", "nb": "Siste rest av høsten", "en": "Last of the harvest", "line_nb": "Fem epler ligger igjen under trærne.", "line_en": "Five apples are left under the trees.", "level": 2, "when": "harvest", "how": "tap:5", "coins": 80, "xp": 28, "bonus": "applecrisp" }, { "id": "picky", "nb": "Skålen står urørt", "en": "Not touching dinner", "line_nb": "Noen snur seg bort fra maten. Mat to dyr for hånd, så kommer matlysten.", "line_en": "Someone turns away from dinner. Feed two animals by hand and the appetite comes back.", "level": 4, "when": "wsua", "how": "do:groom:feed:2", "coins": 35, "xp": 18, "bonus": "" }, { "id": "indoors", "nb": "Innedag", "en": "Indoor day", "line_nb": "Regnet høljer ned, og alle klatrer på veggene. Lek med tre dyr.", "line_en": "It is pouring down and everyone is climbing the walls. Play with three animals.", "level": 4, "when": "sua", "how": "do:groom:play:3", "coins": 40, "xp": 20, "bonus": "" }, { "id": "blizzard", "nb": "Snøstorm", "en": "Blizzard", "line_nb": "Ingen tur i dag. Finn fram lekene og hold tre dyr i godt humør.", "line_en": "No walks today. Get the toys out and cheer up three animals.", "level": 4, "when": "w", "how": "do:groom:play:3", "coins": 45, "xp": 20, "bonus": "" }, { "id": "photoday", "nb": "Fotodag", "en": "Photo day", "line_nb": "Fotografen kommer straks. Gre tre dyr, så er alle fine på bildet.", "line_en": "The photographer is on the way. Brush three animals so everyone looks their best.", "level": 5, "when": "wsua", "how": "do:groom:comb:3", "coins": 60, "xp": 24, "bonus": "" }, { "id": "bigorder", "nb": "Travelt på postkontoret", "en": "Busy day at the post office", "line_nb": "Tre fosterhjem har ringt samtidig. Send tre pakker.", "line_en": "Three foster homes called at once. Send three parcels.", "level": 5, "when": "wsua", "how": "do:ticket:3", "coins": 80, "xp": 28, "bonus": "" }, { "id": "market", "nb": "Bondens marked", "en": "Farmers’ market", "line_nb": "Markedet kommer hit i dag. Høst tolv råvarer til boden vår.", "line_en": "The market is coming to us today. Harvest twelve crops for our stall.", "level": 5, "when": "sua", "how": "do:reap:12", "coins": 70, "xp": 26, "bonus": "" }, { "id": "openday", "nb": "Folk i alle kroker", "en": "Visitors everywhere", "line_nb": "Det ryktes at vi har så fine dyr. Hjelp to besøkende.", "line_en": "Word is out about our lovely animals. Help two visitors.", "level": 4, "when": "wsua", "how": "do:guest:2", "coins": 60, "xp": 24, "bonus": "" }, { "id": "stickyburrs", "nb": "Borrer i pelsen", "en": "Burrs everywhere", "line_nb": "De fant borrebusken. Tre dyr må ha et bad.", "line_en": "They found the burdock bush. Three animals need a bath.", "level": 5, "when": "ua", "how": "muddy", "coins": 40, "xp": 20, "bonus": "shampoo" }, { "id": "magpie", "nb": "Tyv i tunet", "en": "Thief in the yard", "line_nb": "Skjæra stakk av med tre leker. Finn dem igjen.", "line_en": "A magpie ran off with three toys. Find them again.", "level": 4, "when": "wsua", "how": "tap:3", "coins": 35, "xp": 16, "bonus": "" }, { "id": "bottle", "nb": "Flaskepost", "en": "Message in a bottle", "line_nb": "To flasker har drevet i land. Hva står det?", "line_en": "Two bottles have washed ashore. What do they say?", "level": 6, "when": "sua", "how": "tap:2", "coins": 70, "xp": 22, "bonus": "gem" }, { "id": "wishday", "nb": "Litt ekstra oppmerksomhet", "en": "A little extra attention", "line_nb": "Det blåser rundt hushjørnene, og alle vil ha selskap. Gi tre dyr det de ber om.", "line_en": "The wind howls around the corners and everyone wants company. Give three animals what they ask for.", "level": 4, "when": "wsua", "how": "do:care:3", "coins": 45, "xp": 22, "bonus": "" }, { "id": "bark", "nb": "Naboen banker på", "en": "The neighbor knocks", "line_nb": "«Hundene deres synger halve natta!» Hva gjør vi?", "line_en": "“Your dogs sing half the night!” What do we do?", "level": 5, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Gå en lang kveldstur", "en": "Take a long evening walk", "then_nb": "Alle sovnet før hodet traff puta. Naboen også.", "then_en": "Everyone was asleep in minutes. So was the neighbor.", "coins": 0, "xp": 28, "bonus": "", "mood": "rest" }, { "nb": "Be naboen på kaffe", "en": "Invite the neighbor for coffee", "then_nb": "Naboen dro hjem med hundehår på buksa og et stort smil.", "then_en": "The neighbor left with dog hair on their trousers and a big smile.", "coins": 60, "xp": 18, "bonus": "", "mood": "trust" }] }, { "id": "bignight", "nb": "Lyn og torden", "en": "Thunder tonight", "line_nb": "Det tordner over fjorden, og noen gjemmer seg under senga.", "line_en": "Thunder rolls over the fjord and someone hides under the bed.", "level": 4, "when": "sua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Samle alle i hovedhuset", "en": "Bring everyone to the main house", "then_nb": "Tolv poter i én sofa. Det gikk visst fint.", "then_en": "Twelve paws on one sofa. It worked out just fine.", "coins": 0, "xp": 26, "bonus": "", "mood": "trust" }, { "nb": "Les høyt til det gir seg", "en": "Read aloud until it passes", "then_nb": "Etter tre kapitler sov alle.", "then_en": "Three chapters later, everyone was asleep.", "coins": 0, "xp": 26, "bonus": "", "mood": "rest" }] }, { "id": "bones", "nb": "Kokken har rester", "en": "Leftovers from the chef", "line_nb": "Restauranten har kokt kraft. Hva vil dere ha?", "line_en": "The restaurant has been making stock. What would you like?", "level": 5, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Kraften", "en": "The broth", "then_nb": "Kjøkkenet lukter himmelsk. Alle står i døra.", "then_en": "The kitchen smells heavenly. Everyone is at the door.", "coins": 0, "xp": 20, "bonus": "broth", "mood": "" }, { "nb": "Grønnsakene", "en": "The vegetables", "then_nb": "En hel kasse. Fôrkjøkkenet jubler.", "then_en": "A whole crate. The feed kitchen cheers.", "coins": 0, "xp": 20, "bonus": "carrot", "mood": "" }] }, { "id": "influencer", "nb": "Kjendis på døra", "en": "Famous visitor", "line_nb": "En med mange følgere vil filme dyrene hele dagen.", "line_en": "Someone with a lot of followers wants to film the animals all day.", "level": 9, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Ja, én time", "en": "Yes, for one hour", "then_nb": "Filmen gikk viralt. Gavekassen er full.", "then_en": "The video took off. The donation box is full.", "coins": 180, "xp": 24, "bonus": "", "mood": "" }, { "nb": "Nei, dyrene hviler", "en": "No, the animals are resting", "then_nb": "«Det respekterer jeg», sa gjesten og gikk på tærne ut.", "then_en": "“I respect that,” said the guest and tiptoed out.", "coins": 0, "xp": 40, "bonus": "", "mood": "rest" }] }, { "id": "dusk", "nb": "En skygge i skumringen", "en": "A shadow at dusk", "line_nb": "Et skremt dyr følger etter bilen vår, men tør ikke komme nær.", "line_en": "A frightened animal follows our van but keeps its distance.", "level": 6, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Sett ut mat og vent", "en": "Leave food and wait", "then_nb": "Klokka elleve kom det en snute. Eieren er alt på vei.", "then_en": "At eleven o’clock a nose appeared. The owner is on the way.", "coins": 90, "xp": 30, "bonus": "", "mood": "" }, { "nb": "Sett deg stille på bakken", "en": "Sit quietly on the ground", "then_nb": "Etter en halvtime la den hodet i fanget ditt. Brikken viste veien hjem.", "then_en": "Half an hour later its head was in your lap. The microchip showed the way home.", "coins": 40, "xp": 42, "bonus": "", "mood": "" }] }, { "id": "toysgift", "nb": "En kasse med leker", "en": "A box of toys", "line_nb": "Barnehagen har samlet inn leker til oss.", "line_en": "The kindergarten has collected toys for us.", "level": 6, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Del med nabosenteret", "en": "Share with the shelter next door", "then_nb": "De sendte et kort med poteavtrykk som takk.", "then_en": "They sent a thank-you card with paw prints.", "coins": 70, "xp": 34, "bonus": "", "mood": "" }, { "nb": "La alle leke nå", "en": "Let everyone play now", "then_nb": "Full fest på tunet. En ball mangler fortsatt.", "then_en": "A party in the yard. One ball is still missing.", "coins": 0, "xp": 24, "bonus": "", "mood": "play" }] }, { "id": "vetstudent", "nb": "Daria har fått en lærling", "en": "Daria has an apprentice", "line_nb": "En student vil lære. Hvor skal vi begynne?", "line_en": "A student wants to learn. Where do we begin?", "level": 7, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Å roe et nervøst dyr", "en": "Calming a nervous animal", "then_nb": "Rolig stemme, god tid. Det klarte de fint sammen.", "then_en": "A soft voice and plenty of time. They did beautifully together.", "coins": 0, "xp": 36, "bonus": "", "mood": "trust" }, { "nb": "Å legge en myk bandasje", "en": "Wrapping a soft bandage", "then_nb": "Den første ble litt stor. Den andre satt perfekt.", "then_en": "The first one was a little big. The second was perfect.", "coins": 50, "xp": 28, "bonus": "", "mood": "" }] }, { "id": "ducklings", "nb": "Andunger på vei", "en": "Ducklings crossing", "line_nb": "Åtte dunballer vil over veien akkurat når varebilen skal ut.", "line_en": "Eight balls of fluff want to cross just as the van is leaving.", "level": 5, "when": "su", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Stopp varebilen", "en": "Stop the van", "then_nb": "Åtte telt, åtte framme. Andemor nikket.", "then_en": "Counted eight, delivered eight. Mother duck nodded.", "coins": 60, "xp": 26, "bonus": "", "mood": "" }, { "nb": "Led dem til dammen", "en": "Lead them to the pond", "then_nb": "Du gikk først. Alle fulgte etter på rekke.", "then_en": "You went first. Everyone followed in a line.", "coins": 30, "xp": 34, "bonus": "", "mood": "" }] }, { "id": "radio", "nb": "Direkte på radio", "en": "Live on the radio", "line_nb": "Nærradioen har to minutter til oss. Hvem skal vi snakke om?", "line_en": "Local radio has two minutes for us. Who should we talk about?", "level": 8, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "De eldre dyrene", "en": "The older animals", "then_nb": "Tre ringte og spurte etter en rolig venn.", "then_en": "Three people called to ask about a quiet friend.", "coins": 80, "xp": 34, "bonus": "", "mood": "" }, { "nb": "Alle som hjelper til", "en": "Everyone who helps out", "then_nb": "Leif spiller opptaket for alle som vil høre på.", "then_en": "Leo plays the recording to anyone who will listen.", "coins": 140, "xp": 20, "bonus": "", "mood": "" }] }, { "id": "fog", "nb": "Tåke over fjorden", "en": "Fog on the fjord", "line_nb": "Ferja finner ikke kaia.", "line_en": "The ferry cannot find the quay.", "level": 9, "when": "wa", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Ring med klokka", "en": "Ring the bell", "then_nb": "Kapteinen fulgte lyden helt inn. Du får kaffe og spiker.", "then_en": "The captain followed the sound all the way in. You get coffee and nails.", "coins": 60, "xp": 24, "bonus": "nail", "mood": "" }, { "nb": "Tenn alle lyktene", "en": "Light every lantern", "then_nb": "Hele brygga glødet. Kapteinen hadde planker til overs.", "then_en": "The whole pier glowed. The captain had planks to spare.", "coins": 60, "xp": 24, "bonus": "plank", "mood": "" }] }, { "id": "moose", "nb": "Elg i kjøkkenhagen", "en": "Moose in the garden", "line_nb": "Den spiser salat som om den eier stedet.", "line_en": "It is eating salad as if it owns the place.", "level": 10, "when": "sua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Vent til den er mett", "en": "Wait until it is full", "then_nb": "Den gikk, men først poserte den for bilder.", "then_en": "It left, but posed for pictures first.", "coins": 110, "xp": 24, "bonus": "", "mood": "" }, { "nb": "Lokk den med gulrøtter", "en": "Lure it away with carrots", "then_nb": "Den fulgte gulroten rett til skogs.", "then_en": "It followed the carrot straight into the forest.", "coins": 60, "xp": 34, "bonus": "", "mood": "" }] }, { "id": "storage", "nb": "Loftet skal ryddes", "en": "Clearing the attic", "line_nb": "Naboen flytter og gir bort materialer.", "line_en": "The neighbor is moving and giving things away.", "level": 7, "when": "wsua", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Ta malingen", "en": "Take the paint", "then_nb": "Solgul! Den blir fin på lageret.", "then_en": "Sunny yellow! It will look great on the storehouse.", "coins": 20, "xp": 20, "bonus": "paint", "mood": "" }, { "nb": "Ta plankene", "en": "Take the planks", "then_nb": "Solide saker. Leif kjenner alt på dem.", "then_en": "Good solid wood. Leo is already admiring it.", "coins": 20, "xp": 20, "bonus": "plank", "mood": "" }] }, { "id": "snowman", "nb": "Snømannkonkurranse", "en": "Snowman contest", "line_nb": "Barna i bygda trenger en dommer.", "line_en": "The village children need a judge.", "level": 4, "when": "w", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Den største vinner", "en": "The biggest one wins", "then_nb": "Tre meter høy, med hundeskål til hatt.", "then_en": "Three meters tall, with a dog bowl for a hat.", "coins": 60, "xp": 26, "bonus": "", "mood": "" }, { "nb": "Den rareste vinner", "en": "The funniest one wins", "then_nb": "Den hadde seks bein og bjeffet nesten.", "then_en": "It had six legs and very nearly barked.", "coins": 30, "xp": 36, "bonus": "", "mood": "" }] }, { "id": "firstwarm", "nb": "Første varme dag", "en": "First warm day", "line_nb": "Sola er tilbake. Hva finner vi på?", "line_en": "The sun is back. What shall we do?", "level": 4, "when": "s", "how": "pick", "coins": 0, "xp": 0, "bonus": "", "picks": [{ "nb": "Tur på stranda", "en": "A trip to the beach", "then_nb": "Sand i pelsen og glade ører hele veien hjem.", "then_en": "Sand in every coat and happy ears all the way home.", "coins": 0, "xp": 28, "bonus": "", "mood": "play" }, { "nb": "Piknik på tunet", "en": "Picnic in the yard", "then_nb": "Pleddet varte i fire minutter. Så satt alle på det.", "then_en": "The blanket lasted four minutes. Then everyone sat on it.", "coins": 0, "xp": 28, "bonus": "", "mood": "trust" }] }, { "id": "secret", "nb": "Noen har en hemmelighet", "en": "Someone has a secret", "line_nb": "To av vennene våre har holdt tett sammen i det siste. Daria tror det kommer små!", "line_en": "Two of our friends have been very close lately. Daria thinks little ones are on the way!", "level": 8, "when": "wsua", "how": "litter", "coins": 0, "xp": 40, "bonus": "" }, { "id": "mother", "nb": "En rund mage på trappa", "en": "A round belly at the door", "line_nb": "Noen snart-mor trenger et trygt sted, og det haster litt.", "line_en": "A mother-to-be needs a safe place, and rather soon.", "level": 8, "when": "wsua", "how": "stray", "coins": 0, "xp": 45, "bonus": "" }], "today": [{ "stat": "groom:comb", "nb": "Gre %d dyr", "en": "Brush %d animals", "level": 2, "n": 2, "per": 14, "most": 6, "go": "pet", "icon": "u_comb" }, { "stat": "groom:bath", "nb": "Vask %d dyr", "en": "Bathe %d animals", "level": 4, "n": 1, "per": 24, "most": 4, "go": "pet", "icon": "u_soap" }, { "stat": "groom:play", "nb": "Lek med %d dyr", "en": "Play with %d animals", "level": 2, "n": 2, "per": 12, "most": 7, "go": "pet", "icon": "u_play" }, { "stat": "groom:feed", "nb": "Mat %d dyr for hånd", "en": "Feed %d animals by hand", "level": 2, "n": 2, "per": 14, "most": 6, "go": "pet", "icon": "u_hungry" }, { "stat": "care", "nb": "Oppfyll %d ønsker", "en": "Grant %d wishes", "level": 2, "n": 3, "per": 6, "most": 14, "go": "pet", "icon": "u_heart" }, { "stat": "ticket", "nb": "Send %d pakker", "en": "Send %d parcels", "level": 2, "n": 2, "per": 9, "most": 10, "go": "w_orders", "icon": "w_orders" }, { "stat": "guest", "nb": "Hjelp %d besøkende", "en": "Help %d visitors", "level": 3, "n": 2, "per": 14, "most": 7, "go": "guest", "icon": "u_friends" }, { "stat": "reap", "nb": "Høst %d råvarer", "en": "Harvest %d crops", "level": 2, "n": 10, "per": 2, "most": 60, "go": "f0", "icon": "u_basket" }, { "stat": "sow", "nb": "Så i %d bed", "en": "Plant %d beds", "level": 2, "n": 6, "per": 3, "most": 34, "go": "f0", "icon": "soil" }, { "stat": "make", "nb": "Lag %d varer", "en": "Make %d goods", "level": 2, "n": 3, "per": 6, "most": 16, "go": "w_pot", "icon": "w_pot" }, { "stat": "fill", "nb": "Fyll %d fellesskåler", "en": "Refill %d shared bowls", "level": 2, "n": 2, "per": 40, "most": 4, "go": "w_dish0", "icon": "w_dish" }, { "stat": "crate", "nb": "Fyll %d fergekasser", "en": "Fill %d ferry crates", "level": 10, "n": 2, "per": 20, "most": 6, "go": "ferry", "icon": "u_ferry" }, { "stat": "take", "nb": "Hent %d ting fra garn, kasser og kuber", "en": "Collect %d things from nets, boxes and hives", "level": 4, "n": 3, "per": 6, "most": 20, "go": "w_net", "icon": "w_net" }, { "stat": "dress", "nb": "Kle på %d dyr", "en": "Dress %d animals", "level": 10, "n": 1, "per": 30, "most": 3, "go": "shop:wear", "icon": "u_hanger" }, { "stat": "event", "nb": "Ordne opp i %d hendelse", "en": "Sort out %d surprise", "level": 3, "n": 1, "per": 200, "most": 1, "go": "event", "icon": "u_event" }, { "stat": "groom:tuck", "nb": "Bre pledd over %d som sover", "en": "Tuck in %d sleeping animals", "level": 5, "n": 1, "per": 20, "most": 4, "go": "sleeper", "icon": "g_blanket" }, { "stat": "groom:nails", "nb": "Klipp klørne på %d dyr", "en": "Trim the nails of %d animals", "level": 8, "n": 1, "per": 40, "most": 3, "go": "pet", "icon": "u_nails" }, { "stat": "groom:teeth", "nb": "Børst tennene på %d dyr", "en": "Brush the teeth of %d animals", "level": 9, "n": 1, "per": 40, "most": 3, "go": "teeth", "icon": "t_toothbrush" }, { "stat": "groom:exam", "nb": "Ta helsesjekk av %d dyr", "en": "Give %d animals a check-up", "level": 12, "n": 1, "per": 50, "most": 2, "go": "exam", "icon": "t_stetho" }, { "stat": "groom:pals", "nb": "La %d dyr leke sammen", "en": "Let %d animals play together", "level": 4, "n": 2, "per": 30, "most": 8, "go": "pals", "icon": "u_paw" }], "themes": [{ "nb": "Pakkemandag", "en": "Parcel Monday", "line_nb": "Pakker gir 25 % flere mynter", "line_en": "Parcels pay 25% more coins", "icon": "w_orders" }, { "nb": "Spatirsdag", "en": "Spa Tuesday", "line_nb": "Dobbel erfaring for bad, børsting og klipp", "line_en": "Double experience for baths, brushing and trims", "icon": "u_soap" }, { "nb": "Lekeonsdag", "en": "Playful Wednesday", "line_nb": "Dobbel erfaring for lek", "line_en": "Double experience for playing", "icon": "y_tennis" }, { "nb": "Fergetorsdag", "en": "Ferry Thursday", "line_nb": "Fergekasser gir 25 % flere mynter", "line_en": "Ferry crates pay 25% more coins", "icon": "u_ferry" }, { "nb": "Familiefredag", "en": "Family Friday", "line_nb": "Familier legger igjen 25 % mer", "line_en": "Families leave 25% more", "icon": "u_family" }, { "nb": "Kjøkkenlørdag", "en": "Kitchen Saturday", "line_nb": "Dobbel erfaring for det du henter i verkstedene", "line_en": "Double experience for what you collect in the workshops", "icon": "w_oven" }, { "nb": "Skattesøndag", "en": "Treasure Sunday", "line_nb": "Dobbel sjanse for planker, spiker og maling", "line_en": "Twice the chance of planks, nails and paint", "icon": "g_plank" }], "nest": { "level": 8, "needs": { "wool": 2, "oats": 4 }, "carry": 172800, "nurse": 172800, "rest": 1209600, "youngest": 12, "oldest": { "f": 96, "m": 144 }, "built": 16, "house": 8 }, "sex": "fm-fmfmfmfmf-mffmfmffm-mmfffmfmf-mffmfmf", "roster": { "dogs": ["mixed", "husky", "beagle", "labrador", "dachshund", "golden", "collie", "corgi", "dalmatian", "elkhound", "samoyed", "newfoundland", "frenchie", "greyhound", "cavalier", "westie", "shepherd", "setter", "boxer", "schnauzer", "poodle", "buhund", "rottweiler", "bernese", "stbernard", "pug", "chihuahua", "yorkie", "maltese", "pomeranian", "shiba", "akita", "lundehund", "doberman", "spaniel", "aussie", "papillon", "toller", "whippet", "keeshond"], "cats": ["housecat", "tuxedo", "siamese", "calico", "persian", "orange", "bengal", "black", "tortie", "ragdoll", "british", "russian", "scottish", "mainecoon", "burmese", "forestcat", "abyssinian", "birman", "somali", "turkish", "sphynx", "munchkin", "manx", "devon", "snowshoe", "chartreux", "siberian", "oriental"], "more": { "dogs": ["havanese", "staffie", "vizsla", "afghan", "jackrussell", "basenji", "shihtzu", "cairn", "boston", "leonberger", "bobtail", "sharpei", "pekingese", "bullterrier", "malinois", "weimaraner", "malamute", "lagotto", "pointer", "lapphund", "ridgeback", "springer", "basset", "scottie", "icelandic", "tatra", "bulldog", "sheltie", "greatdane", "airedale", "roughcollie", "wolfhound", "chowchow", "bloodhound", "dunker", "bichon"], "cats": ["pixiebob", "laperm", "selkirk", "bombay", "american", "singapura", "savannah", "cornish", "mau", "van", "curl", "lykoi", "exotic", "bobtail_cat", "korat", "cymric"] }, "like": { "bulldog": "frenchie", "boston": "frenchie", "greatdane": "doberman", "malinois": "shepherd", "weimaraner": "labrador", "vizsla": "labrador", "springer": "spaniel", "basset": "beagle", "bloodhound": "beagle", "jackrussell": "beagle", "bullterrier": "boxer", "staffie": "boxer", "malamute": "husky", "shihtzu": "maltese", "havanese": "maltese", "bichon": "poodle", "cairn": "westie", "scottie": "schnauzer", "airedale": "schnauzer", "sheltie": "collie", "roughcollie": "collie", "bobtail": "newfoundland", "afghan": "setter", "chowchow": "samoyed", "sharpei": "pug", "ridgeback": "labrador", "leonberger": "golden", "pointer": "dalmatian", "pekingese": "pomeranian", "basenji": "shiba", "wolfhound": "greyhound", "lagotto": "poodle", "lapphund": "buhund", "icelandic": "buhund", "dunker": "elkhound", "tatra": "samoyed", "singapura": "abyssinian", "bombay": "black", "cornish": "devon", "selkirk": "british", "laperm": "somali", "american": "housecat", "exotic": "british", "mau": "bengal", "savannah": "bengal", "korat": "russian", "van": "turkish", "bobtail_cat": "calico", "curl": "housecat", "lykoi": "black", "pixiebob": "housecat", "cymric": "manx" }, "recipes": { "labrador+poodle": "labradoodle", "golden+poodle": "goldendoodle", "poodle+spaniel": "cockapoo", "cavalier+poodle": "cavapoo", "maltese+poodle": "maltipoo", "beagle+pug": "puggle", "husky+pomeranian": "pomsky", "chihuahua+dachshund": "chiweenie", "corgi+husky": "horgi", "poodle+schnauzer": "schnoodle", "bernese+poodle": "bernedoodle", "maltese+yorkie": "morkie", "husky+shepherd": "shepsky", "corgi+labrador": "corgidor", "collie+labrador": "borador", "dalmatian+labrador": "dalmador", "aussie+poodle": "aussiedoodle", "beagle+cavalier": "beaglier", "persian+siamese": "himalayan", "burmese+siamese": "tonkinese", "burmese+persian": "burmilla", "abyssinian+siamese": "ocicat", "british+persian": "britishlong", "black+siamese": "havana", "siamese+turkish": "balinese", "bengal+housecat": "toyger", "forestcat+russian": "nebelung", "siamese+tuxedo": "snowshoe" } }, "clinic": { "borrow": { "brush": 30, "earlight": 60 }, "gear": { "thermo": { "nb": "Termometer", "en": "Thermometer", "level": 4, "price": 90, "gems": 0, "line_nb": "Viser om noen har feber.", "line_en": "Shows if somebody has a fever." }, "tweezers": { "nb": "Pinsett", "en": "Tweezers", "level": 4, "price": 80, "gems": 0, "line_nb": "Får ut torner og flått.", "line_en": "Gets thorns and ticks out." }, "brush": { "nb": "Tannbørste", "en": "Toothbrush", "level": 6, "price": 120, "gems": 0, "line_nb": "Børster bort tannstein.", "line_en": "Brushes tartar away." }, "earlight": { "nb": "Ørelys", "en": "Ear light", "level": 8, "price": 260, "gems": 0, "line_nb": "Ser inn i ørene før du renser dem.", "line_en": "Looks into the ears before you clean them." }, "stetho": { "nb": "Stetoskop", "en": "Stethoscope", "level": 10, "price": 440, "gems": 0, "line_nb": "Åpner den store helsesjekken.", "line_en": "Opens the full check-up." }, "sonic": { "nb": "Elektrisk tannbørste", "en": "Sonic toothbrush", "level": 22, "price": 3900, "gems": 0, "line_nb": "Børster dobbelt så fort, og tannsteinen kommer saktere tilbake.", "line_en": "Brushes twice as fast, and tartar comes back more slowly." }, "microscope": { "nb": "Mikroskop", "en": "Microscope", "level": 30, "price": 9800, "gems": 0, "line_nb": "En helsesjekk varer dobbelt så lenge.", "line_en": "A check-up lasts twice as long." }, "healinglamp": { "nb": "Varmelampe", "en": "Healing lamp", "level": 38, "price": 18000, "gems": 0, "line_nb": "Sår og vond pote blir bra på halve tiden.", "line_en": "Cuts and sore paws heal in half the time." }, "xray": { "nb": "Røntgenapparat", "en": "X-ray machine", "level": 50, "price": 38000, "gems": 0, "line_nb": "Finner ting tidlig, så det skjer sjeldnere noe.", "line_en": "Finds things early, so less goes wrong." } }, "stock": { "dose": { "nb": "Vaksinedose", "en": "Vaccine dose", "level": 1, "price": 28 }, "cream": { "nb": "Sårsalve", "en": "Healing cream", "level": 4, "price": 16 }, "bandage": { "nb": "Bandasje", "en": "Bandage", "level": 4, "price": 14 }, "medicine": { "nb": "Medisin", "en": "Medicine", "level": 4, "price": 26 }, "icepack": { "nb": "Kuldepose", "en": "Cold pack", "level": 4, "price": 12 }, "paste": { "nb": "Tannkrem", "en": "Toothpaste", "level": 6, "price": 9 }, "drops": { "nb": "Øre- og øyedråper", "en": "Ear and eye drops", "level": 8, "price": 12 }, "wormtab": { "nb": "Ormekur", "en": "Worm and flea tablet", "level": 10, "price": 24 } }, "first": { "gear": ["thermo", "tweezers"], "stock": { "dose": 6, "cream": 2, "bandage": 2, "medicine": 1, "icepack": 1 } }, "hurts": [{ "id": "thorn", "nb": "Torn i poten", "en": "Thorn in the paw", "line_nb": "har tråkket på en torn og halter.", "line_en": "stepped on a thorn and is limping.", "who": "any", "when": "sua", "spot": "paw", "rest": 3, "weight": 3, "steps": [["tweezers", ""], ["cream", "cream"], ["wrap", "bandage"]] }, { "id": "shell", "nb": "Skar seg på et skjell", "en": "Cut on a sea shell", "line_nb": "skar poten på et skarpt skjell i fjæra.", "line_en": "cut a paw on a sharp shell by the shore.", "who": "any", "when": "wsua", "spot": "paw", "rest": 4, "weight": 2, "steps": [["clean", ""], ["cream", "cream"], ["wrap", "bandage"]] }, { "id": "tick", "nb": "Flått bak øret", "en": "Tick behind the ear", "line_nb": "har fått en flått bak øret.", "line_en": "has a tick behind the ear.", "who": "any", "when": "su", "spot": "ear", "rest": 0, "weight": 2, "steps": [["tweezers", ""], ["cream", "cream"]] }, { "id": "sting", "nb": "Bistikk på snuten", "en": "Bee sting on the nose", "line_nb": "stakk snuten i en blomst med en bie i.", "line_en": "put its nose in a flower with a bee inside.", "who": "any", "when": "su", "spot": "nose", "rest": 1, "weight": 2, "steps": [["tweezers", ""], ["ice", "icepack"]] }, { "id": "tummy", "nb": "Vondt i magen", "en": "Upset tummy", "line_nb": "har spist noe rart og vil helst ligge.", "line_en": "ate something odd and would rather lie down.", "who": "any", "when": "wsua", "spot": "belly", "rest": 4, "weight": 3, "steps": [["thermo", ""], ["pill", "medicine"], ["feel", ""]] }, { "id": "fever", "nb": "Feber", "en": "Fever", "line_nb": "er varm og slapp. Ta temperaturen.", "line_en": "is warm and limp. Take its temperature.", "who": "any", "when": "wsua", "spot": "head", "rest": 6, "weight": 2, "steps": [["thermo", ""], ["pill", "medicine"], ["ice", "icepack"], ["thermo", ""]] }, { "id": "sprain", "nb": "Vridd pote", "en": "Sprained paw", "line_nb": "landet skjevt i leken og løfter på poten.", "line_en": "landed badly while playing and holds up a paw.", "who": "any", "when": "wsua", "spot": "paw", "rest": 6, "weight": 2, "steps": [["feel", ""], ["ice", "icepack"], ["wrap", "bandage"]] }, { "id": "eye", "nb": "Sand i øyet", "en": "Sand in the eye", "line_nb": "fikk sand i øyet og blunker hele tiden.", "line_en": "got sand in one eye and keeps blinking.", "who": "any", "when": "sua", "spot": "eye", "rest": 1, "weight": 2, "steps": [["clean", ""], ["drops", "drops"]] }, { "id": "snowball", "nb": "Snøklumper under potene", "en": "Snow clumps under the paws", "line_nb": "har snøklumper mellom tærne.", "line_en": "has clumps of snow between its toes.", "who": "any", "when": "w", "spot": "paw", "rest": 1, "weight": 3, "steps": [["towel", ""], ["cream", "cream"]] }, { "id": "claw", "nb": "Knekt klo", "en": "Broken claw", "line_nb": "har knekt en klo i løpingen.", "line_en": "broke a claw while running.", "who": "any", "when": "wsua", "spot": "paw", "rest": 3, "weight": 2, "steps": [["clean", ""], ["wrap", "bandage"]] }] }, "workers": [{ "nb": "Leif snekker", "en": "Leo the carpenter", "level": 1, "price": 0, "gems": 0, "job": "build", "most": 0, "wage": 0, "line_nb": "Bygger sammen med deg.", "line_en": "Builds together with you." }, { "nb": "Tuva", "en": "Tessa", "level": 2, "price": 0, "gems": 0, "job": "water", "most": 3, "wage": 0, "line_nb": "Fyller vannskåler som er halvtomme.", "line_en": "Fills water bowls that are half empty." }, { "nb": "Olav", "en": "Oliver", "level": 10, "price": 9000, "gems": 0, "job": "garden", "most": 6, "wage": 3, "line_nb": "Høster det som er modent. Du sår.", "line_en": "Picks what is ripe. You do the planting." }, { "nb": "Minh", "en": "Minh", "level": 22, "price": 75000, "gems": 0, "job": "food", "most": 3, "wage": 4, "line_nb": "Fyller tomme matskåler fra lageret ditt.", "line_en": "Fills empty food bowls from your storage." }, { "nb": "Selma", "en": "Selma", "level": 12, "price": 0, "gems": 900, "job": "brush", "most": 5, "wage": 4, "line_nb": "Børster dem med mest floker. Du bader og klipper.", "line_en": "Brushes the most tangled coats. You do baths and trims." }, { "nb": "Magne", "en": "Magnus", "level": 20, "price": 0, "gems": 1800, "job": "barn", "most": 5, "wage": 5, "line_nb": "Henter egg, ull og melk. Du lager maten.", "line_en": "Collects eggs, wool and milk. You do the cooking." }, { "nb": "Aisha", "en": "Aisha", "level": 30, "price": 0, "gems": 3500, "job": "families", "most": 3, "wage": 5, "line_nb": "Ringer familier, så neste besøk kommer før. Du velger hjemmet.", "line_en": "Calls families, so the next visit comes sooner. You choose the home." }], "room": [[1, 3], [5, 5], [8, 7], [10, 10], [14, 12], [20, 16], [30, 20], [39, 24], [48, 28], [64, 32], [85, 36], [110, 40]], "homes": { "doghouse": ["dog", 1], "doghouse2": ["dog", 1], "doghouse3": ["dog", 1], "doghouse4": ["dog", 1], "doghouse5": ["dog", 1], "kennels": ["dog", 3], "puppypen": ["dog", 2], "cloverden": ["dog", 2], "dogcastle": ["dog", 3], "xmaskennel": ["dog", 1], "spookhouse": ["dog", 1], "cathouse": ["cat", 1], "catio": ["cat", 2], "catgarden": ["cat", 2], "catcastle": ["cat", 3], "gingerhouse": ["cat", 1], "treehouse": ["any", 2], "bunnyhouse": ["any", 1], "petkennel": ["any", 1], "rampkennel": ["dog", 1], "logden": ["dog", 1], "railkennel": ["dog", 2], "igloo": ["dog", 1], "dogvilla": ["dog", 3], "shepherdwagon": ["dog", 2], "hillden": ["dog", 3], "teapothouse": ["cat", 1], "cattower": ["cat", 2], "catpagoda": ["cat", 3] }, "arrivals": { "most": 3, "soon": 3600, "late": 14400, "first": 4, "trip": { "level": 5, "time": 2700, "base": 40, "each": 12 } }, "house": [{ "level": 1, "cost": 0, "time": 0, "nb": "Bryggehuset", "en": "Pier house" }, { "level": 4, "cost": 600, "time": 900, "nb": "Det lyse mottaket", "en": "Bright reception" }, { "level": 9, "cost": 2600, "time": 7200, "nb": "Hjemmekoselig dyresenter", "en": "Cozy shelter" }, { "level": 16, "cost": 9000, "time": 21600, "nb": "Stort dyresenter", "en": "Large shelter" }, { "level": 24, "cost": 26000, "time": 57600, "nb": "Potegården", "en": "Paw manor" }, { "level": 33, "cost": 62000, "time": 129600, "nb": "Glassverandaen", "en": "Glass veranda" }, { "level": 42, "cost": 120000, "time": 216000, "nb": "Tårnhuset", "en": "Tower house" }, { "level": 52, "cost": 210000, "time": 345600, "nb": "Dyrehotellet", "en": "Pet hotel" }, { "level": 64, "cost": 360000, "time": 518400, "nb": "Poteslottet", "en": "Palace of paws" }, { "level": 78, "cost": 600000, "time": 777600, "nb": "Gullpoteslottet", "en": "Golden palace of paws" }, { "level": 94, "cost": 950000, "time": 1036800, "nb": "Regnbuehotellet", "en": "Rainbow pet hotel" }, { "level": 110, "cost": 1500000, "time": 1209600, "nb": "Drømmesenteret", "en": "Dream shelter" }], "hqfor": [8, 16, 24, 32, 40, 50], "packs": [{ "id": "handful", "nb": "En neve diamanter", "en": "Handful of diamonds", "gems": 80, "sku": "no.potehavn.gems80", "nok": 19 }, { "id": "bag", "nb": "En pose diamanter", "en": "Bag of diamonds", "gems": 250, "sku": "no.potehavn.gems250", "nok": 55 }, { "id": "chest", "nb": "En kiste diamanter", "en": "Chest of diamonds", "gems": 700, "sku": "no.potehavn.gems700", "nok": 139 }, { "id": "barrel", "nb": "En tønne diamanter", "en": "Barrel of diamonds", "gems": 1600, "sku": "no.potehavn.gems1600", "nok": 279 }, { "id": "boat", "nb": "En båtlast diamanter", "en": "Boatload of diamonds", "gems": 4500, "sku": "no.potehavn.gems4500", "nok": 699 }, { "id": "vault", "nb": "Fjordens skatt", "en": "Treasure of the fjord", "gems": 10000, "sku": "no.potehavn.gems10000", "nok": 1399 }], "names": ["Benny", "Luna", "Percy", "Molly", "Tuff", "Bella", "Simba", "Nala", "Muffin", "Nelly", "Misty", "Monty", "Balto", "Fia", "Rufus", "Kiwi", "Mango", "Pepper", "Coco", "Oscar", "Leo", "Ella", "Max", "Daisy", "Milo", "Willow", "Ziggy", "Olive", "Biscuit", "Maple", "Hugo", "Poppy", "Theo", "Hazel", "Otto", "Pippin", "Juno", "Ruby", "Archie", "Clover", "Teddy", "Ivy", "Rocky", "Honey", "Finn", "Smokey", "Lily", "Bruno"], "bowls": { "food": { "cap": 12, "most": 8, "price": 60 }, "water": { "cap": 20, "most": 6, "price": 40 } }, "feasts": { "newyear": { "nb": "Nyttår", "en": "New Year", "hi_nb": "Godt nytt år!", "hi_en": "Happy New Year!", "colors": ["4a5fd0", "ffd84a", "c9d4ff", "f59ab5"] }, "valentine": { "nb": "Vennedagene", "en": "Friendship days", "hi_nb": "Hvem er du glad i?", "hi_en": "Who do you love?", "colors": ["f0567a", "ffd3de", "ff9ab5", "ffffff"] }, "lunar": { "nb": "Månenyttår", "en": "Lunar New Year", "hi_nb": "Lykke og god helse!", "hi_en": "Luck and good health!", "colors": ["e0342c", "ffcf3f", "ff7a4a", "ffe9a8"] }, "easter": { "nb": "Påske", "en": "Easter", "hi_nb": "God påske!", "hi_en": "Happy Easter!", "colors": ["ffd84a", "b9a0e8", "8fd6a0", "ffb7d8"] }, "may": { "nb": "17. mai-uka", "en": "Spring parade", "hi_nb": "Hurra for våren!", "hi_en": "Hooray for spring!", "colors": ["d8303c", "ffffff", "2f5fb0", "ffd84a"] }, "midsummer": { "nb": "Midtsommer", "en": "Midsummer", "hi_nb": "God midtsommer!", "hi_en": "Happy midsummer!", "colors": ["7cc242", "ffd84a", "ff9a4a", "8fd4f5"] }, "animals": { "nb": "Dyrenes uke", "en": "World Animal Week", "hi_nb": "Alle dyr fortjener et hjem", "hi_en": "Every animal deserves a home", "colors": ["ff8a3d", "3d8c93", "ffd84a", "e8505b"] }, "halloween": { "nb": "Halloween", "en": "Halloween", "hi_nb": "Bø!", "hi_en": "Boo!", "colors": ["f5862c", "5a3f8a", "8fd04a", "ffd84a"] }, "harvest": { "nb": "Høsttakk", "en": "Harvest feast", "hi_nb": "Takk for maten!", "hi_en": "Thank you for the harvest!", "colors": ["d8742c", "f2b13a", "a83a3a", "8f9a3a"] }, "christmas": { "nb": "Jul", "en": "Christmas", "hi_nb": "God jul!", "hi_en": "Merry Christmas!", "colors": ["d8303c", "2f8a4a", "ffd84a", "ffffff"] } }, "lunar": [20501, 20855, 21209, 21593, 21948, 22302, 22686, 23041, 23425, 23779, 24133, 24517, 24871, 25225, 25609], "top": 120 };
// Growing up, naps, litters and what makes each day different: tasks of the day, the find of the day and events
// with a choice. Same rule as everywhere: looking never changes what happens next.
var DAY = 86400;
// Little ones grow a month a day. Grown animals age a week a day, so a favourite stays for a long time.
var growing = 30, living = 7, yearLong = 365 * DAY;
// Nobody grows older than this. The game never tells of an animal's death.
var oldest = { dog: 15 * yearLong, cat: 19 * yearLong };
function lifeClock(c, now) {
    var old = c.since - c.birth;
    var passed = Math.max(0, now - c.since), small = Math.min(passed, Math.max(0, yearLong - old) / growing);
    old += small * growing + (passed - small) * living;
    return (c.birth +
        Math.floor(Math.min(old, oldest[feline(c.caseNo) ? "cat" : "dog"])));
}
function sexOf(c) {
    if (c.born)
        return c.born.sex;
    var x = lifeData.sex.charAt(c.caseNo % 40);
    return x === "-" ? "f" : x;
}
// The same order as client/domain/appearance.gd, so the rules know who is who.
function breedOf(s, c) {
    if (c.born)
        return c.born.b;
    var cat = feline(c.caseNo), list = breedLine(cat, c.caseNo < s.breedFrom ? 0 : c.caseNo < s.wideFrom ? 1 : 2), at = (cat ? [1, 2, 5, 7, 9] : [0, 3, 4, 6, 8]).indexOf(c.caseNo % 10);
    return list[(Math.floor(c.caseNo / 10) * 5 + Math.max(0, at)) % list.length];
}
// An animal keeps the list that was in use when it came: 0 is the first one, 1 has eight more breeds, 2 has them all.
function breedLine(cat, era) {
    var all = cat ? lifeData.roster.cats : lifeData.roster.dogs, old = all.slice(0, -4);
    if (!era)
        return old;
    var order = all.slice(0, 20).concat(all.slice(-4), all.slice(20, -4));
    if (era === 1)
        return order;
    var rest = order.slice(20), more = cat ? lifeData.roster.more.cats : lifeData.roster.more.dogs, out = order.slice(0, 20);
    more.forEach(function (b, i) {
        out.push(b);
        if (i % 2 && rest.length)
            out.push(rest.shift());
    });
    return out.concat(rest);
}
// The same save for an app that has no drawing of the newest breeds.
function olderBreeds(s) {
    var like = function (b) { return lifeData.roster.like[b] || b; }, one = function (x) { return (x && x.b ? __assign(__assign(__assign({}, x), { b: like(x.b) }), (x.mix ? { mix: x.mix.map(like) } : {})) : x); };
    return __assign(__assign(__assign(__assign(__assign(__assign({}, s), (s.born ? { born: one(s.born) } : {})), (s.residents ? { residents: s.residents.map(function (c) { return (c.born ? __assign(__assign({}, c), { born: one(c.born) }) : c); }) } : {})), (s.album ? { album: s.album.map(function (c) { return (c && c.born ? __assign(__assign({}, c), { born: one(c.born) }) : c); }) } : {})), (s.nests
        ? { nests: s.nests.map(function (n) { return (__assign(__assign(__assign({}, n), { mom: one(n.mom), dad: one(n.dad) }), (n.pups ? { pups: n.pups.map(one) } : {}))); }) }
        : {})), (s.mates ? { mates: __assign(__assign({}, s.mates), { list: s.mates.list.map(one) }) } : {}));
}
// ------------------------------------------------------------------ naps
var napLong = 2700;
function napSlot(now) {
    return Math.floor(now / napLong);
}
// Dogs sleep about half the day, cats more, the youngest and the oldest most of all. Nights are quiet.
function sleepy(s, c, slot) {
    if (c.woke === slot)
        return false;
    var hour = ((((slot * napLong + (s.tz || 0) * 60) % DAY) + DAY) % DAY) / HOUR, stage = c.age ? c.age.stage : 1, day = [0.4, 0.14, 0.2, 0.36][stage] + (feline(c.caseNo) ? 0.1 : 0);
    return (dice(s, "nap", c.caseNo, slot) <
        (hour >= 22 || hour < 6 ? 0.85 : day) + (c.life.energy < 20 ? 0.3 : 0));
}
// When the nap ends, or 0 for someone who is awake.
function napOf(s, c, now) {
    var slot = napSlot(now);
    if (!sleepy(s, c, slot))
        return 0;
    for (var i = 0; i < 12 && sleepy(s, c, slot + 1); i++)
        slot++;
    return (slot + 1) * napLong;
}
// ------------------------------------------------------------------ litters
function nestRoom(s) {
    return (1 +
        (s.built[lifeData.nest.built] ? 1 : 0) +
        ((s.house || 1) >= lifeData.nest.house ? 1 : 0));
}
// Why someone cannot have a litter now, or "". The same advice a vet would give.
function nestBar(s, c, now) {
    var n = lifeData.nest, months = c.age ? c.age.months : 0;
    if (heads(c.caseNo) > 1)
        return "PAIR";
    if (c.caseNo % 10 === 3)
        return "OWNER";
    if (months < n.youngest)
        return "YOUNG";
    if (months >= n.oldest[sexOf(c)])
        return "OLD";
    if (s.nests.some(function (x) { return x.mom.id === c.caseNo || x.dad.id === c.caseNo; }))
        return "NESTING";
    if (c.rested > now)
        return "RESTING";
    if (!c.vet || !c.life || !c.life.shots || !groomed(c))
        return "CARE";
    return "";
}
function kin(a, b) {
    var of = function (x) { return (x.born ? x.born.kin : []); };
    return (of(a).indexOf(b.caseNo) >= 0 ||
        of(b).indexOf(a.caseNo) >= 0 ||
        of(a).some(function (k) { return typeof k === "number" && of(b).indexOf(k) >= 0; }));
}
// Two with folded ears, no tail or very short legs should not have young together.
var never = ["scottish", "manx", "munchkin"];
function advised(a, b) {
    return a !== b || never.indexOf(a) < 0;
}
function recipe(a, b) {
    var k = [a, b].sort().join("+");
    return has(lifeData.roster.recipes, k) ? lifeData.roster.recipes[k] : "";
}
// Four well-behaved guests from the village stop by each day. Now and then just the one you were hoping for.
function mates(s, now) {
    var day = Math.floor(now / DAY);
    if (s.mates && s.mates.day === day)
        return;
    var list = [];
    for (var i = 0; i < 4; i++) {
        var cat = i > 1, sex = i % 2 ? "f" : "m", kinds = breedLine(cat, 2), wanted_1 = [];
        for (var _i = 0, _a = s.residents || []; _i < _a.length; _i++) {
            var c = _a[_i];
            if (!c.partner &&
                feline(c.caseNo) === cat &&
                sexOf(c) !== sex &&
                ["PAIR", "OWNER", "YOUNG", "OLD"].indexOf(nestBar(s, c, now)) < 0) {
                var b = breedOf(s, c);
                for (var k in lifeData.roster.recipes) {
                    var p = k.split("+"), other = p[0] === b ? p[1] : p[1] === b ? p[0] : "";
                    if (other && !has(s.mixes, lifeData.roster.recipes[k]))
                        wanted_1.push(other);
                }
            }
        }
        var from = wanted_1.length && dice(s, "hoped", day, i) < 0.6 ? wanted_1 : kinds;
        list.push({
            b: from[Math.floor(dice(s, "mate", day, i) * from.length)],
            cat: cat,
            sex: sex,
            name: freshName(s, dice(s, "matename", day, i)),
        });
    }
    s.mates = { day: day, list: list };
}
function someone(s, c) {
    return { id: c.caseNo, b: breedOf(s, c), name: c.life.name };
}
function newNest(s, cat, mom, dad, due) {
    s.nestNo = (s.nestNo || 0) + 1;
    var room = cribs(s, cat);
    if (!room)
        throw Error("CRIBS");
    s.nests.push({
        no: s.nestNo,
        cat: cat,
        mom: mom,
        dad: dad,
        due: due,
        room: room,
    });
}
function litter(s, x) {
    var d = function (k, i) { return dice(s, "pup", k, x.no, i); }, r = d("many", 0), 
    // Never more than there are places kept for.
    many = Math.min(r < 0.25 ? 1 : r < 0.75 ? 2 : 3, x.room || 1), a = x.mom.b, b = x.dad.b, special = recipe(a, b), list = [];
    for (var i = 0; i < many; i++) {
        var looks = d("looks", i), cross = special && looks < 0.6, own = d("side", i) < 0.5 ? a : b;
        list.push({
            b: cross ? special : own,
            // Both parents, when the little one is a bit of each.
            mix: cross || a === b ? [] : [a, b],
            coat: Math.floor(d("coat", i) * 5),
            // With the first number: any of the colours the breed has.
            tint: Math.floor(d("tint", i) * 12),
            sex: d("sex", i) < 0.5 ? "f" : "m",
            name: freshName(s, d("name", i)),
        });
    }
    var _loop_2 = function (i) {
        while (list.slice(0, i).some(function (p) { return p.name === list[i].name; }))
            list[i].name =
                lifeData.names[(lifeData.names.indexOf(list[i].name) + 7) % lifeData.names.length];
    };
    // Brothers and sisters get names of their own.
    for (var i = 1; i < list.length; i++) {
        _loop_2(i);
    }
    return list;
}
// Those who like each other well enough for a surprise.
function sweethearts(s, now) {
    if (s.calm || s.nests.length >= nestRoom(s))
        return null;
    var all = housemates(s).filter(function (c) { return !nestBar(s, c, now); });
    for (var _i = 0, all_4 = all; _i < all_4.length; _i++) {
        var a = all_4[_i];
        for (var _a = 0, all_5 = all; _a < all_5.length; _a++) {
            var b = all_5[_a];
            if (sexOf(a) === "f" &&
                sexOf(b) === "m" &&
                feline(a.caseNo) === feline(b.caseNo) &&
                cribs(s, feline(a.caseNo)) > 0 &&
                !kin(a, b) &&
                advised(breedOf(s, a), breedOf(s, b)))
                return [a, b];
        }
    }
    return null;
}
function startLitter(s, a, b, due, now) {
    newNest(s, feline(a.caseNo), someone(s, a), someone(s, b), due);
    a.rested = now + lifeData.nest.rest;
}
// Eight weeks old: every little one gets a place of its own and can find a family like anyone else.
function moveOut(s, x, now) {
    var some = 0;
    var _loop_3 = function (p) {
        var id = 100000 + 10 * (s.kidNo || 0) + (x.cat ? 5 : 0);
        // Their places are kept. If a house has been put away since, they simply stay with their mother.
        if (!fits(s, id, x))
            return "break";
        s.kidNo = (s.kidNo || 0) + 1;
        if (!s.residents)
            s.residents = [];
        var c = {
            animal: s.animal.split("/")[0] + "/" + id,
            caseNo: id,
            step: 10,
            choice: "",
            clues: [],
            needs: [84, 78, 80, 75, 75, 60],
            owner: true,
            vet: true,
            plan: false,
            offered: false,
            asked: false,
            exam: now,
            paid: 0,
            count: 1,
            care: "bed",
            food: "bowl",
            home: 0,
            until: 0,
            round: 0,
            next: now,
            partner: false,
            tended: now,
            evaluated: now,
            birth: x.due,
            since: x.due,
            traits: [0, 1, 2, 3, 4].map(function (i) {
                return Math.floor(dice(s, "trait", id, i) * 100);
            }),
            born: {
                b: p.b,
                mix: p.mix,
                coat: p.coat,
                tint: p.tint || 0,
                sex: p.sex,
                kin: [x.mom.id, x.dad.id],
            },
            small: true,
        };
        c.life = newLife(s, id, now);
        c.life.name = p.name;
        c.life.coat = 90;
        s.residents.push(c);
        x.pups.splice(x.pups.indexOf(p), 1);
        some++;
    };
    for (var _i = 0, _a = x.pups.slice(); _i < _a.length; _i++) {
        var p = _a[_i];
        var state_1 = _loop_3(p);
        if (state_1 === "break")
            break;
    }
    if (!some)
        throw Error("FULL");
    if (!x.pups.length)
        s.nests.splice(s.nests.indexOf(x), 1);
}
// ------------------------------------------------------------------ what changes from day to day
function themed(s, n) {
    return s.theme === n && level(s.xp) >= 3;
}
function taskSize(t, lvl) {
    return Math.min(t.most, t.n + Math.floor((lvl - t.level) / t.per));
}
// How much of a task could be done this very minute. Nobody gets a task they have to wait hours for.
function taskRoom(s, stat, lvl, now) {
    var all = housemates(s), f = s.farm, some = function (ok) { return all.filter(ok).length; };
    switch (stat) {
        case "groom:comb":
            return some(function (c) { return !c.life.combed || now - c.life.combed >= 4 * HOUR; });
        case "groom:bath":
            return some(function (c) { return c.life.coat < 70; });
        case "groom:play":
            return some(function (c) { return c.life.energy >= 25; });
        case "groom:feed":
            return some(function (c) { return c.life.food < 85 || c.life.water < 85; });
        case "groom:nails":
            return some(function (c) { return c.life.nails >= 30; });
        case "groom:teeth":
            return some(function (c) { return c.life.health && c.life.health.teeth >= 30; });
        case "groom:exam":
            return s.clinic && s.clinic.gear.stetho && s.clinic.gear.thermo
                ? some(function (c) { return c.life.health && !(c.life.health.exam && now - c.life.health.exam < passes(s)); })
                : 0;
        case "groom:pals":
            return all.length > 1 ? some(function (c) { return c.life.energy >= 25; }) : 0;
        case "groom:tuck":
            return some(function (c) { return c.nap && c.tucked !== c.nap; });
        case "care":
            return some(function (c) { return c.wish && c.wish.at <= now; });
        case "dress":
            return Object.keys(s.closet).length ? all.length : 0;
        case "ticket":
            return f.tickets.filter(function (t) { return t.want; }).length;
        case "guest":
            return f.guests.length;
        case "crate":
            return f.ferry && f.ferry.crates && f.ferry.leave > now
                ? f.ferry.crates.filter(function (c) { return !c.done; }).length
                : 0;
        case "take":
            return Object.keys(f.posts)
                .filter(function (k) { return goodsData.posts[k].gives; })
                .reduce(function (n, k) { return n + givesOf(k, f.posts[k]); }, 0);
        case "fill":
            return Object.keys(s.bowls).filter(function (k) { return s.bowls[k].n < lifeData.bowls[s.bowls[k].k].cap; }).length;
        case "event":
            return s.event && s.event.until > now + HOUR ? 1 : 0;
    }
    // Beds and workshops are always there.
    return stat === "sow" ? f.beds.length : 99;
}
// Round 16. An app from before has no words for these; the nearest of the old ones stands in on that screen.
var newTasks = { "groom:teeth": "groom:nails", "groom:exam": "groom:comb", "groom:pals": "groom:play" };
function olderTasks(s) {
    var of = function (stat) { return lifeData.today.map(function (t) { return t.stat; }).indexOf(stat); }, one = function (t) {
        var task = t && t.i >= 0 ? lifeData.today[t.i] : null;
        return task && newTasks[task.stat] ? __assign(__assign({}, t), { i: of(newTasks[task.stat]) }) : t;
    };
    return __assign(__assign(__assign({}, s), (s.today ? { today: __assign(__assign({}, s.today), { list: s.today.list.map(one) }) } : {})), (s.quick ? { quick: s.quick.map(one) } : {}));
}
// Different ones, and other ones than last time as long as there is a choice.
function writeTasks(s, many, avoid, share, now) {
    var tag = [];
    for (var _i = 5; _i < arguments.length; _i++) {
        tag[_i - 5] = arguments[_i];
    }
    var lvl = level(s.xp), all = [];
    lifeData.today.forEach(function (t, i) {
        var room = t.level <= lvl && (newApp(s) || !newTasks[t.stat]) ? taskRoom(s, t.stat, lvl, now) : 0;
        if (room)
            all.push({
                i: i,
                n: Math.max(1, Math.min(Math.ceil(taskSize(t, lvl) * share), share < 1 ? room : 3 * room)),
            });
    });
    var fresh = all.filter(function (t) { return avoid.indexOf(t.i) < 0; }), pool = fresh.length >= many ? fresh : all, list = [];
    for (var k = 0; k < many && pool.length; k++) {
        var t = pool.splice(Math.floor(dice.apply(void 0, __spreadArray(__spreadArray([s], tag, false), [k], false)) * pool.length), 1)[0];
        t.from = goalStat(s, lifeData.today[t.i].stat);
        t.got = 0;
        t.done = false;
        list.push(t);
    }
    return list;
}
var quickWait = 1200;
function days(s, now) {
    var day = Math.floor(now / DAY), lvl = level(s.xp);
    s.theme = (day + 3) % 7;
    if (!s.today || s.today.day !== day)
        s.today = {
            day: day,
            list: writeTasks(s, 4, s.today ? s.today.list.map(function (t) { return t.i; }) : [], 1, now, "today", day),
            coins: 20 + 8 * lvl,
            xp: Math.round(10 + 1.5 * lvl),
        };
    // Three small ones at any hour. A new one takes the place of a finished one after twenty minutes.
    if (!s.quick)
        s.quick = [0, 1, 2].map(function (i) { return ({ i: -1, no: i, at: now }); });
    s.quick.forEach(function (q, k) {
        if (q.i >= 0 || q.at > now)
            return;
        var busy = s.quick
            .map(function (o) { return o.i; })
            .concat(s.today.list.filter(function (t) { return !t.done; }).map(function (t) { return t.i; }))
            .concat(q.last === undefined ? [] : [q.last]), t = writeTasks(s, 1, busy, 0.5, now, "quick", k, q.no)[0];
        if (!t)
            return;
        s.quick[k] = {
            i: t.i,
            n: t.n,
            from: t.from,
            got: 0,
            no: q.no + 3,
            at: now,
            coins: 8 + 3 * lvl,
            xp: Math.round(4 + 0.4 * lvl),
        };
    });
    for (var _i = 0, _a = s.today.list.concat(s.quick.filter(function (q) { return q.i >= 0; })); _i < _a.length; _i++) {
        var t = _a[_i];
        t.got = Math.min(t.n, goalStat(s, lifeData.today[t.i].stat) - t.from);
    }
    // One of the animals has found something. It keeps until the player looks, and waits a day at a time.
    var all = housemates(s);
    if (s.dug === day || !all.length)
        delete s.find;
    else if (!s.find ||
        s.find.day !== day ||
        !all.some(function (c) { return c.caseNo === s.find.who; }))
        s.find = {
            day: day,
            who: all[Math.floor(dice(s, "finder", day) * all.length)].caseNo,
        };
}
function nursery(s, now) {
    if (!s.nests)
        s.nests = [];
    if (!s.mixes)
        s.mixes = {};
    mates(s, now);
    for (var _i = 0, _a = s.nests; _i < _a.length; _i++) {
        var x = _a[_i];
        if (!x.pups && !x.room)
            x.room = Math.max(1, cribs(s, x.cat));
    }
    for (var _b = 0, _c = s.nests; _b < _c.length; _b++) {
        var x = _c[_b];
        if (!x.pups && x.due <= now) {
            x.pups = litter(s, x);
            x.out = x.due + lifeData.nest.nurse;
        }
    }
    // Whoever has moved in leaves a copy on the examination table until the next one arrives. It must not grow up twice.
    var here = s.step < 14 ? [s] : [];
    for (var _d = 0, _e = here.concat(s.residents || []); _d < _e.length; _d++) {
        var c = _e[_d];
        if (!c.life)
            continue;
        var small = c.age.months < 12;
        if (small)
            c.small = true;
        else if (c.small) {
            delete c.small;
            count(s, "grown");
            award(s, 12 + level(s.xp));
        }
        c.sex = sexOf(c);
        c.nap = c === s || c.partner ? 0 : napOf(s, c, now);
        if (c.nap)
            c.asks = c.asks.filter(function (k) { return k !== "zoom" && k !== "extra"; });
        if (c !== s)
            c.bar = c.partner ? "OWNER" : nestBar(s, c, now);
    }
    s.nestRoom = nestRoom(s);
}
// Finished by caring for the animals, so it is checked after every action.
function eventDone(s, now) {
    if (!s.event)
        return;
    var how = eventOf(s.event.id).how.split(":");
    if (how[0] !== "do")
        return;
    var n = Number(how.pop()), got = goalStat(s, how.slice(1).join(":")) - s.event.from;
    s.event.left = Math.max(0, n - got);
    if (got >= n)
        closeEvent(s, now, true);
}
function dayAction(s, a, now) {
    var p = a.split(":"), lvl = level(s.xp), nest = function () {
        for (var _i = 0, _a = s.nests; _i < _a.length; _i++) {
            var x = _a[_i];
            if (x.no === Number(p[1]))
                return x;
        }
        throw Error("ACTION");
    };
    switch (p[0]) {
        case "pair": {
            if (lvl < lifeData.nest.level)
                throw Error("LOCKED");
            if (s.nests.length >= nestRoom(s))
                throw Error("NESTS");
            var c = resident(s, p[1]), why = c.partner ? "OWNER" : nestBar(s, c, now);
            if (why)
                throw Error(why);
            var other = void 0, them = null;
            if (/^m[0-9]$/.test(p[2])) {
                var m = s.mates.list[Number(p[2].slice(1))];
                if (!m)
                    throw Error("ACTION");
                if (m.cat !== feline(c.caseNo) || m.sex === sexOf(c))
                    throw Error("MATCH");
                other = { id: "m" + s.mates.day + p[2], b: m.b, name: m.name };
            }
            else {
                them = resident(s, p[2]);
                var no = them.partner ? "OWNER" : nestBar(s, them, now);
                if (no)
                    throw Error(no);
                if (feline(them.caseNo) !== feline(c.caseNo) ||
                    sexOf(them) === sexOf(c))
                    throw Error("MATCH");
                if (kin(c, them))
                    throw Error("KIN");
                other = someone(s, them);
            }
            var mine = someone(s, c);
            if (!advised(mine.b, other.b))
                throw Error("ADVICE");
            if (!cribs(s, feline(c.caseNo)))
                throw Error("CRIBS");
            for (var k in lifeData.nest.needs)
                stock(s, k, -lifeData.nest.needs[k]);
            var girl = sexOf(c) === "f";
            newNest(s, feline(c.caseNo), girl ? mine : other, girl ? other : mine, now + lifeData.nest.carry);
            var mom = girl ? c : them;
            if (mom)
                mom.rested = now + lifeData.nest.rest;
            award(s, 8);
            return true;
        }
        case "hello": {
            // The first look into the basket. New crosses go into the book.
            var x = nest();
            if (!x.pups)
                throw Error("WAIT");
            if (x.seen)
                throw Error("OWNED");
            x.seen = true;
            var news = 0;
            for (var _i = 0, _a = x.pups; _i < _a.length; _i++) {
                var q = _a[_i];
                if (!q.mix.length &&
                    (q.b !== x.mom.b || q.b !== x.dad.b) &&
                    recipe(x.mom.b, x.dad.b) === q.b &&
                    !has(s.mixes, q.b)) {
                    s.mixes[q.b] = now;
                    news++;
                }
            }
            if (news)
                count(s, "mix", news);
            count(s, "litter");
            award(s, 20 + 2 * lvl + news * (30 + 3 * lvl));
            return true;
        }
        case "wean": {
            var x = nest();
            if (!x.pups || !x.seen || x.out > now)
                throw Error("WAIT");
            moveOut(s, x, now);
            return true;
        }
        case "calmly": {
            // Surprise litters can be switched off. Planned ones are always up to the player.
            s.calm = !s.calm;
            return true;
        }
        case "tuck": {
            var c = resident(s, p[1]);
            if (!c.nap)
                throw Error("AWAKE");
            if (c.tucked === c.nap)
                throw Error("CLEAN");
            c.tucked = c.nap;
            c.tended = now;
            c.needs[4] = Math.min(100, c.needs[4] + 8);
            c.needs[3] = Math.min(100, c.needs[3] + 2);
            award(s, 3);
            count(s, "groom:tuck");
            return true;
        }
        case "wake": {
            resident(s, p[1]).woke = napSlot(now);
            return true;
        }
        case "today": {
            var t = s.today.list[Number(p[1])];
            if (!t || t.done || t.got < t.n)
                throw Error("TASK");
            t.done = true;
            credit(s, "today:" + s.today.day + ":" + p[1], s.today.coins, now);
            award(s, s.today.xp);
            count(s, "today");
            quest(s, now, "today" + p[1]);
            return true;
        }
        case "quick": {
            // quick:<place> collects, quick:<place>:swap asks for another one.
            var q = s.quick[Number(p[1])];
            if (!q || q.i < 0)
                throw Error("WAIT");
            var swap = p[2] === "swap";
            if (!swap) {
                if (q.got < q.n)
                    throw Error("TASK");
                credit(s, "quick:" + p[1] + ":" + q.no, q.coins, now);
                award(s, q.xp);
                count(s, "quick");
            }
            s.quick[Number(p[1])] = {
                i: -1,
                no: q.no,
                last: q.i,
                at: now + (swap ? 300 : quickWait),
            };
            return true;
        }
        case "dig": {
            if (!s.find)
                throw Error("OWNED");
            var day = s.find.day, r = dice(s, "dug", day), three = ["plank", "nail", "paint"];
            s.dug = day;
            delete s.find;
            count(s, "dig");
            // Every seventh find is a chest. Days away are never held against anyone.
            if (s.farm.stats.dig % 7 === 0)
                for (var _b = 0, three_1 = three; _b < three_1.length; _b++) {
                    var k = three_1[_b];
                    stock(s, k, 1, true);
                }
            else if (r < 0.5)
                credit(s, "dig:" + day, 25 + 6 * lvl + Math.floor(r * 40), now);
            else if (r < 0.75) {
                var all = reachable(s, lvl);
                stock(s, all[Math.floor(dice(s, "bone", day) * all.length)], 2, true);
            }
            else if (r < 0.97)
                stock(s, three[Math.floor(dice(s, "bone", day) * 3)], 1, true);
            else
                s.gems++;
            award(s, 5 + lvl);
            return true;
        }
    }
    return false;
}
// Which steps players reach and what goes wrong, counted for everyone together. The game only sends this when the player
// has said yes. No name, account, device or address is written down, so nothing here can be traced to a person.
var countKey = /^(step|time|left|open|back|play|slow|fault):[a-z0-9_]{1,24}$/;
var countShards = 8;
function numbers(ctx, logger, nk, body) {
    if (!legalAccepted(ctx, nk))
        return '{"code":"TERMS"}';
    var req = JSON.parse(body);
    if (!ctx.userId || req.protocol !== 1 || req.yes !== true)
        return '{"code":"INVALID"}';
    // A brake against misuse. Only in memory, and gone within the hour.
    var brake = "numbers:" + ctx.userId, sent = Number(nk.localcacheGet(brake) || 0);
    if (sent >= 40)
        return '{"code":"LIMIT"}';
    nk.localcachePut(brake, sent + 1, 3600);
    var day = new Date().toISOString().slice(0, 10), add = {};
    var many = 0;
    for (var k in req.counts || {}) {
        var n = req.counts[k];
        if (!countKey.test(k) || !(n >= 1 && n <= 3600) || n % 1 || ++many > 60)
            return '{"code":"INVALID"}';
        add[k] = n;
    }
    var faults = (req.faults || []).slice(0, 5).map(cleanFault);
    if (many)
        tally(nk, "numbers", day + "." + Math.floor(Math.random() * countShards), function (v) {
            for (var k in add)
                if (has(v, k) || Object.keys(v).length < 500)
                    v[k] = (v[k] || 0) + add[k];
        });
    var _loop_4 = function (f) {
        if (f.text)
            tally(nk, "faults", nk.sha256Hash([f.version, f.system, f.text].join("|")).slice(0, 40), function (v) {
                v.n = (v.n || 0) + 1;
                v.first = v.first || day;
                v.last = day;
                v.text = f.text;
                v.where = f.where;
                v.version = f.version;
                v.system = f.system;
            });
    };
    for (var _i = 0, faults_1 = faults; _i < faults_1.length; _i++) {
        var f = faults_1[_i];
        _loop_4(f);
    }
    return '{"code":"OK"}';
}
// Anything that might point at a person is taken out, also if the game forgot to.
function cleanFault(f) {
    var tidy = function (v, n) {
        return String(v || "")
            .replace(/[^ -~\n]/g, "?")
            .replace(/[0-9a-f]{8}-[0-9a-f-]{27}/gi, "<id>")
            .replace(/[0-9a-f]{24,}/gi, "<id>")
            .replace(/[^\s@"']+@[^\s@"']+/g, "<mail>")
            .replace(/\/(Users|home|var|data|private)\/[^\s"']*/g, "<path>")
            .slice(0, n);
    };
    return {
        text: tidy(f && f.text, 400),
        where: tidy(f && f.where, 60),
        version: tidy(f && f.version, 20),
        system: tidy(f && f.system, 20),
    };
}
// Reads, changes and writes one shared row. Two at the same moment: the second tries again.
function tally(nk, collection, key, change) {
    var at = { collection: collection, key: key, userId: nobody };
    for (var i = 0; i < 4; i++) {
        var old = nk.storageRead([at])[0], v = old ? JSON.parse(JSON.stringify(old.value)) : {};
        change(v);
        try {
            nk.storageWrite([
                {
                    collection: collection,
                    key: key,
                    userId: nobody,
                    value: v,
                    version: old ? old.version : "*",
                    permissionRead: 0,
                    permissionWrite: 0,
                },
            ]);
            return;
        }
        catch (e) { }
    }
}
// For the owner only: called from the server's own side with its secret key, never by a player.
var officeBooks = ["numbers", "faults", "reports", "share", "settlements"];
function office(ctx, logger, nk, body) {
    if (ctx.userId)
        return '{"code":"PRIVATE"}';
    var req = JSON.parse(body);
    if (req.action === "reconcile")
        return JSON.stringify({ code: settleProceeds(nk, req) });
    if (req.action === "open")
        return JSON.stringify(openDoors(nk, req));
    if (req.action === "ad")
        return JSON.stringify({ code: adNews(nk, req) });
    if (req.action === "list" && officeBooks.indexOf(req.book) >= 0) {
        // Reports lie with the one they are about, the rest belongs to nobody.
        var got = nk.storageList(req.book === "reports" ? null : nobody, req.book, 100, req.cursor || "");
        return JSON.stringify({
            code: "OK",
            cursor: got.cursor || "",
            rows: (got.objects || []).map(function (o) { return (__assign(__assign({ key: o.key }, (req.book === "reports" ? { about: o.userId } : {})), o.value)); }),
        });
    }
    if (req.action === "tidy") {
        // Counts are kept for a year, crash reports for three months.
        var day_1 = function (n) {
            return new Date(Date.now() - n * 86400000).toISOString().slice(0, 10);
        };
        var gone = 0;
        var _loop_5 = function (book) {
            var cursor = "";
            do {
                var got = nk.storageList(nobody, book, 100, cursor), old = (got.objects || []).filter(function (o) {
                    return book === "numbers"
                        ? o.key.slice(0, 10) < day_1(365)
                        : o.value.last < day_1(90);
                });
                if (old.length)
                    nk.storageDelete(old.map(function (o) { return ({
                        collection: book,
                        key: o.key,
                        userId: nobody,
                    }); }));
                gone += old.length;
                cursor = got.cursor || "";
            } while (cursor);
        };
        for (var _i = 0, _a = ["numbers", "faults"]; _i < _a.length; _i++) {
            var book = _a[_i];
            _loop_5(book);
        }
        return JSON.stringify({ code: "OK", gone: gone });
    }
    if (req.action === "settle" || req.action === "rename") {
        // The report has been looked at. "rename" also takes the name away; the player chooses a new one.
        if (req.action === "rename") {
            var row = nk.storageRead([mainKey(req.about)])[0];
            if (!row)
                return '{"code":"NOBODY"}';
            var s = JSON.parse(JSON.stringify(row.value)), plain = "friend" + nk.sha256Hash(req.about).slice(0, 12);
            nk.accountUpdateId(req.about, plain, "");
            delete s.user;
            delete s.userAt;
            saveMain(nk, req.about, s, row.version);
            // The name also leaves the lists now, not the next time that player plays.
            boardGone(nk, req.about);
        }
        var got = nk.storageList(req.about, "reports", 100, "");
        if ((got.objects || []).length)
            nk.storageDelete(got.objects.map(function (o) { return ({
                collection: "reports",
                key: o.key,
                userId: req.about,
            }); }));
        return JSON.stringify({ code: "OK", gone: (got.objects || []).length });
    }
    if (req.action === "unlist" || req.action === "relist") {
        // Somebody has written that they want no place on the leaderboards, not even without a name. The player name or the id.
        var hit = typeof req.about === "string" && !nameError(req.about) ? nk.usersGetUsername([req.about.toLowerCase()])[0] : null, id = hit ? hit.userId || hit.id : req.about, row = /^[a-f0-9-]{36}$/.test(String(id)) ? nk.storageRead([mainKey(id)])[0] : null;
        if (!row)
            return '{"code":"NOBODY"}';
        var s = JSON.parse(JSON.stringify(row.value));
        if (req.action === "unlist")
            s.unlisted = 1;
        else
            delete s.unlisted;
        saveMain(nk, id, s, row.version);
        boardGone(nk, id);
        return '{"code":"OK","gone":1}';
    }
    return '{"code":"INVALID"}';
}
// Hourly offers. A pure function of stored state and server time, so a load without a write
// always shows the same offers that a later write will store.
function activities(s) {
    var list = [];
    for (var _i = 0, buildings_1 = buildings; _i < buildings_1.length; _i++) {
        var b = buildings_1[_i];
        if (s.built[b.id] && b.effects.some(function (e) { return e.type === "activity"; }))
            list.push(b.id);
    }
    return list;
}
function offers(s, now) {
    if (!s.built[8])
        return;
    var hour = Math.floor(now / 3600), pool = activities(s), limit = 6 + effect(s, "pool");
    if (!s.offers) {
        s.offers = [];
        s.offerHour = hour - 1;
    }
    // A clock moved backwards never hands out the same hour twice.
    for (var h = Math.max(s.offerHour + 1, hour - limit + 1); h <= hour && s.offers.length < limit; h++)
        s.offers.push({ hour: h, id: pool[(h * 7) % pool.length] });
    s.offerHour = Math.max(s.offerHour, hour);
}
function offerAction(s, a, now) {
    var parts = a.split(":"), hour = Number(parts[1]);
    var i = 0;
    while (s.offers && i < s.offers.length && s.offers[i].hour !== hour)
        i++;
    if (!s.offers || i === s.offers.length)
        throw Error("OFFER");
    var o = s.offers[i];
    if (parts[0] === "swap") {
        var pool = activities(s);
        o.id = pool[(pool.indexOf(o.id) + 1) % pool.length];
        return;
    }
    s.offers.splice(i, 1);
    credit(s, "offer:" + hour, 12 + 8 * (s.built[o.id] - 1), now);
    award(s, 5 + 2 * (s.built[o.id] - 1));
}
// Sum of a simple effect over finished buildings, or automatic ones reached by level.
function effect(s, type) {
    var sum = 0;
    for (var _i = 0, buildings_2 = buildings; _i < buildings_2.length; _i++) {
        var b = buildings_2[_i];
        if (s.built[b.id] || (b.shape === "none" && level(s.xp) >= b.id))
            for (var _a = 0, _b = b.effects; _a < _b.length; _a++) {
                var e = _b[_a];
                if (e.type === type)
                    sum += e.n;
            }
    }
    return sum;
}
function kindOf(caseNo, home) {
    var k = caseNo % 10;
    if (k === 3)
        return "reunion";
    if (k === 8)
        return "foster";
    if (k === 9)
        return home === 1 ? "memory" : "comfort";
    return "home";
}
// Names, friends by name and diamonds for money. A username belongs to one player only: the account
// database refuses a second one, so two players can never get the same.
var reservedNames = /^(admin|moderator|support|staff|official|system|nakama|root|potehavn|pawharbor|hjertehavn|t[o0][l1i][o0](_*owner.*|_*eier.*|[_0-9]*)$)/;
var rudeNames = /(fuck|shit|cunt|nigg|fitte|hore|nazi|hitler|porn|rape|kuk$)/;
function nameError(name) {
    if (typeof name !== "string" || !/^[A-Za-z][A-Za-z0-9_]{2,14}$/.test(name))
        return "NAME";
    var low = name.toLowerCase();
    return reservedNames.test(low) || rudeNames.test(low) ? "NAME" : "";
}
var mainKey = function (userId) { return ({
    collection: "shelter",
    key: "main",
    userId: userId,
}); };
function saveMain(nk, userId, value, version, more) {
    value.revision++;
    var all = [
        {
            collection: "shelter",
            key: "main",
            userId: userId,
            value: value,
            version: version,
            permissionRead: 0,
            permissionWrite: 0,
        },
    ];
    nk.storageWrite(all.concat(more || []));
}
function online(ctx, logger, nk, body) {
    var req = JSON.parse(body), me = ctx.userId, say = function (code, more) {
        var out = more || {};
        out.code = code;
        return JSON.stringify(out);
    };
    if (!me || req.protocol !== 1)
        return say("INVALID");
    if (req.action !== "erase" && !legalAccepted(ctx, nk))
        return say("TERMS");
    var now = Math.floor(Date.now() / 1000);
    if (req.action === "find") {
        if (nameError(req.name))
            return say("NAME");
        var hit = nk.usersGetUsername([req.name.toLowerCase()])[0];
        if (!hit || (hit.userId || hit.id) === me)
            return say("NOBODY");
        return say("OK", { id: hit.userId || hit.id, name: hit.displayName });
    }
    var row = nk.storageRead([mainKey(me)])[0];
    if (!row)
        return say("PRIVATE");
    var s = JSON.parse(JSON.stringify(row.value));
    if (req.action === "people") {
        // Only people already in the player's own lists.
        var x_1 = graph(s), ids = x_1.friends.concat(x_1.incoming), host = hostOf(nk), open_1 = host && host !== me;
        if (!ids.length)
            return say("OK", { people: [], host: open_1 ? hostCard(req, nk.storageRead([mainKey(host)])[0]) : null });
        var names_1 = {}, levelsOf_1 = {}, nationsOf_1 = {}, looksOf_1 = {};
        for (var _i = 0, _a = nk.usersGetId(ids); _i < _a.length; _i++) {
            var u = _a[_i];
            names_1[u.userId || u.id] = u.displayName;
        }
        var first = null;
        for (var _b = 0, _c = nk.storageRead(x_1.friends.concat(open_1 && x_1.friends.indexOf(host) < 0 ? [host] : []).map(mainKey)); _b < _c.length; _b++) {
            var r = _c[_b];
            if (open_1 && r.userId === host)
                first = hostCard(req, r);
            levelsOf_1[r.userId] = level(r.value.xp);
            nationsOf_1[r.userId] = r.value.nation || "";
            looksOf_1[r.userId] = r.value.me || {};
        }
        return say("OK", {
            host: first,
            people: ids.map(function (id) { return ({
                id: id,
                name: names_1[id] || "",
                level: levelsOf_1[id] || 0,
                nation: nationsOf_1[id] || "",
                me: wornFor(req, looksOf_1[id]),
                friend: x_1.friends.indexOf(id) >= 0,
            }); }),
        });
    }
    if (req.action === "name") {
        if (nameError(req.name))
            return say("NAME");
        // The open house is known by its name.
        if (hostOf(nk) === me)
            return say("OWNER");
        // The first choice is free at any time. After that once every thirty days.
        if (s.user && s.user !== req.name && now - s.userAt < 30 * 86400)
            return say("WAIT");
        try {
            nk.accountUpdateId(me, req.name.toLowerCase(), req.name);
        }
        catch (e) {
            return say("TAKEN");
        }
        s.user = req.name;
        s.userAt = now;
        try {
            saveMain(nk, me, s, row.version);
        }
        catch (e) {
            return say("CONFLICT");
        }
        return say("OK", { name: req.name });
    }
    if (req.action === "erase") {
        // The player asked for it twice. Name, animals, friends and sign-ins all go, and cannot be brought back.
        if (req.sure !== "erase")
            return say("INVALID");
        // Everybody visits this one, so it takes more than two taps to remove it.
        if (hostOf(nk) === me)
            return say("OWNER");
        nk.accountDeleteId(me, false);
        return say("OK");
    }
    if (req.action === "buy")
        return buyGems(ctx, logger, nk, s, row, req, say);
    if (req.action === "may")
        return say(mayBuy(s, req.sku, now));
    if (req.action === "limit") {
        var code = setLimit(s, req.limit, now);
        if (code !== "OK")
            return say(code);
        try {
            saveMain(nk, me, s, row.version);
        }
        catch (e) {
            return say("CONFLICT");
        }
        return say("OK", { purse: s.purse });
    }
    if (req.action === "ads")
        return say("OK", { ads: adView(s, now) });
    if (req.action === "ad_start" || req.action === "ad_seen") {
        var ticket = req.action === "ad_start" ? nk.uuidv4() : req.ticket;
        var gems = 0;
        if (req.action === "ad_start") {
            var code = adStart(s, ticket, now);
            if (code !== "OK")
                return say(code, { ads: adView(s, now) });
        }
        else {
            // Google's practice films send no signed message, so here the phone is believed, and only on test servers.
            if (["local", "sandbox"].indexOf((ctx.env || {}).MODE) < 0)
                return say("INVALID");
            gems = adSeen(s, ticket, now);
            if (gems < 0)
                return say("USED", { ads: adView(s, now) });
        }
        try {
            saveMain(nk, me, s, row.version);
        }
        catch (e) {
            return say("CONFLICT");
        }
        return say("OK", { ticket: ticket, user: me, gems: gems, ads: adView(s, now) });
    }
    if (req.action === "board") {
        var now_ = Math.floor(Date.now() / 1000);
        refresh(s, now_);
        boardNote(ctx, nk, logger, me, s, true);
        var out = boardList(nk, req, me, s);
        return out ? say("OK", out) : say("INVALID");
    }
    if (req.action === "shown") {
        // May other players see the name, figure and flag on the lists? Can be changed at any time.
        if (req.yes !== true && req.yes !== false)
            return say("INVALID");
        s.shown = req.yes ? 1 : 0;
        try {
            saveMain(nk, me, s, row.version);
        }
        catch (e) {
            return say("CONFLICT");
        }
        boardNote(ctx, nk, logger, me, s, true);
        return say("OK", { shown: s.shown });
    }
    if (req.action === "partner")
        return partnerData.active
            ? say("OK", {
                name: partnerData.name,
                url: partnerData.url,
                percent: partnerData.percent,
                given: partnerData.handed_over_nok,
                animals: partnerData.animals,
            })
            : say("NOBODY");
    return say("INVALID");
}
// A Google proof must be made for this game. One made for another app is refused.
function oursOnly(ctx, logger, nk, data) {
    var token = String((data.account || data).token || ""), mine = String((ctx.env || {}).GOOGLE_CLIENT_IDS || "").split(",");
    var aud = "";
    try {
        aud = JSON.parse(nk.binaryToString(nk.base64UrlDecode(token.split(".")[1], false))).aud;
    }
    catch (e) { }
    if (!aud || mine.indexOf(aud) < 0)
        throw Error("Not made for this game");
    return data;
}
// The shop on the phone sells, this server asks Apple or Google whether the receipt is real, and every
// receipt is worth diamonds exactly once. Without keys nothing can be bought.
function buyGems(ctx, logger, nk, s, row, req, say) {
    var env = ctx.env || {};
    var found = [];
    try {
        if (req.platform === "apple" && env.APPLE_IAP_SECRET)
            found = nk.purchaseValidateApple(ctx.userId, req.receipt, true, env.APPLE_IAP_SECRET).validatedPurchases;
        else if (req.platform === "google" && env.GOOGLE_IAP_EMAIL)
            found = nk.purchaseValidateGoogle(ctx.userId, req.receipt, true, env.GOOGLE_IAP_EMAIL, env.GOOGLE_IAP_KEY).validatedPurchases;
        else if (req.platform === "test" && env.MODE === "local")
            // Development only: no money, and refused by every other server.
            found = [
                { productId: req.sku, transactionId: "local-" + req.command_id },
            ];
        else
            return say("SETUP");
    }
    catch (e) {
        // A forged receipt and a wrong key look the same to the player. Only the owner's log tells them apart.
        logger.warn("receipt not accepted by " + req.platform + ": " + String(e).slice(0, 160));
        return say("RECEIPT");
    }
    var now = Math.floor(Date.now() / 1000);
    var sum = 0, used = 0;
    var receipts = [];
    if (!s.orders)
        s.orders = {};
    var _loop_6 = function (p) {
        if (env.MODE === "sandbox" && (p.environment !== "SANDBOX" ||
            p.userId !== ctx.userId || p.store !== (req.platform === "apple" ? "APPLE_APP_STORE" : "GOOGLE_PLAY_STORE") ||
            p.refundTime > 0))
            return { value: say("RECEIPT") };
        var pack = packOf(p.productId), id = String(p.transactionId);
        if (!pack || !p.transactionId || !id)
            return "continue";
        // Our own list decides, not whether the shop's check has been run before: a payment that was checked but
        // never saved must still be delivered the next time. The list belongs to nobody, so no other account can
        // use the same receipt.
        var key = nk.sha256Hash(req.platform + ":" + id), at = {
            collection: "receipts",
            key: key,
            userId: nobody,
        };
        var previous = nk.storageRead([at])[0];
        if (previous && previous.value.user !== ctx.userId)
            return { value: say("RECEIPT") };
        if (has(s.orders, id) ||
            receipts.some(function (r) { return r.key === key; }) ||
            previous) {
            used++;
            return "continue";
        }
        receipts.push({
            collection: at.collection,
            key: at.key,
            userId: at.userId,
            value: {
                user: ctx.userId,
                sku: p.productId,
                at: now,
            },
            // Only if it is not there yet. Saved together with the diamonds, both or neither.
            version: "*",
            permissionRead: 0,
            permissionWrite: 0,
        });
        receipts.push(shareRow(key, pack, now, req.platform === "test" || p.environment === "SANDBOX", req.platform));
        purse(s, now).spent += pack.nok;
        s.orders[id] = { amount: pack.gems, refunded: false };
        sum += pack.gems;
    };
    for (var _i = 0, found_1 = found; _i < found_1.length; _i++) {
        var p = found_1[_i];
        var state_2 = _loop_6(p);
        if (typeof state_2 === "object")
            return state_2.value;
    }
    // A paid thing this version does not know stays with the shop until it is understood.
    if (!sum)
        return say(used ? "USED" : "RECEIPT");
    s.gems += sum;
    s.purchased = (s.purchased || 0) + sum;
    try {
        saveMain(nk, ctx.userId, s, row.version, receipts);
    }
    catch (e) {
        return say("CONFLICT");
    }
    return say("OK", { gems: sum });
}
var partnerData = { "active": false, "signed": "", "name": "", "url": "", "percent": 10, "vat": 25, "shop_cut": 30, "handed_over_nok": 0, "animals": [] };
// Parallel cases. The case in hand keeps its flat fields; every other one waits in s.residents.
var caseFields = [
    "den",
    "animal",
    "caseNo",
    "step",
    "choice",
    "clues",
    "needs",
    "owner",
    "vet",
    "plan",
    "offered",
    "asked",
    "exam",
    "paid",
    "count",
    "care",
    "food",
    "home",
    "until",
    "round",
    "next",
    "birth",
    "traits",
    "age",
    "partner",
    "tended",
    "evaluated",
    "wish",
    "wishAt",
    "wishes",
    "life",
    "asks",
    "well",
    "mine",
    "kept",
    "since",
    "born",
    "small",
    "rested",
    "woke",
    "tucked",
    "suitors",
    "again",
];
function feline(caseNo) {
    return [1, 2, 5, 7, 9].indexOf(caseNo % 10) >= 0;
}
function heads(caseNo) {
    return [2, 7].indexOf(caseNo % 10) >= 0 ? 2 : 1;
}
function upcoming(s) {
    return s.seq === undefined ? s.caseNo + 1 : s.seq;
}
function suits(s, who) {
    if (who === "senior")
        return !!s.age && s.age.stage === 3;
    if (who === "recovery")
        return s.caseNo % 10 === 4;
    if (who === "pair")
        return heads(s.caseNo) === 2;
    return who === "any" || who === (feline(s.caseNo) ? "cat" : "dog");
}
function improve(s, need, gain) {
    for (var _i = 0, buildings_3 = buildings; _i < buildings_3.length; _i++) {
        var b = buildings_3[_i];
        if (s.built[b.id])
            for (var _a = 0, _b = b.effects; _a < _b.length; _a++) {
                var e = _b[_a];
                if (e.type === "care" && e.need === need && suits(s, e.who))
                    gain += e.gain + 2 * (s.built[b.id] - 1);
            }
    }
    s.needs[need] = Math.min(100, s.needs[need] + gain);
}
// The most animals the shelter may hold at a level.
function roomFor(lvl) {
    var most = 0;
    for (var _i = 0, _a = lifeData.room; _i < _a.length; _i++) {
        var r = _a[_i];
        if (lvl >= r[0])
            most = r[1];
    }
    return most;
}
// Places in the houses that stand in the yard. The ones that came with each area are part of the basic places.
function kennels(s) {
    var own = { dog: 0, cat: 0, any: 0 };
    var add = function (kind, sign) {
        var h = has(lifeData.homes, kind) ? lifeData.homes[kind] : null;
        if (h)
            own[h[0]] += sign * h[1];
    };
    for (var _i = 0, _a = (s.ground || { decor: [] }).decor; _i < _a.length; _i++) {
        var t = _a[_i];
        add(t[0], 1);
    }
    // Nobody moves in before the roof is on.
    for (var _b = 0, _c = s.sites || []; _b < _c.length; _b++) {
        var j = _c[_b];
        add(j.k, -1);
    }
    for (var i = 0; i < (s.areas || 0) && i < groundData.sets.length; i++)
        for (var _d = 0, _e = groundData.sets[i]; _d < _e.length; _d++) {
            var t = _e[_d];
            add(t[0], -1);
        }
    for (var who in own)
        own[who] = Math.max(0, own[who]);
    return own;
}
// The next house costs more the more there are, so there is always one to save for.
function homePrice(s, kind) {
    var c = groundData.catalog[kind];
    if (c.gems || !has(lifeData.homes, kind))
        return c.gems || c.price;
    var own = 0;
    for (var k in s.items)
        if (has(lifeData.homes, k))
            own += s.items[k] * lifeData.homes[k][1];
    for (var i = 0; i < (s.areas || 0) && i < groundData.sets.length; i++)
        for (var _i = 0, _a = groundData.sets[i]; _i < _a.length; _i++) {
            var t = _a[_i];
            if (has(lifeData.homes, t[0]))
                own -= lifeData.homes[t[0]][1];
        }
    own = Math.max(0, own);
    return c.price + 120 * lifeData.homes[kind][1] * own * own;
}
function capacity(s) {
    // The main house gives room for two more on every third floor.
    var total = {
        dog: 1,
        cat: 1,
        any: 2 * Math.floor((s.house || 1) / 3),
    };
    for (var _i = 0, buildings_4 = buildings; _i < buildings_4.length; _i++) {
        var b = buildings_4[_i];
        if (s.built[b.id])
            for (var _a = 0, _b = b.effects; _a < _b.length; _a++) {
                var e = _b[_a];
                if (e.type === "place")
                    total[e.who] += e.n;
            }
    }
    // Dog and cat houses the player has put up, as many as the level has room for.
    var own = kennels(s);
    var left = roomFor(level(s.xp)) - total.dog - total.cat - total.any;
    for (var _c = 0, _d = ["dog", "cat", "any"]; _c < _d.length; _c++) {
        var who = _d[_c];
        var n = Math.max(0, Math.min(own[who], left));
        total[who] += n;
        left -= n;
    }
    return total;
}
function partnerFull(s) {
    return ((s.residents || []).filter(function (c) { return c.partner; }).length >=
        1 + effect(s, "partner"));
}
// Is there a place for these too, beside everyone who lives here and everyone a place is kept for? Little ones
// sleep with their mother, but their own places wait for them from the day the litter is planned.
function seats(s, more, pups, skip) {
    var total = capacity(s), used = { dog: 0, cat: 0 }, add = function (id, n) {
        used[feline(id) ? "cat" : "dog"] += n;
    };
    for (var _i = 0, more_1 = more; _i < more_1.length; _i++) {
        var id = more_1[_i];
        add(id, heads(id));
    }
    if (pups)
        used[pups.cat ? "cat" : "dog"] += pups.n;
    for (var _a = 0, _b = (s.residents || []).concat(s.step < 14 ? [s] : []); _a < _b.length; _a++) {
        var c = _b[_a];
        if (!c.mine && !c.partner && c.caseNo && more.indexOf(c.caseNo) < 0)
            add(c.caseNo, heads(c.caseNo));
    }
    for (var _c = 0, _d = s.nests || []; _c < _d.length; _c++) {
        var x = _d[_c];
        if (x !== skip)
            used[x.cat ? "cat" : "dog"] += kept(x);
    }
    for (var _e = 0, _f = expected(s); _e < _f.length; _e++) {
        var id = _f[_e];
        if (more.indexOf(id) < 0)
            add(id, heads(id));
    }
    return (Math.max(0, used.dog - total.dog) + Math.max(0, used.cat - total.cat) <=
        total.any);
}
// Places kept for a litter: as many as there can be, then as many as there are.
function kept(x) {
    return x.pups ? x.pups.length : x.room || 0;
}
// Those the van has gone to fetch, and those it has brought who still sit on the pier.
function expected(s) {
    return (s.fetched || []).concat(s.trip && s.trip.id ? [s.trip.id] : []);
}
function fits(s, caseNo, skip) {
    return seats(s, [caseNo], undefined, skip);
}
// How many little ones there is room for, three at most.
function cribs(s, cat) {
    var n = 0;
    while (n < 3 && seats(s, [], { cat: cat, n: n + 1 }))
        n++;
    return n;
}
// Partner guests move in, oldest first, as soon as there is a real place.
function transfer(s) {
    for (var _i = 0, _a = s.residents || []; _i < _a.length; _i++) {
        var c = _a[_i];
        if (c.partner && fits(s, c.caseNo))
            c.partner = false;
    }
}
function intake(s, now) {
    var n = upcoming(s), own = fits(s, n);
    if (!own && partnerFull(s))
        throw Error("FULL");
    welcomed(s, now);
    s.caseNo = n;
    s.seq = nextInLine(s, n);
    s.fetched = (s.fetched || []).filter(function (id) { return id !== n; });
    s.birth = 0;
    s.animal = s.animal.split("/")[0] + "/" + n;
    s.paid = Math.min(s.coins, 60 - effect(s, "pack"));
    credit(s, "care:" + s.animal, -s.paid, now);
    s.choice = "";
    s.clues = [];
    s.needs = [50, 40, 45, 40, 50, 50];
    s.owner = s.vet = s.plan = s.offered = s.asked = false;
    s.count = heads(n);
    s.partner = !own;
    s.tended = s.evaluated = now;
    s.until = 0;
    s.step = 0;
    delete s.den;
    delete s.wish;
    delete s.wishAt;
    delete s.wishes;
    delete s.life;
    delete s.asks;
    delete s.well;
    for (var _i = 0, _a = [
        "mine",
        "kept",
        "since",
        "born",
        "small",
        "rested",
        "woke",
        "tucked",
        "suitors",
        "again",
    ]; _i < _a.length; _i++) {
        var k = _a[_i];
        delete s[k];
    }
    if (s.event && eventOf(s.event.id).how === "intake")
        closeEvent(s, now, true);
    if (s.farm)
        count(s, "intake");
}
function park(s) {
    if (s.caseNo === 0 || s.step > 13)
        throw Error("ACTION");
    var c = {};
    for (var _i = 0, caseFields_6 = caseFields; _i < caseFields_6.length; _i++) {
        var k = caseFields_6[_i];
        if (s[k] !== undefined)
            c[k] = s[k];
    }
    if (!s.residents)
        s.residents = [];
    s.residents.push(c);
    s.seq = upcoming(s);
    s.animal = s.animal.split("/")[0];
    s.clues = [];
    s.partner = false;
    s.step = 15;
    transfer(s);
}
function resume(s, caseNo) {
    var list = s.residents || [];
    for (var i = 0; i < list.length; i++)
        if (list[i].caseNo === caseNo && !list[i].mine) {
            var c = list.splice(i, 1)[0];
            s.seq = upcoming(s);
            for (var _i = 0, caseFields_7 = caseFields; _i < caseFields_7.length; _i++) {
                var k = caseFields_7[_i];
                if (c[k] === undefined)
                    delete s[k];
                else
                    s[k] = c[k];
            }
            return;
        }
    throw Error("ACTION");
}
// Closed form. One quiet hour, then a slow slope. Time alone never goes below 55 and never
// worsens a value that arrived lower. Health and trust do not fall with time.
var hourly = [0, 2, 1, 0, 1.5, 2];
function evaluate(c, now) {
    if (!c.caseNo || !c.tended || c.step > 13)
        return;
    // While somebody lives here and settles in, the daily care keeps up the comfort the houses gave.
    if (c.step === 9) {
        c.evaluated = now;
        return;
    }
    var from = Math.max(c.evaluated || 0, c.tended + 3600);
    if (now <= from)
        return;
    c.needs = c.needs.map(function (v, i) {
        return Math.max(Math.min(v, 55), v - (hourly[i] * (now - from)) / 3600);
    });
    c.evaluated = now;
}
// Free basic care. Restores ordinary comfort without rewarding repetition.
function tend(s, now) {
    var n = s.needs, due = [1, 2, 4].concat(s.plan ? [5] : []);
    if (s.step < 10 || s.step > 13 || !due.some(function (i) { return n[i] < 70; }))
        throw Error("ACTION");
    for (var _i = 0, due_1 = due; _i < due_1.length; _i++) {
        var i = due_1[_i];
        n[i] = Math.max(n[i], 75);
    }
    s.tended = s.evaluated = now;
}
// Three quarters full, or no place for the next one: whoever has settled in the longest is ready for a family. One at
// a time, so there is always somebody to find a home for and never a rush.
function roomSoon(s, now, used, total) {
    var stuck = !fits(s, s.seq);
    if (used < 0.75 * total && !stuck)
        return;
    var here = (s.residents || []).filter(function (c) {
        return !c.partner &&
            !c.kept &&
            (!stuck || used >= 0.75 * total || feline(c.caseNo) === feline(s.seq));
    });
    if (here.some(function (c) { return c.step >= 10 || (c.step === 9 && c.until <= now); }))
        return;
    var next = here
        .filter(function (c) { return c.step === 9; })
        .sort(function (a, b) { return a.until - b.until; })[0];
    if (next)
        next.until = now;
}
// Derived fields for the client. Runs on every request, also without a write.
function refresh(s, now) {
    // Existing residents, the album and the next animal already waiting on the pier keep their original models.
    // Counted from the start for new shelters. Older ones begin with what the storehouse remembers.
    if (s.gained === undefined)
        s.gained = (s.farm && s.farm.stats && s.farm.stats.earned) || 0;
    if (s.breedFrom === undefined)
        s.breedFrom = upcoming(s) + 1;
    if (s.wideFrom === undefined)
        s.wideFrom = upcoming(s) + 1;
    for (var _i = 0, _a = [s].concat(s.residents || []); _i < _a.length; _i++) {
        var c = _a[_i];
        attributes(c, now);
        evaluate(c, now);
    }
    s.seq = upcoming(s);
    grounds(s);
    dressHouse(s, now);
    offers(s, now);
    farm(s, now);
    sitesDone(s, now);
    life(s, now);
    nursery(s, now);
    eventDone(s, now);
    days(s, now);
    tourState(s);
    arrivals(s, now);
    comeBack(s, now);
    heartState(s, now);
    priceOffers(s);
    var total = capacity(s);
    var used = s.step < 14 && !s.partner ? heads(s.caseNo) : 0;
    for (var _b = 0, _c = s.residents || []; _b < _c.length; _b++) {
        var c = _c[_b];
        if (!c.partner && !c.mine)
            used += heads(c.caseNo);
    }
    roomSoon(s, now, used, total.dog + total.cat + total.any);
    s.pets = petBeds(s);
    s.places = {
        used: used,
        total: total.dog + total.cat + total.any,
        partner: partnerFull(s),
        open: fits(s, s.seq),
        // Kept for little ones and for those the van brings.
        kept: s.nests.reduce(function (n, x) { return n + kept(x); }, 0) +
            expected(s).reduce(function (n, id) { return n + heads(id); }, 0),
        trip: { dog: whoComes(s, "dog") > 0, cat: whoComes(s, "cat") > 0 },
        cribs: { dog: cribs(s, false), cat: cribs(s, true) },
        most: Math.max(total.dog + total.cat + total.any, roomFor(level(s.xp))),
    };
}
// The player's own character. Everybody chooses skin, hair and eyes freely; clothes are bought once and kept.
// A look travels as its values in a fixed order, so nothing else can be stored by the client.
function ownsPiece(s, k) {
    var it = robeData.pieces[k];
    return (!it.price && !it.gems) || !!(s.robe && s.robe[k]);
}
// An app has no drawing of things that came after it was made. It says which round it knows, and later things are left
// out when it looks at somebody else's shelter or character. Apps from before this say nothing.
function knows(req) {
    return typeof req.knows === "number" ? req.knows : 13;
}
function wornFor(req, me) {
    var out = {}, since = knows(req), all = Object.keys(robeData.start);
    // Before round 15 a look had fewer parts and fewer colours. Each new colour becomes the nearest of those.
    for (var _i = 0, _a = since < 15 ? all.slice(0, robeData.first) : all; _i < _a.length; _i++) {
        var k = _a[_i];
        if (!me || me[k] === undefined)
            continue;
        var v = me[k], it = robeData.pieces[v];
        if (it && it.since > since)
            out[k] = robeData.start[k];
        else if (since < 15 && typeof v === "number")
            out[k] = k === "freckles" || k === "lash" ? Math.min(1, v) : (robeData.former[k] || robeData.former.cloth)[v] || 0;
        else
            out[k] = v;
    }
    return out;
}
// The player's own save, as an app from before can read it.
function shownTo(req, s) {
    if (!s || knows(req) >= 16)
        return s;
    var t = olderTasks(s);
    return knows(req) >= 15 ? t : __assign(__assign({}, olderBreeds(t)), (s.me ? { me: wornFor(req, s.me) } : {}));
}
function groundFor(req, ground) {
    return __assign(__assign({}, ground), { decor: ground.decor.filter(function (t) { return !(groundData.catalog[t[0]].since > knows(req)); }) });
}
function robeAction(s, a, now) {
    if (a.indexOf("robe:") === 0) {
        var p = a.split(":"), it = spare(robeData.pieces, p[1]);
        if (ownsPiece(s, p[1]))
            throw Error("OWNED");
        shop(s, it, "robe:" + p[1], p[2], now);
        if (!s.robe)
            s.robe = {};
        s.robe[p[1]] = 1;
        count(s, "robe");
        return true;
    }
    if (a.indexOf("me:") !== 0)
        return false;
    var all = Object.keys(robeData.start), v = a.slice(3).split(".");
    // Apps from before round 15 send only the first part; what they do not know about stays as it was.
    if (v.length !== all.length && v.length !== robeData.first)
        throw Error("SHAPE");
    var look = __assign(__assign({}, robeData.start), (s.me || {}));
    all.slice(0, v.length).forEach(function (k, i) {
        if (typeof robeData.start[k] === "number") {
            if (!/^\d{1,3}$/.test(v[i]) || !(Number(v[i]) < robeData.most[k]))
                throw Error("SHAPE");
            look[k] = Number(v[i]);
            return;
        }
        if (v[i] === "") {
            if (k === "top" || k === "low" || k === "shoe")
                throw Error("SHAPE");
            look[k] = "";
            return;
        }
        var it = spare(robeData.pieces, v[i]);
        if (it.slot !== k)
            throw Error("SHAPE");
        if (!ownsPiece(s, v[i]))
            throw Error("STOCK");
        look[k] = v[i];
    });
    s.me = look;
    return true;
}
var robeData = { "pieces": { "r_crop": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_short": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_spiky": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_bob": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_long": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_wavy": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_bun": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_tail": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_pigtails": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_braids": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_curly": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_afro": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_stubble": { "slot": "beard", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_beard": { "slot": "beard", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_tee": { "slot": "top", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_teepaw": { "slot": "top", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_knit": { "slot": "top", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_teestripe": { "slot": "top", "level": 2, "price": 60, "gems": 0, "feast": "" }, "r_teeheart": { "slot": "top", "level": 3, "price": 80, "gems": 0, "feast": "" }, "r_plaid": { "slot": "top", "level": 4, "price": 120, "gems": 0, "feast": "" }, "r_dots": { "slot": "top", "level": 5, "price": 140, "gems": 0, "feast": "" }, "r_hoodie": { "slot": "top", "level": 6, "price": 180, "gems": 0, "feast": "" }, "r_turtle": { "slot": "top", "level": 8, "price": 220, "gems": 0, "feast": "" }, "r_jacket": { "slot": "top", "level": 10, "price": 300, "gems": 0, "feast": "" }, "r_teestar": { "slot": "top", "level": 12, "price": 340, "gems": 0, "feast": "" }, "r_flower": { "slot": "top", "level": 15, "price": 420, "gems": 0, "feast": "" }, "r_scrubs": { "slot": "top", "level": 18, "price": 520, "gems": 0, "feast": "" }, "r_vet": { "slot": "top", "level": 25, "price": 1200, "gems": 0, "feast": "" }, "r_rainbow": { "slot": "top", "level": 6, "price": 0, "gems": 20, "feast": "" }, "r_galaxy": { "slot": "top", "level": 12, "price": 0, "gems": 35, "feast": "" }, "r_gold": { "slot": "top", "level": 20, "price": 0, "gems": 60, "feast": "" }, "r_nordic": { "slot": "top", "level": 2, "price": 160, "gems": 0, "feast": "christmas" }, "r_santa": { "slot": "top", "level": 5, "price": 320, "gems": 0, "feast": "christmas" }, "r_sequin": { "slot": "top", "level": 3, "price": 220, "gems": 0, "feast": "newyear" }, "r_hearts": { "slot": "top", "level": 2, "price": 180, "gems": 0, "feast": "valentine" }, "r_silk": { "slot": "top", "level": 3, "price": 260, "gems": 0, "feast": "lunar" }, "r_eggs": { "slot": "top", "level": 2, "price": 180, "gems": 0, "feast": "easter" }, "r_bunad": { "slot": "top", "level": 2, "price": 280, "gems": 0, "feast": "may" }, "r_meadow": { "slot": "top", "level": 2, "price": 180, "gems": 0, "feast": "midsummer" }, "r_animals": { "slot": "top", "level": 2, "price": 160, "gems": 0, "feast": "animals" }, "r_bones": { "slot": "top", "level": 2, "price": 200, "gems": 0, "feast": "halloween" }, "r_harvest": { "slot": "top", "level": 2, "price": 180, "gems": 0, "feast": "harvest" }, "r_trousers": { "slot": "low", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_shorts": { "slot": "low", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_skirt": { "slot": "low", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_wide": { "slot": "low", "level": 4, "price": 120, "gems": 0, "feast": "" }, "r_jeans": { "slot": "low", "level": 6, "price": 180, "gems": 0, "feast": "" }, "r_longskirt": { "slot": "low", "level": 7, "price": 200, "gems": 0, "feast": "" }, "r_dungaree": { "slot": "low", "level": 9, "price": 280, "gems": 0, "feast": "" }, "r_flowerskirt": { "slot": "low", "level": 11, "price": 320, "gems": 0, "feast": "" }, "r_starskirt": { "slot": "low", "level": 10, "price": 0, "gems": 25, "feast": "" }, "r_goldpants": { "slot": "low", "level": 20, "price": 0, "gems": 45, "feast": "" }, "r_santapants": { "slot": "low", "level": 3, "price": 180, "gems": 0, "feast": "christmas" }, "r_bunadskirt": { "slot": "low", "level": 2, "price": 260, "gems": 0, "feast": "may" }, "r_sneakers": { "slot": "shoe", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_boots": { "slot": "shoe", "level": 4, "price": 120, "gems": 0, "feast": "" }, "r_goldshoes": { "slot": "shoe", "level": 15, "price": 0, "gems": 25, "feast": "" }, "r_headscarf": { "slot": "hat", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_cap": { "slot": "hat", "level": 2, "price": 60, "gems": 0, "feast": "" }, "r_beanie": { "slot": "hat", "level": 3, "price": 80, "gems": 0, "feast": "" }, "r_helmet": { "slot": "hat", "level": 12, "price": 260, "gems": 0, "feast": "" }, "r_straw": { "slot": "hat", "level": 5, "price": 110, "gems": 0, "feast": "" }, "r_beret": { "slot": "hat", "level": 8, "price": 170, "gems": 0, "feast": "" }, "r_wreath": { "slot": "hat", "level": 9, "price": 190, "gems": 0, "feast": "" }, "r_explorer": { "slot": "hat", "level": 14, "price": 300, "gems": 0, "feast": "" }, "r_captain": { "slot": "hat", "level": 22, "price": 640, "gems": 0, "feast": "" }, "r_crown": { "slot": "hat", "level": 10, "price": 0, "gems": 50, "feast": "" }, "r_santahat": { "slot": "hat", "level": 1, "price": 60, "gems": 0, "feast": "christmas" }, "r_antlers": { "slot": "hat", "level": 2, "price": 120, "gems": 0, "feast": "christmas" }, "r_starhat": { "slot": "hat", "level": 1, "price": 100, "gems": 0, "feast": "newyear" }, "r_bunnyears": { "slot": "hat", "level": 1, "price": 100, "gems": 0, "feast": "easter" }, "r_studenthat": { "slot": "hat", "level": 1, "price": 120, "gems": 0, "feast": "may" }, "r_sunwreath": { "slot": "hat", "level": 1, "price": 100, "gems": 0, "feast": "midsummer" }, "r_partyhat": { "slot": "hat", "level": 1, "price": 80, "gems": 0, "feast": "animals" }, "r_witchhat": { "slot": "hat", "level": 1, "price": 120, "gems": 0, "feast": "halloween" }, "r_glasses": { "slot": "face", "level": 1, "price": 0, "gems": 0, "feast": "" }, "r_sunglasses": { "slot": "face", "level": 5, "price": 140, "gems": 0, "feast": "" }, "r_heartglasses": { "slot": "face", "level": 8, "price": 0, "gems": 15, "feast": "" }, "r_scarf": { "slot": "extra", "level": 2, "price": 60, "gems": 0, "feast": "" }, "r_apron": { "slot": "extra", "level": 5, "price": 140, "gems": 0, "feast": "" }, "r_bag": { "slot": "extra", "level": 7, "price": 180, "gems": 0, "feast": "" }, "r_camera": { "slot": "extra", "level": 10, "price": 280, "gems": 0, "feast": "" }, "r_cape": { "slot": "extra", "level": 12, "price": 0, "gems": 40, "feast": "" }, "r_wings": { "slot": "extra", "level": 15, "price": 0, "gems": 55, "feast": "" }, "r_plaidskirt": { "slot": "low", "level": 14, "price": 175, "gems": 0, "feast": "", "since": 14 }, "r_marine": { "slot": "top", "level": 17, "price": 290, "gems": 0, "feast": "", "since": 14 }, "r_pawknit": { "slot": "top", "level": 21, "price": 390, "gems": 0, "feast": "", "since": 14 }, "r_pawpants": { "slot": "low", "level": 23, "price": 390, "gems": 0, "feast": "", "since": 14 }, "r_starhoodie": { "slot": "top", "level": 27, "price": 510, "gems": 0, "feast": "", "since": 14 }, "r_keeper": { "slot": "top", "level": 29, "price": 690, "gems": 0, "feast": "", "since": 14 }, "r_chef": { "slot": "hat", "level": 32, "price": 500, "gems": 0, "feast": "", "since": 14 }, "r_starpants": { "slot": "low", "level": 34, "price": 740, "gems": 0, "feast": "", "since": 14 }, "r_cloudhoodie": { "slot": "top", "level": 40, "price": 1000, "gems": 0, "feast": "", "since": 14 }, "r_mushhat": { "slot": "hat", "level": 43, "price": 1100, "gems": 0, "feast": "", "since": 14 }, "r_heartskirt": { "slot": "low", "level": 46, "price": 1350, "gems": 0, "feast": "", "since": 14 }, "r_plaidjacket": { "slot": "top", "level": 50, "price": 1850, "gems": 0, "feast": "", "since": 14 }, "r_wizard": { "slot": "hat", "level": 61, "price": 2700, "gems": 0, "feast": "", "since": 14 }, "r_pilot": { "slot": "hat", "level": 69, "price": 3700, "gems": 0, "feast": "", "since": 14 }, "r_paradeknit": { "slot": "top", "level": 73, "price": 5050, "gems": 0, "feast": "", "since": 14 }, "r_tophat": { "slot": "hat", "level": 77, "price": 3750, "gems": 0, "feast": "", "since": 14 }, "r_gala": { "slot": "top", "level": 81, "price": 7350, "gems": 0, "feast": "", "since": 14 }, "r_viking": { "slot": "hat", "level": 91, "price": 5700, "gems": 0, "feast": "", "since": 14 }, "r_aurora": { "slot": "top", "level": 95, "price": 9700, "gems": 0, "feast": "", "since": 14 }, "r_auroraskirt": { "slot": "low", "level": 101, "price": 9750, "gems": 0, "feast": "", "since": 14 }, "r_laurel": { "slot": "hat", "level": 111, "price": 10000, "gems": 0, "feast": "", "since": 14 }, "r_hbuzz": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hfrench": { "slot": "hair", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_hfade": { "slot": "hair", "level": 3, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_hhightop": { "slot": "hair", "level": 4, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_hcurlytop": { "slot": "hair", "level": 5, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_hquiff": { "slot": "hair", "level": 6, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_hpompadour": { "slot": "hair", "level": 7, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_hslick": { "slot": "hair", "level": 9, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_hsidepart": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hfringeup": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hanime": { "slot": "hair", "level": 6, "price": 0, "gems": 15, "feast": "", "since": 15 }, "r_hbowl": { "slot": "hair", "level": 11, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_hcaesar": { "slot": "hair", "level": 13, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_hmohawk": { "slot": "hair", "level": 14, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_hfauxhawk": { "slot": "hair", "level": 16, "price": 175, "gems": 0, "feast": "", "since": 15 }, "r_hpixie": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hbalding": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hundercut": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hbobfringe": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_haline": { "slot": "hair", "level": 17, "price": 195, "gems": 0, "feast": "", "since": 15 }, "r_hwavybob": { "slot": "hair", "level": 19, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_hchinfringe": { "slot": "hair", "level": 20, "price": 290, "gems": 0, "feast": "", "since": 15 }, "r_hshag": { "slot": "hair", "level": 22, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_hflip": { "slot": "hair", "level": 23, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_hmullet": { "slot": "hair", "level": 25, "price": 410, "gems": 0, "feast": "", "since": 15 }, "r_hwolf": { "slot": "hair", "level": 27, "price": 470, "gems": 0, "feast": "", "since": 15 }, "r_hemo": { "slot": "hair", "level": 28, "price": 500, "gems": 0, "feast": "", "since": 15 }, "r_hsleek": { "slot": "hair", "level": 30, "price": 580, "gems": 0, "feast": "", "since": 15 }, "r_hlongfringe": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hhime": { "slot": "hair", "level": 32, "price": 690, "gems": 0, "feast": "", "since": 15 }, "r_hcurtain": { "slot": "hair", "level": 33, "price": 750, "gems": 0, "feast": "", "since": 15 }, "r_hmermaid": { "slot": "hair", "level": 21, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_hsidewave": { "slot": "hair", "level": 22, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_hlayered": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hfeather": { "slot": "hair", "level": 39, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_hhalfup": { "slot": "hair", "level": 40, "price": 1350, "gems": 0, "feast": "", "since": 15 }, "r_hhalfbun": { "slot": "hair", "level": 42, "price": 1600, "gems": 0, "feast": "", "since": 15 }, "r_hmessybun": { "slot": "hair", "level": 44, "price": 1850, "gems": 0, "feast": "", "since": 15 }, "r_hlowbun": { "slot": "hair", "level": 46, "price": 2150, "gems": 0, "feast": "", "since": 15 }, "r_htopknot": { "slot": "hair", "level": 47, "price": 2350, "gems": 0, "feast": "", "since": 15 }, "r_hspacebuns": { "slot": "hair", "level": 49, "price": 2700, "gems": 0, "feast": "", "since": 15 }, "r_hhightail": { "slot": "hair", "level": 51, "price": 3200, "gems": 0, "feast": "", "since": 15 }, "r_hlowtail": { "slot": "hair", "level": 53, "price": 3850, "gems": 0, "feast": "", "since": 15 }, "r_hsidetail": { "slot": "hair", "level": 55, "price": 4700, "gems": 0, "feast": "", "since": 15 }, "r_hbubbletail": { "slot": "hair", "level": 34, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_hhighpigs": { "slot": "hair", "level": 35, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_hbraid": { "slot": "hair", "level": 60, "price": 5700, "gems": 0, "feast": "", "since": 15 }, "r_hsidebraid": { "slot": "hair", "level": 62, "price": 6200, "gems": 0, "feast": "", "since": 15 }, "r_hcrownbraid": { "slot": "hair", "level": 38, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_hfrenchbraids": { "slot": "hair", "level": 66, "price": 7250, "gems": 0, "feast": "", "since": 15 }, "r_hcornrows": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hboxbraids": { "slot": "hair", "level": 68, "price": 7850, "gems": 0, "feast": "", "since": 15 }, "r_hboxbun": { "slot": "hair", "level": 70, "price": 8550, "gems": 0, "feast": "", "since": 15 }, "r_hlocs": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hshortlocs": { "slot": "hair", "level": 72, "price": 9000, "gems": 0, "feast": "", "since": 15 }, "r_hbantu": { "slot": "hair", "level": 74, "price": 9550, "gems": 0, "feast": "", "since": 15 }, "r_hcurlybob": { "slot": "hair", "level": 76, "price": 10000, "gems": 0, "feast": "", "since": 15 }, "r_hringlets": { "slot": "hair", "level": 47, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_hshortafro": { "slot": "hair", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_hbigafro": { "slot": "hair", "level": 48, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_hafropuffs": { "slot": "hair", "level": 82, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_hafropuff": { "slot": "hair", "level": 84, "price": 12500, "gems": 0, "feast": "", "since": 15 }, "r_hcurlytail": { "slot": "hair", "level": 86, "price": 13500, "gems": 0, "feast": "", "since": 15 }, "r_hfinger": { "slot": "hair", "level": 88, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_xboxed": { "slot": "beard", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_xgoatee": { "slot": "beard", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_xchin": { "slot": "beard", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_xsoul": { "slot": "beard", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_xmustache": { "slot": "beard", "level": 1, "price": 0, "gems": 0, "feast": "", "since": 15 }, "r_xpencil": { "slot": "beard", "level": 3, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_xhandlebar": { "slot": "beard", "level": 10, "price": 60, "gems": 0, "feast": "", "since": 15 }, "r_xwalrus": { "slot": "beard", "level": 17, "price": 145, "gems": 0, "feast": "", "since": 15 }, "r_xhorseshoe": { "slot": "beard", "level": 24, "price": 280, "gems": 0, "feast": "", "since": 15 }, "r_xstrap": { "slot": "beard", "level": 31, "price": 460, "gems": 0, "feast": "", "since": 15 }, "r_xsideburns": { "slot": "beard", "level": 38, "price": 840, "gems": 0, "feast": "", "since": 15 }, "r_xmutton": { "slot": "beard", "level": 45, "price": 1450, "gems": 0, "feast": "", "since": 15 }, "r_xlong": { "slot": "beard", "level": 52, "price": 2550, "gems": 0, "feast": "", "since": 15 }, "r_xwizard": { "slot": "beard", "level": 59, "price": 4000, "gems": 0, "feast": "", "since": 15 }, "r_xbraid": { "slot": "beard", "level": 66, "price": 5300, "gems": 0, "feast": "", "since": 15 }, "r_pcat": { "slot": "paint", "level": 1, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_pdog": { "slot": "paint", "level": 5, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_pbunny": { "slot": "paint", "level": 9, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_phearts": { "slot": "paint", "level": 13, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_pstars": { "slot": "paint", "level": 17, "price": 85, "gems": 0, "feast": "", "since": 15 }, "r_ppaws": { "slot": "paint", "level": 21, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_pflowers": { "slot": "paint", "level": 25, "price": 175, "gems": 0, "feast": "", "since": 15 }, "r_pfanstripes": { "slot": "paint", "level": 29, "price": 230, "gems": 0, "feast": "", "since": 15 }, "r_pmud": { "slot": "paint", "level": 33, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_pteam": { "slot": "paint", "level": 37, "price": 460, "gems": 0, "feast": "", "since": 15 }, "r_prainbow": { "slot": "paint", "level": 41, "price": 650, "gems": 0, "feast": "", "since": 15 }, "r_pfox": { "slot": "paint", "level": 45, "price": 870, "gems": 0, "feast": "", "since": 15 }, "r_ppanda": { "slot": "paint", "level": 49, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_pbees": { "slot": "paint", "level": 53, "price": 1700, "gems": 0, "feast": "", "since": 15 }, "r_ppaintstache": { "slot": "paint", "level": 57, "price": 2200, "gems": 0, "feast": "", "since": 15 }, "r_ptiger": { "slot": "paint", "level": 61, "price": 2600, "gems": 0, "feast": "", "since": 15 }, "r_phero": { "slot": "paint", "level": 65, "price": 3050, "gems": 0, "feast": "", "since": 15 }, "r_pbolt": { "slot": "paint", "level": 69, "price": 3550, "gems": 0, "feast": "", "since": 15 }, "r_pscales": { "slot": "paint", "level": 73, "price": 4050, "gems": 0, "feast": "", "since": 15 }, "r_pfairy": { "slot": "paint", "level": 77, "price": 4500, "gems": 0, "feast": "", "since": 15 }, "r_pbutterfly": { "slot": "paint", "level": 41, "price": 0, "gems": 10, "feast": "", "since": 15 }, "r_ppearls": { "slot": "paint", "level": 43, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_pglitter": { "slot": "paint", "level": 45, "price": 0, "gems": 15, "feast": "", "since": 15 }, "r_pgems": { "slot": "paint", "level": 47, "price": 0, "gems": 15, "feast": "", "since": 15 }, "r_ppumpkins": { "slot": "paint", "level": 1, "price": 90, "gems": 0, "feast": "halloween", "since": 15 }, "r_pskeleton": { "slot": "paint", "level": 1, "price": 90, "gems": 0, "feast": "halloween", "since": 15 }, "r_psnow": { "slot": "paint", "level": 1, "price": 90, "gems": 0, "feast": "christmas", "since": 15 }, "r_preindeer": { "slot": "paint", "level": 1, "price": 90, "gems": 0, "feast": "christmas", "since": 15 }, "r_pwhitebeard": { "slot": "paint", "level": 1, "price": 90, "gems": 0, "feast": "christmas", "since": 15 }, "r_d1": { "slot": "dye", "level": 4, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_d2": { "slot": "dye", "level": 13, "price": 85, "gems": 0, "feast": "", "since": 15 }, "r_d3": { "slot": "dye", "level": 22, "price": 240, "gems": 0, "feast": "", "since": 15 }, "r_d5": { "slot": "dye", "level": 31, "price": 460, "gems": 0, "feast": "", "since": 15 }, "r_d6": { "slot": "dye", "level": 40, "price": 1000, "gems": 0, "feast": "", "since": 15 }, "r_d4": { "slot": "dye", "level": 49, "price": 1950, "gems": 0, "feast": "", "since": 15 }, "r_d9": { "slot": "dye", "level": 58, "price": 3850, "gems": 0, "feast": "", "since": 15 }, "r_d8": { "slot": "dye", "level": 33, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_d7": { "slot": "dye", "level": 38, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_tee_cat": { "slot": "top", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_tee_dog": { "slot": "top", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_tee_bunny": { "slot": "top", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_tee_fox": { "slot": "top", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_tee_bear": { "slot": "top", "level": 3, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_tee_panda": { "slot": "top", "level": 5, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_tee_frog": { "slot": "top", "level": 4, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_tee_owl": { "slot": "top", "level": 5, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_tee_penguin": { "slot": "top", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_tee_hedgehog": { "slot": "top", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_tee_turtle": { "slot": "top", "level": 7, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_tee_dino": { "slot": "top", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_tee_unicorn": { "slot": "top", "level": 12, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_tee_mouse": { "slot": "top", "level": 6, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_tee_llama": { "slot": "top", "level": 12, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_tee_whale": { "slot": "top", "level": 12, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_tee_bee": { "slot": "top", "level": 4, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_tee_butterfly": { "slot": "top", "level": 14, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_tee_mushroom": { "slot": "top", "level": 6, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_tee_cactus": { "slot": "top", "level": 15, "price": 155, "gems": 0, "feast": "", "since": 15 }, "r_tee_strawberry": { "slot": "top", "level": 9, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_tee_melon": { "slot": "top", "level": 14, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_tee_donut": { "slot": "top", "level": 8, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_tee_icecream": { "slot": "top", "level": 18, "price": 220, "gems": 0, "feast": "", "since": 15 }, "r_tee_pizza": { "slot": "top", "level": 11, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_tee_sun": { "slot": "top", "level": 13, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_tee_moon": { "slot": "top", "level": 28, "price": 500, "gems": 0, "feast": "", "since": 15 }, "r_tee_planet": { "slot": "top", "level": 15, "price": 155, "gems": 0, "feast": "", "since": 15 }, "r_tee_rocket": { "slot": "top", "level": 31, "price": 630, "gems": 0, "feast": "", "since": 15 }, "r_tee_smile": { "slot": "top", "level": 29, "price": 540, "gems": 0, "feast": "", "since": 15 }, "r_tee_peace": { "slot": "top", "level": 39, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_tee_rainbow": { "slot": "top", "level": 25, "price": 410, "gems": 0, "feast": "", "since": 15 }, "r_tee_wave": { "slot": "top", "level": 24, "price": 380, "gems": 0, "feast": "", "since": 15 }, "r_tee_mountain": { "slot": "top", "level": 43, "price": 1700, "gems": 0, "feast": "", "since": 15 }, "r_tee_guitar": { "slot": "top", "level": 28, "price": 500, "gems": 0, "feast": "", "since": 15 }, "r_tee_camera": { "slot": "top", "level": 45, "price": 2000, "gems": 0, "feast": "", "since": 15 }, "r_tee_wwoof": { "slot": "top", "level": 49, "price": 2700, "gems": 0, "feast": "", "since": 15 }, "r_tee_wmeow": { "slot": "top", "level": 56, "price": 4850, "gems": 0, "feast": "", "since": 15 }, "r_tee_wrescue": { "slot": "top", "level": 30, "price": 580, "gems": 0, "feast": "", "since": 15 }, "r_tee_wadoptlove": { "slot": "top", "level": 51, "price": 3200, "gems": 0, "feast": "", "since": 15 }, "r_tee_wbekind": { "slot": "top", "level": 34, "price": 820, "gems": 0, "feast": "", "since": 15 }, "r_tee_wgooddog": { "slot": "top", "level": 49, "price": 2700, "gems": 0, "feast": "", "since": 15 }, "r_tee_whello": { "slot": "top", "level": 51, "price": 3200, "gems": 0, "feast": "", "since": 15 }, "r_tee_stripes": { "slot": "top", "level": 47, "price": 2350, "gems": 0, "feast": "", "since": 15 }, "r_tee_widestripes": { "slot": "top", "level": 64, "price": 6700, "gems": 0, "feast": "", "since": 15 }, "r_tee_dots": { "slot": "top", "level": 52, "price": 3500, "gems": 0, "feast": "", "since": 15 }, "r_tee_tiedye": { "slot": "top", "level": 29, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_tee_galaxy": { "slot": "top", "level": 35, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_tee_pumpkin_hal": { "slot": "top", "level": 7, "price": 135, "gems": 0, "feast": "halloween", "since": 15 }, "r_tee_tree_chr": { "slot": "top", "level": 3, "price": 80, "gems": 0, "feast": "christmas", "since": 15 }, "r_tee_egg_eas": { "slot": "top", "level": 6, "price": 290, "gems": 0, "feast": "easter", "since": 15 }, "r_tee_heart_val": { "slot": "top", "level": 1, "price": 65, "gems": 0, "feast": "valentine", "since": 15 }, "r_tee_bone_ani": { "slot": "top", "level": 3, "price": 80, "gems": 0, "feast": "animals", "since": 15 }, "r_loosetee": { "slot": "top", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_wcatnap": { "slot": "top", "level": 3, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_wpawclub": { "slot": "top", "level": 3, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_whappy": { "slot": "top", "level": 7, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_bolt": { "slot": "top", "level": 18, "price": 220, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_snake": { "slot": "top", "level": 26, "price": 440, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_anchor": { "slot": "top", "level": 41, "price": 1500, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_camper": { "slot": "top", "level": 41, "price": 1500, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_crown": { "slot": "top", "level": 40, "price": 1350, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_lemon": { "slot": "top", "level": 70, "price": 8550, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_palm": { "slot": "top", "level": 61, "price": 5950, "gems": 0, "feast": "", "since": 15 }, "r_loosetee_sunset": { "slot": "top", "level": 34, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_loosetee_ghost_hal": { "slot": "top", "level": 1, "price": 65, "gems": 0, "feast": "halloween", "since": 15 }, "r_longsleeve": { "slot": "top", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_sailor": { "slot": "top", "level": 4, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_thinstripes": { "slot": "top", "level": 13, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_trio": { "slot": "top", "level": 17, "price": 195, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_leopard": { "slot": "top", "level": 18, "price": 220, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_flower": { "slot": "top", "level": 31, "price": 630, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_ladybird": { "slot": "top", "level": 40, "price": 1350, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_cherry": { "slot": "top", "level": 54, "price": 4250, "gems": 0, "feast": "", "since": 15 }, "r_longsleeve_heart": { "slot": "top", "level": 80, "price": 11500, "gems": 0, "feast": "", "since": 15 }, "r_raglan": { "slot": "top", "level": 5, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_raglan_ball": { "slot": "top", "level": 10, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_raglan_tennis": { "slot": "top", "level": 22, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_raglan_bolt": { "slot": "top", "level": 62, "price": 6200, "gems": 0, "feast": "", "since": 15 }, "r_raglan_w23": { "slot": "top", "level": 74, "price": 9550, "gems": 0, "feast": "", "since": 15 }, "r_raglan_cat": { "slot": "top", "level": 88, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_vneck": { "slot": "top", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_vneck_pinstripes": { "slot": "top", "level": 19, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_vneck_satin": { "slot": "top", "level": 48, "price": 3150, "gems": 0, "feast": "", "since": 15 }, "r_vneck_daisy": { "slot": "top", "level": 94, "price": 17000, "gems": 0, "feast": "", "since": 15 }, "r_polo": { "slot": "top", "level": 7, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_polo_widestripes": { "slot": "top", "level": 27, "price": 470, "gems": 0, "feast": "", "since": 15 }, "r_polo_argyle": { "slot": "top", "level": 73, "price": 9250, "gems": 0, "feast": "", "since": 15 }, "r_polo_whale": { "slot": "top", "level": 87, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_shirt": { "slot": "top", "level": 11, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_shirt_gingham": { "slot": "top", "level": 9, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_shirt_tartan": { "slot": "top", "level": 22, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_shirt_pinstripes": { "slot": "top", "level": 24, "price": 380, "gems": 0, "feast": "", "since": 15 }, "r_shirt_windowpane": { "slot": "top", "level": 38, "price": 1150, "gems": 0, "feast": "", "since": 15 }, "r_shirt_denim": { "slot": "top", "level": 44, "price": 1850, "gems": 0, "feast": "", "since": 15 }, "r_shirt_corduroy": { "slot": "top", "level": 39, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_shirt_satin": { "slot": "top", "level": 61, "price": 7450, "gems": 0, "feast": "", "since": 15 }, "r_shirt_bee": { "slot": "top", "level": 72, "price": 9000, "gems": 0, "feast": "", "since": 15 }, "r_shirt_leaf": { "slot": "top", "level": 87, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_shirt_houndstooth": { "slot": "top", "level": 102, "price": 22000, "gems": 0, "feast": "", "since": 15 }, "r_camp_palm": { "slot": "top", "level": 4, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_camp_flower": { "slot": "top", "level": 16, "price": 175, "gems": 0, "feast": "", "since": 15 }, "r_camp_melon": { "slot": "top", "level": 34, "price": 820, "gems": 0, "feast": "", "since": 15 }, "r_camp_cactus": { "slot": "top", "level": 38, "price": 1150, "gems": 0, "feast": "", "since": 15 }, "r_camp_sunflower": { "slot": "top", "level": 47, "price": 2350, "gems": 0, "feast": "", "since": 15 }, "r_camp_turtle": { "slot": "top", "level": 68, "price": 7850, "gems": 0, "feast": "", "since": 15 }, "r_camp_avocado": { "slot": "top", "level": 98, "price": 19500, "gems": 0, "feast": "", "since": 15 }, "r_camp_sunset": { "slot": "top", "level": 58, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_blouse": { "slot": "top", "level": 6, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_blouse_cherry": { "slot": "top", "level": 21, "price": 310, "gems": 0, "feast": "", "since": 15 }, "r_blouse_tulip": { "slot": "top", "level": 22, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_blouse_dots": { "slot": "top", "level": 46, "price": 2150, "gems": 0, "feast": "", "since": 15 }, "r_blouse_satin": { "slot": "top", "level": 67, "price": 9450, "gems": 0, "feast": "", "since": 15 }, "r_blouse_velvet": { "slot": "top", "level": 82, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_blouse_meadow": { "slot": "top", "level": 47, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_puff": { "slot": "top", "level": 7, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_puff_gingham": { "slot": "top", "level": 28, "price": 500, "gems": 0, "feast": "", "since": 15 }, "r_puff_strawberry": { "slot": "top", "level": 46, "price": 2150, "gems": 0, "feast": "", "since": 15 }, "r_puff_bowtie": { "slot": "top", "level": 77, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_puff_satin": { "slot": "top", "level": 97, "price": 23500, "gems": 0, "feast": "", "since": 15 }, "r_tank": { "slot": "top", "level": 4, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_tank_wave": { "slot": "top", "level": 3, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_tank_sun": { "slot": "top", "level": 13, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_tank_palm": { "slot": "top", "level": 44, "price": 1850, "gems": 0, "feast": "", "since": 15 }, "r_tank_w10": { "slot": "top", "level": 45, "price": 2000, "gems": 0, "feast": "", "since": 15 }, "r_tank_rib": { "slot": "top", "level": 75, "price": 9800, "gems": 0, "feast": "", "since": 15 }, "r_vest": { "slot": "top", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_vest_widestripes": { "slot": "top", "level": 36, "price": 970, "gems": 0, "feast": "", "since": 15 }, "r_vest_sequins": { "slot": "top", "level": 46, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_sweater": { "slot": "top", "level": 17, "price": 195, "gems": 0, "feast": "", "since": 15 }, "r_sweater_fairisle": { "slot": "top", "level": 8, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_sweater_zigzag": { "slot": "top", "level": 16, "price": 175, "gems": 0, "feast": "", "since": 15 }, "r_sweater_checker": { "slot": "top", "level": 20, "price": 290, "gems": 0, "feast": "", "since": 15 }, "r_sweater_star": { "slot": "top", "level": 30, "price": 580, "gems": 0, "feast": "", "since": 15 }, "r_sweater_bear": { "slot": "top", "level": 47, "price": 2350, "gems": 0, "feast": "", "since": 15 }, "r_sweater_cat": { "slot": "top", "level": 55, "price": 4700, "gems": 0, "feast": "", "since": 15 }, "r_sweater_fox": { "slot": "top", "level": 43, "price": 1700, "gems": 0, "feast": "", "since": 15 }, "r_sweater_heart": { "slot": "top", "level": 55, "price": 4700, "gems": 0, "feast": "", "since": 15 }, "r_sweater_cow": { "slot": "top", "level": 58, "price": 5250, "gems": 0, "feast": "", "since": 15 }, "r_sweater_pastel": { "slot": "top", "level": 41, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_sweater_snowman_chr": { "slot": "top", "level": 7, "price": 310, "gems": 0, "feast": "christmas", "since": 15 }, "r_sweater_snowflake_chr": { "slot": "top", "level": 6, "price": 120, "gems": 0, "feast": "christmas", "since": 15 }, "r_sweater_gift_chr": { "slot": "top", "level": 1, "price": 155, "gems": 0, "feast": "christmas", "since": 15 }, "r_sweater_heart_val": { "slot": "top", "level": 4, "price": 220, "gems": 0, "feast": "valentine", "since": 15 }, "r_vsweater": { "slot": "top", "level": 25, "price": 410, "gems": 0, "feast": "", "since": 15 }, "r_vsweater_argyle": { "slot": "top", "level": 67, "price": 7550, "gems": 0, "feast": "", "since": 15 }, "r_vsweater_trio": { "slot": "top", "level": 83, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_vsweater_velvet": { "slot": "top", "level": 111, "price": 35000, "gems": 0, "feast": "", "since": 15 }, "r_nturtle": { "slot": "top", "level": 11, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_turtle_stripes": { "slot": "top", "level": 34, "price": 820, "gems": 0, "feast": "", "since": 15 }, "r_turtle_sequins": { "slot": "top", "level": 37, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_turtle_velvet": { "slot": "top", "level": 99, "price": 25500, "gems": 0, "feast": "", "since": 15 }, "r_nhoodie": { "slot": "top", "level": 19, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_cat": { "slot": "top", "level": 21, "price": 310, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_dog": { "slot": "top", "level": 19, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_panda": { "slot": "top", "level": 41, "price": 1500, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_frog": { "slot": "top", "level": 33, "price": 750, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_wwoof": { "slot": "top", "level": 60, "price": 5700, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_wmeow": { "slot": "top", "level": 66, "price": 7250, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_wrescue": { "slot": "top", "level": 65, "price": 7000, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_camo": { "slot": "top", "level": 71, "price": 8750, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_tiger": { "slot": "top", "level": 89, "price": 14500, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_fleece": { "slot": "top", "level": 78, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_hoodie_tiedye": { "slot": "top", "level": 50, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_hoodie_aurora": { "slot": "top", "level": 51, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_hoodie_pumpkin_hal": { "slot": "top", "level": 2, "price": 175, "gems": 0, "feast": "halloween", "since": 15 }, "r_sweatshirt": { "slot": "top", "level": 14, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_fox": { "slot": "top", "level": 10, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_bunny": { "slot": "top", "level": 23, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_owl": { "slot": "top", "level": 23, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_horse": { "slot": "top", "level": 29, "price": 540, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_wpawclub": { "slot": "top", "level": 36, "price": 970, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_wbekind": { "slot": "top", "level": 50, "price": 2900, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_wvetteam": { "slot": "top", "level": 72, "price": 9000, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_checker": { "slot": "top", "level": 89, "price": 14500, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_splash": { "slot": "top", "level": 80, "price": 11500, "gems": 0, "feast": "", "since": 15 }, "r_sweatshirt_marble": { "slot": "top", "level": 53, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_jersey_w07": { "slot": "top", "level": 23, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_jersey_w10": { "slot": "top", "level": 35, "price": 890, "gems": 0, "feast": "", "since": 15 }, "r_jersey_w23": { "slot": "top", "level": 59, "price": 5500, "gems": 0, "feast": "", "since": 15 }, "r_jersey_vstripes": { "slot": "top", "level": 83, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_jersey_diamonds": { "slot": "top", "level": 95, "price": 18000, "gems": 0, "feast": "", "since": 15 }, "r_jersey_w99": { "slot": "top", "level": 105, "price": 24000, "gems": 0, "feast": "", "since": 15 }, "r_basket_w23": { "slot": "top", "level": 29, "price": 540, "gems": 0, "feast": "", "since": 15 }, "r_basket_w99": { "slot": "top", "level": 59, "price": 5500, "gems": 0, "feast": "", "since": 15 }, "r_basket_w07": { "slot": "top", "level": 90, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_basket_bolt": { "slot": "top", "level": 112, "price": 29000, "gems": 0, "feast": "", "since": 15 }, "r_nscrubs": { "slot": "top", "level": 5, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_scrubs_paw": { "slot": "top", "level": 10, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_scrubs_bone": { "slot": "top", "level": 52, "price": 3500, "gems": 0, "feast": "", "since": 15 }, "r_scrubs_cat": { "slot": "top", "level": 69, "price": 8200, "gems": 0, "feast": "", "since": 15 }, "r_scrubs_cross": { "slot": "top", "level": 101, "price": 21500, "gems": 0, "feast": "", "since": 15 }, "r_wrap": { "slot": "top", "level": 21, "price": 310, "gems": 0, "feast": "", "since": 15 }, "r_wrap_leopard": { "slot": "top", "level": 57, "price": 5050, "gems": 0, "feast": "", "since": 15 }, "r_wrap_butterfly": { "slot": "top", "level": 103, "price": 22500, "gems": 0, "feast": "", "since": 15 }, "r_wrap_satin": { "slot": "top", "level": 114, "price": 38000, "gems": 0, "feast": "", "since": 15 }, "r_peplum": { "slot": "top", "level": 42, "price": 1600, "gems": 0, "feast": "", "since": 15 }, "r_peplum_dots": { "slot": "top", "level": 60, "price": 5700, "gems": 0, "feast": "", "since": 15 }, "r_peplum_velvet": { "slot": "top", "level": 98, "price": 24500, "gems": 0, "feast": "", "since": 15 }, "r_peplum_satin": { "slot": "top", "level": 118, "price": 42500, "gems": 0, "feast": "", "since": 15 }, "r_tunic": { "slot": "top", "level": 17, "price": 195, "gems": 0, "feast": "", "since": 15 }, "r_tunic_nordic": { "slot": "top", "level": 54, "price": 4250, "gems": 0, "feast": "", "since": 15 }, "r_tunic_feather": { "slot": "top", "level": 91, "price": 15500, "gems": 0, "feast": "", "since": 15 }, "r_tunic_meadow": { "slot": "top", "level": 62, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_ruffle": { "slot": "top", "level": 42, "price": 1600, "gems": 0, "feast": "", "since": 15 }, "r_ruffle_pinstripes": { "slot": "top", "level": 95, "price": 18000, "gems": 0, "feast": "", "since": 15 }, "r_ruffle_tulle": { "slot": "top", "level": 62, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_kimono": { "slot": "top", "level": 39, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_kimono_cherry": { "slot": "top", "level": 70, "price": 8550, "gems": 0, "feast": "", "since": 15 }, "r_kimono_flower": { "slot": "top", "level": 88, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_kimono_waves": { "slot": "top", "level": 97, "price": 19000, "gems": 0, "feast": "", "since": 15 }, "r_kimono_sunset": { "slot": "top", "level": 64, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_kimono_cloud_lun": { "slot": "top", "level": 7, "price": 135, "gems": 0, "feast": "lunar", "since": 15 }, "r_knitvest": { "slot": "top", "level": 27, "price": 470, "gems": 0, "feast": "", "since": 15 }, "r_knitvest_argyle": { "slot": "top", "level": 51, "price": 3200, "gems": 0, "feast": "", "since": 15 }, "r_knitvest_fairisle": { "slot": "top", "level": 84, "price": 12500, "gems": 0, "feast": "", "since": 15 }, "r_knitvest_checker": { "slot": "top", "level": 106, "price": 24500, "gems": 0, "feast": "", "since": 15 }, "r_henley": { "slot": "top", "level": 8, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_henley_stripes": { "slot": "top", "level": 53, "price": 3850, "gems": 0, "feast": "", "since": 15 }, "r_henley_fleece": { "slot": "top", "level": 99, "price": 20000, "gems": 0, "feast": "", "since": 15 }, "r_cowl": { "slot": "top", "level": 48, "price": 2500, "gems": 0, "feast": "", "since": 15 }, "r_cowl_velvet": { "slot": "top", "level": 42, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_cowl_sequins": { "slot": "top", "level": 64, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_teedress": { "slot": "top", "level": 3, "price": 60, "gems": 0, "feast": "", "since": 15 }, "r_teedress_stripes": { "slot": "top", "level": 12, "price": 185, "gems": 0, "feast": "", "since": 15 }, "r_teedress_cat": { "slot": "top", "level": 26, "price": 750, "gems": 0, "feast": "", "since": 15 }, "r_teedress_whappy": { "slot": "top", "level": 73, "price": 16000, "gems": 0, "feast": "", "since": 15 }, "r_teedress_tiedye": { "slot": "top", "level": 53, "price": 0, "gems": 50, "feast": "", "since": 15 }, "r_sundress_daisy": { "slot": "top", "level": 6, "price": 85, "gems": 0, "feast": "", "since": 15 }, "r_sundress_lemon": { "slot": "top", "level": 9, "price": 125, "gems": 0, "feast": "", "since": 15 }, "r_sundress_gingham": { "slot": "top", "level": 32, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_sundress_sunflower": { "slot": "top", "level": 55, "price": 8100, "gems": 0, "feast": "", "since": 15 }, "r_sundress_melon": { "slot": "top", "level": 74, "price": 16500, "gems": 0, "feast": "", "since": 15 }, "r_sundress_meadow": { "slot": "top", "level": 45, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_skater": { "slot": "top", "level": 8, "price": 110, "gems": 0, "feast": "", "since": 15 }, "r_skater_bigdots": { "slot": "top", "level": 25, "price": 700, "gems": 0, "feast": "", "since": 15 }, "r_skater_tartan": { "slot": "top", "level": 71, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_skater_velvet": { "slot": "top", "level": 47, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_skater_star": { "slot": "top", "level": 107, "price": 43500, "gems": 0, "feast": "", "since": 15 }, "r_gown": { "slot": "top", "level": 70, "price": 14500, "gems": 0, "feast": "", "since": 15 }, "r_gown_velvet": { "slot": "top", "level": 86, "price": 29000, "gems": 0, "feast": "", "since": 15 }, "r_gown_sequins": { "slot": "top", "level": 59, "price": 0, "gems": 55, "feast": "", "since": 15 }, "r_gown_galaxy": { "slot": "top", "level": 64, "price": 0, "gems": 55, "feast": "", "since": 15 }, "r_gown_aurora": { "slot": "top", "level": 65, "price": 0, "gems": 60, "feast": "", "since": 15 }, "r_shirtdress": { "slot": "top", "level": 20, "price": 490, "gems": 0, "feast": "", "since": 15 }, "r_shirtdress_gingham": { "slot": "top", "level": 37, "price": 1850, "gems": 0, "feast": "", "since": 15 }, "r_shirtdress_pinstripes": { "slot": "top", "level": 78, "price": 18500, "gems": 0, "feast": "", "since": 15 }, "r_shirtdress_denim": { "slot": "top", "level": 107, "price": 43500, "gems": 0, "feast": "", "since": 15 }, "r_princess": { "slot": "top", "level": 76, "price": 17500, "gems": 0, "feast": "", "since": 15 }, "r_princess_tulle": { "slot": "top", "level": 103, "price": 39000, "gems": 0, "feast": "", "since": 15 }, "r_princess_velvet": { "slot": "top", "level": 114, "price": 65500, "gems": 0, "feast": "", "since": 15 }, "r_princess_pastel": { "slot": "top", "level": 65, "price": 0, "gems": 60, "feast": "", "since": 15 }, "r_princess_star": { "slot": "top", "level": 66, "price": 0, "gems": 50, "feast": "", "since": 15 }, "r_pinafore": { "slot": "top", "level": 16, "price": 300, "gems": 0, "feast": "", "since": 15 }, "r_pinafore_denim": { "slot": "top", "level": 33, "price": 1300, "gems": 0, "feast": "", "since": 15 }, "r_pinafore_plaid": { "slot": "top", "level": 65, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_pinafore_mushroom": { "slot": "top", "level": 104, "price": 40000, "gems": 0, "feast": "", "since": 15 }, "r_sweaterdress": { "slot": "top", "level": 20, "price": 490, "gems": 0, "feast": "", "since": 15 }, "r_sweaterdress_nordic": { "slot": "top", "level": 56, "price": 8400, "gems": 0, "feast": "", "since": 15 }, "r_sweaterdress_stripes": { "slot": "top", "level": 93, "price": 29000, "gems": 0, "feast": "", "since": 15 }, "r_sweaterdress_zigzag": { "slot": "top", "level": 108, "price": 44500, "gems": 0, "feast": "", "since": 15 }, "r_maxi_palm": { "slot": "top", "level": 33, "price": 1300, "gems": 0, "feast": "", "since": 15 }, "r_maxi_flower": { "slot": "top", "level": 63, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_maxi_waves": { "slot": "top", "level": 79, "price": 19000, "gems": 0, "feast": "", "since": 15 }, "r_maxi_ocean": { "slot": "top", "level": 61, "price": 0, "gems": 55, "feast": "", "since": 15 }, "r_maxi_sunset": { "slot": "top", "level": 63, "price": 0, "gems": 55, "feast": "", "since": 15 }, "r_tutudress": { "slot": "top", "level": 61, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_tutudress_star": { "slot": "top", "level": 51, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_tutudress_sequins": { "slot": "top", "level": 61, "price": 0, "gems": 55, "feast": "", "since": 15 }, "r_tutudress_heart_val": { "slot": "top", "level": 3, "price": 140, "gems": 0, "feast": "valentine", "since": 15 }, "r_nbunad": { "slot": "top", "level": 35, "price": 1550, "gems": 0, "feast": "", "since": 15 }, "r_bunad_nordic": { "slot": "top", "level": 81, "price": 20000, "gems": 0, "feast": "", "since": 15 }, "r_bunad_fairisle": { "slot": "top", "level": 110, "price": 47000, "gems": 0, "feast": "", "since": 15 }, "r_bunad_may": { "slot": "top", "level": 7, "price": 530, "gems": 0, "feast": "may", "since": 15 }, "r_robe": { "slot": "top", "level": 26, "price": 750, "gems": 0, "feast": "", "since": 15 }, "r_robe_cloud": { "slot": "top", "level": 44, "price": 3200, "gems": 0, "feast": "", "since": 15 }, "r_robe_duck": { "slot": "top", "level": 94, "price": 30000, "gems": 0, "feast": "", "since": 15 }, "r_robe_stripes": { "slot": "top", "level": 109, "price": 46000, "gems": 0, "feast": "", "since": 15 }, "r_partydress": { "slot": "top", "level": 28, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_partydress_velvet": { "slot": "top", "level": 92, "price": 35000, "gems": 0, "feast": "", "since": 15 }, "r_partydress_satin": { "slot": "top", "level": 116, "price": 69500, "gems": 0, "feast": "", "since": 15 }, "r_partydress_new": { "slot": "top", "level": 3, "price": 140, "gems": 0, "feast": "newyear", "since": 15 }, "r_jumpsuit": { "slot": "top", "level": 32, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_jumpsuit_dots": { "slot": "top", "level": 69, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_jumpsuit_satin": { "slot": "top", "level": 100, "price": 45000, "gems": 0, "feast": "", "since": 15 }, "r_jumpsuit_velvet": { "slot": "top", "level": 62, "price": 0, "gems": 55, "feast": "", "since": 15 }, "r_boiler": { "slot": "top", "level": 10, "price": 140, "gems": 0, "feast": "", "since": 15 }, "r_boiler_denim": { "slot": "top", "level": 37, "price": 1850, "gems": 0, "feast": "", "since": 15 }, "r_boiler_paw": { "slot": "top", "level": 85, "price": 22500, "gems": 0, "feast": "", "since": 15 }, "r_boiler_camo": { "slot": "top", "level": 101, "price": 37000, "gems": 0, "feast": "", "since": 15 }, "r_playsuit": { "slot": "top", "level": 15, "price": 270, "gems": 0, "feast": "", "since": 15 }, "r_playsuit_lemon": { "slot": "top", "level": 37, "price": 1850, "gems": 0, "feast": "", "since": 15 }, "r_playsuit_gingham": { "slot": "top", "level": 66, "price": 12500, "gems": 0, "feast": "", "since": 15 }, "r_playsuit_cactus": { "slot": "top", "level": 104, "price": 40000, "gems": 0, "feast": "", "since": 15 }, "r_onesie": { "slot": "top", "level": 31, "price": 1100, "gems": 0, "feast": "", "since": 15 }, "r_onesie_cow": { "slot": "top", "level": 57, "price": 8750, "gems": 0, "feast": "", "since": 15 }, "r_onesie_leopard": { "slot": "top", "level": 64, "price": 11500, "gems": 0, "feast": "", "since": 15 }, "r_onesie_tiger": { "slot": "top", "level": 79, "price": 19000, "gems": 0, "feast": "", "since": 15 }, "r_onesie_moon": { "slot": "top", "level": 82, "price": 20500, "gems": 0, "feast": "", "since": 15 }, "r_onesie_pastel": { "slot": "top", "level": 55, "price": 0, "gems": 50, "feast": "", "since": 15 }, "r_onesie_tree_chr": { "slot": "top", "level": 1, "price": 270, "gems": 0, "feast": "christmas", "since": 15 }, "r_skisuit": { "slot": "top", "level": 58, "price": 9100, "gems": 0, "feast": "", "since": 15 }, "r_skisuit_bigdots": { "slot": "top", "level": 77, "price": 18000, "gems": 0, "feast": "", "since": 15 }, "r_skisuit_aurora": { "slot": "top", "level": 58, "price": 0, "gems": 55, "feast": "", "since": 15 }, "r_skisuit_chevron": { "slot": "top", "level": 118, "price": 58500, "gems": 0, "feast": "", "since": 15 }, "r_denim": { "slot": "over", "level": 2, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_denim_paw": { "slot": "over", "level": 15, "price": 220, "gems": 0, "feast": "", "since": 15 }, "r_denim_flower": { "slot": "over", "level": 28, "price": 730, "gems": 0, "feast": "", "since": 15 }, "r_denim_sun": { "slot": "over", "level": 56, "price": 7100, "gems": 0, "feast": "", "since": 15 }, "r_denim_cat": { "slot": "over", "level": 74, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_bomber": { "slot": "over", "level": 18, "price": 320, "gems": 0, "feast": "", "since": 15 }, "r_bomber_fox": { "slot": "over", "level": 26, "price": 630, "gems": 0, "feast": "", "since": 15 }, "r_bomber_planet": { "slot": "over", "level": 47, "price": 3400, "gems": 0, "feast": "", "since": 15 }, "r_bomber_velvet": { "slot": "over", "level": 38, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_bomber_galaxy": { "slot": "over", "level": 51, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_puffer": { "slot": "over", "level": 4, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_puffer_widestripes": { "slot": "over", "level": 31, "price": 920, "gems": 0, "feast": "", "since": 15 }, "r_puffer_camo": { "slot": "over", "level": 37, "price": 1550, "gems": 0, "feast": "", "since": 15 }, "r_puffer_satin": { "slot": "over", "level": 64, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_puffer_sunset": { "slot": "over", "level": 59, "price": 0, "gems": 50, "feast": "", "since": 15 }, "r_rain": { "slot": "over", "level": 1, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_rain_dots": { "slot": "over", "level": 13, "price": 175, "gems": 0, "feast": "", "since": 15 }, "r_rain_drop": { "slot": "over", "level": 25, "price": 590, "gems": 0, "feast": "", "since": 15 }, "r_rain_cloud": { "slot": "over", "level": 41, "price": 2150, "gems": 0, "feast": "", "since": 15 }, "r_rain_duck": { "slot": "over", "level": 77, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_blazer": { "slot": "over", "level": 17, "price": 290, "gems": 0, "feast": "", "since": 15 }, "r_blazer_pinstripes": { "slot": "over", "level": 43, "price": 2500, "gems": 0, "feast": "", "since": 15 }, "r_blazer_houndstooth": { "slot": "over", "level": 59, "price": 8000, "gems": 0, "feast": "", "since": 15 }, "r_blazer_velvet": { "slot": "over", "level": 49, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_blazer_sequins": { "slot": "over", "level": 62, "price": 0, "gems": 50, "feast": "", "since": 15 }, "r_coat": { "slot": "over", "level": 20, "price": 420, "gems": 0, "feast": "", "since": 15 }, "r_coat_windowpane": { "slot": "over", "level": 54, "price": 6200, "gems": 0, "feast": "", "since": 15 }, "r_coat_houndstooth": { "slot": "over", "level": 91, "price": 23000, "gems": 0, "feast": "", "since": 15 }, "r_coat_plaid": { "slot": "over", "level": 114, "price": 44500, "gems": 0, "feast": "", "since": 15 }, "r_parka": { "slot": "over", "level": 9, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_parka_camo": { "slot": "over", "level": 24, "price": 550, "gems": 0, "feast": "", "since": 15 }, "r_parka_corduroy": { "slot": "over", "level": 80, "price": 16500, "gems": 0, "feast": "", "since": 15 }, "r_parka_bear": { "slot": "over", "level": 96, "price": 26500, "gems": 0, "feast": "", "since": 15 }, "r_biker": { "slot": "over", "level": 16, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_biker_bolt": { "slot": "over", "level": 44, "price": 2700, "gems": 0, "feast": "", "since": 15 }, "r_biker_snake": { "slot": "over", "level": 72, "price": 13000, "gems": 0, "feast": "", "since": 15 }, "r_biker_dino": { "slot": "over", "level": 103, "price": 33000, "gems": 0, "feast": "", "since": 15 }, "r_biker_velvet": { "slot": "over", "level": 64, "price": 0, "gems": 50, "feast": "", "since": 15 }, "r_fleece": { "slot": "over", "level": 5, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_fleece_nordic": { "slot": "over", "level": 21, "price": 450, "gems": 0, "feast": "", "since": 15 }, "r_fleece_checker": { "slot": "over", "level": 53, "price": 5650, "gems": 0, "feast": "", "since": 15 }, "r_fleece_cow": { "slot": "over", "level": 79, "price": 16000, "gems": 0, "feast": "", "since": 15 }, "r_cardigan": { "slot": "over", "level": 1, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_cardigan_fairisle": { "slot": "over", "level": 9, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_cardigan_heart": { "slot": "over", "level": 23, "price": 510, "gems": 0, "feast": "", "since": 15 }, "r_cardigan_diamonds": { "slot": "over", "level": 62, "price": 9000, "gems": 0, "feast": "", "since": 15 }, "r_cardigan_daisy": { "slot": "over", "level": 75, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_openhoodie": { "slot": "over", "level": 2, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_openhoodie_cat": { "slot": "over", "level": 8, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_openhoodie_dog": { "slot": "over", "level": 34, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_openhoodie_tiger": { "slot": "over", "level": 58, "price": 7650, "gems": 0, "feast": "", "since": 15 }, "r_openhoodie_splash": { "slot": "over", "level": 82, "price": 17500, "gems": 0, "feast": "", "since": 15 }, "r_puffvest": { "slot": "over", "level": 7, "price": 85, "gems": 0, "feast": "", "since": 15 }, "r_puffvest_chevron": { "slot": "over", "level": 40, "price": 2000, "gems": 0, "feast": "", "since": 15 }, "r_puffvest_corduroy": { "slot": "over", "level": 84, "price": 18500, "gems": 0, "feast": "", "since": 15 }, "r_varsity": { "slot": "over", "level": 10, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_varsity_paw": { "slot": "over", "level": 50, "price": 4250, "gems": 0, "feast": "", "since": 15 }, "r_varsity_star": { "slot": "over", "level": 61, "price": 8650, "gems": 0, "feast": "", "since": 15 }, "r_varsity_unicorn": { "slot": "over", "level": 111, "price": 41000, "gems": 0, "feast": "", "since": 15 }, "r_labcoat": { "slot": "over", "level": 3, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_labcoat_paw": { "slot": "over", "level": 38, "price": 1700, "gems": 0, "feast": "", "since": 15 }, "r_labcoat_thinstripes": { "slot": "over", "level": 86, "price": 19500, "gems": 0, "feast": "", "since": 15 }, "r_poncho": { "slot": "over", "level": 19, "price": 370, "gems": 0, "feast": "", "since": 15 }, "r_poncho_zigzag": { "slot": "over", "level": 36, "price": 1400, "gems": 0, "feast": "", "since": 15 }, "r_poncho_nordic": { "slot": "over", "level": 45, "price": 2900, "gems": 0, "feast": "", "since": 15 }, "r_poncho_llama": { "slot": "over", "level": 100, "price": 30500, "gems": 0, "feast": "", "since": 15 }, "r_poncho_fairisle": { "slot": "over", "level": 109, "price": 38500, "gems": 0, "feast": "", "since": 15 }, "r_track": { "slot": "over", "level": 4, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_track_wave": { "slot": "over", "level": 29, "price": 780, "gems": 0, "feast": "", "since": 15 }, "r_track_zigzag": { "slot": "over", "level": 66, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_track_velvet": { "slot": "over", "level": 87, "price": 25000, "gems": 0, "feast": "", "since": 15 }, "r_denimvest": { "slot": "over", "level": 6, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_denimvest_peace": { "slot": "over", "level": 48, "price": 3650, "gems": 0, "feast": "", "since": 15 }, "r_denimvest_butterfly": { "slot": "over", "level": 101, "price": 31000, "gems": 0, "feast": "", "since": 15 }, "r_waistcoat": { "slot": "over", "level": 12, "price": 155, "gems": 0, "feast": "", "since": 15 }, "r_waistcoat_pinstripes": { "slot": "over", "level": 30, "price": 840, "gems": 0, "feast": "", "since": 15 }, "r_waistcoat_tartan": { "slot": "over", "level": 51, "price": 4650, "gems": 0, "feast": "", "since": 15 }, "r_waistcoat_satin": { "slot": "over", "level": 94, "price": 31500, "gems": 0, "feast": "", "since": 15 }, "r_waistcoat_may": { "slot": "over", "level": 1, "price": 220, "gems": 0, "feast": "may", "since": 15 }, "r_longcardigan": { "slot": "over", "level": 11, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_longcardigan_checker": { "slot": "over", "level": 33, "price": 1100, "gems": 0, "feast": "", "since": 15 }, "r_longcardigan_plaid": { "slot": "over", "level": 67, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_longcardigan_leaf": { "slot": "over", "level": 105, "price": 35000, "gems": 0, "feast": "", "since": 15 }, "r_ntail": { "slot": "over", "level": 70, "price": 12500, "gems": 0, "feast": "", "since": 15 }, "r_tail_velvet": { "slot": "over", "level": 98, "price": 35500, "gems": 0, "feast": "", "since": 15 }, "r_tail_sequins": { "slot": "over", "level": 65, "price": 0, "gems": 50, "feast": "", "since": 15 }, "r_tail_star": { "slot": "over", "level": 66, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_slim": { "slot": "low", "level": 3, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_slim_leather": { "slot": "low", "level": 22, "price": 300, "gems": 0, "feast": "", "since": 15 }, "r_slim_cotton": { "slot": "low", "level": 40, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_slim_pinstripes": { "slot": "low", "level": 91, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_straight": { "slot": "low", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_straight_corduroy": { "slot": "low", "level": 7, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_straight_plaid": { "slot": "low", "level": 26, "price": 400, "gems": 0, "feast": "", "since": 15 }, "r_straight_velvet": { "slot": "low", "level": 28, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_straight_cow": { "slot": "low", "level": 78, "price": 9700, "gems": 0, "feast": "", "since": 15 }, "r_wide_denim": { "slot": "low", "level": 25, "price": 370, "gems": 0, "feast": "", "since": 15 }, "r_wide_pinstripes": { "slot": "low", "level": 45, "price": 1800, "gems": 0, "feast": "", "since": 15 }, "r_wide_satin": { "slot": "low", "level": 59, "price": 6250, "gems": 0, "feast": "", "since": 15 }, "r_wide_flower": { "slot": "low", "level": 76, "price": 9150, "gems": 0, "feast": "", "since": 15 }, "r_wide_tiedye": { "slot": "low", "level": 47, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_flared": { "slot": "low", "level": 19, "price": 230, "gems": 0, "feast": "", "since": 15 }, "r_flared_velvet": { "slot": "low", "level": 46, "price": 2450, "gems": 0, "feast": "", "since": 15 }, "r_flared_zigzag": { "slot": "low", "level": 69, "price": 7450, "gems": 0, "feast": "", "since": 15 }, "r_flared_daisy": { "slot": "low", "level": 96, "price": 16500, "gems": 0, "feast": "", "since": 15 }, "r_flared_sequins": { "slot": "low", "level": 53, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_joggers": { "slot": "low", "level": 5, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_joggers_camo": { "slot": "low", "level": 9, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_joggers_paw": { "slot": "low", "level": 41, "price": 1350, "gems": 0, "feast": "", "since": 15 }, "r_joggers_velvet": { "slot": "low", "level": 31, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_joggers_galaxy": { "slot": "low", "level": 49, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_cargo": { "slot": "low", "level": 19, "price": 230, "gems": 0, "feast": "", "since": 15 }, "r_cargo_camo": { "slot": "low", "level": 52, "price": 3200, "gems": 0, "feast": "", "since": 15 }, "r_cargo_denim": { "slot": "low", "level": 105, "price": 21500, "gems": 0, "feast": "", "since": 15 }, "r_rolled": { "slot": "low", "level": 10, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_rolled_gingham": { "slot": "low", "level": 38, "price": 1050, "gems": 0, "feast": "", "since": 15 }, "r_rolled_corduroy": { "slot": "low", "level": 81, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_shorts_denim": { "slot": "low", "level": 15, "price": 140, "gems": 0, "feast": "", "since": 15 }, "r_shorts_gingham": { "slot": "low", "level": 28, "price": 460, "gems": 0, "feast": "", "since": 15 }, "r_shorts_palm": { "slot": "low", "level": 34, "price": 740, "gems": 0, "feast": "", "since": 15 }, "r_shorts_turtle": { "slot": "low", "level": 68, "price": 7150, "gems": 0, "feast": "", "since": 15 }, "r_shorts_lemon": { "slot": "low", "level": 82, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_longshorts": { "slot": "low", "level": 6, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_longshorts_denim": { "slot": "low", "level": 24, "price": 340, "gems": 0, "feast": "", "since": 15 }, "r_longshorts_plaid": { "slot": "low", "level": 50, "price": 2650, "gems": 0, "feast": "", "since": 15 }, "r_longshorts_wave": { "slot": "low", "level": 99, "price": 18500, "gems": 0, "feast": "", "since": 15 }, "r_bike": { "slot": "low", "level": 7, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_bike_leopard": { "slot": "low", "level": 49, "price": 2450, "gems": 0, "feast": "", "since": 15 }, "r_bike_sunset": { "slot": "low", "level": 48, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_leggings": { "slot": "low", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_leggings_zebra": { "slot": "low", "level": 8, "price": 60, "gems": 0, "feast": "", "since": 15 }, "r_leggings_cat": { "slot": "low", "level": 17, "price": 180, "gems": 0, "feast": "", "since": 15 }, "r_leggings_star": { "slot": "low", "level": 37, "price": 960, "gems": 0, "feast": "", "since": 15 }, "r_leggings_scales": { "slot": "low", "level": 53, "price": 3500, "gems": 0, "feast": "", "since": 15 }, "r_leggings_galaxy": { "slot": "low", "level": 35, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_leggings_aurora": { "slot": "low", "level": 40, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_balloon": { "slot": "low", "level": 29, "price": 490, "gems": 0, "feast": "", "since": 15 }, "r_balloon_feather": { "slot": "low", "level": 66, "price": 6600, "gems": 0, "feast": "", "since": 15 }, "r_balloon_velvet": { "slot": "low", "level": 62, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_culottes": { "slot": "low", "level": 20, "price": 260, "gems": 0, "feast": "", "since": 15 }, "r_culottes_dots": { "slot": "low", "level": 65, "price": 6350, "gems": 0, "feast": "", "since": 15 }, "r_culottes_satin": { "slot": "low", "level": 111, "price": 32000, "gems": 0, "feast": "", "since": 15 }, "r_sweats": { "slot": "low", "level": 4, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_sweats_moon": { "slot": "low", "level": 23, "price": 320, "gems": 0, "feast": "", "since": 15 }, "r_sweats_bone": { "slot": "low", "level": 47, "price": 2100, "gems": 0, "feast": "", "since": 15 }, "r_sweats_plaid": { "slot": "low", "level": 95, "price": 16000, "gems": 0, "feast": "", "since": 15 }, "r_ndungaree": { "slot": "low", "level": 6, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_dungaree_corduroy": { "slot": "low", "level": 32, "price": 620, "gems": 0, "feast": "", "since": 15 }, "r_dungaree_cow": { "slot": "low", "level": 61, "price": 5400, "gems": 0, "feast": "", "since": 15 }, "r_dungaree_strawberry": { "slot": "low", "level": 101, "price": 19500, "gems": 0, "feast": "", "since": 15 }, "r_dungshorts": { "slot": "low", "level": 18, "price": 200, "gems": 0, "feast": "", "since": 15 }, "r_dungshorts_corduroy": { "slot": "low", "level": 56, "price": 4400, "gems": 0, "feast": "", "since": 15 }, "r_dungshorts_flower": { "slot": "low", "level": 100, "price": 19000, "gems": 0, "feast": "", "since": 15 }, "r_ripped": { "slot": "low", "level": 15, "price": 140, "gems": 0, "feast": "", "since": 15 }, "r_ripped_splash": { "slot": "low", "level": 86, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_sidestripe": { "slot": "low", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_sidestripe_velvet": { "slot": "low", "level": 79, "price": 12500, "gems": 0, "feast": "", "since": 15 }, "r_sportshorts": { "slot": "low", "level": 4, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_sportshorts_vstripes": { "slot": "low", "level": 39, "price": 1150, "gems": 0, "feast": "", "since": 15 }, "r_sportshorts_bolt": { "slot": "low", "level": 77, "price": 9400, "gems": 0, "feast": "", "since": 15 }, "r_chaps": { "slot": "low", "level": 36, "price": 880, "gems": 0, "feast": "", "since": 15 }, "r_chaps_cow": { "slot": "low", "level": 115, "price": 28500, "gems": 0, "feast": "", "since": 15 }, "r_aline": { "slot": "low", "level": 3, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_aline_gingham": { "slot": "low", "level": 21, "price": 270, "gems": 0, "feast": "", "since": 15 }, "r_aline_cherry": { "slot": "low", "level": 33, "price": 650, "gems": 0, "feast": "", "since": 15 }, "r_aline_corduroy": { "slot": "low", "level": 54, "price": 3700, "gems": 0, "feast": "", "since": 15 }, "r_aline_tartan": { "slot": "low", "level": 75, "price": 8550, "gems": 0, "feast": "", "since": 15 }, "r_pleated": { "slot": "low", "level": 3, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_pleated_tartan": { "slot": "low", "level": 14, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_pleated_houndstooth": { "slot": "low", "level": 43, "price": 1500, "gems": 0, "feast": "", "since": 15 }, "r_pleated_satin": { "slot": "low", "level": 67, "price": 8250, "gems": 0, "feast": "", "since": 15 }, "r_pleated_sailor": { "slot": "low", "level": 84, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_mini": { "slot": "low", "level": 11, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_mini_corduroy": { "slot": "low", "level": 23, "price": 310, "gems": 0, "feast": "", "since": 15 }, "r_mini_plaid": { "slot": "low", "level": 42, "price": 1400, "gems": 0, "feast": "", "since": 15 }, "r_mini_leather": { "slot": "low", "level": 90, "price": 13000, "gems": 0, "feast": "", "since": 15 }, "r_midi": { "slot": "low", "level": 10, "price": 70, "gems": 0, "feast": "", "since": 15 }, "r_midi_flower": { "slot": "low", "level": 30, "price": 500, "gems": 0, "feast": "", "since": 15 }, "r_midi_leopard": { "slot": "low", "level": 60, "price": 5000, "gems": 0, "feast": "", "since": 15 }, "r_midi_velvet": { "slot": "low", "level": 59, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_nlongskirt": { "slot": "low", "level": 8, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_longskirt_sunflower": { "slot": "low", "level": 27, "price": 410, "gems": 0, "feast": "", "since": 15 }, "r_longskirt_waves": { "slot": "low", "level": 70, "price": 7450, "gems": 0, "feast": "", "since": 15 }, "r_longskirt_meadow": { "slot": "low", "level": 58, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_tutu": { "slot": "low", "level": 35, "price": 780, "gems": 0, "feast": "", "since": 15 }, "r_tutu_star": { "slot": "low", "level": 46, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_tutu_sequins": { "slot": "low", "level": 63, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_tutu_snowflake_chr": { "slot": "low", "level": 7, "price": 120, "gems": 0, "feast": "christmas", "since": 15 }, "r_pencil": { "slot": "low", "level": 31, "price": 550, "gems": 0, "feast": "", "since": 15 }, "r_pencil_pinstripes": { "slot": "low", "level": 62, "price": 5400, "gems": 0, "feast": "", "since": 15 }, "r_pencil_leather": { "slot": "low", "level": 116, "price": 28000, "gems": 0, "feast": "", "since": 15 }, "r_tiered": { "slot": "low", "level": 13, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_tiered_bigdots": { "slot": "low", "level": 48, "price": 2200, "gems": 0, "feast": "", "since": 15 }, "r_tiered_tulip": { "slot": "low", "level": 74, "price": 8300, "gems": 0, "feast": "", "since": 15 }, "r_tiered_tiedye": { "slot": "low", "level": 57, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_wrapskirt": { "slot": "low", "level": 13, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_wrapskirt_palm": { "slot": "low", "level": 58, "price": 4600, "gems": 0, "feast": "", "since": 15 }, "r_wrapskirt_chevron": { "slot": "low", "level": 107, "price": 22000, "gems": 0, "feast": "", "since": 15 }, "r_dungdress": { "slot": "low", "level": 16, "price": 150, "gems": 0, "feast": "", "since": 15 }, "r_dungdress_corduroy": { "slot": "low", "level": 55, "price": 4100, "gems": 0, "feast": "", "since": 15 }, "r_dungdress_mushroom": { "slot": "low", "level": 94, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_denimskirt": { "slot": "low", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_denimskirt_heart": { "slot": "low", "level": 29, "price": 470, "gems": 0, "feast": "", "since": 15 }, "r_denimskirt_star": { "slot": "low", "level": 92, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_bubble": { "slot": "low", "level": 44, "price": 1600, "gems": 0, "feast": "", "since": 15 }, "r_bubble_dots": { "slot": "low", "level": 110, "price": 24000, "gems": 0, "feast": "", "since": 15 }, "r_bubble_velvet": { "slot": "low", "level": 119, "price": 38000, "gems": 0, "feast": "", "since": 15 }, "r_highlow": { "slot": "low", "level": 71, "price": 7650, "gems": 0, "feast": "", "since": 15 }, "r_highlow_velvet": { "slot": "low", "level": 102, "price": 24000, "gems": 0, "feast": "", "since": 15 }, "r_highlow_sunset": { "slot": "low", "level": 64, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_highlow_tulle": { "slot": "low", "level": 120, "price": 31000, "gems": 0, "feast": "", "since": 15 }, "r_sneaker": { "slot": "shoe", "level": 1, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_sneaker_leather": { "slot": "shoe", "level": 13, "price": 85, "gems": 0, "feast": "", "since": 15 }, "r_sneaker_checker": { "slot": "shoe", "level": 19, "price": 175, "gems": 0, "feast": "", "since": 15 }, "r_sneaker_denim": { "slot": "shoe", "level": 29, "price": 370, "gems": 0, "feast": "", "since": 15 }, "r_sneaker_leopard": { "slot": "shoe", "level": 37, "price": 730, "gems": 0, "feast": "", "since": 15 }, "r_sneaker_rainbow": { "slot": "shoe", "level": 28, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_sneaker_sequins": { "slot": "shoe", "level": 37, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_hightop": { "slot": "shoe", "level": 8, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_hightop_leather": { "slot": "shoe", "level": 27, "price": 320, "gems": 0, "feast": "", "since": 15 }, "r_hightop_star": { "slot": "shoe", "level": 55, "price": 3250, "gems": 0, "feast": "", "since": 15 }, "r_hightop_plaid": { "slot": "shoe", "level": 57, "price": 3500, "gems": 0, "feast": "", "since": 15 }, "r_hightop_galaxy": { "slot": "shoe", "level": 51, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_runner": { "slot": "shoe", "level": 7, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_runner_zigzag": { "slot": "shoe", "level": 31, "price": 440, "gems": 0, "feast": "", "since": 15 }, "r_runner_camo": { "slot": "shoe", "level": 58, "price": 3650, "gems": 0, "feast": "", "since": 15 }, "r_runner_sunset": { "slot": "shoe", "level": 44, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_slipon": { "slot": "shoe", "level": 4, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_slipon_checker": { "slot": "shoe", "level": 18, "price": 155, "gems": 0, "feast": "", "since": 15 }, "r_slipon_cat": { "slot": "shoe", "level": 42, "price": 1100, "gems": 0, "feast": "", "since": 15 }, "r_slipon_stripes": { "slot": "shoe", "level": 73, "price": 6400, "gems": 0, "feast": "", "since": 15 }, "r_ankleboot": { "slot": "shoe", "level": 5, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_ankleboot_velvet": { "slot": "shoe", "level": 25, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_ankleboot_leopard": { "slot": "shoe", "level": 98, "price": 13500, "gems": 0, "feast": "", "since": 15 }, "r_rubber": { "slot": "shoe", "level": 2, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_rubber_duck": { "slot": "shoe", "level": 21, "price": 210, "gems": 0, "feast": "", "since": 15 }, "r_rubber_frog": { "slot": "shoe", "level": 25, "price": 280, "gems": 0, "feast": "", "since": 15 }, "r_rubber_dots": { "slot": "shoe", "level": 45, "price": 1400, "gems": 0, "feast": "", "since": 15 }, "r_rubber_flower": { "slot": "shoe", "level": 78, "price": 7350, "gems": 0, "feast": "", "since": 15 }, "r_hiking": { "slot": "shoe", "level": 10, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_hiking_plaid": { "slot": "shoe", "level": 35, "price": 620, "gems": 0, "feast": "", "since": 15 }, "r_hiking_velvet": { "slot": "shoe", "level": 83, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_combat": { "slot": "shoe", "level": 12, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_combat_flower": { "slot": "shoe", "level": 52, "price": 2450, "gems": 0, "feast": "", "since": 15 }, "r_combat_rubber": { "slot": "shoe", "level": 96, "price": 12500, "gems": 0, "feast": "", "since": 15 }, "r_loafer": { "slot": "shoe", "level": 15, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_loafer_velvet": { "slot": "shoe", "level": 30, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_loafer_houndstooth": { "slot": "shoe", "level": 101, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_ballet": { "slot": "shoe", "level": 3, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_ballet_dots": { "slot": "shoe", "level": 22, "price": 230, "gems": 0, "feast": "", "since": 15 }, "r_ballet_velvet": { "slot": "shoe", "level": 49, "price": 2350, "gems": 0, "feast": "", "since": 15 }, "r_ballet_sequins": { "slot": "shoe", "level": 48, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_maryjane": { "slot": "shoe", "level": 6, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_maryjane_velvet": { "slot": "shoe", "level": 20, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_maryjane_cherry": { "slot": "shoe", "level": 90, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_sandal": { "slot": "shoe", "level": 2, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_sandal_satin": { "slot": "shoe", "level": 33, "price": 650, "gems": 0, "feast": "", "since": 15 }, "r_sandal_zebra": { "slot": "shoe", "level": 70, "price": 5900, "gems": 0, "feast": "", "since": 15 }, "r_slipper": { "slot": "shoe", "level": 1, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_slipper_plaid": { "slot": "shoe", "level": 32, "price": 470, "gems": 0, "feast": "", "since": 15 }, "r_slipper_heart": { "slot": "shoe", "level": 77, "price": 7150, "gems": 0, "feast": "", "since": 15 }, "r_bunnyslipper": { "slot": "shoe", "level": 24, "price": 260, "gems": 0, "feast": "", "since": 15 }, "r_bunnyslipper_velvet": { "slot": "shoe", "level": 99, "price": 17500, "gems": 0, "feast": "", "since": 15 }, "r_pawslipper": { "slot": "shoe", "level": 16, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_pawslipper_leopard": { "slot": "shoe", "level": 63, "price": 4450, "gems": 0, "feast": "", "since": 15 }, "r_pawslipper_cow": { "slot": "shoe", "level": 107, "price": 17500, "gems": 0, "feast": "", "since": 15 }, "r_cowboy": { "slot": "shoe", "level": 39, "price": 870, "gems": 0, "feast": "", "since": 15 }, "r_cowboy_star": { "slot": "shoe", "level": 68, "price": 5450, "gems": 0, "feast": "", "since": 15 }, "r_cowboy_cow": { "slot": "shoe", "level": 85, "price": 8950, "gems": 0, "feast": "", "since": 15 }, "r_cowboy_sequins": { "slot": "shoe", "level": 57, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_furboot": { "slot": "shoe", "level": 11, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_furboot_nordic": { "slot": "shoe", "level": 62, "price": 4300, "gems": 0, "feast": "", "since": 15 }, "r_furboot_leather": { "slot": "shoe", "level": 105, "price": 16500, "gems": 0, "feast": "", "since": 15 }, "r_skate": { "slot": "shoe", "level": 17, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_skate_checker": { "slot": "shoe", "level": 60, "price": 3950, "gems": 0, "feast": "", "since": 15 }, "r_skate_bolt": { "slot": "shoe", "level": 111, "price": 19500, "gems": 0, "feast": "", "since": 15 }, "r_football": { "slot": "shoe", "level": 23, "price": 240, "gems": 0, "feast": "", "since": 15 }, "r_football_tiger": { "slot": "shoe", "level": 109, "price": 18500, "gems": 0, "feast": "", "since": 15 }, "r_clog": { "slot": "shoe", "level": 28, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_clog_flower": { "slot": "shoe", "level": 114, "price": 21000, "gems": 0, "feast": "", "since": 15 }, "r_flipflop": { "slot": "shoe", "level": 4, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_flipflop_waves": { "slot": "shoe", "level": 89, "price": 10000, "gems": 0, "feast": "", "since": 15 }, "r_rollers": { "slot": "shoe", "level": 40, "price": 950, "gems": 0, "feast": "", "since": 15 }, "r_rollers_pastel": { "slot": "shoe", "level": 52, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_rollers_star": { "slot": "shoe", "level": 118, "price": 23500, "gems": 0, "feast": "", "since": 15 }, "r_snowboot": { "slot": "shoe", "level": 14, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_snowboot_plaid": { "slot": "shoe", "level": 75, "price": 6750, "gems": 0, "feast": "", "since": 15 }, "r_snowboot_snowflake_chr": { "slot": "shoe", "level": 5, "price": 175, "gems": 0, "feast": "christmas", "since": 15 }, "r_kneeboot": { "slot": "shoe", "level": 48, "price": 1750, "gems": 0, "feast": "", "since": 15 }, "r_kneeboot_velvet": { "slot": "shoe", "level": 45, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_kneeboot_rubber": { "slot": "shoe", "level": 112, "price": 20000, "gems": 0, "feast": "", "since": 15 }, "r_platform": { "slot": "shoe", "level": 43, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_platform_sequins": { "slot": "shoe", "level": 40, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_platform_rubber": { "slot": "shoe", "level": 116, "price": 22000, "gems": 0, "feast": "", "since": 15 }, "r_barefoot": { "slot": "shoe", "level": 9, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_lightup": { "slot": "shoe", "level": 36, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_lightup_rainbow": { "slot": "shoe", "level": 66, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_anklesock": { "slot": "sock", "level": 2, "price": 10, "gems": 0, "feast": "", "since": 15 }, "r_anklesock_stripes": { "slot": "sock", "level": 14, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_anklesock_paw": { "slot": "sock", "level": 38, "price": 340, "gems": 0, "feast": "", "since": 15 }, "r_anklesock_heart": { "slot": "sock", "level": 76, "price": 2950, "gems": 0, "feast": "", "since": 15 }, "r_anklesock_dots": { "slot": "sock", "level": 95, "price": 5200, "gems": 0, "feast": "", "since": 15 }, "r_sock": { "slot": "sock", "level": 4, "price": 10, "gems": 0, "feast": "", "since": 15 }, "r_sock_stripes": { "slot": "sock", "level": 8, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_sock_cat": { "slot": "sock", "level": 27, "price": 135, "gems": 0, "feast": "", "since": 15 }, "r_sock_avocado": { "slot": "sock", "level": 34, "price": 240, "gems": 0, "feast": "", "since": 15 }, "r_sock_pizza": { "slot": "sock", "level": 46, "price": 630, "gems": 0, "feast": "", "since": 15 }, "r_sock_donut": { "slot": "sock", "level": 67, "price": 2200, "gems": 0, "feast": "", "since": 15 }, "r_sock_checker": { "slot": "sock", "level": 71, "price": 2550, "gems": 0, "feast": "", "since": 15 }, "r_sock_rainbow": { "slot": "sock", "level": 45, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_sock_tree_chr": { "slot": "sock", "level": 6, "price": 85, "gems": 0, "feast": "christmas", "since": 15 }, "r_kneesock": { "slot": "sock", "level": 6, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_kneesock_trio": { "slot": "sock", "level": 17, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_kneesock_argyle": { "slot": "sock", "level": 42, "price": 460, "gems": 0, "feast": "", "since": 15 }, "r_kneesock_bone": { "slot": "sock", "level": 90, "price": 4400, "gems": 0, "feast": "", "since": 15 }, "r_kneesock_widestripes": { "slot": "sock", "level": 100, "price": 6100, "gems": 0, "feast": "", "since": 15 }, "r_kneesock_candy_chr": { "slot": "sock", "level": 6, "price": 85, "gems": 0, "feast": "christmas", "since": 15 }, "r_overknee": { "slot": "sock", "level": 20, "price": 85, "gems": 0, "feast": "", "since": 15 }, "r_overknee_stripes": { "slot": "sock", "level": 50, "price": 850, "gems": 0, "feast": "", "since": 15 }, "r_overknee_nordic": { "slot": "sock", "level": 110, "price": 7950, "gems": 0, "feast": "", "since": 15 }, "r_overknee_rainbow": { "slot": "sock", "level": 66, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_tights": { "slot": "sock", "level": 1, "price": 10, "gems": 0, "feast": "", "since": 15 }, "r_tights_dots": { "slot": "sock", "level": 11, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_tights_star": { "slot": "sock", "level": 30, "price": 170, "gems": 0, "feast": "", "since": 15 }, "r_tights_stripes": { "slot": "sock", "level": 58, "price": 1550, "gems": 0, "feast": "", "since": 15 }, "r_tights_flower": { "slot": "sock", "level": 54, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_tights_tulle": { "slot": "sock", "level": 85, "price": 3750, "gems": 0, "feast": "", "since": 15 }, "r_tights_pumpkin_hal": { "slot": "sock", "level": 3, "price": 55, "gems": 0, "feast": "halloween", "since": 15 }, "r_legwarmer": { "slot": "sock", "level": 23, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_legwarmer_stripes": { "slot": "sock", "level": 62, "price": 1800, "gems": 0, "feast": "", "since": 15 }, "r_legwarmer_fairisle": { "slot": "sock", "level": 105, "price": 6950, "gems": 0, "feast": "", "since": 15 }, "r_legwarmer_fleece": { "slot": "sock", "level": 115, "price": 9100, "gems": 0, "feast": "", "since": 15 }, "r_cap_paw": { "slot": "hat", "level": 6, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_cap_denim": { "slot": "hat", "level": 21, "price": 200, "gems": 0, "feast": "", "since": 15 }, "r_cap_camo": { "slot": "hat", "level": 39, "price": 830, "gems": 0, "feast": "", "since": 15 }, "r_cap_velvet": { "slot": "hat", "level": 49, "price": 2200, "gems": 0, "feast": "", "since": 15 }, "r_cap_wwoof": { "slot": "hat", "level": 57, "price": 3300, "gems": 0, "feast": "", "since": 15 }, "r_capback": { "slot": "hat", "level": 11, "price": 60, "gems": 0, "feast": "", "since": 15 }, "r_capback_corduroy": { "slot": "hat", "level": 25, "price": 270, "gems": 0, "feast": "", "since": 15 }, "r_capback_tiger": { "slot": "hat", "level": 82, "price": 7800, "gems": 0, "feast": "", "since": 15 }, "r_trucker": { "slot": "hat", "level": 3, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_trucker_plaid": { "slot": "hat", "level": 76, "price": 6600, "gems": 0, "feast": "", "since": 15 }, "r_nbeanie": { "slot": "hat", "level": 4, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_beanie_stripes": { "slot": "hat", "level": 24, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_beanie_nordic": { "slot": "hat", "level": 46, "price": 1400, "gems": 0, "feast": "", "since": 15 }, "r_beanie_velvet": { "slot": "hat", "level": 41, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_bobble": { "slot": "hat", "level": 1, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_bobble_zigzag": { "slot": "hat", "level": 18, "price": 145, "gems": 0, "feast": "", "since": 15 }, "r_bobble_heart": { "slot": "hat", "level": 50, "price": 1900, "gems": 0, "feast": "", "since": 15 }, "r_bobble_fairisle": { "slot": "hat", "level": 68, "price": 5150, "gems": 0, "feast": "", "since": 15 }, "r_slouch": { "slot": "hat", "level": 12, "price": 70, "gems": 0, "feast": "", "since": 15 }, "r_slouch_sequins": { "slot": "hat", "level": 46, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_catbeanie": { "slot": "hat", "level": 10, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_catbeanie_leopard": { "slot": "hat", "level": 48, "price": 1650, "gems": 0, "feast": "", "since": 15 }, "r_catbeanie_tiger": { "slot": "hat", "level": 81, "price": 7550, "gems": 0, "feast": "", "since": 15 }, "r_pawsbeanie": { "slot": "hat", "level": 15, "price": 100, "gems": 0, "feast": "", "since": 15 }, "r_pawsbeanie_cow": { "slot": "hat", "level": 79, "price": 7150, "gems": 0, "feast": "", "since": 15 }, "r_bucket": { "slot": "hat", "level": 9, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_bucket_daisy": { "slot": "hat", "level": 16, "price": 115, "gems": 0, "feast": "", "since": 15 }, "r_bucket_cow": { "slot": "hat", "level": 35, "price": 580, "gems": 0, "feast": "", "since": 15 }, "r_bucket_denim": { "slot": "hat", "level": 54, "price": 2800, "gems": 0, "feast": "", "since": 15 }, "r_bucket_frog": { "slot": "hat", "level": 61, "price": 3900, "gems": 0, "feast": "", "since": 15 }, "r_sunhat": { "slot": "hat", "level": 4, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_sunhat_gingham": { "slot": "hat", "level": 36, "price": 640, "gems": 0, "feast": "", "since": 15 }, "r_sunhat_sunflower": { "slot": "hat", "level": 69, "price": 5350, "gems": 0, "feast": "", "since": 15 }, "r_fedora": { "slot": "hat", "level": 26, "price": 290, "gems": 0, "feast": "", "since": 15 }, "r_fedora_houndstooth": { "slot": "hat", "level": 103, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_cowboyhat": { "slot": "hat", "level": 31, "price": 410, "gems": 0, "feast": "", "since": 15 }, "r_cowboyhat_cow": { "slot": "hat", "level": 61, "price": 3900, "gems": 0, "feast": "", "since": 15 }, "r_cowboyhat_sequins": { "slot": "hat", "level": 52, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_panama": { "slot": "hat", "level": 11, "price": 60, "gems": 0, "feast": "", "since": 15 }, "r_panama_waves": { "slot": "hat", "level": 84, "price": 8250, "gems": 0, "feast": "", "since": 15 }, "r_boater": { "slot": "hat", "level": 20, "price": 185, "gems": 0, "feast": "", "since": 15 }, "r_boater_stripes": { "slot": "hat", "level": 86, "price": 8750, "gems": 0, "feast": "", "since": 15 }, "r_bowler": { "slot": "hat", "level": 44, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_bowler_velvet": { "slot": "hat", "level": 58, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_tophat2": { "slot": "hat", "level": 53, "price": 2550, "gems": 0, "feast": "", "since": 15 }, "r_tophat2_velvet": { "slot": "hat", "level": 94, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_tophat2_star": { "slot": "hat", "level": 62, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_fisher": { "slot": "hat", "level": 4, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_fisher_fish": { "slot": "hat", "level": 78, "price": 6950, "gems": 0, "feast": "", "since": 15 }, "r_detective": { "slot": "hat", "level": 44, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_detective_plaid": { "slot": "hat", "level": 109, "price": 17500, "gems": 0, "feast": "", "since": 15 }, "r_safari": { "slot": "hat", "level": 21, "price": 200, "gems": 0, "feast": "", "since": 15 }, "r_safari_zebra": { "slot": "hat", "level": 98, "price": 13000, "gems": 0, "feast": "", "since": 15 }, "r_headscarf_flower": { "slot": "hat", "level": 2, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_headscarf_satin": { "slot": "hat", "level": 30, "price": 470, "gems": 0, "feast": "", "since": 15 }, "r_headscarf_dots": { "slot": "hat", "level": 56, "price": 3200, "gems": 0, "feast": "", "since": 15 }, "r_turban": { "slot": "hat", "level": 8, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_turban_satin": { "slot": "hat", "level": 33, "price": 610, "gems": 0, "feast": "", "since": 15 }, "r_turban_velvet": { "slot": "hat", "level": 48, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_durag": { "slot": "hat", "level": 17, "price": 130, "gems": 0, "feast": "", "since": 15 }, "r_durag_velvet": { "slot": "hat", "level": 24, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_durag_camo": { "slot": "hat", "level": 93, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_headband": { "slot": "hat", "level": 1, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_headband_velvet": { "slot": "hat", "level": 32, "price": 560, "gems": 0, "feast": "", "since": 15 }, "r_headband_gingham": { "slot": "hat", "level": 66, "price": 4750, "gems": 0, "feast": "", "since": 15 }, "r_sweatband": { "slot": "hat", "level": 7, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_sweatband_stripes": { "slot": "hat", "level": 58, "price": 3450, "gems": 0, "feast": "", "since": 15 }, "r_bandana": { "slot": "hat", "level": 3, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_bandana_paw": { "slot": "hat", "level": 30, "price": 380, "gems": 0, "feast": "", "since": 15 }, "r_bandana_dots": { "slot": "hat", "level": 75, "price": 6400, "gems": 0, "feast": "", "since": 15 }, "r_bowband": { "slot": "hat", "level": 5, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_bowband_velvet": { "slot": "hat", "level": 40, "price": 1100, "gems": 0, "feast": "", "since": 15 }, "r_bowband_dots": { "slot": "hat", "level": 71, "price": 5750, "gems": 0, "feast": "", "since": 15 }, "r_knotband": { "slot": "hat", "level": 7, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_knotband_flower": { "slot": "hat", "level": 33, "price": 490, "gems": 0, "feast": "", "since": 15 }, "r_knotband_velvet": { "slot": "hat", "level": 38, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_pearlband": { "slot": "hat", "level": 29, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_pearlband_velvet": { "slot": "hat", "level": 54, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_catears": { "slot": "hat", "level": 8, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_catears_leopard": { "slot": "hat", "level": 42, "price": 1050, "gems": 0, "feast": "", "since": 15 }, "r_catears_sequins": { "slot": "hat", "level": 48, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_bunnyears2": { "slot": "hat", "level": 17, "price": 130, "gems": 0, "feast": "", "since": 15 }, "r_bunnyears2_velvet": { "slot": "hat", "level": 42, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_bearears": { "slot": "hat", "level": 10, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_bearears_cow": { "slot": "hat", "level": 92, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_foxears": { "slot": "hat", "level": 13, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_foxears_velvet": { "slot": "hat", "level": 48, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_mouseears": { "slot": "hat", "level": 16, "price": 115, "gems": 0, "feast": "", "since": 15 }, "r_mouseears_dots": { "slot": "hat", "level": 54, "price": 2800, "gems": 0, "feast": "", "since": 15 }, "r_mouseears_sequins": { "slot": "hat", "level": 53, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_devilhorns": { "slot": "hat", "level": 36, "price": 640, "gems": 0, "feast": "", "since": 15 }, "r_devilhorns_velvet": { "slot": "hat", "level": 58, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_sheephorns": { "slot": "hat", "level": 52, "price": 2300, "gems": 0, "feast": "", "since": 15 }, "r_sheephorns_velvet": { "slot": "hat", "level": 111, "price": 23000, "gems": 0, "feast": "", "since": 15 }, "r_unicorn": { "slot": "hat", "level": 35, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_unicorn_pastel": { "slot": "hat", "level": 63, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_antennae": { "slot": "hat", "level": 13, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_antennae_sequins": { "slot": "hat", "level": 100, "price": 17000, "gems": 0, "feast": "", "since": 15 }, "r_halo": { "slot": "hat", "level": 40, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_halo_silver": { "slot": "hat", "level": 64, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_flowercrown2": { "slot": "hat", "level": 19, "price": 165, "gems": 0, "feast": "", "since": 15 }, "r_flowercrown2_velvet": { "slot": "hat", "level": 51, "price": 2600, "gems": 0, "feast": "", "since": 15 }, "r_flowercrown2_mid": { "slot": "hat", "level": 3, "price": 55, "gems": 0, "feast": "midsummer", "since": 15 }, "r_leafcrown": { "slot": "hat", "level": 28, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_leafcrown_har": { "slot": "hat", "level": 5, "price": 165, "gems": 0, "feast": "harvest", "since": 15 }, "r_berrywreath": { "slot": "hat", "level": 19, "price": 165, "gems": 0, "feast": "", "since": 15 }, "r_berrywreath_chr": { "slot": "hat", "level": 4, "price": 60, "gems": 0, "feast": "christmas", "since": 15 }, "r_tiara_silver": { "slot": "hat", "level": 30, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_tiara_rose": { "slot": "hat", "level": 64, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_princesscrown": { "slot": "hat", "level": 70, "price": 5600, "gems": 0, "feast": "", "since": 15 }, "r_princesscrown_silver": { "slot": "hat", "level": 57, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_princesscrown_rose": { "slot": "hat", "level": 65, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_starcrown": { "slot": "hat", "level": 62, "price": 4050, "gems": 0, "feast": "", "since": 15 }, "r_starcrown_silver": { "slot": "hat", "level": 63, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_headphones": { "slot": "hat", "level": 14, "price": 90, "gems": 0, "feast": "", "since": 15 }, "r_headphones_rubber": { "slot": "hat", "level": 89, "price": 9600, "gems": 0, "feast": "", "since": 15 }, "r_earmuffs": { "slot": "hat", "level": 2, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_earmuffs_velvet": { "slot": "hat", "level": 23, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_earmuffs_leopard": { "slot": "hat", "level": 85, "price": 8450, "gems": 0, "feast": "", "since": 15 }, "r_bikehelmet": { "slot": "hat", "level": 2, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_bikehelmet_zigzag": { "slot": "hat", "level": 27, "price": 310, "gems": 0, "feast": "", "since": 15 }, "r_bikehelmet_ladybird": { "slot": "hat", "level": 73, "price": 6050, "gems": 0, "feast": "", "since": 15 }, "r_hardhat": { "slot": "hat", "level": 23, "price": 230, "gems": 0, "feast": "", "since": 15 }, "r_swimcap": { "slot": "hat", "level": 9, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_swimcap_flower": { "slot": "hat", "level": 37, "price": 690, "gems": 0, "feast": "", "since": 15 }, "r_swimcap_fish": { "slot": "hat", "level": 65, "price": 4550, "gems": 0, "feast": "", "since": 15 }, "r_nursecap": { "slot": "hat", "level": 28, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_gradcap": { "slot": "hat", "level": 45, "price": 1300, "gems": 0, "feast": "", "since": 15 }, "r_gradcap_velvet": { "slot": "hat", "level": 59, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_pirate": { "slot": "hat", "level": 40, "price": 900, "gems": 0, "feast": "", "since": 15 }, "r_pirate_velvet": { "slot": "hat", "level": 56, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_jester": { "slot": "hat", "level": 49, "price": 1750, "gems": 0, "feast": "", "since": 15 }, "r_jester_diamonds": { "slot": "hat", "level": 113, "price": 19500, "gems": 0, "feast": "", "since": 15 }, "r_sleepcap": { "slot": "hat", "level": 5, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_sleepcap_star": { "slot": "hat", "level": 38, "price": 760, "gems": 0, "feast": "", "since": 15 }, "r_sleepcap_stripes": { "slot": "hat", "level": 63, "price": 4200, "gems": 0, "feast": "", "since": 15 }, "r_ushanka": { "slot": "hat", "level": 25, "price": 270, "gems": 0, "feast": "", "since": 15 }, "r_ushanka_leather": { "slot": "hat", "level": 101, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_spacehelmet": { "slot": "hat", "level": 80, "price": 7350, "gems": 0, "feast": "", "since": 15 }, "r_spacehelmet_galaxy": { "slot": "hat", "level": 66, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_froghat": { "slot": "hat", "level": 23, "price": 230, "gems": 0, "feast": "", "since": 15 }, "r_froghat_velvet": { "slot": "hat", "level": 50, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_duckhat": { "slot": "hat", "level": 14, "price": 90, "gems": 0, "feast": "", "since": 15 }, "r_duckhat_velvet": { "slot": "hat", "level": 50, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_strawberryhat": { "slot": "hat", "level": 22, "price": 220, "gems": 0, "feast": "", "since": 15 }, "r_strawberryhat_velvet": { "slot": "hat", "level": 53, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_feather": { "slot": "hat", "level": 47, "price": 1500, "gems": 0, "feast": "", "since": 15 }, "r_feather_sequins": { "slot": "hat", "level": 61, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_hairbow": { "slot": "hat", "level": 6, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_hairbow_velvet": { "slot": "hat", "level": 19, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_hairbow_gingham": { "slot": "hat", "level": 67, "price": 4950, "gems": 0, "feast": "", "since": 15 }, "r_visor": { "slot": "hat", "level": 1, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_visor_leather": { "slot": "hat", "level": 59, "price": 3600, "gems": 0, "feast": "", "since": 15 }, "r_veil": { "slot": "hat", "level": 60, "price": 3750, "gems": 0, "feast": "", "since": 15 }, "r_veil_sequins": { "slot": "hat", "level": 65, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_ground_clear": { "slot": "face", "level": 1, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_ground_dark": { "slot": "face", "level": 36, "price": 460, "gems": 0, "feast": "", "since": 15 }, "r_ground_black": { "slot": "face", "level": 64, "price": 3150, "gems": 0, "feast": "", "since": 15 }, "r_gsquare_clear": { "slot": "face", "level": 2, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_gsquare_dark": { "slot": "face", "level": 71, "price": 4150, "gems": 0, "feast": "", "since": 15 }, "r_gcateye_clear": { "slot": "face", "level": 10, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_gcateye_dark": { "slot": "face", "level": 54, "price": 2000, "gems": 0, "feast": "", "since": 15 }, "r_gcateye_leopard": { "slot": "face", "level": 68, "price": 3700, "gems": 0, "feast": "", "since": 15 }, "r_gaviator_dark": { "slot": "face", "level": 6, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_gaviator_tint": { "slot": "face", "level": 75, "price": 4650, "gems": 0, "feast": "", "since": 15 }, "r_gheart_tint": { "slot": "face", "level": 17, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_gheart_clear": { "slot": "face", "level": 85, "price": 6100, "gems": 0, "feast": "", "since": 15 }, "r_gstar_tint": { "slot": "face", "level": 27, "price": 220, "gems": 0, "feast": "", "since": 15 }, "r_gstar_dark": { "slot": "face", "level": 100, "price": 9900, "gems": 0, "feast": "", "since": 15 }, "r_gway_clear": { "slot": "face", "level": 3, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_gway_dark": { "slot": "face", "level": 33, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_gway_camo": { "slot": "face", "level": 61, "price": 2800, "gems": 0, "feast": "", "since": 15 }, "r_goval_clear": { "slot": "face", "level": 5, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_goval_dark": { "slot": "face", "level": 78, "price": 5050, "gems": 0, "feast": "", "since": 15 }, "r_ghexagon_clear": { "slot": "face", "level": 8, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_ghexagon_tint": { "slot": "face", "level": 82, "price": 5600, "gems": 0, "feast": "", "since": 15 }, "r_gbig_clear": { "slot": "face", "level": 15, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_gbig_dark": { "slot": "face", "level": 93, "price": 7900, "gems": 0, "feast": "", "since": 15 }, "r_gflower_tint": { "slot": "face", "level": 24, "price": 180, "gems": 0, "feast": "", "since": 15 }, "r_gflower_clear": { "slot": "face", "level": 108, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_gbutterfly_tint": { "slot": "face", "level": 16, "price": 0, "gems": 15, "feast": "", "since": 15 }, "r_gbutterfly_dark": { "slot": "face", "level": 116, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_gtiny_dark": { "slot": "face", "level": 22, "price": 155, "gems": 0, "feast": "", "since": 15 }, "r_gtiny_clear": { "slot": "face", "level": 104, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_ghalf_clear": { "slot": "face", "level": 45, "price": 950, "gems": 0, "feast": "", "since": 15 }, "r_ggoggles_tint": { "slot": "face", "level": 48, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_ggoggles_dark": { "slot": "face", "level": 120, "price": 17000, "gems": 0, "feast": "", "since": 15 }, "r_gswim_tint": { "slot": "face", "level": 12, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_gswim_clear": { "slot": "face", "level": 89, "price": 6950, "gems": 0, "feast": "", "since": 15 }, "r_gsport_dark": { "slot": "face", "level": 19, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_gsport_tint": { "slot": "face", "level": 112, "price": 13500, "gems": 0, "feast": "", "since": 15 }, "r_gshutter_clear": { "slot": "face", "level": 41, "price": 700, "gems": 0, "feast": "", "since": 15 }, "r_gmonocle_clear": { "slot": "face", "level": 57, "price": 2400, "gems": 0, "feast": "", "since": 15 }, "r_geyepatch_clear": { "slot": "face", "level": 38, "price": 550, "gems": 0, "feast": "", "since": 15 }, "r_gthreed_tint": { "slot": "face", "level": 51, "price": 1500, "gems": 0, "feast": "", "since": 15 }, "r_gvr_dark": { "slot": "face", "level": 53, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_estud": { "slot": "drop", "level": 3, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_estud_silver": { "slot": "drop", "level": 63, "price": 2800, "gems": 0, "feast": "", "since": 15 }, "r_esmallhoop": { "slot": "drop", "level": 2, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_esmallhoop_silver": { "slot": "drop", "level": 48, "price": 1100, "gems": 0, "feast": "", "since": 15 }, "r_esmallhoop_black": { "slot": "drop", "level": 80, "price": 4900, "gems": 0, "feast": "", "since": 15 }, "r_ehoop": { "slot": "drop", "level": 13, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_ehoop_silver": { "slot": "drop", "level": 45, "price": 870, "gems": 0, "feast": "", "since": 15 }, "r_ehoop_rose": { "slot": "drop", "level": 53, "price": 2100, "gems": 0, "feast": "", "since": 15 }, "r_ebighoop": { "slot": "drop", "level": 11, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_ebighoop_silver": { "slot": "drop", "level": 66, "price": 3150, "gems": 0, "feast": "", "since": 15 }, "r_epearl": { "slot": "drop", "level": 8, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_epearl_silver": { "slot": "drop", "level": 86, "price": 5800, "gems": 0, "feast": "", "since": 15 }, "r_egem": { "slot": "drop", "level": 22, "price": 145, "gems": 0, "feast": "", "since": 15 }, "r_egem_silver": { "slot": "drop", "level": 50, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_egem_rose": { "slot": "drop", "level": 49, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_edrop": { "slot": "drop", "level": 5, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_edrop_silver": { "slot": "drop", "level": 92, "price": 7050, "gems": 0, "feast": "", "since": 15 }, "r_etassel": { "slot": "drop", "level": 18, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_etassel_silver": { "slot": "drop", "level": 107, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_efeather": { "slot": "drop", "level": 24, "price": 165, "gems": 0, "feast": "", "since": 15 }, "r_efeather_silver": { "slot": "drop", "level": 95, "price": 7750, "gems": 0, "feast": "", "since": 15 }, "r_ecuff": { "slot": "drop", "level": 33, "price": 330, "gems": 0, "feast": "", "since": 15 }, "r_ecuff_silver": { "slot": "drop", "level": 69, "price": 3550, "gems": 0, "feast": "", "since": 15 }, "r_ecuff_black": { "slot": "drop", "level": 101, "price": 9350, "gems": 0, "feast": "", "since": 15 }, "r_echerry": { "slot": "drop", "level": 9, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_eicecream": { "slot": "drop", "level": 27, "price": 200, "gems": 0, "feast": "", "since": 15 }, "r_echain": { "slot": "drop", "level": 36, "price": 420, "gems": 0, "feast": "", "since": 15 }, "r_echain_silver": { "slot": "drop", "level": 58, "price": 2300, "gems": 0, "feast": "", "since": 15 }, "r_echain_black": { "slot": "drop", "level": 110, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_ebow": { "slot": "drop", "level": 29, "price": 230, "gems": 0, "feast": "", "since": 15 }, "r_ebow_velvet": { "slot": "drop", "level": 98, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_estar": { "slot": "drop", "level": 4, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_estar_silver": { "slot": "drop", "level": 61, "price": 2600, "gems": 0, "feast": "", "since": 15 }, "r_eheart": { "slot": "drop", "level": 16, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_eheart_rose": { "slot": "drop", "level": 72, "price": 4900, "gems": 0, "feast": "", "since": 15 }, "r_epaw": { "slot": "drop", "level": 6, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_epaw_silver": { "slot": "drop", "level": 75, "price": 4250, "gems": 0, "feast": "", "since": 15 }, "r_ebone": { "slot": "drop", "level": 15, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_ebone_silver": { "slot": "drop", "level": 83, "price": 5350, "gems": 0, "feast": "", "since": 15 }, "r_eflower": { "slot": "drop", "level": 20, "price": 125, "gems": 0, "feast": "", "since": 15 }, "r_eflower_silver": { "slot": "drop", "level": 77, "price": 4500, "gems": 0, "feast": "", "since": 15 }, "r_emoon": { "slot": "drop", "level": 31, "price": 270, "gems": 0, "feast": "", "since": 15 }, "r_emoon_silver": { "slot": "drop", "level": 114, "price": 13500, "gems": 0, "feast": "", "since": 15 }, "r_ebolt": { "slot": "drop", "level": 38, "price": 500, "gems": 0, "feast": "", "since": 15 }, "r_ebolt_black": { "slot": "drop", "level": 104, "price": 10000, "gems": 0, "feast": "", "since": 15 }, "r_ebutterfly": { "slot": "drop", "level": 40, "price": 600, "gems": 0, "feast": "", "since": 15 }, "r_ebutterfly_rose": { "slot": "drop", "level": 66, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_ecat": { "slot": "drop", "level": 1, "price": 10, "gems": 0, "feast": "", "since": 15 }, "r_ecat_silver": { "slot": "drop", "level": 55, "price": 2050, "gems": 0, "feast": "", "since": 15 }, "r_edisc": { "slot": "drop", "level": 43, "price": 750, "gems": 0, "feast": "", "since": 15 }, "r_edisc_silver": { "slot": "drop", "level": 117, "price": 14500, "gems": 0, "feast": "", "since": 15 }, "r_nscarf": { "slot": "neck", "level": 1, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_nscarf_stripes": { "slot": "neck", "level": 6, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_nscarf_plaid": { "slot": "neck", "level": 36, "price": 460, "gems": 0, "feast": "", "since": 15 }, "r_nscarf_nordic": { "slot": "neck", "level": 50, "price": 1400, "gems": 0, "feast": "", "since": 15 }, "r_nscarf_velvet": { "slot": "neck", "level": 62, "price": 3650, "gems": 0, "feast": "", "since": 15 }, "r_nsnood": { "slot": "neck", "level": 2, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_nsnood_fairisle": { "slot": "neck", "level": 48, "price": 1200, "gems": 0, "feast": "", "since": 15 }, "r_nsnood_fleece": { "slot": "neck", "level": 79, "price": 5150, "gems": 0, "feast": "", "since": 15 }, "r_nbandana": { "slot": "neck", "level": 1, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_nbandana_paw": { "slot": "neck", "level": 33, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_nbandana_dots": { "slot": "neck", "level": 66, "price": 3450, "gems": 0, "feast": "", "since": 15 }, "r_ntie": { "slot": "neck", "level": 13, "price": 55, "gems": 0, "feast": "", "since": 15 }, "r_ntie_widestripes": { "slot": "neck", "level": 26, "price": 210, "gems": 0, "feast": "", "since": 15 }, "r_ntie_dots": { "slot": "neck", "level": 60, "price": 2700, "gems": 0, "feast": "", "since": 15 }, "r_ntie_duck": { "slot": "neck", "level": 86, "price": 6300, "gems": 0, "feast": "", "since": 15 }, "r_nbowtie": { "slot": "neck", "level": 5, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_nbowtie_dots": { "slot": "neck", "level": 34, "price": 390, "gems": 0, "feast": "", "since": 15 }, "r_nbowtie_velvet": { "slot": "neck", "level": 64, "price": 3950, "gems": 0, "feast": "", "since": 15 }, "r_nbowtie_plaid": { "slot": "neck", "level": 82, "price": 5600, "gems": 0, "feast": "", "since": 15 }, "r_nchoker": { "slot": "neck", "level": 3, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_nchoker_leather": { "slot": "neck", "level": 75, "price": 4650, "gems": 0, "feast": "", "since": 15 }, "r_nchain": { "slot": "neck", "level": 21, "price": 145, "gems": 0, "feast": "", "since": 15 }, "r_nchain_silver": { "slot": "neck", "level": 46, "price": 1000, "gems": 0, "feast": "", "since": 15 }, "r_nchain_black": { "slot": "neck", "level": 96, "price": 8700, "gems": 0, "feast": "", "since": 15 }, "r_npearls": { "slot": "neck", "level": 24, "price": 180, "gems": 0, "feast": "", "since": 15 }, "r_npearls_silver": { "slot": "neck", "level": 105, "price": 11500, "gems": 0, "feast": "", "since": 15 }, "r_nlongpearls": { "slot": "neck", "level": 52, "price": 1650, "gems": 0, "feast": "", "since": 15 }, "r_nbeads": { "slot": "neck", "level": 7, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_nbeads_rainbow": { "slot": "neck", "level": 39, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_nmedal": { "slot": "neck", "level": 38, "price": 550, "gems": 0, "feast": "", "since": 15 }, "r_nmedal_silver": { "slot": "neck", "level": 108, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_nlei": { "slot": "neck", "level": 19, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_nwhistle": { "slot": "neck", "level": 18, "price": 105, "gems": 0, "feast": "", "since": 15 }, "r_nlanyard": { "slot": "neck", "level": 4, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_nlanyard_stripes": { "slot": "neck", "level": 68, "price": 3700, "gems": 0, "feast": "", "since": 15 }, "r_nlocket": { "slot": "neck", "level": 44, "price": 880, "gems": 0, "feast": "", "since": 15 }, "r_nlocket_silver": { "slot": "neck", "level": 73, "price": 4400, "gems": 0, "feast": "", "since": 15 }, "r_nlocket_rose": { "slot": "neck", "level": 62, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_nlayered": { "slot": "neck", "level": 56, "price": 2300, "gems": 0, "feast": "", "since": 15 }, "r_nlayered_silver": { "slot": "neck", "level": 117, "price": 15500, "gems": 0, "feast": "", "since": 15 }, "r_nruffle": { "slot": "neck", "level": 58, "price": 2500, "gems": 0, "feast": "", "since": 15 }, "r_nruffle_tulle": { "slot": "neck", "level": 110, "price": 13000, "gems": 0, "feast": "", "since": 15 }, "r_nstethoscope": { "slot": "neck", "level": 16, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_ncollarbell": { "slot": "neck", "level": 27, "price": 220, "gems": 0, "feast": "", "since": 15 }, "r_ncollarbell_velvet": { "slot": "neck", "level": 93, "price": 9850, "gems": 0, "feast": "", "since": 15 }, "r_ncowbell": { "slot": "neck", "level": 22, "price": 155, "gems": 0, "feast": "", "since": 15 }, "r_nstar": { "slot": "neck", "level": 31, "price": 300, "gems": 0, "feast": "", "since": 15 }, "r_nstar_silver": { "slot": "neck", "level": 100, "price": 9900, "gems": 0, "feast": "", "since": 15 }, "r_nheart": { "slot": "neck", "level": 9, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_nheart_rose": { "slot": "neck", "level": 89, "price": 8700, "gems": 0, "feast": "", "since": 15 }, "r_npaw": { "slot": "neck", "level": 8, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_npaw_silver": { "slot": "neck", "level": 77, "price": 4900, "gems": 0, "feast": "", "since": 15 }, "r_nbone": { "slot": "neck", "level": 12, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_nbone_silver": { "slot": "neck", "level": 91, "price": 7400, "gems": 0, "feast": "", "since": 15 }, "r_nflower": { "slot": "neck", "level": 11, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_nmoon": { "slot": "neck", "level": 42, "price": 760, "gems": 0, "feast": "", "since": 15 }, "r_nmoon_silver": { "slot": "neck", "level": 103, "price": 10500, "gems": 0, "feast": "", "since": 15 }, "r_nbolt": { "slot": "neck", "level": 40, "price": 650, "gems": 0, "feast": "", "since": 15 }, "r_nbolt_black": { "slot": "neck", "level": 115, "price": 15000, "gems": 0, "feast": "", "since": 15 }, "r_nbutterfly": { "slot": "neck", "level": 54, "price": 2000, "gems": 0, "feast": "", "since": 15 }, "r_nbutterfly_rose": { "slot": "neck", "level": 66, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_ncat": { "slot": "neck", "level": 15, "price": 75, "gems": 0, "feast": "", "since": 15 }, "r_ncat_silver": { "slot": "neck", "level": 84, "price": 5950, "gems": 0, "feast": "", "since": 15 }, "r_ndisc": { "slot": "neck", "level": 29, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_ndisc_silver": { "slot": "neck", "level": 98, "price": 9250, "gems": 0, "feast": "", "since": 15 }, "r_wwatch": { "slot": "wrist", "level": 9, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_wwatch_silver": { "slot": "wrist", "level": 79, "price": 4400, "gems": 0, "feast": "", "since": 15 }, "r_wsmart": { "slot": "wrist", "level": 32, "price": 270, "gems": 0, "feast": "", "since": 15 }, "r_wsmart_paw": { "slot": "wrist", "level": 104, "price": 9300, "gems": 0, "feast": "", "since": 15 }, "r_wbangle": { "slot": "wrist", "level": 18, "price": 90, "gems": 0, "feast": "", "since": 15 }, "r_wbangle_silver": { "slot": "wrist", "level": 44, "price": 740, "gems": 0, "feast": "", "since": 15 }, "r_wbangle_rose": { "slot": "wrist", "level": 75, "price": 4900, "gems": 0, "feast": "", "since": 15 }, "r_wstack": { "slot": "wrist", "level": 28, "price": 200, "gems": 0, "feast": "", "since": 15 }, "r_wstack_silver": { "slot": "wrist", "level": 99, "price": 8100, "gems": 0, "feast": "", "since": 15 }, "r_wbeads": { "slot": "wrist", "level": 6, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_wbeads_rainbow": { "slot": "wrist", "level": 34, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_wfriend": { "slot": "wrist", "level": 2, "price": 10, "gems": 0, "feast": "", "since": 15 }, "r_wfriend_zigzag": { "slot": "wrist", "level": 56, "price": 1950, "gems": 0, "feast": "", "since": 15 }, "r_wcharm": { "slot": "wrist", "level": 48, "price": 1000, "gems": 0, "feast": "", "since": 15 }, "r_wcharm_silver": { "slot": "wrist", "level": 65, "price": 2800, "gems": 0, "feast": "", "since": 15 }, "r_wcharm_rose": { "slot": "wrist", "level": 63, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_wcuff": { "slot": "wrist", "level": 39, "price": 500, "gems": 0, "feast": "", "since": 15 }, "r_wcuff_silver": { "slot": "wrist", "level": 120, "price": 14500, "gems": 0, "feast": "", "since": 15 }, "r_wsweat": { "slot": "wrist", "level": 4, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_wsweat_stripes": { "slot": "wrist", "level": 84, "price": 5050, "gems": 0, "feast": "", "since": 15 }, "r_wgloves": { "slot": "wrist", "level": 15, "price": 60, "gems": 0, "feast": "", "since": 15 }, "r_wgloves_velvet": { "slot": "wrist", "level": 38, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_wmittens": { "slot": "wrist", "level": 12, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_wmittens_nordic": { "slot": "wrist", "level": 36, "price": 390, "gems": 0, "feast": "", "since": 15 }, "r_wmittens_heart": { "slot": "wrist", "level": 89, "price": 5900, "gems": 0, "feast": "", "since": 15 }, "r_wfingerless": { "slot": "wrist", "level": 24, "price": 150, "gems": 0, "feast": "", "since": 15 }, "r_wfingerless_stripes": { "slot": "wrist", "level": 52, "price": 1400, "gems": 0, "feast": "", "since": 15 }, "r_wfingerless_leather": { "slot": "wrist", "level": 94, "price": 6900, "gems": 0, "feast": "", "since": 15 }, "r_wrubbergloves": { "slot": "wrist", "level": 1, "price": 10, "gems": 0, "feast": "", "since": 15 }, "r_wbowcuff": { "slot": "wrist", "level": 21, "price": 125, "gems": 0, "feast": "", "since": 15 }, "r_wbowcuff_velvet": { "slot": "wrist", "level": 109, "price": 13500, "gems": 0, "feast": "", "since": 15 }, "r_bbackpack": { "slot": "back", "level": 2, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_bbackpack_paw": { "slot": "back", "level": 11, "price": 95, "gems": 0, "feast": "", "since": 15 }, "r_bbackpack_camo": { "slot": "back", "level": 39, "price": 1250, "gems": 0, "feast": "", "since": 15 }, "r_bbackpack_denim": { "slot": "back", "level": 54, "price": 4250, "gems": 0, "feast": "", "since": 15 }, "r_bschoolbag": { "slot": "back", "level": 3, "price": 35, "gems": 0, "feast": "", "since": 15 }, "r_bschoolbag_rocket": { "slot": "back", "level": 27, "price": 470, "gems": 0, "feast": "", "since": 15 }, "r_bschoolbag_tartan": { "slot": "back", "level": 52, "price": 3500, "gems": 0, "feast": "", "since": 15 }, "r_bminipack": { "slot": "back", "level": 1, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_bminipack_velvet": { "slot": "back", "level": 12, "price": 0, "gems": 15, "feast": "", "since": 15 }, "r_bminipack_leopard": { "slot": "back", "level": 60, "price": 5700, "gems": 0, "feast": "", "since": 15 }, "r_bcatpack": { "slot": "back", "level": 8, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_bcatpack_fish": { "slot": "back", "level": 74, "price": 9550, "gems": 0, "feast": "", "since": 15 }, "r_bjetpack": { "slot": "back", "level": 88, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_bjetpack_galaxy": { "slot": "back", "level": 66, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_bshell": { "slot": "back", "level": 41, "price": 1500, "gems": 0, "feast": "", "since": 15 }, "r_bshell_velvet": { "slot": "back", "level": 52, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_bquiver": { "slot": "back", "level": 30, "price": 580, "gems": 0, "feast": "", "since": 15 }, "r_bguitar": { "slot": "back", "level": 13, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_bguitar_star": { "slot": "back", "level": 91, "price": 15500, "gems": 0, "feast": "", "since": 15 }, "r_bballoons": { "slot": "back", "level": 25, "price": 410, "gems": 0, "feast": "", "since": 15 }, "r_bballoons_ani": { "slot": "back", "level": 7, "price": 135, "gems": 0, "feast": "animals", "since": 15 }, "r_bcape": { "slot": "back", "level": 6, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_bcape_velvet": { "slot": "back", "level": 46, "price": 2700, "gems": 0, "feast": "", "since": 15 }, "r_bcape_star": { "slot": "back", "level": 82, "price": 12000, "gems": 0, "feast": "", "since": 15 }, "r_bcloak": { "slot": "back", "level": 49, "price": 2700, "gems": 0, "feast": "", "since": 15 }, "r_bcloak_satin": { "slot": "back", "level": 71, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_bcloak_hal": { "slot": "back", "level": 5, "price": 105, "gems": 0, "feast": "halloween", "since": 15 }, "r_bfairy": { "slot": "back", "level": 20, "price": 0, "gems": 20, "feast": "", "since": 15 }, "r_bfairy_sequins": { "slot": "back", "level": 61, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_bbutterfly": { "slot": "back", "level": 44, "price": 1850, "gems": 0, "feast": "", "since": 15 }, "r_bbutterfly_velvet": { "slot": "back", "level": 85, "price": 16000, "gems": 0, "feast": "", "since": 15 }, "r_bbutterfly_aurora": { "slot": "back", "level": 59, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_bangel": { "slot": "back", "level": 31, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_bangel_velvet": { "slot": "back", "level": 62, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_bdragon": { "slot": "back", "level": 68, "price": 7850, "gems": 0, "feast": "", "since": 15 }, "r_bdragon_aurora": { "slot": "back", "level": 64, "price": 0, "gems": 45, "feast": "", "since": 15 }, "r_bbat": { "slot": "back", "level": 34, "price": 820, "gems": 0, "feast": "", "since": 15 }, "r_bbat_hal": { "slot": "back", "level": 7, "price": 310, "gems": 0, "feast": "halloween", "since": 15 }, "r_bbee": { "slot": "back", "level": 19, "price": 250, "gems": 0, "feast": "", "since": 15 }, "r_bbigbow": { "slot": "back", "level": 17, "price": 195, "gems": 0, "feast": "", "since": 15 }, "r_bbigbow_velvet": { "slot": "back", "level": 77, "price": 13000, "gems": 0, "feast": "", "since": 15 }, "r_bpicnic": { "slot": "back", "level": 4, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_bfoxtail": { "slot": "back", "level": 15, "price": 155, "gems": 0, "feast": "", "since": 15 }, "r_bfoxtail_velvet": { "slot": "back", "level": 54, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_bcattail": { "slot": "back", "level": 10, "price": 80, "gems": 0, "feast": "", "since": 15 }, "r_bcattail_tiger": { "slot": "back", "level": 79, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_bdinotail": { "slot": "back", "level": 23, "price": 350, "gems": 0, "feast": "", "since": 15 }, "r_bdinotail_leopard": { "slot": "back", "level": 101, "price": 21500, "gems": 0, "feast": "", "since": 15 }, "r_byogamat": { "slot": "back", "level": 5, "price": 45, "gems": 0, "feast": "", "since": 15 }, "r_byogamat_waves": { "slot": "back", "level": 65, "price": 7000, "gems": 0, "feast": "", "since": 15 }, "r_bsurfboard": { "slot": "back", "level": 32, "price": 690, "gems": 0, "feast": "", "since": 15 }, "r_bsurfboard_stripes": { "slot": "back", "level": 62, "price": 6200, "gems": 0, "feast": "", "since": 15 }, "r_bsurfboard_sunset": { "slot": "back", "level": 57, "price": 0, "gems": 40, "feast": "", "since": 15 }, "r_xapron": { "slot": "extra", "level": 9, "price": 40, "gems": 0, "feast": "", "since": 15 }, "r_xapron_paw": { "slot": "extra", "level": 21, "price": 165, "gems": 0, "feast": "", "since": 15 }, "r_xapron_stripes": { "slot": "extra", "level": 51, "price": 1750, "gems": 0, "feast": "", "since": 15 }, "r_xapron_gingham": { "slot": "extra", "level": 91, "price": 8550, "gems": 0, "feast": "", "since": 15 }, "r_xbag": { "slot": "extra", "level": 3, "price": 20, "gems": 0, "feast": "", "since": 15 }, "r_xbag_denim": { "slot": "extra", "level": 41, "price": 810, "gems": 0, "feast": "", "since": 15 }, "r_xbag_leopard": { "slot": "extra", "level": 80, "price": 6150, "gems": 0, "feast": "", "since": 15 }, "r_xcrossbody": { "slot": "extra", "level": 2, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_xcrossbody_velvet": { "slot": "extra", "level": 32, "price": 0, "gems": 25, "feast": "", "since": 15 }, "r_xcrossbody_dots": { "slot": "extra", "level": 87, "price": 7500, "gems": 0, "feast": "", "since": 15 }, "r_xtote": { "slot": "extra", "level": 1, "price": 15, "gems": 0, "feast": "", "since": 15 }, "r_xtote_paw": { "slot": "extra", "level": 44, "price": 1000, "gems": 0, "feast": "", "since": 15 }, "r_xtote_flower": { "slot": "extra", "level": 69, "price": 4450, "gems": 0, "feast": "", "since": 15 }, "r_xpurse": { "slot": "extra", "level": 29, "price": 290, "gems": 0, "feast": "", "since": 15 }, "r_xpurse_velvet": { "slot": "extra", "level": 76, "price": 6850, "gems": 0, "feast": "", "since": 15 }, "r_xpurse_sequins": { "slot": "extra", "level": 62, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_xbumbag": { "slot": "extra", "level": 11, "price": 50, "gems": 0, "feast": "", "since": 15 }, "r_xbumbag_camo": { "slot": "extra", "level": 48, "price": 1350, "gems": 0, "feast": "", "since": 15 }, "r_xbumbag_pizza": { "slot": "extra", "level": 84, "price": 6850, "gems": 0, "feast": "", "since": 15 }, "r_xtoolbelt": { "slot": "extra", "level": 13, "price": 65, "gems": 0, "feast": "", "since": 15 }, "r_xcamera": { "slot": "extra", "level": 35, "price": 490, "gems": 0, "feast": "", "since": 15 }, "r_xbinoculars": { "slot": "extra", "level": 23, "price": 195, "gems": 0, "feast": "", "since": 15 }, "r_xsash": { "slot": "extra", "level": 54, "price": 2300, "gems": 0, "feast": "", "since": 15 }, "r_xsash_velvet": { "slot": "extra", "level": 52, "price": 0, "gems": 30, "feast": "", "since": 15 }, "r_xsash_sequins": { "slot": "extra", "level": 66, "price": 0, "gems": 35, "feast": "", "since": 15 }, "r_xsuspenders": { "slot": "extra", "level": 7, "price": 30, "gems": 0, "feast": "", "since": 15 }, "r_xsuspenders_stripes": { "slot": "extra", "level": 65, "price": 3800, "gems": 0, "feast": "", "since": 15 }, "r_xsuspenders_duck": { "slot": "extra", "level": 99, "price": 11000, "gems": 0, "feast": "", "since": 15 }, "r_xharness": { "slot": "extra", "level": 32, "price": 370, "gems": 0, "feast": "", "since": 15 }, "r_xleash": { "slot": "extra", "level": 5, "price": 25, "gems": 0, "feast": "", "since": 15 }, "r_xleash_bone": { "slot": "extra", "level": 72, "price": 4900, "gems": 0, "feast": "", "since": 15 }, "r_xtreatbag": { "slot": "extra", "level": 18, "price": 120, "gems": 0, "feast": "", "since": 15 }, "r_xtreatbag_bone": { "slot": "extra", "level": 103, "price": 12500, "gems": 0, "feast": "", "since": 15 }, "r_xbabysling": { "slot": "extra", "level": 26, "price": 240, "gems": 0, "feast": "", "since": 15 }, "r_xbabysling_dots": { "slot": "extra", "level": 61, "price": 3250, "gems": 0, "feast": "", "since": 15 }, "r_xbabysling_cloud": { "slot": "extra", "level": 107, "price": 14000, "gems": 0, "feast": "", "since": 15 }, "r_xlifevest": { "slot": "extra", "level": 38, "price": 630, "gems": 0, "feast": "", "since": 15 }, "r_xlifevest_stripes": { "slot": "extra", "level": 116, "price": 17500, "gems": 0, "feast": "", "since": 15 }, "r_xreflex": { "slot": "extra", "level": 16, "price": 95, "gems": 0, "feast": "", "since": 15 } }, "start": { "skin": 2, "eyes": 0, "hair": "r_bob", "tint": 3, "beard": "", "freckles": 0, "lash": 0, "top": "r_teepaw", "top1": 13, "top2": 0, "low": "r_trousers", "low1": 4, "low2": 0, "shoe": "r_sneakers", "shoe1": 7, "hat": "", "hat1": 7, "face": "", "face1": 4, "extra": "", "extra1": 10, "shoe2": 18, "hat2": 0, "face2": 20, "extra2": 0, "over": "", "over1": 48, "over2": 0, "sock": "", "sock1": 18, "sock2": 7, "drop": "", "drop1": 7, "neck": "", "neck1": 10, "neck2": 0, "wrist": "", "wrist1": 2, "wrist2": 0, "back": "", "back1": 13, "back2": 0, "paint": "", "dye": "", "dye1": 10, "man": 0, "shape": 0, "nose": 0, "ear": 0, "eye": 0, "eyesize": 2, "eyegap": 2, "eyetilt": 2, "eyes2": 0, "pupil": 0, "brow": 0, "brow1": 0, "browup": 2, "mouth": 0, "lips": 0, "blush": 1, "shade": 0, "liner": 0, "mole": 0, "age": 0, "build": 0, "tall": 2, "beard1": 0 }, "first": 21, "most": { "freckles": 2, "lash": 4, "skin": 24, "eyes": 26, "tint": 43, "dye1": 43, "brow1": 44, "beard1": 44, "eyes2": 27, "lips": 16, "shade": 15, "man": 2, "shape": 12, "nose": 12, "ear": 6, "eye": 12, "eyesize": 5, "eyegap": 5, "eyetilt": 5, "pupil": 3, "brow": 12, "browup": 5, "mouth": 12, "blush": 5, "liner": 3, "mole": 4, "age": 4, "build": 6, "tall": 5, "top1": 51, "top2": 51, "low1": 51, "low2": 51, "shoe1": 51, "hat1": 51, "face1": 51, "extra1": 51, "shoe2": 51, "hat2": 51, "face2": 51, "extra2": 51, "over1": 51, "over2": 51, "sock1": 51, "sock2": 51, "drop1": 51, "neck1": 51, "neck2": 51, "wrist1": 51, "wrist2": 51, "back1": 51, "back2": 51 }, "former": { "skin": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 1, 2, 3, 5, 6, 7, 8, 9, 9, 3, 2, 4, 7], "eyes": [0, 1, 2, 3, 4, 5, 6, 7, 8, 1, 0, 2, 4, 4, 3, 6, 5, 5, 7, 8, 7, 7, 7, 2, 5, 5], "tint": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 0, 1, 1, 2, 3, 5, 6, 7, 8, 7, 9, 3, 4, 5, 5, 10, 8, 10, 11, 8, 12, 12, 13, 12, 13, 6, 6, 6, 8], "cloth": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 0, 4, 4, 8, 4, 0, 0, 1, 2, 4, 12, 13, 10, 1, 8, 9, 6, 3, 17, 0, 17, 8, 17, 15, 4, 6, 9, 3, 1, 9, 14, 4, 1] } };
// What the helpers do. Everyone has one job and only that one, and works only when the player has asked them to come in
// today. They never sow, cook, send parcels, see the vet, play, take animals in or find homes: that is the player's
// part. Their work gives no experience and counts for no task.
var shiftHours = 4;
function wageOf(s, i) {
    var w = lifeData.workers[i];
    // Volunteers want nothing. The others get a day's pay that follows the level.
    return w.wage ? 20 + w.wage * level(s.xp) : 0;
}
// One small thing at a time. False when there is nothing to do just now.
var jobs = {
    water: function (s, t) {
        var cap = lifeData.bowls.water.cap;
        for (var k in s.bowls) {
            var b = s.bowls[k];
            if (b.k !== "water" || b.n > cap / 2)
                continue;
            b.n = cap;
            b.at = t;
            return true;
        }
        return false;
    },
    food: function (s, t) {
        var cap = lifeData.bowls.food.cap, store = s.farm.store;
        var _loop_7 = function (k) {
            var b = s.bowls[k];
            if (b.k !== "food" || b.n > cap / 3)
                return "continue";
            // More of the same, or the plainest food on the shelf. Always from the player's own storage.
            var all = Object.keys(store).filter(function (g) {
                return has(lifeData.meals, g) &&
                    lifeData.meals[g].kind === "food" &&
                    (b.n > 0 ? g === b.g : lifeData.meals[g].who === "any");
            });
            if (!all.length)
                return "continue";
            all.sort(function (x, y) { return goodsData.goods[x].value - goodsData.goods[y].value; });
            var n = Math.min(cap - b.n, store[all[0]]);
            stock(s, all[0], -n);
            b.g = all[0];
            b.n += n;
            b.at = t;
            return { value: true };
        };
        for (var k in s.bowls) {
            var state_3 = _loop_7(k);
            if (typeof state_3 === "object")
                return state_3.value;
        }
        return false;
    },
    garden: function (s, t) {
        var f = s.farm;
        for (var i = 0; i < f.beds.length; i++) {
            var b = f.beds[i];
            if (!b || b.end > t || stored(s) + 2 > barnRoom(s))
                continue;
            stock(s, b.g, 2);
            f.beds[i] = 0;
            return true;
        }
        return false;
    },
    barn: function (s, t) {
        var all = s.farm.posts;
        for (var k in all) {
            var gives = goodsData.posts[k].gives;
            if (!gives || all[k].next > t || all[k].open > t)
                continue;
            var n = givesOf(k, all[k]);
            if (stored(s) + n > barnRoom(s))
                continue;
            stock(s, gives, n);
            all[k].next = t + Math.round(goodsData.posts[k].every * pace(s, k));
            return true;
        }
        return false;
    },
    brush: function (s) {
        var one = null;
        for (var _i = 0, _a = housemates(s); _i < _a.length; _i++) {
            var c = _a[_i];
            if (c.life.coat < 60 && (!one || c.life.coat < one.life.coat))
                one = c;
        }
        if (!one)
            return false;
        // Tidy again. A real wash, and the shine that comes with it, is up to the player.
        one.life.coat = Math.min(75, one.life.coat + 25);
        return true;
    },
    families: function (s, t) {
        if (s.family || !s.familyAt || s.familyAt <= t)
            return false;
        s.familyAt = Math.max(t, s.familyAt - HOUR / 2);
        return true;
    },
};
// The work since the last look, in the order it happened, with the meals in between.
function helpersWork(s, now, season) {
    if (!s.shifts)
        s.shifts = {};
    var turns = [];
    for (var i in s.shifts) {
        var x = s.shifts[i];
        if (x.over)
            continue;
        var most = lifeData.workers[i].most;
        for (var k = x.may; k < most; k++) {
            var t = x.start + Math.floor((k * (x.end - x.start)) / most);
            if (t <= now)
                turns.push({ t: t, i: i });
        }
    }
    turns.sort(function (a, b) { return a.t - b.t; });
    var work = function (i, t) {
        var x = s.shifts[i];
        while (x.did < x.may && jobs[lifeData.workers[i].job](s, t))
            x.did++;
    };
    for (var _i = 0, turns_1 = turns; _i < turns_1.length; _i++) {
        var e = turns_1[_i];
        dine(s, e.t, season);
        var all = housemates(s);
        for (var _a = 0, all_6 = all; _a < all_6.length; _a++) {
            var c = all_6[_a];
            drift(c.life, e.t, season, all.length);
        }
        s.shifts[e.i].may++;
        work(e.i, e.t);
    }
    for (var i in s.shifts) {
        var x = s.shifts[i];
        if (x.over)
            continue;
        if (now < x.end)
            work(i, now);
        else {
            x.over = true;
            // Nothing to do all day is not the player's loss.
            if (!x.did && x.wage) {
                credit(s, "wageback:" + i + ":" + x.start, x.wage, now);
                x.back = true;
            }
        }
    }
}
// shift:<helper>:<wage>: asks one helper to come in. Once a day, four hours, a fixed number of small jobs.
function startShift(s, i, confirmed, now) {
    var w = lifeData.workers[i], day = Math.floor(now / 86400);
    if (!w || s.crew.indexOf(i) < 0 || !has(jobs, w.job))
        throw Error("ACTION");
    var old = s.shifts[i];
    if (old && (!old.over || old.day === day))
        throw Error("SHIFT");
    var wage = wageOf(s, i);
    if (Number(confirmed) !== wage)
        throw Error("PRICE");
    if (wage)
        credit(s, "wage:" + i + ":" + s.revision, -wage, now);
    s.shifts[i] = {
        day: day,
        start: now,
        end: now + shiftHours * HOUR,
        may: 0,
        did: 0,
        wage: wage,
        over: false,
    };
}
// One shelter that belongs to whoever makes the game. It is finished, and everybody may look around in it without being
// friends. Which account it is stands in a row only the server can write, so a name alone never opens anything.
var openHouse = function () { return ({ collection: "house", key: "open", userId: nobody }); };
var hostName = "Tolo (Owner)", hostLogin = "tolo_owner";
function hostOf(nk) {
    var row = nk.storageRead([openHouse()])[0];
    return row ? row.value.user : "";
}
// The feast of the day decides, then the season. Each kind of place takes its things from the first list that has any.
function sceneFor(s, now) {
    var cal = calendar(now);
    return { key: cal.season + ":" + cal.feast, from: [cal.feast, cal.season] };
}
// Puts away what belonged to the last season and sets out the new. Whatever the owner has placed or moved stays, and a
// place somebody has built on is simply left out. Returns whether anything changed.
function dressHouse(s, now) {
    var o = s.open;
    if (!o || !s.ground)
        return false;
    var scene = sceneFor(s, now);
    if (o.on === scene.key)
        return false;
    var same = function (a, b) { return a.join() === b.join(); }, decor = s.ground.decor.filter(function (t) { return !(o.put || []).some(function (p) { return same(p, t); }); }), put = [], nth = {}, used = {}, cells = function (t) {
        var c = groundData.catalog[t[0]], b = footprint(t[1], t[2], c.w, c.d, t[3]), out = [];
        for (var x = b[0]; x < b[0] + b[2]; x++)
            for (var z = b[1]; z < b[1] + b[3]; z++)
                out.push(x + "," + z);
        return out;
    };
    for (var _i = 0, decor_1 = decor; _i < decor_1.length; _i++) {
        var t = decor_1[_i];
        if (groundData.catalog[t[0]].layer)
            for (var _a = 0, _b = cells(t); _a < _b.length; _a++) {
                var c = _b[_a];
                used[c] = true;
            }
    }
    var _loop_8 = function (place_1) {
        var kind = place_1[0], name_1 = scene.from.filter(function (k) { return k && o.scenes[k] && o.scenes[k][kind]; })[0], list = name_1 ? o.scenes[name_1][kind] : [];
        if (!list.length || decor.length + put.length >= itemLimit)
            return "continue";
        nth[kind] = (nth[kind] || 0) + 1;
        var k = list[(nth[kind] - 1) % list.length];
        if (!k || !has(groundData.catalog, k))
            return "continue";
        var t = [k, place_1[1], place_1[2], place_1[3]], on = cells(t);
        if (on.some(function (c) { return used[c]; }))
            return "continue";
        on.forEach(function (c) { return (used[c] = true); });
        put.push(t);
    };
    for (var _c = 0, _d = o.slots; _c < _d.length; _c++) {
        var place_1 = _d[_c];
        _loop_8(place_1);
    }
    // A door must never be blocked by a snowman. Only the thing that is in the way is left out.
    var lvl = level(s.xp), stands = function (more) { return !groundError({ spots: s.ground.spots, decor: decor.concat(more) }, lvl, s.cleared); };
    o.put = put;
    if (!stands(put)) {
        o.put = [];
        for (var _e = 0, put_1 = put; _e < put_1.length; _e++) {
            var t = put_1[_e];
            if (stands(o.put.concat([t])))
                o.put.push(t);
        }
    }
    s.ground.decor = decor.concat(o.put);
    o.on = scene.key;
    // Everything on show is owned, or the shelter could not be rearranged.
    var count = placed(s.ground);
    for (var k in count)
        s.items[k] = Math.max(s.items[k] || 0, count[k]);
    var _loop_9 = function (c) {
        if (c.den && !s.ground.decor.some(function (t) { return same(t.slice(0, 3), c.den); }))
            delete c.den;
    };
    for (var _f = 0, _g = s.residents || []; _f < _g.length; _f++) {
        var c = _g[_f];
        _loop_9(c);
    }
    s.gridRevision = (s.gridRevision || 0) + 1;
    return true;
}
// What a visitor sees is dressed for today. The first visitor of a new season also saves it, so the work is done once.
// Two at the same moment, or the owner playing just then, is fine: the next visitor saves it instead.
function dressForVisit(nk, row, now) {
    var s = row.value;
    if (!dressHouse(s, now))
        return;
    try {
        saveMain(nk, row.userId, s, row.version);
    }
    catch (e) { }
}
// The name on the pinned row, for everyone who opens the list of friends. "" and nothing pinned without an open house.
function hostCard(req, row) {
    if (!row)
        return null;
    var s = row.value;
    return { id: row.userId, name: s.user || hostName, level: level(s.xp), nation: s.nation || "", me: wornFor(req, s.me) };
}
// Owner's side only, through office(). Makes the account the first time. After that it takes a clear "replace" to change
// what stands there, and friends, letters and purchases stay with the account.
function openDoors(nk, req) {
    var user = hostOf(nk);
    if (user && !req.replace)
        return { code: "EXISTS", id: user };
    if (!req.state || !req.state.ground || !req.email || String(req.password || "").length < 16)
        return { code: "INVALID" };
    if (groundError(req.state.ground, level(req.state.xp), req.state.cleared))
        return { code: "SHAPE" };
    var id = "";
    try {
        id = nk.authenticateEmail(req.email, req.password, hostLogin, true).userId;
    }
    catch (e) {
        return { code: "PASSWORD" };
    }
    if (user && user !== id)
        return { code: "OTHER", id: user };
    nk.accountUpdateId(id, hostLogin, hostName);
    var s = req.state, old = nk.storageRead([mainKey(id)])[0];
    s.friendCode = id;
    s.user = hostName;
    s.userAt = 0;
    if (old)
        for (var _i = 0, _a = ["social", "orders", "purse", "purchased", "history", "revision"]; _i < _a.length; _i++) {
            var k = _a[_i];
            if (old.value[k] !== undefined)
                s[k] = old.value[k];
        }
    var at = openHouse();
    saveMain(nk, id, s, old ? old.version : "*", [
        { collection: at.collection, key: at.key, userId: at.userId, value: { user: id }, permissionRead: 0, permissionWrite: 0 },
    ]);
    return { code: "OK", id: id };
}
// Signing in with a password is for accounts made on the owner's side. Nobody can make one from outside, so the game
// never collects a player's e-mail address.
function knownOnly(ctx, logger, nk, data) {
    data.create = false;
    return data;
}
// Doors the server program has from before and the game never uses. Left open, a tampered app could add an address, or
// show itself to children under any name at all, past the rules in online().
function notUsed() {
    throw Error("Not used in this game");
}
// Under construction. Houses, play things, trees and other large pieces take a while to put up. A piece is unbuilt
// from the day it is bought until its first site is finished; afterwards it can be moved and stored freely.
// Gifts and everything in the guided start can be finished at once for free.
var instant = ["path", "flag"];
function siteTime(kind) {
    var c = has(groundData.catalog, kind) ? groundData.catalog[kind] : null;
    if (!c || !c.layer || c.walk || instant.indexOf(c.group) >= 0)
        return 0;
    if (!has(lifeData.homes, kind) && c.w * c.d < 2)
        return 0;
    var t = c.gems ? 1800 : Math.min(14400, 60 + 1.2 * c.price);
    return Math.round(t / 30) * 30;
}
function bought(s, kind, free) {
    if (free === void 0) { free = false; }
    if (!siteTime(kind))
        return;
    if (!s.raw)
        s.raw = {};
    if (!s.raw[kind])
        s.raw[kind] = [0, 0];
    s.raw[kind][0]++;
    if (free)
        s.raw[kind][1]++;
}
function siteAt(s, x, z) {
    for (var _i = 0, _a = s.sites || []; _i < _a.length; _i++) {
        var j = _a[_i];
        if (j.x === x && j.z === z)
            return j;
    }
    return null;
}
// Compares the plan before and after. Moved sites keep their clock, stored ones go back to the shed unbuilt.
function siteWork(s, before, after, now) {
    if (!s.raw && !s.sites)
        return;
    var kinds = {};
    for (var k in s.raw || {})
        kinds[k] = 1;
    for (var _i = 0, _a = s.sites || []; _i < _a.length; _i++) {
        var j = _a[_i];
        kinds[j.k] = 1;
    }
    var _loop_10 = function (k) {
        var at = function (list) {
            return list.filter(function (t) { return t[0] === k; }).map(function (t) { return t.slice(1); });
        }, same = function (a, b) { return a[0] === b[0] && a[1] === b[1]; }, old = at(before), now_ = at(after), fresh = now_.filter(function (a) { return !old.some(function (b) { return same(a, b); }); }), gone = old.filter(function (a) { return !now_.some(function (b) { return same(a, b); }); });
        var _loop_11 = function (j) {
            if (!gone.some(function (b) { return same(b, [j.x, j.z]); }))
                return "continue";
            gone.splice(gone.map(function (b) { return same(b, [j.x, j.z]); }).indexOf(true), 1);
            var to = fresh.shift();
            if (to) {
                j.x = to[0];
                j.z = to[1];
            }
            else {
                s.sites.splice(s.sites.indexOf(j), 1);
                bought(s, k, !!j.free);
            }
        };
        for (var _b = 0, _c = (s.sites || []).filter(function (x) { return x.k === k; }); _b < _c.length; _b++) {
            var j = _c[_b];
            _loop_11(j);
        }
        var left = s.raw && s.raw[k];
        var more = fresh.length - gone.length;
        while (left && left[0] > 0 && more > 0) {
            var to = fresh.pop();
            startSite(s, k, to[0], to[1], left[1] > 0, now);
            left[0]--;
            if (left[1] > 0)
                left[1]--;
            more--;
        }
        if (left && !left[0])
            delete s.raw[k];
    };
    for (var k in kinds) {
        _loop_10(k);
    }
}
function startSite(s, kind, x, z, free, now) {
    if (!s.sites)
        s.sites = [];
    s.sites.push({
        k: kind,
        x: x,
        z: z,
        start: now,
        end: now + siteTime(kind),
        free: free ? 1 : 0,
    });
}
function sitesDone(s, now) {
    if (!s.sites)
        return;
    var n = s.sites.length;
    s.sites = s.sites.filter(function (j) { return j.end > now; });
    if (n !== s.sites.length)
        count(s, "raised", n - s.sites.length);
}
// During the guided start a few waits can be skipped for nothing, so everybody learns what the lightning does.
var freeSkips = 6;
function gratis(s, confirmed) {
    if (confirmed !== 0 || !(s.tour < 99) || (s.skips || 0) >= freeSkips)
        return false;
    s.skips = (s.skips || 0) + 1;
    return true;
}
function siteAction(s, a, now) {
    // raise:<x>:<z>:<most diamonds>
    var p = a.split(":");
    if (p[0] !== "raise")
        return false;
    var j = siteAt(s, Number(p[1]), Number(p[2]));
    if (!j)
        throw Error("JOB");
    if (!j.free && !gratis(s, Number(p[3])))
        pay(s, price(j.end - now), Number(p[3]));
    j.end = now;
    sitesDone(s, now);
    transfer(s);
    return true;
}
// Test harness only. No client-supplied payment assertions accepted by RPC.
var catalog = { bow: 3, raincoat: 6, bed: 12, outfit: 18, garden: 30 };
function purchase(s, item, confirmed) {
    if (!Object.prototype.hasOwnProperty.call(catalog, item) ||
        confirmed !== catalog[item] ||
        s.gems < confirmed)
        throw Error("PRICE");
    if (!s.owned)
        s.owned = [];
    if (s.owned.indexOf(item) >= 0)
        throw Error("OWNED");
    s.owned.push(item);
    s.gems -= confirmed;
}
function testReceipt(s, r) {
    if (r.environment !== "local" ||
        r.owner !== s.animal.split("/")[0] ||
        [30, 90, 180].indexOf(r.amount) < 0 ||
        !r.id ||
        !/^local-[0-9]+$/.test(r.id))
        throw Error("INVALID");
    if (!s.orders)
        s.orders = {};
    if (!s.purchased)
        s.purchased = 0;
    var old = s.orders[r.id];
    if (r.status === "verified" && !old) {
        s.orders[r.id] = { amount: r.amount, refunded: false };
        s.purchased += r.amount;
        s.gems += r.amount;
    }
    else if (r.status === "refund" && old && !old.refunded) {
        old.refunded = true;
        var take = Math.min(old.amount, s.gems, s.purchased);
        s.gems -= take;
        s.purchased -= take;
        s.support = take < old.amount;
    }
}
// What a grown-up allows in a calendar month, in Norwegian kroner by our own price list. Lowering it counts at once,
// raising it takes a day, so nobody raises it in the heat of the moment.
var purseSteps = [0, 200, 700, 1500, 5000];
var purseWait = 86400;
function purse(s, now) {
    var p = (s.purse = s.purse || { limit: 700, month: "", spent: 0 }), month = new Date(now * 1000).toISOString().slice(0, 7);
    if (p.month !== month) {
        p.month = month;
        p.spent = 0;
    }
    if (p.next && p.next.at <= now) {
        p.limit = p.next.limit;
        delete p.next;
    }
    return p;
}
function setLimit(s, limit, now) {
    var p = purse(s, now);
    if (purseSteps.indexOf(limit) < 0)
        return "INVALID";
    delete p.next;
    if (limit > p.limit)
        p.next = { limit: limit, at: now + purseWait };
    else
        p.limit = limit;
    return "OK";
}
function packOf(sku) {
    return lifeData.packs.filter(function (q) { return q.sku === sku; })[0];
}
// Asked before the phone's shop opens. What has been paid for is always delivered, whatever the limit says.
function mayBuy(s, sku, now) {
    var pack = packOf(sku), p = purse(s, now);
    if (!pack)
        return "INVALID";
    return p.spent + pack.nok > p.limit ? "LIMIT" : "OK";
}
// The part of a payment that is set aside for a real shelter, in øre: a share of what is left after tax and the
// shop's cut. The sums are estimates until the shop's own statement is here, and are kept for the owner only.
function shareOf(nok) {
    var d = partnerData;
    return Math.round(((nok * 100) / (1 + d.vat / 100)) *
        (1 - d.shop_cut / 100) *
        (d.percent / 100));
}
var nobody = "00000000-0000-0000-0000-000000000000";
function shareRow(key, pack, now, test, platform) {
    return {
        collection: "share",
        key: key,
        userId: nobody,
        value: __assign({ at: now, sku: pack.sku, nok: pack.nok, ore: shareOf(pack.nok), percent: partnerData.percent, platform: platform || "unknown", status: test ? "test" : "awaiting_statement", estimated: true }, (test ? { test: true } : {})),
        version: "*",
        permissionRead: 0,
        permissionWrite: 0,
    };
}
// Store statements report the developer's actual proceeds after store commission and transaction taxes.
// This records an obligation only. It cannot send money or activate a public charity claim.
function settleProceeds(nk, req) {
    var line = req.line;
    if (!line || !/^[A-Za-z0-9_.:-]{1,100}$/.test(line.id) ||
        ["apple", "google"].indexOf(line.platform) < 0 ||
        !/^20[0-9]{2}-(0[1-9]|1[0-2])$/.test(line.period) ||
        !/^[A-Z]{3}$/.test(line.currency) ||
        typeof line.net_minor !== "number" || !isFinite(line.net_minor) ||
        Math.floor(line.net_minor) !== line.net_minor || Math.abs(line.net_minor) > 1e12)
        return "INVALID";
    var value = {
        platform: line.platform, statement: line.id, period: line.period,
        currency: line.currency, net_minor: line.net_minor,
        percent: partnerData.percent,
        contribution_minor: (line.net_minor < 0 ? -1 : 1) *
            Math.round(Math.abs(line.net_minor) * partnerData.percent / 100),
        status: "recorded_not_paid",
    };
    var at = { collection: "settlements", key: nk.sha256Hash(line.platform + ":" + line.id), userId: nobody };
    var old = nk.storageRead([at])[0];
    if (old)
        return JSON.stringify(old.value) === JSON.stringify(value) ? "USED" : "CONFLICT";
    try {
        nk.storageWrite([{ collection: at.collection, key: at.key, userId: at.userId,
                value: value, version: "*", permissionRead: 0, permissionWrite: 0 }]);
    }
    catch (e) {
        return "CONFLICT";
    }
    return "OK";
}
// Apple and Google tell the server when money is given back. The diamonds that are left go back too, never below
// zero, and the shelter's share is crossed out.
function givenBack(nk, transactionId, now) {
    for (var _i = 0, _a = ["apple", "google", "test"]; _i < _a.length; _i++) {
        var platform = _a[_i];
        var key = nk.sha256Hash(platform + ":" + transactionId), paid = nk.storageRead([
            { collection: "receipts", key: key, userId: nobody },
        ])[0];
        if (!paid)
            continue;
        var row = nk.storageRead([mainKey(paid.value.user)])[0], share = nk.storageRead([
            { collection: "share", key: key, userId: nobody },
        ])[0], more = [];
        if (share && !share.value.back) {
            var v = JSON.parse(JSON.stringify(share.value));
            v.back = now;
            more.push({
                collection: "share",
                key: key,
                userId: nobody,
                value: v,
                version: share.version,
                permissionRead: 0,
                permissionWrite: 0,
            });
        }
        var s = row ? JSON.parse(JSON.stringify(row.value)) : null, order = s && s.orders ? s.orders[transactionId] : null;
        if (order && !order.refunded) {
            order.refunded = true;
            var take = Math.min(order.amount, s.gems);
            s.gems -= take;
            s.purchased = Math.max(0, (s.purchased || 0) - order.amount);
            var pack = packOf(paid.value.sku), p = purse(s, now);
            if (pack &&
                new Date(paid.value.at * 1000).toISOString().slice(0, 7) === p.month)
                p.spent = Math.max(0, p.spent - pack.nok);
            saveMain(nk, paid.value.user, s, row.version, more);
        }
        else if (more.length)
            nk.storageWrite(more);
        else
            return "BEFORE";
        return "OK";
    }
    return "UNKNOWN";
}
function shopNews(ctx, logger, nk, purchase, payload) {
    if (purchase && purchase.refundTime)
        givenBack(nk, String(purchase.transactionId), Math.floor(Date.now() / 1000));
}
// The guided start. The player walks through the shelter with Daria, chooses three things for free and puts
// them where they like. Progress is stored, so the tour goes on where it stopped on any phone.
var tourLast = 13;
// The longer walk of newer apps. Each stop has a name; the number beside it is where an older app would be.
var guideStops = [
    ["hello", 0],
    ["home", 1],
    ["raise", 2],
    ["intake", 2],
    ["fill", 3],
    ["wash", 4],
    ["cuddle", 5],
    ["play", 5],
    ["romp", 6],
    ["reap", 6],
    ["sow", 7],
    ["make", 7],
    ["take", 8],
    ["parcel", 8],
    ["house", 9],
    ["family", 10],
    ["green", 10],
    ["goals", 11],
    ["me", 11],
    ["name", 12],
];
var kitChoices = {
    home: ["doghouse", "cathouse", "doghouse2"],
    play: ["seesaw", "dogpool", "ballpit"],
    green: ["bubblegum", "lilactree", "mintmaple"],
};
function tourState(s) {
    // Players from before the tour already know their way around.
    if (s.tour === undefined)
        s.tour = 99;
    if (!s.kit)
        s.kit = {};
    // Where an older app left off.
    if (s.tour >= 99)
        s.guide = 99;
    else if (s.guide === undefined || guideStops[s.guide][1] < s.tour) {
        s.guide = 0;
        while (guideStops[s.guide][1] < s.tour)
            s.guide++;
    }
}
// What Daria has ready at each stop, so that whoever owns nothing yet can really do it.
function tourGift(s, name, now) {
    if (name === "fill") {
        s.farm.store.dryfood = (s.farm.store.dryfood || 0) + 6;
        var guest = housemates(s).filter(function (c) { return !c.mine; }).pop() || housemates(s).pop();
        if (guest)
            s.guidePet = guest.caseNo;
    }
    // The beds she points at are ripe, and what was picked is enough for the first mash.
    if (name === "reap")
        for (var i = 0; i < s.farm.beds.length; i++)
            if (s.farm.beds[i] === 0)
                s.farm.beds[i] = {
                    g: "carrot",
                    at: now - goodsData.goods.carrot.time,
                    end: now,
                };
    for (var _i = 0, _a = s.residents || []; _i < _a.length; _i++) {
        var c = _a[_i];
        if (c.partner || (s.guidePet !== undefined && c.caseNo !== s.guidePet))
            continue;
        if (name === "cuddle")
            c.wish = { k: "cuddle", g: "", at: now };
        if (name === "romp" && c.life)
            c.life.energy = Math.max(c.life.energy, 70);
    }
    if (name === "parcel") {
        // A first parcel that asks for just what came out of the pot.
        var t = s.farm.tickets[0];
        t.want = [["mash", 1]];
        t.coins = 26;
        t.xp = 8;
        t.who = 0;
        t.ready = now;
    }
}
function tourAction(s, a, now) {
    // Things in the playroom are play too.
    var p = a.replace(/^frolic:/, "romp:").split(":");
    if (p[0] === "kit") {
        if (s.tour >= 99 || !has(kitChoices, p[1]) || has(s.kit, p[1]))
            throw Error("ACTION");
        if (kitChoices[p[1]].indexOf(p[2]) < 0)
            throw Error("ITEM");
        var at = [Number(p[3]), Number(p[4]), Number(p[5])];
        for (var _i = 0, at_1 = at; _i < at_1.length; _i++) {
            var n_1 = at_1[_i];
            if (n_1 % 1 || !(n_1 > -100 && n_1 < 100))
                throw Error("PLAN");
        }
        var next = JSON.parse(JSON.stringify(s.ground));
        next.decor.push([p[2], at[0], at[1], at[2]]);
        var bad = groundError(next, level(s.xp), s.cleared);
        if (bad)
            throw Error(bad);
        s.ground = next;
        s.items[p[2]] = (s.items[p[2]] || 0) + 1;
        s.kit[p[1]] = p[2];
        // It has to be put up first, like everything else. This one can be finished at once for free.
        if (siteTime(p[2]))
            startSite(s, p[2], at[0], at[1], true, now);
        s.gridRevision = (s.gridRevision || 0) + 1;
        award(s, 5);
        return true;
    }
    if (p[0] === "guide" && Number(p[1]) !== 99) {
        var n_2 = Number(p[1]);
        if (s.tour >= 99 || n_2 !== s.guide + 1 || n_2 > guideStops.length)
            throw Error("ACTION");
        s.guide = n_2;
        if (n_2 < guideStops.length) {
            s.tour = guideStops[n_2][1];
            tourGift(s, guideStops[n_2][0], now);
        }
        else
            finishTour(s, now);
        return true;
    }
    if (p[0] !== "tour" && p[0] !== "guide")
        return false;
    var n = Number(p[1]);
    if (s.tour >= 99)
        throw Error("ACTION");
    if (n === 99) {
        // Skipped: what was not chosen yet waits in the shed, so nobody loses anything.
        for (var k in kitChoices)
            if (!has(s.kit, k)) {
                var it = kitChoices[k][0];
                s.items[it] = (s.items[it] || 0) + 1;
                s.kit[k] = it;
                bought(s, it, true);
            }
        s.tour = s.guide = 99;
        return true;
    }
    if (n !== s.tour + 1 || n > tourLast)
        throw Error("ACTION");
    s.tour = n;
    // Daria brings the first bag of food, so the bowl can really be filled.
    if (n === 3)
        tourGift(s, "fill", now);
    if (n === 6)
        tourGift(s, "reap", now);
    if (n === tourLast)
        finishTour(s, now);
    return true;
}
function finishTour(s, now) {
    s.tour = s.guide = 99;
    credit(s, "tour", 150, now);
    s.gems += 3;
    award(s, 15);
}
// One local harbor, reset at Monday 00:00 UTC. Scores are anonymous.
var correctChoice = [0, 1, 1, 0, 1, 0, 0, 1, 0, 1];
function volunteer(ctx, logger, nk, body) {
    if (!legalAccepted(ctx, nk))
        return '{"code":"TERMS"}';
    var req = JSON.parse(body), id = ctx.userId;
    if (!id || req.protocol !== 1)
        return '{"code":"AUTH"}';
    var now = Math.floor(Date.now() / 1000), week = Math.floor((Math.floor(now / 86400) + 3) / 7);
    var board = {
        collection: "club",
        key: "harbor-" + week,
        userId: "00000000-0000-0000-0000-000000000000",
    };
    var row = nk.storageRead([board])[0];
    var data = row
        ? JSON.parse(JSON.stringify(row.value))
        : { revision: 0, players: {}, goal: 500, total: 0 };
    var members = data.players;
    var player = members[id];
    var active = function () { return Object.keys(members).filter(function (k) { return members[k].joined; }); };
    function view(code) {
        var list = active();
        var score = player ? player.score : 0;
        return JSON.stringify({
            code: code,
            revision: data.revision,
            week: week,
            joined: !!player && player.joined,
            total: data.total,
            goal: data.goal,
            count: list.length,
            score: score,
            turn: player ? player.turn : 0,
            rank: player && player.joined
                ? 1 + list.filter(function (k) { return members[k].score > score; }).length
                : 0,
        });
    }
    if (req.action === "show")
        return view("OK");
    if (!req.command_id ||
        typeof req.command_id !== "string" ||
        req.week !== week)
        return view("INVALID");
    if (player && req.command_id === player.last)
        return view("REPLAY");
    if (req.expected_revision !== data.revision)
        return view("CONFLICT");
    if (req.action === "join") {
        if (active().length >= 20)
            return view("FULL");
        if (!player)
            player = members[id] = { score: 0, turn: 0 };
        player.joined = true;
        if (!data.total)
            data.goal = 500 * active().length;
    }
    else if (!player || !player.joined)
        return view("PRIVATE");
    else if (req.action === "leave")
        player.joined = false;
    else if (req.action === "answer") {
        if (player.turn >= 10 ||
            player.turn !== req.turn ||
            [0, 1].indexOf(req.choice) < 0)
            return view("INVALID");
        if (correctChoice[player.turn] === req.choice) {
            player.score += 100;
            data.total += 100;
        }
        player.turn++;
    }
    else
        return view("INVALID");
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
    }
    catch (e) {
        return '{"code":"CONFLICT"}';
    }
    return view("OK");
}
