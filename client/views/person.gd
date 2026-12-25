extends Node3D
# A person: a skeleton that stands and shifts weight, walks, waves, kneels, reaches, listens, carries and blinks, and
# everything they wear hung on it. Players, helpers and visitors are all made from the same wardrobe.
const People = preload("res://domain/people.gd")
const Robe = preload("res://domain/robe_data.gd")
const Face = preload("res://domain/face.gd")
const PARTS = ["hips", "spine", "chest", "neck", "head", "auL", "alL", "haL", "auR", "alR", "haR", "luL", "llL", "foL", "luR", "llR", "foR"]
# Which colours of a look belong to which slot. The same order as on the server.
const SLOTS = {
	"top": ["top1", "top2"], "low": ["low1", "low2"], "shoe": ["shoe1", "shoe2"], "hat": ["hat1", "hat2"], "face": ["face1", "face2"], "extra": ["extra1", "extra2"], "over": ["over1", "over2"],
	"sock": ["sock1", "sock2"], "drop": ["drop1", ""], "neck": ["neck1", "neck2"], "wrist": ["wrist1", "wrist2"], "back": ["back1", "back2"]
}
const METALS = {"gold": Color("dcb25c"), "silver": Color("d6dade"), "rose": Color("e0a088"), "black": Color("3a3a40")}
# Shoes the foot shows in, gloves that go over the whole hand, and trousers wide enough to hang outside a boot.
const BARE = ["sandal", "flipflop", "barefoot", "ballet", "maryjane", "loafer", "clog", "slipper", "slipon", "bunnyslipper", "pawslipper"]
# Layers without a lining.
const FRILLS = ["tutu", "tutudress", "tiered", "pleated", "princess", "bunad", "b_cape", "b_cloak"]
const GLOVES = ["w_gloves", "w_mittens", "w_rubbergloves"]
# How much each kind of cloth creases, what sits tight, and what ends in a ribbed band.
const CREASES = {0: 1.0, 1: .55, 2: .5, 3: 1.05, 4: .8, 5: 1.0, 6: 1.15, 7: .55, 8: 1.2, 9: .3, 10: .7, 11: .4, 12: .15}
const TIGHT = ["leggings", "bike", "tank", "basket", "slim", "swimsuit"]
const RIBBED = ["hoodie", "sweatshirt", "sweater", "vsweater", "turtle", "cowl", "knitvest", "openhoodie", "cardigan", "longcardigan", "bomber", "varsity", "fleece", "track", "joggers", "sweats", "sweaterdress", "tee", "loosetee", "longsleeve", "raglan", "henley"]
const LOOSE = ["wide", "flared", "balloon", "culottes", "chaps", "sweats", "cargo", "straight", "longskirt", "midi", "tiered"]
# What a hat does to the hair: over the whole crown, or only a band round it. The rest sit on top.
const CROWNS = ["cap", "capback", "trucker", "beanie", "bobble", "slouch", "catbeanie", "paws_beanie", "bucket", "sunhat", "fedora", "cowboyhat", "panama", "boater", "bowler", "tophat2", "fisher", "detective", "safari", "turban", "durag", "helmet2", "bikehelmet", "hardhat", "swimcap", "chefhat", "pirate", "jester", "sleepcap", "aviatorcap", "ushanka", "spacehelmet", "froghat", "duckhat", "strawberryhat", "beret", "captain", "santahat", "studenthat", "witchhat", "mushhat", "wizard", "viking", "gradcap"]
const BANDS = ["sweatband", "bandana", "flowercrown2", "laurel2", "tiara", "crown2", "princesscrown", "leafcrown", "starcrown", "berrywreath", "feather", "visor", "veil", "unicorn", "nursecap", "headphones", "earmuffs", "partycone", "starhat"]
# How far the cheeks or the jaw stand out from the face the hair is cut for, in the order of Face.
const BROAD = [0.0, .008, .004, .006, 0.0, .008, .006, .010, 0.0, .004, 0.0, .014]
const HEAD := Vector3(0, 1.3568, .008)
const UNIT := 1.07
const HEAD_SIZE := Vector3(.865, 1.035, .985)
# Bones the cloth and the skin hang on. Each lies inside the one that moves and only makes that part wider or slimmer.
const SHAPED = ["hips", "spine", "chest", "auL", "auR", "alL", "alR", "haL", "haR", "luL", "luR", "llL", "llR"]
const ALONG = {"haL": Vector3(.046, -.189, .02), "haR": Vector3(-.046, -.189, .02), "auL": Vector3(.072, -.203, 0), "auR": Vector3(-.072, -.203, 0), "alL": Vector3(.046, -.189, .02), "alR": Vector3(-.046, -.189, .02)}
static var models: Dictionary = {}
static var tucked: Dictionary = {}
var who := ""
var pose := "stand"
var speed := 0.0
var reduced := false
var clock := randf() * 30.0
var stride := randf() * 6.0
var wave := 0.0
var speaking := false
var admire := 0.0
var nod := 0.0
var cheer := 0.0
var gaze := 0.0
var blink := randf() * 3.0
var bones: Skeleton3D
var body: Node3D
var complexion := ShaderMaterial.new()
# Smile, opening, crookedness, pout; the four ends of the brows; narrowed, wide open, wink and tears.
var expression := Vector4(.55, 0, 0, 0)
var brow := Vector4.ZERO
var mind := Vector4.ZERO
var senior := false
var child := false
var ids: Dictionary = {}
var base := Vector3.ZERO
var now: Dictionary = {}
var drop := Vector3.ZERO
var room := 0.0 # how much further out the arms hang, outside a skirt or a long coat
# A short act now and then, and what is left of it in seconds.
var act := ""
var acting := 0.0
var fidget := randf_range(6, 22)
var lively := true
var size := 1.0
var layer := 1
var worn: Dictionary = {}
var parts: Dictionary = {}
var hang: Dictionary = {}
var made: Dictionary = {}
var head_mesh: MeshInstance3D
var smile := 0.0
var closed := false
# Loose cloth and long hair trail behind and swing to rest again.
var trail := Vector3.ZERO
var swing := Vector3.ZERO
var was := Vector3.INF


func setup(id: String) -> void:
	who = id
	var about: Dictionary = People.ALL[id]
	senior = about.senior
	child = about.child
	wear(about.look)


# What a look says, filled up with the ordinary beginning where something is missing or unknown.
static func whole(look: Dictionary) -> Dictionary:
	var full: Dictionary = Robe.START.duplicate()
	for k: String in full:
		if !look.has(k):
			continue
		if full[k] is String:
			var v := str(look[k])
			full[k] = v if v == "" or Robe.ALL.has(v) and Robe.ALL[v].slot == k else Robe.START[k]
		else:
			full[k] = clampi(int(look[k]), 0, int(Robe.MOST[k]) - 1)
	# Looks from before had one colour for shoes and hats. The other one follows the piece.
	for slot: String in SLOTS:
		var second: String = SLOTS[slot][1]
		if second != "" and !look.has(second) and full[slot] != "":
			full[second] = int(Robe.ALL[full[slot]].look.get("b", full[second]))
	return full


# The meshes of a model, kept as long as somebody may need them again.
static func model(file: String) -> Array:
	if !models.has(file):
		var scene: Node = load("res://art/avatar/%s.glb" % file).instantiate()
		models[file] = scene.find_children("*", "MeshInstance3D", true, false).map(func(m: MeshInstance3D) -> Array: return [m.mesh, reskin(m.skin), String(m.name)])
		scene.free()
	return models[file]


