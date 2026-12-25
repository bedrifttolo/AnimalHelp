extends Node3D
# The shelter island. Models come from tools/blender/village.py; each model is one draw call per zone.
const Lang = preload("res://domain/lang.gd")
const Buildings = preload("res://domain/buildings.gd")
const Island = preload("res://domain/island.gd")
const Ground = preload("res://domain/ground.gd")
const Kit = preload("res://views/village_kit.gd")
const Nature = preload("res://domain/nature.gd")
const INK = "203748"
const GOLD = "ffb534"
# The village has its own light layer, so the animals keep the light they were painted for.
const LAYER = 2
const TREES = ["pine1", "pine2", "oak", "birch", "apple", "d_oak", "d_apple", "d_cherry", "d_maple", "d_willow", "d_palm", "x_palm"]
# Ground masks: 4 pixels per metre over a 100 m square.
const CORNER = Vector2(-60, -66)
const SIDE = 100
const TILE = 6
const DENSE = 4
const CELLS = SIDE * 2
const VENTS = {
	"w_oven": Vector3(.3, 1.91, -.42), "w_pot": Vector3(-.15, .61, .1)
}
const Vents = preload("res://domain/vents.gd")
# Where water leaps in each fountain, and how high.
const WATER = {"k0_6": [1.0, .5], "k1_6": [1.25, .4], "k2_6": [1.12, .5], "d_fountain": [1.3, .8]}
static var wisps: Dictionary = {}
static var spray: Array = []
const FLAG_SCALE = .82
var still_mode := false
var parts: Dictionary = {}
var rng := RandomNumberGenerator.new()
var signature := 0
var pointer := MeshInstance3D.new()
var used := PackedByteArray()
var mask := PackedByteArray()
var wide := 12.0
var labels_at_zoom := -1.0
var seen_level := 1
var shades := SubViewport.new()
var ground: Dictionary = {}
# Workshops that are still being put up: key and how far they are, in sixths.
var fresh: Dictionary = {}
var nature := "fjord"
var look := Nature.of("fjord")
# What else decides how the island looks: cleared cells, the main house, common bowls and the feast of the day.
var cleared: Variant = null
var house := 1
# Stars on the stations, the ones being improved, and the player's paint: place → [walls, roof, style].
var stars: Dictionary = {}
var improving: Array = []
var looks: Dictionary = {}
var bowls: Dictionary = {}
var feast := ""
static var shore: ImageTexture
# What never moves is worked out once for each level and nature: roads, stream, shore, signs and the wild growth.
static var lands: Dictionary = {}
static var island_mesh: Mesh
static var ribbon_mesh: Mesh
var land_key := []
var strokes: Array = []
var painting := false
# Decorations that are still being put up: "x,z" to the site, and how far each has come in six steps.
var sites: Dictionary = {}
var raising: Dictionary = {}
var last_strokes := []
var paper: ImageTexture
# Everything on the map that is not part of a batch, by what and where it is. Kept as long as it is asked for.
var extras: Dictionary = {}
var asked: Dictionary = {}
var drawn: Dictionary = {}
var soil: MeshInstance3D


# The same steam, sign or flag as last time stays; only new ones are made.
func keep(key: String, make: Callable) -> Node3D:
	asked[key] = true
	if !extras.has(key):
		extras[key] = make.call()
	return extras[key]


func put(name: String, at: Vector3, degrees := 0.0, size := 1.0, tint := Color.WHITE, coat := Vector2.ZERO) -> void:
	# Split by zone, so whatever is outside the view costs nothing.
	var key := name + ":%d" % clampi(int((at.x + 60) / 25), 0, 3) + "%d" % clampi(int((at.z + 66) / 25), 0, 3)
	if !parts.has(key):
		parts[key] = []
	var turn := Basis(Vector3.UP, deg_to_rad(degrees)).scaled(Vector3.ONE * size)
	parts[key].append([Transform3D(turn, at), tint, coat])


func _ready() -> void:
	pointer.mesh = SphereMesh.new()
	pointer.scale = Vector3.ONE * .7
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(GOLD)
	pointer.material_override = gold
	pointer.visible = false
	add_child(pointer)
	shades.size = Vector2i(2048, 2048)
	shades.own_world_3d = true
	shades.transparent_bg = true
	shades.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(shades)


# Where a building stands now. Docks belong to the shoreline.
func slot(id: int) -> Vector3:
	# Number nought is the main house.
	if id == 0:
		return Ground.middle(Ground.info(ground, "h0"))
	if ground.get("spots", {}).has(str(id)):
		return Ground.middle(Ground.info(ground, str(id)))
	var p: Array = Ground.Data.PLOTS[str(id)]
	return Vector3(p[0], 0, p[1])


# Marks the plot shown in the build menu. Zero hides it.
func point_at(id: int) -> void:
	pointer.visible = id >= 2 and Ground.Data.PLOTS.has(str(id))
	if pointer.visible:
		pointer.position = slot(id) + Vector3(0, 8.0 if id == 50 else 5.6, 0)


func pick(camera: Camera3D, at: Vector2, reach: float) -> int:
	var best := reach
	var found := -1
	for id: String in Ground.Data.PLOTS:
		var d := camera.unproject_position(slot(int(id)) + Vector3(0, 1.1, 0)).distance_to(at)
		if d < best:
			best = d
			found = int(id)
	return found


# Which building or item is under a finger, tall things first.
var cells := {}


func index_tiles() -> void:
	cells.clear()
	for key: String in Ground.keys(ground):
		var it := Ground.info(ground, key)
		var b := Ground.box(it)
		for x in range(b.position.x, b.end.x):
			for z in range(b.position.y, b.end.y):
				cells[Vector3i(x, z, it.layer)] = key
	if cleared is Dictionary:
		for w: Dictionary in Ground.wild(cleared, seen_level):
			cells[Vector3i(w.cell.x, w.cell.y, 1)] = "wild:%d" % w.i


