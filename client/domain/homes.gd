extends RefCounted
# The families in words: who they are, how they live and what counts for this animal. The numbers come from the server.
const Data = preload("res://domain/homes_data.gd")
const Lang = preload("res://domain/lang.gd")
# Everyone with a grown-up figure. p05 is a child.
const GROWN = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87]


static func first(p: Dictionary) -> String:
	var n := int(p.n)
	return Data.HE[(n - 1000) % Data.HE.size()] if n >= 1000 else Data.SHE[n % Data.SHE.size()]


static func whole(p: Dictionary) -> String:
	return first(p) + " " + Data.FAMILY[int(p.f) % Data.FAMILY.size()]


static func figure(p: Dictionary) -> String:
	# Keep server face numbers compatible with older clients. A second cast is
	# paired by original face, so names stay consistent across visits and cards.
	var model := int(p.m)
	if model < 44 and model != 5 and (int(p.get("n", 0)) + int(p.get("f", 0))) % 2 == 1:
		model = 44 + model - int(model > 5)
	return "p%02d" % model


# Work, home, household and an ordinary day, each with its small picture.
static func about(p: Dictionary) -> Array:
	return [["u_bag", Lang.of(Data.WORK[int(p.w)])], ["u_home", Lang.of(Data.HOME[int(p.h)])], ["u_family", Lang.of(Data.WITH[int(p.c)])], ["u_paw", Lang.of(Data.DAY[int(p.d)])]]


static func habit(p: Dictionary) -> String:
	return Lang.of(Data.HABIT[int(p.q) % Data.HABIT.size()])


static func why(k: String) -> String:
	return Lang.of(Data.WHY[k])


# Green fits, yellow is worth a thought, red is a poor match.
static func tint(fit: int) -> Color:
	return Color("5aa83a") if fit >= 75 else Color("e0a024") if fit >= 58 else Color("d1553f")


# When one of them pays clearly more, whether that is the right home or not. Daria never tells which.
static func dilemma(offers: Array) -> bool:
	if offers.size() < 2:
		return false
	var coins := offers.map(func(o): return float(o.get("coins", 0)))
	return coins.max() >= coins.min() * 1.35 and coins.min() > 0


# Two people for a scene that has no family of its own yet. The same scene always shows the same two.
static func stranger(n: int) -> String:
	return "p%02d" % GROWN[(n * 17 + 5) % GROWN.size()]


# The island as a home: somebody around all day, a garden and other animals, but never quite quiet.
const ISLAND = {"home": 95, "yard": true, "calm": 22, "kids": false, "pets": true, "pace": 60, "skill": 90, "likes": "any"}


# How well an animal and a home go together. The same sum as suit() on the server, so the player is measured like the rest.
static func suit(c: Dictionary, p: Dictionary, cat: bool) -> Dictionary:
	var t: Array = c.get("traits", [50, 50, 50, 50, 50])
	var stage := int(c.get("age", {}).get("stage", 1))
	var pace := clampf(float(t[1]) + (14 if stage == 0 else -34 if stage == 3 else 0), 5, 95)
	var apart := absf(pace - float(p.pace))
	var say: Array = [["pace", 11 if apart <= 20 else -17 if apart >= 45 else -8 if apart >= 32 else 0]]
	if float(t[4]) >= 50 or stage == 0:
		say.append(["home", 9 if p.home >= 70 else -15 if p.home <= 30 else 0])
	if p.kids:
		say.append(["kids", 7 if float(t[0]) >= 50 else -14 if float(t[0]) < 32 else 0])
	if p.pets:
		say.append(["pets", 6 if float(t[0]) >= 55 else -12 if float(t[0]) < 36 else 0])
	if float(t[3]) >= 55:
		say.append(["yard", 8 if p.yard else -9])
	if stage == 3 or pace < 35:
		say.append(["calm", 8 if p.calm >= 65 else -11 if p.calm <= 25 else 0])
	if stage == 0 and p.skill < 20:
		say.append(["skill", -10])
	elif p.skill >= 85:
		say.append(["skill", 7])
	if p.likes != "any":
		say.append(["kind", 5 if p.likes == ("cat" if cat else "dog") else -13])
	var sum := 66
	var good: Array = []
	var bad: Array = []
	for size in range(20, 0, -1):
		for it: Array in say:
			if absi(it[1]) == size:
				sum += it[1]
				(good if it[1] > 0 else bad).append(it[0] + ("+" if it[1] > 0 else "-"))
	return {"fit": clampi(sum, 20, 98), "why": good.slice(0, 2) + bad.slice(0, 2)}
