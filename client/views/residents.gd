extends Node3D
# Living residents across the whole shelter. Safety, rest, chosen activity, contact and exploration in that
# order. They use the beds, kennels, toys and water the player has placed. Paths run on the same 1 m cells as the server's layout rules.
const Animal = preload("res://views/animal.gd")
const Appearance = preload("res://domain/appearance.gd")
const Ground = preload("res://domain/ground.gd")
const Island = preload("res://domain/island.gd")
const Stories = preload("res://domain/stories.gd")
const Life = preload("res://domain/life_data.gd")
const Kit = preload("res://views/village_kit.gd")
const Buildings = preload("res://domain/buildings.gd")
# Room for everyone a full shelter can hold, with twins.
const LIMIT = 48
# A little larger than life beside the houses, so every breed can be told apart on a phone.
const BIG = 1.45
const REST_DOG = ["lie", "sleep", "curl"]
const REST_CAT = ["curl", "sleep", "lie"]
var wide := 14.0
var tint := -1
var pets: Array[Dictionary] = []
var grid := AStarGrid2D.new()
var held: Dictionary = {}
var spots: Array[Dictionary] = []
var reduced := false
var signature := ""
var rng := RandomNumberGenerator.new()
# Things that lie around: toys the shelter owns and the shared bowls with something in them.
var toys: Array = []
var bowls: Dictionary = {}
var game_on := 0
# Server time, so everyone knows when a nap is over. Litters lie beside their mother.
var stamp := 0.0
var litters: Array[Dictionary] = []
var nests := ""


func sync(list: Array, plan: Dictionary, level: int, still: bool, color := -1, cleared: Variant = null, around := {}) -> void:
	reduced = still
	toys = around.get("toys", {}).keys().filter(func(k): return Life.TOYS[k].how in ["chase", "chew", "tug", "hunt", "bat"])
	bowls = around.get("bowls", {})
	stamp = float(around.get("now", 0))
	if color != tint:
		tint = color
		for pet in pets:
			pet.node.wear_collar(Appearance.collar(tint))
	var next := JSON.stringify([around.get("breedFrom", 0), around.get("classicPets", []), list.map(func(c): return [c.caseNo, c.get("partner", false)]), plan, around.get("built", {}).keys(), level, cleared.size() if cleared is Dictionary else -1])
	for pet in pets:
		pet.node.reduced = still
	if next == signature:
		for pet in pets:
			for c: Dictionary in list:
				if int(c.caseNo) == pet.id:
					pet.data = c
					var was: float = pet.node.size
					Appearance.apply(pet.node, pet.id, pet.cat, pet.twin == 1, pet.classic)
					if pet.node.size != was:
						pet.node.scale = Vector3.ONE * pet.node.size * BIG
						pet.node.wear_collar(Appearance.collar(tint))
					groom(pet)
		litter(around.get("nests", []))
		return
	signature = next
	for pet in pets:
		pet.node.queue_free()
		put_away(pet)
	pets.clear()
	game_on = 0
	held.clear()
	rng.seed = hash(next)
	map(plan, level, cleared, around.get("built", {}))
	for c: Dictionary in list:
		if c.get("partner", false):
			continue
		for twin in 2 if Appearance.pair(int(c.caseNo)) else 1:
			if pets.size() < LIMIT:
				add_pet(c, twin, c.caseNo < around.get("breedFrom", 0) or c.caseNo in around.get("classicPets", []))
	nests = ""
	litter(around.get("nests", []))


# Coat, hair and clothes as the server knows them.
func groom(pet: Dictionary) -> void:
	var life: Dictionary = pet.data.get("life", {})
	if !life.is_empty():
		pet.node.look_after(life, false)
		pet.node.dress(life.get("wear", {}))


# The whistle: everyone with time comes to the open ground by the pier.
func call_home() -> void:
	for pet in pets:
		if asleep(pet) or nursing(pet):
			continue
		pet.node.greet = 1.6
		if trust(pet) < 40:
			continue
		pet.goal = {}
		travel(pet, free_cell(pet, Vector2i(0, 4), 5))
		pet.rush = true


