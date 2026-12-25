extends RefCounted
# The animals play with each other. Two, three or four of them say hello, wrestle, pull a rope, roll a ball, chase each other
# or lie down close together. It happens by itself now and then, or when the player whistles for them at a thing on the island.
# Walking there is done by residents.gd like all other walking, so nobody goes through anything. When everybody has arrived the
# game takes over: a row of beats, each with what the two do and how far their noses are apart.
const Kit = preload("res://views/village_kit.gd")
const Look = preload("res://views/theme.gd")
const Life = preload("res://domain/life_data.gd")
const Leap = preload("res://views/leap.gd")
const FLOOR := .035
const MOST := 4
# seconds, what the first does, what the second does, room between the noses, what happens.
const BEATS := {
	"hello": [[1.6, "sniff", "stand", .26, ""], [1.5, "stand", "sniff", .26, "wag"], [1.4, "rub", "stand", .16, "heart"], [1.2, "sit", "sit", .10, "heart"]],
	"wrestle": [
		[.9, "bow", "stand", .40, "wag"], [.7, "bow", "bow", .34, "bark"], [1.5, "box", "box", -.38, ""], [1.9, "bow", "roll", .02, ""], [.8, "bow", "shake", .40, "wag"], [1.7, "box", "box", -.38, "bark"],
		[1.9, "roll", "bow", .02, ""], [.9, "shake", "bow", .42, "heart"]
	],
	"spar": [[1.3, "wiggle", "look", .55, ""], [1.5, "box", "box", -.34, ""], [1.6, "box", "roll", .0, ""], [1.0, "crouch", "wiggle", .40, ""], [1.5, "roll", "box", .0, ""], [1.2, "groom", "stand", .35, "wag"], [1.5, "sit", "groom", .20, "heart"]],
	"tug": [[.7, "stand", "bow", .42, "rope"], [4.6, "tug", "tug", .42, "pull"], [1.0, "tug", "tug", .42, "pull"], [2.0, "thrash", "bow", .60, "won"], [1.0, "stand", "shake", .60, "heart"]]
}
# What fits the things on the island when more than two come and there is nothing to climb on.
const BESIDE := {
	"tugrope": "tug", "balls": "ball", "launcher": "ball", "frisbeegoal": "ball", "yarn": "ball", "racetrack": "chase", "hedgemaze": "chase", "adventurefort": "chase", "agilitystart": "chase",
	"splashtower": "chase", "watersteps": "chase", "catnip": "catnip"
}
var home: Node3D
var games: Array[Dictionary] = []
var hearts: Array[Sprite3D] = []
var next_heart := 0
# Until somebody starts something by itself again.
var calm := 14.0
# The last place somebody was whistled to, and who. The next one who is asked there joins them.
var last := {"at": Vector3.INF, "ids": [], "until": 0.0}


func _init(residents: Node3D) -> void:
	home = residents


# Awake, trusting, grown out of the nest and with nothing better to do.
func eager(pet: Dictionary) -> bool:
	return pet.pal.is_empty() and !home.asleep(pet) and !home.nursing(pet) and home.trust(pet) >= 60 and pet.toy.is_empty()


func idle(pet: Dictionary) -> bool:
	return eager(pet) and pet.path.is_empty() and pet.visit.is_empty() and !pet.abed and pet.called == 0 and !pet.course


# Everybody has a few they like better than the rest, and it stays that way. Those who have played a lot are friends for good.
func liking(a: Dictionary, b: Dictionary) -> float:
	var known: Dictionary = home.friends
	var key := "%d-%d" % [mini(a.id, b.id), maxi(a.id, b.id)]
	return float(hash([mini(a.id, b.id), maxi(a.id, b.id), "pals"]) % 100) / 100.0 + minf(2, float(known.get(key, 0)) * .25) + (.35 if a.cat == b.cat else 0.0) + (3.0 if a.id == b.id else 0.0)


func partner(pet: Dictionary, reach := 9.0) -> Dictionary:
	var best := .55
	var who := {}
	for other in home.pets:
		if other == pet or !idle(other) or other.node.position.distance_to(pet.node.position) > reach:
			continue
		var much := liking(pet, other)
		if much > best:
			best = much
			who = other
	return who


# Now and then, when somebody it likes is close by.
func perhaps(pet: Dictionary) -> bool:
	if home.reduced or calm > 0 or games.size() >= (1 if home.pets.size() < 10 else 2) or !idle(pet) or home.rng.randf() > .55:
		return false
	var other := partner(pet)
	if other.is_empty():
		return false
	return begin(kind_for([pet, other]), [pet, other], Vector2i(other.cell))


