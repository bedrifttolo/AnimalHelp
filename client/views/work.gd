extends Node3D
# Everything in the shelter that changes during the day: crops, visitors, the ferry and the van.
const Person = preload("res://views/person.gd")
const Kit = preload("res://views/village_kit.gd")
const Ground = preload("res://domain/ground.gd")
const Village = preload("res://views/village.gd")
const QUEUE = [Vector3(1.4, 0, 2.6), Vector3(3.0, 0, 1.9), Vector3(4.5, 0, 2.7)]
const QUAY = Vector3(5.2, -.42, 13.0)
const Life = preload("res://domain/life.gd")
const Goods = preload("res://domain/goods.gd")
# Families looking for a friend wait on the left side of the path.
const BENCH = [Vector3(-1.9, 0, 2.9), Vector3(-2.7, 0, 2.5)]
# What stands on the map while something is happening.
const SIGHTS = {
	"storm": "ev_fence", "crows": "ev_crow", "hedgehog": "ev_hedgehog", "wallet": "ev_wallet", "leak": "ev_leak", "snowroof": "ev_snow",
	"icepath": "ev_ice", "leaves": "ev_leaves", "blossom": "ev_bouquet", "donation": "ev_van", "school": "p07", "film": "ev_camera",
	"escape": "bush", "power": "ev_fuse", "sheep": "ev_sheep", "carol": "ev_note", "eggs": "ev_egg", "music": "ev_note", "seal": "ev_seal",
	"comet": "ev_star", "box": "ev_box", "twins": "ev_box", "reporter": "ev_camera", "birthday": "g_cake", "bees": "g_honey",
	"santa": "d_xmasgifts", "rockets": "ev_star", "letters": "ev_card", "lanterns": "ev_lantern", "parade": "p07", "sevenflowers": "ev_bouquet",
	"petday": "ev_card", "tricks": "d_jack", "gleaning": "apple", "magpie": "ev_crow", "bottle": "ev_card"
}
const Hero = preload("res://views/hero.gd")
var ground: Dictionary = {}
var farm: Dictionary = {}
var crops: Array[MeshInstance3D] = []
var seen: Array = []
var feast := ""
var guests: Dictionary = {}
var ship := MeshInstance3D.new()
var van := MeshInstance3D.new()
var reduced := false
var clock := 0.0
var trip := 9.0
var docked := false
var kin: Array = []
var kin_no := 0
var builders: Dictionary = {}
var sights: Array = []
var sight_no := 0


func _ready() -> void:
	for thing: Array in [[ship, "ferry"], [van, "van"]]:
		add_child(thing[0])
		thing[0].mesh = Kit.mesh(thing[1])
		thing[0].material_override = Kit.painted(false)
		thing[0].layers = Village.LAYER
		thing[0].visible = false


static func stage(bed: Dictionary, now: float) -> int:
	var share := (now - float(bed.at)) / maxf(1, float(bed.end) - float(bed.at))
	return 3 if share >= 1 else 2 if share > .42 else 1


func bed_at(i: int) -> Vector3:
	return Ground.middle(Ground.info(ground, "f%d" % i))


func update(state: Dictionary, plan: Dictionary, now: int, still: bool) -> void:
	farm = state.get("farm", {})
	ground = plan
	feast = state.get("feast", "")
	reduced = still
	if farm.is_empty():
		return
	while crops.size() < farm.beds.size():
		var m := MeshInstance3D.new()
		add_child(m)
		m.layers = Village.LAYER
		m.material_override = Kit.plain(true)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		crops.append(m)
		seen.append("")
	grow(now)
	var here: Array = farm.guests.map(func(g): return int(g.no))
	for no: int in guests.keys():
		if no not in here:
			guests[no].leaving = true
	for g: Dictionary in farm.guests:
		if !guests.has(int(g.no)):
			var body: Node3D = Person.new()
			add_child(body)
			body.setup("p%02d" % int(g.who))
			body.celebrate(feast)
			body.reduced = reduced
			body.on_layer(Village.LAYER)
			body.position = Vector3(0, .1, 9)
			if reduced:
				body.position = QUEUE[farm.guests.find(g)]
			guests[int(g.no)] = {"body": body, "leaving": false, "to": Vector3.ZERO, "step": randf() * 5}
	for i in farm.guests.size():
		guests[int(farm.guests[i].no)].to = QUEUE[i]
	myself(state.get("me", {}))
	kinfolk(state.get("family", {}))
	happening(state.get("event", {}))
	crew(state.get("jobs", []))
	helpers(state.get("crew", [0]), state.get("jobs", []).size(), state.get("shifts", {}), now)
	var ferry: Dictionary = farm.get("ferry", {})
	docked = !ferry.is_empty() and int(ferry.leave) > now
	if !ship.visible:
		ship.position = QUAY if docked else QUAY + Vector3(26, 0, 12)
	ship.visible = !ferry.is_empty()


