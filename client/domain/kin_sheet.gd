extends RefCounted
# Where the portrait of each animal lies: every breed in each of its real colours, as grown (pet_), little (pup_) and
# grey (old_). "pet_labrador.2" is the third colour. tests/kin.gd draws them, tools/pet-icons.sh runs it.
const Breeds = preload("res://domain/breeds.gd")
const CELL = 132
const WIDE = 8
const AGES = ["pet_", "pup_", "old_"]
static var first: Dictionary = {}
static var many: Dictionary = {}
static var total := 0


static func fill() -> void:
	if total:
		return
	var n := 0
	for age: String in AGES:
		for b: Dictionary in Breeds.DOGS + Breeds.CATS + Breeds.MIXES:
			first[age + b.id] = n
			many[age + b.id] = b.coats.size()
			n += b.coats.size()
	total = n


static func knows(name: String) -> bool:
	fill()
	return first.has(name.split(".")[0])


static func place(name: String) -> int:
	fill()
	var bits := name.split(".")
	return first[bits[0]] + (posmod(int(bits[1]), many[bits[0]]) if bits.size() > 1 else 0)


static func picture(name: String) -> AtlasTexture:
	var n := place(name)
	var t := AtlasTexture.new()
	t.atlas = load("res://art/kin/kin_%02d.webp" % (n / 64))
	n %= 64
	t.region = Rect2(n % WIDE * CELL, n / WIDE * CELL, CELL, CELL)
	return t
