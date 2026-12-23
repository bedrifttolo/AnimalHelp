extends Node3D
# One dog or cat: soft body, painted coat, live eyes, and movement worked out from where the feet stand.
# Every joint rests without rotation, so all angles below are in the animal's own directions: x pitch, y yaw, z roll.
const Breeds = preload("res://domain/breeds.gd")
const Garments = preload("res://domain/garments.gd")
const LAYERS = 14
const CUTS = {"teddy": 1, "lion": 2, "curls": 3, "mohawk": 4}
# How long each hairstyle leaves the coat.
const CUT_LENGTH = {"natural": 1.0, "neat": .16, "teddy": .85, "fluffy": 2.1, "lion": 1.0, "curls": 1.5, "mohawk": 1.0, "braids": 1.0, "topknot": 1.0}
const LEGS = [["fu", "fl", "fp", "L"], ["fu", "fl", "fp", "R"], ["hu", "hl", "hp", "L"], ["hu", "hl", "hp", "R"]]
# hip and front: how far each end sinks, as shares of the height under the belly. tilt: extra pitch of the rump. neck, head: pitch.
# yaw: head turn. ff, rf: front and rear feet along the ground. bend: curve of the back. tail: pitch.
const POSES = {
	"stand": {},
	"look": {"yaw": .62, "neck": -.10},
	"sit": {"hip": 1.06, "front": -.04, "tilt": -.30, "head": -.10, "ff": -.02, "rf": .20, "wide": .03, "tail": -.95},
	"paw": {"hip": 1.06, "front": -.04, "tilt": -.30, "head": -.16, "ff": -.02, "rf": .20, "wide": .03, "tail": -.6, "lift": 1},
	"groom": {"hip": 1.06, "front": .06, "tilt": -.30, "neck": .42, "head": .62, "yaw": .22, "ff": -.02, "rf": .20, "wide": .03, "tail": -.95, "lift": 2},
	"scratch": {"hip": 1.04, "front": .02, "tilt": -.32, "neck": .12, "head": .16, "yaw": .5, "roll": .4, "rf": .20, "wide": .035, "tail": -.8, "lift": 3},
	"lie": {"hip": 1.0, "front": .97, "neck": -.12, "head": -.04, "ff": .20, "rf": .24, "wide": .02, "tail": -.80},
	"sleep": {"hip": 1.02, "front": 1.0, "neck": .70, "head": -.48, "yaw": .14, "ff": .21, "rf": .24, "wide": .02, "tail": -.95, "shut": 1},
	"curl": {"hip": 1.02, "front": 1.0, "neck": .66, "head": -.2, "yaw": .75, "roll": .3, "ff": .12, "rf": .24, "wide": .01, "bend": .46, "tail": -.8, "wrap": 1, "shut": 1},
	"sniff": {"front": .20, "neck": .92, "head": .05},
	"eat": {"front": .18, "neck": 1.02, "head": 0.0},
	"drink": {"front": .18, "neck": 1.02, "head": .05},
	"crouch": {"hip": .50, "front": .58, "neck": -.16, "ff": .06, "rf": .05, "tail": -.4},
	"bow": {"hip": -.02, "front": .84, "tilt": .08, "neck": -.66, "head": -.14, "ff": .20, "tail": .5},
	"stretch": {"hip": -.03, "front": .86, "tilt": .10, "neck": -.54, "ff": .24, "tail": .45},
	"knead": {"hip": .12, "front": .28, "neck": .30, "head": .1, "ff": .04},
	"shake": {"front": .05, "neck": .1},
	"beg": {"hip": 1.05, "front": -1.25, "tilt": -.45, "head": -.1, "rf": .22, "wide": .04, "tail": -.8, "lift": 4}
}
const KEYS = ["hip", "front", "tilt", "neck", "head", "yaw", "roll", "ff", "rf", "wide", "bend", "tail", "wrap", "shut"]
static var coats: Dictionary = {}
static var scenes: Dictionary = {}
static var bodies: Dictionary = {}
var breed: Dictionary = {}
var feline := false
var reduced := false
var pose := "stand"
var speed := 0.0
var greet := 0.0
var tail_phase := randf() * TAU
var tail_swing := .12
var joy := 0.0
var gaze := Vector2.ZERO
var clock := randf() * 40.0
var stride := randf()
var lap := 0.0
var idle := 0.0
var baby := false
var bones: Skeleton3D
var ids: Dictionary = {}
var rest: Dictionary = {}
var now: Dictionary = {}
var eye: ShaderMaterial
var gait := 0.0
var lid := 0.0
var leg := .34
var belly := .26
var size := 1.0
var sway := Vector2.ZERO
var facing := 0.0
var collar_: MeshInstance3D
var tag_: MeshInstance3D
var bow: Node3D
var fur: ShaderMaterial
var skins: Array[MeshInstance3D] = []
var hairs: Array[ShaderMaterial] = []
var strands: Array[MeshInstance3D] = []
var worn: Dictionary = {}
var pieces: Dictionary = {}
var bubbles: Array[MultiMeshInstance3D] = []
var knot: BoneAttachment3D
var state := {"hair": 0.0, "dirt": 0.0, "wet": 0.0, "foam": 0.0, "style": "natural"}