func map(plan: Dictionary, level: int, cleared: Variant = null, built := {}) -> void:
	grid = AStarGrid2D.new()
	grid.region = Rect2i(-57, -63, 94, 73)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var solid: Dictionary = Ground.survey(plan, level, false, cleared).solid
	var open := Ground.reach(solid)
	for x in range(grid.region.position.x, grid.region.end.x):
		for z in range(-63, 10):
			var cell := Vector2i(x, z)
			# The far end of the pier stays free for arrivals.
			if !open.has(cell) or level < int(Island.zone(x + .5, z + .5)[0]):
				grid.set_point_solid(cell)
	spots.clear()
	for key: String in Ground.keys(plan):
		var it := Ground.info(plan, key)
		var bowl: bool = key.begins_with("w_dish") or key.begins_with("w_tank")
		if built.has(key) or key.begins_with("h"):
			# Houses are for the animals too: a nap by the door of the kennels, a romp outside the play room.
			var front := Ground.door(it)
			var side := Vector2i(1, 0) if it.r % 2 == 0 else Vector2i(0, 1)
			var steps: Array[Vector2i] = [front, front - side, front + side]
			steps = steps.filter(func(c): return grid.is_in_boundsv(c) and !grid.is_point_solid(c))
			if !steps.is_empty():
				var what := purpose(key)
				spots.append({"who": what[0], "how": what[1], "doors": steps, "at": Ground.middle(it), "on": false, "kind": "house", "bowl": ""})
			continue
		if !bowl and (it.kind == "" or Ground.Data.CATALOG[it.kind].use == ""):
			continue
		var use: PackedStringArray = ["any", "eat" if key.begins_with("w_dish") else "drink"] if bowl else Ground.Data.CATALOG[it.kind].use.split(":")
		var b := Ground.box(it)
		var doors: Array[Vector2i] = []
		if it.walk:
			doors.append(Vector2i(it.x, it.z))
		else:
			for x in range(b.position.x, b.end.x):
				doors.append(Vector2i(x, b.end.y))
			for z in range(b.position.y, b.end.y):
				doors.append(Vector2i(b.end.x, z))
				doors.append(Vector2i(b.position.x - 1, z))
		doors = doors.filter(func(c): return grid.is_in_boundsv(c) and !grid.is_point_solid(c))
		if !doors.is_empty():
			spots.append({"who": use[0], "how": use[1], "doors": doors, "at": Ground.middle(it), "on": it.walk, "kind": it.kind, "bowl": key if bowl else ""})


# Who likes to be at a building, and what they do there.
static func purpose(key: String) -> Array:
	if key.begins_with("h"):
		return ["any", "rest"]
	for e: Dictionary in Buildings.ALL[int(key) - 1].effects:
		var who: String = e.get("who", "any") if e.get("who", "any") in ["dog", "cat"] else "any"
		if e.type == "place" or e.type == "care" and int(e.need) == 4:
			return [who, "rest"]
		if e.type == "activity" or e.type == "care" and int(e.need) == 5:
			return [who, "play"]
		if e.type == "care":
			return [who, "sit"]
	return ["any", "sit"]


# A free place at something this animal likes, close enough to walk to.
func favourite(pet: Dictionary, reach: float, own := false) -> Dictionary:
	var here := Vector2(pet.cell)
	var near := spots.filter(
		func(o): return (o.bowl == "" or int(bowls.get(o.bowl, {}).get("n", 0)) > 0) and (o.who == ("cat" if pet.cat else "dog") or o.who == "any" and !own) and here.distance_to(Vector2(o.doors[0])) < reach
	)
	# Toys, beds and bowls come first. A house is somewhere to be now and then.
	var own_things := near.filter(func(o): return o.kind != "house")
	if !own_things.is_empty() and rng.randf() < .75:
		near = own_things
	for attempt in 6:
		if near.is_empty():
			break
		var it: Dictionary = near[rng.randi_range(0, near.size() - 1)]
		var cell: Vector2i = it.doors[rng.randi_range(0, it.doors.size() - 1)]
		if !held.has(cell):
			return {"spot": it, "cell": cell}
	return {}