# The player's own character strolls about, sits down with an animal now and then, and waves when the look is new.
var me: Node3D
var mine := {"body": null, "road": [], "rest": 2.0, "friend": {}, "home": Vector2i(0, 0)}
var known_grid: AStarGrid2D


func myself(look: Dictionary) -> void:
	if !me:
		me = Hero.new()
		add_child(me)
		me.dress(look)
		me.on_layer(Village.LAYER)
		me.position = Vector3(.5, 0, 4.5)
	var grid: AStarGrid2D = get_parent().residents.grid
	if known_grid != grid:
		known_grid = grid
		mine.road = []
		mine.friend = {}
		me.speed = 0
		me.pose = "stand"
		sight_no = -1
		var here := Vector2i(floori(me.position.x), floori(me.position.z))
		if !grid.is_in_boundsv(here) or grid.is_point_solid(here):
			me.position = Vector3(.5, 0, 4.5)
	me.reduced = reduced
	me.dress(look)


func greet_me() -> void:
	if me:
		mine.road = []
		me.speed = 0.0
		me.pose = "stand"
		me.rotation.y = .5
		me.cheer = 1.4
		me.wave = 2.4
		mine.rest = 3.5


func blow() -> void:
	if me:
		greet_me()
		me.cheer = 0.0


func is_me(camera: Camera3D, at: Vector2) -> bool:
	if !me or !me.visible:
		return false
	var head := camera.unproject_position(me.position + Vector3(0, 1.5, 0))
	var feet := camera.unproject_position(me.position)
	return Rect2(Vector2(feet.x - (feet.y - head.y) * .28, head.y), Vector2((feet.y - head.y) * .56, feet.y - head.y)).has_point(at)


func stroll(w: Dictionary, dt: float) -> void:
	var me: Node3D = w.body
	if !me or !me.is_visible_in_tree() or reduced:
		return
	if w.road.is_empty():
		w.rest -= dt
		if w.rest > 0:
			return
		me.pose = "stand"
		var all: Node = get_parent().residents
		if !all.grid:
			return
		var here := Vector2i(floori(me.position.x), floori(me.position.z))
		var to: Vector2i = w.home + Vector2i(randi_range(-11, 12), randi_range(-8, 6))
		w.friend = {}
		# Two times of three to an animal, to give it some company.
		if randf() < .66 and !all.pets.is_empty():
			w.friend = all.pets[randi() % all.pets.size()]
			to = Vector2i(w.friend.cell) + Vector2i([-1, 1][randi() % 2], randi_range(0, 1))
		# On a shift most walks go to the job: the garden, the bowls, the hens.
		var places: Array = w.get("places", [])
		w.at = Vector3.INF
		if !places.is_empty() and randf() < .75:
			var it := Ground.info(ground, places[randi() % places.size()])
			w.friend = {}
			w.at = Ground.middle(it)
			to = Ground.door(it)
		w.rest = 1.0
		if !all.grid.is_in_boundsv(to) or all.grid.is_point_solid(to) or !all.grid.is_in_boundsv(here):
			return
		if all.grid.is_point_solid(here):
			here = Vector2i(0, 4)
		w.road = all.grid.get_id_path(here, to).map(func(c): return Vector2(c) + Vector2(.5, .5))
		if w.road.size() > 34:
			w.road = []
		return
	var next := Vector3(w.road[0].x, 0, w.road[0].y)
	var way := next - me.position
	way.y = 0
	me.speed = move_toward(me.speed, 1.25, 6.0 * dt)
	if way.length() < .12:
		w.road.remove_at(0)
		if w.road.is_empty():
			me.speed = 0.0
			w.rest = randf_range(4, 9)
			if w.get("at", Vector3.INF) != Vector3.INF:
				var job: Vector3 = w.at - me.position
				me.rotation.y = atan2(job.x, job.z)
				me.pose = "work" if job.length() < 3.2 else "stand"
			if !w.friend.is_empty() and is_instance_valid(w.friend.node) and w.friend.node.position.distance_to(me.position) < 2.6:
				var side: Vector3 = w.friend.node.position - me.position
				me.rotation.y = atan2(side.x, side.z)
				me.pose = "kneel"
				w.friend.node.greet = 1.6
				w.rest = randf_range(5, 8)
		return
	me.rotation.y = lerp_angle(me.rotation.y, atan2(way.x, way.z), minf(1, dt * 7))
	me.position += way.normalized() * minf(way.length(), dt * me.speed)


