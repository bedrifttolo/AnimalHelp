extends Node3D
# What happens on the ground when a tool is used: plants that are cut one by one, seeds that land and sprout, water,
# chips, leaves and snow, and old trees that come down. Nothing here counts for anything; the server decides that.
const Kit = preload("res://views/village_kit.gd")
const Village = preload("res://views/village.gd")
# These crops grow two in a row, the others three.
const BIG = ["pumpkin", "blueberry", "rosehip", "seaberry", "kale", "potato", "cloudberry", "coco", "melon", "rose"]
const SOIL = Color("8a6040")
const MOST = 220
static var sliced: Dictionary = {}
var work: Node3D
var game: Node
var still := false
# Plants on their way down or up: node, bed, kind, delay, t, at, lean.
var plants: Array = []
var after: Dictionary = {}
var bits: Array = []
var cloud := MultiMeshInstance3D.new()
# The one thing that is being worked on, lifted out of the big drawing so it can move.
var thing: Dictionary = {}
var gone: Array = []


func _ready() -> void:
	add_child(cloud)
	var ball := SphereMesh.new()
	ball.radius = .5
	ball.height = 1.0
	ball.radial_segments = 7
	ball.rings = 3
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	many.mesh = ball
	many.instance_count = MOST
	many.visible_instance_count = 0
	cloud.multimesh = many
	cloud.material_override = Kit.plain()
	cloud.layers = Village.LAYER
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The pieces move by themselves, so the box around them is set once and for all.
	cloud.custom_aabb = AABB(Vector3(-70, -2, -80), Vector3(140, 12, 110))


# ------------------------------------------------------------------------------------------- small pieces
func bit(at: Vector3, way: Vector3, color: Color, size: Vector3, life := .9, weight := 7.0, floor_ := .02) -> void:
	if still or bits.size() >= MOST:
		return
	bits.append({"at": at, "way": way, "color": color.lightened(randf_range(-.08, .14)).srgb_to_linear(), "size": size * randf_range(.75, 1.25), "life": life * randf_range(.8, 1.2), "t": 0.0, "g": weight, "low": floor_, "turn": Vector3(randf() * 6, randf() * 6, randf() * 6), "spin": Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))})


func spray(kind: String, at: Vector3, n: int, color := Color.WHITE, toward := Vector3.ZERO) -> void:
	for i in n:
		var a := randf() * TAU
		var out := Vector3(cos(a), 0, sin(a))
		match kind:
			"leaf":
				bit(at + out * .1, out * randf_range(.4, 1.1) + Vector3(0, randf_range(1.0, 2.2), 0) + toward, color, Vector3(.11, .02, .06), 1.0, 4.2)
			"soil":
				bit(at + out * .06, out * randf_range(.3, .8) + Vector3(0, randf_range(.8, 1.7), 0), SOIL, Vector3.ONE * .055, .55, 8.0, .14)
			"chip":
				bit(at, out * randf_range(.5, 1.4) + Vector3(0, randf_range(1.0, 2.4), 0) + toward, color, Vector3(.10, .035, .05), .9, 8.0)
			"stone":
				bit(at, out * randf_range(.6, 1.6) + Vector3(0, randf_range(1.2, 2.6), 0), color, Vector3.ONE * .09, .9, 9.0)
			"dust":
				bit(at + out * .25, out * randf_range(.5, 1.0) + Vector3(0, randf_range(.2, .5), 0), color, Vector3.ONE * .13, .5, .6)
			"seed":
				bit(at + out * .07, out * .12 + Vector3(0, .2, 0), color, Vector3(.045, .03, .065), .6, 8.0, .15)
			"water":
				bit(at + out * randf_range(0, .3), out * .15, Color("6cc4ea"), Vector3(.045, .11, .045), .6, 9.0, .12)
			"fall":
				# From a crown: slowly down, a little from side to side.
				bit(at + out * randf_range(0, .7) + Vector3(0, randf_range(-.3, .3), 0), out * .25, color, Vector3(.12, .025, .08), 1.7, 1.3)