func zoomed(zoom: float) -> void:
	wide = zoom


func add_pet(c: Dictionary, twin: int, classic := false) -> void:
	var idx := int(c.caseNo)
	var cat: bool = Stories.CASES[idx % 40][2]
	var node := Animal.new()
	add_child(node)
	node.pose = "stand"
	Appearance.apply(node, idx, cat, twin == 1, classic)
	node.scale = Vector3.ONE * node.size * BIG
	node.wear_collar(Appearance.collar(tint))
	node.reduced = reduced
	var pet := {
		"id": idx,
		"node": node,
		"cat": cat,
		"twin": twin,
		"classic": classic,
		"abed": false,
		"data": c,
		"path": PackedVector2Array(),
		"cell": Vector2i.ZERO,
		"wait": rng.randf_range(.5, 6),
		"stuck": 0.0,
		"goal": {},
		"laps": 0,
		"toy": {},
		"rush": false
	}
	pets.append(pet)
	groom(pet)
	# Dogs and cats start by their own things, spread over the areas that are open.
	pet.cell = Vector2i(rng.randi_range(-6, 6), 2) if pets.size() % 3 else Vector2i(-7 if cat else 4, 3)
	var home := bed(pet, 60) if asleep(pet) else {}
	pet.abed = !home.is_empty()
	if home.is_empty():
		home = favourite(pet, 14 if pets.size() < 6 else 90, true)
	var cell: Vector2i = home.cell if !home.is_empty() else free_cell(pet, Vector2i(-3 if cat else 4, 2), 3)
	reserve(pet, cell)
	node.position = world(cell)
	node.rotation.y = rng.randf_range(-1.1, 1.3)
	if pet.abed:
		pet.goal = home.spot
		enjoy(pet)
	else:
		settle(pet)


func world(cell: Vector2) -> Vector3:
	return Vector3(cell.x + .5, .035, cell.y + .5)


func trait_of(pet: Dictionary, i: int) -> float:
	return float(pet.data.get("traits", [50, 50, 50, 50, 50])[i])


func trust(pet: Dictionary) -> float:
	return float(pet.data.get("needs", [80, 80, 80, 80, 80, 80])[3])


func reserve(pet: Dictionary, cell: Vector2i) -> void:
	if held.get(pet.cell) == pet.node:
		held.erase(pet.cell)
	pet.cell = cell
	held[cell] = pet.node


func free_cell(pet: Dictionary, around: Vector2i, reach: int) -> Vector2i:
	for attempt in 40:
		var cell := (
			around + Vector2i(rng.randi_range(-reach, reach), rng.randi_range(-reach, reach))
		)
		if grid.is_in_boundsv(cell) and !grid.is_point_solid(cell) and !held.has(cell):
			return cell
	# Crowded yards can exhaust random retries. Search the reserved road next.
	for x in range(-12, 13):
		for z in [1, 2]:
			var cell := Vector2i(x, z)
			if !grid.is_point_solid(cell) and !held.has(cell):
				return cell
	return pet.cell


