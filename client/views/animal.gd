extends Node3D
# One dog or cat: soft body, painted coat, live eyes, and movement worked out from where the feet stand.
# Every joint rests without rotation, so all angles below are in the animal's own directions: x pitch, y yaw, z roll.
const Breeds = preload("res://domain/breeds.gd")
const Ages = preload("res://views/ages.gd")
const Garments = preload("res://domain/garments.gd")
const CAPS = ["beanie", "sunhat", "beret", "explorer", "captain", "santahat", "chickhood", "witchhat", "chefhat", "mushhat", "wizardhat", "pilothat", "tophat", "vikinghat"]
const CUTS = {"teddy": 1, "lion": 2, "curls": 3, "mohawk": 4}
# How long each hairstyle leaves the coat.
const CUT_LENGTH = {"natural": 1.0, "neat": .22, "teddy": .85, "fluffy": 1.9, "lion": 1.0, "curls": 1.25, "mohawk": 1.0, "braids": 1.0, "topknot": 1.0}
const LICK = preload("res://shaders/tongue.tres")
# The hair itself: these cuts are curled, and so is the coat of poodles and their like.
const HAIR = {"long": preload("res://art/pets/hair/long.png"), "curl": preload("res://art/pets/hair/curl.png"), "smooth": preload("res://art/pets/hair/smooth.png")}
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
	"beg": {"hip": 1.05, "front": -1.25, "tilt": -.45, "head": -.1, "rf": .22, "wide": .04, "tail": -.8, "lift": 4},
	# Play: gnawing between the paws, pulling, shaking the catch, wiggling before the leap and boxing with both paws.
	"chew": {"hip": 1.0, "front": .95, "neck": .16, "head": .22, "ff": .22, "rf": .24, "wide": .02, "tail": -.3},
	"tug": {"hip": .34, "front": .46, "tilt": .10, "neck": -.34, "head": -.05, "ff": .20, "rf": -.02, "wide": .03, "tail": .45},
	"thrash": {"front": .10, "neck": -.10, "head": .06, "wide": .04, "tail": .5},
	"wiggle": {"hip": .34, "front": .74, "tilt": .12, "neck": -.40, "head": .02, "ff": .12, "rf": .02, "wide": .02, "tail": .25},
	"box": {"hip": 1.05, "front": -1.05, "tilt": -.40, "head": .02, "rf": .22, "wide": .05, "tail": -.8, "lift": 5},
	# At ease: rolling on the back, legs straight out behind, a loaf with the paws tucked in, digging, and rubbing along something.
	"roll": {"over": 1, "neck": .62, "head": -.05, "yaw": .30, "tail": .2, "lift": 6},
	"sploot": {"hip": 1.06, "front": 1.0, "tilt": .02, "neck": .52, "head": -.42, "ff": .24, "rf": -.30, "wide": .035, "tail": -.55},
	"loaf": {"hip": 1.0, "front": .98, "neck": -.10, "head": .06, "ff": .035, "rf": .15, "wide": -.012, "tail": -.95, "wrap": .8, "doze": .45},
	"dig": {"hip": .02, "front": .40, "tilt": .04, "neck": .62, "head": .22, "tail": .45, "lift": 7},
	"kiss": {"hip": 1.0, "front": .92, "neck": -.16, "head": .16, "yaw": .86, "roll": .10, "ff": .20, "rf": .24, "wide": .02, "tail": -.6},
	"rub": {"hip": .02, "front": .04, "neck": -.16, "head": .10, "yaw": .46, "roll": .42, "bend": .16, "tail": .55}
}
const KEYS = ["hip", "front", "tilt", "neck", "head", "yaw", "roll", "ff", "rf", "wide", "bend", "tail", "wrap", "shut", "over", "doze"]
static var scenes: Dictionary = {}
static var gazes: Dictionary = {}
static var bodies: Dictionary = {}
static var roofs: Dictionary = {}
var breed: Dictionary = {}
var feline := false
var reduced := false
var pose := "stand"
var speed := 0.0
var greet := 0.0
var tail_phase := randf() * TAU
var tail_swing := .12
var joy := 0.0
# No, thank you: the head turns away and shakes a little.
var no := 0.0
# Something in the mouth, and the time left of a snap with the jaws.
var grip := false
var muzzle := Vector3.ZERO
var bite := 0.0
# A jump, set every frame by views/leap.gd. For the hind and the front end: how much the legs are off the ground, how deep it
# crouches, and how far the paws stand from their place under the body. rise is 1 on the way up and -1 on the way down,
# lean is nose up, and dash is 1 for a leap forward and 0 for a hop on the spot.
var aloft := Vector2.ZERO
var squat := Vector2.ZERO
var plant := Vector2.ZERO
var rise := 0.0
var lean := 0.0
var dash := 1.0
# How hard it landed, and how long ago. The legs give way by themselves.
var hit := 0.0
var since := 9.0
var gaze := Vector2.ZERO
# The side a friend is on (1 is the left), and how far gone on catnip it is.
var way := 1.0
var dizzy := 0.0
# A sore right front paw: 1 is held up and hardly put down. The bandage sits just above it.
var sore := 0.0
var wrap: MeshInstance3D
var clock := randf() * 40.0
var stride := randf()
var still_pose := ""
var trot_weight := 0.0
var excitement := 0.0
var idle := 0.0
var baby := false
# Grey hairs and a calmer way of standing, 0 to 1. Upright ears of a puppy still hang to the side.
var elder := 0.0
var droop := 0.0
var bones: Skeleton3D
var ids: Dictionary = {}
var rest: Dictionary = {}
var now: Dictionary = {}
var eye: ShaderMaterial
var nose: ShaderMaterial
var pant := 0.0
var heat := 0.0 # a dog that runs gets warm, and only then it pants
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
var tongue: MeshInstance3D
var lick := Vector2.ZERO
# Which of the colours of the breed this one has.
var variant := 0
var worn: Dictionary = {}
var pieces: Dictionary = {}
var bubbles: Array[MultiMeshInstance3D] = []
var knot: BoneAttachment3D
const Details = preload("res://views/details.gd")
var claws := {}
var whiskers: MeshInstance3D
# In the room, where the animal fills the screen.
var close := false
var state := {"nails": 0.0, "hair": 0.0, "dirt": 0.0, "wet": 0.0, "foam": 0.0, "style": "natural"}