# Every model and picture a look is made of, for fetching them ahead.
static func files(look: Dictionary) -> Array:
	var full := whole(look)
	var out := ["res://art/avatar/figure.glb"]
	for slot: String in SLOTS.keys() + ["face", "extra", "hair", "beard"]:
		if !full.get(slot) is String or full[slot] == "":
			continue
		var l: Dictionary = Robe.ALL[full[slot]].look
		var mark: String = {"hair": "h_", "beard": "x_"}.get(slot, "c_")
		out.append("res://art/avatar/%s%s.glb" % [mark, l.s])
		if l.has("coat"):
			out.append("res://art/avatar/c_%s.glb" % l.coat)
		if l.has("p"):
			out.append("res://art/avatar/print/%s.png" % l.p)
	for f in ["fold_torso", "fold_arm", "fold_leg"]:
		out.append("res://art/avatar/print/%s.png" % f)
	return out


static func turned(k: String) -> Basis:
	return Basis(Quaternion(Vector3.DOWN, ALONG[k].normalized())) if ALONG.has(k) else Basis.IDENTITY


static func reskin(from: Skin) -> Skin:
	var out := Skin.new()
	for i in from.get_bind_count():
		var k := String(from.get_bind_name(i))
		if k in SHAPED:
			out.add_named_bind(k + "S", Transform3D(turned(k).inverse(), Vector3.ZERO) * from.get_bind_pose(i))
		else:
			out.add_named_bind(k, from.get_bind_pose(i))
	return out


static func tone(c: String) -> Vector3:
	var q := Color(c)
	return Vector3(q.r, q.g, q.b)


static func cloth(i: int) -> Vector3:
	return tone(Robe.CLOTH[i])


func frame() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	parts.clear()
	made.clear()
	body = load("res://art/avatar/figure.glb").instantiate()
	add_child(body)
	bones = body.find_children("*", "Skeleton3D", true, false)[0]
	for k: String in SHAPED:
		var i := bones.add_bone(k + "S")
		bones.set_bone_parent(i, bones.find_bone(k))
		bones.set_bone_rest(i, Transform3D(turned(k), Vector3.ZERO))
		bones.reset_bone_pose(i)
	complexion.shader = preload("res://shaders/avatar_skin.gdshader")
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		m.skin = reskin(m.skin)
		m.material_override = complexion
		m.layers = layer
		if m.name == "skull":
			head_mesh = m
	ids.clear()
	for i in bones.get_bone_count():
		ids[bones.get_bone_name(i)] = i
	base = bones.get_bone_rest(ids.hips).origin
	for k: String in PARTS:
		now[k] = Vector3.ZERO
		bones.set_bone_pose_scale(ids[k], Vector3.ONE)


func wear(look: Dictionary) -> void:
	var next := whole(look)
	if !bones:
		frame()
	elif next == worn:
		return
	worn = next
	size = Face.TALL[worn.tall] * (.6 if child else 1.0)
	body.scale = Vector3.ONE * size
	# A head is higher than it is wide, and a little smaller than the net it is made from.
	var h: Array = Face.HEADS["kid" if child else "his" if worn.man == 1 else "her"]
	bones.set_bone_pose_scale(ids.neck, Vector3(h[2], 1, h[2]))
	bones.set_bone_pose_scale(ids.head, HEAD_SIZE * h[0] / Vector3(h[2], 1, h[2]))
	bones.set_bone_pose_position(ids.head, bones.get_bone_rest(ids.head).origin + Vector3(0, h[1], 0))
	features()
	clothes()
	move(1.0)


# Skin and everything that is drawn on the face.
func features() -> void:
	var c := complexion
	var tint := tone(Robe.HAIRS[worn.tint])
	c.set_shader_parameter("skin", tone(Robe.SKIN[worn.skin]))
	var f: Dictionary = Face.KIDS if child else Face.HIS if worn.man == 1 else Face.HERS
	var e: Array = Face.EYES[worn.eye]
	var by: float = Face.SIZE[worn.eyesize]
	c.set_shader_parameter("her", 0.0 if worn.man == 1 and !child else 1.0)
	c.set_shader_parameter("eye", Vector4(e[0] * by * f.eye[0], e[1] * by * f.eye[1], minf(1.22, e[2] + .30), e[3] + f.eye[3] + Face.TILT[worn.eyetilt]))
	c.set_shader_parameter("eye_low", f.eye[2])
	c.set_shader_parameter("eye_at", Vector4(.0845 + Face.GAP[worn.eyegap], -.011, e[4] * by * f.eye[4], e[5] * f.eye[5]))
	c.set_shader_parameter("iris", tone(Robe.EYES[worn.eyes]))
	c.set_shader_parameter("iris2", tone(Robe.EYES[worn.eyes2 - 1]) if worn.eyes2 > 0 else Vector3(-1, -1, -1))
	c.set_shader_parameter("pupil", worn.pupil)
	c.set_shader_parameter("lash", [f.lash, .95, 1.35, 1.8][worn.lash])
	c.set_shader_parameter("liner", worn.liner * .5)
	c.set_shader_parameter("shadow", 0.0 if worn.shade == 0 else .75)
	c.set_shader_parameter("shadow_tone", tone(Robe.SHADES[maxi(0, worn.shade - 1)]))
	var b: Array = Face.BROWS[worn.brow]
	c.set_shader_parameter("brow", Vector4(b[0] + f.brow[0] + Face.UP[worn.browup], b[1] * f.brow[1], b[2] * f.brow[2], b[3] + f.brow[3]))
	c.set_shader_parameter("brow_at", Vector4(b[4] + f.brow[4], minf(.95, b[5] + f.brow[5]), b[6], b[7] * f.brow[6]))
	c.set_shader_parameter("brow_tone", tone(Robe.HAIRS[worn.brow1 - 1]) if worn.brow1 > 0 else tint * .72)
	var m: Array = Face.MOUTHS[worn.mouth]
	c.set_shader_parameter("mouth", Vector4(m[0] * f.mouth[0], m[1] * f.mouth[1], m[2] * f.mouth[2], m[3] + f.mouth[3]))
	smile = m[4] + f.mouth[4]
	c.set_shader_parameter("lipstick", 0.0 if worn.lips == 0 else .88)
	c.set_shader_parameter("lip_tone", tone(Robe.LIPS[maxi(0, worn.lips - 1)]))
	c.set_shader_parameter("nose_z", Face.NOSES[worn.nose][0])
	c.set_shader_parameter("nose_w", Face.NOSES[worn.nose][1] * f.nose)
	c.set_shader_parameter("blush", Face.BLUSH[worn.blush])
	c.set_shader_parameter("freckles", float(worn.freckles))
	c.set_shader_parameter("mole", float(worn.mole))
	c.set_shader_parameter("age", worn.age / 3.0)
	var bearded := tone(Robe.HAIRS[worn.beard1 - 1]) if worn.beard1 > 0 else tint
	c.set_shader_parameter("beard_tone", bearded)
	c.set_shader_parameter("stubble", [0.0, .75, .55][mini(2, ["stubble", "beard", "boxed", "long", "wizard", "braid", "strap", "mutton"].find(Robe.ALL[worn.beard].look.s) + 1)] if worn.beard != "" else 0.0)
	c.set_shader_parameter("painted", float(worn.paint != ""))
	c.set_shader_parameter("paint", load("res://art/avatar/print/p_%s.png" % Robe.ALL[worn.paint].look.s) if worn.paint != "" else null)
	shape()
	mould(head_mesh)


