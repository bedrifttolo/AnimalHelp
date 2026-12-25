extends SceneTree
# Every thing the animals use on the island: a dog or a cat tries each of the plans in views/outing.gd. All of them must
# come out again on the ground, right way up and in good time. pics=1 also takes pictures: .local/outing/<thing>_<plan>_<n>.png
# only=a,b tries only those. big=1 uses the largest breeds.
const Residents = preload("res://views/residents.gd")
const Outing = preload("res://views/outing.gd")
const Ground = preload("res://domain/ground.gd")
const Kit = preload("res://views/village_kit.gd")
const Appearance = preload("res://domain/appearance.gd")
var home: Node3D
var wanted: Array = []
var trials: Array = []
var wrong := 0
var view: SubViewport
var eye: Camera3D


func _initialize() -> void:
	start.call_deferred()


func arg(name: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name + "="):
			return a.get_slice("=", 1)
	return ""


func start() -> void:
	var pics := arg("pics") != ""
	var only := arg("only").split(",", false)
	root.size = Vector2i(320, 240)
	view = SubViewport.new()
	view.size = Vector2i(420, 330)
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	eye = Camera3D.new()
	view.add_child(eye)
	Kit.light(view, eye).shadow_enabled = true
	eye.environment.background_color = Color("8fbf6a")
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.far = 200
	home = Residents.new()
	view.add_child(home)
	home.grid.region = Rect2i(-10, -10, 300, 300)
	home.grid.update()
	home.wide = 10
	var i := 0
	for list: Dictionary in [Outing.THINGS, Outing.YARDS]:
		for kind: String in list:
			if !only.is_empty() and !kind in only:
				continue
			var yard: bool = list == Outing.YARDS
			var size := Ground.size_of(kind) if yard else Vector2i(int(Ground.Data.CATALOG[kind].w), int(Ground.Data.CATALOG[kind].d))
			var turn := i % 4 if arg("turn") else 0
			var it := {"x": i % 10 * 12 + 6, "z": i / 10 * 12 + 6, "r": turn, "w": size.x, "d": size.y, "walk": !yard and int(Ground.Data.CATALOG[kind].walk) == 1, "kind": "" if yard else kind}
			i += 1
			var box := Ground.box(it)
			var doors: Array[Vector2i] = []
			if it.walk:
				doors.append(Vector2i(it.x, it.z))
			elif yard:
				var front := Ground.door(it)
				var side := Vector2i(1, 0) if turn % 2 == 0 else Vector2i(0, 1)
				doors.append_array([front, front - side, front + side])
			else:
				for x in range(box.position.x, box.end.x):
					doors.append_array([Vector2i(x, box.end.y), Vector2i(x, box.position.y - 1)])
				for z in range(box.position.y, box.end.y):
					doors.append_array([Vector2i(box.end.x, z), Vector2i(box.position.x - 1, z)])
			if !it.walk:
				for x in range(box.position.x, box.end.x):
					for z in range(box.position.y, box.end.y):
						home.grid.set_point_solid(Vector2i(x, z))
			var model := "b%02d" % int(kind) + ("_" + arg("level") if arg("level") else "") if yard else "d_" + kind
			var m := MeshInstance3D.new()
			view.add_child(m)
			m.mesh = Kit.mesh(model)
			m.material_override = Kit.plain()
			m.position = Ground.middle(it)
			m.rotation.y = turn * PI / 2
			var spot := {"at": Ground.middle(it), "kind": "house" if yard else kind, "how": "play", "on": it.walk, "who": "any", "doors": doors, "bowl": "", "model": model, "plans": home.outing.plans(kind, it.kind, it, doors)}
			if spot.plans.size() != list[kind].size():
				wrong += 1
				printerr("ERROR: outing • %s: a plan has no place to start" % kind)
			for q: Dictionary in spot.plans:
				trials.append({"name": kind, "spot": spot, "q": q, "left": 45.0, "shots": 0, "state": 0, "seen": -1, "it": it})
	var big := arg("big") != ""
	var dogs := [1, 3, 6, 9, 14, 20] if !big else [15, 42, 58, 14]
	var cats := [0, 4, 7, 10] if !big else [1, 3, 24]
	var time := 0.0
	home.set_process(false)
	var ran := 0
	while trials.any(func(t): return t.state < 2) and time < 170:
		await process_frame
		var dt := 1.0 / 30.0
		time += dt
		for t: Dictionary in trials:
			if t.state == 0 and !trials.any(func(o): return o.state == 1 and o.name == t.name):
				var cat: bool = t.q.plan.who == "cat" or t.q.plan.who == "any" and ran % 2 == 1
				var node: Node3D = preload("res://views/animal.gd").new()
				home.add_child(node)
				var breeds := preload("res://domain/breeds.gd")
				var from: Array = breeds.CATS if cat else breeds.DOGS
				node.setup(from[(cats if cat else dogs)[ran % (cats if cat else dogs).size()]], cat)
				ran += 1
				node.scale = Vector3.ONE * node.size * home.BIG
				var cell: Vector2i = t.q.cells[ran % t.q.cells.size()]
				node.position = home.world(cell)
				t.pet = {
					"id": 1000 + ran, "node": node, "cat": cat, "twin": 0, "era": 2, "abed": false, "data": {"needs": [90, 90, 90, 90, 90, 90], "traits": [50, 60, 50, 60, 50]}, "path": PackedVector2Array(), "cell": cell,
					"wait": 1.0, "stuck": 0.0, "goal": {}, "laps": 0, "toy": {}, "rush": false, "called": 0, "course": false, "eager": 0, "hold": 0.0, "attempts": 0, "visit": {}, "progress": INF
				}
				home.pets.append(t.pet)
				home.held[cell] = node
				var one: Dictionary = t.spot.duplicate()
				one.plans = [t.q]
				if !home.outing.begin(t.pet, one):
					wrong += 1
					printerr("ERROR: outing • %s %d: will not begin" % [t.name, t.q.slot])
					t.state = 2
					continue
				t.state = 1
				t.first = t.pet.visit
			elif t.state == 1:
				var pet: Dictionary = t.pet
				t.left -= dt
				home.outing.move(pet, dt)
				# Some go once more at once. One time is enough here.
				if !pet.visit.is_empty() and !is_same(pet.visit, t.first):
					pet.visit = {}
				var v: Dictionary = pet.visit
				if !v.is_empty() and v.i != t.seen and v.t > (.42 if v.steps[v.i][0] in ["leap", "hop", "sink", "bounce"] else .9) and v.i < v.exit and !v.steps[v.i][0] in ["go", "turn", "face", "duck", "splash", "den", "rest"] or !v.is_empty() and v.i != t.seen and v.steps[v.i][0] == "rest" and v.beat == 2 and v.t > -2.6:
					t.seen = v.i
					if pics and t.shots < 4:
						t.shots += 1
						wanted.append([t, "%s_%d_%d" % [t.name, t.q.slot, t.shots]])
				if v.is_empty():
					var node: Node3D = pet.node
					if absf(node.position.y - .035) > .02 or absf(node.rotation.x) > .02:
						wrong += 1
						printerr("ERROR: outing • %s %d: ends %.2f above the ground" % [t.name, t.q.slot, node.position.y])
					t.state = 2
				elif t.left < 0:
					wrong += 1
					printerr("ERROR: outing • %s %d: still busy with %s" % [t.name, t.q.slot, v.steps[v.i]])
					t.state = 2
				if t.state == 2 and !wanted.any(func(w): return w[0] == t):
					home.pets.erase(pet)
					pet.node.queue_free()
		if !wanted.is_empty():
			var w: Array = wanted.pop_front()
			var it: Dictionary = w[0].it
			var tall: float = Kit.mesh(w[0].spot.model).get_aabb().size.y
			var middle := Ground.middle(it) + Vector3(0, tall * .5 + .2, 0)
			eye.size = maxf(it.w, it.d) * .80 + tall * .8 + .7
			eye.position = middle + Vector3(9, 19, 22)
			eye.look_at(middle)
			await process_frame
			RenderingServer.force_draw()
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../.local/outing"))
			view.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/outing/%s.png" % w[1]))
	if !wrong:
		print("PASS outing • %d plans for %d things, %.0f s" % [trials.size(), i, time])
	quit(1 if wrong else 0)