# Stand still for a varied while. Sleepy, active, curious and social pets choose differently.
func settle(pet: Dictionary) -> void:
	pet.rush = false
	if asleep(pet):
		pet.node.pose = ["sleep", "curl"][int(pet.id) % 2]
		pet.node.speed = 0.0
		pet.wait = rng.randf_range(5, 12)
		return
	if pet.abed:
		# Awake again: a good stretch first.
		pet.abed = false
		pet.node.position.y = .035
		pet.node.pose = "stretch"
		pet.node.speed = 0.0
		pet.wait = 2.4
		return
	if nursing(pet):
		pet.node.pose = ["lie", "lie", "sit", "curl"][rng.randi_range(0, 3)]
		pet.node.speed = 0.0
		pet.wait = rng.randf_range(6, 14)
		return
	var energy := trait_of(pet, 1)
	var rested: float = pet.data.get("needs", [80, 80, 80, 80, 80, 80])[4]
	var options := ["stand", "sit", "sit", "look", "sniff"]
	options.append_array(REST_CAT if pet.cat else REST_DOG)
	if rested < 65 or energy < 40:
		options.append_array(["sleep", "curl", "lie"])
	if energy > 60:
		options.append_array(["stretch", "bow", "shake", "sniff"])
	if pet.cat:
		options.append_array(["groom", "stretch", "knead"])
	else:
		options.append_array(["scratch", "shake"])
	if trust(pet) < 60:
		options = ["crouch", "look", "lie", "sit"]
	pet.node.pose = options[rng.randi_range(0, options.size() - 1)]
	pet.node.speed = 0.0
	if pet.node.pose in ["shake", "bow", "stretch", "scratch"]:
		pet.wait = rng.randf_range(1.6, 3.2)
		return
	pet.wait = rng.randf_range(3, 12) + (6.0 if pet.node.pose in ["sleep", "curl"] else 0.0)


# A visitor who pauses beside a relaxed animal sometimes gets a paw or a slow stretch.
func say_hello(pet: Dictionary, visitor: Vector3) -> void:
	if reduced or trust(pet) < 60 or !pet.path.is_empty() or !pet.toy.is_empty():
		return
	var node: Node3D = pet.node
	if node.pose not in ["sit", "stand", "look", "sniff"] or node.greet > 0 or node.position.y > .08:
		return
	var to := visitor - node.position
	if absf(angle_difference(node.rotation.y, atan2(to.x, to.z))) > 1.3:
		return
	node.pose = "stretch" if pet.cat else "paw"
	node.greet = 2.2
	pet.wait = 2.8


func depart(pet: Dictionary) -> void:
	if nursing(pet):
		settle(pet)
		return
	if asleep(pet):
		# Off to a bed, a basket or a warm spot, once for every nap.
		var place := {} if pet.abed else bed(pet, 26)
		pet.abed = true
		if place.is_empty():
			settle(pet)
		else:
			travel(pet, place.cell)
			pet.goal = place.spot
		return
	var life: Dictionary = pet.data.get("life", {})
	# Hungry or thirsty: straight to a shared bowl that has something in it.
	for want: Array in [["water", "drink"], ["food", "eat"]]:
		if float(life.get(want[0], 100)) < 62:
			for o in spots:
				if o.bowl != "" and o.how == want[1] and int(bowls.get(o.bowl, {}).get("n", 0)) > 0:
					for cell: Vector2i in o.doors:
						if !held.has(cell):
							travel(pet, cell)
							pet.goal = o
							return
	if trust(pet) >= 60 and float(life.get("energy", 50)) > 45:
		# Sometimes a toy, sometimes just a few wild rounds.
		if !toys.is_empty() and game_on < 3 and rng.randf() < .26:
			fetch(pet)
			return
		if float(life.get("energy", 50)) > 70 and rng.randf() < .16:
			pet.laps = rng.randi_range(3, 6)
			lap(pet)
			return
	var liked := favourite(pet, 9.0 if trust(pet) < 60 else 20.0)
	if !liked.is_empty() and rng.randf() < .62:
		travel(pet, liked.cell)
		pet.goal = liked.spot
		return
	# A cautious pet stays by its house, a social one drifts towards the open path.
	var around: Vector2i = pet.cell
	var reach := 5 if trait_of(pet, 3) > 50 else 3
	if trust(pet) < 60:
		reach = 2
	elif trait_of(pet, 0) > 60 and rng.randf() < .4:
		around = Vector2i(0, 2)
	travel(pet, free_cell(pet, around, reach))


# Zoomies: a few fast rounds to random places, ending with a play bow.
func lap(pet: Dictionary) -> void:
	pet.laps -= 1
	travel(pet, free_cell(pet, pet.cell, 6))
	pet.rush = true


