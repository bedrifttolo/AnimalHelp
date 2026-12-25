extends RefCounted
# Which animal each story gets. Visual candidates only. See content/breeds.json for review status.
const Lang = preload("res://domain/lang.gd")
const Breeds = preload("res://domain/breeds.gd")
const COLLARS = ["187779", "c44832", "f5bf55", "7a5aa6", "457966", "286b80"]
# The forty stories first, chosen to suit what they tell. Later rounds start with the ones not met yet.
const DOGS = [
	"mixed", "husky", "beagle", "labrador", "dachshund", "golden", "collie", "corgi", "dalmatian", "elkhound",
	"samoyed", "newfoundland", "frenchie", "greyhound", "cavalier", "westie", "shepherd", "setter", "boxer", "schnauzer",
	"poodle", "buhund", "rottweiler", "bernese", "stbernard", "pug", "chihuahua", "yorkie", "maltese", "pomeranian",
	"shiba", "akita", "lundehund", "doberman", "spaniel", "aussie",
	"papillon", "toller", "whippet", "keeshond"
]
const CATS = [
	"housecat", "tuxedo", "siamese", "calico", "persian", "orange", "bengal", "black", "tortie", "ragdoll",
	"british", "russian", "scottish", "mainecoon", "burmese", "forestcat", "abyssinian", "birman", "somali", "turkish",
	"sphynx", "munchkin", "manx", "devon", "snowshoe", "chartreux", "siberian", "oriental"
]
# Round 15 brought these. They mix with the others after the forty stories, for everybody who arrives from then on.
const MORE_DOGS = [
	"havanese", "staffie", "vizsla", "afghan", "jackrussell", "basenji", "shihtzu", "cairn", "boston", "leonberger",
	"bobtail", "sharpei", "pekingese", "bullterrier", "malinois", "weimaraner", "malamute", "lagotto", "pointer", "lapphund",
	"ridgeback", "springer", "basset", "scottie", "icelandic", "tatra", "bulldog", "sheltie", "greatdane", "airedale",
	"roughcollie", "wolfhound", "chowchow", "bloodhound", "dunker", "bichon"
]
const MORE_CATS = [
	"pixiebob", "laperm", "selkirk", "bombay", "american", "singapura", "savannah", "cornish", "mau", "van",
	"curl", "lykoi", "exotic", "bobtail_cat", "korat", "cymric"
]
const DOG_SLOTS = [0, 3, 4, 6, 8]
const CAT_SLOTS = [1, 2, 5, 7, 9]
# Ordinary cats have kittens in all colours; the others look like their parent.
const LITTER = {"housecat": "orange", "tuxedo": "orange", "calico": "housecat", "tortie": "black", "orange": "tortie", "black": "tuxedo"}
static var known: Dictionary = {}
static var lines: Dictionary = {}
# How big a young one is beside a grown animal, by months.
const GROWTH = [[0, .36], [2, .50], [4, .62], [7, .78], [10, .90], [12, .95], [18, 1.0]]
# From the first grey hairs to a venerable age, in months.
const GREY = {"dog": [66, 156], "cat": [96, 204]}
# Everyone the player can see now: number -> {"m": months, "kid": months of the little one, "b", "mix", "coat"}.
static var folk: Dictionary = {}


static func learn(index: int, months: int, born: Dictionary = {}, kid := 3) -> void:
	folk[index] = born.merged({"m": months, "kid": kid})


static func share(months: float) -> float:
	for i in range(1, GROWTH.size()):
		if months <= GROWTH[i][0]:
			return remap(months, GROWTH[i - 1][0], GROWTH[i][0], GROWTH[i - 1][1], GROWTH[i][1])
	return 1.0


static func by_id(id: String) -> Dictionary:
	if known.is_empty():
		for b: Dictionary in Breeds.DOGS + Breeds.CATS + Breeds.MIXES:
			known[b.id] = b
	return known[id]


# Which list of breeds was in use when this one came.
static func era(id: int, around: Dictionary) -> int:
	if id < int(around.get("breedFrom", 0)) or id in around.get("classicPets", []).map(func(n): return int(n)):
		return 0
	return 1 if id < int(around.get("wideFrom", 0)) or id in around.get("earlierPets", []).map(func(n): return int(n)) else 2


