extends SceneTree
# Little ones look little, grow a bit for every month, and the old turn grey. For every breed there is.
const Animal = preload("res://views/animal.gd")
const Appearance = preload("res://domain/appearance.gd")
const Breeds = preload("res://domain/breeds.gd")
const Kin = preload("res://domain/kin_sheet.gd")
var bad := 0


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		bad += 1
		if bad < 12:
			push_error("ages " + what)


func one(of: Dictionary, cat: bool, months: int) -> Node3D:
	var pet: Node3D = Animal.new()
	root.add_child(pet)
	pet.setup(of, cat, months < 12, false, Appearance.share(months))
	return pet


func start() -> void:
	var n := 0
	var longest := 0
	for all: Array in [Breeds.DOGS, Breeds.CATS, Breeds.MIXES]:
		for of: Dictionary in all:
			var cat: bool = all == Breeds.CATS or of.get("cat", false)
			n += 1
			for kind: String in ["pup_", "pet_", "old_"]:
				var picture: AtlasTexture = Kin.picture(kind + of.id + ".1")
				check(picture.atlas != null and Rect2(Vector2.ZERO, picture.atlas.get_size()).encloses(picture.region), "no picture " + kind + of.id)
			var last := 0.0
			var share := 9.0
			for months: int in [0, 2, 4, 7, 10, 12, 18]:
				var from := Time.get_ticks_usec()
				var pet := one(of, cat, months)
				longest = maxi(longest, Time.get_ticks_usec() - from)
				var f: Array = pet.breed.fit
				var tall: float = f[4] * pet.size
				check(tall > last, "%s does not grow at %d months: %.3f after %.3f" % [of.id, months, tall, last])
				last = tall
				# The head is large on a little one, and the body catches up.
				var head: float = f[5] / f[4]
				check(head <= share + .001, "%s has a head that grows faster than the body at %d months" % [of.id, months])
				share = head
				check((pet.breed.id == of.id), "%s keeps its breed" % of.id)
				pet.free()
	# Age by number: nothing grey on the young, more and more on the old.
	for cat in [false, true]:
		var before := 0.0
		for months: int in [6, 24, 60, 84, 108, 144, 180, 220]:
			Appearance.learn(5, months)
			var grey: float = Appearance.old(5, cat)
			check(grey >= before and (grey == 0.0 or months >= 60), "grey at %d months: %.2f after %.2f" % [months, grey, before])
			before = grey
		check(before == 1.0, "the oldest are grey")
	if bad == 0:
		print("PASS ages • %d breeds grow up and grow old, slowest %d ms" % [n, longest / 1000])
	quit(1 if bad else 0)
