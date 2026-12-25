extends RefCounted
# How animals live between the stories, levels up to 120, the main house, helpers and seasons. Same rules as server/life.ts.
const Lang = preload("res://domain/lang.gd")
const Data = preload("res://domain/life_data.gd")
const Levels = preload("res://domain/levels.gd")
const Goods = preload("res://domain/goods.gd")
const Ground = preload("res://domain/ground.gd")
const Buildings = preload("res://domain/buildings.gd")
const TIER_COST = [0, 1, 1.6, 2.5, 7, 16, 34]
const TIER_TIME = [0, 1, 1.25, 1.75, 4, 8, 14]
const TIER_HOUSE = [0, 1, 1, 1, 7, 9, 11]
# What an animal asks for: picture above it, tool that helps, nb, en.
const ASKS = {
	"thirsty": ["u_thirst", "drink", "er tørst", "is thirsty"], "hungry": ["u_hungry", "food", "er sulten", "is hungry"],
	"extra": ["u_hungry", "food", "vil gjerne ha litt ekstra", "would love a little extra"],
	"vaccine": ["u_vaccine", "vax", "skal ha vaksine", "is due for a vaccine"], "cold": ["u_cold", "warm", "fryser litt", "feels cold"],
	"hot": ["u_hot", "cool", "er varm", "feels hot"], "dirty": ["u_dirty", "bath", "trenger et bad", "needs a bath"],
	"hair": ["u_hair", "clip", "har fått lang pels", "has long, shaggy hair"], "nails": ["u_nails", "nails", "har lange klør", "has long nails"],
	"zoom": ["u_zoom", "play", "har masse energi", "is full of energy"], "teeth": ["t_toothbrush", "teeth", "trenger tannpuss", "needs its teeth brushed"],
	"ears": ["t_drops", "ears", "klør i ørene", "has itchy ears"], "hurt": ["t_bandage", "help", "trenger hjelp nå", "needs your help now"]
}


static func xp_at(level: int) -> int:
	var n := level - 1
	return 100 * n + 10 * n * (n - 1) + int(n * (n - 1) * (2 * n - 1) / 3.0)


static func level_of(xp: float) -> int:
	var low := 1
	while low < Data.TOP and xp_at(low + 1) <= xp:
		low += 1
	return low


static func tier_level(id: int, tier: int) -> int:
	return mini(50, id + [0, 0, 2, 5][tier]) if tier <= 3 else mini(118, id + [22, 42, 68][tier - 4])


static func house_for(id: int, tier: int) -> int:
	var h := 1
	while id > int(Data.HQFOR[h - 1]):
		h += 1
	return maxi(h, TIER_HOUSE[tier])


# What the next step of a building costs and what it waits for.
static func upgrade(s: Dictionary, id: int) -> Dictionary:
	var tier := int(s.built.get(str(id), 0)) + 1
	var it: Dictionary = Levels.ALL[id - 1]
	# What costs nothing comes by itself with the level and has no better version.
	var free := int(it.cost) == 0
	if tier > 6 or free and (tier > 1 or level_of(int(s.xp)) >= tier_level(id, 1)):
		return {"tier": 7, "cost": 0, "level": 0, "level_ok": true, "busy": false, "time": 0, "house": 1, "house_ok": true, "can": false}
	var level := tier_level(id, tier)
	var cost := roundi(int(it.cost) * TIER_COST[tier] / 10.0) * 10
	var busy: bool = s.jobs.any(func(j): return int(j.id) == id)
	var ok := level_of(int(s.xp)) >= level
	var need := house_for(id, tier)
	var home := int(s.get("house", 1)) >= need
	return {
		"tier": tier, "cost": cost, "level": level, "level_ok": ok, "busy": busy, "house": need, "house_ok": home,
		"time": mini(86400 if tier <= 3 else 1209600, roundi(int(it.time) * TIER_TIME[tier])),
		"can": ok and home and !busy and hands_busy(s) < crew(s) and int(s.coins) >= cost and id > 1
	}


static func crew(s: Dictionary) -> int:
	return s.get("crew", [0]).size()


# The builders put up houses and improve stations. Everyone does one thing at a time.
static func hands_busy(s: Dictionary) -> int:
	return s.jobs.size() + s.get("farm", {}).get("posts", {}).values().filter(func(p): return p.has("up")).size()


static func in_gems(coins: int) -> int:
	return maxi(1, ceili(pow(coins, .62) / 4))


# A day's pay for a helper, by the same rule as server/shifts.ts. Volunteers want nothing.
static func wage(level: int, i: int) -> int:
	var each := int(Data.WORKERS[i].wage)
	return 20 + each * level if each else 0


# The next step up in how many animals the shelter may hold: [level, animals], or empty at the top.
static func next_room(level: int) -> Array:
	for r: Array in Data.ROOM:
		if int(r[0]) > level:
			return r
	return []