# grown: the size beside a grown animal. old: 0 to 1, from the first grey hairs to a venerable age.
func setup(of: Dictionary, cat: bool, young := false, grounded := true, grown := -1.0, old := 0.0) -> void:
	still_pose = ""
	claws.clear()
	whiskers = null
	state = {"nails": 0.0, "hair": 0.0, "dirt": 0.0, "wet": 0.0, "foam": 0.0, "style": "natural"}
	joy = 0
	greet = 0
	gaze = Vector2.ZERO
	grip = false
	bite = 0
	gait = 0
	trot_weight = 0
	excitement = 0
	feline = cat
	baby = young
	elder = old
	if grown < 0:
		grown = .66 if young else 1.0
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
	var youth := Ages.youth(grown) if young else 0.0
	if youth > 0:
		of = Ages.reshape(of, bones, model.find_children("*", "MeshInstance3D", true, false), youth, cat)
	breed = of
	leg = of.leg
	belly = of.belly
	droop = .75 * youth if !cat and of.get("tall", false) else 0.0
	ids.clear()
	rest.clear()
	var tip: MeshInstance3D = model.find_child("nose", true, false)
	var nose_box := tip.get_aabb() if tip else AABB(Vector3(0, of.fit[4], of.fit[3] + of.fit[5]), Vector3.ZERO)
	muzzle = nose_box.get_center() * Vector3(0, 1, 1) + Vector3(0, -nose_box.size.y * .5 - of.fit[5] * .16, -of.fit[5] * .12)
	for i in bones.get_bone_count():
		ids[bones.get_bone_name(i)] = i
		rest[bones.get_bone_name(i)] = bones.get_bone_rest(i).origin
	var shape: String = of.get("shape", of.id)
	var corner := Vector3.ZERO
	var front := Vector3.ZERO
	if ids.has("lips"):
		corner = bones.get_bone_global_rest(ids.jaw).origin
		front = bones.get_bone_global_rest(ids.lips).origin
	nose = ShaderMaterial.new()
	nose.shader = preload("res://shaders/nose.gdshader")
	nose.set_shader_parameter("centre", nose_box.get_center())
	nose.set_shader_parameter("radius", nose_box.size.max(Vector3.ONE * .001) * .5)
	fur = ShaderMaterial.new()
	fur.shader = preload("res://shaders/fur.gdshader")
	fur.set_shader_parameter("coat", load("res://art/pets/%s.png" % of.id))
	fur.set_shader_parameter("smooth_hair", HAIR.smooth)
	fur.set_shader_parameter("bare", bool(of.bare))
	if front.x > 0:
		fur.set_shader_parameter("lips", Vector4(front.y, front.x, front.z, corner.z))
		fur.set_shader_parameter("smile", Vector4(.34 if cat else .40, .17 if cat else .09, nose_box.get_center().y, .56 if cat else .74))
	skins.clear()
	tongue = null
	bubbles.clear()
	knot = null
	worn = {}
	pieces = {}
	eye = ShaderMaterial.new()
	eye.shader = preload("res://shaders/eye.gdshader")
	eye.set_shader_parameter("slit", .8 if cat and !young else 0.0)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var id := part.name.to_lower()
		if id.begins_with("eye"):
			part.material_override = eye
			if !gazes.has(shape):
				gazes[shape] = eye_spot(part.mesh)
			fur.set_shader_parameter("eyes", gazes[shape])
			fur.set_shader_parameter("squint", .36 if cat else .42)
			continue
		part.mesh = placed(part.mesh, "%s/%s" % [shape, part.name])
		if id.begins_with("nose"):
			part.material_override = nose
		elif id.begins_with("tongue"):
			part.material_override = LICK
			tongue = part
			var box := part.mesh.get_aabb()
			# How long it is, and how far out it can hang.
			lick = Vector2(box.size.z, box.size.x * 1.55)
		else:
			part.material_override = fur
			skins.append(part)
	colour(0)
	for k: String in KEYS:
		now[k] = 0.0
	size = float(of.size) * grown
	scale = Vector3.ONE * size
	if grounded:
		preload("res://views/contact_shadow.gd").attach(self, .65 if cat else .82, 1.04 if cat else 1.28)
	fur.set_shader_parameter("grey", old)
	fur.set_shader_parameter("face", Vector4(0, of.fit[4], of.fit[3], of.fit[5]))
	eye.set_shader_parameter("haze", clampf(old * .8 - .4, 0, .3))
	measure()
	look_after({}, false)
	settle_now()