# The shape of the head belongs to everything that lies on it.
func mould(m: MeshInstance3D) -> void:
	for i in m.get_blend_shape_count():
		var n := String(m.mesh.get_blend_shape_name(i))
		var v := 1.0 if n == "face%d" % worn.shape or n == "nose%d" % worn.nose or n == "ear%d" % worn.ear or n == "her" and (child or worn.man == 0) else 0.0
		# Children have rounder cheeks and a shorter chin.
		if child and worn.shape in [0, 3, 4, 7, 8, 9, 10] and n in ["face1", "face%d" % worn.shape]:
			v = .75 if n == "face1" else .25
		m.set_blend_shape_value(i, v)


# A man's or a woman's figure, the build, and children, who have neither yet.
func shape() -> void:
	var b: Array = Face.BUILDS[worn.build]
	var f: Array = Face.BUILDS[0] if child else Face.FIGURES[worn.man]
	var by := func(i: int) -> float: return b[i] * f[i]
	for k: String in SHAPED:
		var at: int = {"hips": 0, "spine": 2, "chest": 4, "au": 6, "al": 7, "ha": 7, "lu": 8, "ll": 9}[k if k in ["hips", "spine", "chest"] else k.left(2)]
		var deep := at + 1 if at < 6 else at
		bones.set_bone_pose_scale(ids[k + "S"], Vector3(by.call(at), 1, by.call(deep)))
	for side: String in ["L", "R"]:
		var way := 1.0 if side == "L" else -1.0
		for k: Array in [["au", 10], ["lu", 11]]:
			var i: int = ids[k[0] + side]
			# Shoulders fall away from the neck instead of standing square.
			bones.set_bone_pose_position(i, bones.get_bone_rest(i).origin + Vector3(way * (b[k[1]] + f[k[1]]), 0, 0) + (Vector3(-way * .008, -.020, 0) if k[0] == "au" else Vector3.ZERO))


func clothes() -> void:
	var of := func(slot: String) -> Dictionary: return Robe.ALL[worn[slot]].look if worn[slot] != "" else {}
	var cover := func(l: Dictionary) -> Dictionary: return Robe.SHAPES.get(l.get("s", ""), {})
	var top: Dictionary = of.call("top")
	var low: Dictionary = of.call("low")
	var over: Dictionary = of.call("over")
	if over.is_empty() and top.has("coat"):
		over = {"s": top.coat, "f": 0, "a": 18, "b": 21, "c": 10}
	var shoe: Dictionary = of.call("shoe")
	var sock: Dictionary = of.call("sock")
	var hat: Dictionary = of.call("hat")
	var t: Dictionary = cover.call(top)
	var l: Dictionary = cover.call(low)
	var o: Dictionary = cover.call(over)
	var s: Dictionary = cover.call(shoe)
	var k: Dictionary = cover.call(sock)
	var dress: bool = t.get("dress", false)
	# A skirt or a bib is worn over the top. Trousers end under it.
	var tucked_in: bool = !dress and (l.has("skirt") or l.get("bib", false))
	# Players always wear something. A white figure in the shop may only have one piece on.
	var arm := maxf(t.get("arm", 0.0), o.get("arm", 0.0))
	var leg: float = t.leg[1] if dress else l.get("leg", [0, 0])[1]
	var c := complexion
	c.set_shader_parameter("sleeve", Vector2(0, maxf(0, arm - .06)))
	c.set_shader_parameter("pit", arm > .25)
	c.set_shader_parameter("behind", .019 if !top.is_empty() and worn.over != "" else 0.0)
	c.set_shader_parameter("leg", Vector2(0, maxf(0, leg - .05)))
	var from := 9.0
	if !k.is_empty() and sock.s != "legwarmer":
		from = k.leg[0] + .03
	if !s.is_empty() and shoe.s not in BARE and s.leg[1] > 0:
		from = minf(from, s.leg[0] + .03)
	c.set_shader_parameter("leg2", Vector2(from, 3) if from < 9 else Vector2.ZERO)
	c.set_shader_parameter("trunk", Vector2(.50, .92) if !t.is_empty() else Vector2(.64, .90) if !o.is_empty() else Vector2(.50, .70) if !l.is_empty() else Vector2.ZERO)
	c.set_shader_parameter("worn_to", Vector3(arm, leg, 0))
	c.set_shader_parameter("glove", float(worn.wrist != "" and Robe.ALL[worn.wrist].look.s in GLOVES))
	var broad := 0.0
	for g: Dictionary in [t, l, o]:
		broad = maxf(broad, g.get("broad", 0.0))
	# A bigger body takes room as well.
	room = clampf((maxf(.164, broad) * Face.BUILDS[worn.build][0] - .165) / .42, 0, .5)
	piece("top", top, {"slim": .004 if !o.is_empty() else 0.0, "flank": o.get("arm", 0.0) > .55, "sleeve": Vector2(0, maxf(0, o.get("arm", 0.0) - .06)), "trunk": Vector2(.01, .728) if tucked_in else Vector2.ZERO})
	# Narrow trousers go down into a boot. Wide ones hang outside, and what they cover of boot and sock is left out.
	var legs: bool = !l.has("skirt") if !dress else !t.has("skirt") and top.get("s", "") in ["jumpsuit", "boiler", "playsuit", "onesie", "skisuit"]
	var loose: bool = low.get("s", "") in LOOSE or dress
	var boot: float = s.leg[0] if !s.is_empty() and s.leg[1] > 0 and s.leg[0] < leg - .01 and !loose and legs else 9.0
	var under := Vector2(-1, leg - .004) if legs and boot > 8 else Vector2.ZERO
	piece("low", {} if dress else low, {"under": 9.0 if tucked_in or dress or t.is_empty() else float(t.hem) + .004, "trunk": Vector2.ZERO if tucked_in or t.is_empty() else Vector2(float(t.hem) + .001, 2), "leg": Vector2(boot + .02, 3) if boot < 9 else Vector2.ZERO})
	# A skirt under a jacket is pressed in by it.
	var skirt: MeshInstance3D = parts.get("top" if dress else "low")
	if skirt and (t if dress else l).has("skirt"):
		skirt.mesh = pressed(made["top" if dress else "low"], over.s, o.reach) if o.has("reach") else model(made["top" if dress else "low"])[0][0]
	piece("over", over, {})
	piece("sock", sock, {"leg": Vector2(-1, leg - .035) if legs else Vector2.ZERO})
	piece("shoe", shoe, {"leg": under, "above": .60 - leg * .525 if under.y > 0 else 0.0})
	for slot: String in ["face", "neck", "wrist", "back", "extra"]:
		piece(slot, of.call(slot), {"spread": .016 if slot == "neck" and !o.is_empty() else 0.0})
	piece("hat", hat, {})
	hair(hat.get("s", ""))
	piece("drop", of.call("drop"), {})
	beard()


