extends Node3D
# Visitors and families come ashore from a small taxi boat, walk to their place and are taken home again.
# Everybody keeps to the right: ashore on one side of the path, back to the boat on the other, so nobody meets head on.
const Kit = preload("res://views/village_kit.gd")
const Village = preload("res://views/village.gd")
const Steps = preload("res://views/steps.gd")
const LAND = Vector3(-.62, .1, 10.75)
const BOARD = Vector3(-.62, .1, 9.75)
const MOORING = Vector3(-2.24, -.42, 10.6)
const FAR = Vector3(-26, -.42, 27)
# Two benches, seen from the boat itself. The bow points at the shore.
const SEATS = [Vector3(-.33, .02, -.36), Vector3(.33, .02, -.36), Vector3(-.33, .02, .64), Vector3(.33, .02, .64)]
const COMING := 5.0
const BACKING := 2.4
const GOING := 5.5
var work: Node3D
var boat := MeshInstance3D.new()
# away, in, docked or out
var state := "away"
var clock := 0.0
var turn := 0.0
var bob := 0.0


func _ready() -> void:
	add_child(boat)
	boat.mesh = Kit.mesh("taxi")
	boat.material_override = Kit.painted(false)
	boat.layers = Village.LAYER
	boat.visible = false


static func visitor(body: Node3D, to: Vector3, family: bool) -> Dictionary:
	var w := Steps.walker(body)
	w.merge({"to": to, "family": family, "leaving": false, "at": "wait", "seat": -1, "key": [], "hop": 0.0, "from": Vector3.ZERO, "pier": true, "watching": false}, true)
	return w


# Straight to where they belong, without a walk.
static func put(w: Dictionary) -> void:
	w.at = "home"
	w.road = []
	w.key = [w.leaving, w.to]
	w.body.position = w.to
	w.body.speed = 0.0
	w.body.visible = true


func run(all: Array, dt: float) -> void:
	bob += dt
	if work.reduced:
		state = "away"
		boat.visible = false
		for w: Dictionary in all:
			if w.leaving:
				w.at = "gone"
			else:
				put(w)
				idle(w, dt)
		return
	sail(all, dt)
	var line := all.filter(func(w): return w.leaving and w.at in ["walk", "home"])
	line.sort_custom(func(a, b): return a.body.position.z > b.body.position.z)
	for w: Dictionary in all:
		w.body.reduced = false
		match w.at:
			"wait":
				w.body.visible = false
				if w.leaving:
					w.at = "gone"
			"boat":
				sit(w)
			"hop":
				hop(w, dt)
			"walk", "home":
				w.body.visible = true
				walk(w, dt, line.find(w))


func sail(all: Array, dt: float) -> void:
	clock += dt
	turn = maxf(0, turn - dt)
	var aboard := all.filter(func(w): return w.at == "boat")
	match state:
		"away":
			boat.visible = false
			var new := all.filter(func(w): return w.at == "wait" and !w.leaving)
			if new.is_empty() and !all.any(func(w): return w.leaving and w.at in ["walk", "home"]):
				return
			for i in mini(SEATS.size(), new.size()):
				new[i].seat = i
				new[i].at = "boat"
				new[i].body.visible = true
			state = "in"
			clock = 0.0
			place(0)
			boat.visible = true
		"in":
			place(minf(1, clock / COMING))
			if clock >= COMING:
				state = "docked"
				clock = 0.0
				turn = .5
		"docked":
			boat.position = MOORING
			boat.rotation = Vector3.ZERO
			var ashore := aboard.filter(func(w): return !w.leaving)
			if all.any(func(w): return w.at == "hop"):
				return
			if !ashore.is_empty():
				if turn <= 0 and room_at(LAND, all):
					leap(ashore[0], LAND)
				return
			var homeward := all.filter(func(w): return w.leaving and w.at in ["walk", "home"])
			if aboard.size() < SEATS.size():
				for w: Dictionary in homeward:
					if turn <= 0 and w.body.position.distance_to(BOARD) < .4:
						var taken := aboard.map(func(o): return o.seat)
						w.seat = range(SEATS.size()).filter(func(i): return i not in taken)[0]
						leap(w, Vector3.ZERO)
						return
			var last_call: bool = homeward.is_empty() or aboard.size() == SEATS.size() or clock > 40 and !aboard.is_empty()
			if turn <= 0 and clock > 1.4 and last_call:
				state = "out"
				clock = 0.0
		"out":
			if clock < BACKING:
				# Out from the pier in reverse, turning away from the shore.
				var u := smoothstep(0, 1, clock / BACKING)
				boat.position = MOORING.lerp(MOORING + Vector3(-1.2, 0, 5.2), u)
				boat.rotation.y = PI * .5 * smoothstep(.15, 1, clock / BACKING)
			else:
				var u := minf(1, (clock - BACKING) / GOING)
				var from := MOORING + Vector3(-1.2, 0, 5.2)
				boat.position = curve(from, from + Vector3(-9, 0, 0), FAR, u * u)
				steer(from, from + Vector3(-9, 0, 0), FAR, u * u)
				if u >= 1:
					for w: Dictionary in aboard:
						w.at = "gone"
					state = "away"
	if state != "away":
		boat.position.y = MOORING.y + sin(bob * 1.6) * .025
		boat.rotation.z = sin(bob * 1.3) * .018


static func curve(a: Vector3, b: Vector3, c: Vector3, u: float) -> Vector3:
	return a.lerp(b, u).lerp(b.lerp(c, u), u)


func steer(a: Vector3, b: Vector3, c: Vector3, u: float) -> void:
	var way := (b - a).lerp(c - b, u)
	boat.rotation.y = atan2(-way.x, -way.z)


