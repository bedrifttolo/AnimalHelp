extends RefCounted
# The playroom: tap a thing, and the animal runs over and uses it. It splashes, dives among balls, bounces, creeps through the
# tunnel, jumps, climbs and swings. Every visit is a row of small steps, and one step always ends where the next one starts.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Kit = preload("res://views/village_kit.gd")
const Fittings = preload("res://views/fittings.gd")
const Leap = preload("res://views/leap.gd")
# Model: how it is used, name, how high above it the sign floats, and who it is for.
const USE = {
	"p_pool": ["pool", "Plaskebasseng", "Splash pool", "1.0", "any"], "p_pit": ["pit", "Ballbasseng", "Ball pit", "1.0", "any"],
	"p_tunnel": ["tunnel", "Krypetunnel", "Crawl tunnel", "1.4", "any"], "p_tramp": ["tramp", "Trampoline", "Trampoline", ".95", "any"],
	"p_hurdle": ["hurdle", "Hinder", "Hurdle", "1.15", "any"], "p_weave": ["weave", "Slalåm", "Weave poles", "1.35", "any"],
	"p_snack": ["snack", "Godbitautomat", "Treat machine", "1.5", "any"], "p_hoop": ["hoop", "Hoppering", "Jump ring", "1.95", "any"],
	"p_podium": ["podium", "Seierspall", "Winners' stand", "1.0", "any"], "p_post": ["post", "Klorestolpe", "Scratching post", "1.35", "cat"],
	"p_burrow": ["bend", "Kattetunnel", "Cat tunnel", ".95", "cat"], "p_tree": ["tree", "Klatretre", "Climbing tree", "2.0", "cat"],
	"p_hammock": ["hammock", "Hengekøye", "Hammock", "1.1", "cat"], "p_stand": ["wheel", "Løpehjul", "Running wheel", "2.1", "cat"]
}
# The free lane between the things along the wall and the things on the floor.
const LANE = -.5
const COLORS = ["ee8a78", "f4c763", "7cc7bd", "b8a3dc", "9fc6e8"]
const WATER = .36
# The three beds of the climbing tree.
const TREE = [Vector3(.70, .60, -.03), Vector3(.02, 1.10, -.16), Vector3(-.66, 1.58, -.08)]
var room: Control
var plan: Array = []
var step := 0
var time := 0.0
var from := Vector3.ZERO
var where := ""
var what := ""
var inside := false
var waiting := false
var after := Callable()
var done := 0
var tried: Dictionary = {}
var big := Vector3.ONE
var beat := 0
var spin := 0.0
var jump: Dictionary = {}
var water: MeshInstance3D
var ripples: ShaderMaterial
var balls: MultiMeshInstance3D
var ball_at: PackedVector3Array = []
var ball_up: PackedVector3Array = []
var mat: MeshInstance3D
var wheel: MeshInstance3D
var dip := 0.0
var push := 0.0
# It has had its fun and is strolling back, so the signs are up again.
var homeward := false


func pet() -> Node3D:
	return room.game.actor


func things() -> Array:
	var cat: bool = room.cat()
	return Fittings.of("play", room.game.s.get("built", {})).filter(func(f): return USE.has(f[2]) and USE[f[2]][4] in ["any", "cat" if cat else "dog"])


func thing(model: String) -> Array:
	for f: Array in Fittings.of("play", room.game.s.get("built", {})):
		if f[2] == model:
			return f
	return []


func name_of(model: String) -> String:
	return Lang.say(USE[model][1], USE[model][2])


func busy() -> bool:
	return !plan.is_empty()


