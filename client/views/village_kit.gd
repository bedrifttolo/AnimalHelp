extends RefCounted
# Shared meshes, materials and light for the harbor. Loaded once.
const Goods = preload("res://domain/goods.gd")
const SUN = Vector3(-48, -62, 0)
const SUN_COLOR = Color("ffeccb")
const SUN_ENERGY = 1.14
const AMBIENT = Color("d2e1ee")
const AMBIENT_ENERGY = .66
static var meshes: Dictionary = {}
static var paints: Dictionary = {}
static var noise: Texture2D
static var sea: ShaderMaterial


static func mesh(name: String) -> Mesh:
	if !meshes.has(name):
		var scene: Node = load("res://art/village/%s.glb" % name).instantiate()
		var found := scene.find_children("*", "MeshInstance3D", true, false)
		meshes[name] = found[0].mesh
		scene.free()
	return meshes[name]


static func brush() -> Texture2D:
	if !noise:
		var source := FastNoiseLite.new()
		source.seed = 12
		source.frequency = .018
		source.fractal_octaves = 5
		var image := source.get_seamless_image(256, 256)
		image.generate_mipmaps()
		noise = ImageTexture.create_from_image(image)
	return noise


static func painted(sway: bool) -> ShaderMaterial:
	if !paints.has(sway):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/painted.gdshader")
		mat.set_shader_parameter("brush", brush())
		mat.set_shader_parameter("sway", 1.0 if sway else 0.0)
		mat.set_shader_parameter("breeze", 0.0 if sway else 1.0)
		for part: String in ["walls", "roofs"]:
			mat.set_shader_parameter(
				"wall_paint" if part == "walls" else "roof_paint",
				PackedColorArray(Goods.STYLE[part].map(func(c): return Color(c[2]) if c[2] != "" else Color.WHITE))
			)
		paints[sway] = mat
	return paints[sway]


# Rooms, crops and things held in the hand keep their own colours on every island.
static func plain(sway := false) -> ShaderMaterial:
	var key := "plain%s" % sway
	if !paints.has(key):
		paints[key] = ShaderMaterial.new()
		paints[key].shader = preload("res://shaders/toy.gdshader")
		paints[key].set_shader_parameter("sway", 1.0 if sway else 0.0)
	return paints[key]


# Painted like the houses, but without snow, lamps and the season's leaves until somebody asks for them.
static func still() -> ShaderMaterial:
	var mat: ShaderMaterial = painted(false).duplicate()
	for part in ["strength", "snow", "night"]:
		mat.set_shader_parameter(part, 0.0)
	return mat


static func dress(look: Dictionary) -> void:
	for sway in [false, true]:
		var mat := painted(sway)
		mat.set_shader_parameter("leaf_a", Color(look.leaf[0]))
		mat.set_shader_parameter("leaf_b", Color(look.leaf[1]))
		for part in ["strength", "high", "snow", "night"]:
			mat.set_shader_parameter(part, look[part])
	if sea:
		for part in ["deep", "shallow", "shine"]:
			sea.set_shader_parameter(part, Color(look[part]))


static func ground_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/ground.gdshader")
	mat.set_shader_parameter("brush", brush())
	return mat


static func water(coast: Texture2D) -> ShaderMaterial:
	if !sea:
		sea = ShaderMaterial.new()
		sea.shader = preload("res://shaders/water.gdshader")
		sea.set_shader_parameter("brush", brush())
		sea.set_shader_parameter("coast", coast)
	return sea


static func flat() -> ShaderMaterial:
	if !paints.has("flat"):
		paints["flat"] = ShaderMaterial.new()
		paints["flat"].shader = preload("res://shaders/shade.gdshader")
	return paints["flat"]


# Afternoon sun from the left with a cool sky fill. The painted shadows follow the same angle.
static func light(root: Node, camera: Camera3D) -> DirectionalLight3D:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2f7f93")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = AMBIENT
	env.ambient_light_energy = AMBIENT_ENERGY
	camera.environment = env
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = SUN
	sun.light_color = SUN_COLOR
	sun.light_energy = SUN_ENERGY
	return sun


# The cloth of a nation's flag, hung where the pole of the model ends.
static var cloths := {}


static func flag(kind: String, still := false) -> MeshInstance3D:
	if !cloths.has(kind):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/flag.gdshader")
		mat.set_shader_parameter("sheet", preload("res://art/flags.webp"))
		var n := int(preload("res://domain/ground_data.gd").CATALOG[kind].flag)
		mat.set_shader_parameter("cell", Vector2(n % 16, n / 16))
		cloths[kind] = mat
	cloths[kind].set_shader_parameter("still", 1.0 if still else 0.0)
	var m := MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.orientation = PlaneMesh.FACE_Z
	sheet.size = Vector2(1.36, 1.02)
	sheet.subdivide_width = 14
	sheet.subdivide_depth = 4
	m.mesh = sheet
	m.material_override = cloths[kind]
	m.position = Vector3(.04 + .68, 2.62 - .51, 0)
	return m
