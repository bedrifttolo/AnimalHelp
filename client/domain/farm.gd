extends RefCounted
# Reads the shelter's daily work out of the server state. Same numbers as server/farm.ts.
const Goods = preload("res://domain/goods.gd")
const Lang = preload("res://domain/lang.gd")
const SPECIAL = ["plank", "nail", "paint"]


static func have(s: Dictionary, k: String) -> int:
	return int(s.get("farm", {}).get("store", {}).get(k, 0))


static func room_left(s: Dictionary) -> int:
	return int(s.farm.get("room", 60)) - int(s.farm.get("used", 0))


static func enough(s: Dictionary, want: Array) -> bool:
	return want.all(func(w): return have(s, w[0]) >= int(w[1]))


static func can_make(s: Dictionary, k: String) -> bool:
	var needs: Dictionary = Goods.GOODS[k].get("needs", {})
	return needs.keys().all(func(i): return have(s, i) >= int(needs[i]))


# What the village fair gives for goods left over. Same rule as the server.
static func fair_price(k: String, n: int) -> int:
	return maxi(1, floori(int(Goods.GOODS[k].value) * n * 4 / 10.0))


static func bed_limit(level: int) -> int:
	return mini(int(Goods.BEDS.most), 3 + level)


static func bed_price(n: int) -> int:
	return 15 + 12 * (n - int(Goods.BEDS.start)) * (n - int(Goods.BEDS.start) + 1)


static func barn_needs(s: Dictionary) -> int:
	return 1 + int(int(s.farm.barn) / 2.0)


static func barn_gems(s: Dictionary) -> int:
	var missing := 0
	for k: String in SPECIAL:
		missing += maxi(0, barn_needs(s) - have(s, k))
	return missing * 2


# "oven2" is a second oven: it makes what the first one makes.
static func base(k: String) -> String:
	return Goods.POSTS[k].get("of", k)


static func title(k: String) -> String:
	return Lang.of(Goods.POSTS[k]) + (" %d" % int(Goods.POSTS[k].n) if Goods.POSTS[k].has("n") else "")


static func star(post: Dictionary) -> int:
	return int(post.get("star", 1))


# [level, coins, seconds] of the next star, or empty at five.
static func next_star(k: String, post: Dictionary) -> Array:
	return Goods.POSTS[k].stars[star(post) - 1] if star(post) < 5 else []


static func helped(s: Dictionary, k: String) -> int:
	var n := 0
	for id in Goods.HELP[base(k)]:
		n += maxi(0, int(s.built.get(str(int(id)), 1)) - 1)
	return n


# Share of the usual time. Stars and finer buildings make it shorter.
static func pace(s: Dictionary, k: String, stars := 0) -> float:
	return float(Goods.STAR.speed[(stars if stars else star(s.farm.posts[k])) - 1]) * (1 - helped(s, k) / 100.0)


static func slots(post: Dictionary) -> int:
	return int(post.slots) + int(Goods.STAR.slots[star(post) - 1])


static func gives(k: String, post: Dictionary) -> int:
	return int(Goods.POSTS[k].amount) + int(Goods.STAR.more[star(post) - 1])


# How far a place has come, for the finer paints. Same as stageOf in server/farm.ts.
static func stage(s: Dictionary, key: String) -> int:
	if key in ["w_orders", "w_barn"] or key.begins_with("h"):
		return mini(5, 1 + int(int(s.get("house", 1)) / 2.0))
	if key.begins_with("w_"):
		return star(s.farm.posts[key.substr(2)]) if s.farm.posts.has(key.substr(2)) else 0
	return int(s.built.get(key, 0))


static func style_price(level: int) -> int:
	return int(Goods.STYLE.price[0]) + int(Goods.STYLE.price[1]) * level


static func crops(level: int) -> Array:
	return Goods.GOODS.keys().filter(func(k): return Goods.GOODS[k].kind == "crop" and int(Goods.GOODS[k].level) <= level + 4)


static func made_in(post: String) -> Array:
	return Goods.GOODS.keys().filter(func(k): return Goods.GOODS[k].get("from", "") == base(post) and Goods.GOODS[k].kind == "made")


static func finished(post: Dictionary, now: int) -> Array:
	return post.get("q", []).filter(func(j): return int(j.end) <= now)


static func waiting(post: Dictionary, now: int) -> Array:
	return post.get("q", []).filter(func(j): return int(j.end) > now)


static func stat(s: Dictionary, level: int, name: String) -> int:
	var part := name.split(":")
	if part[0] == "built":
		return int(s.built.has(part[1])) if part.size() > 1 else s.built.size()
	if part[0] == "own":
		return int(s.farm.posts.has(part[1]))
	match name:
		"beds":
			return s.farm.beds.size()
		"barn":
			return int(s.farm.barn)
		"level":
			return level
		"works":
			return s.farm.posts.keys().filter(func(k): return Goods.POSTS[k].has("makes") and !Goods.POSTS[k].has("of")).size()
		"stars":
			return s.farm.posts.values().reduce(func(n, p): return n + star(p) - 1, 0)
		"twins":
			return s.farm.posts.keys().filter(func(k): return Goods.POSTS[k].has("of")).size()
		"painted":
			return s.get("looks", {}).size()
		"tier3":
			return s.built.values().filter(func(t): return int(t) >= 3).size()
		"maps":
			return s.get("maps", ["fjord"]).size()
		"house":
			return int(s.get("house", 1)) - 1
		"toys":
			return s.get("toys", {}).size()
		"clear":
			return s.get("cleared", {}).size()
	return int(s.farm.stats.get(name, 0))


# {"goal", "i", "got", "need"} or empty when every goal is done.
static func goal(s: Dictionary, level: int) -> Dictionary:
	var i := int(s.farm.goal.i)
	if i >= Goods.GOALS.size():
		return {}
	var g: Dictionary = Goods.GOALS[i]
	var steady := ["built", "own", "beds", "barn", "level", "works", "stars", "twins", "painted", "tier3", "maps", "house", "toys", "clear"].has(g.stat.get_slice(":", 0))
	var got := stat(s, level, g.stat) - (0 if steady else int(s.farm.goal.from))
	return {"goal": g, "i": i, "got": clampi(got, 0, int(g.n)), "need": int(g.n)}


static func badges_ready(s: Dictionary, level: int) -> int:
	var n := 0
	for i in Goods.BADGES.size():
		var at := int(s.farm.badges.get(str(i), 0))
		if at < 3 and stat(s, level, Goods.BADGES[i].stat) >= int(Goods.BADGES[i].n[at]):
			n += 1
	return n


# What a new level opens: goods, workshops, sources and buildings.
static func opened(level: int) -> Array:
	var list: Array = []
	for k: String in Goods.GOODS:
		if int(Goods.GOODS[k].level) == level and Goods.GOODS[k].kind != "special":
			list.append(["g_" + k, Goods.GOODS[k]])
	for k: String in Goods.POSTS:
		if int(Goods.POSTS[k].level) == level:
			list.push_front(["w_" + base(k), Goods.POSTS[k], title(k)])
	return list