# The parts that move: water, balls, the mat of the trampoline and the wheel.
func dress(on: bool) -> void:
	var home: Node3D = room.game.room
	if on and !water:
		water = MeshInstance3D.new()
		var disc := PlaneMesh.new()
		disc.size = Vector2(1.84, 1.84)
		disc.subdivide_width = 26
		disc.subdivide_depth = 26
		water.mesh = round_off(disc, .92)
		ripples = ShaderMaterial.new()
		ripples.shader = preload("res://shaders/pool.gdshader")
		water.material_override = ripples
		home.add_child(water)
		balls = MultiMeshInstance3D.new()
		balls.multimesh = MultiMesh.new()
		balls.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		balls.multimesh.use_colors = true
		var one := SphereMesh.new()
		one.radius = .105
		one.height = .21
		one.radial_segments = 16
		one.rings = 8
		balls.multimesh.mesh = one
		var paint := StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = true
		paint.roughness = .38
		paint.rim_enabled = true
		paint.rim = .25
		balls.material_override = paint
		home.add_child(balls)
		mat = MeshInstance3D.new()
		mat.mesh = Kit.mesh("p_mat")
		mat.material_override = Kit.plain()
		home.add_child(mat)
		wheel = MeshInstance3D.new()
		wheel.mesh = Kit.mesh("p_wheel")
		wheel.material_override = Kit.plain()
		home.add_child(wheel)
		fill()
	if !water:
		return
	for m: Node3D in [water, balls, mat, wheel]:
		m.visible = on
	if !on:
		return
	var pool := thing("p_pool")
	water.position = pool[3] + Vector3(0, WATER * pool[5], 0)
	water.scale = Vector3(pool[5], 1, pool[5])
	balls.position = thing("p_pit")[3]
	mat.position = thing("p_tramp")[3] + Vector3(0, .445 * thing("p_tramp")[5], 0)
	mat.scale = Vector3.ONE * thing("p_tramp")[5]
	var stand := thing("p_stand")
	wheel.visible = !stand.is_empty()
	if wheel.visible:
		wheel.position = stand[3] + Vector3(0, .972, 0)


# A flat grid cut to a circle: the corners are pulled in to the edge.
func round_off(m: PlaneMesh, r: float) -> ArrayMesh:
	var a := m.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in v.size():
		var p := v[i]
		var k := maxf(absf(p.x), absf(p.z))
		var l := Vector2(p.x, p.z).length()
		if l > .0001:
			v[i] = Vector3(p.x, 0, p.z) / l * k / .92 * r
	a[Mesh.ARRAY_VERTEX] = v
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return out


func fill() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	ball_at.clear()
	# Three layers in rings, close but never quite even.
	for layer in 3:
		for ring in 5:
			var n := maxi(1, ring * 6)
			for i in n:
				var a := (i + layer * .5) * TAU / n + ring * .4
				var r := ring * .162
				ball_at.append(Vector3(cos(a) * r + dice.randf_range(-.02, .02), .13 + layer * .125 + dice.randf_range(-.02, .025), sin(a) * r + dice.randf_range(-.02, .02)))
	ball_up.resize(ball_at.size())
	balls.multimesh.instance_count = ball_at.size()
	for i in ball_at.size():
		ball_up[i] = Vector3.ZERO
		balls.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, ball_at[i]))
		balls.multimesh.set_instance_color(i, Color(COLORS[dice.randi() % COLORS.size()]))


# ---- the visits ----

