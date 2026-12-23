extends Node3D
# A person with a skeleton: stands and shifts weight, walks, waves, kneels, reaches, listens, carries and blinks.
const People = preload("res://domain/people.gd")
const PARTS = ["hips", "spine", "chest", "neck", "head", "auL", "alL", "haL", "auR", "alR", "haR", "luL", "llL", "foL", "luR", "llR", "foR"]
static var looks: Dictionary = {}
var who := ""
var pose := "stand"
var speed := 0.0
var reduced := false
var clock := randf() * 30.0
var stride := randf() * 6.0
var wave := 0.0
var nod := 0.0
var cheer := 0.0
var gaze := 0.0
var blink := randf() * 3.0
var bones: Skeleton3D
var eyes: ShaderMaterial
var ids: Dictionary = {}
var base := Vector3.ZERO
var now: Dictionary = {}
var drop := Vector3.ZERO


func setup(id: String) -> void:
	who = id
	for c in get_children():
		remove_child(c)
		c.queue_free()
	if !looks.has(id):
		var skin := ShaderMaterial.new()
		skin.shader = preload("res://shaders/people.gdshader")
		skin.set_shader_parameter("paint", load("res://art/people/%s.png" % id))
		looks[id] = [load("res://art/people/%s.glb" % id), skin]
	var model: Node3D = looks[id][0].instantiate()
	add_child(model)
	bones = model.find_children("*", "Skeleton3D", true, false)[0]
	eyes = ShaderMaterial.new()
	eyes.shader = preload("res://shaders/gaze.gdshader")
	var about: Dictionary = People.ALL[id]
	eyes.set_shader_parameter("iris", Color(about.eyes))
	eyes.set_shader_parameter("skin", Color(about.skin))
	eyes.set_shader_parameter("lash", about.lash)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		part.material_override = eyes if part.name.to_lower().begins_with("eye") else looks[id][1]
		if part.material_override == eyes:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ids.clear()
	for i in bones.get_bone_count():
		ids[bones.get_bone_name(i)] = i
	base = bones.get_bone_rest(ids.hips).origin
	for k: String in PARTS:
		now[k] = Vector3.ZERO
	move(1.0)


# A hat for the feast, for those with nothing on their head and hair that leaves room for one.
const HATS = {"christmas": "e_santahat", "newyear": "e_partyhat", "easter": "e_bunnyears", "may": "e_paradehat", "midsummer": "e_sunwreath", "halloween": "e_witchhat", "harvest": "e_strawhat"}


func celebrate(feast: String) -> void:
	var old := bones.get_node_or_null("feast")
	if old:
		old.free()
	if !HATS.has(feast) or !People.ALL[who].hat:
		return
	var Kit := preload("res://views/village_kit.gd")
	var hold := BoneAttachment3D.new()
	hold.name = "feast"
	bones.add_child(hold)
	hold.bone_name = "head"
	var m := MeshInstance3D.new()
	hold.add_child(m)
	m.mesh = Kit.mesh(HATS[feast])
	m.material_override = Kit.plain()
	var h := .93 if People.ALL[who].child else 1.07
	m.position = Vector3(0, .186 * h, -.012 * h)
	m.scale = Vector3.ONE * .212 * h
	m.rotation.x = -.06


# Which camera layer the person is drawn on.
func on_layer(n: int) -> void:
	if n == 2:
		preload("res://views/contact_shadow.gd").attach(self, .79, .62, n)
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		part.layers = n


func height() -> float:
	return base.y * 2.62


func _process(dt: float) -> void:
	if bones and is_visible_in_tree():
		move(dt)