func place(u: float) -> void:
	var bend := Vector3(MOORING.x - .1, MOORING.y, FAR.z - 6)
	var t := 1 - (1 - u) * (1 - u)
	boat.position = curve(FAR, bend, MOORING, t)
	steer(FAR, bend, MOORING, t)


func seat(w: Dictionary) -> Vector3:
	return boat.transform * Vector3(SEATS[w.seat])


func sit(w: Dictionary) -> void:
	w.body.position = seat(w)
	w.body.rotation.y = boat.rotation.y + PI
	w.body.speed = 0.0
	w.body.pose = "sit"


func room_at(at: Vector3, all: Array) -> bool:
	return all.all(func(w): return w.at in ["wait", "boat", "gone"] or w.body.position.distance_to(at) > .7)


func leap(w: Dictionary, to: Vector3) -> void:
	w.at = "hop"
	w.hop = 0.0
	w.from = w.body.position
	w["land"] = to
	turn = .75
	w.body.pose = "stand"


# One long step between the boat and the pier.
func hop(w: Dictionary, dt: float) -> void:
	w.hop = minf(1, w.hop + dt / .62)
	var to: Vector3 = seat(w) if w.leaving and w.land == Vector3.ZERO else w.land
	var u := smoothstep(0, 1, w.hop)
	var way: Vector3 = to - w.from
	w.body.position = w.from.lerp(to, u) + Vector3(0, sin(u * PI) * .26 + maxf(0, .52 - absf(way.y)) * 0.0, 0)
	w.body.rotation.y = lerp_angle(w.body.rotation.y, atan2(way.x, way.z), 1 - exp(-dt * 12))
	w.body.speed = 1.0 if w.hop < 1 else 0.0
	if w.hop >= 1:
		if w.land == Vector3.ZERO:
			w.at = "boat"
		else:
			w.at = "walk"
			w.key = []
			w.last = Vector2.INF


# The way there. Ashore on the right side, out again on the other, and along the road behind those who stand in line.
static func lanes(at: Vector3, to: Vector3, leaving: bool) -> Array:
	var road := []
	if leaving:
		if at.z < 3:
			if absf(at.x) > 1.3:
				road.append(Vector2(at.x - signf(at.x) * .35, 1.36 if at.x > 0 else 1.9))
			road.append(Vector2(-.5, 2.2 if at.x > 0 else 2.5))
		road.append(Vector2(-.5, maxf(8.4, minf(at.z + .4, 9.3))))
		road.append(Vector2(BOARD.x, BOARD.z))
		return road
	if at.z > 3:
		if at.z > 9.4:
			road.append(Vector2(.42, 9.2))
		road.append(Vector2(.48, 2.7))
	if at.z > 3 or absf(at.x - to.x) > 1.6:
		road.append(Vector2(to.x - signf(to.x) * .45, 1.93))
	road.append(Vector2(to.x, to.z))
	return road


func walk(w: Dictionary, dt: float, order: int) -> void:
	var body: Node3D = w.body
	var all: Node = work.get_parent().residents
	if w.key != [w.leaving, w.to]:
		w.key = [w.leaving, w.to]
		w.at = "walk"
		w.tries = 0
		w.shun = {}
		w.back = 0.0
		w.pause = 0.0
		Steps.plan(all, w, lanes(body.position, w.to, w.leaving))
	var here := Steps.spot(body)
	if w.leaving and order >= 0:
		# In line for the boat, the first one at the edge.
		var place_ := Vector2(BOARD.x, BOARD.z - .78 * order)
		if w.road.is_empty() and here.distance_to(place_) > .16:
			Steps.plan(all, w, [place_])
		elif !w.road.is_empty():
			w.road[-1] = place_
			w.goal = place_
	if w.road.is_empty() and w.back <= 0 and w.pause <= 0:
		if w.leaving:
			arrive(w)
		elif w.at == "home" or here.distance_to(Vector2(w.to.x, w.to.z)) < .8:
			idle(w, dt)
		else:
			# No way through a moment ago. A short wait, and then a new look at it.
			w.shun = {}
			if !Steps.plan(all, w, lanes(body.position, w.to, false)):
				w.pause = 1.2
		return
	body.pose = "stand"
	var got := Steps.go(all, w, dt, 1.4 if w.family else 1.5, .08)
	body.position.y = .1 * smoothstep(7.85, 8.15, body.position.z)
	match got:
		Steps.THERE:
			arrive(w)
		Steps.LOST:
			Steps.halt(w)
			if !w.leaving and Steps.spot(body).distance_to(Vector2(w.to.x, w.to.z)) < .8:
				arrive(w)
			else:
				w.pause = 1.0


func arrive(w: Dictionary) -> void:
	w.body.speed = 0.0
	w.pace = 0.0
	if w.leaving:
		# Waits for the boat, or for the others to get on.
		w.body.rotation.y = lerp_angle(w.body.rotation.y, -PI / 2, .1)
		w.body.pose = "stand"
		return
	w.road = []
	w.at = "home"
	w.body.wave = 1.8


# At their place they look at the animals that come by.
func idle(w: Dictionary, dt: float) -> void:
	var body: Node3D = w.body
	body.speed = 0.0
	w.at = "home"
	var facing := .35 if w.family else .55
	var watch := false
	if !work.reduced:
		for pet in work.get_parent().residents.pets:
			var offset: Vector3 = pet.node.position - body.position
			if offset.length_squared() < 4.0 and offset.length_squared() > .15:
				facing = atan2(offset.x, offset.z)
				watch = true
				if !w.watching:
					body.nod = .8
					work.get_parent().residents.say_hello(pet, body.position)
				break
	w.watching = watch
	body.pose = ("welcome" if w.family else "listen") if watch else "stand"
	body.rotation.y = lerp_angle(body.rotation.y, facing, 1 - exp(-dt * 4))