func setup(of: Dictionary, cat: bool, young := false, grounded := true, grown := -1.0) -> void:
	breed = of
	feline = cat
	baby = young
	leg = of.leg
	belly = of.belly
	for c in get_children():
		remove_child(c)
		c.queue_free()
	collar_ = null
	bow = null
	if !scenes.has(of.id):
		scenes[of.id] = load("res://art/pets/%s.glb" % of.id)
	var model: Node3D = scenes[of.id].instantiate()
	add_child(model)
	bones = model.find_children("*", "Skeleton3D", true, false)[0]
	ids.clear()
	rest.clear()
	for i in bones.get_bone_count():
		ids[bones.get_bone_name(i)] = i
		rest[bones.get_bone_name(i)] = bones.get_bone_rest(i).origin
	if !coats.has(of.id):
		var nose := StandardMaterial3D.new()
		nose.albedo_color = Color(of.nose)
		nose.roughness = .28
		nose.metallic_specular = .7
		coats[of.id] = nose
	fur = ShaderMaterial.new()
	fur.shader = preload("res://shaders/fur.gdshader")
	fur.set_shader_parameter("coat", load("res://art/pets/%s.png" % of.id))
	fur.set_shader_parameter("fluff", of.fluff)
	skins.clear()
	hairs.clear()
	strands.clear()
	bubbles.clear()
	knot = null
	worn = {}
	pieces = {}
	eye = ShaderMaterial.new()
	eye.shader = preload("res://shaders/eye.gdshader")
	eye.set_shader_parameter("iris", Color(of.eyes))
	eye.set_shader_parameter("skin", Color(of.coat))
	eye.set_shader_parameter("slit", .8 if cat and !young else 0.0)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var id := part.name.to_lower()
		part.material_override = eye if id.begins_with("eye") else coats[of.id] if id.begins_with("nose") else fur
		if part.material_override == fur:
			part.mesh = placed(part.mesh, "%s/%s" % [of.id, part.name])
			skins.append(part)
	for k: String in KEYS:
		now[k] = 0.0
	if grown < 0:
		grown = .66 if young else 1.0
	size = float(of.size) * grown
	scale = Vector3.ONE * size
	if grounded:
		preload("res://views/contact_shadow.gd").attach(self, .65 if cat else .82, 1.04 if cat else 1.28)
	if young:
		bones.set_bone_pose_scale(ids.head, Vector3.ONE * remap(grown, .34, 1.0, 1.42, 1.06))
	measure()
	look_after({}, false)
	settle_now()


# The same body, where every point also remembers its place when the animal stands still.
static func placed(from: Mesh, key: String) -> Mesh:
	if bodies.has(key):
		return bodies[key]
	var out := ArrayMesh.new()
	for i in from.get_surface_count():
		var parts := from.surface_get_arrays(i)
		var place := PackedFloat32Array()
		for v: Vector3 in parts[Mesh.ARRAY_VERTEX]:
			place.append_array([v.x, v.y, v.z])
		parts[Mesh.ARRAY_CUSTOM0] = place
		var flags := Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if parts[Mesh.ARRAY_BONES] and parts[Mesh.ARRAY_BONES].size() == parts[Mesh.ARRAY_VERTEX].size() * 8:
			flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts, [], {}, flags)
	bodies[key] = out
	return out