func bed_under(camera: Camera3D, at: Vector2) -> String:
	if cells.is_empty():
		index_tiles()
	var origin := camera.project_ray_origin(at)
	var way := camera.project_ray_normal(at)
	var p := origin + way * ((.12 - origin.y) / way.y)
	var key: String = cells.get(Vector3i(floori(p.x), floori(p.z), 1), "")
	return key if key.begins_with("f") and key.substr(1).is_valid_int() else ""


func grab(camera: Camera3D, at: Vector2) -> String:
	var bed := bed_under(camera, at)
	if bed != "":
		return bed
	var origin := camera.project_ray_origin(at)
	var way := camera.project_ray_normal(at)
	for step in 8:
		var y := 2.8 - step * .4
		var p := origin + way * ((y - origin.y) / way.y)
		var key: String = cells.get(Vector3i(floori(p.x), floori(p.z), 1), "")
		if key == "":
			continue
		var kind: String = "wild" if key.begins_with("wild") else Ground.info(ground, key).kind
		var tall := .4 if key.begins_with("f") else .8 if kind == "wild" or key.begins_with("w_dish") or key.begins_with("w_tank") else 3.0 if kind == "" or kind in ["oak", "apple", "pine1", "birch", "arch"] else 1.3
		if y <= tall:
			return key
	var p := origin + way * (-origin.y / way.y)
	return cells.get(
		Vector3i(floori(p.x), floori(p.z), 1), cells.get(Vector3i(floori(p.x), floori(p.z), 0), "")
	)


# Reduced motion stops trees and water.
func still(on: bool) -> void:
	still_mode = on
	for child in get_children():
		if child is GPUParticles3D:
			child.emitting = !on
			child.visible = !on
	for cloth: ShaderMaterial in Kit.cloths.values():
		cloth.set_shader_parameter("still", float(on))
	Kit.painted(true).set_shader_parameter("sway", 0.0 if on else 1.0)
	Kit.painted(false).set_shader_parameter("breeze", 0.0 if on else 1.0)
	Kit.water(coastline()).set_shader_parameter("flow", 0.0 if on else 1.0)


# White on land, falling off through the shallows. One texture for sand, foam and depth.
static func coastline() -> ImageTexture:
	if shore:
		return shore
	var image := Image.create(480, 480, false, Image.FORMAT_L8)
	var line: PackedVector2Array = Island.coast()
	for row in 480:
		var z := -88 + (row + .5) * .25
		var cuts: Array[float] = []
		for i in line.size():
			var a := line[i]
			var b := line[(i + 1) % line.size()]
			if (a.y > z) != (b.y > z):
				cuts.append(a.x + (z - a.y) / (b.y - a.y) * (b.x - a.x))
		cuts.sort()
		for i in range(0, cuts.size() - 1, 2):
			var from := int((cuts[i] + 60) * 4)
			image.fill_rect(Rect2i(from, row, int((cuts[i + 1] + 60) * 4) - from, 1), Color.WHITE)
	for i in 3:
		image.shrink_x2()
	image.resize(240, 240, Image.INTERPOLATE_CUBIC)
	shore = ImageTexture.create_from_image(image)
	return shore


# Soft-edged brush stroke in one mask channel. 0 road, 1 trodden, 2 forest floor, 3 sand.
func stroke(channel: int, x: float, z: float, w: float, d: float, soft: float, wander := 0.0) -> void:
	if !painting:
		strokes.append([channel, x, z, w, d, soft, wander])
		return
	var side := SIDE * DENSE
	var grow := soft + wander
	var x0 := maxi(0, int((x - w / 2 - grow - CORNER.x) * DENSE))
	var x1 := mini(side - 1, int((x + w / 2 + grow - CORNER.x) * DENSE))
	var z0 := maxi(0, int((z - d / 2 - grow - CORNER.y) * DENSE))
	var z1 := mini(side - 1, int((z + d / 2 + grow - CORNER.y) * DENSE))
	for j in range(z0, z1 + 1):
		var pz := CORNER.y + (j + .5) / DENSE
		for i in range(x0, x1 + 1):
			var px := CORNER.x + (i + .5) / DENSE
			var dx := absf(px - x + (sin(pz * .55 + x) * wander if d > w else 0.0)) - w / 2
			var dz := absf(pz - z + (sin(px * .55 + z) * wander if w >= d else 0.0)) - d / 2
			var out := Vector2(maxf(dx, 0), maxf(dz, 0)).length() + minf(maxf(dx, dz), 0)
			var value := int(255 * clampf(.5 - out / soft * .5, 0, 1))
			var at := (j * side + i) * 4 + channel
			if value > mask[at]:
				mask[at] = value


func claim(x: float, z: float, w: float, d: float) -> void:
	for j in range(maxi(0, int((z - d / 2 - CORNER.y) * 2)), mini(CELLS - 1, int((z + d / 2 - CORNER.y) * 2)) + 1):
		for i in range(maxi(0, int((x - w / 2 - CORNER.x) * 2)), mini(CELLS - 1, int((x + w / 2 - CORNER.x) * 2)) + 1):
			used[j * CELLS + i] = 1


func vacant(x: float, z: float, r: float) -> bool:
	for j in range(maxi(0, int((z - r - CORNER.y) * 2)), mini(CELLS - 1, int((z + r - CORNER.y) * 2)) + 1):
		for i in range(maxi(0, int((x - r - CORNER.x) * 2)), mini(CELLS - 1, int((x + r - CORNER.x) * 2)) + 1):
			if used[j * CELLS + i]:
				return false
	return true


# The island in one mesh: a flat top and a beach that slopes into the water.
func terrain() -> void:
	if soil:
		return
	if !island_mesh:
		island_mesh = shape_island()
	soil = MeshInstance3D.new()
	soil.mesh = island_mesh
	soil.layers = LAYER
	soil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(soil)
	var sea := MeshInstance3D.new()
	sea.mesh = PlaneMesh.new()
	sea.mesh.size = Vector2(420, 420)
	sea.mesh.subdivide_width = 69
	sea.mesh.subdivide_depth = 69
	sea.position = Vector3(0, -.54, -26)
	sea.layers = LAYER
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.material_override = Kit.water(coastline())
	add_child(sea)
	var ribbon := MeshInstance3D.new()
	ribbon.mesh = ribbon_mesh
	ribbon.layers = LAYER
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ribbon.material_override = Kit.water(coastline())
	add_child(ribbon)
	paper = ImageTexture.create_from_image(Image.create_from_data(SIDE * DENSE, SIDE * DENSE, false, Image.FORMAT_RGBA8, mask))


