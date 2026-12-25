extends SceneTree
# Full cast and coat regression. No network or account required.
const Person = preload("res://views/person.gd")
const Hero = preload("res://views/hero.gd")
const Animal = preload("res://views/animal.gd")
const Homes = preload("res://domain/homes.gd")
var failed := false


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, label: String) -> void:
	if !ok:
		failed = true
		push_error(label)


func exercise(who: Node3D) -> void:
	check(who.head_mesh != null and who.head_mesh.mesh.get_blend_shape_count() > 10, who.who + " face shapes")
	for bone: String in Person.PARTS:
		check(who.ids.has(bone), who.who + " missing " + bone)
	var moods := {}
	for pose in ["stand", "kneel", "reach", "listen", "welcome", "carry", "hips", "point", "think", "work", "sit"]:
		who.pose = pose
		who.move(1.0)
		moods[who.expression] = true
	check(moods.size() >= 7, who.who + " expressions")
	who.cheer = 2
	who.move(1.0)
	check(who.expression.y > .6, who.who + " cheer")
	who.reduced = true
	var t: float = who.clock
	who.move(.03)
	check(t == who.clock, who.who + " reduced motion")


func start() -> void:
	var children := 0
	var seniors := 0
	var models := {}
	for i in Homes.GROWN.size():
		var id := Homes.stranger(i)
		models[id] = true
		check(!Person.People.ALL[id].child, id + " cannot adopt")
	check(models.size() == Homes.GROWN.size(), "visitor rotation")
	for id: String in Person.People.ALL:
		var who := Person.new()
		root.add_child(who)
		who.setup(id)
		exercise(who)
		children += int(Person.People.ALL[id].child)
		seniors += int(who.senior)
		check(ResourceLoader.exists("res://art/icons/who_%s.png" % id), id + " portrait")
		who.celebrate("christmas")
		who.celebrate("")
		who.free()
		Person.tucked.clear()
		await process_frame
	check(Person.People.ALL.size() >= 100 and children >= 10 and seniors >= 5, "cast")
	var count := 0.0
	var hero := Hero.new()
	root.add_child(hero)
	hero.dress({})
	exercise(hero)
	for id: String in Hero.Robe.ALL:
		var slot: String = Hero.Robe.ALL[id].slot
		hero.dress({slot: id})
		check(hero.worn[slot] == id, id + " not worn")
		# Paint, stubble and dye are colours, not pieces.
		check(slot in ["paint", "dye"] or id == "r_stubble" or hero.parts.has(slot) and hero.parts[slot].visible and hero.parts[slot].mesh.get_surface_count() > 0, id + " missing wardrobe piece")
		if fmod(count, 40) == 0:
			await process_frame
		count += 1
	for id: String in Hero.Robe.OUTFITS:
		var o: Dictionary = Hero.Robe.OUTFITS[id]
		hero.dress(o.look.merged({"man": o.man}))
		for slot: String in ["top", "low", "over", "shoe"]:
			var piece: String = o.look.get(slot, "")
			check(piece == "" or Hero.Robe.ALL.has(piece), id + " outfit " + slot)
	hero.free()
	var total := 0
	for b: Dictionary in Animal.Breeds.DOGS + Animal.Breeds.CATS + Animal.Breeds.MIXES:
		total += 1
		var cat: bool = b.get("cat", b in Animal.Breeds.CATS)
		for young in [false, true]:
			var pet := Animal.new()
			root.add_child(pet)
			pet.setup(b, cat, young, false, .5 if young else 1.0, 0 if young else .85)
			pet.look_after({"hair": 95, "nails": 95, "coat": 10}, true)
			check(pet.claws.size() == 4 and pet.state.dirt > .9, b.id + " grooming")
			check((pet.whiskers != null) == cat, b.id + " whiskers")
			var length: float = pet.fur.get_shader_parameter("size")
			pet.nail_length("fpL", 0)
			check(!pet.claws.fpL.visible and pet.claws.hpR.visible, b.id + " one paw")
			pet.look_after({"hair": 0, "nails": 0, "coat": 100}, true)
			for c in b.coats.size():
				pet.colour(c)
				check(pet.variant == c and pet.fur.get_shader_parameter("base") is Vector3, b.id + " colour")
			check(pet.tongue != null and pet.fur.get_shader_parameter("eyes").w > .02, b.id + " tongue and eyes")
			check(!pet.claws.hpR.visible and pet.state.dirt == 0, b.id + " clean")
			check(b.bare or length > pet.fur.get_shader_parameter("size"), b.id + " haircut")
			for pose in Animal.POSES:
				pet.pose = pose
				pet.settle_now()
				check(pet.bones.get_bone_global_pose(pet.ids.head).is_finite(), b.id + " " + pose)
			pet.free()
		await process_frame
	if !failed:
		print("PASS figures • ", Person.People.ALL.size(), " people, ", children, " children, ", seniors, " seniors, ", Hero.Robe.ALL.size(), " items, ", total, " breeds")
	quit(int(failed))