# Where clothes and short hair begin and end on this breed.
func measure() -> void:
	var f: Array = breed.fit
	var hip: Vector3 = rest.pelvis
	var shoulder: Vector3 = rest.pelvis + rest.spine + rest.chest
	var way := Vector3(0, f[4] - f[1], f[3] - f[0]).normalized()
	var numbers := {
		"part": Vector4(lerpf(hip.z, shoulder.z, .02), shoulder.z, belly * .80, leg * .52),
		"neck": Vector3(0, f[1], f[0]) - way * f[2] * .15, "lean": way,
		"roof": back_height(hip.z, shoulder.z)
	}
	for k: String in numbers:
		fur.set_shader_parameter(k, numbers[k])
	set_meta("fit", numbers)


func back_height(from: float, to: float) -> float:
	if !has_meta("roof_" + breed.id):
		var top := 0.0
		for skin in skins:
			for v: Vector3 in skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if absf(v.x) < .05 and v.z > lerpf(from, to, .3) and v.z < lerpf(from, to, .75):
					top = maxf(top, v.y)
		set_meta("roof_" + breed.id, top + .03)
	return get_meta("roof_" + breed.id)


# Coat, hair, water and foam. near adds single hairs, for the room where the animal fills the screen.
func look_after(life: Dictionary, near: bool) -> void:
	if !life.is_empty():
		state.hair = float(life.get("hair", 0)) / 100.0
		state.dirt = clampf((52.0 - float(life.get("coat", 100))) / 40.0, 0, 1)
		state.style = life.get("style", "natural")
	if near and strands.is_empty() and !skins.is_empty():
		grow()
	for m in strands:
		m.visible = near
	paint()


# Round soap bubbles that sit on the coat and follow the body. Small ones first, then more and bigger.
func lather() -> void:
	var from: Array = skins[0].mesh.surface_get_arrays(0)
	var points: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
	var ways: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
	var joints: PackedInt32Array = from[Mesh.ARRAY_BONES]
	var pull: PackedFloat32Array = from[Mesh.ARRAY_WEIGHTS]
	var per := joints.size() / points.size()
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var groups: Dictionary = {}
	for n in 420:
		var i := dice.randi_range(0, points.size() - 1)
		# Eyes, nose and paws stay free.
		if points[i].y < leg * .35 or points[i].distance_to(Vector3(0, breed.fit[4], breed.fit[3] + breed.fit[5] * .8)) < breed.fit[5] * .85:
			continue
		var best := i * per
		for j in per:
			if pull[i * per + j] > pull[best]:
				best = i * per + j
		var name_: String = skins[0].skin.get_bind_name(joints[best])
		var bone := bones.find_bone(name_) if name_ != "" else skins[0].skin.get_bind_bone(joints[best])
		if bone < 0:
			continue
		if !groups.has(bone):
			groups[bone] = []
		var r := lerpf(.008, .036, pow(dice.randf(), 2.4))
		var at := points[i] + ways[i] * r * .55
		groups[bone].append(Transform3D(Basis.from_scale(Vector3.ONE * r), bones.get_bone_global_rest(bone).affine_inverse() * at))
	var ball := SphereMesh.new()
	ball.radius = 1
	ball.height = 2
	ball.radial_segments = 14
	ball.rings = 8
	for bone: int in groups:
		var hold := BoneAttachment3D.new()
		bones.add_child(hold)
		hold.bone_name = bones.get_bone_name(bone)
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = ball
		many.instance_count = groups[bone].size()
		for i in many.instance_count:
			many.set_instance_transform(i, groups[bone][i])
		var m := MultiMeshInstance3D.new()
		m.multimesh = many
		m.material_override = preload("res://shaders/bubble.tres")
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hold.add_child(m)
		bubbles.append(m)


func grow() -> void:
	var fit: Dictionary = get_meta("fit")
	var f: Array = breed.fit
	for i in LAYERS:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/hair.gdshader")
		mat.set_shader_parameter("coat", fur.get_shader_parameter("coat"))
		mat.set_shader_parameter("coat_tone", fur.get_shader_parameter("coat_tone"))
		mat.set_shader_parameter("layer", (i + 1.0) / LAYERS)
		mat.set_shader_parameter("face", Vector4(0, f[4], f[3], f[5]))
		mat.set_shader_parameter("knee", leg * .5)
		for k: String in fit:
			mat.set_shader_parameter(k, fit[k])
		hairs.append(mat)
		for skin in skins:
			var m := MeshInstance3D.new()
			skin.get_parent().add_child(m)
			m.mesh = skin.mesh
			m.skin = skin.skin
			m.skeleton = skin.skeleton
			m.transform = skin.transform
			m.material_override = mat
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			strands.append(m)


