extends SceneTree
# Everybody who comes ashore gets to their place, and everybody who leaves gets on board again: visitors, families, helpers
# and the player. Real yards at several levels, crowded with animals, and every second one furnished by somebody who likes
# to put things right where people walk. Nobody may stand still on the way, march against a wall or go through one.
# Needs no server: the states are made here from the rules. "levels=1,24" and "yards=3" for other yards.
const Residents = preload("res://views/residents.gd")
const Work = preload("res://views/work.gd")
const Bodies = preload("res://views/bodies.gd")
const Ground = preload("res://domain/ground.gd")
const Life = preload("res://domain/life.gd")
const STEP := .05
const PATIENCE := 75.0
# Legs that move while the body stands: longer than this is seen as walking into something.
const MARCH := .7
# Animals push past each other in a crowd, so they get a little longer.
const SHOVE := 1.3


class Yard:
	extends Node3D
	var residents: Node
	var work: Node
	var bodies: Node
	var s := {}


func _initialize() -> void:
	start.call_deferred()


func args(k: String, other: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.substr(k.length() + 1)
	return other


func start() -> void:
	var trips := 0
	var late := []
	var notes := []
	var slowest := 0.0
	var idle := 0
	var inside := 0
	var walked := 0.0
	var marched := 0.0
	var paws := 0.0
	var held := 0.0
	var levels := Array(args("levels", "1,4,9,16,24,33,42,50").split(",")).map(func(l): return int(l))
	for level: int in levels:
		for n in int(args("yards", "2")):
			var got: Dictionary = await yard(level, n)
			trips += got.trips
			late.append_array(got.late)
			notes.append_array(got.notes)
			slowest = maxf(slowest, got.slowest)
			idle += got.idle
			inside += got.inside
			walked += got.walked
			marched += got.marched
			paws += got.paws
			held += got.held
	print("%d walks, %d never arrived, slowest %.0f s. %.0f s of walking, %.1f s of it on the spot, %d times longer than %.1f s, %d times inside something" % [trips, late.size(), slowest, walked, marched, idle, MARCH, inside])
	print("%.0f s of animals running about, %.1f s of it on the spot" % [paws, held])
	for l: String in (late + notes).slice(0, 16):
		print("  ", l)
	if !late.is_empty() or idle or inside or marched > walked * .005 or held > paws * .01:
		printerr("ERROR: pier")
		quit(1)
		return
	print("PASS pier • %d walks, slowest %.0f s" % [trips, slowest])
	quit()


# Benches, hedges, statues and beds, as close to where people walk as the rules allow.
func furnish(plan: Dictionary, level: int, rng: RandomNumberGenerator, cleared: Variant) -> void:
	var kinds: Array = Ground.Data.CATALOG.keys().filter(func(k): return int(Ground.Data.CATALOG[k].layer) == 1 and !int(Ground.Data.CATALOG[k].walk) and Ground.Data.CATALOG[k].group != "flag" and int(Ground.Data.CATALOG[k].w) <= 3)
	kinds.sort()
	for i in 14:
		var kind: String = kinds[rng.randi() % kinds.size()]
		var around := Vector2i([rng.randi_range(-4, 3), rng.randi_range(-9, 10)][i % 2], [rng.randi_range(3, 7), rng.randi_range(0, 3)][i % 2])
		var item := Ground.nearest(plan, level, kind, around, cleared)
		plan.decor.append(item)
		if Ground.survey(plan, level, true, cleared).code != "":
			plan.decor.pop_back()


func yard(level: int, n: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = level * 100 + n
	seed(level * 100 + n)
	var game := Yard.new()
	root.add_child(game)
	game.residents = Residents.new()
	game.add_child(game.residents)
	game.work = Work.new()
	game.add_child(game.work)
	game.bodies = Bodies.new()
	game.bodies.game = game
	game.add_child(game.bodies)
	for part: Node in [game, game.residents, game.work, game.bodies]:
		part.set_process(false)
	var plan := Ground.start(level)
	var cleared: Variant = {} if n % 2 else null
	if n % 2:
		furnish(plan, level, rng, cleared)
	var list := []
	for i in mini(28, 3 + level):
		list.append({"caseNo": i + 1, "needs": [80, 80, 80, 80, 80, 80]})
	game.residents.sync(list, plan, level, false, -1, cleared, {})
	game.residents.rng.seed = level + n
	var state := {"farm": {"guests": [], "beds": []}, "family": {}, "crew": [0, 1, 2, 3].slice(0, 1 + level / 12), "jobs": [], "shifts": {}, "me": {}}
	var due := {}
	var out := {"trips": 0, "late": [], "slowest": 0.0, "notes": [], "idle": 0, "inside": 0, "walked": 0.0, "marched": 0.0, "paws": 0.0, "held": 0.0}
	var next := 1
	var steady := {}
	for tick in int(300 / STEP):
		var t := tick * STEP
		if tick % 240 == 0:
			# Somebody has been served and somebody new comes. The line moves up, like in the game.
			var line: Array = state.farm.guests.duplicate()
			if line.size() > 2 or !line.is_empty() and rng.randf() < .5:
				line.remove_at(rng.randi_range(0, line.size() - 1))
			while line.size() < 3 and rng.randf() < .75:
				line.append({"no": next, "who": next % 20, "wants": {}})
				next += 1
			state.farm = {"guests": line, "beds": []}
			if rng.randf() < .4:
				state.family = {} if !state.family.is_empty() else {"no": next + 1000, "who": rng.randi_range(0, 19), "picks": [1], "offers": []}
			game.work.update(state, plan, 0, false)
		game.work._process(STEP)
		game.residents._process(STEP)
		game.bodies.apart(STEP)
		for g: Dictionary in game.work.guests.values() + game.work.kin:
			var key: int = g.body.get_instance_id()
			var home: bool = !g.leaving and g.at == "home" and g.body.position.distance_to(g.to) < .9
			if home:
				if due.has(key):
					out.trips += 1
					out.slowest = maxf(out.slowest, t - due[key][0])
					due.erase(key)
				continue
			if !due.has(key) or due[key][1] != g.leaving:
				due[key] = [t, g.leaving, false]
			elif t - due[key][0] > PATIENCE and !due[key][2]:
				due[key][2] = true
				out.late.append("level %d yard %d: %s %s at %s, to %s" % [level, n, g.body.who, "leaving" if g.leaving else "coming", g.body.position.snapped(Vector3.ONE * .01), g.to])
		for key: int in due.keys():
			if !is_instance_id_valid(key) or instance_from_id(key).is_queued_for_deletion():
				if due[key][1]:
					out.trips += 1
					out.slowest = maxf(out.slowest, t - due[key][0])
				due.erase(key)
		# Legs that move while the body does not, and bodies inside something.
		for body: Node3D in [game.work.me] + game.work.team.values().map(func(w): return w.body) + game.work.guests.values().filter(func(g): return g.at in ["walk", "home"]).map(func(g): return g.body) + game.work.kin.filter(func(g): return g.at in ["walk", "home"]).map(func(g): return g.body):
			var key := body.get_instance_id()
			var was: Array = steady.get(key, [body.position, 0.0, false])
			var real: float = Vector2(was[0].x - body.position.x, was[0].z - body.position.z).length() / STEP
			var cell := Vector2i(floori(body.position.x), floori(body.position.z))
			if Bodies.shut(game.residents.grid, cell, true):
				out.inside += 1
				if out.inside < 3:
					out.notes.append("level %d yard %d: %s inside something at %s" % [level, n, body.who if body.get("who") else "player", body.position.snapped(Vector3.ONE * .01)])
			if body.speed < .3:
				steady[key] = [body.position, 0.0, false]
				continue
			out.walked += STEP
			if real > body.speed * .3:
				steady[key] = [body.position, 0.0, false]
				continue
			out.marched += STEP
			steady[key] = [body.position, was[1] + STEP, was[2]]
			if was[1] + STEP > MARCH and !was[2]:
				steady[key][2] = true
				out.idle += 1
				if out.idle < 4:
					out.notes.append("level %d yard %d: %s walks on the spot at %s" % [level, n, body.who if body.get("who") else "player", body.position.snapped(Vector3.ONE * .01)])
		for pet: Dictionary in game.residents.pets:
			var key: int = pet.node.get_instance_id()
			var at := Vector2(pet.node.position.x, pet.node.position.z)
			var was: Array = steady.get(key, [at, 0.0, false])
			var real: float = was[0].distance_to(at) / STEP
			steady[key] = [at, 0.0, false]
			if !pet.visit.is_empty() or pet.path.is_empty() or pet.node.speed < .3:
				continue
			out.paws += STEP
			if real > pet.node.speed * .3:
				continue
			out.held += STEP
			steady[key] = [at, was[1] + STEP, was[2]]
			if was[1] + STEP > SHOVE and !was[2]:
				steady[key][2] = true
				out.idle += 1
				if out.idle < 4:
					out.notes.append("level %d yard %d: %s runs on the spot at %s, next %s, radius %.2f (course %s, in the air %s, stuck %.1f, real %.1f, tries %d, goal %s, near %s)" % [level, n, pet.node.breed.id, at.snapped(Vector2.ONE * .01), pet.path[0], Bodies.girth(pet), pet.course, pet.get("flying", false), pet.stuck, pet.real, pet.attempts, pet.goal.get("kind", ""), game.residents.pets.filter(func(q): return q != pet and q.node.position.distance_to(pet.node.position) < 1.4).map(func(q): return "%s %s" % [q.node.breed.id, "goes" if q.path.size() else "stands"])])
		if tick % 400 == 0:
			await process_frame
	game.free()
	return out