# Goes to a thing and uses it. With stay it settles there and waits, for the toys that belong in the pool.
func visit(model: String, stay := false) -> void:
	var f := thing(model)
	if f.is_empty() or room.game.reduced:
		if !f.is_empty():
			cheer()
			count(model)
		return
	var first: Array = leave()
	if plan.is_empty():
		big = pet().scale
	where = model
	what = USE[model][0]
	waiting = false
	homeward = false
	after = Callable()
	plan = first
	var at: Vector3 = f[3]
	var k: float = f[5]
	match what:
		"pool":
			if room.cat():
				# Cats would rather keep their feet dry and fish with a paw.
				way(at + Vector3(-1.0, 0, 1.02))
				plan.append(["turn", atan2(1.0, -1.02) - .35])
				if !stay:
					plan.append_array([["act", "paw", .9, "dab"], ["act", "box", 2.2, "splash"], ["act", "shake", .8, ""]])
			else:
				way(at + Vector3(0, 0, 1.55))
				plan.append(["hop", at + Vector3(0, .06 * k, .06), .55, .62, "in"])
				plan.append(["turn", .35])
				if !stay:
					plan.append_array([["act", "bow", .8, "splash"], ["act", "box", 1.3, "splash"], ["act", "dig", 1.2, "splash"], ["act", "bow", .5, "splash"]])
		"pit":
			way(at + Vector3(0, 0, 1.55))
			plan.append_array([["hop", at + Vector3(0, .06 * k, .05), .60, .62, "in"], ["turn", .4], ["act", "dig", 1.3, "balls"], ["act", "roll", 1.6, "balls"], ["act", "bow", .6, "balls"], ["act", "box", 1.0, "balls"]])
		"tramp":
			way(at + Vector3(0, 0, 1.5))
			plan.append(["hop", at + Vector3(0, .445 * k, 0), .45, .60, "in"])
			plan.append(["turn", .3])
			for i in 6:
				plan.append(["bounce", at + Vector3(0, .445 * k, 0), (.34 + .07 * i) if i not in [3, 5] else .84, 0.0, 1.0 if i in [3, 5] else 0.0])
		"tunnel":
			way(at + Vector3(-1.95, 0, .75))
			plan.append_array([["run", at + Vector3(-1.80, 0, 0), 1.4], ["creep", at + Vector3(1.80, 0, 0), 1.55, (.84 * k), 1.32], ["run", at + Vector3(1.75, 0, 1.0), 1.6], ["act", "bow", .5, "glad"]])
		"bend":
			way(at + Vector3(-1.75, 0, -.70))
			plan.append_array([["run", at + Vector3(-1.62, 0, 0), 1.3], ["creep", at + Vector3(1.62, 0, 0), 1.4, .60, 1.20], ["act", "bow", .5, "glad"]])
		"hurdle":
			way(at + Vector3(1.45, 0, 0))
			plan.append_array([["run", at + Vector3(.85, 0, 0), 2.6, true], ["hop", at + Vector3(-.85, 0, 0), .62, .56, "over"], ["turn", PI / 2], ["hop", at + Vector3(.85, 0, 0), .62, .56, "over"], ["act", "bow", .5, "glad"]])
		"hoop":
			way(at + Vector3(1.05, 0, 0))
			plan.append_array([["turn", -PI / 2], ["hop", at + Vector3(-.85, 0, 0), .36, .60, "over"], ["turn", PI / 2], ["hop", at + Vector3(.95, 0, 0), .36, .60, "over"], ["act", "bow", .5, "glad"]])
		"weave":
			way(at + Vector3(2.35, 0, -.42))
			plan.append_array([["weave", at + Vector3(1.8, 0, 0), 5, .9], ["run", at + Vector3(-2.15, 0, -.45), 1.8], ["act", "bow", .6, "glad"]])
		"snack":
			way(at + Vector3(.78, 0, .92))
			plan.append_array([["turn", atan2(-.62, -.45)], ["act", "beg", 1.0, "beg"], ["treat", at + Vector3(.02, .22, .46)], ["act", "sit", .7, "glad"]])
		"podium":
			way(at + Vector3(0, 0, 1.3))
			plan.append_array([["hop", at + Vector3(0, .60 * k, .02), .42, .60, "on"], ["turn", .12], ["act", "sit", .7, ""], ["act", "paw", 1.7, "party"]])
		"post":
			way(at + Vector3(-.60, 0, .55))
			plan.append_array([["turn", atan2(.60, -.55)], ["act", "box", 2.4, "scratch"], ["act", "stretch", .9, ""]])
		"tree":
			way(at + Vector3(.75, 0, 1.25))
			for q: Vector3 in TREE:
				plan.append(["hop", at + q * k, .30, .50, "on"])
			plan.append_array([["turn", .35], ["act", "sit", .8, "glad"], ["act", "groom", 1.8, ""]])
		"hammock":
			way(at + Vector3(-.15, 0, 1.15))
			plan.append_array([["hop", at + Vector3(0, .60 * k, 0), .32, .52, "on"], ["turn", .5], ["act", "curl", 3.4, "doze"]])
		"wheel":
			way(at + Vector3(0, 0, 1.25))
			plan.append_array([["hop", at + Vector3(0, .205, 0), .30, .46, "on"], ["turn", PI / 2], ["roll", 3.4]])
	if stay:
		plan.append(["stay"])
	else:
		plan.append(["count", model])
		plan.append_array(leave_from(model))
		home_again()
	step = 0
	enter_step()


# Down from where it is, before anything else.
func leave() -> Array:
	return leave_from(where) if inside else []