# Hands the numbers to the coat. Called again and again while washing or cutting.
func paint() -> void:
	tie()
	var bare: bool = breed.id in ["sphynx"]
	var size_: float = (.004 + .012 * float(breed.fluff) + (.026 + .030 * float(breed.fluff)) * float(state.hair)) * float(CUT_LENGTH.get(state.style, 1.0))
	for k: String in ["dirt", "wet", "foam"]:
		fur.set_shader_parameter(k, state[k])
	fur.set_shader_parameter("swell", 0.0 if bare else minf(size_ * .28, .0085) * (1 - float(state.wet)))
	if float(state.foam) > 0 and bubbles.is_empty() and !strands.is_empty():
		lather()
	for m in bubbles:
		m.visible = float(state.foam) > .02
		m.multimesh.visible_instance_count = int(m.multimesh.instance_count * clampf(float(state.foam), 0, 1))
	for mat in hairs:
		mat.set_shader_parameter("size", 0.0 if bare else size_)
		mat.set_shader_parameter("cut", CUTS.get(state.style, 0))
		for k: String in ["dirt", "wet", "foam"]:
			mat.set_shader_parameter(k, state[k])


# Braids and the topknot are small shapes of their own on the head, tied with a ribbon.
func tie() -> void:
	if knot and (!is_instance_valid(knot) or knot.get_meta("style") != state.style):
		if is_instance_valid(knot):
			knot.queue_free()
		knot = null
	if knot or state.style not in ["braids", "topknot"] or !ids.has("head"):
		return
	knot = BoneAttachment3D.new()
	knot.set_meta("style", state.style)
	bones.add_child(knot)
	knot.bone_name = "head"
	var r: float = breed.fit[5]
	var base := bones.get_bone_global_rest(ids.head).origin
	var hair := StandardMaterial3D.new()
	hair.albedo_color = Color(breed.coat).darkened(.12)
	hair.roughness = 1
	hair.rim_enabled = true
	hair.rim = .35
	var ribbon := StandardMaterial3D.new()
	ribbon.albedo_color = Color("e85a86")
	ribbon.roughness = .6
	var ball := func(at: Vector3, big: Vector3, mat: Material, tip := 0.0):
		var m := MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		m.mesh.radial_segments = 18
		m.mesh.rings = 10
		m.material_override = mat
		knot.add_child(m)
		m.position = Vector3(0, breed.fit[4], breed.fit[3]) - base + at * r
		m.scale = big * r * 2
		m.rotation.z = tip
	if state.style == "topknot":
		ball.call(Vector3(0, 1.02, .05), Vector3(.20, .13, .20), ribbon)
		for i in 7:
			var a := TAU * i / 7.0
			ball.call(Vector3(sin(a) * .20, 1.32, .05 + cos(a) * .20), Vector3(.14, .30, .14), hair, -sin(a) * .5)
		ball.call(Vector3(0, 1.38, .05), Vector3(.17, .32, .17), hair)
	else:
		for side: float in [-1.0, 1.0]:
			for i in 5:
				ball.call(Vector3(side * (1.0 + .06 * sin(i * 1.4)), .22 - i * .24, .42), Vector3(.18 - i * .014, .15, .17 - i * .013), hair, side * (.5 if i % 2 else -.5))
			ball.call(Vector3(side * 1.02, -.94, .42), Vector3(.14, .08, .14), ribbon)
			ball.call(Vector3(side * 1.02, -1.10, .42), Vector3(.11, .16, .11), hair)