# One of the colours this breed really comes in: coat, marks, light areas, eyes and nose.
func colour(which: int) -> void:
	var rows: Array = breed.coats
	variant = posmod(which, rows.size())
	var c: Array = rows[variant]
	for i in 3:
		var k := Color(c[i + 1])
		fur.set_shader_parameter(["base", "mark", "pale"][i], Vector3(k.r, k.g, k.b))
	fur.set_shader_parameter("blend", int(c[5]))
	eye.set_shader_parameter("iris", Color(c[4]))
	eye.set_shader_parameter("skin", Color(c[1]))
	eye.set_shader_parameter("mark", Color(c[2]))
	eye.set_shader_parameter("pale", Color(c[3]))
	nose.set_shader_parameter("tone", Color(c[6]))
	if knot:
		knot.queue_free()
		knot = null
		tie()


# Where the left eye sits, and its radius.
static func eye_spot(mesh: Mesh) -> Vector4:
	var lo := Vector3.ONE * 9
	var hi := Vector3.ONE * -9
	for v: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if v.x > 0:
			lo = lo.min(v)
			hi = hi.max(v)
	var c := (lo + hi) / 2
	return Vector4(c.x, c.y, c.z, (hi.y - lo.y) / 2.12)


func coat_colour() -> Color:
	return Color(breed.coats[variant][1])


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
	var shape: String = breed.get("shape", breed.id)
	if !roofs.has(shape):
		var top := 0.0
		for skin in skins:
			for v: Vector3 in skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if absf(v.x) < .05 and v.z > lerpf(from, to, .3) and v.z < lerpf(from, to, .75):
					top = maxf(top, v.y)
		roofs[shape] = top + .03
	return roofs[shape]


# Coat, hair, water and foam. near adds single hairs, for the room where the animal fills the screen.
func look_after(life: Dictionary, near: bool) -> void:
	if !life.is_empty():
		state.nails = clampf(float(life.get("nails", 0)) / 100.0, 0, 1)
		state.hair = float(life.get("hair", 0)) / 100.0
		state.dirt = clampf((52.0 - float(life.get("coat", 100))) / 40.0, 0, 1)
		state.style = life.get("style", "natural")
		var healing: Dictionary = life.get("sore", {})
		var hurt: String = life.get("ill", "")
		sore = 1.0 if hurt in ["thorn", "shell", "sprain", "snowball", "claw"] else .55 if healing.get("spot", "") == "paw" else 0.0
		bandage(int(healing.get("wrap", 0)) > 0)
	if near and feline and !whiskers:
		whiskers = detail("head", Details.feelers(), muzzle + Vector3(0, .014, -.014))
		whiskers.scale = Vector3.ONE * breed.fit[5]
	if whiskers:
		whiskers.visible = near
	if near and state.nails > 0 and claws.is_empty():
		var form: Vector3 = breed.get("paw_form", Vector3.ONE)
		for limb in LEGS:
			var name_: String = limb[2] + limb[3]
			var front := name_.begins_with("fp")
			var toe: float = (.045 if front else .048) + breed.paw * (1.17 if front else 1.23)
			var base := bones.get_bone_global_rest(ids[name_]).origin
			var at := Vector3(base.x, .032 * form.y, base.z + toe * form.z)
			claws[name_] = detail(name_, Details.tips(), at)
	for key: String in claws:
		nail_length(key, state.nails if near else 0.0)
	close = near
	paint()


func detail(joint: String, mesh: Mesh, point: Vector3) -> MeshInstance3D:
	var anchor := BoneAttachment3D.new()
	bones.add_child(anchor)
	anchor.bone_name = joint
	var part := MeshInstance3D.new()
	anchor.add_child(part)
	part.mesh = mesh
	part.position = point - bones.get_bone_global_rest(ids[joint]).origin
	part.layers = skins[0].layers
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part


