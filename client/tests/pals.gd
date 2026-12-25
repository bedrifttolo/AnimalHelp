extends SceneTree
# Animals that play together on a full island: every game with two, three and four of them, the player's whistle at a thing,
# and what happens by itself. Nobody may get stuck, sink into the ground, stand inside a wall or keep the rope. Needs no server.
const Residents = preload("res://views/residents.gd")
const Bodies = preload("res://views/bodies.gd")
const Life = preload("res://domain/life.gd")
const STEP := .04
var wrong := []
var pack: Node3D
var bodies: Node
var said := 0


class Work:
	extends Node
	var me: Node3D
	var team := {}
	var guests := {}
	var kin := []
	var builders := {}
	var van: Node3D


class Yard:
	extends Node3D
	var residents: Node
	var work: Node


func _initialize() -> void:
	start.call_deferred()


func yard(from: int, n: int, s: Dictionary) -> void:
	var game := Yard.new()
	root.add_child(game)
	game.work = Work.new()
	game.add_child(game.work)
	pack = Residents.new()
	game.residents = pack
	game.add_child(pack)
	bodies = Bodies.new()
	bodies.game = game
	game.add_child(bodies)
	bodies.set_process(false)
	pack.set_process(false)
	var list := []
	for i in n:
		list.append({"caseNo": from + i, "needs": [90, 90, 90, 90, 90, 90], "traits": [50, 60, 50, 60, 50], "life": {"energy": 80, "food": 90, "water": 90, "temp": 90, "coat": 90, "hair": 10, "nails": 10, "wear": {}, "style": "natural"}})
	pack.sync(list, s.ground, Life.level_of(int(s.xp)), false, -1, s.cleared, {"toys": s.toys, "bowls": s.bowls, "built": s.built, "sites": s.sites, "now": 0})
	pack.rng.seed = from
	pack.played.connect(func(_ids): said += 1)


func run() -> void:
	pack._process(STEP)
	bodies.apart(STEP)
	for pet: Dictionary in pack.pets:
		if !pet.pal.is_empty() and pet.pal.stage == "play" and pet.visit.is_empty() and pet.path.is_empty():
			var at := Vector2i(floori(pet.node.position.x), floori(pet.node.position.z))
			if pet.node.position.y > .2 or pet.node.position.y < .03:
				wrong.append("%s %s: height %.2f" % [pet.pal.kind, pet.node.breed.id, pet.node.position.y])
			if pack.grid.is_point_solid(at):
				wrong.append("%s %s: stands in something" % [pet.pal.kind, pet.node.breed.id])


func start() -> void:
	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/meet.json"))
	var begun := Time.get_ticks_msec()
	yard(1, 14, s)
	var some: Array = pack.pets.filter(func(p): return !p.twin)
	var cats: Array = some.filter(func(p): return p.cat)
	var dogs: Array = some.filter(func(p): return !p.cat)
	print("%d dogs, %d cats" % [dogs.size(), cats.size()])
	for t in 40:
		run()
	pack.pals.calm = 1e9
	var ended := 0
	var slow := 0.0
	for round_: Array in [
		["wrestle", dogs.slice(0, 2)], ["spar", cats.slice(0, 2)], ["tug", dogs.slice(1, 3)], ["hello", [dogs[0], cats[0]]], ["ball", dogs.slice(2, 4)], ["ball", [dogs[0], dogs[1], cats[0]]], ["ball", dogs.slice(0, 4)],
		["chase", [dogs[0], dogs[3]]], ["chase", dogs.slice(0, 4)], ["cuddle", [cats[0], cats[1]]], ["cuddle", [dogs[0], dogs[1], cats[1], cats[0]]], ["catnip", [cats[0], cats[1], dogs[0]]]
	]:
		pack.pals.stop_all()
		for p: Dictionary in round_[1]:
			if !p.visit.is_empty():
				pack.outing.drop(p)
			p.abed = false
			p.goal = {}
		var before := said
		if !pack.pals.begin(round_[0], round_[1], Vector2i(0, 3), true):
			wrong.append("%s with %d never began" % [round_[0], round_[1].size()])
			continue
		var t := 0.0
		var played := 0.0
		while !pack.pals.games.is_empty() and t < 160:
			run()
			t += STEP
			if !pack.pals.games.is_empty() and pack.pals.games[0].stage == "play":
				played += STEP
		slow = maxf(slow, t)
		print("  %s with %d: %.0f s, %.0f s of it playing" % [round_[0], round_[1].size(), t, played])
		if t >= 160 or said == before:
			wrong.append("%s with %d: %.0f s, played %.0f s, told %d" % [round_[0], round_[1].size(), t, played, said - before])
		else:
			ended += 1
		for p: Dictionary in round_[1]:
			if p.toy.is_empty() and p.node.grip or !p.pal.is_empty() or p.node.dizzy > 0:
				wrong.append("%s: %s is not let go" % [round_[0], p.node.breed.id])
	# The whistle, at everything they can use.
	var called := 0
	var seen := {}
	for o: Dictionary in pack.spots:
		if seen.has(o.kind) or o.kind == "house" or o.bowl != "" or seen.size() >= 14:
			continue
		seen[o.kind] = true
		for p: Dictionary in some:
			p.called = 0
		var n: int = pack.pals.invite(o.at, [] if called % 2 == 0 else pack.pals.guests(o.at, 2))
		called += 1
		if n == 0:
			wrong.append("nobody came to the %s" % o.kind)
		var t := 0.0
		while !pack.pals.games.is_empty() and t < 175:
			run()
			t += STEP
		if t >= 175:
			wrong.append("%s: still at it after %.0f s (%s)" % [o.kind, t, pack.pals.games[0].kind])
	# Home in the middle of a game.
	pack.pals.begin("chase", dogs.slice(0, 3), Vector2i(0, 3), true)
	for t in 60:
		run()
	pack.call_home()
	if !pack.pals.games.is_empty():
		wrong.append("the whistle did not end the game")
	# By itself, and not all the time.
	pack.pals.calm = 0
	var alone := 0
	var busy := 0.0
	var last := 0
	for t in 4500:
		run()
		if pack.pals.games.size() > last:
			alone += 1
		last = pack.pals.games.size()
		busy += STEP * float(last > 0)
	if alone < 3:
		wrong.append("only %d games by themselves in three minutes" % alone)
	print("%d games ended well, the longest after %.0f s, whistled at %d things, %d games by themselves in 3 minutes (%.0f s), %d ms" % [ended, slow, called, alone, busy, Time.get_ticks_msec() - begun])
	if !wrong.is_empty():
		var once := {}
		for w: String in wrong:
			once[w] = int(once.get(w, 0)) + 1
		for w: String in once.keys().slice(0, 25):
			printerr("ERROR: pals • ", w, " ×", once[w])
		quit(1)
		return
	print("PASS pals")
	quit()