# Clothes by slot: neck, head and body. A garment is painted on and lifted from the coat; the rest hangs on a bone.
func dress(wear: Dictionary) -> void:
	if wear.hash() == worn.hash():
		return
	worn = wear.duplicate()
	for k: String in pieces:
		pieces[k].queue_free()
	pieces.clear()
	var f: Array = breed.fit
	var body: String = wear.get("body", "")
	var paint_: Array = Garments.ALL.get(body, [])
	for mat: ShaderMaterial in [fur] + hairs:
		mat.set_shader_parameter("cloth", 0.0 if paint_.is_empty() else 1.0)
	if !paint_.is_empty():
		var a := Color(paint_[0]).srgb_to_linear()
		var b := Color(paint_[1]).srgb_to_linear()
		fur.set_shader_parameter("cloth_a", Vector3(a.r, a.g, a.b))
		fur.set_shader_parameter("cloth_b", Vector3(b.r, b.g, b.b))
		fur.set_shader_parameter("pattern", int(paint_[2]))
	if body.ends_with("wings"):
		var top: Vector3 = rest.pelvis + rest.spine + rest.chest
		hang("wings", "e_" + body, "chest", Vector3(0, f[1] - f[2] * .2, top.z - .05), f[5] * 1.7, -.55)
	if wear.has("head"):
		hang("head", "e_" + wear.head, "head", Vector3(0, f[4], f[3]), f[5], 0)
	if wear.has("neck"):
		var base := bones.get_bone_global_rest(ids.neck).origin
		hang("neck", "e_" + wear.neck, "neck", Vector3(0, f[1], f[0]), f[2] * 1.06, atan2(f[3] - base.z, f[4] - base.y) * .75)
	if collar_:
		collar_.visible = !wear.has("neck")


func hang(slot: String, model: String, bone: String, at: Vector3, big: float, tip: float) -> void:
	var hold := BoneAttachment3D.new()
	bones.add_child(hold)
	hold.bone_name = bone
	var m := MeshInstance3D.new()
	hold.add_child(m)
	m.mesh = Garments.Kit.mesh(model)
	m.material_override = Garments.Kit.plain()
	m.position = at - bones.get_bone_global_rest(ids[bone]).origin
	m.rotation.x = tip
	m.scale = Vector3.ONE * big
	pieces[slot] = hold


# Jumps to the pose without a transition, for pictures and reduced motion.
func settle_now() -> void:
	var spec: Dictionary = POSES[pose]
	for k: String in KEYS:
		now[k] = float(spec.get(k, 0))
	lid = now.shut
	move(.0001)


func wear_collar(color: Color) -> void:
	if !collar_:
		var hold := BoneAttachment3D.new()
		bones.add_child(hold)
		hold.bone_name = "neck"
		collar_ = MeshInstance3D.new()
		hold.add_child(collar_)
		var ring := TorusMesh.new()
		var r: float = breed.fit[2]
		ring.inner_radius = r * .92
		ring.outer_radius = r * 1.10
		ring.rings = 24
		ring.ring_segments = 8
		collar_.mesh = ring
		var base := bones.get_bone_global_rest(ids.neck).origin
		collar_.position = Vector3(0, breed.fit[1], breed.fit[0]) - base
		collar_.scale = Vector3(1, 1.5, 1)
		collar_.rotation.x = atan2(breed.fit[3] - base.z, breed.fit[4] - base.y) * .75
		collar_.material_override = StandardMaterial3D.new()
		collar_.material_override.roughness = .7
		tag_ = MeshInstance3D.new()
		collar_.add_child(tag_)
		tag_.mesh = CylinderMesh.new()
		tag_.mesh.height = .008
		tag_.mesh.top_radius = .024
		tag_.mesh.bottom_radius = .024
		tag_.rotation.x = PI / 2
		tag_.position = Vector3(0, -.026, r * 1.06)
		tag_.material_override = StandardMaterial3D.new()
		tag_.material_override.albedo_color = Color("ffc93f")
		tag_.material_override.metallic = .4
		tag_.material_override.roughness = .35
	collar_.material_override.albedo_color = color
	collar_.visible = !worn.has("neck")


func wear_bow(on: bool) -> void:
	if on and !bow:
		var hold := BoneAttachment3D.new()
		bones.add_child(hold)
		hold.bone_name = "head"
		bow = Node3D.new()
		hold.add_child(bow)
		var base := bones.get_bone_global_rest(ids.head).origin
		bow.position = Vector3(breed.fit[5] * .55, breed.fit[4] + breed.fit[5] * .78, breed.fit[3] + breed.fit[5] * .25) - base
		bow.rotation = Vector3(-.35, .3, -.5)
		for side in [-1, 0, 1]:
			var part := MeshInstance3D.new()
			bow.add_child(part)
			part.mesh = SphereMesh.new()
			part.position.x = side * .055
			part.scale = Vector3(.045, .045, .04) if side == 0 else Vector3(.095, .066, .036)
			part.rotation.z = side * .35
			part.material_override = StandardMaterial3D.new()
			part.material_override.albedo_color = Color("f65857") if side else Color("ffca59")
			part.material_override.roughness = .6
	if bow:
		bow.visible = on