# Hangs a piece on the bones. The same piece again only gets its colours.
func piece(slot: String, l: Dictionary, how: Dictionary) -> void:
	var file: String = "c_" + l.s if !l.is_empty() else ""
	var m := part(slot, file)
	if m == null:
		return
	var mat: ShaderMaterial = m.material_override
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = preload("res://shaders/avatar_frill.gdshader") if l.s in FRILLS else preload("res://shaders/avatar_cloth.gdshader")
		m.material_override = mat
	var keys: Array = SLOTS.get(slot, ["", ""])
	var own: bool = l.has("own") or worn[slot] == ""
	var a: int = l.a if own or keys[0] == "" else worn[keys[0]]
	var b: int = l.b if own or keys[1] == "" else a if l.has("mono") else worn[keys[1]]
	mat.set_shader_parameter("behind", .014 if slot == "top" and worn.over != "" else 0.0)
	mat.set_shader_parameter("one", cloth(a))
	mat.set_shader_parameter("two", cloth(b))
	# With a print the trimming keeps the colour of the cloth. Otherwise it has the second colour.
	mat.set_shader_parameter("trim", cloth(a if l.has("p") else b))
	var cover: Dictionary = Robe.SHAPES.get(l.s, {})
	var soft: bool = slot in ["top", "low", "over"]
	mat.set_shader_parameter("creases", CREASES.get(int(l.f), .9) * (.35 if l.s in TIGHT else 1.0) if soft else 0.0)
	mat.set_shader_parameter("fabric2", 2 if int(l.f) in [0, 1, 2, 7] and l.s in RIBBED else 0)
	mat.set_shader_parameter("ends", Vector3(float(cover.get("hem", -9.0)) if slot != "low" else -9.0, float(cover.get("arm", 9.0)), float(cover.leg[1]) if cover.has("leg") and cover.leg[1] > 0 else 9.0))
	mat.set_shader_parameter("under", how.get("under", 9.0))
	# From where, and down to where, it hangs free.
	var end: float = .60 - float(cover.leg[1]) * .525 if cover.has("leg") and cover.leg[1] > 0 else float(cover.get("hem", .60))
	var free := Vector2.ZERO
	if cover.has("skirt"):
		free = Vector2(.70, end)
		hang[slot] = 1.0
	elif l.s in ["labcoat", "coat", "parka", "longcardigan", "poncho", "tail"]:
		free = Vector2(.68, .33)
		hang[slot] = .8
	elif slot == "top" or slot == "over":
		free = Vector2(end + .11, end)
		hang[slot] = .22
	else:
		hang[slot] = 0.0
	if slot == "drop":
		free = Vector2(1.36, 1.24)
	mat.set_shader_parameter("loose", free)
	for f: String in ["fold_torso", "fold_arm", "fold_leg"]:
		mat.set_shader_parameter(f, load("res://art/avatar/print/%s.png" % f))
	mat.set_shader_parameter("three", cloth(l.c))
	mat.set_shader_parameter("fabric", l.f)
	var metal: Color = METALS[l.get("m", "gold")]
	mat.set_shader_parameter("metal", Vector3(metal.r, metal.g, metal.b))
	mat.set_shader_parameter("glass", l.get("glass", 0))
	mat.set_shader_parameter("printed", l.get("q", 0))
	if l.has("p"):
		mat.set_shader_parameter("print", load("res://art/avatar/print/%s.png" % l.p))
		mat.set_shader_parameter("full", float(l.p.begins_with("x_")))
		mat.set_shader_parameter("place", placing(l))
	mat.set_shader_parameter("slim", how.get("slim", 0.0))
	mat.set_shader_parameter("spread", how.get("spread", 0.0))
	mat.set_shader_parameter("flank", how.get("flank", false))
	mat.set_shader_parameter("sleeve", how.get("sleeve", Vector2.ZERO))
	mat.set_shader_parameter("trunk", how.get("trunk", Vector2.ZERO))
	mat.set_shader_parameter("leg", how.get("leg", Vector2.ZERO))
	mat.set_shader_parameter("above", how.get("above", 0.0))


# How large a print is and where its middle lies, in metres.
func placing(l: Dictionary) -> Vector4:
	var cover: Dictionary = Robe.SHAPES.get(l.s, {})
	match int(l.q):
		2:
			return Vector4(.22, .22, 0, .925) if l.p.begins_with("w_") else Vector4(.165, .165, 0, .925)
		3:
			var end: float = .60 - cover.leg[1] * .525 if !cover.is_empty() and cover.leg[1] > 0 else float(cover.get("hem", .60))
			return Vector4(.15, .15, 0, end + .085)
		4:
			return Vector4(.22, .22, 0, .92)
	if l.p.begins_with("x_"):
		return Vector4(.42, .42, 0, 0)
	return Vector4(.24, .24, 0, 0) if cover.get("slot", "") in ["top", "low", "over"] else Vector4(.15, .15, 0, 0)


func part(slot: String, file: String) -> MeshInstance3D:
	if made.get(slot, "") == file:
		return parts.get(slot)
	if parts.has(slot):
		parts[slot].queue_free()
		parts.erase(slot)
	made[slot] = file
	if file == "":
		return null
	var found: Array = model(file)[0]
	var m := MeshInstance3D.new()
	m.name = slot
	m.mesh = found[0]
	m.skin = found[1]
	m.layers = layer
	if slot in ["face", "drop", "wrist", "neck", "sock", "beard"]:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bones.add_child(m)
	m.skeleton = NodePath("..")
	parts[slot] = m
	return m


func hair(hat: String) -> void:
	var style: String = Robe.ALL[worn.hair].look.s if worn.hair != "" else ""
	var how := "crown" if hat in CROWNS else "band" if hat in BANDS else ""
	if hat == "headscarf":
		style = ""
	var m := part("hair", "h_" + style if style != "" else "")
	var over := false
	if m:
		var found: Array = model("h_" + style)[0]
		over = found[2].ends_with("_over")
		# Earrings are worn to be seen: the hair is laid behind the ears.
		var ears: bool = over and worn.drop != ""
		over = over and !ears
		m.mesh = tuck(style, found[0], how, ears) if how != "" or ears else found[0]
		var mat: ShaderMaterial = m.material_override
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = preload("res://shaders/avatar_hair.gdshader")
			m.material_override = mat
		mat.set_shader_parameter("tone", tone(Robe.HAIRS[worn.tint]))
		mat.set_shader_parameter("dye", tone(Robe.HAIRS[worn.dye1]))
		mat.set_shader_parameter("way", int(Robe.ALL[worn.dye].look.s) if worn.dye != "" else 0)
		mat.set_shader_parameter("broad", BROAD[worn.shape])
		mat.set_shader_parameter("skin", tone(Robe.SKIN[worn.skin]))
		mat.set_shader_parameter("band", cloth(worn.hat1 if worn.hat != "" else worn.top1))
	complexion.set_shader_parameter("fringe", float(m != null or hat != ""))
	complexion.set_shader_parameter("ears", float(!over and hat not in ["headscarf", "aviatorcap", "ushanka"]))


func beard() -> void:
	var kind: String = Robe.ALL[worn.beard].look.s if worn.beard != "" else ""
	var m := part("beard", "x_" + kind if kind not in ["", "stubble"] else "")
	if m == null:
		return
	mould(m)
	if m.material_override == null:
		m.material_override = ShaderMaterial.new()
		m.material_override.shader = preload("res://shaders/avatar_hair.gdshader")
	m.material_override.set_shader_parameter("tone", tone(Robe.HAIRS[worn.beard1 - 1] if worn.beard1 > 0 else Robe.HAIRS[worn.tint]))
	m.material_override.set_shader_parameter("skin", tone(Robe.SKIN[worn.skin]))