func kind_for(who: Array) -> String:
	var old: bool = who.any(func(p): return p.node.elder > .5)
	var tired: bool = who.any(func(p): return float(p.data.get("life", {}).get("energy", 60)) < 40)
	if old or tired:
		return ["cuddle", "hello", "cuddle"][home.rng.randi_range(0, 2)]
	if who.size() > 2:
		return ["chase", "ball", "chase", "cuddle"][home.rng.randi_range(0, 3)]
	var cats := who.filter(func(p): return p.cat).size()
	var list: Array = {0: ["wrestle", "tug", "chase", "ball", "wrestle", "cuddle"], 1: ["hello", "cuddle", "chase", "ball", "hello"], 2: ["spar", "cuddle", "chase", "ball", "cuddle"]}[cats]
	return list[home.rng.randi_range(0, list.size() - 1)]


# ---- coming together ----

# How far the nose is ahead of the middle of the body.
static func nose(pet: Dictionary) -> float:
	var f: Array = pet.node.breed.fit
	return (f[3] + f[5]) * pet.node.size * 1.45


static func girth(pet: Dictionary) -> float:
	return .262 * pet.node.size * 1.45


func open_cell(c: Vector2i, who: Array) -> bool:
	if !home.grid.is_in_boundsv(c) or home.grid.is_point_solid(c) or home.narrow.has(c):
		return false
	return !home.held.has(c) or who.any(func(p): return home.held[c] == p.node)


# Free ground close by for as many as there are: a row of cells, with the first and the last n cells apart.
func ground(near: Vector2i, n: int, who: Array, facing := false) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	var least := INF
	for x in range(-6, 7):
		for z in range(-6, 7):
			var a := near + Vector2i(x, z)
			if absi(x) + absi(z) >= least or !open_cell(a, who):
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				var cost := absi(x) + absi(z) + (0.0 if d.x or !facing else 1.5)
				if cost >= least:
					continue
				var row: Array[Vector2i] = []
				for i in n + 1:
					if !open_cell(a + d * i, who):
						break
					row.append(a + d * i)
				if row.size() == n + 1:
					best = row
					least = cost
	return best


# An open square for three or four.
func ring(near: Vector2i, who: Array) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	var least := INF
	for x in range(-6, 7):
		for z in range(-6, 7):
			var middle := near + Vector2i(x, z)
			if absi(x) + absi(z) >= least or !range(9).all(func(i): return open_cell(middle + Vector2i(i % 3 - 1, i / 3 - 1), who)):
				continue
			least = absi(x) + absi(z)
			best.assign(([Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, -1)] if who.size() == 3 else [Vector2i(-1, 1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, -1)]).map(func(c): return middle + c))
	return best


# kind: a row of beats above, or ball, chase, cuddle, turns, catnip. asked: the player whistled for them.
func begin(kind: String, who: Array, near: Vector2i, asked := false, spot := {}) -> bool:
	if who.size() < 2 and kind not in ["turns", "catnip"] or home.reduced:
		return false
	if BEATS.has(kind) and who.size() > 2:
		kind = "chase"
	var cells: Array[Vector2i] = []
	match kind:
		"chase", "turns", "catnip":
			for pet: Dictionary in who:
				var c: Vector2i = near
				for r in 6:
					c = home.free_cell(pet, near, 2 + r / 2)
					if !c in cells:
						break
				cells.append(c)
		"cuddle":
			cells = ground(near, who.size() - 1, who, true)
		"ball":
			if who.size() == 2:
				cells = ground(near, 3, who)
				if !cells.is_empty():
					cells = [cells[0], cells[-1]]
			else:
				cells = ring(near, who)
				if cells.is_empty():
					return begin("chase", who, near, asked, spot)
		_:
			var apart := nose(who[0]) + nose(who[1]) + .3
			cells = ground(near, maxi(1, ceili(apart - .45)), who)
			if !cells.is_empty():
				cells = [cells[0], cells[-1]]
	if cells.size() < who.size():
		return false
	# Whoever is closest to one end takes it, so they do not cross.
	if who.size() == 2 and kind != "turns":
		var a: Vector3 = who[0].node.position
		var b: Vector3 = who[1].node.position
		if a.distance_to(home.world(cells[0])) + b.distance_to(home.world(cells[1])) > a.distance_to(home.world(cells[1])) + b.distance_to(home.world(cells[0])):
			cells.reverse()
	var game := {
		"kind": kind, "who": who.duplicate(), "cells": cells, "stage": "gather", "t": 0.0, "left": 42.0 if asked else 18.0, "beat": 0, "asked": asked, "spot": spot, "legs": home.rng.randi_range(3, 5),
		"prop": null, "from": 0, "to": 1, "done": {}, "again": {}, "mark": false
	}
	games.append(game)
	closest(game)
	for i in who.size():
		var pet: Dictionary = who[i]
		home.put_away(pet)
		pet.pal = game
		pet.eager = 0
		pet.laps = 0
		if pet.visit.is_empty():
			walk(pet, cells[i], asked or kind == "chase")
		else:
			home.outing.leave(pet, "pal")
			pet.visit.dest = cells[i]
	return true


