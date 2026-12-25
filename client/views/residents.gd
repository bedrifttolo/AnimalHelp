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
const Village = preload("res://views/village.gd")
const Buildings = preload("res://domain/buildings.gd")
const Work = preload("res://views/work.gd")
const Outing = preload("res://views/outing.gd")
const Leap = preload("res://views/leap.gd")
const Pals = preload("res://views/pals.gd")
# These have played together because the player whistled for them.
signal played(ids: Array)
# Something can be heard over there.
signal cue(what: String, at: Vector3)
# Room for everyone a full shelter can hold, with twins.
const LIMIT = 48
# A little larger than life beside the houses, so every breed can be told apart on a phone.
const BIG = 1.45
const REST_DOG = ["lie", "sleep", "curl", "sploot"]
const REST_CAT = ["curl", "sleep", "lie", "loaf", "loaf"]
var wide := 14.0
var tint := -1
var pets: Array[Dictionary] = []
var grid := AStarGrid2D.new()
var held: Dictionary = {}
var spots: Array[Dictionary] = []
var reduced := false
var signature := -1
var rng := RandomNumberGenerator.new()
# Things that lie around: toys the shelter owns and the shared bowls with something in them.
var toys: Array = []
var bowls: Dictionary = {}
var game_on := 0
# Server time, so everyone knows when a nap is over. Litters lie beside their mother.
var stamp := 0.0
var litters: Array[Dictionary] = []
var nests := ""
var circuit: Array[Vector2i] = []
var equipment: Array[MeshInstance3D] = []
# Loose toys: where each one lies and what an animal does with it. The course: its gear, where to jump and which way.
var toy_cells: Array[Vector2i] = []
var toy_how: Array[String] = []
var toy_key := ""
var gear: Array[MeshInstance3D] = []
var course: Dictionary = {}
var lanes: Dictionary = {}
# Gateways and gaps one tile wide. Everybody may pass, nobody stops there.
var narrow: Dictionary = {}
var layout := -1
var blockers: Array = []


# Whoever is busy with a thing on the island: in the pool, on the trampoline, in the kennel.
var outing := Outing.new(self)
# Whoever plays with somebody else, and how many times two of them have done it ("3-7": 5).
var pals := Pals.new(self)
var friends: Dictionary = {}


# One animal at a time while the opening picture is up.
var patient := false


func sync(list: Array, plan: Dictionary, level: int, still: bool, color := -1, cleared: Variant = null, around := {}) -> void:
	reduced = still
	toys = around.get("toys", {}).keys().filter(func(k): return Life.TOYS[k].how in ["chase", "chew", "tug", "hunt", "bat"])
	bowls = around.get("bowls", {})
	stamp = float(around.get("now", 0))
	friends = around.get("pals", {})
	if color != tint:
		tint = color
		for pet in pets:
			pet.node.wear_collar(Appearance.collar(tint))
	var next := hash([around.get("breedFrom", 0), around.get("wideFrom", 0), around.get("classicPets", []), around.get("earlierPets", []), list.map(func(c): return [c.caseNo, c.get("partner", false), c.get("den", [])]), plan, around.get("built", {}).keys(), around.get("sites", []), level, cleared])
	for pet in pets:
		pet.node.reduced = still
	if next == signature:
		for pet in pets:
			for c: Dictionary in list:
				if int(c.caseNo) == pet.id:
					var sleeping: bool = asleep(pet) or pet.abed
					pet.data = c
					if sleeping and !asleep(pet):
						pet.abed = false
						if pet.visit.is_empty():
							pet.node.position.y = .035
						pet.node.greet = 2.0
						go_home(pet)
					var was: float = pet.node.size
					Appearance.apply(pet.node, pet.id, pet.cat, pet.twin == 1, pet.era)
					if pet.node.size != was:
						pet.node.scale = Vector3.ONE * pet.node.size * BIG
						pet.node.wear_collar(Appearance.collar(tint))
					groom(pet)
		litter(around.get("nests", []))
		scatter_toys()
		return
	signature = next
	# Only what the change is about is new. Everybody else goes on with what they were doing.
	var who := {}
	for c: Dictionary in list:
		if !c.get("partner", false):
			for twin in 2 if Appearance.pair(int(c.caseNo)) else 1:
				who["%d/%d" % [int(c.caseNo), twin]] = c
	var layout_key := hash([plan, level, cleared, around.get("built", {}).keys(), around.get("sites", [])])
	var remap := layout_key != layout
	if remap:
		layout = layout_key
		map(plan, level, cleared, around.get("built", {}), around.get("sites", []))
	scatter_toys()
	for pet: Dictionary in pets.duplicate():
		var key := "%d/%d" % [pet.id, pet.twin]
		if !who.has(key) or pet.era != era_of(pet.id, around):
			if held.get(pet.cell) == pet.node:
				held.erase(pet.cell)
			pals.quit(pet)
			pet.node.queue_free()
			put_away(pet)
			pets.erase(pet)
			continue
		var changed: bool = pet.data.get("den", []) != who[key].get("den", [])
		pet.data = who[key]
		who.erase(key)
		groom(pet)
		if !remap and !changed:
			continue
		pals.quit(pet)
		if !pet.visit.is_empty():
			# Still there after the change: it goes on. Gone or moved: down on the ground.
			if spots.any(func(o): return o.at == pet.visit.spot.at and o.kind == pet.visit.spot.kind and o.get("model", "") == pet.visit.spot.get("model", "")):
				if changed:
					outing.leave(pet, "home")
				continue
			outing.drop(pet)
		# The thing they lay on may be gone, and something may stand where they were.
		put_away(pet)
		pet.laps = 0
		pet.path = PackedVector2Array()
		var actual := Vector2i(floori(pet.node.position.x), floori(pet.node.position.z))
		if !held.has(actual) or held[actual] == pet.node:
			reserve(pet, actual)
		pet.node.speed = 0.0
		if grid.is_in_boundsv(pet.cell) and grid.is_point_solid(pet.cell):
			var cell := free_cell(pet, pet.cell, 3)
			reserve(pet, cell)
			pet.node.position = world(cell)
			pet.abed = false
		pet.goal = {}
		if pet.abed and !spots.any(func(o): return pet.cell in o.doors):
			pet.abed = false
			pet.node.position.y = .035
		if !pet.abed:
			settle(pet)
			if changed and pet.data.has("den") and !asleep(pet) and !nursing(pet):
				go_home(pet)
	if pets.is_empty():
		rng.seed = next
	game_on = pets.filter(func(p): return !p.toy.is_empty()).size()
	for key: String in who:
		if pets.size() < LIMIT:
			var c: Dictionary = who[key]
			add_pet(c, int(key.get_slice("/", 1)), era_of(int(c.caseNo), around))
			if patient:
				await get_tree().process_frame
	# In the order they live here, whoever came back in last.
	var order := list.map(func(c): return int(c.caseNo))
	pets.sort_custom(func(a, b): return order.find(a.id) * 2 + a.twin < order.find(b.id) * 2 + b.twin)
	nests = ""
	litter(around.get("nests", []))