# Throws a toy a little way off, runs after it and has fun with it there.
func fetch(pet: Dictionary) -> void:
	var fits: Array = toys.filter(func(k): return Life.TOYS[k].who in ["any", "cat" if pet.cat else "dog"])
	if fits.is_empty():
		return
	var kind: String = fits[rng.randi_range(0, fits.size() - 1)]
	var cell := free_cell(pet, pet.cell, 5)
	if cell == pet.cell:
		return
	var m := MeshInstance3D.new()
	add_child(m)
	m.mesh = Kit.mesh("y_" + kind)
	m.material_override = Kit.plain()
	m.scale = Vector3.ONE * .30
	var from: Vector3 = pet.node.position + Vector3(0, .5, 0)
	var to := world(cell)
	m.position = from
	var t := m.create_tween()
	t.tween_method(func(u): m.position = from.lerp(to, u) + Vector3(0, 1.1 * 4 * u * (1 - u), 0), 0.0, 1.0, .75)
	t.parallel().tween_property(m, "rotation:x", TAU * 1.5, .75)
	t.tween_method(func(u): m.position = to + Vector3(0, .30 * absf(sin(u * PI * 2)) * (1 - u), 0), 0.0, 1.0, .5)
	game_on += 1
	travel(pet, cell)
	pet.rush = true
	pet.toy = {"node": m, "how": Life.TOYS[kind].how, "left": 0.0}
	if pet.path.is_empty():
		put_away(pet)