# Hair under a hat is drawn in to the head above the brim. Under a band it is pressed flat only there. With earrings it
# lies behind the ears.
static func tuck(style: String, from: Mesh, how: String, ears: bool) -> Mesh:
	var key := "%s %s %s" % [style, how, ears]
	if tucked.has(key):
		return tucked[key]
	var arrays: Array = from.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var core := Vector3(0, .040, -.012)
	for i in points.size():
		var p := (points[i] - HEAD) / UNIT
		if ears:
			var side := absf(p.x)
			var near := Vector2((p.y + (.035 if p.y > -.035 else .075 if p.y < -.075 else -p.y)) / (.095 if p.y > -.035 else .150), (p.z + .004) / .072).length()
			if side > .10 and near < 1.3:
				var into := smoothstep(1.3, .80, near)
				# Flat against the head, not into it, so that no bare skin shows round the ear. Further down it hangs just
				# inside the earring.
				var beside := smoothstep(-.105, -.060, p.y)
				p.z = lerpf(p.z, minf(p.z, -.040), into * .85 * beside)
				var out := (p - core).length()
				var flat := Face.scalp((p - core) / maxf(out, .001)) + .004 + minf(.010, maxf(0.0, out - .185) * .22)
				if out > flat:
					p = p.lerp(core + (p - core) / out * flat, into * beside)
				p.x = lerpf(p.x, signf(p.x) * minf(side, .156 + minf(.016, maxf(0.0, side - .156) * .30)), into * (1.0 - beside))
		if how != "":
			var brim := .100 - .055 * smoothstep(.02, -.16, p.z)
			var far := (p - core).length()
			var close := Face.scalp((p - core) / maxf(far, .001)) + .0075
			var hold := smoothstep(brim - .075, brim + .005, p.y)
			if how == "band":
				hold *= smoothstep(.215, .150, p.y)
			if far > close:
				# The locks keep their order, so that none of them flickers through another.
				p = p.lerp(core + (p - core) / far * (close + minf(.005, (far - close) * .08)), hold)
		points[i] = p * UNIT + HEAD
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if tucked.size() > 40:
		tucked.erase(tucked.keys()[0])
	tucked[key] = mesh
	return mesh


static func pressed(file: String, coat: String, reach: Array) -> Mesh:
	var key := file + " " + coat
	if tucked.has(key):
		return tucked[key]
	var arrays: Array = model(file)[0][0].surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in points.size():
		var p := points[i]
		# Above the hem of the coat the cloth lies just inside it, and below it falls out again.
		var up := clampf((p.y - reach[0]) / maxf(.02, .64 - reach[0]), -9, 1)
		if p.y > .80 or up < -4:
			continue
		var rise := maxf(0, up)
		var free := 1.0 + maxf(0, reach[0] - .012 - p.y) * 3.5
		var far := Vector2(p.x / ((lerpf(reach[1], reach[3], rise) - .016) * free), p.z / ((lerpf(reach[2], reach[4], rise) - .016) * free)).length()
		if far > 1.0:
			points[i] = Vector3(p.x / far, p.y, p.z / far)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if tucked.size() > 40:
		tucked.erase(tucked.keys()[0])
	tucked[key] = mesh
	return mesh


# A hat for the feast, for those with nothing on their head and hair that leaves room for one.
const HATS = {"christmas": "r_santahat", "newyear": "r_starhat", "easter": "r_bunnyears", "may": "r_studenthat", "midsummer": "r_sunwreath", "halloween": "r_witchhat", "harvest": "r_straw", "animals": "r_catears"}


func celebrate(feast: String) -> void:
	if !People.ALL.has(who):
		return
	var look: Dictionary = People.ALL[who].look.duplicate()
	# The vet is at work and keeps her hair free.
	if HATS.has(feast) and look.get("hat", "") == "" and who != "ada":
		look.hat = HATS[feast]
		look.hat1 = int(Robe.ALL[look.hat].look.a)
		look.hat2 = int(Robe.ALL[look.hat].look.b)
	wear(look)


# Which camera layer the person is drawn on.
func on_layer(n: int) -> void:
	layer = n
	if n == 2:
		preload("res://views/contact_shadow.gd").attach(self, .79, .62, n)
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.layers = n


func height() -> float:
	return base.y * size * 2.62


# Creases grow deeper where a joint bends, and what hangs loose follows a little late.
func flow(dt: float) -> void:
	var fold := Vector4(bend(now.alL), bend(now.alR), clampf(now.llL.x / 1.3, 0, 1), clampf(now.llR.x / 1.3, 0, 1))
	var here := bones.global_position if bones.is_inside_tree() else Vector3.ZERO
	if reduced or dt > .2 or was == Vector3.INF:
		trail = Vector3.ZERO
		swing = Vector3.ZERO
	else:
		var push := (here - was) / maxf(dt, .001)
		push = (global_basis.inverse() * push).limit_length(2.2)
		var aim := Vector3(-push.x * .030 + now.hips.z * .22 - now.chest.y * .05, 0, -push.z * .030 - now.chest.x * .03 + now.hips.x * .10)
		if speed > 0:
			aim += Vector3(.012 * sin(stride), 0, -.012 * absf(cos(stride)) - .010)
		elif act in ["dance", "jump", "spin"]:
			aim += Vector3(.030 * sin(clock * 7.0), 0, .020 * cos(clock * 7.0))
		swing += (aim - trail) * 90.0 * dt
		swing *= exp(-7.5 * dt)
		trail = (trail + swing * dt).limit_length(.075)
	was = here
	for slot: String in ["top", "low", "over"]:
		if parts.has(slot):
			var mat: ShaderMaterial = parts[slot].material_override
			mat.set_shader_parameter("bent", fold)
			mat.set_shader_parameter("sway", trail * hang.get(slot, 0.0))
	for slot: String in ["hair", "drop"]:
		if parts.has(slot):
			parts[slot].material_override.set_shader_parameter("sway", trail * .9)


func bend(turn: Vector3) -> float:
	return clampf(Vector2(turn.x, turn.z).length() / 1.4, 0, 1)


# A short act: dance, jump, clap, bow, shrug, flex, wink, laugh, love, surprise, sad, sulk, yawn, spin, peace, think ...
const ACTS = {"dance": 4.2, "jump": 1.5, "clap": 2.2, "bow": 2.0, "shrug": 1.8, "flex": 2.4, "wink": 1.4, "laugh": 2.4, "love": 2.6, "surprise": 1.9, "sad": 3.0, "sulk": 2.8, "yawn": 2.8, "spin": 1.6, "peace": 2.2, "ponder": 2.8, "stretch": 2.8, "scratch": 1.9, "tap": 2.4, "around": 3.0, "point": 1.8, "kiss": 1.8, "nap": 3.0}


func play(name: String) -> void:
	act = name
	acting = ACTS.get(name, 2.0)


func _process(dt: float) -> void:
	if bones and is_visible_in_tree():
		move(dt)