func leave_from(model: String) -> Array:
	var f := thing(model)
	if f.is_empty():
		return []
	var at: Vector3 = f[3]
	match USE[model][0]:
		"pool":
			return [] if room.cat() else [["hop", at + Vector3(0, 0, 1.62), .50, .60, "out"], ["act", "shake", 1.1, "drip"]]
		"pit":
			return [["hop", at + Vector3(0, 0, 1.58), .55, .60, "out"], ["act", "shake", .8, ""]]
		"tramp":
			return [["hop", at + Vector3(0, 0, 1.55), .25, .55, "out"]]
		"podium":
			return [["hop", at + Vector3(0, 0, 1.2), .20, .50, "out"]]
		"tree":
			return [["hop", at + TREE[1] * f[5], .12, .42, "on"], ["hop", at + TREE[0] * f[5], .12, .42, "on"], ["hop", at + Vector3(.75, 0, 1.15), .15, .46, "out"]]
		"hammock":
			return [["hop", at + Vector3(-.15, 0, 1.1), .15, .46, "out"]]
		"wheel":
			return [["hop", at + Vector3(0, 0, 1.2), .12, .42, "out"]]
	return []


# Along the free lane, never through anything.
func way(to: Vector3) -> void:
	var at := pet().position
	for s: Array in plan:
		if s[0] in ["hop", "run"]:
			at = s[1]
	if absf(at.x - to.x) > .8 and (absf(at.z - LANE) > .35 or absf(to.z - LANE) > .35):
		var side := signf(to.x - at.x)
		if absf(at.z - LANE) > .3:
			plan.append(["run", Vector3(at.x + side * .35, 0, LANE), 2.3, true])
		if absf(to.z - LANE) > .3:
			plan.append(["run", Vector3(to.x - side * .35, 0, LANE), 2.8, true])
	plan.append(["run", to, 2.6])


func home_again() -> void:
	var at: Array = room.game.room.PLACES.play
	way(at[0])
	plan.append(["turn", at[1]])


# Back to the middle of the floor, and then the next thing the player asked for.
func come_home(then: Callable) -> void:
	if plan.is_empty():
		big = pet().scale
	plan = leave()
	waiting = false
	homeward = true
	home_again()
	after = then
	step = 0
	enter_step()


# Closed or changed: nothing goes on behind a window.
func away() -> void:
	if plan.is_empty():
		return
	plan = []
	waiting = false
	homeward = false
	inside = false
	where = ""
	after = Callable()
	push = 0.0
	var p := pet()
	if p and p.bones:
		p.scale = big
		p.speed = 0.0
		p.position = room.game.room.PLACES.play[0]
		p.rotation.y = room.game.room.PLACES.play[1]
		dry()


func dry() -> void:
	if pet().state.wet > 0:
		pet().state.wet = 0.0
		pet().paint()


func enter_step() -> void:
	time = 0.0
	beat = 0
	jump = {}
	from = pet().position
	spin = pet().rotation.y


func next() -> void:
	step += 1
	if step >= plan.size():
		plan = []
		homeward = false
		where = ""
		inside = false
		pet().scale = big
		pet().speed = 0.0
		pet().pose = "sit"
		dry()
		if after.is_valid():
			var go := after
			after = Callable()
			go.call()
		return
	enter_step()


func cheer() -> void:
	pet().joy = 1.0
	room.game.fx.fly("u_heart", 1, room.spot("ear"), room.spot("ear") - Vector2(randf_range(-50, 50), 110))


# Three different things, and the animal has had a really good time.
func count(model: String) -> void:
	tried[model] = true
	done = mini(3, tried.size())
	room.game.fx.play("pop" if done < 3 else "goal")
	room.game.fx.burst(room.spot("back"), Look.GOLD, 10 if done < 3 else 26)
	cheer()
	if done >= 3:
		tried = {}
		room.had_fun()


func share() -> float:
	return float(done) / 3.0


func swing(to: float, dt: float, quick := 9.0) -> float:
	var p := pet()
	var off := angle_difference(p.rotation.y, to)
	p.rotation.y += clampf(off * (1 - exp(-dt * quick)), -7.2 * dt, 7.2 * dt)
	return absf(off)


func flat(a: Vector3) -> Vector2:
	return Vector2(a.x, a.z)