# The helpers a player has hired live here. Those who are not building go round to the animals.
const FACES = ["w00", "p06", "p01", "p07", "p10", "p03", "p04"]
var team: Dictionary = {}


# What each job is about, among the things on the ground.
func workplaces(job: String) -> Array:
	return ground.spots.keys().filter(func(k: String):
		match job:
			"water":
				return k.begins_with("w_tank")
			"food":
				return k.begins_with("w_dish")
			"garden":
				return k.begins_with("f")
			"barn":
				return k.begins_with("w_") and Goods.POSTS.get(k.substr(2), {}).has("gives")
			"families":
				return k == "h0"
		return false)


# Which helper was tapped, or -1.
func helper_at(camera: Camera3D, at: Vector2) -> int:
	for i: int in team:
		var body: Node3D = team[i].body
		var head := camera.unproject_position(body.position + Vector3(0, 1.5, 0))
		var feet := camera.unproject_position(body.position)
		if Rect2(Vector2(feet.x - (feet.y - head.y) * .28, head.y), Vector2((feet.y - head.y) * .56, feet.y - head.y)).has_point(at):
			return i
	return -1


func helpers(hired: Array, building: int, shifts: Dictionary, now: int) -> void:
	var grid: AStarGrid2D = get_parent().residents.grid
	var free: Array = hired.map(func(i): return int(i)).slice(building)
	for i: int in team.keys():
		if i not in free:
			team[i].body.queue_free()
			team.erase(i)
	for i: int in free:
		if !team.has(i):
			var body: Node3D = Person.new()
			add_child(body)
			body.setup(FACES[i % FACES.size()])
			body.celebrate(feast)
			body.on_layer(Village.LAYER)
			body.position = Vector3(-6.5 + i * 2.0, 0, 3.5)
			team[i] = {"body": body, "road": [], "rest": 1.0 + i * 1.7, "friend": {}, "home": Vector2i(0, 0), "grid": null}
		var w: Dictionary = team[i]
		w.body.reduced = reduced
		w.places = workplaces(Life.Data.WORKERS[i].job) if int(shifts.get(str(i), {}).get("end", 0)) > now else []
		if w.grid != grid:
			# The yard has changed: start again from a free spot.
			w.grid = grid
			w.road = []
			w.friend = {}
			w.body.speed = 0.0
			w.body.pose = "stand"
			var here := Vector2i(floori(w.body.position.x), floori(w.body.position.z))
			if !grid.is_in_boundsv(here) or grid.is_point_solid(here):
				w.body.position = Vector3(.5 + i * .4, 0, 4.5)


# Builders hammer away wherever something is being built.
func crew(jobs: Array) -> void:
	var busy: Array = jobs.map(func(j): return "h0" if int(j.id) == 0 else str(int(j.id)))
	for key: String in builders.keys():
		if key not in busy or !ground.spots.has(key):
			builders[key].queue_free()
			builders.erase(key)
	for i in busy.size():
		var key: String = busy[i]
		if !ground.spots.has(key):
			continue
		if !builders.has(key):
			var body: Node3D = Person.new()
			add_child(body)
			body.setup("w%02d" % (i % 2))
			body.celebrate(feast)
			body.on_layer(Village.LAYER)
			body.pose = "work"
			builders[key] = body
		var it := Ground.info(ground, key)
		var turn: float = deg_to_rad(it.r * 90.0)
		builders[key].reduced = reduced
		var door := Ground.door(it)
		builders[key].position = Vector3(door.x + .5, 0, door.y + .5)
		builders[key].rotation.y = turn + PI - .5