func move(dt: float) -> void:
	if !reduced:
		clock += dt
	var t := clock
	wave = maxf(0, wave - dt)
	admire = maxf(0, admire - dt)
	nod = maxf(0, nod - dt)
	cheer = maxf(0, cheer - dt)
	if acting > 0:
		acting = maxf(0, acting - dt)
		if acting == 0:
			act = ""
	elif lively and !reduced and pose == "stand" and speed <= 0 and wave <= 0 and cheer <= 0 and !speaking:
		# Nobody stands quite still for long.
		fidget -= dt
		if fidget < 0:
			fidget = randf_range(9, 26)
			play(["around", "scratch", "stretch", "tap", "around", "yawn"][randi() % 6])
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
		"sit":
			low = Vector3(0, -base.y * .47, -.05)
			p.luL = Vector3(-1.45, .06, 0)
			p.llL = Vector3(1.38, 0, 0)
			p.foL = Vector3(.05, 0, 0)
			p.luR = Vector3(-1.45, -.06, 0)
			p.llR = Vector3(1.38, 0, 0)
			p.foR = Vector3(.05, 0, 0)
			p.auL = Vector3(-.42, 0, -.12)
			p.alL = Vector3(-.62, 0, .16)
			p.auR = Vector3(-.42, 0, .12)
			p.alR = Vector3(-.62, 0, -.16)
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
		"welcome":
			# Open palms and a small forward lean when a pet approaches.
			p.spine.x = .13
			p.head = Vector3(.16, gaze, -.09 + .035 * breath)
			for side in [-1, 1]:
				var arm := "L" if side > 0 else "R"
				p["au" + arm] = Vector3(-.48, 0, side * .28)
				p["al" + arm] = Vector3(-.94 + .08 * breath, side * .56, -side * .12)
				p["ha" + arm] = Vector3(.21, side * .7, 0)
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
	if senior:
		p.spine.x += .07
		p.head.x -= .045
	if speed > 0:
		# Stride is driven by distance. At a stop the feet ease to rest instead of marching.
		var pace := speed / maxf(scale.x, .1)
		stride = fposmod(stride + dt * pace * TAU / (1.64 * base.y * size), TAU)
		var s := sin(stride)
		var c := cos(stride)
		var big := lerpf(.12, .44 if senior else .51, smoothstep(.0, 1.25, pace))
		p.luL = Vector3(-s * big, 0, 0)
		p.luR = Vector3(s * big, 0, 0)
		p.llL = Vector3(.12 + maxf(0, c) * big * 1.75, 0, 0)
		p.llR = Vector3(.12 + maxf(0, -c) * big * 1.75, 0, 0)
		p.foL = Vector3(s * big * .4 - .05, 0, 0)
		p.foR = Vector3(-s * big * .4 - .05, 0, 0)
		low = Vector3(.017 * s, -.018 - .012 * cos(stride * 2), 0)
		p.hips = Vector3(.03, -.10 * s, .03 * c)
		p.chest = Vector3(.05 + speed * .02, .16 * s, -.02 * c)
		p.head = Vector3(-.03, -.06 * s + gaze, 0)
		if pose != "carry":
			p.auL = Vector3(s * big * 1.0, 0, -.20)
			p.auR = Vector3(-s * big * 1.0, 0, .20)
			p.alL = Vector3(-.34 - .30 * maxf(0, -s), 0, 0)
			p.alR = Vector3(-.34 - .30 * maxf(0, s), 0, 0)
	if room > 0 and pose == "stand":
		# A skirt or a long coat takes room: the arms hang outside it.
		p.auL.z += room
		p.auR.z -= room
		p.alL.z -= room * .35
		p.alR.z += room * .35
	if admire > 0 and !reduced:
		var turn := sin(PI * admire / 1.4)
		p.chest.y += .55 * turn
		p.head.y -= .28 * turn
		p.head.z += .12 * turn
		p.auL.z += .57 * turn
		p.auR.z -= .57 * turn
		p.alR.x -= .42 * turn
	if wave > 0:
		p.auR = Vector3(-.30, 0, -2.25)
		p.alR = Vector3(-.25, 0, -.42 + .42 * sin(t * 9))
		p.haR = Vector3(0, 0, -.18 * sin(t * 9 - .6))
		p.head.z = -.10
		p.chest.y -= .14
		p.haR.y = .22 * sin(t * 9 - 1.2)
	if cheer > 0:
		var j := absf(sin(t * 7))
		p.auL = Vector3(-.2, 0, 2.35 + .2 * j)
		p.auR = Vector3(-.2, 0, -2.35 - .2 * j)
		low.y += .05 * j
		p.alL.x = -.65 * (1.0 - j)
		p.alR.x = p.alL.x
		p.chest.z += .08 * sin(t * 7)
		p.head.x = -.16
	if nod > 0:
		p.head.x += .16 * sin(t * 8)
	# Seen from above, on the island, they hold their heads up a little, so the face is there to be seen.
	if pose in ["stand", "welcome", "listen", "point", "sit"] and is_inside_tree():
		var seen_by := get_viewport().get_camera_3d()
		if seen_by:
			var from_above := clampf(-seen_by.global_rotation.x - .15, 0, .55)
			p.neck.x -= from_above * .18
			p.head.x -= from_above * .34
	if act != "":
		low = perform(p, low, t)
	var k := 1.0 if reduced and dt < .5 or dt >= 1 else 1 - exp(-dt * (16.0 if speed > 0 else 7.0))
	for b: String in PARTS:
		now[b] = now[b].lerp(p[b], k)
		bones.set_bone_pose_rotation(ids[b], Quaternion.from_euler(now[b]))
	drop = drop.lerp(low, k)
	flow(dt)
	bones.set_bone_pose_position(ids.hips, base + drop)
	var turn_to := TAU * smoothstep(0, 1, 1.0 - acting / ACTS.spin) if act == "spin" else 0.0
	body.rotation.y = turn_to
	blink -= 0.0 if reduced else dt
	if blink < -.16:
		blink = randf_range(1.8, 5.2)
	var shut := smoothstep(.0, .057, -blink) * (1.0 - smoothstep(.070, .16, -blink))
	complexion.set_shader_parameter("lid", maxf(shut, 1.0 if closed else .92 if act in ["yawn", "laugh", "nap"] and acting < ACTS[act] - .4 and acting > .35 else 0.0))
	animate_face(k, t)
	var look := Vector2(clampf(gaze * .8 + .5 * sin(t * .43 + .5) * absf(sin(t * .17)), -.8, .8), -.32 if pose in ["kneel", "reach", "listen"] else .24 if pose == "think" or act == "ponder" else -.5 if act in ["sad", "love"] else 0.0)
	if act == "around":
		look.x = sin((ACTS.around - acting) * 2.6) * .8
	complexion.set_shader_parameter("look", look)