# ------------------------------------------------------------------------------------------- plants
# One bed is one drawing. Here it is taken apart into its nine (or six) plants, once for each kind.
static func plants_of(name: String) -> Array:
	if sliced.has(name):
		return sliced[name]
	var from: Mesh = Kit.mesh(name)
	var arrays: Array = from.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] else PackedInt32Array(range(v.size()))
	var big: bool = name.get_slice("_", 1) in BIG
	var wide := 2 if big else 3
	var groups: Array = []
	for i in wide * 3:
		groups.append([PackedVector3Array(), PackedVector3Array(), PackedColorArray(), middle(big, i)])
	for t in range(0, index.size(), 3):
		var mid := (v[index[t]] + v[index[t + 1]] + v[index[t + 2]]) / 3.0
		var row := 0 if mid.z < -.3 else 1 if mid.z < .3 else 2
		var col: int = (0 if mid.x < (.12 if row == 1 else 0.0) else 1) if big else 0 if mid.x < -.31 else 1 if mid.x < .31 else 2
		var g: Array = groups[row * wide + col]
		for k in 3:
			g[0].append(v[index[t + k]] - g[3])
			g[1].append(n[index[t + k]])
			g[2].append(c[index[t + k]])
	var out: Array = []
	for g: Array in groups:
		if g[0].is_empty():
			continue
		var parts := []
		parts.resize(Mesh.ARRAY_MAX)
		parts[Mesh.ARRAY_VERTEX] = g[0]
		parts[Mesh.ARRAY_NORMAL] = g[1]
		parts[Mesh.ARRAY_COLOR] = g[2]
		var one := ArrayMesh.new()
		one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
		out.append([one, g[3]])
	sliced[name] = out
	return out


static func middle(big: bool, i: int) -> Vector3:
	var row := int(i / (2.0 if big else 3.0))
	return Vector3((-.45 + i % 2 * .9 + (.12 if row == 1 else 0.0)) if big else -.62 + i % 3 * .62, .14, -.6 + row * .6)


func busy(bed: int) -> bool:
	return after.has(bed)


func put(name: String, bed: int, kind: String, from: Vector3, wait: float) -> void:
	var base: Vector3 = work.bed_at(bed)
	for it: Array in plants_of(name):
		var node := MeshInstance3D.new()
		add_child(node)
		node.mesh = it[0]
		node.material_override = Kit.plain(true)
		node.layers = Village.LAYER
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position = base + it[1]
		var way: Vector3 = (node.position - from) * Vector3(1, 0, 1)
		if kind == "sprout":
			node.scale = Vector3.ONE * .001
		# It starts where the finger is and spreads from there.
		plants.append({"node": node, "bed": bed, "kind": kind, "t": -wait - minf(.32, way.length() * .17) - randf() * .03, "at": node.position, "lean": Vector3(-way.z, 0, way.x).normalized() if way.length() > .05 else Vector3.RIGHT, "hit": false, "color": Color.WHITE})


# Down it goes. What is left of the bed is bare soil.
func cut(bed: int, name: String, from: Vector3, then := "") -> void:
	if still:
		return
	clear_bed(bed)
	after[bed] = then
	put(name, bed, "cut", from, 0.0)
	if then != "":
		sow(bed, then, from, .34)


func sow(bed: int, name: String, from: Vector3, wait := 0.0) -> void:
	if still:
		return
	if wait == 0:
		clear_bed(bed)
	after[bed] = name
	put(name, bed, "sprout", from, wait)


func clear_bed(bed: int) -> void:
	for p: Dictionary in plants:
		if p.bed == bed:
			p.node.queue_free()
	plants = plants.filter(func(p): return p.bed != bed)
	after.erase(bed)