func move(dt: float) -> void:
	if !reduced:
		clock += dt
	var t := clock
	wave = maxf(0, wave - dt)
	nod = maxf(0, nod - dt)
	cheer = maxf(0, cheer - dt)
	var breath := sin(t * 1.7)
	# Weight moves slowly from one leg to the other.
	var lean := clampf(sin(t * .31) * 2.2, -1, 1)
	var p := {
		"hips": Vector3(0, 0, .035 * lean), "spine": Vector3(.01, 0, -.030 * lean), "chest": Vector3(.018 * breath, .03 * sin(t * .5), -.02 * lean),
		"neck": Vector3(.03, 0, 0), "head": Vector3(-.02 + .03 * sin(t * .9), .20 * sin(t * .43) * absf(sin(t * .17)) + gaze, .03 * sin(t * .6)),
		"auL": Vector3(-.04 + .02 * breath, 0, -.22), "alL": Vector3(-.26, 0, -.04), "haL": Vector3(.05, 0, .06),
		"auR": Vector3(-.04 - .02 * breath, 0, .22), "alR": Vector3(-.26, 0, .04), "haR": Vector3(.05, 0, -.06),
		"luL": Vector3(-.03 - .10 * maxf(0, -lean), 0, -.035 * lean), "llL": Vector3(.05 + .20 * maxf(0, -lean), 0, 0), "foL": Vector3(-.02 - .10 * maxf(0, -lean), .12, 0),
		"luR": Vector3(-.03 - .10 * maxf(0, lean), 0, -.035 * lean), "llR": Vector3(.05 + .20 * maxf(0, lean), 0, 0), "foR": Vector3(-.02 - .10 * maxf(0, lean), -.12, 0)
	}
	var low := Vector3(.012 * lean, -.004, 0)
	match pose:
		"kneel":
			low = Vector3(0, -base.y * .50, 0)
			p.luL = Vector3(-1.42, .10, 0)
			p.llL = Vector3(1.44, 0, 0)
			p.foL = Vector3(0, 0, 0)
			p.luR = Vector3(.06, -.08, 0)
			p.llR = Vector3(1.48, 0, 0)
			p.foR = Vector3(.55, 0, 0)
			p.spine.x = .16
			p.chest.x += .14
			p.head.x = -.06
			p.auL = Vector3(-.62 + .05 * breath, 0, -.10)
			p.alL = Vector3(-.75, 0, .10)
			p.auR = Vector3(-.78 - .05 * breath, 0, .12)
			p.alR = Vector3(-.55 + .08 * sin(t * 1.9), 0, -.10)
		"reach":
			p.spine.x = .14
			p.chest.x += .10
			p.head.x = .16
			p.auL = Vector3(-.72 + .05 * breath, 0, -.02)
			p.alL = Vector3(-.62, 0, .16)
			p.auR = Vector3(-.92 + .07 * sin(t * 2.1), 0, .02)
			p.alR = Vector3(-.44 + .10 * sin(t * 2.1), 0, -.16)
			p.haR = Vector3(.12 * sin(t * 4.2), 0, 0)
		"listen":
			p.spine.x = .12
			p.head = Vector3(.12, .06 * sin(t * .8), .12)
			p.auR = Vector3(-1.02, 0, .06)
			p.alR = Vector3(-.34, 0, -.20)
			p.auL = Vector3(-.30, 0, -.16)
			p.alL = Vector3(-1.25, 0, .55)
		"carry":
			p.auL = Vector3(-.42, 0, -.12)
			p.alL = Vector3(-1.22, 0, .16)
			p.auR = Vector3(-.42, 0, .12)
			p.alR = Vector3(-1.22, 0, -.16)
		"hips":
			p.auL = Vector3(.26, 0, .34)
			p.alL = Vector3(-.10, 0, -1.55)
			p.haL = Vector3(.2, 0, -.5)
		"point":
			p.auR = Vector3(-1.34, -.12, .06)
			p.alR = Vector3(-.12, 0, 0)
			p.haR = Vector3(-.05, 0, 0)
			p.auL = Vector3(.26, 0, .34)
			p.alL = Vector3(-.10, 0, -1.55)
			p.head.y = -.10
		"think":
			p.auR = Vector3(-.62, 0, .30)
			p.alR = Vector3(-2.05, 0, -.42)
			p.auL = Vector3(-.36, 0, -.10)
			p.alL = Vector3(-1.45, 0, .62)
			p.head = Vector3(-.06, .16, .10)
		"work":
			# Hammer blows: up slowly, down fast.
			var h := fposmod(t * 1.5, 1.0)
			var up := smoothstep(0.0, .62, h) * (1 - smoothstep(.66, .80, h))
			p.auR = Vector3(-.75 - 1.15 * up, 0, .08)
			p.alR = Vector3(-.70 - .55 * up, 0, -.05)
			p.auL = Vector3(-.70, 0, -.05)
			p.alL = Vector3(-.60, 0, .20)
			p.spine.x = .20 - .08 * up
			p.head.x = .14
	if speed > 0:
		stride += dt * (2.4 + speed * 3.9) / maxf(.55, base.y / .63)
		var s := sin(stride)
		var c := cos(stride)
		var big := clampf(.34 + speed * .20, .3, .85)
		p.luL = Vector3(-s * big, 0, 0)
		p.luR = Vector3(s * big, 0, 0)
		p.llL = Vector3(.12 + maxf(0, c) * big * 1.75, 0, 0)
		p.llR = Vector3(.12 + maxf(0, -c) * big * 1.75, 0, 0)
		p.foL = Vector3(s * big * .4 - .05, 0, 0)
		p.foR = Vector3(-s * big * .4 - .05, 0, 0)
		low = Vector3(0, -.012 - .016 * cos(stride * 2), 0)
		p.hips = Vector3(.03, -.10 * s, .03 * c)
		p.chest = Vector3(.05 + speed * .02, .16 * s, -.02 * c)
		p.head = Vector3(-.03, -.06 * s + gaze, 0)
		if pose != "carry":
			p.auL = Vector3(s * big * 1.0, 0, -.20)
			p.auR = Vector3(-s * big * 1.0, 0, .20)
			p.alL = Vector3(-.34 - .30 * maxf(0, -s), 0, 0)
			p.alR = Vector3(-.34 - .30 * maxf(0, s), 0, 0)
	if wave > 0:
		p.auR = Vector3(-.30, 0, -2.25)
		p.alR = Vector3(-.25, 0, -.42 + .42 * sin(t * 9))
		p.haR = Vector3(0, 0, -.18 * sin(t * 9 - .6))
		p.head.z = -.10
	if cheer > 0:
		var j := absf(sin(t * 7))
		p.auL = Vector3(-.2, 0, 2.35 + .2 * j)
		p.auR = Vector3(-.2, 0, -2.35 - .2 * j)
		low.y += .05 * j
		p.head.x = -.16
	if nod > 0:
		p.head.x += .16 * sin(t * 8)
	var k := 1.0 if reduced and dt < .5 or dt >= 1 else 1 - exp(-dt * (16.0 if speed > 0 else 7.0))
	for b: String in PARTS:
		now[b] = now[b].lerp(p[b], k)
		bones.set_bone_pose_rotation(ids[b], Quaternion.from_euler(now[b]))
	drop = drop.lerp(low, k)
	bones.set_bone_pose_position(ids.hips, base + drop)
	blink -= 0.0 if reduced else dt
	if blink < -.16:
		blink = randf_range(1.8, 5.2)
	eyes.set_shader_parameter("lid", 1.0 if blink < -.03 and blink > -.13 else .5 if blink < 0 else 0.0)
	eyes.set_shader_parameter("smile", 1.0 if cheer > 0 else .55 if wave > 0 else .25)
	eyes.set_shader_parameter("look", Vector2(clampf(gaze * .8 + .5 * sin(t * .43 + .5) * absf(sin(t * .17)), -.8, .8), -.12 if pose in ["kneel", "reach"] else 0.0))