# The same rules as server/arrivals.ts: a journey costs the same whoever it is for.
static func trip_cost(level: int, who: String) -> int:
	var t: Dictionary = Data.ARRIVALS.trip
	return int(floorf((int(t.base) + int(t.each) * level) * (.05 if who == "any" else .1) + .5)) * 10


static func trip_time(s: Dictionary) -> int:
	var less := 0
	for b: Dictionary in Buildings.ALL:
		if s.built.has(str(int(b.id))):
			for e: Dictionary in b.effects:
				if e.type == "trip":
					less += int(e.n)
	return int(Data.ARRIVALS.trip.time) - 60 * less


# Places in the dog and cat houses a player has bought, beyond the ones that came with the land.
static func owned_beds(s: Dictionary) -> int:
	var own := 0
	for k: String in s.get("items", {}):
		if Data.HOMES.has(k):
			own += int(s.items[k]) * int(Data.HOMES[k][1])
	for i in mini(int(s.get("areas", 0)), Ground.Data.SETS.size()):
		for t: Array in Ground.Data.SETS[i]:
			if Data.HOMES.has(t[0]):
				own -= int(Data.HOMES[t[0]][1])
	return maxi(0, own)


# What a thing in the shop costs now. Homes cost more the more there are.
static func shop_price(s: Dictionary, kind: String) -> int:
	var it: Dictionary = Ground.Data.CATALOG[kind]
	if int(it.get("gems", 0)):
		return int(it.gems)
	var own := owned_beds(s) if Data.HOMES.has(kind) else 0
	return int(it.price) + (120 * int(Data.HOMES[kind][1]) * own * own if own else 0)


static func finish_price(left: int) -> int:
	return 0 if left <= 60 else ceili(2 * sqrt((left - 60) / 60.0))


static func clear_cost(zone: int) -> int:
	return [60, 220, 800, 2400, 6000][zone]


static func season(s: Dictionary) -> String:
	return s.get("season", "u")


static func meal_fits(meal: Dictionary, cat: bool) -> bool:
	return meal.who == "any" or meal.who == ("cat" if cat else "dog")


static func fill(meal: Dictionary, c: Dictionary) -> int:
	var age := int(c.get("age", {}).get("stage", 1))
	return roundi(int(meal.fill) * (1.0 if int(meal.stage) in [-1, age] else .6))


# Food of one kind that suits an animal: what is in the storage first, then what the shop has.
static func meals(s: Dictionary, kinds: Array, cat: bool, level: int) -> Array:
	var list: Array = Data.MEALS.keys().filter(
		func(k): return (Data.MEALS[k].kind in kinds and meal_fits(Data.MEALS[k], cat) and Goods.GOODS.has(k) and (int(s.farm.store.get(k, 0)) > 0 or int(Goods.GOODS[k].level) <= level))
	)
	list.sort_custom(func(a, b): return rank(s, a) < rank(s, b))
	return list


static func rank(s: Dictionary, k: String) -> int:
	return int(Goods.GOODS[k].level) + (0 if int(s.farm.store.get(k, 0)) > 0 else 200)


# The best thing to put in a bowl or serve right now, or "".
static func at_hand(s: Dictionary, kinds: Array, cat: bool) -> String:
	for k: String in meals(s, kinds, cat, 0):
		if int(s.farm.store.get(k, 0)) > 0:
			return k
	return ""


# How full, thirsty or rested an animal is right now. The numbers are from the last answer; time has passed since.
static func level_now(c: Dictionary, k: String, now: float) -> float:
	var l: Dictionary = c.life
	var hours := maxf(0, now - float(l.get("at", now))) / 3600.0
	var rate: float = {"food": -7.0 * float(l.get("eats", 1)), "water": -9.0, "energy": 18.0}.get(k, 0.0)
	return clampf(float(l[k]) + rate * hours, 0, 100)


# Why an animal does not want this now, or "". The same rules as server/life.ts, so nobody eats a meal that is not served.
static func refuses(c: Dictionary, what: String, item: String, now: float) -> String:
	if !c.has("life"):
		return ""
	var l: Dictionary = c.life
	match what:
		"feed":
			if !Data.MEALS.has(item):
				return ""
			var meal: Dictionary = Data.MEALS[item]
			if meal.kind == "treat":
				var had: Array = l.get("treats", [0, 0])
				return "TREATS" if int(had[0]) == int(now / 86400) and int(had[1]) >= 3 else ""
			var stat := "water" if meal.kind == "drink" else "food"
			return "FULLUP" if level_now(c, stat, now) >= 85 and !(stat == "food" and "extra" in c.get("asks", [])) else ""
		"drink":
			return "FULLUP" if level_now(c, "water", now) >= 85 else ""
		"bath":
			return "CLEAN" if float(l.coat) >= (70 if item == "" else 85) and float(l.temp) >= 60 else ""
		"comb":
			return "CLEAN" if now - float(l.get("combed", 0)) < 14400 else ""
		"clip":
			return "SHORT" if float(l.hair) < 30 and l.get("style", "natural") == item else ""
		"nails":
			return "SHORT" if float(l.nails) < 30 else ""
		"warm":
			return "WARM" if float(l.temp) >= 60 else ""
		"vax":
			return "VAXED" if int(l.shots) >= 3 or float(l.vaxAt) > now else ""
		"romp":
			return "TIRED" if level_now(c, "energy", now) < 25 else ""
		"teeth", "ears":
			return "TEETHOK" if what == "teeth" and grime(c, "teeth", now) < 25 else "EARSOK" if what == "ears" and grime(c, "ears", now) < 25 else ""
		"exam", "worm":
			return {"exam": "CHECKED", "worm": "TABLET"}[what] if stamped(c, {"exam": 1, "worm": 4}[what]) else ""
		"nip":
			if now - float(l.get("nip", 0)) < 7200:
				return "NIPPED"
			return "KITTEN" if int(c.get("age", {}).get("months", 24)) < 6 else ""
	return ""