func grow(dt: float) -> void:
	if plants.is_empty():
		return
	for p: Dictionary in plants:
		p.t += dt
		if p.t < 0:
			continue
		var node: MeshInstance3D = p.node
		if p.kind == "cut":
			if !p.hit:
				p.hit = true
				spray("leaf", p.at + Vector3(0, .22, 0), 2, Color("7fb04a"))
				spray("soil", p.at, 1)
			var u: float = p.t / .62
			# A small hop as the blade goes through, then it tips over and is gathered up.
			node.position = p.at + Vector3(0, .34 * sin(minf(1, u * 1.35) * PI), 0) + Vector3(p.lean.z, 0, -p.lean.x) * u * .22
			node.basis = Basis(p.lean, 1.5 * smoothstep(0, .72, u)).scaled(Vector3.ONE * maxf(.001, 1 - smoothstep(.66, 1.0, u)))
			if u >= 1:
				node.queue_free()
				p.kind = "gone"
		elif p.kind == "sprout":
			if !p.hit:
				p.hit = true
				for i in 2:
					bit(p.at + Vector3(randf_range(-.06, .06), .85 + i * .12, randf_range(-.06, .06)), Vector3(0, -.6, 0), Color("f0d59a"), Vector3(.045, .035, .065), .42, 9.0, .02)
			var u: float = clampf((p.t - .34) / .36, 0, 1)
			if u > 0 and !p.color.is_equal_approx(Color.BLACK):
				p.color = Color.BLACK
				spray("soil", p.at, 3)
			# Up a little too far, and back.
			var big := u * (1 + 1.1 * sin(u * PI) * (1 - u) * 1.6)
			node.scale = Vector3(maxf(.001, big), maxf(.001, big * (1 + .25 * sin(u * PI))), maxf(.001, big))
	var left := {}
	for p: Dictionary in plants:
		if p.kind == "cut" or p.kind == "sprout" and p.t < .72:
			left[p.bed] = true
	for bed: int in after.keys():
		if !left.has(bed):
			# The whole bed takes over in the same picture, so nobody sees the change.
			var show: String = after[bed]
			work.settle_bed(bed, show)
			clear_bed(bed)
	plants = plants.filter(func(p): return p.kind != "gone")


# Drops on a growing bed; the plants duck a little.
func water(bed: int, from: Vector3) -> void:
	if still:
		return
	var base: Vector3 = work.bed_at(bed)
	for i in 16:
		spray("water", base + Vector3(randf_range(-.8, .8), randf_range(.9, 1.5), randf_range(-.8, .8)), 1)
	var m: MeshInstance3D = work.crops[bed]
	var t := m.create_tween()
	t.tween_property(m, "scale", Vector3(1.05, .80, 1.05), .14).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "scale", Vector3.ONE, .5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# ------------------------------------------------------------------------------------------- one big thing
# Takes a tree, a stone or a stump out of the common drawing, so it can shake and fall.
func take(name: String, at: Vector3) -> bool:
	if !thing.is_empty() and thing.where.distance_to(at) < .2:
		return true
	leave()
	var got: Dictionary = game.village.borrow(name, at)
	if got.is_empty():
		return false
	var node := MeshInstance3D.new()
	add_child(node)
	node.mesh = got.mesh
	node.material_override = got.paint
	node.layers = Village.LAYER
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.transform = got.at
	thing = {"node": node, "loan": got, "where": at, "home": got.at, "tilt": Vector2.ZERO, "speed": Vector2.ZERO, "name": name, "high": node.mesh.get_aabb().end.y * got.at.basis.y.length(), "idle": 0.0}
	return true


func leave() -> void:
	if thing.is_empty():
		return
	game.village.give_back(thing.loan)
	thing.node.queue_free()
	thing = {}


# A push from the tool: it bends away and swings back.
func nudge(way: Vector3, hard := 1.0) -> void:
	if thing.is_empty() or still:
		return
	thing.speed += Vector2(way.x, way.z).limit_length(1) * hard
	thing.idle = 0.0