# Paths, floors and colours on the ground. The picture is only sent to the graphics chip when it is a new one.
func colour_ground(new_paper: bool) -> void:
	if new_paper:
		paper.update(Image.create_from_data(SIDE * DENSE, SIDE * DENSE, false, Image.FORMAT_RGBA8, mask))
	var paint := Kit.ground_material()
	paint.set_shader_parameter("mask", paper)
	paint.set_shader_parameter("coast", coastline())
	paint.set_shader_parameter("paving", float(int(house >= 4) + int(house >= 8)))
	for i in 3:
		paint.set_shader_parameter("grass_" + "abc"[i], Color(look.grass[i]))
	paint.set_shader_parameter("soil_a", Color(look.soil[0]))
	paint.set_shader_parameter("soil_b", Color(look.soil[1]))
	paint.set_shader_parameter("wood", Color(look.wood))
	paint.set_shader_parameter("beach", Color(look.sand))
	paint.set_shader_parameter("shade", shades.get_texture())
	Kit.water(coastline()).set_shader_parameter("shade", shades.get_texture())
	soil.material_override = paint


func shape_island() -> Mesh:
	var line: PackedVector2Array = Island.coast()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	# Small tiles: some graphics chips drop triangles that reach far outside the view.
	for x in range(-60, 42, TILE):
		for z in range(-68, 14, TILE):
			var cell := PackedVector2Array(
				[Vector2(x, z), Vector2(x + TILE, z), Vector2(x + TILE, z + TILE), Vector2(x, z + TILE)]
			)
			for piece in Geometry2D.intersect_polygons(cell, line):
				var order := Geometry2D.triangulate_polygon(piece)
				for i in range(0, order.size(), 3):
					var tri := [piece[order[i]], piece[order[i + 1]], piece[order[i + 2]]]
					if (tri[1] - tri[0]).cross(tri[2] - tri[0]) < 0:
						tri.reverse()
					for v: Vector2 in tri:
						tool.add_vertex(Vector3(v.x, -.01, v.y))
	var foot := PackedVector2Array()
	for i in line.size():
		var along := line[(i + 1) % line.size()] - line[posmod(i - 1, line.size())]
		var out := Vector2(along.y, -along.x).normalized()
		if Island.inside(line[i].x + out.x * .3, line[i].y + out.y * .3):
			out = -out
		foot.append(line[i] + out * 1.5)
	for i in line.size():
		var k := (i + 1) % line.size()
		var a := Vector3(line[i].x, -.01, line[i].y)
		var b := Vector3(line[k].x, -.01, line[k].y)
		var c := Vector3(foot[k].x, -.8, foot[k].y)
		var d := Vector3(foot[i].x, -.8, foot[i].y)
		for v: Vector3 in [a, b, c, a, c, d]:
			tool.set_normal(Vector3.UP)
			tool.add_vertex(v)
	return tool.commit()


func boulders() -> void:
	var line: PackedVector2Array = Island.coast()
	# Boulders where the shore faces the player, open sand between them.
	for i in line.size():
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		var count := maxi(1, int(a.distance_to(b) / .85))
		for j in count:
			var at := a.lerp(b, (j + rng.randf() * .6) / count)
			var beach := sin(at.x * .32 + at.y * .21) > .35
			if beach and rng.randf() < .86 or absf(at.x) < 1.8 and at.y > 6:
				continue
			put("shore", Vector3(at.x, -.05, at.y), rng.randf() * 360, rng.randf_range(.75, 1.15))
			if rng.randf() < .1:
				put("reeds", Vector3(at.x, -.1, at.y), 0, 1.0)


# The stream that separates the yard from the east harbor, on its own ribbon of water.
func stream() -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	var last: Array = []
	for i in 61:
		var z := 9.8 - i * .5
		var x := 13.2 + sin(z * .42) * .34
		var half := .62 + sin(z * 1.1) * .1
		var row := [Vector3(x - half, .012, z), Vector3(x + half, .012, z)]
		if last:
			for v: Vector3 in [last[0], row[1], last[1], last[0], row[0], row[1]]:
				tool.add_vertex(v)
		last = row
		stroke(3, x, z, half * 2 + .35, .6, .7)
		claim(x, z, 2.2, .6)
		if i % 2 == 0 and absf(z - 2) > 1.4:
			for side in [-1, 1]:
				if rng.randf() < .55:
					put("rock1", Vector3(x + side * (half + .16), 0, z), rng.randf() * 360, rng.randf_range(.35, .6))
				elif rng.randf() < .4:
					put("reeds", Vector3(x + side * (half + .1), .2, z), 0, .8)
	var pond := Vector3(13.2, .014, -20.6)
	for i in 24:
		var a := i * TAU / 24
		var b := (i + 1) * TAU / 24
		for v: Vector2 in [Vector2.ZERO, Vector2(cos(a), sin(a)), Vector2(cos(b), sin(b))]:
			tool.add_vertex(pond + Vector3(v.x * 2.3, 0, v.y * 1.6))
		if i % 2 == 0:
			put("rock1", pond + Vector3(cos(a) * 2.4, 0, sin(a) * 1.7), i * 50, rng.randf_range(.4, .75))
	stroke(3, pond.x, pond.z, 4.2, 2.8, 1.2)
	claim(pond.x, pond.z, 6, 4.6)
	ribbon_mesh = tool.commit()
	put("bridge", Vector3(13.2, .02, 2))


func sign_text(text: String, at: Vector3, size: float, color: Color, fixed := false) -> void:
	keep("sign|%s|%s|%s" % [text, at, size], func():
		var label := Label3D.new()
		add_child(label)
		write_sign(label, text, at, size, color, fixed)
		return label
	)