# One stretch on foot. Returns true when it is there. through: the next stretch follows at once, so no braking.
func run(to: Vector3, pace: float, dt: float, through := false, pose := "stand") -> bool:
	var p := pet()
	var way_: Vector2 = flat(to - p.position)
	var left := way_.length()
	if left < (.22 if through else .045):
		if !through:
			p.speed = 0.0
		return true
	var yaw := atan2(way_.x, way_.y)
	swing(yaw, dt, 10)
	p.pose = pose
	var off := absf(angle_difference(p.rotation.y, yaw))
	var goal := (pace if through else minf(pace, left * 5 + .25)) * (1.0 - smoothstep(.5, 1.7, off))
	p.speed = move_toward(p.speed, goal, dt * 9)
	var go := way_ / left * minf(left, p.speed * dt)
	p.position += Vector3(go.x, 0, go.y)
	p.position.y = lerpf(p.position.y, to.y, 1 - exp(-dt * 12))
	return false


func tall() -> float:
	var f: Array = pet().breed.fit
	return (f[4] + f[5] * 1.35) * big.y


func move(dt: float) -> void:
	still(dt)
	if plan.is_empty():
		return
	dt = minf(dt, .045)
	time += dt
	var p := pet()
	var s: Array = plan[step]
	if s[0] != "creep":
		p.scale = p.scale.lerp(big, 1 - exp(-dt * 9))
	match s[0]:
		"run":
			if run(s[1], s[2], dt, s.size() > 3 and s[3]):
				next()
		"turn":
			p.speed = 0.0
			p.pose = "stand"
			if swing(s[1], dt, 11) < .06 or time > 1.2:
				next()
		"hop":
			hop(s, dt)
		"bounce":
			bounce(s, dt)
		"creep":
			# Ducks as low as the opening asks for, and is out of sight between the ends.
			var f := thing(where)
			var u := absf(p.position.x - f[3].x)
			var low := clampf(float(s[3]) / tall(), .42, 1.0)
			var duck := 1.0 - smoothstep(float(s[4]) + .12, float(s[4]) + .46, u)
			p.scale = big * lerpf(1.0, low, duck)
			push = duck if u < float(s[4]) else 0.0
			if int(time * 5) != int((time - dt) * 5) and u < float(s[4]):
				room.game.fx.play("leaf")
			if run(s[1], s[2], dt, true, "crouch" if duck > .3 else "stand"):
				push = 0.0
				next()
		"weave":
			var x0: float = s[1].x
			var gone := time * 1.55
			var length: float = (int(s[2]) - 1) * float(s[3])
			var x := x0 + .45 - gone
			var z: float = s[1].z - .40 * cos(PI * (x0 - x) / float(s[3]))
			var to := Vector3(x, 0, z)
			run(to, 3.0, dt, true)
			if gone > length + .8:
				next()
		"treat":
			serve(s[1], dt)
		"roll":
			p.pose = "stand"
			p.speed = lerpf(p.speed, 2.5 * smoothstep(0, .5, time) * (1 - smoothstep(float(s[1]) - .6, s[1], time)), 1 - exp(-dt * 8))
			wheel.rotation.z -= p.speed / .78 * dt
			inside = true
			if int(time * 3) != int((time - dt) * 3):
				room.game.fx.play("leaf")
			if time > float(s[1]):
				p.speed = 0.0
				cheer()
				next()
		"act":
			act(s, dt)
			if time > float(s[2]):
				next()
		"count":
			count(s[1])
			homeward = true
			next()
		"stay":
			waiting = true
			if time < .1:
				p.pose = "look"


# Crouch, up, over and down. views/leap.gd does the flying.
func hop(s: Array, dt: float) -> void:
	var p := pet()
	var to: Vector3 = s[1]
	var way_ := flat(to - from)
	if way_.length() > .12 and jump.is_empty() or jump.get("t", 1.0) < 0:
		# First it looks where it is going.
		if swing(atan2(way_.x, way_.y), dt, 14) > .30 and time < .8:
			p.speed = 0.0
			p.pose = "stand"
			return
	if jump.is_empty():
		jump = Leap.plan(p, to, s[2], .34 if s[4] == "in" and room.cat() else 0.0)
	elif way_.length() > .12 and jump.t < jump.ready:
		swing(atan2(way_.x, way_.y), dt, 14)
	var before: float = jump.t
	var said := Leap.go(p, jump, dt)
	if before < jump.ready and jump.t >= jump.ready:
		room.game.fx.play("leaf")
	if said == Leap.TOUCH:
		inside = s[4] in ["in", "on"]
		match what if s[4] in ["in", "out"] else "":
			"pool":
				splash(1.0)
			"pit":
				push = 1.0
				room.game.fx.play("pop")
			"tramp":
				dip = 1.0 if s[4] == "in" else 0.0
		if s[4] == "over":
			cheer()
			room.game.fx.play("pop")
	elif said == Leap.DONE:
		p.position = to
		next()