# Two who would do better in each other's place change, so that nobody has to get past somebody who is there already.
func closest(game: Dictionary) -> Array:
	var moved := []
	if game.who.size() < 3 or game.cells.size() != game.who.size():
		return moved
	for i in game.who.size():
		for j in range(i + 1, game.who.size()):
			var a: Vector3 = game.who[i].node.position
			var b: Vector3 = game.who[j].node.position
			var one: Vector3 = home.world(game.cells[i])
			var two: Vector3 = home.world(game.cells[j])
			if a.distance_to(one) + b.distance_to(two) > a.distance_to(two) + b.distance_to(one) + .4:
				var c: Vector2i = game.cells[i]
				game.cells[i] = game.cells[j]
				game.cells[j] = c
				for k in [i, j]:
					if !k in moved:
						moved.append(k)
	return moved


# Off to a cell. Keeps the game, which travel() on its own knows nothing about.
func walk(pet: Dictionary, cell: Vector2i, quick: bool) -> void:
	pet.abed = false
	home.travel(pet, cell)
	pet.rush = quick
	if pet.path.is_empty():
		pet.node.pose = "stand"


# One of them has to leave. With fewer than two left the game is over.
func quit(pet: Dictionary) -> void:
	if pet.pal.is_empty():
		return
	var game: Dictionary = pet.pal
	pet.pal = {}
	if game.stage == "gather" and game.cells.size() == game.who.size():
		game.cells.remove_at(game.who.find(pet))
	game.who.erase(pet)
	if game.who.size() < (1 if game.kind in ["turns", "catnip"] else 2):
		stop(game)


func stop_all() -> void:
	for game in games.duplicate():
		stop(game)


func stop(game: Dictionary, happy := false) -> void:
	games.erase(game)
	if is_instance_valid(game.prop):
		game.prop.queue_free()
	game.prop = null
	for pet: Dictionary in game.who:
		if !is_instance_valid(pet.node):
			continue
		pet.pal = {}
		pet.rush = false
		pet.node.grip = false
		pet.node.gaze = Vector2.ZERO
		pet.node.dizzy = 0.0
		if !pet.visit.is_empty():
			continue
		pet.node.position.y = FLOOR
		if pet.path.is_empty():
			home.settle(pet)
			if happy:
				pet.node.joy = 1.6
				pet.node.pose = "sit" if game.kind != "cuddle" else "lie"
				pet.wait = home.rng.randf_range(3, 7)
	calm = maxf(calm, home.rng.randf_range(10, 26))
	if happy and game.asked and !game.mark:
		game.mark = true
		var ids := []
		for pet: Dictionary in game.who:
			if !pet.id in ids:
				ids.append(pet.id)
		home.played.emit(ids)


# Two who are on their way to the same game do not stop for each other at the end.
func mates(a: Dictionary, b: Dictionary) -> bool:
	return !a.pal.is_empty() and is_same(a.pal, b.pal) and a.pal.stage == "gather"


# Everybody else walks round those who are in the middle of it.
func planted(pet: Dictionary) -> bool:
	return !pet.pal.is_empty() and pet.pal.stage == "play" and pet.path.is_empty() and pet.pal.kind not in ["chase", "turns"]


# ---- every frame ----

func move(dt: float) -> void:
	calm -= dt
	for game in games.duplicate():
		for pet: Dictionary in game.who.duplicate():
			if !is_instance_valid(pet.node) or !pet in home.pets or home.asleep(pet) or home.nursing(pet) or pet.called > 0 or pet.course:
				quit(pet)
		if !game in games:
			continue
		game.t += dt
		game.age = game.get("age", 0.0) + dt
		if game.age > 150:
			stop(game)
		elif game.stage == "gather":
			gather(game, dt)
		else:
			play(game, dt)


func shut(at: Vector3) -> bool:
	var c := Vector2i(floori(at.x), floori(at.z))
	return !home.grid.is_in_boundsv(c) or home.grid.is_point_solid(c)


# Open ground all the way, so the last steps may go straight there.
func clear(from: Vector3, to: Vector3) -> bool:
	for i in 9:
		if shut(from.lerp(to, i / 8.0)):
			return false
	return true


# There, or so close that the last steps are part of the game.
func here(pet: Dictionary, cell: Vector2i) -> bool:
	if !pet.visit.is_empty():
		return false
	var to: Vector3 = home.world(cell)
	var far := Vector2(pet.node.position.x - to.x, pet.node.position.z - to.z).length()
	var loose: float = {"cuddle": 1.7, "chase": 3.0, "turns": 2.2, "catnip": 1.8}.get(pet.pal.kind, .95)
	if far >= .8 and far < loose and !clear(pet.node.position, to):
		return false
	if far < loose and pet.path.size() <= 2:
		pet.path = PackedVector2Array()
		pet.node.speed = 0.0
	return pet.path.is_empty() and far < loose