func write_sign(label: Label3D, text: String, at: Vector3, size: float, color: Color, fixed: bool) -> void:
	label.text = text
	label.position = at
	# Painted flat on the boards; zone names float and face the player.
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED if fixed else BaseMaterial3D.BILLBOARD_DISABLED
	label.font_size = 64
	label.outline_size = 18
	label.pixel_size = size
	label.modulate = color
	label.outline_modulate = Color("fff3d9")
	label.no_depth_test = fixed
	label.set_meta("zone", fixed)


# Names appear when the player looks at the whole island.
func zoomed(zoom: float) -> void:
	wide = zoom
	if is_equal_approx(labels_at_zoom, zoom):
		return
	labels_at_zoom = zoom
	for label in find_children("*", "Label3D", true, false):
		if label.get_meta("zone", false):
			label.visible = zoom > 26
			label.pixel_size = .00037 * zoom
		else:
			label.visible = zoom <= 34


# Everything around a house grows in the style the player chose: garden, seaside or grand hotel. [model, place, size] each.
# Stage 2 planters, 3 pots by the door, 4 lamps, 5 a way in, 6 something golden instead of the planters.
static func around_house(style: int, tier: int) -> Array:
	var kit := "k%d_" % style
	var list: Array = []
	for side in [-1, 1]:
		if tier >= 6:
			list.append([kit + "6", Vector3(side * 1.55, 0, 1.95), .66])
		elif tier >= 2:
			list.append([kit + "2", Vector3(side * 1.5, 0, 1.88), 1.0])
		if tier >= 3:
			list.append([kit + "3", Vector3(side * .98, 0, 1.72), .8])
		if tier >= 4:
			list.append([kit + "4", Vector3(side * 1.88, 0, 1.35), .85])
	if tier >= 5:
		list.append([kit + "5", Vector3(0, 0, 2.42), .9])
	return list


# The same style in small around a station, one step for each star.
static func around_station(style: int, w: float, d: float, star: int) -> Array:
	var kit := "k%d_" % style
	var list: Array = []
	for side in [-1, 1]:
		if star >= 3 or star == 2 and side < 0:
			list.append([kit + "3", Vector3(side * (w / 2 - .1), 0, d / 2 - .08), .62])
		if star >= 4:
			list.append([kit + "4", Vector3(side * (w / 2 - .06), 0, -d / 2 + .25), .9])
		if star >= 5:
			list.append([kit + "2", Vector3(side * (w / 2 - .5), 0, d / 2 + .02), .55])
	return list


func surround(list: Array, at: Vector3, degrees: float) -> void:
	for it: Array in list:
		var spot: Vector3 = at + Basis(Vector3.UP, deg_to_rad(degrees)) * it[1]
		put(it[0], spot, degrees, it[2])
		if WATER.has(it[0]):
			splash(spot, it[0], it[2])


func style_of(key: String) -> int:
	return int(looks[key][2]) if looks.has(key) else 0


func coat_of(key: String) -> Vector2:
	return Vector2(int(looks[key][0]), int(looks[key][1])) if looks.has(key) else Vector2.ZERO


# While the opening picture is up the island is made in small bites, so that the picture goes on moving.
var patient := false
var since := 0


func breath() -> void:
	if patient and Time.get_ticks_msec() - since > 9:
		await get_tree().process_frame
		since = Time.get_ticks_msec()


func generate(built: Dictionary, plan: Dictionary, held := "", jobs: Array = [], clock := 0, level := 1
) -> void:
	# Rebuild only when something visible changed. Progress moves in six steps.
	var stage := jobs.map(
		func(j): return [int(j.id), int(6.0 * (clock - j.start) / maxf(1, float(j.end) - float(j.start)))]
	)
	seen_level = level
	var half := {}
	for k: String in sites:
		half[k] = int(6 * clampf((clock - float(sites[k].start)) / maxf(1, float(sites[k].end) - float(sites[k].start)), 0, .99))
	raising = half
	var next := hash([half, nature, stars, improving, looks, fresh, cleared, house, bowls.keys().map(func(k): return [k, int(bowls[k].n) > 0]), feast, built, plan if held == "" else without(plan, held), held, stage, level, Lang.code])
	if next == signature:
		ground = plan
		return
	signature = next
	cells.clear()
	labels_at_zoom = -1.0
	ground = plan
	look = Nature.of(nature)
	asked.clear()
	var key := [level, nature, feast, Lang.code]
	if !lands.has(key):
		if lands.size() > 3:
			lands.clear()
		lands[key] = survey(level)
	var land: Dictionary = lands[key]
	used = land.used.duplicate()
	parts.clear()
	strokes = []
	await breath()
	buildings(built, held, jobs, clock, level)
	await breath()
	items(held)
	wilderness(level)
	festive()
	await breath()
	zones(level)
	# The wild growth gives way to whatever the player puts up, and comes back when it is moved.
	for part: String in land.growth:
		var list: Array = []
		for it: Array in land.growth[part]:
			if vacant(it[0].origin.x, it[0].origin.z, it[3]):
				list.append(it)
		if !list.is_empty():
			parts[part] = parts.get(part, []) + list
	for part: String in land.parts:
		parts[part] = parts.get(part, []) + land.parts[part]
	await breath()
	var new_paper := key != land_key or strokes != last_strokes
	if new_paper:
		last_strokes = strokes
		mask = land.mask.duplicate()
		painting = true
		for it: Array in strokes:
			stroke(it[0], it[1], it[2], it[3], it[4], it[5], it[6])
		painting = false
	var first := soil == null
	await breath()
	terrain()
	await breath()
	colour_ground(new_paper and !first)
	if key != land_key:
		Kit.dress(look)
	land_key = key
	await breath()
	await batch()
	for old: String in extras.keys():
		if !asked.has(old):
			extras[old].queue_free()
			extras.erase(old)
	await breath()
	zoomed(wide)