# Where a hand or an instrument meets the animal.
func spot(name: String) -> Vector3:
	var f: Array = breed.fit
	var at := Vector3.ZERO
	match name:
		"neck":
			at = bone_point("neck", Vector3(0, f[1] + .03, f[0] + f[2] * .9))
		"chest":
			at = bone_point("chest", (rest.pelvis + rest.spine + rest.chest) + Vector3(.10, -.04, .10))
		"ear":
			at = bone_point("head", Vector3(f[5] * .75, f[4] + f[5] * .55, f[3]))
		"mouth":
			at = bone_point("head", Vector3(0, f[4] - f[5] * .45, f[3] + f[5] * 1.1))
		"eyes":
			at = bone_point("head", Vector3(0, f[4] + f[5] * .15, f[3] + f[5]))
		"back":
			at = bone_point("spine", (rest.pelvis + rest.spine) + Vector3(.10, .06, 0))
		_:
			at = bones.global_transform * (bones.get_bone_global_pose(ids[name]).origin + Vector3(0, .02, .04))
	return at


func bone_point(name: String, at: Vector3) -> Vector3:
	return bones.global_transform * (bones.get_bone_global_pose(ids[name]) * (at - bones.get_bone_global_rest(ids[name]).origin))


func head_at() -> Vector3:
	return bones.global_transform * (bones.get_bone_global_pose(ids.head).origin + Vector3(0, breed.fit[5] * .5, 0))


func _process(dt: float) -> void:
	if !is_visible_in_tree() or !bones:
		return
	if reduced:
		if lap == 0:
			settle_now()
			lap = 1
		return
	# Skip distant idle poses more often than walking. Stagger the skeleton work.
	idle += dt
	var cam := get_viewport().get_camera_3d()
	if cam and cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		var interval := 1
		if cam.size > 24:
			interval = 2 if speed > .01 and cam.size < 50 else 3
		if interval > 1 and Engine.get_process_frames() % interval != get_instance_id() % interval:
			return
	move(idle)
	idle = 0.0


func turn(name: String, x: float, y := 0.0, z := 0.0) -> Quaternion:
	var q := Quaternion.from_euler(Vector3(x, y, z))
	bones.set_bone_pose_rotation(ids[name], q)
	return q