func gather(game: Dictionary, dt: float) -> void:
	game.left -= dt
	if game.t > game.get("sorted", 0.0):
		game.sorted = game.t + .8
		for i: int in closest(game):
			var pet: Dictionary = game.who[i]
			if pet.visit.is_empty():
				walk(pet, game.cells[i], game.asked or game.kind == "chase")
			else:
				pet.visit.dest = game.cells[i]
	var all := true
	for i in game.who.size():
		var pet: Dictionary = game.who[i]
		if here(pet, game.cells[i]):
			# The first one there looks for the others.
			pet.node.speed = 0.0
			pet.node.pose = "stand" if int(game.t + pet.id) % 5 else "look"
			face(pet, game.who[(i + 1) % game.who.size()].node.position, dt, 5)
			continue
		all = false
		if pet.path.is_empty() and pet.visit.is_empty():
			var next: float = game.again.get(pet.id * 2 + pet.twin, 0.0)
			if game.t > next:
				game.again[pet.id * 2 + pet.twin] = game.t + 1.2
				walk(pet, game.cells[i], game.asked or game.kind == "chase")
	if !all and game.kind not in BEATS and game.left > 9 and range(game.who.size()).filter(func(i): return here(game.who[i], game.cells[i])).size() >= 2:
		# Two are here already. They do not wait for ever for the last one.
		game.left = 9.0
	if all:
		start(game)
	elif game.left <= 0:
		# Whoever made it plays. The rest goes on with their own things.
		var came := range(game.who.size()).filter(func(i): return here(game.who[i], game.cells[i]))
		if game.asked and game.t < 60 and came.size() < game.who.size() and game.who.any(func(p): return p.path.size() in range(1, 7)):
			# The player called, and somebody is only a few steps away.
			game.left = 3.0
			return
		if BEATS.has(game.kind) or came.size() < (1 if game.kind in ["turns", "catnip"] else 2):
			stop(game)
			return
		var late: Array = game.who.filter(func(p): return !game.who.find(p) in came)
		for pet: Dictionary in late:
			quit(pet)
		if game in games:
			start(game)


func start(game: Dictionary) -> void:
	game.stage = "play"
	game.t = 0.0
	game.beat = 0
	game.from = home.rng.randi_range(0, 1) if game.who.size() == 2 else 0
	game.to = 1 - game.from if game.who.size() == 2 else 1
	for pet: Dictionary in game.who:
		pet.rush = false
	if game.kind == "cuddle":
		# In the order they came, so nobody has to climb over anybody.
		var way: Vector3 = home.world(game.cells[-1]) - home.world(game.cells[0])
		game.who.sort_custom(func(a, b): return a.node.position.dot(way) < b.node.position.dot(way))


func face(pet: Dictionary, at: Vector3, dt: float, quick := 8.0) -> float:
	var to: Vector3 = at - pet.node.position
	return home.outing.swing(pet.node, atan2(to.x, to.z), dt, quick)


# A few small steps, also backwards and sideways.
func shuffle(pet: Dictionary, to: Vector3, dt: float, pace := .9) -> bool:
	var node: Node3D = pet.node
	var way := Vector2(to.x - node.position.x, to.z - node.position.z)
	var left := way.length()
	if left < .02:
		node.speed = 0.0
		return true
	var go := minf(left, dt * minf(pace, left * 6 + .12))
	var by := Vector3(way.x, 0, way.y) / left * go
	if shut(node.position + by) and !shut(node.position):
		# Round the corner of whatever stands there, not through it.
		by = Vector3(signf(way.x) * go, 0, 0) if absf(way.x) > go and !shut(node.position + Vector3(signf(way.x) * go, 0, 0)) else Vector3(0, 0, signf(way.y) * go)
		if shut(node.position + by):
			node.speed = 0.0
			return true
	node.position += by
	node.speed = pace * .5 if left > .10 else 0.0
	return left < .10


func play(game: Dictionary, dt: float) -> void:
	match game.kind:
		"chase":
			chase(game, dt)
		"cuddle":
			cuddle(game, dt)
		"ball":
			ball(game, dt)
		"turns":
			turns(game, dt)
		"catnip":
			party(game, dt)
		_:
			beats(game, dt)