# Four turns of cloth above the right front paw. u is how far it has been wound.
func bandage(on: bool, u := 1.0) -> void:
	if !on:
		if wrap:
			wrap.visible = false
		return
	if !wrap:
		wrap = MeshInstance3D.new()
		bones.add_child(wrap)
		var key := "%s/wrap" % breed.get("shape", breed.id)
		if !bodies.has(key):
			var foot := bones.get_bone_global_rest(ids["fpR"]).origin
			var knee := bones.get_bone_global_rest(ids["flR"]).origin
			var limb := []
			for n: String in ["fpR", "flR", "fuR"]:
				for i in skins[0].skin.get_bind_count():
					if skins[0].skin.get_bind_name(i) == n or skins[0].skin.get_bind_bone(i) == ids[n]:
						limb.append(i)
			bodies[key] = Details.cloth(skins[0].mesh.surface_get_arrays(0), foot, knee, .010 + .026 * float(breed.fluff), breed.paw, limb)
		wrap.mesh = bodies[key]
		wrap.skin = skins[0].skin
		wrap.skeleton = wrap.get_path_to(bones)
		wrap.layers = skins[0].layers
		wrap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wrap.material_override = ShaderMaterial.new()
		wrap.material_override.shader = preload("res://shaders/bandage.gdshader")
	wrap.visible = true
	wrap.material_override.set_shader_parameter("wound", maxf(.04, u))


func nail_length(joint: String, amount: float) -> void:
	if !claws.has(joint):
		return
	var form: Vector3 = breed.get("paw_form", Vector3.ONE)
	var part: MeshInstance3D = claws[joint]
	part.visible = amount > (.22 if feline else .05)
	part.scale = form * float(breed.paw) * Vector3(1, 1, .17 + .51 * amount)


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


# Hands the numbers to the coat. Called again and again while washing or cutting.
func paint() -> void:
	tie()
	var fluffy := float(breed.fluff)
	var length: float = (.003 + .013 * fluffy + (.012 + .016 * fluffy) * float(state.hair)) * float(CUT_LENGTH.get(state.style, 1.0))
	var curly := float(breed.curly)
	var curled: bool = curly > .28 or state.style in ["curls", "teddy"]
	if curled:
		length = maxf(length, (.010 + .010 * maxf(curly, .6)) * (.85 + .40 * float(state.hair)))
	fur.set_shader_parameter("long_hair", HAIR.curl if curled else HAIR.long)
	fur.set_shader_parameter("size", 0.0 if breed.bare else length)
	fur.set_shader_parameter("shag", 0.0 if breed.bare else clampf((length - .0045) / .009, 0, 1))
	fur.set_shader_parameter("cut", CUTS.get(state.style, 0))
	for k: String in ["dirt", "wet", "foam"]:
		fur.set_shader_parameter(k, state[k])
	if close and float(state.foam) > 0 and bubbles.is_empty() and !skins.is_empty():
		lather()
	for m in bubbles:
		m.visible = close and float(state.foam) > .02
		m.multimesh.visible_instance_count = int(m.multimesh.instance_count * clampf(float(state.foam), 0, 1))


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
	hair.albedo_color = coat_colour().darkened(.12)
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
	fur.set_shader_parameter("cloth", 0.0 if paint_.is_empty() else 1.0)
	if !paint_.is_empty():
		var a := Color(paint_[0]).srgb_to_linear()
		var b := Color(paint_[1]).srgb_to_linear()
		fur.set_shader_parameter("cloth_a", Vector3(a.r, a.g, a.b))
		fur.set_shader_parameter("cloth_b", Vector3(b.r, b.g, b.b))
		fur.set_shader_parameter("pattern", int(paint_[2]))
	if body.ends_with("wings"):
		var top: Vector3 = rest.pelvis + rest.spine + rest.chest
		hang("wings", "e_" + body, "chest", Vector3(0, f[1] - f[2] * .2, top.z - .05), f[5] * 1.7, -.55)
	# Closed crowns gather upright ears and long hair underneath the brim.
	var cap: bool = wear.get("head", "") in CAPS
	var upright := (rest.earL as Vector3).y > float(f[5]) * 1.0
	fur.set_shader_parameter("hat", cap)
	if cap:
		droop = 0.0
	for ear in [ids.earL, ids.earR]:
		bones.set_bone_pose_scale(ear, Vector3(.7, .18, .75) if upright and cap else Vector3.ONE)
	if wear.has("head"):
		var high := float(f[5]) * (.13 if cap else .03)
		if wear.head in ["partyhat", "crown"]:
			high += float(f[5]) * .13
		hang("head", "e_" + wear.head, "head", Vector3(0, f[4] + high, f[3]), f[5] * (1.06 if cap else 1.0), 0)
	if bow:
		bow.visible = bow.visible and !wear.has("head")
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
		bow.visible = on and !worn.has("head")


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
		"lobe":
			at = bone_point("head", Vector3(f[5] * .78, f[4] + f[5] * .98, f[3] - f[5] * .06))
		"brow":
			at = bone_point("head", Vector3(f[5] * .12, f[4] + f[5] * .92, f[3] + f[5] * .55))
		"mouth":
			at = bone_point("head", Vector3(0, f[4] - f[5] * .45, f[3] + f[5] * 1.1))
		"bite":
			# Just behind and under the nose, where the jaws meet. Measured on each breed's own muzzle.
			at = bone_point("head", muzzle)
		"belly":
			at = bone_point("spine", (rest.pelvis + rest.spine) + Vector3(.11, -belly * .30, .04))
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
		if still_pose != pose:
			settle_now()
			still_pose = pose
		return
	still_pose = ""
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