# Coat, hair and clothes as the server knows them.
func groom(pet: Dictionary) -> void:
	var life: Dictionary = pet.data.get("life", {})
	if !life.is_empty():
		pet.node.look_after(life, false)
		# Fresh from the catnip in the care room: big eyes, and one more round of rolling outside.
		pet.high = pet.cat and stamp > 0 and stamp - float(life.get("nip", 0)) < 420 and int(life.get("nip", 0)) != pet.get("rolled", 0)
		pet.node.dress(life.get("wear", {}))


func den(pet: Dictionary) -> Dictionary:
	var t: Array = pet.data.get("den", [])
	if !t.is_empty():
		for o in spots:
			if o.kind == t[0] and o.x == t[1] and o.z == t[2]:
				for cell: Vector2i in outing.cells(pet, o) + o.doors:
					if !held.has(cell) or held[cell] == pet.node:
						return {"spot": o, "cell": cell}
				# Another resident is blocking the doorway. Wait nearby.
				return {"spot": o, "cell": free_cell(pet, o.doors[0], 2)}
	return {}


func rally() -> Vector3:
	for pet in pets:
		var place := den(pet)
		if !place.is_empty():
			return place.spot.at
	return Vector3(0, .2, 2)


func go_home(pet: Dictionary) -> void:
	if !pet.visit.is_empty():
		outing.leave(pet, "home")
		return
	pet.abed = false
	put_away(pet)
	pet.laps = 0
	var place := den(pet)
	var dest: Vector2i = free_cell(pet, Vector2i(0, 2), 3) if place.is_empty() else place.cell
	travel(pet, dest)
	if !place.is_empty():
		pet.goal = place.spot
		if pet.path.is_empty():
			pet.called = 0
			enjoy(pet)
	pet.rush = !pet.path.is_empty()


func run_course(id: int) -> void:
	for pet in pets:
		if pet.id != id or asleep(pet) or nursing(pet):
			continue
		pals.quit(pet)
		pet.abed = false
		pet.called = 0
		put_away(pet)
		pet.node.joy = 2
		if !pet.visit.is_empty():
			pet.eager = 8
			outing.leave(pet, "course")
			continue
		if course.is_empty():
			# No open ground for the course: round the toys instead.
			pet.laps = circuit.size() + 1
			lap(pet)
			continue
		pet.eager = 8
		to_course(pet)
		pet.hold = 1.4 * pet.twin


# To the flag, in and out between the cones and over the jump, all in one go.
func to_course(pet: Dictionary) -> void:
	pet.eager -= 1
	pet.laps = 0
	pet.flying = false
	travel(pet, circuit[-1])
	var road := route(Vector2i(floori(pet.node.position.x), floori(pet.node.position.z)), circuit[0])
	if road.is_empty():
		pet.eager = 0
		return
	pet.path = PackedVector2Array(road.slice(1) + circuit.slice(1))
	reserve(pet, circuit[-1])
	pet.node.pose = "stand"
	pet.rush = true
	pet.course = true


# One at a time on the course. The others wait by the flag, and the one closest to it goes next.
func in_line(pet: Dictionary) -> bool:
	if course.is_empty() or pet.path.size() < circuit.size():
		return false
	var flag := world(circuit[0])
	var far: float = pet.node.position.distance_to(flag)
	if far > 2.3 or far < .5:
		return false
	for other in pets:
		if other.id == pet.id or !other.course or other.path.is_empty():
			continue
		var theirs: float = other.node.position.distance_to(flag)
		if other.path.size() < circuit.size() or theirs < far - .01 and theirs < 2.3:
			return true
	return false


# Before the leap: nobody may be standing where it lands. An animal that has just had its turn moves on.
func landing_taken(pet: Dictionary) -> bool:
	if !jumping(pet) or pet.get("flying", false):
		return false
	var spot := world(circuit[-1])
	var taken := false
	for body: Array in blockers:
		if is_instance_valid(body[0]) and body[0] != pet.node and body[0].position.distance_to(spot) < .8:
			taken = true
	for other in pets:
		if other.node != pet.node and other.node.position.distance_to(spot) < .8:
			taken = true
			if other.path.is_empty() and !other.course:
				other.wait = minf(other.wait, .5)
	return taken


# On the last stretch, where the bar is.
func jumping(pet: Dictionary) -> bool:
	return pet.course and course.has("jump") and !pet.path.is_empty() and pet.path.size() <= 2