# Roads, stream, shore, fjord and forest for a level: the parts, the ground they paint and the cells they take.
func survey(level: int) -> Dictionary:
	rng.seed = 139
	parts.clear()
	used = PackedByteArray()
	used.resize(CELLS * CELLS)
	mask = PackedByteArray()
	mask.resize(SIDE * DENSE * SIDE * DENSE * 4)
	painting = true
	for area: Array in Island.ZONES:
		if level < int(area[0]):
			var b: Array = area[6].duplicate()
			if Rect2(b[0], b[1], b[2], b[3]).intersects(Island.garden().grow(-1)):
				b[3] = Island.garden().position.y - 2 - b[1]
			stroke(2, b[0] + b[2] / 2.0, b[1] + b[3] / 2.0, b[2] - 1.0, b[3] - 1.0, 3.0)
	for road: Array in Island.ROADS:
		if level >= int(road[4]):
			stroke(0, road[0] + road[2] / 2.0, road[1] + road[3] / 2.0, road[2] - .3, road[3] - .3, .9, .14)
			claim(road[0] + road[2] / 2.0, road[1] + road[3] / 2.0, road[2] + .4, road[3] + .4)
	stroke(1, 0, 2.2, 15, 6.5, 5)
	stream()
	painting = false
	boulders()
	put("pier", Vector3(0, 0, 10.2))
	if level >= 30:
		for thing: Array in Island.CLIFFS:
			put(thing[0], Vector3(thing[1], 0, thing[2]), thing[3], thing[4])
	for thing: Array in Island.FJORD:
		put(thing[0], Vector3(thing[1], -.46 if "boat" in thing[0] else -.62, thing[2]), thing[3], thing[4])
	var fixed := parts.duplicate()
	var free := used.duplicate()
	parts = {}
	forest(level)
	for part: String in parts:
		# How much room each one needs before it gives way.
		var need := .55 if part.get_slice(":", 0) not in ["grass", "fern", "flowers1", "flowers2", "rock1"] else .2
		for it: Array in parts[part]:
			it.append(need)
	return {"mask": mask, "used": free, "parts": fixed, "growth": parts.duplicate()}


func without(plan: Dictionary, key: String) -> Array:
	var rest: Array = []
	for other: String in Ground.keys(plan):
		if other != key:
			rest.append(plan.spots[other] if plan.spots.has(other) else plan.decor[int(other.substr(1))])
	return rest


# How fine a place has become: 1 plain, 2 rebuilt with care, 3 like a small hotel.
static func grade(key: String, built: Dictionary, step: int, shining: Dictionary) -> int:
	if key.begins_with("h") or key in ["w_orders", "w_barn"]:
		return 1 + int(step >= 5) + int(step >= 9)
	if key.begins_with("w_"):
		return 1 + int(int(shining.get(key.substr(2), 1)) >= 3) + int(int(shining.get(key.substr(2), 1)) >= 5)
	return 1 + int(int(built.get(key, 1)) >= 3) + int(int(built.get(key, 1)) >= 5)


# Model for a planner key, also used for the piece being moved.
static func model_of(plan: Dictionary, key: String, built: Dictionary, step := 1, shining := {}) -> String:
	if key == "h0":
		return "hq%02d" % step
	if key.begins_with("f"):
		return "soil"
	if key.begins_with("w_dish") or key.begins_with("w_tank"):
		return key.substr(0, 6)
	if key.begins_with("d"):
		var kind: String = plan.decor[int(key.substr(1))][0]
		if kind.begins_with("f_"):
			return "d_flagpole"
		return "d_" + kind if ResourceLoader.exists("res://art/village/d_%s.glb" % kind) else kind
	var name := "plot"
	if key.begins_with("h"):
		name = "start" + key.substr(1)
	elif key.begins_with("w_"):
		name = "w_" + Ground.base(key.substr(2))
	elif built.has(key):
		name = "b%02d" % int(key)
	else:
		return name
	var g := grade(key, built, step, shining)
	return name if g == 1 else "%s_%d" % [name, g]


# Soft wisps at the mouth of each flue. The pot has a shorter, lighter plume.
func steam(at: Vector3, pot: bool) -> void:
	keep("steam|%s|%s" % [at, pot], func(): return new_steam(at, pot))


func new_steam(at: Vector3, pot: bool) -> Node3D:
	var puff := GPUParticles3D.new()
	puff.layers = LAYER
	puff.position = at
	puff.amount = 7
	puff.lifetime = 1.35 if pot else 2.7
	puff.preprocess = puff.lifetime
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puff.visibility_aabb = AABB(Vector3(-1, -1, -1), Vector3(4, 5, 3))
	if !wisps.has(pot):
		var air := ParticleProcessMaterial.new()
		air.direction = Vector3(.12, 1, 0)
		air.spread = 11
		air.initial_velocity_min = .62
		air.initial_velocity_max = .8
		air.gravity = Vector3(.26, .05, 0)
		air.scale_min = .35 if pot else .55
		air.scale_max = .6 if pot else .95
		var fade := GradientTexture1D.new()
		fade.gradient = Gradient.new()
		fade.gradient.offsets = PackedFloat32Array([0, .2, 1])
		fade.gradient.colors = PackedColorArray([Color(1,1,1,0), Color(.88,.9,.95,.62), Color(.9,.94,1,0)])
		air.color_ramp = fade
		var mesh := QuadMesh.new()
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.vertex_color_use_as_albedo = true
		var cloud := GradientTexture2D.new()
		cloud.width = 48
		cloud.height = 48
		cloud.fill = GradientTexture2D.FILL_RADIAL
		cloud.fill_from = Vector2(.5,.5)
		cloud.fill_to = Vector2(1,.5)
		cloud.gradient = Gradient.new()
		cloud.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0)])
		mat.albedo_texture = cloud
		mesh.material = mat
		wisps[pot] = [air, mesh]
	puff.process_material = wisps[pot][0]
	puff.draw_pass_1 = wisps[pot][1]
	puff.emitting = !still_mode
	puff.visible = !still_mode
	add_child(puff)
	return puff


# Drops that leap up and fall back into the bowl.
func splash(at: Vector3, kind: String, size: float) -> void:
	keep("splash|%s|%s|%s" % [at, kind, size], func(): return new_splash(at, kind, size))