# Two grown-ups, or one with a child, come up from the pier and wait by the path.
func kinfolk(f: Dictionary) -> void:
	var no := int(f.get("no", 0))
	if no == kin_no:
		return
	kin_no = no
	for g: Dictionary in kin:
		g.leaving = true
	if no == 0:
		return
	var who := int(f.who)
	for i in 2:
		var body: Node3D = Person.new()
		add_child(body)
		var face := (who + i * 7) % 20
		while farm.guests.any(func(g): return int(g.who) == face) or i == 1 and face == who % 20:
			face = (face + 1) % 20
		body.setup(("k%02d" % (who % 5)) if i == 1 and who % 2 else "p%02d" % face)
		body.celebrate(feast)
		body.reduced = reduced
		body.on_layer(Village.LAYER)
		body.position = BENCH[i] if reduced else Vector3(-.4 * i, .1, 9)
		kin.append({"body": body, "leaving": false, "to": BENCH[i]})


# Something to find and tap, spread over open ground. The same event always looks the same.
func happening(e: Dictionary) -> void:
	var no := int(e.get("no", 0))
	if no != sight_no:
		sight_no = no
		for m: Dictionary in sights:
			m.node.queue_free()
		sights.clear()
		if no == 0:
			return
		var rng := RandomNumberGenerator.new()
		rng.seed = no * 71 + 5
		var how: String = Life.event(e.id).how
		var many := int(e.left) if how.begins_with("tap") else 1 if SIGHTS.has(e.id) else 0
		var grid: AStarGrid2D = get_parent().residents.grid
		for i in many:
			var at := Vector3(-4.5, 0, 1.5)
			var safe := at
			for attempt in 60:
				if !how.begins_with("tap"):
					break
				at = Vector3(rng.randi_range(-12, 11) + .5, 0, rng.randi_range(-8, 6) + .5)
				if e.id == "crows":
					at = Vector3(rng.randi_range(-24, -14) + .5, 0, rng.randi_range(3, 8) + .5)
				elif e.id in ["icepath", "seal"]:
					at = Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(5, 7.4))
				var cell := Vector2i(floori(at.x), floori(at.z))
				if grid.is_in_boundsv(cell) and !grid.is_point_solid(cell):
					safe = at
					if sights.all(func(m): return m.at.distance_to(at) > 2.4):
						break
			at = safe
			var node := MeshInstance3D.new()
			add_child(node)
			node.mesh = Kit.mesh(SIGHTS.get(e.id, "ev_box"))
			node.material_override = Kit.plain()
			node.layers = Village.LAYER
			node.position = at
			node.rotation.y = rng.randf_range(-.5, .6)
			node.scale = Vector3.ONE * (1.0 if String(SIGHTS.get(e.id, "")).begins_with("p") else 1.25)
			sights.append({"node": node, "at": at, "phase": rng.randf() * 6, "flying": e.id in ["bees", "comet"]})
	while sights.size() > maxi(0, int(e.get("left", 0))):
		sights.pop_back().node.queue_free()