# Over the bar in one arc. Long bodies take off earlier and go higher. The body follows views/leap.gd, but here the way over
# the ground is what counts, since the animal comes running and keeps running.
func fly(pet: Dictionary, dt: float) -> void:
	var node: Node3D = pet.node
	if !jumping(pet):
		return
	var at: Vector2 = course.jump
	# Before the bar this is negative, after it positive.
	var off := (Vector2(node.position.x, node.position.z) - at).dot(Vector2(course.along))
	var long: float = clampf(node.breed.fit[3] * node.scale.x, .3, 1.0)
	var reach := lerpf(.80, .97, long)
	var high := lerpf(.38, .50, long)
	var u := clampf(off / reach, -1, 1)
	node.position.y = .035 + high * (1 - u * u)
	node.dash = 1.0
	var up := sqrt(2 * high * Leap.G)
	if absf(u) < 1:
		pet.flying = true
		node.rise = -u
		node.lean = Leap.lean(reach * up / (2 * high), -up * u)
		node.squat = Vector2.ZERO
		node.aloft = Vector2(smoothstep(1, .84, -u), 1 - smoothstep(.70, 1, u))
	elif off < 0:
		# The last step before the bar: down behind, and then the front comes up.
		var near := clampf(1 - (-off - reach) / .30, 0, 1)
		node.rise = 1.0
		node.squat = Vector2(.55, .40) * smoothstep(0, .5, near) * (1 - smoothstep(.65, 1, near))
		node.lean = Leap.lean(reach * up / (2 * high), up) * smoothstep(.55, 1, near)
		node.aloft = Vector2(0, smoothstep(.55, 1, near))
	elif pet.get("flying", false):
		pet.flying = false
		node.rise = -1.0
		node.lean = Leap.lean(reach * up / (2 * high), -up)
		node.aloft = Vector2(1, 0)
		node.land(1.0)


func course_at() -> Vector3:
	return world(circuit[circuit.size() / 2]) if !course.is_empty() else Vector3(0, .2, 1)


# Recall interrupts play but respects naps and nursing.
func call_home() -> void:
	for pet in pets:
		if asleep(pet) or nursing(pet):
			continue
		if jumping(pet) and pet.node.position.y > .1:
			# Lands first, and goes home from there.
			pet.called = 4
			pet.eager = 0
			continue
		pals.quit(pet)
		pet.node.greet = 1.6
		pet.called = 4
		pet.eager = 0
		go_home(pet)


func map(plan: Dictionary, level: int, cleared: Variant = null, built := {}, sites := []) -> void:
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
	narrow.clear()
	for x in range(-20, 21):
		for z in range(-24, 9):
			var c := Vector2i(x, z)
			if grid.is_point_solid(c):
				continue
			if grid.is_point_solid(c + Vector2i.LEFT) and grid.is_point_solid(c + Vector2i.RIGHT) or grid.is_point_solid(c + Vector2i.UP) and grid.is_point_solid(c + Vector2i.DOWN):
				narrow[c] = true
	# People come and go between the pier and the road, and stand in line here. Nobody else settles down in their way.
	for x in [-1, 0]:
		for z in range(3, 8):
			narrow[Vector2i(x, z)] = true
	for at: Vector3 in Work.QUEUE + Work.BENCH:
		narrow[Vector2i(floori(at.x), floori(at.z))] = true
	spots.clear()
	for key: String in Ground.keys(plan):
		var it := Ground.info(plan, key)
		if it.walk and it.kind != "" and it.layer == 1 and Ground.Data.CATALOG[it.kind].use == "":
			# Under an arch and in a gate, with a step on either side.
			var gate := Ground.box(it)
			for x in range(gate.position.x, gate.end.x):
				for z in range(gate.position.y, gate.end.y):
					for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN] if gate.size.x >= gate.size.y else [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT]:
						narrow[Vector2i(x, z) + step] = true
		if sites.any(func(j): return j.x == it.x and j.z == it.z and j.k == it.kind):
			continue
		var bowl: bool = key.begins_with("w_dish") or key.begins_with("w_tank")
		if built.has(key) or key.begins_with("h"):
			# Houses are for the animals too: a nap by the door of the kennels, a romp outside the play room.
			var front := Ground.door(it)
			var side := Vector2i(1, 0) if it.r % 2 == 0 else Vector2i(0, 1)
			var steps: Array[Vector2i] = [front, front - side, front + side]
			steps = steps.filter(func(c): return grid.is_in_boundsv(c) and !grid.is_point_solid(c))
			if !steps.is_empty():
				var what := purpose(key)
				spots.append({
					"who": what[0], "how": what[1], "doors": steps, "at": Ground.middle(it), "on": false, "kind": "house", "bowl": "",
					"plans": outing.plans(key, "", it, steps), "model": Village.model_of(plan, key, built)
				})
			continue
		var house := Life.HOMES.has(it.kind)
		if !house and !bowl and (it.kind == "" or Ground.Data.CATALOG[it.kind].use == ""):
			continue
		var use: PackedStringArray = ["any", "eat" if key.begins_with("w_dish") else "drink"] if bowl else Ground.Data.CATALOG[it.kind].use.split(":")
		if house:
			use = PackedStringArray([Life.HOMES[it.kind][0], "rest"])
		var b := Ground.box(it)
		var doors: Array[Vector2i] = []
		if it.walk:
			doors.append(Vector2i(it.x, it.z))
		else:
			for x in range(b.position.x, b.end.x):
				doors.append(Vector2i(x, b.end.y))
				if house:
					doors.append(Vector2i(x, b.position.y - 1))
			for z in range(b.position.y, b.end.y):
				doors.append(Vector2i(b.end.x, z))
				doors.append(Vector2i(b.position.x - 1, z))
		doors = doors.filter(func(c): return grid.is_in_boundsv(c) and !grid.is_point_solid(c))
		if !doors.is_empty():
			spots.append({
				"x": it.x, "z": it.z, "who": use[0], "how": use[1], "doors": doors, "at": Ground.middle(it), "on": it.walk, "kind": it.kind, "bowl": key if bowl else "",
				"plans": outing.plans(key, it.kind, it, doors) if !bowl else [], "model": Village.model_of(plan, key, built) if !bowl else ""
			})


	arrange_course(plan)