func new_splash(at: Vector3, kind: String, size: float) -> Node3D:
	if spray.is_empty():
		var drops := ParticleProcessMaterial.new()
		drops.direction = Vector3.UP
		drops.spread = 24
		drops.initial_velocity_min = 1.3
		drops.initial_velocity_max = 1.75
		drops.gravity = Vector3(0, -5.2, 0)
		drops.scale_min = .6
		var ball := SphereMesh.new()
		ball.radius = .032
		ball.height = .08
		ball.radial_segments = 6
		ball.rings = 3
		var wet := StandardMaterial3D.new()
		wet.albedo_color = Color("e9fbff")
		wet.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ball.material = wet
		spray = [drops, ball]
	var jet := GPUParticles3D.new()
	jet.layers = LAYER
	jet.position = at + Vector3(0, WATER[kind][0] * size, 0)
	jet.scale = Vector3.ONE * size * (WATER[kind][1] + .5)
	jet.amount = 16
	jet.lifetime = .85
	jet.preprocess = .85
	jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	jet.visibility_aabb = AABB(Vector3(-1, -1.5, -1), Vector3(2, 3, 2))
	jet.process_material = spray[0]
	jet.draw_pass_1 = spray[1]
	jet.emitting = !still_mode
	jet.visible = !still_mode
	add_child(jet)
	return jet


func buildings(built: Dictionary, held: String, jobs: Array, clock: int, level: int) -> void:
	var busy := {}
	for job: Dictionary in jobs:
		busy[int(job.id)] = job
	for key: String in ground.spots:
		if key == held:
			continue
		var it := Ground.info(ground, key)
		var at := Ground.middle(it)
		var b := Ground.box(it)
		var degrees: float = it.r * 90.0
		var ahead := Basis(Vector3.UP, deg_to_rad(degrees)) * Vector3(0, 0, 1)
		claim(at.x, at.z, b.size.x + .2, b.size.y + .2)
		var vent := "w_" + Ground.base(key.substr(2)) if key.begins_with("w_") else key
		var turned := Basis(Vector3.UP, deg_to_rad(degrees))
		if VENTS.has(vent) and !fresh.has(key):
			steam(at + turned * VENTS[vent], vent == "w_pot")
		elif key.begins_with("h") or built.has(key):
			# Someone is home: every chimney has a wisp of smoke, however fine the house has become.
			var model := model_of(ground, key, built, house)
			if Vents.AT.has(model):
				steam(at + (turned * Vents.AT[model] * .94 - ahead * .3 if key.begins_with("h") else turned * Vents.AT[model]), false)
		if Ground.own(key):
			stroke(1, at.x, at.z, b.size.x + .2, b.size.y + .2, 1.1)
			if fresh.has(key):
				put("site", at, degrees, .52)
				for i in int(fresh[key]) + 1:
					put("plank", at + Vector3(0, .2 + i * .12, 0), degrees, .5)
			elif bowls.has(key) and int(bowls[key].n) <= 0:
				put({"food": "dish0", "water": "tank0"}[bowls[key].k], at, degrees)
			else:
				put(model_of(ground, key, built, house, stars), at, degrees, 1.0, Color.WHITE, coat_of(key))
				if key.begins_with("w_"):
					var size := Ground.size_of(key)
					var star := int(stars.get(key.substr(2), 1))
					surround(around_station(style_of(key), size.x, size.y, star), at, degrees)
					if key.substr(2) in improving:
						put("site", at + ahead * (size.y * .5) + Basis(Vector3.UP, deg_to_rad(degrees)) * Vector3(size.x * .36, 0, 0), degrees, .24)
			continue
		var id := int(key)
		var done := key.begins_with("h") or built.has(key)
		if done or busy.has(id):
			stroke(1, at.x, at.z, b.size.x + .3, b.size.y + .1, 1.4)
			var step: Vector3 = at + ahead * 2.3
			stroke(0, step.x, step.z, .8, .9, .8)
		if key.begins_with("h"):
			put(model_of(ground, key, built, house), at - ahead * .3, degrees, .94, Color.WHITE, coat_of(key))
			welcome(at, degrees)
			if key == "h0" and busy.has(0):
				put("site", at + ahead * 1.9 + Basis(Vector3.UP, deg_to_rad(degrees)) * Vector3(1.6, 0, 0), degrees, .4)
		elif done:
			put(model_of(ground, key, built), at, degrees, 1.0, Color.WHITE, coat_of(key))
			# The tree or basket of a feast takes the place of the flower pots, and stands beside a fountain.
			var fine := int(built[key])
			surround(around_house(style_of(key), fine).filter(func(k): return !(DRESS.has(feast) and k[0].ends_with("_2"))), at, degrees)
			welcome(at, degrees, 2.28 if fine >= 6 else 1.42, .8 if fine >= 6 else 1.0)
			if busy.has(id):
				put("orchard", at + ahead * 1.4 + Vector3(1.2, 0, 0), 0, .7)
		elif busy.has(id):
			var job: Dictionary = busy[id]
			var share := (clock - float(job.start)) / maxf(1, float(job.end) - float(job.start))
			put("site", at, degrees)
			# An active job is visible without reading: walls rise with progress.
			for i in int(ceilf(clampf(share, .05, 1.0) * 6)):
				put("plank", at + Vector3(0, .32 + i * .225, 0), degrees)
		else:
			lot(at, id, level >= id, 1.0)
	for id: int in Ground.Data.DOCKS:
		if level < Ground.zone_level(id):
			continue
		var p: Array = Ground.Data.PLOTS[str(id)]
		var at := Vector3(p[0], 0, p[1])
		var degrees: float = p[2] * 90.0
		var turn := Basis(Vector3.UP, deg_to_rad(degrees))
		if built.has(str(id)):
			put(model_of(ground, str(id), built), at, degrees, 1.0, Color.WHITE, coat_of(str(id)))
			# A dock grows with boats.
			for i in mini(2, int(built[str(id)]) - 1):
				put(["boat", "sailboat"][i], at + turn * Vector3([3.9, -4.3][i], -.44, 1.4 + i), degrees + 8, .9)
		else:
			lot(at + turn * Vector3(0, 0, -3.6), id, level >= id, .5)
			if busy.has(id):
				put("site", at + turn * Vector3(0, .1, -1), degrees, .6)