func move(dt: float) -> void:
	clock += dt
	greet = maxf(0, greet - dt)
	joy = maxf(0, joy - dt)
	var t := clock
	var blend := 1.0 - exp(-dt * 5.0)
	var spec: Dictionary = POSES[pose if speed <= 0 else "stand" if pose != "crouch" else "crouch"]
	for k: String in KEYS:
		now[k] = lerpf(now[k], float(spec.get(k, 0)), blend)
	gait = move_toward(gait, 1.0 if speed > 0 else 0.0, dt * 5)
	var pace := speed / maxf(.1, scale.x)
	var trot := pace > leg * 2.6
	var reach := leg * (1.95 if trot else 1.45)
	if speed > 0:
		stride = fmod(stride + dt * pace / reach, 1.0)
	var asleep: bool = now.shut > .5
	var breath := sin(t * (1.5 if asleep else 2.5))
	var beat := stride * TAU
	# Trunk: both ends sink on their own and the back follows.
	var hip := rest.pelvis as Vector3
	var shoulder := (rest.pelvis + rest.spine + rest.chest) as Vector3
	var long_ := shoulder.z - hip.z
	var hop := absf(sin(t * 8.5)) * .10 * minf(1, joy) if joy > 0 else 0.0
	var drop_h: float = now.hip * belly - (.012 * absf(sin(beat * (2 if trot else 1))) * gait) - hop
	var drop_f: float = now.front * belly - (.010 * absf(cos(beat * (2 if trot else 1))) * gait) - hop
	var pitch := asin(clampf((drop_f - drop_h) / long_, -.95, .95))
	var roll := sin(t * 27) * .20 if pose == "shake" else sin(beat) * .035 * gait
	var bend: float = now.bend + sin(beat) * .05 * gait
	var place := hip + Vector3(sin(beat) * .008 * gait, -drop_h + breath * .0022, -long_ * .10 * now.hip * float(pose in ["sit", "paw", "groom", "scratch", "beg"]))
	bones.set_bone_pose_position(ids.pelvis, place)
	var qp := turn("pelvis", pitch + now.tilt, -bend, roll)
	var qs := turn("spine", -now.tilt * .55, bend, -roll * .3)
	var qc := turn("chest", -now.tilt * .45, bend, roll * .6)
	var puff := 1 + .012 * breath
	bones.set_bone_pose_scale(ids.spine, Vector3(puff, puff, 1))
	bones.set_bone_pose_scale(ids.chest, Vector3(1 / puff, 1 / puff, 1))
	var tp := Transform3D(Basis(qp), place)
	var tc := tp * Transform3D(Basis(qs), rest.spine) * Transform3D(Basis(qc), rest.chest)
	# Head looks around on its own; the neck takes a third of every turn.
	var alive := 0.0 if asleep else 1.0
	var turn_y: float = now.yaw + (.16 * sin(t * .47) + .10 * sin(t * 1.13 + 2)) * alive * (1 - gait * .7) + gaze.x
	var nod: float = now.head + .05 * sin(t * .71) * alive + gaze.y
	var neck: float = now.neck - pitch * .62 + .04 * sin(beat * 2) * gait
	var tip_: float = now.roll + .06 * sin(t * .39) * alive
	match pose:
		"sniff":
			turn_y += .25 * sin(t * 1.7)
			nod += .05 * sin(t * 13)
		"eat":
			nod += .10 * sin(t * 6.5)
		"drink":
			nod += .05 * sin(t * 11)
		"groom":
			nod += .14 * sin(t * 5.2)
		"shake":
			tip_ += .45 * sin(t * 27 + 1)
		"scratch":
			nod += .05 * sin(t * 21)
	if greet > 0:
		nod -= .16 * minf(1, greet)
		tip_ += .22 * minf(1, greet) * sin(t * 1.1)
	turn("neck", neck, turn_y * .35, tip_ * .3)
	turn("head", nod - pitch * .30 * float(!asleep), turn_y * .65, tip_ * .7)
	turn("jaw", .10 + .05 * sin(t * 7) if joy > 0 and !feline else .12 * maxf(0, sin(t * 6.5)) if pose == "eat" else 0.0)
	# Ears trail the head, twitch now and then and fold back when the animal is unsure.
	var twitch := maxf(0, sin(t * 1.9 + 4) - .93) * 4.0 * alive
	var flap := sin(beat * 2 - .8) * .16 * gait + (sin(t * 27 - .9) * .7 if pose == "shake" else 0.0) + hop * 2.2
	var back := .35 if pose == "crouch" else 0.0
	turn("earL", -back + flap * .4, twitch * .5, flap + back * .4)
	turn("earR", -back + flap * .4, -maxf(0, sin(t * 1.3) - .95) * 5 * alive, -flap - back * .4)
	# Tail: a wave runs from root to tip.
	var wag := .04 if asleep else .13 if feline else .30
	var rate := .5 if asleep else 1.1 if feline else 6.0
	if greet > 0 or joy > 0:
		wag = .22 if feline else .62
		rate = 2.0 if feline else 13.0
	elif speed > 0:
		wag *= .8
	# Keep phase continuous as a greeting turns into a walk or a nap.
	tail_phase = fmod(tail_phase + dt * rate, TAU)
	tail_swing = lerpf(tail_swing, wag, blend)
	for i in 3:
		var level: float = (-pitch - now.tilt) * .8 if i == 0 else 0.0
		turn("tail%d" % (i + 1), level - now.tail * [1.0, .12, -.10][i] + .05 * sin(t * .8 - i), tail_swing * sin(tail_phase - i * .75) * [1, .8, 1.1][i] + now.wrap * [.7, .75, .7][i], 0)
	# Feet: planted during the first part of each stride, carried forward in the rest.
	for i in 4:
		var part: Array = LEGS[i]
		var fore := i < 2
		var side := 1.0 if part[3] == "L" else -1.0
		var root_: Vector3 = (rest.pelvis + rest.spine + rest.chest) if fore else rest.pelvis
		var up: Vector3 = rest[part[0] + part[3]]
		var low: Vector3 = rest[part[1] + part[3]]
		var paw: Vector3 = rest[part[2] + part[3]]
		var home := root_ + up + low + paw
		var foot := home + Vector3(side * now.wide, 0, (now.ff if fore else now.rf) * (leg / .34))
		var flex := 0.0
		if gait > 0:
			var offset: float = [0.0, .5, .5, 0.0][i] if trot else [.25, .75, 0.0, .5][i]
			var hold := .5 if trot else .64
			var u := fmod(stride + offset, 1.0)
			var span := reach * hold
			if u < hold:
				foot.z += lerpf(span / 2, -span / 2, u / hold) * gait
			else:
				var v := (u - hold) / (1 - hold)
				foot.z += lerpf(-span / 2, span / 2, v * v * (3 - 2 * v)) * gait
				foot.y += sin(v * PI) * leg * (.26 if trot else .19) * gait
				flex = sin(v * PI) * .9 * gait
		var lift := int(spec.get("lift", 0)) if speed <= 0 else 0
		if lift and now.hip > .4:
			if lift == 1 and i == 1:
				foot += Vector3(0, leg * (.72 + .05 * sin(t * 3)), leg * .62)
				flex = .5
			elif lift == 2 and i == 1:
				foot = tc * (rest.neck + Vector3(-.03, -.02 + .035 * sin(t * 5.2), leg * .52))
				flex = .8
			elif lift == 3 and i == 2:
				foot = tc * (rest.neck + Vector3(.13, -.05 + .02 * sin(t * 21), -.02))
			elif lift == 4 and fore:
				foot = tc * (up + Vector3(side * .01, -leg * .34 + .02 * sin(t * 3 + i), leg * .50))
				flex = .9
		if pose == "knead" and fore:
			foot.y += maxf(0, sin(t * 3.4 + (PI if i else 0.0))) * leg * .16
		if hop > 0:
			foot.y += hop * .85
		bend_leg(part, tc if fore else tp, up, low, paw, foot, flex)
	# Eyes: slow blinks for cats, quick ones for dogs, closed in sleep, smiling when greeted.
	var every := 5.6 if feline else 3.9
	var span_ := .75 if feline else .16
	var at := fmod(t, every)
	var goal: float = now.shut
	if at < span_ and !asleep:
		goal = sin(at / span_ * PI)
	lid = goal if at < span_ else lerpf(lid, goal, blend)
	eye.set_shader_parameter("lid", clampf(lid + (.16 if pose == "lie" else 0.0), 0, 1))
	eye.set_shader_parameter("smile", minf(1, maxf(greet, joy)) * .55)
	eye.set_shader_parameter("look", Vector2(sin(t * .47 + .4) * .5 + gaze.x, gaze.y * -.6))


# Upper and lower leg reach for the foot, knee on its natural side; the paw stays level.
func bend_leg(part: Array, body: Transform3D, up: Vector3, low: Vector3, paw: Vector3, foot: Vector3, flex: float) -> void:
	var to := body.affine_inverse() * foot - up
	var a := low.length()
	var b := paw.length()
	var d := clampf(to.length(), absf(a - b) + .004, a + b - .0015)
	to = to.normalized() * d
	var side := signf(low.y * paw.z - low.z * paw.y)
	var angle := acos(clampf((a * a + d * d - b * b) / (2 * a * d), -1, 1))
	var thigh := to.normalized().rotated(Vector3.RIGHT, -side * angle) * a
	var q1 := Quaternion(low.normalized(), thigh.normalized())
	var q2 := Quaternion(paw.normalized(), (q1.inverse() * (to - thigh)).normalized())
	bones.set_bone_pose_rotation(ids[part[0] + part[3]], q1)
	bones.set_bone_pose_rotation(ids[part[1] + part[3]], q2)
	var level := (body.basis.get_rotation_quaternion() * q1 * q2).inverse()
	bones.set_bone_pose_rotation(ids[part[2] + part[3]], level * Quaternion(Vector3.RIGHT, flex))
