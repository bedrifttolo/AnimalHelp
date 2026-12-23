extends "res://views/person.gd"
# The player's own character: a body with hair, clothes and things of their choice hung on the same bones as everyone
# else, so it walks, waves, kneels and carries like the others.
const Robe = preload("res://domain/robe_data.gd")
const Kit = preload("res://views/village_kit.gd")
# Slots with their two colours. The same order as on the server.
const SLOTS = {"top": ["top1", "top2"], "low": ["low1", "low2"], "shoe": ["shoe1", ""], "hat": ["hat1", ""], "face": ["face1", ""], "extra": ["extra1", ""]}
static var models: Dictionary = {}
var skin := ShaderMaterial.new()
var parts: Dictionary = {}
var worn: Dictionary = {}


# What a look says, filled up with the ordinary beginning where something is missing or unknown.
static func whole(look: Dictionary) -> Dictionary:
	var full: Dictionary = Robe.START.duplicate()
	for k: String in full:
		if look.has(k):
			full[k] = look[k] if full[k] is String else int(look[k])
			if full[k] is String and full[k] != "" and !Robe.ALL.has(full[k]):
				full[k] = Robe.START[k]
	return full


func dress(look: Dictionary) -> void:
	var next := whole(look)
	if !bones:
		who = "me"
		var model: Node3D = load("res://art/robe/body.glb").instantiate()
		add_child(model)
		bones = model.find_children("*", "Skeleton3D", true, false)[0]
		eyes = ShaderMaterial.new()
		eyes.shader = preload("res://shaders/gaze.gdshader")
		skin.shader = preload("res://shaders/skin.gdshader")
		for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			part.material_override = eyes if part.name.to_lower().begins_with("eye") else skin
			if part.material_override == eyes:
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in bones.get_bone_count():
			ids[bones.get_bone_name(i)] = i
		base = bones.get_bone_rest(ids.hips).origin
		for k: String in PARTS:
			now[k] = Vector3.ZERO
	if next == worn:
		return
	worn = next
	skin.set_shader_parameter("paint", load("res://art/robe/skin%d.png" % clampi(worn.skin, 0, Robe.SKIN.size() - 1)))
	skin.set_shader_parameter("freckles", float(worn.freckles))
	eyes.set_shader_parameter("iris", Color(Robe.EYES[worn.eyes]))
	eyes.set_shader_parameter("skin", Color(Robe.SKIN[worn.skin]))
	eyes.set_shader_parameter("lash", float(worn.lash))
	var tint := Color(Robe.HAIRS[worn.tint])
	var hair: String = worn.hair
	# Caps cover the whole crown and need the flat version of the hair. The animals' hats sit on top of it.
	if worn.hat == "r_headscarf":
		hair = ""
	elif worn.hat != "" and hair != "" and (Robe.ALL[worn.hat].mode != "pet" or worn.hat == "r_santahat"):
		hair = Robe.ALL[hair].under
	elif worn.hat != "" and hair in ["r_afro", "r_curly", "r_spiky", "r_bun"]:
		hair = {"r_afro": "r_crop", "r_curly": "r_bob", "r_spiky": "r_short", "r_bun": "r_tail"}[hair]
	piece("hair", hair, tint, Color(Robe.CLOTH[7]))
	piece("brow", "brow", tint, tint)
	piece("beard", worn.beard, tint, tint)
	for slot: String in SLOTS:
		var a: int = worn[SLOTS[slot][0]]
		var b: int = worn[SLOTS[slot][1]] if SLOTS[slot][1] != "" else 0
		piece(slot, worn[slot], Color(Robe.CLOTH[a]), Color(Robe.CLOTH[b]))
	move(1.0)


func piece(slot: String, id: String, one: Color, two: Color) -> void:
	if parts.has(slot):
		parts[slot].queue_free()
		parts.erase(slot)
	if id == "":
		return
	if Robe.ALL.has(id) and Robe.ALL[id].mode == "pet":
		var hold := BoneAttachment3D.new()
		bones.add_child(hold)
		hold.bone_name = "head"
		var hat := MeshInstance3D.new()
		hold.add_child(hat)
		hat.mesh = Kit.mesh(Robe.ALL[id].model)
		hat.material_override = Kit.plain()
		hat.position = Vector3(0, .186, -.012) * 1.07
		hat.scale = Vector3.ONE * .212 * 1.07
		hat.rotation.x = -.06
		hat.layers = layer
		parts[slot] = hold
		return
	if !models.has(id):
		var scene: Node = load("res://art/robe/%s.glb" % id).instantiate()
		var found: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
		models[id] = [found.mesh, found.skin]
		scene.free()
	var m := MeshInstance3D.new()
	bones.add_child(m)
	m.mesh = models[id][0]
	m.skin = models[id][1]
	m.skeleton = NodePath("..")
	m.layers = layer
	var mat := ShaderMaterial.new()
	var own: bool = Robe.ALL.has(id) and Robe.ALL[id].mode == "own"
	mat.shader = preload("res://shaders/people.gdshader") if own else preload("res://shaders/dyed.gdshader")
	mat.set_shader_parameter("paint", load("res://art/robe/%s.png" % id))
	if !own:
		mat.set_shader_parameter("one", Vector3(one.r, one.g, one.b))
		mat.set_shader_parameter("two", Vector3(two.r, two.g, two.b))
		var t: Array = Robe.THIRDS.get(id, [1, 1, 1])
		mat.set_shader_parameter("three", Vector3(t[0], t[1], t[2]))
	m.material_override = mat
	parts[slot] = m


var layer := 1


func on_layer(n: int) -> void:
	layer = n
	super(n)