func bounce(s: Array, dt: float) -> void:
	var p := pet()
	if beat == 0:
		beat = 1
		dip = 1.0
	var said := Leap.bounce(p, s[1].y, s[2], time)
	if s[4] > 0 and time > Leap.PRESS:
		# A whole turn in the air.
		var u := minf(1, (time - Leap.PRESS) / (Leap.length(s[2]) - Leap.PRESS))
		p.rotation.y = spin + TAU * lerpf(u, smoothstep(0, 1, u), .25)
	if said == Leap.DONE:
		p.rotation.y = wrapf(p.rotation.y, -PI, PI)
		room.game.fx.play("pop")
		if s[4] > 0:
			cheer()
		next()


func act(s: Array, dt: float) -> void:
	var p := pet()
	p.pose = s[1]
	p.speed = 0.0
	var tick := int(time * 3.2) != int((time - dt) * 3.2)
	match s[3]:
		"splash", "dab":
			if tick:
				splash(1.0 if s[3] == "splash" else .4)
			if !room.cat():
				p.state.wet = minf(.8, p.state.wet + dt * .35)
				p.paint()
		"drip":
			room.spray("splash", room.game.actor.spot("back"), Color(.72, .92, .98, .85))
			p.state.wet = maxf(0, p.state.wet - dt * .8)
			p.paint()
		"balls":
			push = maxf(push, .75)
			if tick:
				room.game.fx.play("pop")
		"glad":
			if beat == 0:
				beat = 1
				cheer()
		"party":
			if tick:
				room.game.fx.burst(room.spot("ear") + Vector2(randf_range(-150, 150), randf_range(-90, 20)), Color(COLORS[beat % 5]), 12)
				beat += 1
				if beat == 1:
					room.game.fx.play("goal")
					cheer()
		"scratch":
			if tick:
				room.game.fx.play("leaf")
				room.spray("tufts", p.spot("mouth") + Vector3(.1, -.05, -.1), Color("e6cf9f"))
		"doze":
			if tick and beat % 4 == 0:
				room.game.fx.play("purr")
			beat += int(tick)


func splash(much: float) -> void:
	var f := thing("p_pool")
	var p := pet()
	var at: Vector3 = Vector3(p.position.x, f[3].y + WATER * f[5], p.position.z)
	if room.cat():
		at = at.lerp(Vector3(f[3].x, at.y, f[3].z), .45)
	ripples.set_shader_parameter("where", Vector2(at.x - f[3].x, at.z - f[3].z) / float(f[5]))
	push = maxf(push, much)
	for i in 2:
		room.spray("splash", at + Vector3(randf_range(-.22, .22), .02, .22), Color(.74, .93, .99, .9))
	room.game.fx.play("splash")


# A treat rolls out and is tossed in a curve to the mouth.
func serve(out: Vector3, dt: float) -> void:
	var p := pet()
	var toy: MeshInstance3D = room.toy
	p.speed = 0.0
	if beat == 0:
		beat = 1
		toy.mesh = Kit.mesh("g_biscuit")
		var a := toy.get_aabb().size
		toy.scale = Vector3.ONE * p.breed.fit[5] * p.scale.x * .75 / maxf(.01, maxf(a.x, maxf(a.y, a.z)))
		toy.rotation = Vector3.ZERO
		toy.global_position = out
		toy.visible = true
		room.game.fx.play("pop")
	var u := smoothstep(.35, .95, time)
	p.pose = "beg" if time < .9 else "sit"
	var to: Vector3 = p.spot("bite") - toy.global_basis * toy.get_aabb().get_center()
	toy.global_position = out.lerp(to, u) + Vector3(0, .30 * 4 * u * (1 - u), 0)
	toy.rotation.y += dt * 4 * (1 - u)
	if time > .95 and beat == 1:
		beat = 2
		p.bite = .5
		room.game.fx.play("crunch")
		room.spray("tufts", p.spot("bite"), Color("c98b4c"))
	if time > .98:
		toy.scale = toy.scale.lerp(Vector3.ONE * .001, 1 - exp(-dt * 16))
	if time > 1.35:
		toy.visible = false
		next()