# A small course on open ground the camera can see: a flag, three cones to weave through and a low jump. It moves by itself when
# the player builds there, and is gone when there is no room for it.
func arrange_course(plan: Dictionary) -> void:
	for m in gear:
		m.queue_free()
	gear.clear()
	circuit.clear()
	lanes.clear()
	course = {}
	toy_key = ""
	var occupied := {}
	tall.clear()
	posts.clear()
	for key: String in Ground.keys(plan):
		var it := Ground.info(plan, key)
		var box := Ground.box(it)
		# A plot counts as a house from the start, so the course does not disappear behind one later.
		# Gravel is painted on the ground and has no model.
		var high := 4.2 if it.kind == "" and !Ground.own(key) else 1.2 if it.kind == "" else 0.0 if it.kind == "gravel" else Kit.mesh(Village.model_of(plan, key, {})).get_aabb().size.y
		for x in range(box.position.x, box.end.x):
			for z in range(box.position.y, box.end.y):
				occupied[Vector2i(x, z)] = true
				tall[Vector2i(x, z)] = high
	used = occupied
	var best := INF
	for along: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var side := Vector2i(along.y, along.x)
		for x in range(-14, 13):
			for z in range(-9, 8):
				var from := Vector2i(x, z)
				var cost := (Vector2(from) + Vector2(along) * 4 - Vector2(0, 1)).length()
				var out_of_sight := 0
				for i in 16:
					var c := from + along * (i / 2) + side * (i % 2)
					if cost >= best or !open_ground(c):
						cost = INF
						break
					if !seen(c):
						out_of_sight += 1
						cost += 1.5
				if cost < best and out_of_sight < 5:
					best = cost
					course = {"from": from, "along": along, "side": side}
	if course.is_empty():
		for o in spots:
			if o.how == "play" and o.kind != "house" and !o.on and circuit.size() < 6 and world(o.doors[0]).length() < 18:
				circuit.append(o.doors[0])
		return
	# Two lanes with the cones on the line between them: past the first on one side, the next on the other.
	var at: Vector2i = course.from
	for lane: Array in [[0, 0], [1, 0], [2, 1], [3, 1], [4, 0], [5, 0], [6, 0], [7, 0]]:
		circuit.append(at + course.along * lane[0] + course.side * lane[1])
	for item: Array in [["x_flag", 0], ["x_cone", 1], ["x_cone", 3], ["x_cone", 5]]:
		var corner: Vector2i = at + course.side + course.along * item[1]
		posts[corner] = true
		put_gear(item[0], Vector3(corner.x, .025, corner.y), 0.0)
	var bar := circuit[6]
	put_gear("x_jump", world(bar), 0.0 if course.along.x else PI / 2)
	course.jump = Vector2(bar) + Vector2(.5, .5)
	for i in 16:
		var c: Vector2i = at + course.along * (i / 2) + course.side * (i % 2)
		used[c] = true
		narrow[c] = true
		# Everybody else walks round the lanes, also on the way to the flag.
		grid.set_point_weight_scale(c, 6.0)
		lanes[c] = true
	# Only the one who runs the course goes over the bar.
	grid.set_point_solid(bar)


# The way from one cell to another. Nobody cuts a corner where a cone stands.
func route(here: Vector2i, dest: Vector2i) -> Array[Vector2i]:
	var way := grid.get_id_path(here, dest)
	if posts.is_empty():
		return way
	for i in range(way.size() - 1, 0, -1):
		var a := way[i - 1]
		var b := way[i]
		if a.x != b.x and a.y != b.y and posts.has(Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))):
			way.insert(i, Vector2i(a.x, b.y))
	return way


var used: Dictionary = {}
var tall: Dictionary = {}
var posts: Dictionary = {}


# Whether the camera sees the ground here, or something tall stands in front. The camera always looks the same way.
func seen(c: Vector2i) -> bool:
	var sight := Vector2(11, 18).normalized()
	for i in range(2, 19):
		var step := Vector2(c) + Vector2(.5, .5) + sight * i * .5
		if tall.get(Vector2i(step.floor()), 0.0) > .25 + i * .5 * 14 / Vector2(11, 18).length():
			return false
	return true


# Free, not a gap and not on the road between the houses.
func open_ground(c: Vector2i) -> bool:
	return grid.is_in_boundsv(c) and !grid.is_point_solid(c) and !used.has(c) and !narrow.has(c) and c.y not in [1, 2]


func put_gear(model: String, at: Vector3, turn: float) -> void:
	var item := MeshInstance3D.new()
	add_child(item)
	item.mesh = Kit.mesh(model)
	item.material_override = Kit.plain()
	item.position = at
	item.rotation.y = turn
	gear.append(item)