func put_away(pet: Dictionary) -> void:
	if pet.toy.is_empty():
		return
	var m: MeshInstance3D = pet.toy.node
	pet.toy = {}
	game_on -= 1
	var t := create_tween()
	t.tween_property(m, "scale", Vector3.ZERO, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(m.queue_free)


# With the toy at last: shake it, bat it or hunt it for a while.
func romp(pet: Dictionary, dt: float) -> void:
	pet.toy.left -= dt
	var node: Node3D = pet.node
	var m: MeshInstance3D = pet.toy.node
	var t: float = pet.toy.left
	if pet.toy.how in ["chew", "tug", "chase"]:
		m.global_position = node.spot("mouth")
		m.rotation = Vector3(0, node.rotation.y + PI / 2, sin(t * 11) * .35)
		node.pose = "bow" if fmod(t, 2.6) > 1.0 else "stand"
		node.joy = .3
	else:
		m.position = node.position + Vector3(sin(node.rotation.y), 0, cos(node.rotation.y)) * (.55 + .12 * sin(t * 6)) + Vector3(0, .06, 0)
		node.pose = "crouch" if fmod(t, 2.0) < 1.1 else "bow"
	if t <= 0:
		put_away(pet)
		settle(pet)


# What an animal does when it gets there.
func enjoy(pet: Dictionary) -> void:
	var it: Dictionary = pet.goal
	pet.goal = {}
	settle(pet)
	if trust(pet) < 60 and !asleep(pet):
		return
	var poses: Array = {
		"rest": ["lie", "curl", "sit", "knead" if pet.cat else "lie"], "sleep": ["curl", "sleep"], "eat": ["eat"], "drink": ["drink"], "sit": ["sit", "look"],
		"play": ["bow", "stretch", "sniff", "sit", "beg"] if !pet.cat else ["stretch", "groom", "sniff", "sit", "crouch"]
	}[it.how]
	if !asleep(pet):
		pet.node.pose = poses[rng.randi_range(0, poses.size() - 1)]
	pet.node.speed = 0.0
	pet.wait = rng.randf_range(6, 16)
	if !it.on:
		var to: Vector3 = it.at - pet.node.position
		# At a house they turn their back to the door and watch the yard.
		pet.node.rotation.y = atan2(to.x, to.z) + (PI if it.kind == "house" and it.how != "play" else 0.0)
	elif it.how == "sleep":
		pet.node.position.y = .15


func travel(pet: Dictionary, cell: Vector2i) -> void:
	pet.goal = {}
	pet.node.position.y = .035
	var here := Vector2i(floori(pet.node.position.x), floori(pet.node.position.z))
	if cell == here or !grid.is_in_boundsv(here):
		settle(pet)
		return
	pet.path = grid.get_id_path(here, cell)
	if pet.path.size() < 2:
		settle(pet)
		return
	pet.path.remove_at(0)
	reserve(pet, cell)
	pet.stuck = 0.0
	pet.node.pose = "stand"


func greet(id: int) -> void:
	for pet in pets:
		if pet.id == id:
			# Sleepers only wag a little in their dreams.
			if asleep(pet):
				pet.node.joy = .4
				continue
			pet.node.greet = 2.6
			pet.node.joy = 1.2
			if pet.path.is_empty() and trust(pet) >= 60:
				pet.node.pose = "sit"
				pet.wait = 6.0


# The closest animal that has time comes over to see.
func call_to(at: Vector3) -> void:
	var best := 14.0
	var who: Dictionary = {}
	for pet in pets:
		var d: float = pet.node.position.distance_to(at)
		if d < best and pet.path.is_empty() and trust(pet) >= 60 and !asleep(pet) and !nursing(pet):
			best = d
			who = pet
	if who.is_empty():
		return
	for o in spots:
		if o.at.distance_to(at) < .3:
			for cell: Vector2i in o.doors:
				if !held.has(cell):
					travel(who, cell)
					who.goal = o
					return
	travel(who, free_cell(who, Vector2i(floori(at.x), floori(at.z)), 2))


func pick(camera: Camera3D, at: Vector2) -> int:
	var best := 64.0
	var found := -1
	for pet in pets:
		var d := camera.unproject_position(pet.node.position + Vector3(0, .4, 0)).distance_to(at)
		if d < best:
			best = d
			found = pet.id
	# The little ones lead to the nursery: -2 and down is nest 0 and up.
	for l in litters:
		for node: Node3D in l.pups:
			var d := camera.unproject_position(node.position + Vector3(0, .2, 0)).distance_to(at)
			if d < best * .7:
				best = d
				found = -2 - l.no
	return found


func asleep(pet: Dictionary) -> bool:
	return float(pet.data.get("nap", 0)) > stamp and stamp > 0


func nursing(pet: Dictionary) -> bool:
	return litters.any(func(l): return l.mom == pet.id)


func bed(pet: Dictionary, reach: float) -> Dictionary:
	var here := Vector2(pet.cell)
	var best := reach
	var found: Dictionary = {}
	for o in spots:
		if o.how not in ["sleep", "rest"] or o.who not in ["any", "cat" if pet.cat else "dog"]:
			continue
		for cell: Vector2i in o.doors:
			var d := here.distance_to(Vector2(cell)) + (0.0 if o.how == "sleep" else 5.0)
			if d < best and !held.has(cell):
				best = d
				found = {"spot": o, "cell": cell}
	return found


# Born here and not yet eight weeks old: a small heap beside the mother, who stays close.
func litter(list: Array) -> void:
	var ready := list.filter(func(x): return x.has("pups"))
	var next := JSON.stringify(ready.map(func(x): return [x.no, x.pups]))
	if next == nests:
		return
	nests = next
	for l in litters:
		for node: Node3D in l.pups + l.guests:
			node.queue_free()
	litters.clear()
	for x: Dictionary in ready:
		var at := Vector3.INF
		var l := {"no": int(x.no), "mom": int(x.mom.id) if x.mom.id is float or x.mom.id is int else -1, "pups": [], "guests": [], "at": Vector3.ZERO}
		for pet in pets:
			if pet.id == l.mom:
				if asleep(pet) or !pet.path.is_empty():
					pet.path = PackedVector2Array()
				reserve(pet, Vector2i(floori(pet.node.position.x), floori(pet.node.position.z)))
				at = pet.node.position
		if at == Vector3.INF:
			# A mother from outside has the calm corner by the main house.
			var stub := {"cell": Vector2i(-4, 3), "node": self}
			var cell := free_cell(stub, Vector2i(-5, 3), 3)
			held[cell] = self
			at = world(cell)
			var mom := baby(Appearance.by_id(x.mom.b), x.cat, 1.0, 0)
			mom.position = at
			mom.rotation.y = .3
			mom.pose = "lie"
			l.guests.append(mom)
		l.at = at
		var months := clampf((stamp - float(x.due)) / 172800.0 * 2, 0, 2)
		for i in x.pups.size():
			var p: Dictionary = x.pups[i]
			var node := baby(Appearance.by_id(p.b), x.cat, Appearance.share(months), int(p.coat))
			node.position = at + Vector3([.62, .30, .92][i], 0, [.42, .74, .80][i])
			node.position.y = .035
			node.rotation.y = [-.9, .5, -2.2][i]
			node.pose = ["curl", "sit", "sleep"][(i + int(x.no)) % 3]
			l.pups.append(node)
		litters.append(l)


func baby(of: Dictionary, cat: bool, grown: float, coat: int) -> Node3D:
	var node := Animal.new()
	add_child(node)
	node.setup(of, cat, grown < 1, true, grown)
	Appearance.tone(node, cat, coat)
	node.scale = Vector3.ONE * node.size * BIG
	node.reduced = reduced
	return node


func nest_at(no: int) -> Vector3:
	for l in litters:
		if l.no == no:
			return l.pups[0].position if !l.pups.is_empty() else l.at
	return Vector3.INF


func find(id: int) -> Vector3:
	for pet in pets:
		if pet.id == id:
			return pet.node.position
	return Vector3.INF


func _process(dt: float) -> void:
	stamp += dt if stamp > 0 else 0.0
	if !is_visible_in_tree() or reduced:
		return
	for l in litters:
		for node: Node3D in l.pups:
			if rng.randf() < dt * .07:
				node.pose = ["curl", "sit", "sleep", "look", "bow", "lie"][rng.randi_range(0, 5)]
	for pet in pets:
		var node: Node3D = pet.node
		if pet.path.is_empty() and !pet.toy.is_empty():
			romp(pet, dt)
			continue
		if pet.path.is_empty():
			pet.wait -= dt
			if pet.wait <= 0:
				if asleep(pet) and !pet.abed or rng.randf() < .3 + trait_of(pet, 1) * .005 and !asleep(pet) and !pet.abed:
					depart(pet)
				else:
					settle(pet)
			continue
		var goal := world(pet.path[0])
		var delta := goal - node.position
		var heading := atan2(delta.x, delta.z)
		var turn := absf(angle_difference(node.rotation.y, heading))
		node.rotation.y = rotate_toward(node.rotation.y, heading, dt * 3.2)
		# Turn first, then walk. Another pet right ahead means wait; replan after three seconds.
		var ahead := node.position + delta.normalized() * .8
		var blocked := false
		for other in pets:
			if other.node != node and other.node.position.distance_squared_to(ahead) < .3025:
				blocked = true
				break
		if blocked:
			pet.stuck += dt
			pet.node.speed = 0.0
			if pet.stuck > 3.0:
				pet.path = PackedVector2Array()
				pet.laps = 0
				put_away(pet)
				reserve(pet, Vector2i(floori(node.position.x), floori(node.position.z)))
				pet.wait = 0.4
			continue
		# Lively animals trot when the way is long.
		var brisk: float = 3.4 if pet.rush else 2.0 if trait_of(pet, 1) > 55 and pet.path.size() > 4 else 1.0
		pet.stuck = 0.0
		var desired := (.42 + trait_of(pet, 1) * .003) * brisk * (1.0 - smoothstep(.2, 1.1, turn))
		var pace := move_toward(node.speed, desired, dt * 5.5)
		pet.node.speed = pace
		node.position = node.position.move_toward(goal, pace * dt)
		if node.position.distance_to(goal) < .02:
			pet.path.remove_at(0)
			if pet.path.is_empty():
				if !pet.toy.is_empty():
					pet.toy.left = rng.randf_range(4, 8)
					node.speed = 0.0
					pet.rush = false
				elif pet.laps > 0:
					lap(pet)
				elif pet.goal.is_empty():
					settle(pet)
				else:
					enjoy(pet)