# The tapped one goes away at once; the server only counts how many are left.
func caught(i: int) -> void:
	if i >= sights.size():
		return
	var node: Node3D = sights[i].node
	sights.remove_at(i)
	if reduced:
		node.queue_free()
		return
	var t := create_tween().set_parallel()
	t.tween_property(node, "position:y", 1.4, .35).set_ease(Tween.EASE_OUT)
	t.tween_property(node, "scale", Vector3.ZERO, .35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(node.queue_free)


# Crops change shape when they reach the next stage. Called every second.
func grow(now: int) -> void:
	for i in crops.size():
		var bed: Variant = farm.beds[i] if i < farm.beds.size() else 0
		var show := ""
		if bed is Dictionary:
			show = "c_%s_%d" % [bed.g, stage(bed, now)]
		if show != seen[i]:
			seen[i] = show
			crops[i].visible = show != ""
			if show != "":
				crops[i].mesh = Kit.mesh(show)
				if !reduced:
					crops[i].scale = Vector3(1, .3, 1)
					create_tween().tween_property(crops[i], "scale", Vector3.ONE, .45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if show != "" and ground.spots.has("f%d" % i):
			crops[i].position = bed_at(i)


func guest_head(no: int) -> Vector3:
	return guests[no].body.position + Vector3(0, 1.75, 0) if guests.has(no) else Vector3.INF


# The van leaves with a parcel along the coast road.
var garage := -4.0


func send_van(from := -4.0) -> void:
	garage = from
	trip = 0.0


# Use the two reserved paths. A straight line from the pier would cut through the yard.
func visit(g: Dictionary, dt: float, family: bool) -> bool:
	var body: Node3D = g.body
	body.reduced = reduced
	var to: Vector3 = Vector3(-.32 if family else .32, 0, 9.6) if g.leaving else g.to
	var lane := -.38 if family else .38
	var pos := body.position
	if g.leaving and absf(pos.x) > .65:
		to = Vector3(lane, 0, 2.25)
	elif !g.leaving and pos.z > 2.85:
		to = Vector3(lane, 0, 2.5)
	var way := Vector3(to.x - pos.x, 0, to.z - pos.z)
	if way.length_squared() > .0036:
		body.pose = "stand"
		var pace := 1.4 if family else 1.5
		body.speed = move_toward(body.speed, pace, dt * 7.0)
		body.position += way.limit_length(dt * body.speed if !reduced else 20.0)
		body.position.y = .1 * smoothstep(7.85, 8.15, body.position.z)
		body.rotation.y = lerp_angle(body.rotation.y, atan2(way.x, way.z), 1 - exp(-dt * 9))
	elif g.leaving:
		body.queue_free()
		return true
	else:
		if body.speed > 0 and !reduced:
			body.wave = 1.8
		body.speed = 0.0
		var facing := .35 if family else .55
		var watch := false
		if !reduced:
			for pet in get_parent().residents.pets:
				var offset: Vector3 = pet.node.position - pos
				if offset.length_squared() < 4.0 and offset.length_squared() > .15:
					facing = atan2(offset.x, offset.z)
					watch = true
					if !g.get("watching", false):
						body.nod = .8
						get_parent().residents.say_hello(pet, pos)
					break
		g.watching = watch
		body.pose = "listen" if watch else "stand"
		body.rotation.y = lerp_angle(body.rotation.y, facing, 1 - exp(-dt * 4))
	return false


func _process(dt: float) -> void:
	if !is_visible_in_tree() or farm.is_empty():
		return
	clock += dt
	mine.body = me
	stroll(mine, dt)
	for i: int in team:
		stroll(team[i], dt)
	for no: int in guests.keys():
		if visit(guests[no], dt, false):
			guests.erase(no)
	for g: Dictionary in kin.duplicate():
		if visit(g, dt, true):
			kin.erase(g)
	if !reduced:
		for m: Dictionary in sights:
			if m.flying:
				m.node.position.y = .25 + .10 * sin(clock * 2.2 + m.phase)
	if ship.visible:
		var goal := QUAY if docked else QUAY + Vector3(26, 0, 12)
		ship.position = goal if reduced else ship.position.move_toward(goal, dt * 3.2)
		ship.position.y = QUAY.y + (0.0 if reduced else sin(clock * 1.1) * .05)
		ship.rotation = Vector3(sin(clock * .9) * .015, PI / 2 if docked else -PI / 2 + .4, 0) if !reduced else Vector3(0, PI / 2, 0)
	van.visible = trip < 1 and !reduced
	if van.visible:
		trip += dt / 5.5
		van.position = Vector3(lerpf(garage, -34, trip * trip), .03 + absf(sin(clock * 22)) * .015, 2)
		van.rotation.y = PI


# Shows the result of a drag right away; the server's answer replaces it a moment later.
func preview(i: int, show: String) -> void:
	seen[i] = "…"
	crops[i].visible = show != ""
	if show != "":
		crops[i].mesh = Kit.mesh(show)
		crops[i].position = bed_at(i)
