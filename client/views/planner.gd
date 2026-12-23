extends Node3D
# Decorating mode. Holds a draft of the grounds; nothing counts until the server has accepted it.
const Ground = preload("res://domain/ground.gd")
const Kit = preload("res://views/village_kit.gd")
const Village = preload("res://views/village.gd")
var plan: Dictionary = {}
var level := 1
var built: Dictionary = {}
var house := 1
var stars: Dictionary = {}
var looks: Dictionary = {}
var cleared: Variant = null
# A new thing that is not paid for yet: its key, what to send and what it costs.
var fresh: Dictionary = {}
var held := ""
var undo: Array = []
var redo: Array = []
var state: Dictionary = {"code": "", "bad": {}}
var ghost := MeshInstance3D.new()
var tray := MeshInstance3D.new()
var grip := Vector2i.ZERO
var moving := false
var drag_changed := false
var active := false


func _ready() -> void:
	add_child(tray)
	add_child(ghost)
	ghost.material_override = Kit.painted(false).duplicate()
	ghost.layers = Village.LAYER
	ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tray.mesh = PlaneMesh.new()
	tray.mesh.size = Vector2.ONE
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shaders/footprint.gdshader")
	tray.material_override = paint
	visible = false


# Numbers from the server arrive as decimals; the draft keeps whole cells.
static func whole(ground: Dictionary) -> Dictionary:
	var copy := {"spots": {}, "decor": []}
	for id: String in ground.spots:
		copy.spots[id] = ground.spots[id].map(func(n): return int(n))
	for t: Array in ground.decor:
		copy.decor.append([t[0], int(t[1]), int(t[2]), int(t[3])])
	return copy


func open(ground: Dictionary, at_level: int, buildings: Dictionary) -> void:
	plan = whole(ground)
	level = at_level
	built = buildings
	undo.clear()
	redo.clear()
	held = ""
	fresh = {}
	moving = false
	visible = true
	active = true
	refresh()


func remember() -> void:
	undo.append(plan.duplicate(true))
	if undo.size() > 60:
		undo.pop_front()
	redo.clear()


func step(from: Array, to: Array) -> void:
	if from.is_empty():
		return
	to.append(plan.duplicate(true))
	plan = from.pop_back()
	held = ""
	refresh()


func take(key: String) -> void:
	held = key
	refresh()


func move_to(cell: Vector2i) -> void:
	if held == "":
		return
	var at: Array = plan.decor[int(held.substr(1))] if held.begins_with("d") else plan.spots[held]
	var i := 1 if held.begins_with("d") else 0
	if at[i] == cell.x and at[i + 1] == cell.y:
		return
	if moving and !drag_changed:
		remember()
		drag_changed = true
	at[i] = clampi(cell.x, -56, 36)
	at[i + 1] = clampi(cell.y, -62, 7)
	refresh()


func here() -> Vector2i:
	var it := Ground.info(plan, held)
	return Vector2i(it.x, it.z)


func turn() -> void:
	remember()
	var at: Array = plan.decor[int(held.substr(1))] if held.begins_with("d") else plan.spots[held]
	at[-1] = (int(at[-1]) + 1) % 4
	refresh()


func add(kind: String, around: Vector2i, turned := 0) -> void:
	remember()
	var thing := Ground.nearest(plan, level, kind, around, cleared)
	thing[3] = turned
	plan.decor.append(thing)
	held = "d%d" % (plan.decor.size() - 1)
	refresh()


# The same for something that is a present: a free place first, then the player moves it.
func gift(kind: String, action: String, around: Vector2i) -> void:
	plan.decor.append(Ground.nearest(plan, level, kind, around, cleared))
	held = "d%d" % (plan.decor.size() - 1)
	fresh = {"key": held, "act": action}
	refresh()


# Choose the place first, pay afterwards. The new thing glows until the green check is tapped.
func offer(key: String, action: String, around: Vector2i) -> void:
	var size := Ground.size_of(key)
	var used := {}
	for other: String in Ground.keys(plan):
		var it := Ground.info(plan, other)
		if it.layer == 1:
			var b := Ground.box(it)
			for x in range(b.position.x, b.end.x):
				for z in range(b.position.y, b.end.y):
					used[Vector2i(x, z)] = true
	if cleared is Dictionary:
		for w: Dictionary in Ground.wild(cleared, level):
			used[w.cell] = true
	plan.spots[key] = [around.x, around.y, 0]
	var open := Ground.areas(level)
	for ring in 40:
		for dx in range(-ring, ring + 1):
			for dz in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dz)) != ring:
					continue
				var from := around + Vector2i(dx, dz) - Vector2i(int(size.x / 2.0), int(size.y / 2.0))
				var fits := true
				for x in size.x:
					for z in size.y:
						var area := "abcdefghij".find(Ground.tile(from + Vector2i(x, z)))
						if area < 0 or area >= open or used.has(from + Vector2i(x, z)):
							fits = false
				if !fits:
					continue
				plan.spots[key] = [around.x + dx, around.y + dz, 0]
				if Ground.survey(plan, level, true, cleared).code == "":
					fresh = {"key": key, "act": action}
					take(key)
					return
	fresh = {"key": key, "act": action}
	take(key)


func store() -> void:
	remember()
	plan.decor.remove_at(int(held.substr(1)))
	held = ""
	refresh()


func refresh() -> void:
	# Check footprints while dragging. Check the whole route to every door on release.
	state = Ground.survey(plan, level, !moving, cleared)
	ghost.visible = held != ""
	tray.visible = held != ""
	if held == "":
		return
	var it := Ground.info(plan, held)
	var at := Ground.middle(it)
	var b := Ground.box(it)
	var model := Village.model_of(plan, held, built, house, stars)
	if model == "gravel":
		model = "d_slabs"
	ghost.mesh = Kit.mesh(model)
	var paint: Array = looks.get(held, [0, 0, 0])
	ghost.material_override.set_shader_parameter("coat", Vector2(int(paint[0]), int(paint[1])))
	ghost.scale = Vector3.ONE * (Village.FLAG_SCALE if model == "d_flagpole" else 1.0)
	for c in ghost.get_children():
		c.free()
	if String(it.kind).begins_with("f_"):
		ghost.add_child(Kit.flag(it.kind))
		ghost.get_child(0).layers = Village.LAYER
	ghost.position = at + Vector3(0, .14, 0)
	ghost.rotation.y = it.r * PI / 2
	tray.position = at + Vector3(0, .05, 0)
	tray.scale = Vector3(b.size.x + .5, 1, b.size.y + .5)
	tray.material_override.set_shader_parameter("cells", Vector2(b.size))
	var fits: bool = !state.bad.has(held)
	tray.material_override.set_shader_parameter("ok", fits)
	ghost.material_override.set_shader_parameter("glow", Color(1, .9, .55, .12) if fits else Color(.9, .16, .08, .42))


func finger(camera: Camera3D, at: Vector2) -> Vector2i:
	var origin := camera.project_ray_origin(at)
	var way := camera.project_ray_normal(at)
	var p := origin + way * (-origin.y / way.y)
	return Vector2i(floori(p.x), floori(p.z))


func save_text() -> String:
	return JSON.stringify(plan)