# What the body does during a short act. p holds the angles of every joint; back comes how high the hips are.
func perform(p: Dictionary, low: Vector3, t: float) -> Vector3:
	var whole_: float = ACTS.get(act, 2.0)
	var c := whole_ - acting
	# In softly and out softly.
	var on := smoothstep(0, .28, c) * smoothstep(0, .30, acting)
	var mix := func(k: String, v: Vector3, much := 1.0) -> void: p[k] = p[k].lerp(v, on * much)
	match act:
		"dance":
			var s := sin(c * 7.2)
			mix.call("hips", Vector3(0, .22 * sin(c * 3.6), .15 * s))
			mix.call("chest", Vector3(.02, -.16 * sin(c * 3.6), -.14 * s))
			mix.call("auL", Vector3(-.55 - .35 * s, 0, .42 + .30 * s))
			mix.call("alL", Vector3(-1.55, 0, .20))
			mix.call("auR", Vector3(-.55 + .35 * s, 0, -.42 + .30 * s))
			mix.call("alR", Vector3(-1.55, 0, -.20))
			mix.call("luL", Vector3(-.16 - .22 * maxf(0, s), 0, .04))
			mix.call("llL", Vector3(.30 + .42 * maxf(0, s), 0, 0))
			mix.call("luR", Vector3(-.16 - .22 * maxf(0, -s), 0, -.04))
			mix.call("llR", Vector3(.30 + .42 * maxf(0, -s), 0, 0))
			mix.call("head", Vector3(-.02, .12 * sin(c * 3.6), .12 * s))
			low.y -= .022 + .016 * absf(s)
			low.x += .03 * s * on
		"jump":
			var h := fposmod(c, .75) / .75
			var up := sin(PI * h)
			low.y += (.20 * up - .03 * (1 - up)) * on
			mix.call("auL", Vector3(-.2, 0, 1.2 + 1.2 * up))
			mix.call("auR", Vector3(-.2, 0, -1.2 - 1.2 * up))
			for side: String in ["L", "R"]:
				mix.call("lu" + side, Vector3(-.55 * up - .22 * (1 - up), 0, 0))
				mix.call("ll" + side, Vector3(.95 * up + .42 * (1 - up), 0, 0))
				mix.call("fo" + side, Vector3(.45 * up - .18 * (1 - up), 0, 0))
		"clap":
			var s := .5 + .5 * sin(c * 15)
			mix.call("auL", Vector3(-.78, 0, -.02 + .10 * s))
			mix.call("alL", Vector3(-1.02, 0, -.62 + .34 * s))
			mix.call("auR", Vector3(-.78, 0, .02 - .10 * s))
			mix.call("alR", Vector3(-1.02, 0, .62 - .34 * s))
			mix.call("head", Vector3(-.04, gaze, .05 * sin(c * 4)))
		"bow":
			mix.call("spine", Vector3(.46, 0, 0))
			mix.call("chest", Vector3(.30, 0, 0))
			mix.call("head", Vector3(.22, 0, 0))
			mix.call("auR", Vector3(-.42, 0, .30))
			mix.call("alR", Vector3(-1.35, 0, .75))
			mix.call("auL", Vector3(.22, 0, .30))
			low.z -= .06 * on
		"shrug":
			mix.call("auL", Vector3(-.18, 0, .26))
			mix.call("alL", Vector3(-1.15, .5, .75))
			mix.call("haL", Vector3(-.2, .9, .2))
			mix.call("auR", Vector3(-.18, 0, -.26))
			mix.call("alR", Vector3(-1.15, -.5, -.75))
			mix.call("haR", Vector3(-.2, -.9, -.2))
			mix.call("head", Vector3(.02, .05, .20))
			low.y -= .004
		"flex":
			var s := .5 + .5 * sin(c * 6)
			mix.call("auL", Vector3(0, 0, 1.18))
			mix.call("alL", Vector3(0, 0, 1.75 + .22 * s))
			mix.call("auR", Vector3(0, 0, -1.18))
			mix.call("alR", Vector3(0, 0, -1.75 - .22 * s))
			mix.call("chest", Vector3(-.10, .10 * sin(c * 3), 0))
		"laugh":
			var s := sin(c * 22) * .035
			mix.call("spine", Vector3(-.06 + s, 0, 0))
			mix.call("chest", Vector3(-.08 + s, 0, 0))
			mix.call("head", Vector3(-.22 + s, .05, .06))
			mix.call("auL", Vector3(-.24, 0, -.10))
			mix.call("alL", Vector3(-1.35, 0, -.72))
			mix.call("auR", Vector3(-.24, 0, .10))
			mix.call("alR", Vector3(-1.35, 0, .72))
		"love":
			mix.call("auL", Vector3(-.52, 0, -.12))
			mix.call("alL", Vector3(-1.80, 0, -.68))
			mix.call("auR", Vector3(-.48, 0, .12))
			mix.call("alR", Vector3(-1.80, 0, .68))
			mix.call("chest", Vector3(.02, .16 * sin(c * 2.4), .05 * sin(c * 2.4)))
			mix.call("head", Vector3(.08, 0, .16))
		"surprise":
			mix.call("auL", Vector3(-.95, 0, .10))
			mix.call("alL", Vector3(-1.75, 0, -.12))
			mix.call("auR", Vector3(-.95, 0, -.10))
			mix.call("alR", Vector3(-1.75, 0, .12))
			mix.call("spine", Vector3(-.10, 0, 0))
			mix.call("head", Vector3(-.10, 0, 0))
			low.y += .012 * on
		"sad":
			mix.call("spine", Vector3(.12, 0, 0))
			mix.call("chest", Vector3(.12, 0, 0))
			mix.call("head", Vector3(.30, .10 * sin(c * 2), 0))
			mix.call("auL", Vector3(-.10, 0, -.26))
			mix.call("auR", Vector3(-.10, 0, .26))
			low.y -= .008
		"sulk":
			mix.call("auL", Vector3(-.40, 0, -.10))
			mix.call("alL", Vector3(-1.42, 0, -1.05))
			mix.call("auR", Vector3(-.50, 0, .10))
			mix.call("alR", Vector3(-1.32, 0, 1.05))
			mix.call("head", Vector3(.05, .42, .06))
		"yawn", "stretch":
			var s := sin(PI * clampf(c / whole_, 0, 1))
			mix.call("auL", Vector3(-.3, 0, 2.30 if act == "stretch" else -.05))
			mix.call("alL", Vector3(-.35, 0, .5) if act == "stretch" else Vector3(-.3, 0, 0))
			mix.call("auR", Vector3(-.3, 0, -2.45) if act == "stretch" else Vector3(-1.0, 0, .06))
			mix.call("alR", Vector3(-.35, 0, -.5) if act == "stretch" else Vector3(-1.95, 0, .30))
			mix.call("chest", Vector3(-.16 * s, 0, .06 * sin(c * 2)))
			mix.call("head", Vector3(-.24 * s, 0, 0))
			low.y += .010 * s
		"spin":
			mix.call("auL", Vector3(-.1, 0, .95))
			mix.call("auR", Vector3(-.1, 0, -.95))
			mix.call("luR", Vector3(-.45, 0, 0))
			mix.call("llR", Vector3(1.05, 0, 0))
			low.y += .02 * on
		"peace", "wink", "kiss", "point":
			if act == "peace":
				mix.call("auR", Vector3(-.75, 0, -.55))
				mix.call("alR", Vector3(-1.95, 0, .10))
			elif act == "kiss":
				var out := smoothstep(.7, 1.1, c)
				mix.call("auR", Vector3(-1.0 - .25 * out, 0, .10 - .2 * out))
				mix.call("alR", Vector3(-1.95 + 1.35 * out, 0, .35 - .35 * out))
			elif act == "point":
				mix.call("auR", Vector3(-1.40, 0, .10))
				mix.call("alR", Vector3(-.10, 0, 0))
			else:
				mix.call("auL", Vector3(.26, 0, .34))
				mix.call("alL", Vector3(-.10, 0, -1.55))
			mix.call("head", Vector3(-.02, gaze, .15))
			mix.call("hips", Vector3(0, 0, .07))
		"ponder", "scratch":
			mix.call("auR", Vector3(-.62, 0, .30) if act == "ponder" else Vector3(-1.2, 0, -.95))
			mix.call("alR", Vector3(-2.05, 0, -.42) if act == "ponder" else Vector3(-2.05, 0, .45 + .16 * sin(c * 16)))
			if act == "ponder":
				mix.call("auL", Vector3(-.36, 0, -.10))
				mix.call("alL", Vector3(-1.45, 0, -.62))
			mix.call("head", Vector3(-.06, .16, .12))
		"tap":
			mix.call("auL", Vector3(.26, 0, .34))
			mix.call("alL", Vector3(-.10, 0, -1.55))
			mix.call("foR", Vector3(-.30 * maxf(0, sin(c * 10)), -.25, 0))
			mix.call("luR", Vector3(-.06, 0, -.10))
		"around":
			mix.call("head", Vector3(-.03, .62 * sin(c * 2.1), .04))
			mix.call("chest", Vector3(.01, .20 * sin(c * 2.1 - .3), 0))
		"nap":
			mix.call("head", Vector3(.26 + .05 * sin(c * 2), 0, .16))
			mix.call("spine", Vector3(.06, 0, 0))
	return low