# The front paws have just reached the ground.
func land(hard: float) -> void:
	hit = hard
	since = 0.0


# Up from a to b, and gone again at c.
static func bump(t: float, a: float, b: float, c: float) -> float:
	return smoothstep(a, b, t) * (1 - smoothstep(b, c, t))


func turn(name: String, x: float, y := 0.0, z := 0.0) -> Quaternion:
	var q := Quaternion.from_euler(Vector3(x, y, z))
	bones.set_bone_pose_rotation(ids[name], q)
	return q


func move(dt: float) -> void:
	clock += dt
	greet = maxf(0, greet - dt)
	joy = maxf(0, joy - dt)
	no = maxf(0, no - dt)
	bite = maxf(0, bite - dt)
	var t := clock
	since += dt
	var blend := 1.0 - exp(-dt * 5.0)
	var flying := maxf(aloft.x, aloft.y)
	# In the air nothing is left of the pose from before the jump.
	var quick := 1.0 - exp(-dt * (5.0 + 16.0 * flying))
	var spec: Dictionary = POSES[pose if speed <= 0 else "stand" if pose != "crouch" else "crouch"]
	for k: String in KEYS:
		now[k] = lerpf(now[k], float(spec.get(k, 0)), quick)
	gait = lerpf(gait, smoothstep(.0, .24, speed), 1.0 - exp(-dt * 12))
	var pace := speed / maxf(.1, scale.x)
	trot_weight = lerpf(trot_weight, smoothstep(2.05, 3.2, pace / leg), 1.0 - exp(-dt * 6))
	var reach := leg * lerpf(1.45, 1.95, trot_weight)
	if speed > 0:
		stride = fmod(stride + dt * pace / reach, 1.0)
	var asleep: bool = now.shut > .5
	var breath := sin(t * (1.5 if asleep else 2.5))
	var beat := stride * TAU
	# Trunk: both ends sink on their own and the back follows.
	var hip := rest.pelvis as Vector3
	var shoulder := (rest.pelvis + rest.spine + rest.chest) as Vector3
	var long_ := shoulder.z - hip.z
	# Joy is in the ears, face and tail. Paws stay on the table or floor.
	excitement = lerpf(excitement, minf(joy, 1.0), blend)
	var hop: float = excitement * .008 * sin(t * 5.0) * (1.0 - now.shut)
	var drop_h: float = now.hip * belly - (.012 * lerpf(sin(beat) ** 2, sin(beat * 2) ** 2, trot_weight) * gait) - hop
	var drop_f: float = now.front * belly - (.010 * lerpf(cos(beat) ** 2, sin(beat * 2 - .3) ** 2, trot_weight) * gait) - hop
	if flying > 0 or squat != Vector2.ZERO or since < .5:
		# The end that stands on the ground carries the other: the hind end when it takes off, the front when it lands.
		var give := squat + hit * Vector2(.42 * bump(since, .07, .17, .40), .50 * bump(since, 0, .07, .26))
		var rear := sin(lean) * long_
		drop_h += give.x * leg * .55 + rear * (.5 - .5 * rise)
		drop_f += give.y * leg * .55 - rear * (.5 + .5 * rise)
	var spare := sore * float(pose in ["stand", "look", "sniff"] or speed > 0) * (1.0 - flying)
	var limp := 0.0
	if spare > 0 and gait > 0:
		# Up with the head and the shoulder while the sore paw is on the ground, down on the good one.
		limp = sin(clampf(fmod(stride + lerpf(.75, 1.0, trot_weight), 1.0) / lerpf(.64, .5, trot_weight), 0, 1) * PI) * gait * spare
		drop_f += leg * (.055 * gait * spare - .11 * limp)
	# The back is stretched when it pushes off and round when the legs are gathered.
	var arch := flying * dash * lerpf(.10, -.20, smoothstep(.95, .1, rise))
	var pitch := asin(clampf((drop_f - drop_h) / long_, -.95, .95))
	var roll := sin(t * 27) * .20 if pose == "shake" else sin(t * 21) * .07 if pose == "thrash" else sin(beat) * .035 * gait
	var bend: float = now.bend + sin(beat) * .05 * gait + (.15 * sin(t * 15) if pose == "wiggle" else 0.0)
	var over: float = smoothstep(0, 1, now.over)
	if over > .01:
		# Over on the back, wriggling from side to side. The back rests on the ground.
		roll += over * (PI * .94 + .20 * sin(t * 3.1))
		bend += over * .16 * sin(t * 3.1 + .6)
		drop_h = lerpf(drop_h, hip.y - (float(get_meta("fit").roof) - .03 - hip.y) * .96, over)
	var place := hip + Vector3(sin(beat) * .008 * gait, -drop_h + breath * .0022, -long_ * .10 * now.hip * float(pose in ["sit", "paw", "groom", "scratch", "beg", "box"]))
	bones.set_bone_pose_position(ids.pelvis, place)
	var qp := turn("pelvis", pitch + now.tilt + arch, -bend, roll)
	var twist := roll - over * PI * .94
	var qs := turn("spine", -(now.tilt + arch) * .55, bend, -twist * .3)
	var qc := turn("chest", -(now.tilt + arch) * .45, bend, twist * .6)
	var puff := 1 + .012 * breath
	bones.set_bone_pose_scale(ids.spine, Vector3(puff, puff, 1))
	bones.set_bone_pose_scale(ids.chest, Vector3(1 / puff, 1 / puff, 1))
	var tp := Transform3D(Basis(qp), place)
	var tc := tp * Transform3D(Basis(qs), rest.spine) * Transform3D(Basis(qc), rest.chest)
	# Head looks around on its own; the neck takes a third of every turn.
	var alive := 0.0 if asleep else 1.0
	var turn_y: float = now.yaw * (way if pose == "kiss" else 1.0) + (.16 * sin(t * .47) + .10 * sin(t * 1.13 + 2)) * alive * (1 - gait * .7) + gaze.x
	var nod: float = now.head + .05 * sin(t * .71) * alive + gaze.y - .16 * limp + .10 * spare * (1.0 - gait)
	# The oldest carry the head a little lower.
	var neck: float = now.neck - pitch * .62 + .04 * sin(beat * 2) * gait + (.20 * elder * alive if pose in ["stand", "sit", "lie"] else 0.0)
	var tip_: float = now.roll + .06 * sin(t * .39) * alive
	# An ear tracks a sound, then the head tips to listen. A sleepy pet yawns.
	var listen := smoothstep(.66, .99, sin(t * .91)) if pose in ["stand", "sit"] and speed == 0 and no <= 0 else 0.0
	var yawn := smoothstep(.83, .995, sin(t * .46)) if pose == "lie" and !grip and bite <= 0 else 0.0
	tip_ += listen * (.21 if feline else .30) * cos(t * .43)
	nod -= .27 * yawn
	match pose:
		"sniff":
			turn_y += .25 * sin(t * 1.7)
			nod += .05 * sin(t * 13)
		"eat":
			nod += .10 * sin(t * 6.5)
		"drink":
			nod += .05 * sin(t * 11)
		"groom", "kiss":
			nod += .14 * sin(t * 5.2)
		"shake":
			tip_ += .45 * sin(t * 27 + 1)
		"scratch":
			nod += .05 * sin(t * 21)
		"chew":
			# First with one side of the mouth, then the other.
			nod += .10 * sin(t * 7.5)
			tip_ += .42 * sin(t * .9)
			turn_y += .18 * sin(t * .9)
		"tug":
			turn_y += .20 * sin(t * 15) * smoothstep(-.2, .5, sin(t * 2.1))
			nod += .10 * sin(t * 4.2)
		"dig":
			nod += .10 * sin(t * 12)
			turn_y += .12 * sin(t * 1.3)
		"roll":
			turn_y += .34 * sin(t * 1.5)
		"rub":
			turn_y += .20 * sin(t * 1.4)
			tip_ += .16 * sin(t * 1.4 + .8)
		"thrash":
			var hard := smoothstep(-.35, .2, sin(t * 2.6))
			turn_y += .62 * sin(t * 21) * hard
			tip_ += .30 * sin(t * 21 + .8) * hard
	if bite > 0:
		nod += .26 * sin(bite * 17)
	if greet > 0:
		nod -= .16 * minf(1, greet)
		tip_ += .22 * minf(1, greet) * sin(t * 1.1)
	if no > 0:
		var u := smoothstep(0, .25, no) * smoothstep(0, .25, 1.5 - no)
		turn_y += u * (.52 + .20 * sin(no * 13))
		nod -= .10 * u
	if over > .05:
		neck += over * lift_head(tc, neck, nod, turn_y, tip_)
	turn("neck", neck, turn_y * .35, tip_ * .3)
	turn("head", nod - pitch * .30 * float(!asleep), turn_y * .65, tip_ * .7)
	# The mouth is shut. Only a dog that has been running or playing for a while pants, until it has cooled down.
	if !feline:
		heat = clampf(heat + dt * (.11 if trot_weight > .5 else .07 if excitement > .5 else -.06), 0, 1)
		pant = lerpf(pant, smoothstep(.45, .80, heat), blend * .5) * (1.0 - now.shut)
	var jaw := pant * (.20 + .035 * sin(t * 15))
	if bite > 0:
		jaw = .48 * maxf(0, sin(bite * 17 + .6))
	elif pose == "chew":
		jaw = .10 + .26 * maxf(0, sin(t * 7.5))
	elif grip:
		jaw = .19
	elif pose == "eat":
		jaw = .24 * maxf(0, sin(t * 6.5))
	elif pose == "drink":
		jaw = .13 * maxf(0, sin(t * 11))
	turn("jaw", jaw + .47 * yawn)
	fur.set_shader_parameter("open", jaw + .47 * yawn)
	# The tongue stays behind the teeth until it is needed.
	if tongue:
		# Most of the time the tongue stays in the mouth. Now and then it slides out a little.
		var out := pant * .75 * smoothstep(.1, .6, sin(t * .8)) if !grip and bite <= 0 and pose not in ["chew", "eat", "tug", "thrash"] else 0.0
		if pose == "drink":
			out = .7 * maxf(0, sin(t * 11))
		elif pose in ["groom", "kiss"]:
			out = .8 * maxf(0, sin(t * 5.2))
		tongue.visible = jaw + yawn > .02
		tongue.set_instance_shader_parameter("reach", Vector3(lick.x, lick.y, out * (.92 + .08 * sin(t * 15))))
		var mouth := bones.get_bone_global_pose(ids.jaw).basis.orthonormalized()
		tongue.set_instance_shader_parameter("way", mouth.z)
		tongue.set_instance_shader_parameter("upward", mouth.y)
	# Ears trail the head, twitch now and then and fold back when the animal is unsure.
	var twitch := maxf(0, sin(t * 1.9 + 4) - .93) * 4.0 * alive
	var flap: float = sin(beat * 2 - .8) * .16 * gait + (sin(t * 27 - .9) * .7 if pose == "shake" else 0.0) + hop * 2.2
	var back := .35 if pose == "crouch" else 0.0
	# On the way down the ears are blown upwards, and the tail keeps the balance.
	flap -= flying * rise * (.12 if feline else .42)
	turn("earL", -back + flap * .4 + droop * .3, twitch * .5 + .28 * listen, flap + back * .4 - droop)
	turn("earR", -back + flap * .4 + droop * .3, -maxf(0, sin(t * 1.3) - .95) * 5 * alive, -flap - back * .4 + droop)
	# Tail: a wave runs from root to tip.
	var wag := .04 if asleep else .13 if feline else .30
	var rate := .5 if asleep else 1.1 if feline else 6.0
	if greet > 0 or joy > 0 or pose in ["tug", "thrash", "chew"]:
		wag = .22 if feline else .62
		rate = 2.0 if feline else 13.0
	elif speed > 0:
		wag *= .8
	# Keep phase continuous as a greeting turns into a walk or a nap.
	tail_phase = fmod(tail_phase + dt * rate, TAU)
	tail_swing = lerpf(tail_swing, wag, blend)
	for i in 3:
		var level: float = (-pitch - now.tilt) * .8 if i == 0 else 0.0
		turn("tail%d" % (i + 1), level + flying * dash * rise * .22 - now.tail * [1.0, .12, -.10][i] + .05 * sin(t * .8 - i), tail_swing * sin(tail_phase - i * .75) * [1, .8, 1.1][i] + now.wrap * [.7, .75, .7][i], 0)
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
			var offset := lerpf([.25, .75, 0.0, .5][i], [.5, 1.0, 0.0, .5][i], trot_weight)
			var hold := lerpf(.64, .5, trot_weight)
			var u := fmod(stride + offset, 1.0)
			var span := reach * hold
			if u < hold:
				foot.z += lerpf(span / 2, -span / 2, u / hold) * gait
			else:
				var v := (u - hold) / (1 - hold)
				foot.z += lerpf(-span / 2, span / 2, v * v * (3 - 2 * v)) * gait
				foot.y += sin(v * PI) * leg * lerpf(.19, .26, trot_weight) * gait
				flex = sin(v * PI) * .9 * gait
		var lift := int(spec.get("lift", 0)) if speed <= 0 else 0
		if lift == 7 and fore:
			# Digging: reach out, scrape back, one paw at a time.
			var w := fmod(t * 2.6 + (.5 if i else 0.0), 1.0)
			foot += Vector3(0, leg * .34 * sin(clampf(w / .45, 0, 1) * PI), leg * (lerpf(-.10, .52, smoothstep(0, .45, w)) if w < .45 else lerpf(.52, -.10, (w - .45) / .55)))
			flex = .7 * float(w < .45)
		elif lift == 6 or over > .05:
			# Paws in the air, bent and a little loose.
			var from: Transform3D = tc if fore else tp
			var air := from * (up + Vector3(side * .03 + .02 * sin(t * 3.1 + i), -leg * (.60 + .06 * sin(t * 2.6 + i * 1.7)), leg * (.20 if fore else -.06)))
			foot = foot.lerp(air, over)
			flex = .9 * over
		elif lift and now.hip > .4:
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
			elif lift == 5 and fore:
				# Left, right, left: quick taps in front of the nose.
				var hit := maxf(0, sin(t * 9 + (PI if i else 0.0)))
				foot = tc * (up + Vector3(side * .01, -leg * (.36 - .52 * hit), leg * (.42 + .48 * hit)))
				flex = .9 - .5 * hit
		if i == 1 and spare > 0:
			foot.y += leg * spare * lerpf(.26 + .02 * sin(t * 2.3), .035, gait)
			foot.z += leg * spare * .07 * (1.0 - gait)
			flex = maxf(flex, .55 * spare * (1.0 - gait))
		if pose == "knead" and fore:
			foot.y += maxf(0, sin(t * 3.4 + (PI if i else 0.0))) * leg * .16
		var off_ := aloft.y if fore else aloft.x
		foot.z += (plant.y if fore else plant.x) * (1.0 - gait)
		if off_ > 0:
			foot = foot.lerp(flight(tc if fore else tp, up, fore, side), off_)
			flex = lerpf(flex, bent(fore), off_)
		bend_leg(part, tc if fore else tp, up, low, paw, foot, flex)
	aloft = aloft.move_toward(Vector2.ZERO, dt * 7)
	squat = squat.move_toward(Vector2.ZERO, dt * 4)
	plant = plant.move_toward(Vector2.ZERO, dt * 2)
	lean = move_toward(lean, 0, dt * 4)
	# Eyes: slow blinks for cats, quick ones for dogs, closed in sleep, smiling when greeted.
	var every := 5.6 if feline else 3.9
	var span_ := .75 if feline else .16
	var at := fmod(t, every)
	var goal: float = maxf(now.shut, yawn * .95)
	if at < span_ and !asleep:
		goal = sin(at / span_ * PI)
	goal = maxf(goal, now.doze)
	lid = goal if at < span_ else lerpf(lid, goal, blend)
	eye.set_shader_parameter("lid", clampf(lid + (.16 if pose == "lie" else 0.0), 0, 1))
	eye.set_shader_parameter("focus", listen * .65 + excitement * .35 + dizzy * 3.2)
	eye.set_shader_parameter("smile", minf(1, maxf(greet, excitement)) * .55)
	eye.set_shader_parameter("look", Vector2(sin(t * .47 + .4) * .5 + gaze.x, gaze.y * -.6))