func lot(at: Vector3, id: int, open: bool, size: float) -> void:
	put("plot", at, 0, size, Color.WHITE if open else Color(.86, .9, .86))
	sign_text(str(id), at + Vector3(0, .95, .42) * size, .0062 * sqrt(size), Color(INK))


# Everything the player has placed.
func items(held: String) -> void:
	for i in ground.decor.size():
		var key := "d%d" % i
		if key == held:
			continue
		var it := Ground.info(ground, key)
		var at := Ground.middle(it)
		var b := Ground.box(it)
		claim(at.x, at.z, b.size.x, b.size.y)
		if it.kind == "gravel":
			stroke(0, at.x, at.z, b.size.x - .5, b.size.y - .5, .8)
			continue
		var group: String = Ground.Data.CATALOG[it.kind].group
		if group in ["dog", "play"] or it.kind == "slabs":
			stroke(1, at.x, at.z, b.size.x, b.size.y, 1.0)
		var spot_ := "%d,%d" % [it.x, it.z]
		if raising.has(spot_) and sites[spot_].k == it.kind:
			# A fenced work place with planks that pile up. The thing itself comes when it is finished.
			var big := maxf(.26, maxf(b.size.x, b.size.y) / 4.3)
			put("site", at, it.r * 90.0, big)
			for n in int(raising[spot_]) + 1:
				put("plank", at + Vector3(0, .30 * big + n * .24 * big, 0), it.r * 90.0, big)
			continue
		put(model_of(ground, key, {}), at, it.r * 90.0, FLAG_SCALE if group == "flag" else 1.0)
		if it.kind == "fountain":
			splash(at, "d_fountain", 1.0)
		if group == "flag":
			keep("flag|%s|%s|%s" % [it.kind, at, it.r], func():
				var hold := Node3D.new()
				add_child(hold)
				hold.position = at
				hold.scale = Vector3.ONE * FLAG_SCALE
				hold.rotation.y = it.r * PI / 2
				var cloth := Kit.flag(it.kind, still_mode)
				hold.add_child(cloth)
				cloth.layers = LAYER
				return hold
			)


# Ground nobody has tidied yet.
func wilderness(level: int) -> void:
	if !(cleared is Dictionary):
		return
	for w: Dictionary in Ground.wild(cleared, level):
		var at := Vector3(w.cell.x + .5, 0, w.cell.y + .5)
		stroke(2, at.x, at.z, 1.2, 1.2, .7)
		put("wild%d" % w.kind, at, w.i * 77.0, 1.0)
		claim(at.x, at.z, 1.1, 1.1)


# The pier and every front door dress up for the feasts of the year. Models beside the pier, then what stands at doors.
const DRESS = {
	"christmas": [[["d_xmastree", 2.7, 7.0, .72], ["d_candycane", 3.9, 7.2, .8]], ["d_silverfir", .42]], "newyear": [[["d_fireworks", 2.8, 7.1, .8], ["d_midnight", 4.1, 7.0, .8]], ["d_confettitree", .42]],
	"valentine": [[["d_hearttree", 2.7, 7.0, .7], ["d_heartbed", 4.2, 7.1, .7]], ["d_hearttree", .4]], "lunar": [[["d_plumtree", 2.8, 7.0, .75], ["d_mandarins", 4.0, 7.1, .9]], ["d_mandarins", .72]],
	"easter": [[["d_eggtree", 2.7, 7.0, .7], ["d_bunnystatue", 3.9, 7.2, .85]], ["d_eggbasket", .7]], "may": [[["d_ribbonpole", 2.7, 7.0, .72], ["d_springbed", 4.2, 7.1, .7]], ["d_springbed", .5]],
	"midsummer": [[["d_flowerpole", 2.7, 7.0, .75], ["d_meadowbed", 4.2, 7.1, .7]], ["d_meadowbed", .5]], "animals": [[["d_petflag", 2.7, 7.0, .95], ["d_petcake", 4.2, 7.1, .6]], ["d_petflag", .55]],
	"halloween": [[["d_spidertree", 2.7, 7.0, .72], ["d_jack", 3.9, 7.2, 1.0]], ["d_jack", .62]], "harvest": [[["d_scarecrow", 2.7, 7.0, .95], ["d_haystack", 4.2, 7.0, .7]], ["d_haystack", .42]]
}


func festive() -> void:
	if !DRESS.has(feast):
		return
	for it: Array in DRESS[feast][0]:
		for side in [-1, 1]:
			if absf(it[1]) < 3 or vacant(side * it[1], it[2], .8):
				trim(it[0], Vector3(side * it[1], 0, it[2]), 14.0 * side, it[3])


# Something small on each side of a front door.
func welcome(at: Vector3, degrees: float, aside := 1.42, size := 1.0) -> void:
	if !DRESS.has(feast):
		return
	var it: Array = DRESS[feast][1]
	var turn := Basis(Vector3.UP, deg_to_rad(degrees))
	for side in [-1, 1]:
		put(it[0], at + turn * Vector3(side * aside, 0, 1.92), degrees, it[1] * size)


# Decorations of the season never hide a bowl.
func trim(name: String, at: Vector3, degrees := 0.0, size := 1.0) -> void:
	for key: String in bowls:
		if ground.spots.has(key) and Ground.middle(Ground.info(ground, key)).distance_to(at) < 2.6:
			return
	put(name, at, degrees, size)


func zones(level: int) -> void:
	for area: Array in Island.ZONES:
		var open: bool = level >= int(area[0])
		var title: String = Lang.at(area, 1)
		var purpose: String = Lang.at(area, 3)
		var note: String = purpose if open else Lang.say("Nivå %d", "Level %d") % area[0]
		var post := Vector3(area[5][0], 0, area[5][1])
		if int(area[0]) > 1:
			claim(post.x, post.z + .3, 4.4, 2.0)
			put("signpost", post)
			sign_text(title + "\n" + note, post + Vector3(0, 1.07, .13), .0048, Color(INK))
		var b: Array = area[6]
		var centre := Vector3(b[0] + b[2] / 2.0, 1.5, minf(b[1] + b[3] / 2.0, -4))
		var caption := title if open else "%s  ·  %d" % [title, area[0]]
		sign_text(caption, centre, .02, Color(INK), true)