# Every feeling is a mouth, four ends of the brows and what the eyes do. They change on their own, not together.
# mouth: smile, open, crooked, pout. lift: inner and outer end of the left brow, then of the right. eyes: narrowed, wide, wink, tears.
func animate_face(blend: float, t: float) -> void:
	var mouth := Vector4(.60 + smile, 0, .04, 0)
	var lift := Vector4.ZERO
	var see := Vector4(.06, 0, 0, 0)
	var talk := .22 + .20 * sin(t * 16) + .10 * sin(t * 23)
	if act != "" and FEEL.has(act):
		mouth = FEEL[act][0]
		lift = FEEL[act][1]
		see = FEEL[act][2]
		if act == "laugh":
			mouth.y += .10 * sin(t * 20)
	elif cheer > 0:
		mouth = Vector4(1, .80 + .12 * sin(t * 14), 0, 0)
		lift = Vector4(.010, .008, .010, .008)
		see = Vector4(.30, .1, 0, 0)
	elif wave > 0:
		mouth = Vector4(.95, .50, .05, 0)
		lift = Vector4(.009, .007, .009, .007)
		see = Vector4(.18, .1, 0, 0)
	elif speaking:
		mouth = Vector4(.86, maxf(.04, talk), .05, 0)
		lift = Vector4(.004 + .004 * sin(t * 3), .005, .004 + .004 * sin(t * 3), .005)
	elif admire > 0:
		mouth = Vector4(.90, .30, .10, 0)
		lift = Vector4(.006, .009, .002, .004)
	elif nod > 0:
		mouth = Vector4(.72, 0, 0, 0)
		lift = Vector4(.004, .004, .004, .004)
		see = Vector4(.22, 0, 0, 0)
	else:
		# Standing about, everybody lights up in a real smile now and then, each in their own time.
		if pose == "stand" and lively:
			var glad := smoothstep(.30, .62, sin(t * .42 + float(absi(hash(who)) % 63) * .1))
			mouth = mouth.lerp(Vector4(.96, .40, .03, 0), glad)
			lift = Vector4(.006, .005, .006, .005) * glad
			see.x = lerpf(see.x, .16, glad)
		match pose:
			"welcome":
				mouth = Vector4(.88, .34, 0, 0)
				lift = Vector4(.009, .005, .009, .005)
			"think":
				mouth = Vector4(.16, 0, .45, .14)
				lift = Vector4(.010, .008, -.004, -.002)
			"listen":
				mouth = Vector4(.90, .10, .04, 0)
				lift = Vector4(.005, .004, .005, .004)
				see = Vector4(.10, 0, 0, 0)
			"point":
				mouth = Vector4(.84, maxf(.05, talk), .04, 0)
				lift = Vector4(.003, .009, .003, .009)
			"work", "carry":
				# Deep in the work, and kind while at it.
				mouth = Vector4(.90, 0, -.10, 0)
				lift = Vector4(.003, .004, .003, .004)
				see = Vector4(.12, 0, 0, 0)
			"reach", "kneel":
				mouth = Vector4(.92, .16, 0, 0)
				lift = Vector4(.005, .004, .005, .004)
				see = Vector4(.16, 0, 0, 0)
	expression = expression.lerp(mouth, minf(1.0, blend * 1.4))
	brow = brow.lerp(lift, blend)
	mind = mind.lerp(see, blend)
	complexion.set_shader_parameter("feel", expression)
	complexion.set_shader_parameter("lift", brow)
	complexion.set_shader_parameter("squint", mind.x)
	complexion.set_shader_parameter("wide", mind.y)
	complexion.set_shader_parameter("wink", mind.z)
	complexion.set_shader_parameter("tears", mind.w)


const FEEL = {
	"dance": [Vector4(.95, .40, .05, 0), Vector4(.008, .006, .008, .006), Vector4(.25, 0, 0, 0)],
	"jump": [Vector4(1, .75, 0, 0), Vector4(.012, .010, .012, .010), Vector4(.1, .4, 0, 0)],
	"clap": [Vector4(1, .55, 0, 0), Vector4(.008, .006, .008, .006), Vector4(.32, 0, 0, 0)],
	"bow": [Vector4(.6, 0, 0, 0), Vector4(.002, .002, .002, .002), Vector4(.5, 0, 0, 0)],
	"shrug": [Vector4(-.10, 0, .7, .25), Vector4(.013, .010, .013, .010), Vector4(0, .2, 0, 0)],
	"flex": [Vector4(.80, .10, .55, 0), Vector4(-.006, .006, .004, .010), Vector4(.30, 0, 0, 0)],
	"wink": [Vector4(.85, .10, .60, 0), Vector4(-.003, -.003, .008, .009), Vector4(.10, 0, 1, 0)],
	"peace": [Vector4(1, .45, .20, 0), Vector4(-.002, -.002, .008, .008), Vector4(.15, 0, 1, 0)],
	"laugh": [Vector4(1, .85, 0, 0), Vector4(.010, .004, .010, .004), Vector4(.8, 0, 0, 0)],
	"love": [Vector4(.90, 0, 0, 0), Vector4(.012, .002, .012, .002), Vector4(.45, 0, 0, 0)],
	"surprise": [Vector4(.05, .85, 0, .70), Vector4(.018, .015, .018, .015), Vector4(0, 1, 0, 0)],
	"sad": [Vector4(-.75, 0, 0, .10), Vector4(.016, -.006, .016, -.006), Vector4(.15, 0, 0, 1)],
	"sulk": [Vector4(-.55, 0, 0, .75), Vector4(-.012, .004, -.012, .004), Vector4(.35, 0, 0, 0)],
	"yawn": [Vector4(-.05, 1.0, 0, .45), Vector4(.012, .006, .012, .006), Vector4(.6, 0, 0, 0)],
	"stretch": [Vector4(.45, 0, 0, 0), Vector4(.004, .004, .004, .004), Vector4(.65, 0, 0, 0)],
	"spin": [Vector4(1, .45, 0, 0), Vector4(.008, .008, .008, .008), Vector4(.15, .2, 0, 0)],
	"kiss": [Vector4(.35, 0, 0, 1), Vector4(.006, .006, .006, .006), Vector4(.6, 0, 0, 0)],
	"ponder": [Vector4(-.05, 0, .55, .35), Vector4(.011, .009, -.004, -.002), Vector4(.1, 0, 0, 0)],
	"nap": [Vector4(.35, 0, 0, 0), Vector4(.003, 0, .003, 0), Vector4(.2, 0, 0, 0)],
	"point": [Vector4(.8, .35, .1, 0), Vector4(.006, .008, .006, .008), Vector4(.1, 0, 0, 0)]
}