# Two nose to nose, one beat after another.
func beats(game: Dictionary, dt: float) -> void:
	var list: Array = BEATS[game.kind]
	if game.beat >= list.size():
		stop(game, true)
		return
	var b: Array = list[game.beat]
	var a: Dictionary = game.who[game.from]
	var c: Dictionary = game.who[game.to]
	var start: Vector3 = home.world(game.cells[game.from])
	var end: Vector3 = home.world(game.cells[game.to])
	var way := (end - start).normalized()
	var middle := (start + end) / 2
	var big: float = (a.node.size + c.node.size) * .72
	var pull := 0.0
	if b[4] == "pull":
		# Now one gives way, now the other, and at last the stronger one wins.
		pull = .10 * sin(game.t * 2.6) + .04 * sin(game.t * 7.1) - (.16 * smoothstep(0, 1, game.t) if game.beat == 2 else 0.0)
	var room := nose(a) + nose(c) + float(b[3]) * big
	var share := nose(a) / (nose(a) + nose(c))
	var ready := true
	for one: Array in [[a, middle - way * room * share, b[1], c], [c, middle + way * room * (1 - share), b[2], a]]:
		var pet: Dictionary = one[0]
		var to: Vector3 = one[1] + way * pull
		var close := shuffle(pet, to, dt, 1.1)
		# The body turns to the other one, not to the nose, so nobody twists when they come close.
		if face(pet, middle + way * room * (.5 if pet == c else -.5) * -4, dt, 9) > .5:
			close = false
		if close or game.t > .5:
			pet.node.pose = one[2]
		if !close and game.t < .9:
			ready = false
		# On the back and up on the hind legs it stays where it is.
		if one[2] in ["roll", "box"] and pet.node.speed < .5:
			pet.node.speed = 0.0
	if !ready:
		game.t = minf(game.t, .5)
	if !game.get("said", false):
		game.said = true
		mark(game, b[4], a, c)
	if b[4] in ["rope", "pull"]:
		rope(game, a, c)
	elif b[4] == "won":
		rope(game, a, {})
	elif is_instance_valid(game.prop):
		drop(game)
	if game.t > float(b[0]):
		game.t = 0.0
		game.beat += 1
		game.said = false


func mark(game: Dictionary, what: String, a: Dictionary, c: Dictionary) -> void:
	match what:
		"wag":
			a.node.joy = 1.4
			c.node.joy = 1.4
		"bark":
			c.node.joy = 1.0
			home.cue.emit("yap%d" % (1 + a.id % 2) if !a.cat else "mew1", a.node.position)
		"heart":
			a.node.joy = 1.4
			c.node.joy = 1.4
			heart((a.node.position + c.node.position) / 2 + Vector3(0, .75, 0))
			if game.kind == "hello":
				home.cue.emit("purr", a.node.position)
		"won":
			c.node.joy = 1.0


# The rope hangs between the two mouths and follows them.
func rope(game: Dictionary, a: Dictionary, c: Dictionary) -> void:
	if !is_instance_valid(game.prop):
		game.prop = prop("ring" if "ring" in home.toys else "tugknot")
	var m: MeshInstance3D = game.prop
	a.node.grip = true
	var from: Vector3 = a.node.spot("bite")
	if c.is_empty():
		m.global_position = from - m.global_basis * m.get_aabb().get_center()
		m.rotation = Vector3(0, a.node.rotation.y + PI / 2, sin(game.t * 11) * .2)
		m.scale = Vector3.ONE * .30
		return
	c.node.grip = true
	var to: Vector3 = c.node.spot("bite")
	var box := m.get_aabb()
	var along := box.get_longest_axis()
	var way := to - from
	var turn := Basis(Quaternion(along, way.normalized()))
	var length := (way.length() + .06) / box.get_longest_axis_size()
	var thick := .30
	m.basis = turn * Basis.from_scale(Vector3(length if along.x else thick, length if along.y else thick, length if along.z else thick))
	m.global_position = (from + to) / 2 - m.global_basis * box.get_center()