# How it comes down depends on what it is.
func fell(kind: int, done: Callable) -> void:
	if thing.is_empty():
		return
	if still:
		leave()
		return
	gone.append({"it": thing, "kind": kind, "t": 0.0, "hit": false, "way": Vector3(.8, 0, .6).normalized(), "ok": done, "asked": 0.0})
	thing = {}


func big(dt: float) -> void:
	if !thing.is_empty():
		var it := thing
		it.idle += dt
		it.speed += (-it.tilt * 190 - it.speed * 9) * dt
		it.tilt += it.speed * dt
		it.node.transform = Transform3D(Basis(Vector3(0, 0, 1), -it.tilt.x) * Basis(Vector3(1, 0, 0), it.tilt.y) * it.home.basis, it.home.origin)
	for g: Dictionary in gone:
		g.t += dt
		var node: MeshInstance3D = g.it.node
		var home: Transform3D = g.it.home
		var at: Vector3 = home.origin
		if g.kind in [0, 3, 5]:
			# Wood: a crack, then over it goes, faster and faster, and a last small bounce.
			var u: float = g.t / (.62 if g.kind == 5 else .36)
			var turn := minf(1, u * u * (1.0 if u < 1 else 0.0)) if u < 1 else 1 - .07 * absf(sin((u - 1) * 5)) * maxf(0, 1.6 - u)
			var small := 1 - smoothstep(1.7, 2.3, u)
			node.transform = Transform3D(Basis(Vector3(g.way.z, 0, -g.way.x), turn * (1.48 if g.kind == 5 else .75)) * home.basis.scaled(Vector3.ONE * maxf(.001, small)), at)
			if u >= 1 and !g.hit:
				g.hit = true
				game.fx.play("fall")
				for i in 4:
					spray("dust", at + g.way * g.it.high * (.2 + i * .25) * (1.0 if g.kind == 5 else .4), 3, Color("d9c7a2"))
				spray("chip", at + g.way * g.it.high * .5 + Vector3(0, .15, 0), 9, Color("c99a62"))
		else:
			# Stone and bushes break up where they are.
			var u: float = g.t / .3
			if !g.hit:
				g.hit = true
				game.fx.play("fall")
				if g.kind == 1:
					spray("stone", at + Vector3(0, .25, 0), 22, Color("a39c8c"))
					spray("dust", at, 9, Color("cfc6b2"))
				else:
					spray("leaf", at + Vector3(0, .3, 0), 24, Color("6f9440") if g.kind == 2 else Color("a9b45a"))
			node.transform = Transform3D(home.basis.scaled(Vector3(1 + u * .25, maxf(.001, 1 - u), 1 + u * .25)), at)
		var over: float = 1.5 if g.kind == 5 else .85 if g.kind in [0, 3] else .3
		if g.t >= over:
			node.visible = false
			# If the answer was no, it is still standing there.
			if !game.sending and !game.busy:
				if !g.ok.call():
					game.village.give_back(g.it.loan)
				node.queue_free()
				g.kind = -1
	gone = gone.filter(func(g): return g.kind >= 0)


func _process(dt: float) -> void:
	dt = minf(dt, .045)
	grow(dt)
	big(dt)
	if bits.is_empty():
		cloud.multimesh.visible_instance_count = 0
		return
	var n := 0
	for b: Dictionary in bits:
		b.t += dt
		b.way.y -= b.g * dt
		b.at += b.way * dt
		if b.at.y < b.low:
			b.at.y = b.low
			b.way = Vector3(b.way.x * .4, -b.way.y * .28, b.way.z * .4)
			b.spin *= .3
		b.turn += b.spin * dt
		var k := minf(1, (b.life - b.t) / (b.life * .35))
		if k > 0:
			cloud.multimesh.set_instance_transform(n, Transform3D(Basis.from_euler(b.turn if b.g < 8.9 or b.size.y < b.size.x else Vector3.ZERO).scaled_local(b.size * k), b.at))
			cloud.multimesh.set_instance_color(n, b.color)
			n += 1
	cloud.multimesh.visible_instance_count = n
	bits = bits.filter(func(b): return b.t < b.life)
