extends SceneTree
# The course in the yard: a flag, cones and a bar. Every breed is sent, one after another, with everybody else walking about
# and bodies.gd pushing them apart as in the game. All of them must go over the bar, and no paw may go through it.
# Needs no server. "yards=2" for a shorter run.
const Residents = preload("res://views/residents.gd")
const Bodies = preload("res://views/bodies.gd")
const Life = preload("res://domain/life.gd")
# The top of the red and white pole (x_jump in tools/blender/village.py).
const BAR := .295
const STEP := .05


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


func start() -> void:
	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/meet.json"))
	var around := {"toys": s.toys, "bowls": s.bowls, "built": s.built, "sites": s.sites, "now": 0}
	var yards := 6
	for a in OS.get_cmdline_user_args():
		if a.begins_with("yards="):
			yards = int(a.substr(6))
	var sent := 0
	var wrong := []
	var spent := []
	var low := 9.0
	var longest := 0.0
	for n in yards:
		var game := Yard.new()
		root.add_child(game)
		game.work = Work.new()
		game.add_child(game.work)
		var pack: Node3D = Residents.new()
		game.residents = pack
		game.add_child(pack)
		var bodies: Node = Bodies.new()
		bodies.game = game
		game.add_child(bodies)
		bodies.set_process(false)
		pack.set_process(false)
		var list := []
		for i in 12:
			list.append({"caseNo": n * 12 + i + 1, "needs": [90, 90, 90, 90, 90, 90], "traits": [50, 60, 50, 60, 50]})
		pack.sync(list, s.ground, Life.level_of(int(s.xp)), false, -1, s.cleared, around)
		pack.rng.seed = n
		if pack.course.is_empty():
			wrong.append("no course in yard %d" % n)
		for pet: Dictionary in pack.pets.duplicate():
			if pet.twin:
				continue
			pack.run_course(pet.id)
			var t := 0.0
			var top := 0.0
			var over := false
			var aloft := 0.0
			while t < 200 and !over:
				pack._process(STEP)
				bodies.apart(STEP)
				t += STEP
				if !pack.jumping(pet):
					if top > .4 and !over:
						# Down again on the far side, and not back where it came from.
						var past: float = (Vector2(pet.node.position.x, pet.node.position.z) - pack.course.jump).dot(Vector2(pack.course.along))
						over = past > .7 and pet.node.position.y < .1
						if !over:
							wrong.append("%s turned back at the bar, %.2f m past it at height %.2f" % [pet.node.breed.id, past, pet.node.position.y])
							break
						longest = maxf(longest, aloft)
					continue
				if pet.node.position.y > .1:
					aloft += STEP
				top = maxf(top, pet.node.position.y)
				pet.node.move(STEP)
				# Where each paw is as it passes over the bar.
				for paw: String in ["fpL", "fpR", "hpL", "hpR"]:
					var at: Vector3 = pet.node.bones.global_transform * pet.node.bones.get_bone_global_pose(pet.node.ids[paw]).origin
					if absf((Vector2(at.x, at.z) - pack.course.jump).dot(Vector2(pack.course.along))) < .06:
						low = minf(low, at.y)
						if at.y < BAR:
							var said := "%s: paw %s at %.2f m goes through the bar" % [pet.node.breed.id, paw, at.y]
							if said not in wrong:
								wrong.append(said)
			sent += 1
			spent.append(t)
			if !over:
				wrong.append("%s size %.2f never jumped, stands at %s" % [pet.node.breed.id, pet.node.scale.x, pet.node.position.snapped(Vector3.ONE * .1)])
		game.free()
	if longest > 1.2:
		wrong.append("somebody hung over the bar for %.1f s" % longest)
	spent.sort()
	print("%d animals sent, half of them over within %.0f s, the last after %.0f s, lowest paw over the bar %.2f m, longest leap %.1f s" % [sent, spent[spent.size() / 2], spent[-1], low, longest])
	if !wrong.is_empty():
		for w: String in wrong.slice(0, 20):
			printerr("ERROR: course • ", w)
		quit(1)
		return
	print("PASS course • %d animals over the bar" % sent)
	quit()