# Three toys from the first day, and three of those the player has bought. They lie by walls and bushes, out of the way.
func scatter_toys() -> void:
	var mine: Array = toys.slice(0, 3)
	var next := ",".join(mine) + str(layout)
	if next == toy_key:
		return
	toy_key = next
	for m in equipment:
		m.queue_free()
	equipment.clear()
	toy_cells.clear()
	toy_how.clear()
	spots = spots.filter(func(o): return !o.get("loose", false))
	var kinds := [["y_tennis", "chase"], ["g_mouse", "hunt"], ["g_rope", "tug"]] + mine.map(func(k): return ["y_" + k, Life.TOYS[k].how])
	var places: Array[Vector2i] = [Vector2i(-1, 5), Vector2i(-5, 0), Vector2i(8, 0), Vector2i(4, 4), Vector2i(-12, -2), Vector2i(10, 5)]
	for i in kinds.size():
		var best := INF
		var dest := Vector2i.ZERO
		for x in range(places[i].x - 5, places[i].x + 6):
			for z in range(places[i].y - 4, places[i].y + 5):
				var c := Vector2i(x, z)
				if !open_ground(c) or toy_cells.any(func(q): return q.distance_to(c) < 3):
					continue
				var edge: bool = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(d): return grid.is_point_solid(c + d))
				var cost: float = Vector2(places[i]).distance_to(Vector2(c)) + (0.0 if edge else 1.6) + (0.0 if seen(c) else 8.0)
				if cost < best:
					best = cost
					dest = c
		if best == INF:
			continue
		var item := MeshInstance3D.new()
		add_child(item)
		item.mesh = Kit.mesh(kinds[i][0])
		item.material_override = Kit.plain()
		var box := item.get_aabb()
		item.scale = Vector3.ONE * (.64 if box.size.length() < 1.3 * box.size.y else .82) / maxf(.01, box.size.length())
		item.rotation.y = i * 1.3
		item.position = world(dest) - item.basis * box.get_center() + Vector3.UP * box.size.y * item.scale.y * .5
		equipment.append(item)
		toy_cells.append(dest)
		toy_how.append(kinds[i][1])
		spots.append({"who": "any", "how": "play", "doors": [dest], "at": world(dest), "on": true, "kind": kinds[i][0], "bowl": "", "loose": true})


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
	# Most of all they want to do something: jump, climb, swim, or lie down in a bed of their own.
	if rng.randf() < .8:
		var fun := near.filter(func(o): return !outing.cells(pet, o).is_empty())
		if !fun.is_empty():
			near = fun
	for attempt in 6:
		if near.is_empty():
			break
		var it: Dictionary = near[rng.randi_range(0, near.size() - 1)]
		# Best of all is something to climb on, jump into or lie down in.
		var good: Array[Vector2i] = outing.cells(pet, it) if attempt < 5 else ([] as Array[Vector2i])
		if !good.is_empty():
			return {"spot": it, "cell": good[rng.randi_range(0, good.size() - 1)]}
		var cell: Vector2i = it.doors[rng.randi_range(0, it.doors.size() - 1)]
		if !held.has(cell):
			return {"spot": it, "cell": cell}
	return {}


func zoomed(zoom: float) -> void:
	wide = zoom


# Which list of breeds was in use when this one came.
func era_of(id: int, around: Dictionary) -> int:
	return Appearance.era(id, around)


func add_pet(c: Dictionary, twin: int, era := 2) -> void:
	var idx := int(c.caseNo)
	var cat: bool = Stories.CASES[idx % 40][2]
	var node := Animal.new()
	add_child(node)
	node.pose = "stand"
	Appearance.apply(node, idx, cat, twin == 1, era)
	node.scale = Vector3.ONE * node.size * BIG
	node.wear_collar(Appearance.collar(tint))
	node.reduced = reduced
	var pet := {
		"id": idx,
		"node": node,
		"cat": cat,
		"twin": twin,
		"era": era,
		"abed": false,
		"data": c,
		"path": PackedVector2Array(),
		"cell": Vector2i.ZERO,
		"wait": rng.randf_range(.5, 6),
		"stuck": 0.0,
		"goal": {},
		"laps": 0,
		"toy": {},
		"rush": false,
		"called": 0,
		"course": false,
		"eager": 0,
		"hold": 0.0,
		"attempts": 0,
		"visit": {},
		"pal": {},
		"progress": INF,
		"was": Vector3.INF,
		"real": 1.0
	}
	pets.append(pet)
	groom(pet)
	# Dogs and cats start by their own things, spread over the areas that are open.
	pet.cell = Vector2i(rng.randi_range(-6, 6), 2) if pets.size() % 3 else Vector2i(-7 if cat else 4, 3)
	var home := den(pet)
	if home.is_empty() and asleep(pet):
		home = bed(pet, 60)
	pet.abed = asleep(pet) and !home.is_empty()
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
		if grid.is_in_boundsv(cell) and !grid.is_point_solid(cell) and !held.has(cell) and (attempt > 30 or !narrow.has(cell)):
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
		options.append_array(["groom", "stretch", "knead", "rub"])
	else:
		options.append_array(["scratch", "shake"])
		# The young and the lively dig in the grass and roll in it.
		if energy > 45 and node_age(pet) < .5:
			options.append_array(["dig", "roll"])
	if trust(pet) < 60:
		options = ["crouch", "look", "lie", "sit"]
	pet.node.pose = options[rng.randi_range(0, options.size() - 1)]
	pet.node.speed = 0.0
	if pet.node.pose in ["shake", "bow", "stretch", "scratch", "dig", "rub"]:
		pet.wait = rng.randf_range(1.6, 3.2)
		return
	pet.wait = rng.randf_range(3, 12) + (6.0 if pet.node.pose in ["sleep", "curl"] else 0.0)


func node_age(pet: Dictionary) -> float:
	return pet.node.elder