# What moves by itself also when nobody is at it: water settles, balls roll back, the mat swings out.
func still(dt: float) -> void:
	if !water or !water.visible:
		return
	push = move_toward(push, 0.0, dt * .9)
	ripples.set_shader_parameter("power", push if what == "pool" or room.job.get("kind", "") == "romp" else 0.0)
	ripples.set_shader_parameter("pulse", room.clock)
	dip = move_toward(dip, 0.0, dt / Leap.PRESS)
	mat.position.y = thing("p_tramp")[3].y + .445 * thing("p_tramp")[5] - .085 * sin(dip * PI)
	roll_balls(dt)
	# The cloth bulges a little where somebody creeps along.
	for m: MeshInstance3D in room.game.room.fittings:
		if m.mesh == Kit.mesh("p_tunnel") or m.mesh == Kit.mesh("p_burrow"):
			var mine: bool = where != "" and thing(where).size() and m.position == thing(where)[3]
			var k: float = .9 if m.mesh == Kit.mesh("p_tunnel") else 1.0
			var u := push if mine and what in ["tunnel", "bend"] else 0.0
			m.scale = m.scale.lerp(Vector3(k, k * (1 + .045 * u * sin(room.clock * 17)), k * (1 + .045 * u * cos(room.clock * 17))), 1 - exp(-dt * 14))


func roll_balls(dt: float) -> void:
	var pit := thing("p_pit")
	var p := pet()
	var here: Vector3 = p.position - pit[3]
	var within := flat(here).length() < 1.0 and p.visible
	if !within and push <= 0 and balls.get_meta("calm", false):
		return
	var calm := true
	for i in ball_at.size():
		var home := ball_at[i]
		var to := home
		if within:
			# They make room for the body, and those on top are thrown about while it digs.
			var off := flat(home) - flat(here)
			var d := off.length()
			var room_ := clampf(.42 - here.y * .3, 0, .42)
			if d < room_:
				off = (off / maxf(d, .01)) * room_
				if off.length() + .1 > .92:
					off = off.limit_length(.8)
				to = Vector3(here.x + off.x, home.y + .06, here.z + off.y)
			if what == "pit" and push > .1 and home.y > .3:
				to.y += push * .26 * maxf(0, sin(room.clock * 9 + i * 1.7)) * (1 - smoothstep(.35, .85, d))
		var at := home + ball_up[i]
		at = at.lerp(to, 1 - exp(-dt * 11))
		var flat_ := flat(at).limit_length(.80)
		at = Vector3(flat_.x, at.y, flat_.y)
		ball_up[i] = at - home
		if ball_up[i].length() > .004:
			calm = false
		balls.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, at))
	balls.set_meta("calm", calm)


# ---- signs ----

# Where on the screen a thing can be tapped.
func badge(f: Array) -> Vector2:
	return room.game.camera.unproject_position(f[3] + Vector3(0, float(USE[f[2]][3]) * (1.0 if f[2] in ["p_burrow", "p_stand"] else f[5]), .1))


func hit(at: Vector2) -> String:
	var best := ""
	var near := 92.0
	for f: Array in things():
		var cam: Camera3D = room.game.camera
		var top: Vector2 = badge(f)
		var low := cam.unproject_position(f[3] + Vector3(0, .1, .4))
		var d: float = Geometry2D.get_closest_point_to_segment(at, top, low).distance_to(at)
		if d < near:
			near = d
			best = f[2]
	return best


func paint(on: Control) -> void:
	var wide := on.size.x
	for f: Array in things():
		var at: Vector2 = badge(f) + Vector2(0, 4 * sin(room.clock * 2.6 + f[3].x))
		if at.x < 24 or at.x > wide - 24 or room.on_panel(at):
			continue
		var fresh: bool = !tried.has(f[2])
		on.draw_circle(at + Vector2(0, 2), 21, Color(.2, .14, .1, .22))
		on.draw_circle(at, 21, Look.RIM)
		on.draw_circle(at, 18, Color("fff8e4") if fresh else Color("d9efc9"))
		on.draw_texture_rect(Look.icon("u_play" if fresh else "u_check"), Rect2(at - Vector2(13, 13), Vector2(26, 26)), false)
