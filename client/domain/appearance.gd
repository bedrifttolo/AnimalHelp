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
const DOG_SLOTS = [0, 3, 4, 6, 8]
const CAT_SLOTS = [1, 2, 5, 7, 9]
# Ordinary cats have kittens in all colours; the others look like their parent.
const LITTER = {"housecat": "orange", "tuxedo": "orange", "calico": "housecat", "tortie": "black", "orange": "tortie", "black": "tuxedo"}
static var known: Dictionary = {}
# How big a young one is beside a grown animal, by months.
const GROWTH = [[0, .34], [2, .46], [4, .58], [7, .74], [10, .9], [12, 1.0]]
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


static func breed(index: int, feline: bool, twin := false, classic := false) -> Dictionary:
	if !twin and folk.get(index, {}).has("b"):
		return by_id(folk[index].b)
	var list: Array = CATS if feline else DOGS
	var slots := CAT_SLOTS if feline else DOG_SLOTS
	# Preserve the first forty stories. Introduce the new arrivals just after them.
	var count := list.size() - (4 if classic else 0)
	var slot := (int(index / 10.0) * 5 + maxi(0, slots.find(index % 10))) % count
	if !classic and slot >= 20:
		slot = count - 4 + slot - 20 if slot < 24 else slot - 4
	var id: String = list[slot]
	return by_id(LITTER.get(id, id) if twin else id)


static func label(index: int, feline: bool, classic := false) -> String:
	var mix: Array = folk.get(index, {}).get("mix", [])
	if mix.size() == 2:
		return "%s × %s" % [Lang.of(by_id(mix[0])), Lang.of(by_id(mix[1]))]
	return Lang.of(breed(index, feline, false, classic))


# How far someone has grown, .34 to 1.
static func grown(index: int, twin := false) -> float:
	if folk.has(index):
		return share(folk[index].kid if twin and index % 10 == 7 else folk[index].m)
	return .74 if young(index, twin) else 1.0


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


static func apply(pet: Node3D, index: int, feline: bool, twin := false, classic := false) -> void:
	var grown_ := grown(index, twin)
	var key := [index, feline, twin, classic, grown_, folk.get(index, {}).get("b", "")]
	if pet.get_meta("coat", []) != key:
		pet.set_meta("coat", key)
		pet.setup(breed(index, feline, twin, classic), feline, young(index, twin), true, grown_)
		# Keep the original markings. Subsequent litters and siblings have stable individual colouring.
		var cycle := int(index / (56.0 if feline else 80.0))
		var variant := 0 if classic else posmod(cycle + (1 if twin else 0), 5)
		if folk.get(index, {}).has("coat"):
			variant = int(folk[index].coat)
		tone(pet, feline, variant)


static func tone(pet: Node3D, feline: bool, variant: int) -> void:
	var tones := [Vector3.ONE, Vector3(1.09,.88,.72), Vector3(.78,.92,1.08), Vector3(.77,.68,.62), Vector3(1.12,1.06,.94)]
	pet.fur.set_shader_parameter("coat_tone", tones[variant])
	if variant:
		var iris := ["90b767", "d39b46", "71a7bd", "a78d58"] if feline else ["915a32", "c58b42", "684635", "80512e"]
		pet.eye.set_shader_parameter("iris", Color(iris[variant - 1]))