# Who comes, in order. An animal keeps the list that was in use when it came: era 0 is the first one, 1 has eight more
# breeds and 2 has all of them. The forty stories always start the same way.
static func line(feline: bool, era: int) -> Array:
	var key := "%s%d" % [feline, era]
	if !lines.has(key):
		var all: Array = CATS if feline else DOGS
		var old := all.slice(0, -4)
		var order := old
		if era > 0:
			order = all.slice(0, 20) + all.slice(-4) + all.slice(20, -4)
		if era > 1:
			var rest := order.slice(20)
			order = order.slice(0, 20)
			var more: Array = MORE_CATS if feline else MORE_DOGS
			for i in more.size():
				order.append(more[i])
				if i % 2 and !rest.is_empty():
					order.append(rest.pop_front())
			order += rest
		lines[key] = order
	return lines[key]


static func breed(index: int, feline: bool, twin := false, era := 2) -> Dictionary:
	if !twin and folk.get(index, {}).has("b"):
		return by_id(folk[index].b)
	var list := line(feline, era)
	var slots := CAT_SLOTS if feline else DOG_SLOTS
	var id: String = list[(int(index / 10.0) * 5 + maxi(0, slots.find(index % 10))) % list.size()]
	return by_id(LITTER.get(id, id) if twin else id)


static func label(index: int, feline: bool, era := 2) -> String:
	var mix: Array = folk.get(index, {}).get("mix", [])
	if mix.size() == 2:
		return "%s × %s" % [Lang.of(by_id(mix[0])), Lang.of(by_id(mix[1]))]
	return Lang.of(breed(index, feline, false, era))


# How far someone has grown, .34 to 1.
static func grown(index: int, twin := false) -> float:
	if folk.has(index):
		return share(folk[index].kid if twin and index % 10 == 7 else folk[index].m)
	return .74 if young(index, twin) else 1.0


# How grey, 0 to 1.
static func old(index: int, cat: bool) -> float:
	var g: Array = GREY.cat if cat else GREY.dog
	return snappedf(clampf(inverse_lerp(g[0], g[1], float(folk.get(index, {}).get("m", 24))), 0, 1), .05)


# Kittens come in pairs, a mother brings one, and some dogs are puppies.
static func young(index: int, twin := false) -> bool:
	if folk.has(index) and !(twin and index % 10 == 7):
		return folk[index].m < 12
	return index % 10 in [0, 2] or twin and index % 10 == 7


static func pair(index: int) -> bool:
	return index % 10 in [2, 7]


# -1 is the first collar, in the red of the harbor.
static func collar(choice: int) -> Color:
	return Color("d8483c") if choice < 0 else Color(COLLARS[choice])


# What that colour is called.
static func colour_name(index: int, feline: bool, era := 2) -> String:
	var coats: Array = breed(index, feline, false, era).coats
	return Lang.of(Breeds.COLOURS[coats[posmod(shade(index, feline, false, era), coats.size())][0]])


# Which of its breed's real colours this one has. Always the same for the same animal, and never told by anybody else.
static func shade(index: int, feline: bool, twin := false, era := 2) -> int:
	var born: Dictionary = folk.get(index, {})
	if born.has("coat") and !twin:
		return int(born.coat) + 5 * int(born.get("tint", 0))
	if era == 0:
		return 0
	if era == 1:
		return posmod(int(index / (56.0 if feline else 80.0)) + (1 if twin else 0), 5)
	# The stories were written for the first colour. After them it is up to chance.
	if index < 40 and !twin:
		return 0
	return ((index + 1 + (50021 if twin else 0)) * 2654435761 >> 13) & 1023


static func apply(pet: Node3D, index: int, feline: bool, twin := false, era := 2) -> void:
	var grown_ := grown(index, twin)
	var kid := twin and index % 10 in [2, 7]
	var grey := 0.0 if kid else old(index, feline)
	var tint := shade(index, feline, twin, era)
	var key := [index, feline, twin, era, grown_, grey, folk.get(index, {}).get("b", ""), tint]
	if pet.get_meta("coat", []) != key:
		pet.set_meta("coat", key)
		pet.setup(breed(index, feline, twin, era), feline, young(index, twin), true, grown_, grey)
		pet.colour(tint)