# A visitor who pauses beside a relaxed animal sometimes gets a paw or a slow stretch.
func say_hello(pet: Dictionary, visitor: Vector3) -> void:
	if reduced or trust(pet) < 60 or !pet.pal.is_empty() or !pet.path.is_empty() or !pet.toy.is_empty():
		return
	var node: Node3D = pet.node
	if node.pose not in ["sit", "stand", "look", "sniff"] or node.greet > 0 or node.position.y > .08:
		return
	var to := visitor - node.position
	if absf(angle_difference(node.rotation.y, atan2(to.x, to.z))) > 1.3:
		return
	node.pose = ["stretch", "rub"][int(pet.id) % 2] if pet.cat else ["paw", "roll"][int(pet.id) % 2]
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
	if pet.get("high", false) and !reduced:
		pet.high = false
		pet.rolled = int(life.get("nip", 0))
		if pals.begin("catnip", [pet], Vector2i(pet.cell)):
			return
	if pals.perhaps(pet):
		return
	if trust(pet) >= 60 and float(life.get("energy", 50)) > 45:
		# Sometimes a toy, sometimes just a few wild rounds.
		if !toys.is_empty() and game_on < 3 and rng.randf() < .26:
			fetch(pet)
			return
		if float(life.get("energy", 50)) > 60 and !course.is_empty() and !held.has(circuit[-1]) and rng.randf() < .08:
			run_course(pet.id)
			return
		if float(life.get("energy", 50)) > 70 and rng.randf() < .16:
			pet.laps = rng.randi_range(3, 6)
			lap(pet)
			return
	if pet.data.has("den") and rng.randf() < .35:
		go_home(pet)
		return
	var liked := favourite(pet, 9.0 if trust(pet) < 60 else 24.0)
	if !liked.is_empty() and rng.randf() < .80:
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
	if pet.laps <= 0:
		pet.laps = 0
		go_home(pet)
		return
	var stops: Array[Vector2i] = toy_cells if !course.is_empty() or circuit.is_empty() else circuit
	var dest: Vector2i = stops[(pet.laps + pet.twin) % stops.size()] if !stops.is_empty() else pet.cell
	if dest == pet.cell or held.has(dest):
		dest = free_cell(pet, dest, 3)
	travel(pet, dest)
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
	if is_instance_valid(pet.toy.get("source")):
		pet.toy.source.visible = true
	pet.node.grip = false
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
		# Caught: shake it wild, pull at it, or lie down and gnaw.
		m.global_position = node.spot("bite") - m.global_basis * m.get_aabb().get_center()
		m.rotation = Vector3(0, node.rotation.y + PI / 2, sin(t * 11) * .2)
		node.grip = true
		node.pose = "chew" if pet.toy.how == "chew" else "thrash" if fmod(t, 3.2) > 1.7 else "tug"
	else:
		# Stalk, leap on it, bite, and box it away again.
		var u := fmod(t, 3.6)
		var ahead := Vector3(sin(node.rotation.y), 0, cos(node.rotation.y))
		m.position = node.position + ahead * (.62 + .10 * sin(t * 7) if u > 1.2 else .48) + Vector3(0, .06 + (.10 * absf(sin(t * 9)) if u < .8 else 0.0), 0)
		m.rotation.z = t * 3.0
		node.pose = "wiggle" if u > 1.6 else "bow" if u > .9 else "box"
		if u <= 1.6 and u > 1.5 and node.bite <= 0:
			node.bite = .45
	if t <= 0:
		node.grip = false
		put_away(pet)
		settle(pet)