# Tartar and wax come slowly. The server has the exact number; this is the last one it sent.
static func grime(c: Dictionary, k: String, _now: float) -> float:
	return float(c.get("life", {}).get("health", {}).get(k, 0))


# The six stamps of the health passport: vaccines, check-up, teeth, ears, tablet and claws.
static func stamped(c: Dictionary, i: int) -> bool:
	var list: Array = c.get("life", {}).get("stamps", [])
	return i < list.size() and int(list[i]) == 1


# What medicine and borrowed tools cost at a level. The server has the same rule in health.ts.
static func cure_price(price: int, level: int) -> int:
	return int(floor(price * (1 + clampi(level - 10, 0, 30) / 20.0) + .5))


# One of something from the medicine cupboard.
static func from_bag(k: String, level: int) -> int:
	return cure_price(int(Data.CLINIC.stock[k].price), level)


# Seconds until it wants the same thing again, or 0 when nobody can say.
static func wants_again(c: Dictionary, what: String, item: String, now: float) -> int:
	var l: Dictionary = c.life
	match what:
		"feed", "drink":
			if what == "feed" and Data.MEALS[item].kind == "treat":
				return int(86400 - fmod(now, 86400))
			var drink: bool = what == "drink" or Data.MEALS[item].kind == "drink"
			var over := level_now(c, "water" if drink else "food", now) - 85
			return int(over / (9.0 if drink else 7.0 * float(l.get("eats", 1))) * 3600) + 60
		"comb":
			return int(float(l.get("combed", 0)) + 14400 - now)
		"vax":
			return int(float(l.vaxAt) - now) if int(l.shots) < 3 else 0
		"nip":
			return int(float(l.get("nip", 0)) + 7200 - now)
		"romp":
			return int((25 - level_now(c, "energy", now)) / 18.0 * 3600) + 60
	return 0


# Everyone asking for something, most urgent first.
static func waiting(s: Dictionary) -> Array:
	return s.get("residents", []).filter(func(c): return !c.get("partner", false) and !c.get("asks", []).is_empty())


const ONE = {"animals": "animal", "parcels": "parcel", "visitors": "visitor", "crops": "crop", "beds": "bed", "goods": "item", "times": "time", "crates": "crate", "things": "thing", "wishes": "wish", "bowls": "bowl"}
const EN = {"pakker": "pakke", "varer": "vare", "ønsker": "ønske", "fergekasser": "fergekasse", "fellesskåler": "fellesskål"}


# A task of the day in words, also when there is only one of something.
static func task(i: int, n: int) -> String:
	var text: String = Lang.fit(Lang.of(Data.TODAY[i]) % n)
	if n == 1:
		var forms: Dictionary = {"en": ONE, "nb": EN}.get(Lang.code, {})
		for k: String in forms:
			text = text.replace(k, forms[k])
	return text


static func event(id: String) -> Dictionary:
	for e: Dictionary in Data.EVENTS:
		if e.id == id:
			return e
	return {}


# How full a common bowl is, 0..1.
static func bowl_share(b: Dictionary) -> float:
	return float(b.n) / float(Data.BOWLS[b.k].cap)


static func bowl_price(s: Dictionary, kind: String) -> int:
	var n: int = s.bowls.values().filter(func(b): return b.k == kind).size()
	return int(Data.BOWLS[kind].price) * n * n


static func bowls_left(s: Dictionary, kind: String) -> bool:
	var n: int = s.bowls.values().filter(func(b): return b.k == kind).size()
	return n < mini(int(Data.BOWLS[kind].most), 1 + int(s.get("house", 1)))


# How ready an animal is to be adopted: well fed, clean and with nothing urgent waiting.
static func groomed(c: Dictionary) -> bool:
	return int(c.get("well", 0)) >= 70 and c.get("asks", []).all(func(k): return k in ["zoom", "extra"])