# Where a paw is in the air. In a leap the front paws fold up at once and reach for the ground long before it comes; the hind
# legs stay stretched out behind, are drawn up under the belly and swing forward last. In a hop on the spot all four hang loose.
func flight(trunk: Transform3D, up: Vector3, fore: bool, side: float) -> Vector3:
	var down := .95
	var ahead := .06
	if fore:
		var reach := smoothstep(-.10, -.75, rise)
		var tuck := smoothstep(1, .55, rise) * (1 - reach)
		down = .90 - .46 * tuck - .08 * reach
		ahead = .06 + .14 * tuck + .42 * reach
	else:
		var push := smoothstep(.15, .85, rise)
		var swing := smoothstep(-.25, -.95, rise)
		down = .52 + .36 * push + .24 * swing
		ahead = -.52 * push + .24 * swing
	var loose := .92 - .34 * (1 - rise * rise)
	return trunk * (up + Vector3(side * .012, -leg * lerpf(loose, down, dash), leg * lerpf(.14 if fore else .02, ahead, dash)))


# How far the paw itself is bent back.
func bent(fore: bool) -> float:
	if fore:
		return lerpf(.35, 1.05 * smoothstep(1, .55, rise) * (1 - smoothstep(-.10, -.75, rise)), dash)
	return lerpf(.35, .95 * smoothstep(.15, .85, rise) + .45 * (1 - rise * rise), dash)


# On its back the animal bends its neck until the head rests on the ground, and not in it.
func lift_head(chest: Transform3D, neck: float, nod: float, side: float, tip: float) -> float:
	var middle := Vector3(0, breed.fit[4], breed.fit[3]) - bones.get_bone_global_rest(ids.head).origin
	var skull := Basis(Quaternion.from_euler(Vector3(nod, side * .65, tip * .7))) * middle
	var lo := 0.0
	var hi := 1.7
	for i in 7:
		var a := (lo + hi) * .5
		var q := Basis(Quaternion.from_euler(Vector3(neck + a, side * .35, tip * .3)))
		if (chest * (rest.neck + q * (rest.head + skull))).y < float(breed.fit[5]) * 1.02:
			lo = a
		else:
			hi = a
	return hi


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