# What an animal does when it gets there.
func enjoy(pet: Dictionary) -> void:
	var it: Dictionary = pet.goal
	pet.goal = {}
	if outing.begin(pet, it):
		return
	settle(pet)
	if trust(pet) < 60 and !asleep(pet):
		return
	var poses: Array = {
		"rest": ["lie", "curl", "sit", "knead" if pet.cat else "sploot"], "sleep": ["curl", "sleep"], "eat": ["eat"], "drink": ["drink"], "sit": ["sit", "look"],
		"play": ["bow", "stretch", "sniff", "sit", "beg", "dig"] if !pet.cat else ["stretch", "groom", "sniff", "sit", "crouch", "rub"]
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
	pet.path = PackedVector2Array()
	pet.progress = INF
	pet.attempts = 0
	pet.hold = 0.0
	var here := Vector2i(floori(pet.node.position.x), floori(pet.node.position.z))
	# Called while over the bar: it lands first.
	if !pet.course or cell == here:
		pet.node.position.y = .035
	pet.course = false
	if cell == here or !grid.is_in_boundsv(here):
		if cell == here:
			reserve(pet, here)
		settle(pet)
		return
	var way := detour(pet.node, here, cell, true)
	pet.path = PackedVector2Array(way if way.size() > 1 else route(here, cell))
	if pet.path.size() < 2:
		settle(pet)
		return
	pet.path.remove_at(0)
	reserve(pet, cell)
	pet.stuck = 0.0
	pet.pace = pet.node.speed
	pet.was = Vector3.INF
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
			if pet.path.is_empty() and pet.visit.is_empty() and pet.pal.is_empty() and trust(pet) >= 60:
				pet.node.pose = "sit"
				pet.wait = 6.0


# The closest animal that has time comes over to see.
func call_to(at: Vector3) -> void:
	var best := 14.0
	var who: Dictionary = {}
	for pet in pets:
		var d: float = pet.node.position.distance_to(at)
		if d < best and pet.pal.is_empty() and pet.path.is_empty() and pet.visit.is_empty() and trust(pet) >= 60 and !asleep(pet) and !nursing(pet):
			best = d
			who = pet
	if who.is_empty():
		return
	for o in spots:
		if o.at.distance_to(at) < .3:
			visit_spot(who, o, Vector2i(floori(at.x), floori(at.z)))
			return
	travel(who, free_cell(who, Vector2i(floori(at.x), floori(at.z)), 2))


# Over to a thing and uses it, or as close as it gets.
func visit_spot(pet: Dictionary, spot: Dictionary, near: Vector2i) -> void:
	if !pet.visit.is_empty():
		outing.leave(pet)
		return
	for cell: Vector2i in outing.cells(pet, spot) + spot.doors:
		if !held.has(cell) or held[cell] == pet.node:
			travel(pet, cell)
			pet.goal = spot
			if pet.path.is_empty():
				enjoy(pet)
			return
	travel(pet, free_cell(pet, near, 2))


# Touch a loose toy to invite the nearest awake resident to play with it.
func play_at(camera: Camera3D, at: Vector2) -> bool:
	for i in equipment.size():
		var item := equipment[i]
		if !item.visible or camera.unproject_position(item.position).distance_to(at) > clampf(350 / wide, 16, 35):
			continue
		var best := INF
		var who := {}
		for pet in pets:
			# Somebody who lies in a kennel gets up for it too, but the ones who are out come first.
			var distance: float = pet.node.position.distance_squared_to(item.position) + (0.0 if pet.visit.is_empty() else 900.0)
			if distance < best and !asleep(pet) and !nursing(pet) and pet.toy.is_empty():
				best = distance
				who = pet
		if who.is_empty():
			return false
		pals.quit(who)
		who.laps = 0
		who.eager = 0
		if who.visit.is_empty():
			travel(who, toy_cells[i])
		else:
			outing.leave(who, "toy")
			who.visit.dest = toy_cells[i]
		who.rush = true
		who.node.joy = 1.5
		var m := MeshInstance3D.new()
		add_child(m)
		m.mesh = item.mesh
		m.material_override = item.material_override
		m.transform = item.transform
		item.visible = false
		game_on += 1
		who.toy = {"node": m, "source": item, "how": toy_how[i], "left": 5.0}
		return true
	return false


# The jump or a cone on the course.
func course_hit(camera: Camera3D, at: Vector2) -> bool:
	for item in gear:
		if camera.unproject_position(item.position + Vector3.UP * .25).distance_to(at) > clampf(420 / wide, 18, 40):
			continue
		return true
	return false


# Several run the course after each other. Those who stand closest to the flag first; ids empty means whoever wants to.
func run_together(ids: Array) -> int:
	if ids.is_empty():
		ids = pals.guests(course_at(), 3)
	for id: int in ids:
		run_course(id)
	return ids.size()


func pick(camera: Camera3D, at: Vector2) -> int:
	var best := clampf(560 / wide, 20, 64)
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
	var own := den(pet)
	if !own.is_empty():
		return own
	var here := Vector2(pet.cell)
	var best := reach
	var found: Dictionary = {}
	for o in spots:
		if o.how not in ["sleep", "rest"] or o.who not in ["any", "cat" if pet.cat else "dog"]:
			continue
		var good := outing.cells(pet, o)
		for cell: Vector2i in o.doors:
			var d := here.distance_to(Vector2(cell)) + (0.0 if o.how == "sleep" or cell in good else 5.0)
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
			var node := baby(Appearance.by_id(p.b), x.cat, Appearance.share(months), int(p.coat) + 5 * int(p.get("tint", 0)))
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
	node.colour(coat)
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
	if !is_visible_in_tree():
		return
	for l in litters:
		for node: Node3D in l.pups:
			if rng.randf() < dt * .07:
				node.pose = ["curl", "sit", "sleep", "look", "bow", "lie", "roll" if !node.feline else "loaf"][rng.randi_range(0, 6)]
	pals.move(dt)
	for pet in pets:
		var node: Node3D = pet.node
		if !pet.visit.is_empty():
			outing.move(pet, dt)
			continue
		if node.rotation.x != 0:
			node.rotation.x = 0.0 if absf(node.rotation.x) < .001 else lerpf(node.rotation.x, 0.0, 1 - exp(-dt * 14))
		if pet.path.is_empty() and !pet.pal.is_empty():
			continue
		if pet.path.is_empty() and !pet.toy.is_empty():
			romp(pet, dt)
			continue
		if pet.path.is_empty():
			if reduced:
				continue
			pet.wait -= dt
			if pet.called > 0 and pet.wait > 2.4:
				pet.wait = 1.5
			if asleep(pet):
				pet.eager = 0
			if pet.eager > 0 and pet.wait > 1.2:
				pet.wait = 1.2
			if pet.wait <= 0:
				# Sent to the course, but had to step aside on the way. It has not forgotten.
				if pet.eager > 0 and !course.is_empty() and !asleep(pet) and !nursing(pet):
					to_course(pet)
					continue
				# Somebody stood in the way when the whistle blew. Try again until it is home.
				if pet.called > 0 and !asleep(pet) and !nursing(pet):
					pet.called -= 1
					go_home(pet)
				elif asleep(pet) and !pet.abed or rng.randf() < .3 + trait_of(pet, 1) * .005 and !asleep(pet) and !pet.abed:
					depart(pet)
				else:
					settle(pet)
			continue
		if pet.hold > 0:
			pet.hold -= dt
			continue
		if pet.course and (in_line(pet) or landing_taken(pet)):
			node.speed = 0.0
			node.pose = "sit" if !jumping(pet) else "crouch"
			node.rotation.y = rotate_toward(node.rotation.y, atan2(course.along.x, course.along.y), dt * 2)
			pet.stuck = 0.0
			pet.progress = INF
			continue
		var goal := world(pet.path[0])
		if !jumping(pet):
			node.position.y = move_toward(node.position.y, .035, dt * 2.4)
		# Along the ground only. With the height in it, whoever was over the bar never came any closer and hung there.
		goal.y = node.position.y
		var delta := goal - node.position
		var heading := atan2(delta.x, delta.z)
		var turn := absf(angle_difference(node.rotation.y, heading))
		node.rotation.y = rotate_toward(node.rotation.y, heading, dt * (8.0 if pet.course else 3.2))
		# Track real progress, including displacement by people, walls and the van.
		var distance := delta.length()
		if distance < pet.progress - .045:
			pet.progress = distance
			pet.stuck = 0.0
		else:
			pet.stuck += dt
		pet.real = lerpf(pet.real, node.position.distance_to(pet.was) / maxf(dt, .001), minf(1, dt * 9)) if pet.was != Vector3.INF else 1.0
		pet.was = node.position
		var ahead := node.position.move_toward(goal, .48)
		var blocked := false
		var patience: float = .75 + .1 * (pet.id % 4)
		# From the moment the front paws leave the ground there is no stopping.
		var aloft: bool = jumping(pet) and pet.get("flying", false)
		if aloft:
			pet.stuck = 0.0
		for other in pets:
			if !aloft and other.node != node and !pals.mates(pet, other) and other.node.position.distance_squared_to(ahead) < .46 and other.node.position.distance_squared_to(node.position) > other.node.position.distance_squared_to(ahead):
				blocked = true
				patience += .5
				# Two who meet in a narrow place: one waits, the other goes round. If both turned back they would
				# meet again on the far side of the house, and so on for ever.
				if !other.path.is_empty() and rank(pet) < rank(other):
					patience += 2.4
				elif other.path.is_empty() and pet.stuck > .45:
					make_way(other, pet.course or pet.attempts > 0)
				break
		if pet.stuck > patience:
			var here := Vector2i(floori(node.position.x), floori(node.position.z))
			var path: Array[Vector2i] = []
			if !pet.course:
				path = detour(node, here, pet.cell)
			elif pet.path.has(Vector2(circuit[0])):
				# Round the one in the way, but still to the flag first.
				path = detour(node, here, circuit[0])
				if !path.is_empty():
					path.append_array(circuit.slice(1))
			pet.attempts += 1
			if path.size() > 1 and pet.attempts <= 2 and path.size() <= pet.path.size() + 14:
				pet.path = PackedVector2Array(path.slice(1))
				pet.progress = INF
				pet.stuck = 0.0
			else:
				step_aside(pet, here)
			continue
		if blocked:
			node.speed = 0
			pet.pace = 0.0
			continue
		# Lively animals trot when the way is long.
		# On the way to something fun everybody trots.
		var keen: bool = !pet.goal.is_empty() and !pet.goal.get("plans", []).is_empty() and pet.path.size() > 2 and !asleep(pet)
		var brisk: float = 3.4 if pet.rush else 2.3 if keen else 2.0 if trait_of(pet, 1) > 55 and pet.path.size() > 4 else 1.0
		# Short legs and old legs take their time.
		var legs: float = (1.0 - .38 * node.elder) * (.82 if node.breed.has("shape") else 1.0)
		var desired := (.42 + trait_of(pet, 1) * .003) * brisk * legs * (1.0 - smoothstep(.2, 1.1, turn) if !pet.course else 1.0 - .55 * smoothstep(.5, 1.8, turn))
		pet.pace = move_toward(pet.get("pace", 0.0), desired * (1.35 if aloft else 1.0), dt * (9.0 if aloft else 5.5))
		var pace: float = pet.pace
		# The legs follow the ground that is really covered. Held up by a wall or somebody's back it stands and looks for a
		# way, and past a tight corner it goes slowly. It never runs on the spot.
		node.speed = pace if aloft or pet.real > pace * .6 and pet.stuck < .15 else minf(pace, pet.real * 1.2) if pet.real > .12 else 0.0
		node.position = node.position.move_toward(goal, pace * dt)
		var here_ := node.position.distance_to(goal)
		if jumping(pet):
			fly(pet, dt)
		if here_ < (.30 if pet.course and pet.path.size() > 1 else .16 if pet.path.size() > 1 or pet.goal.is_empty() else .05 if pet.goal.get("on", false) else .16):
			pet.path.remove_at(0)
			pet.progress = INF
			if pet.path.is_empty():
				if !pet.toy.is_empty():
					pet.toy.left = rng.randf_range(4, 8)
					node.speed = 0.0
					pet.rush = false
				elif pet.laps > 0:
					lap(pet)
				elif pet.course:
					# Well done! A bow for the audience, and then home.
					pet.course = false
					pet.eager = 0
					pet.rush = false
					node.speed = 0.0
					node.position.y = .035
					node.pose = "sit" if pet.cat else "bow"
					node.joy = 2.5
					node.greet = 2.0
					pet.called = maxi(1, pet.called)
					pet.wait = 2.4
				elif pet.goal.is_empty():
					if den(pet).is_empty():
						pet.called = 0
					settle(pet)
				else:
					pet.called = 0
					enjoy(pet)


# Who goes first when two meet: those in a hurry, then the ones who came here first.
func rank(pet: Dictionary) -> int:
	return (0 if pet.rush else 100000) + pet.id * 2 + pet.twin


# Sitting in the only gap, with somebody waiting to get through: up, and a few steps away.
func make_way(pet: Dictionary, firm := false) -> void:
	# A game they started themselves moves somewhere else when somebody has to get through. One the player asked for goes on.
	if firm and pals.planted(pet) and !pet.pal.asked:
		pals.stop(pet.pal)
	if !pet.visit.is_empty() or !pet.toy.is_empty() or pals.planted(pet) or pet.abed or asleep(pet) or nursing(pet):
		return
	for reach in [3, 4, 6]:
		var cell := free_cell(pet, Vector2i(floori(pet.node.position.x), floori(pet.node.position.z)), reach)
		if !narrow.has(cell) and cell != pet.cell:
			travel(pet, cell)
			if !pet.path.is_empty():
				return


# No good way there just now. A few steps to a place that can be reached, and something else to do.
func step_aside(pet: Dictionary, here: Vector2i) -> void:
	put_away(pet)
	pet.laps = 0
	for attempt in 6:
		var cell := free_cell(pet, here, 2)
		var path := detour(pet.node, here, cell)
		if path.size() > 1 and path.size() < 6:
			travel(pet, cell)
			if !pet.path.is_empty():
				pet.path = PackedVector2Array(path.slice(1))
			return
	pet.path = PackedVector2Array()
	pet.goal = {}
	if !held.has(here) or held[here] == pet.node:
		reserve(pet, here)
	settle(pet)


# Round the others. still: only round those who stay where they are, for a walk that has not begun yet.
func detour(node: Node3D, here: Vector2i, dest: Vector2i, still := false) -> Array[Vector2i]:
	var temporary: Array[Vector2i] = []
	var mine := 0.0
	for body: Array in blockers:
		if is_instance_valid(body[0]) and body[0] == node:
			mine = body[1]
	for body: Array in blockers:
		if !is_instance_valid(body[0]) or body[0] == node or still and body[2] > 0:
			continue
		var p: Vector3 = body[0].position
		var cell := Vector2i(floori(p.x), floori(p.z))
		# A big dog needs more than the next tile to get past somebody who does not move.
		var room: float = body[1] + mine if body[2] <= 0 else 0.0
		for x in range(-1, 2):
			for z in range(-1, 2):
				var c := cell + Vector2i(x, z)
				if (x or z) and Vector2(c.x + .5 - p.x, c.y + .5 - p.z).length() > room - .04:
					continue
				if c != here and c != dest and grid.is_in_boundsv(c) and !grid.is_point_solid(c):
					grid.set_point_solid(c)
					temporary.append(c)
	var path := route(here, dest)
	for cell in temporary:
		grid.set_point_solid(cell, false)
	return path