func prop(kind: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	home.add_child(m)
	m.mesh = Kit.mesh("y_" + kind)
	m.material_override = Kit.plain()
	m.scale = Vector3.ONE * .30
	return m


func drop(game: Dictionary) -> void:
	for pet: Dictionary in game.who:
		pet.node.grip = false
	var m: MeshInstance3D = game.prop
	game.prop = null
	if !is_instance_valid(m):
		return
	var t := home.create_tween()
	t.tween_property(m, "scale", Vector3.ZERO, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(m.queue_free)


# From one to the next. Whoever has it aims, bats it away, and the next one is ready for it.
func ball(game: Dictionary, dt: float) -> void:
	var n: int = game.who.size()
	if !is_instance_valid(game.prop):
		var own: Array = home.toys.filter(func(k): return k in ["bellball", "football", "moonball", "confettiball", "tennis"])
		game.prop = prop(own[home.rng.randi_range(0, own.size() - 1)] if !own.is_empty() else "tennis")
		var box: AABB = game.prop.get_aabb()
		game.prop.scale = Vector3.ONE * clampf(.24 / maxf(.01, box.get_longest_axis_size()), .1, 1.4)
		game.from = 0
		game.to = 1
	var m: MeshInstance3D = game.prop
	var radius: float = m.get_aabb().size.y * m.scale.y * .5
	var a: Dictionary = game.who[game.from % n]
	var c: Dictionary = game.who[game.to % n]
	for i in n:
		var pet: Dictionary = game.who[i]
		var to: Vector3 = home.world(game.cells[i])
		var there := shuffle(pet, to, dt)
		face(pet, m.position if pet != a else c.node.position, dt, 9)
		if pet != a and pet != c and there:
			pet.node.pose = "bow" if int(game.t * 2 + i) % 3 == 0 else "stand"
	var ahead := func(pet: Dictionary, far: float) -> Vector3:
		return pet.node.position + Vector3(sin(pet.node.rotation.y), 0, cos(pet.node.rotation.y)) * nose(pet) * far
	var t: float = game.t
	if t < .95:
		# Aims, with the bottom in the air, and then the paw comes.
		var spot: Vector3 = ahead.call(a, 1.02)
		m.position = m.position.lerp(Vector3(spot.x, FLOOR + radius, spot.z), 1 - exp(-dt * 14)) if game.beat > 0 or t > .1 else Vector3(spot.x, FLOOR + radius, spot.z)
		a.node.pose = "wiggle" if t < .55 else "box"
		c.node.pose = "bow" if t < .6 else "crouch"
		game.start = m.position
	else:
		var u := minf(1, (t - .95) / .62)
		var to: Vector3 = ahead.call(c, 1.02)
		var from: Vector3 = game.get("start", m.position)
		var go := Vector3(to.x, 0, to.z) - Vector3(from.x, 0, from.z)
		var hop := .34 * 4 * u * (1 - u) * float(game.beat % 3 == 2) + .10 * absf(sin(u * PI * 2)) * (1 - u)
		var p := from.lerp(to, u)
		m.position = Vector3(p.x, FLOOR + radius + hop, p.z)
		if go.length() > .01:
			m.global_rotate(Vector3.UP.cross(go.normalized()).normalized(), go.length() / .62 * dt / maxf(.03, radius))
		a.node.pose = "stand" if u < .5 else "bow"
		c.node.pose = "wiggle"
		if u >= 1:
			game.t = 0.0
			game.beat += 1
			c.node.joy = 1.0
			if game.beat % 2:
				home.cue.emit("squeak", m.position)
			game.from = game.to % n
			game.to = (game.from + 1) % n if n < 4 or game.beat % 2 else (game.from + 2) % n
			if game.beat >= 7 + n:
				heart(m.position + Vector3(0, .8, 0))
				drop(game)
				stop(game, true)


# The first one runs ahead, stops, bows and waits until the others are nearly there. Then off again.
func chase(game: Dictionary, dt: float) -> void:
	var lead: Dictionary = game.who[game.from % game.who.size()]
	if game.beat >= game.legs:
		# Out of breath: they tumble about where they are.
		var pair: Array = game.who.slice(0, 2)
		var asked: bool = game.asked
		var all: Array = game.who.duplicate()
		var near := Vector2i(lead.cell)
		stop(game, all.size() > 2 or !asked)
		if all.size() == 2:
			var cats := pair.filter(func(p): return p.cat).size()
			if !begin("wrestle" if cats == 0 else "spar" if cats == 2 else "hello", pair, near, asked) and asked:
				home.played.emit([pair[0].id, pair[1].id])
		return
	if game.get("run", -1) != game.beat:
		game.run = game.beat
		game.t = 0.0
		var here_: Vector2i = lead.cell
		var dest: Vector2i = home.free_cell(lead, game.cells[0], 5)
		for i in 5:
			if Vector2(dest - here_).length() >= 3:
				break
			dest = home.free_cell(lead, game.cells[0], 6)
		walk(lead, dest, true)
		lead.node.joy = 1.2
		var no := 0
		for pet: Dictionary in game.who:
			if pet == lead:
				continue
			walk(pet, home.free_cell(pet, dest, 2), true)
			# A head start, or it would be over at once.
			pet.hold = .35 + .3 * no
			no += 1
		if game.beat % 2 == 0:
			home.cue.emit("yap%d" % (1 + lead.id % 2) if !lead.cat else "mew1", lead.node.position)
		return
	var closest := INF
	var nearest: Dictionary = {}
	for pet: Dictionary in game.who:
		if pet == lead:
			continue
		var d: float = pet.node.position.distance_to(lead.node.position)
		if d < closest:
			closest = d
			nearest = pet
		if pet.path.is_empty():
			pet.node.speed = 0.0
			pet.node.pose = "bow" if game.t < 6 else "stand"
			face(pet, lead.node.position, dt, 9)
	if lead.path.is_empty():
		lead.node.speed = 0.0
		lead.node.pose = "bow"
		face(lead, nearest.node.position, dt, 9)
		if game.get("rest", -1) != game.beat:
			game.rest = game.beat
			game.since = game.t
		if game.t - game.since > .8 and (closest < 1.7 or nearest.path.is_empty()) or game.t > 6.5:
			game.beat += 1
			lead.node.joy = 1.0
			# Caught! Now the other one is chased.
			if closest < 1.7 and home.rng.randf() < .5:
				game.from = game.who.find(nearest)


# Close together in a row, all with their faces to the player. One licks the other behind the ear, and then they doze off.
func cuddle(game: Dictionary, dt: float) -> void:
	var n: int = game.who.size()
	var first: Vector3 = home.world(game.cells[0])
	var last: Vector3 = home.world(game.cells[-1])
	var way := (last - first).normalized()
	var middle := (first + last) / 2
	var yaw := atan2(-way.z, way.x)
	if absf(angle_difference(yaw, home.outing.VIEW)) > PI / 2:
		yaw += PI
	var wide := 0.0
	for pet: Dictionary in game.who:
		wide += girth(pet) * 2
	var at := -wide / 2
	var ready := true
	for i in n:
		var pet: Dictionary = game.who[i]
		var node: Node3D = pet.node
		at += girth(pet)
		var to := middle + way * at
		at += girth(pet)
		var close := shuffle(pet, to, dt, .7)
		if home.outing.swing(node, yaw, dt, 7) > .1 or !close:
			ready = false
		# Towards the middle of the heap.
		var side := signf((middle - to).dot(node.basis.x)) if absf((middle - to).dot(way)) > .05 else 1.0
		node.way = side
		if !ready and game.beat == 0:
			node.pose = "stand"
			continue
		match game.beat:
			0:
				node.pose = "lie"
			1:
				node.pose = "kiss" if i == game.from else "lie"
				node.gaze.x = side * (.25 if i != game.from else 0.0)
			2:
				node.pose = "kiss" if i == game.to % n else "lie"
				node.gaze.x = side * (.25 if i != game.to % n else 0.0)
			3:
				node.pose = "sleep" if i % 2 == 0 else "loaf" if pet.cat else "sleep"
				node.gaze.x = 0.0
	if !ready and game.beat == 0 and game.t < 5:
		return
	var long: float = [1.6, 3.4, 3.4, 13.0][mini(3, game.beat)]
	if game.get("start", -1.0) < 0:
		game.start = game.t
	if game.t - game.start > long:
		game.start = game.t
		game.beat += 1
		if game.beat in [1, 2, 3]:
			heart(middle + Vector3(0, .8, 0))
			if game.beat == 1:
				home.cue.emit("purr" if game.who.any(func(p): return p.cat) else "yap1", middle)
		if game.beat > 3:
			stop(game, true)
			return
	# Hearts now and then, also while they doze.
	if int(game.t / 4.0) != int((game.t - dt) / 4.0) and game.beat >= 2:
		heart(middle + Vector3(0, .75, 0))


# Around a thing on the island: those who have room use it, the others cheer and wait for their turn.
func turns(game: Dictionary, dt: float) -> void:
	var waiting := 0
	var using := 0
	for pet: Dictionary in game.who:
		var key: int = pet.id * 2 + pet.twin
		if !pet.visit.is_empty():
			game.done[key] = true
			using += 1
			continue
		if !pet.path.is_empty():
			using += 1
			continue
		pet.node.speed = 0.0
		if !game.done.has(key):
			waiting += 1
			for cell: Vector2i in home.outing.cells(pet, game.spot):
				if cell == pet.cell or !home.held.has(cell):
					walk(pet, cell, true)
					pet.goal = game.spot
					if pet.path.is_empty():
						home.enjoy(pet)
					break
			if !pet.path.is_empty() or !pet.visit.is_empty():
				continue
		face(pet, game.spot.at, dt, 6)
		var beat := int(game.t / 1.7 + pet.id * .37)
		pet.node.pose = ["sit", "bow", "stand", "sit", "beg" if !pet.cat else "sit", "bow"][beat % 6]
		if beat != int((game.t - dt) / 1.7 + pet.id * .37) and beat % 3 == 1:
			pet.node.joy = .8
	if waiting == 0 and using == 0 and game.done.size() >= game.who.size() or game.t > 50:
		var who: Array = game.who.duplicate()
		var near := Vector2i(who[0].cell)
		var asked: bool = game.asked and !game.done.is_empty()
		if who.size() < 2:
			stop(game, true)
			return
		game.mark = true
		stop(game, true)
		if asked:
			var ids := []
			for pet: Dictionary in who:
				if !pet.id in ids:
					ids.append(pet.id)
			home.played.emit(ids)
		begin(kind_for(who), who, near)


# Catnip. Cats sniff it, rub their cheeks in it, roll about with huge eyes and shoot off for no reason at all. Dogs only sneeze.
func party(game: Dictionary, dt: float) -> void:
	var over := true
	for pet: Dictionary in game.who:
		var node: Node3D = pet.node
		var t: float = game.t - (pet.id % 4) * .5
		if !pet.path.is_empty():
			over = false
			continue
		node.speed = 0.0
		if !pet.cat:
			node.pose = "sniff" if t < 2.4 else "shake" if t < 3.4 else "look"
			over = over and t > 5
			continue
		node.dizzy = move_toward(node.dizzy, 1.0 if t > 1.8 and t < 21 else 0.0, dt * .8)
		var u := fmod(maxf(0, t - 1.8), 9.6)
		if t < 1.8:
			node.pose = "sniff"
			face(pet, game.spot.get("at", node.position + Vector3(0, 0, 1)), dt, 6)
		elif t > 21:
			node.pose = "sploot" if pet.id % 2 else "sleep"
		else:
			node.pose = "rub" if u < 1.8 else "roll" if u < 5.4 else "thrash" if u < 6.0 else "wiggle" if u < 7.0 else "roll"
			if u > 7.0 and u < 7.0 + dt * 2 and game.done.get(pet.id, 0) < 2:
				# And off it goes.
				game.done[pet.id] = int(game.done.get(pet.id, 0)) + 1
				walk(pet, home.free_cell(pet, Vector2i(pet.cell), 4), true)
			if int(t * .9) != int((t - dt) * .9):
				heart(node.position + Vector3(home.rng.randf_range(-.2, .2), .7, 0), "u_heart" if int(t) % 2 else "u_star")
			if int(t / 5.0) != int((t - dt) / 5.0):
				home.cue.emit("purr", node.position)
		over = over and t > 26
	if over:
		stop(game, true)


# A small picture that floats up and is gone.
func heart(at: Vector3, picture := "u_heart") -> void:
	if home.reduced or home.wide > 26 or DisplayServer.get_name() == "headless":
		return
	if hearts.size() < 8:
		var one := Sprite3D.new()
		home.add_child(one)
		one.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		one.shaded = false
		one.no_depth_test = true
		one.render_priority = 4
		hearts.append(one)
	var s := hearts[next_heart % hearts.size()]
	next_heart += 1
	s.texture = Look.icon(picture)
	s.pixel_size = .34 / maxf(1, s.texture.get_width())
	s.visible = true
	s.position = at
	s.modulate = Color.WHITE
	s.scale = Vector3.ONE * .2
	var t := s.create_tween()
	t.set_parallel()
	t.tween_property(s, "position", at + Vector3(home.rng.randf_range(-.15, .15), .75, 0), 1.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_property(s, "scale", Vector3.ONE, .3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_property(s, "modulate:a", 0.0, .5).set_delay(1.0)
	t.chain().tween_callback(func(): s.visible = false)


# ---- the player whistles ----

# Who could come to this place, the closest first. Twins count as one.
func guests(at: Vector3, most := 5) -> Array:
	var found := []
	var list: Array = home.pets.filter(func(p): return !home.asleep(p) and !home.nursing(p) and home.trust(p) >= 60)
	list.sort_custom(func(a, b): return a.node.position.distance_squared_to(at) < b.node.position.distance_squared_to(at))
	for pet: Dictionary in list:
		if !pet.id in found:
			found.append(pet.id)
	return found.slice(0, most)


# Whistled for: one, several, or everybody who wants to (ids empty). Says how many are on their way.
func invite(at: Vector3, ids: Array) -> int:
	var clock := Time.get_ticks_msec() / 1000.0
	if ids.is_empty():
		ids = guests(at, MOST)
	elif last.at.distance_to(at) < .3 and clock < last.until:
		for id: int in last.ids:
			if !id in ids and ids.size() < MOST:
				ids.append(id)
	last = {"at": at, "ids": ids.duplicate(), "until": clock + 40.0}
	var who: Array = []
	for pet: Dictionary in home.pets:
		if pet.id in ids and who.size() < MOST and !home.asleep(pet) and !home.nursing(pet) and home.trust(pet) >= 60:
			who.append(pet)
	if who.is_empty():
		return 0
	# Those who are here already for the same thing play on with the new ones.
	for game in games.duplicate():
		if game.asked and !game.spot.is_empty() and game.spot.at.distance_to(at) < .3:
			for pet: Dictionary in game.who.duplicate():
				if !pet in who and who.size() < MOST:
					who.append(pet)
	for pet: Dictionary in who:
		quit(pet)
		pet.called = 0
		home.put_away(pet)
		pet.node.greet = 1.4
		pet.node.joy = 1.2
	var spot := {"at": at, "plans": [], "kind": "", "how": "play", "doors": []}
	for o: Dictionary in home.spots:
		if o.at.distance_to(at) < .3:
			spot = o
	var near := Vector2i(floori(at.x), floori(at.z))
	if !spot.doors.is_empty():
		near = spot.doors[0]
		for c: Vector2i in spot.doors:
			if open_cell(c, who) and home.world(c).distance_to(who[0].node.position) < home.world(near).distance_to(who[0].node.position):
				near = c
	var some: bool = spot.get("plans", []).any(func(q): return who.any(func(p): return q.plan.who in ["any", "cat" if p.cat else "dog"]))
	var kind := "turns"
	if spot.kind == "catnip":
		kind = "catnip"
	elif !some:
		kind = BESIDE.get(spot.kind, "cuddle" if spot.how in ["rest", "sleep", "sit"] else kind_for(who)) if who.size() > 1 else ""
		if kind == "tug" and who.any(func(p): return p.cat):
			kind = "ball"
	if kind != "" and (begin(kind, who, near, true, spot) or some and begin("turns", who, near, true, spot)):
		return who.size()
	# On its own, or no open ground for a game: it comes and does what the thing is for.
	for pet: Dictionary in who:
		home.visit_spot(pet, spot, near)
	return who.size()