# Locked areas are deep forest. Open land is meadow, ready for whatever the player builds, with a few
# wild trees along the shore and in the quiet woods. Placing something clears the ground under it.
func forest(level: int) -> void:
	var clump := FastNoiseLite.new()
	clump.seed = 4
	clump.frequency = .09
	for i in range(2600):
		var x := rng.randf_range(-55, 36)
		var z := rng.randf_range(-62, 8)
		var dice := rng.randf()
		var sieve := rng.randf()
		var tall := rng.randf_range(.78, 1.2)
		var shade := rng.randf_range(.84, 1.1)
		var area: Array = Island.zone(x, z)
		var locked: bool = level < int(area[0])
		var edge := Ground.tile(Vector2i(floori(x), floori(z))) == " "
		var wild := .6 if edge and z < 2 else .15 if int(area[0]) == 30 else .012
		if !locked and sieve > wild or locked and sieve > look.wild or !vacant(x, z, .55) or !Island.inside(x * 1.012, (z + 27) * 1.012 - 27):
			continue
		var kind: String = "pine1" if dice < .48 else ("pine2" if dice < .74 else ("birch" if dice < .84 else "oak"))
		kind = look.trees.get(kind, kind)
		# At Christmas some of the wild firs have lights on.
		if feast == "christmas" and !locked and dice < .3 and fposmod(sieve * 977, 1.0) < .5:
			kind = "d_xmastree"
			tall *= .8
		if look.extra != "" and !locked and sieve < wild * .3:
			kind = look.extra
		put(kind, Vector3(x, 0, z), dice * 5000, tall, Color(shade * 1.02, shade, shade * .96))
		claim(x, z, .5 if locked else 1.6, .5 if locked else 1.6)
	# Low growth only, so the animals are never hidden.
	for i in range(3600):
		var x := rng.randf_range(-54.5, 35.5)
		var z := rng.randf_range(-61, 8.2)
		var kind := "grass"
		var tall := rng.randf_range(.75, 1.15)
		var shade := rng.randf_range(.88, 1.12)
		if !vacant(x, z, .2) or !Island.inside(x * 1.025, (z + 27) * 1.025 - 27):
			continue
		if level < int(Island.zone(x, z)[0]):
			if i % 3 == 0:
				put("fern", Vector3(x, 0, z), i * 31, 1.1)
			continue
		var bloom := clump.get_noise_2d(x * 1.7 + 90, z * 1.7)
		if bloom > .16 and i % 2 == 0:
			kind = "flowers1" if bloom > .3 else "flowers2"
			if look.bloom == "none":
				continue
			if look.bloom != "":
				kind = look.bloom
		elif i % 41 == 0:
			kind = "rock1"
			tall *= .5
		elif i % 17 == 0:
			kind = "fern"
		put(kind, Vector3(x, 0, z), i * 77, tall, Color(shade, shade, shade))


# One draw call for each model and zone. A group that looks like last time is left alone.
# One drawing holds all things of a kind. This lends one of them out, so it can shake or fall by itself.
func borrow(name: String, at: Vector3) -> Dictionary:
	for key: String in drawn:
		if key.get_slice(":", 0) != name:
			continue
		var many: MultiMesh = drawn[key].obj.multimesh
		for i in many.instance_count:
			var t := many.get_instance_transform(i)
			if Vector2(t.origin.x - at.x, t.origin.z - at.z).length() < .3 and t.basis.x.length() > .01:
				many.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), t.origin))
				return {"key": key, "i": i, "at": t, "mesh": many.mesh, "paint": drawn[key].obj.material_override, "sum": drawn[key].sum}
	return {}


func give_back(loan: Dictionary) -> void:
	# If the drawing has been made again since, everything is already in place.
	if drawn.has(loan.key) and drawn[loan.key].sum == loan.sum:
		drawn[loan.key].obj.multimesh.set_instance_transform(loan.i, loan.at)


func batch() -> void:
	if shades.get_child_count() == 0:
		var eye := Camera3D.new()
		shades.add_child(eye)
		eye.projection = Camera3D.PROJECTION_ORTHOGONAL
		eye.size = 130
		eye.far = 90
		eye.position = Vector3(0, 60, -26)
		eye.rotation_degrees.x = -90
	var cast := false
	for key: String in drawn.keys():
		if !parts.has(key):
			cast = cast or drawn[key].flat != null
			for n: Variant in [drawn[key].obj, drawn[key].flat]:
				if n:
					n.queue_free()
			drawn.erase(key)
	for key: String in parts:
		await breath()
		var list: Array = parts[key]
		var sum := hash(list)
		if drawn.has(key) and drawn[key].sum == sum:
			continue
		var name := key.get_slice(":", 0)
		if !drawn.has(key):
			var obj := MultiMeshInstance3D.new()
			obj.layers = LAYER
			obj.material_override = Kit.painted(name in TREES or name in ["grass", "fern", "flowers1", "flowers2", "d_lilactree", "d_mintmaple", "d_bubblegum"])
			# Village shadows are painted into one texture; only the animals cast live ones.
			obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(obj)
			var flat: MultiMeshInstance3D = null
			if name not in ["grass", "fern", "mark"]:
				flat = MultiMeshInstance3D.new()
				flat.material_override = Kit.flat()
				shades.add_child(flat)
			drawn[key] = {"obj": obj, "flat": flat, "sum": 0}
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.use_colors = true
		group.use_custom_data = true
		group.mesh = Kit.mesh(name)
		group.instance_count = list.size()
		for j in list.size():
			group.set_instance_transform(j, list[j][0])
			group.set_instance_color(j, list[j][1])
			group.set_instance_custom_data(j, Color(list[j][2].x, list[j][2].y, 0, 0))
		drawn[key].obj.multimesh = group
		drawn[key].sum = sum
		if drawn[key].flat:
			drawn[key].flat.multimesh = group
			cast = true
	if cast:
		shades.render_target_update_mode = SubViewport.UPDATE_ONCE
	parts = {}
