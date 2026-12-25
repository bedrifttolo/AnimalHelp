extends SceneTree
# Every piece of the wardrobe on the player's character, in pictures of eight: .local/robe/.
const Hero = preload("res://views/hero.gd")
const Kit = preload("res://views/village_kit.gd")
var folder := ProjectSettings.globalize_path("res://../.local/robe/")


func _initialize() -> void:
	start.call_deferred()


# One small picture of each piece on a white figure, laid out in sheets: client/art/robe/. -- icons <from> <to>
const Sheet = preload("res://domain/robe_sheet.gd")
const NONE = {"hair": "", "beard": "", "top": "", "low": "", "shoe": "", "hat": "", "face": "", "extra": "", "paint": "", "dye": "", "over": "", "sock": "", "drop": "", "neck": "", "wrist": "", "back": ""}
const MANY = 8
var booths: Array = []


func booth(cell: Vector2i) -> Dictionary:
	var view := SubViewport.new()
	view.size = cell * 2
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var sun: DirectionalLight3D = Kit.light(view, camera)
	sun.rotation_degrees = Vector3(-40, -34, 0)
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	var one := Hero.new()
	view.add_child(one)
	one.lively = false
	one.blink = 3
	return {"view": view, "camera": camera, "one": one}


# from and to are heights above the ground; far is how much of the width has to be seen.
func aim(b: Dictionary, from: float, to: float, turn := .42, middle := 0.0, tilt := .10) -> void:
	var view: SubViewport = b.view
	var tall := (to - from) * 1.06
	b.one.rotation.y = turn
	b.camera.size = tall
	b.camera.position = Vector3(middle, (from + to) * .5 + 6 * sin(tilt), 6 * cos(tilt))
	b.camera.rotation = Vector3(-tilt, 0, 0)


func portrait_of(b: Dictionary, k: String) -> void:
	var it: Dictionary = Hero.Robe.ALL[k]
	var look := NONE.duplicate()
	look[it.slot] = k
	var white := true
	var head: bool = it.slot in ["hair", "dye", "beard", "paint", "face", "drop", "hat"]
	look.tint = [2, 3, 1, 6, 4, 0, 3, 2][absi(hash(k)) % 8]
	if it.slot == "dye":
		look.hair = "r_hlob"
	if it.slot == "paint":
		white = false
		look.merge({"skin": 1, "tint": 2}, true)
	if Hero.SLOTS.has(it.slot):
		look[Hero.SLOTS[it.slot][0]] = int(it.look.get("a", 0))
		if Hero.SLOTS[it.slot][1] != "":
			look[Hero.SLOTS[it.slot][1]] = int(it.look.get("b", 0))
	b.one.dress(look)
	b.one.complexion.set_shader_parameter("ghost", 1.0 if white else 0.0)
	b.one.head_mesh.visible = head
	var shape: Dictionary = Hero.Robe.SHAPES.get(it.look.get("s", ""), {})
	var foot := .60 - float(shape.leg[1]) * .525 if shape.has("leg") and shape.leg[1] > 0 else float(shape.get("hem", .60))
	var worn_: MeshInstance3D = b.one.parts.get(it.slot)
	var box := worn_.mesh.get_aabb() if worn_ != null and worn_.mesh != null else AABB(Vector3(0, .5, 0), Vector3.ONE * .1)
	match it.slot:
		"hair", "dye": aim(b, clampf(box.position.y + .04, .72, 1.06), 1.71 if box.end.y < 1.67 else 1.83, .46)
		"hat": aim(b, 1.11, 1.90 if box.end.y > 1.72 else 1.75, .46)
		"face", "paint", "beard": aim(b, 1.11, 1.65, .30, 0.0, .04)
		"drop": aim(b, 1.16, 1.50, 1.05, .02, .02)
		"top", "over": aim(b, minf(foot, .62) - .05, 1.20, .42)
		"low": aim(b, foot - .05, .76, .42)
		"shoe": aim(b, -.05, clampf(box.end.y + .05, .24, .50), .72, 0, .34)
		"sock": aim(b, -.03, clampf(box.end.y + .06, .30, .72), .62, 0, .16)
		"neck": aim(b, .84, 1.26, .30, 0, .16)
		"wrist": aim(b, .52, .82, .9, .10, .08)
		"back": aim(b, minf(box.position.y, .55) - .02, maxf(1.20, box.end.y), PI + .5)
		_: aim(b, .40, 1.20, .42)


func icons() -> void:
	var out := ProjectSettings.globalize_path("res://art/robe/")
	DirAccess.make_dir_recursive_absolute(out)
	var args := OS.get_cmdline_user_args()
	Sheet.fill()
	for i in MANY:
		booths.append(booth(Vector2i(Sheet.CELL, Sheet.CELL)))
	var n := 0
	for s in range(int(args[1]), mini(int(args[2]), Sheet.sheets())):
		var keys: Array = Sheet.order.slice(s * 64, s * 64 + 64)
		await sheet(keys, Vector2i(Sheet.CELL, Sheet.CELL), 8, portrait_of, out + "robe_%02d.webp" % s)
		n += keys.size()
	print("PASS robe icons • ", n)
	quit()


func sheet(keys: Array, cell: Vector2i, rows: int, draw: Callable, file: String) -> void:
	var page := Image.create_empty(cell.x * Sheet.WIDE, cell.y * mini(rows, ceili(keys.size() / float(Sheet.WIDE))), false, Image.FORMAT_RGBA8)
	for from in range(0, keys.size(), MANY):
		for i in mini(MANY, keys.size() - from):
			draw.call(booths[i], keys[from + i])
		await process_frame
		await process_frame
		RenderingServer.force_draw()
		for i in mini(MANY, keys.size() - from):
			var picture: Image = booths[i].view.get_texture().get_image()
			picture.convert(Image.FORMAT_RGBA8)
			picture.resize(cell.x, cell.y, Image.INTERPOLATE_LANCZOS)
			var at: int = from + i
			page.blit_rect(picture, Rect2i(Vector2i.ZERO, cell), Vector2i(at % Sheet.WIDE, at / Sheet.WIDE) * cell)
	page.save_webp(file, true, .88)


# Whole outfits and the pictures of the menu.
func looks() -> void:
	var out := ProjectSettings.globalize_path("res://art/robe/")
	DirAccess.make_dir_recursive_absolute(out)
	for i in MANY:
		booths.append(booth(Sheet.LOOK))
	var all: Array = Hero.Robe.OUTFITS.keys()
	for s in ceili(all.size() / 32.0):
		await sheet(all.slice(s * 32, s * 32 + 32), Sheet.LOOK, 4, outfit_of, out + "looks_%d.webp" % s)
	for b: Dictionary in booths:
		b.view.size = Vector2i(Sheet.CELL, Sheet.CELL) * 2
	await sheet(Sheet.MENU, Vector2i(Sheet.CELL, Sheet.CELL), 8, menu_of, out + "menu.webp")
	print("PASS outfit pictures • ", all.size())
	quit()


func outfit_of(b: Dictionary, k: String) -> void:
	var o: Dictionary = Hero.Robe.OUTFITS[k]
	var look := NONE.duplicate()
	look.merge(o.look, true)
	look.man = o.man
	b.one.dress(look)
	b.one.complexion.set_shader_parameter("ghost", 1.0)
	b.one.head_mesh.visible = o.look.has("hat") or o.look.has("face") or o.look.has("drop")
	aim(b, -.06, 1.72 if b.one.head_mesh.visible else 1.26, .36)


func menu_of(b: Dictionary, k: String) -> void:
	var look := NONE.duplicate()
	look.merge({"skin": 1, "tint": 2, "hair": "r_hlob", "man": 0, "lash": 1, "brow": 0}, true)
	var at: Array = [1.10, 1.67, .25, 0.0]
	match k:
		"m_figure", "m_height": look.merge({"hair": "", "top": "r_tee", "low": "r_slim", "top1": 18, "top2": 18}, true)
		"m_woman": look.merge({"hair": "r_long", "top": "r_sweater", "low": "r_wide_denim", "shoe": "r_sneaker", "man": 0, "blush": 1}, true)
		"m_man": look.merge({"hair": "r_hquiff", "top": "r_nhoodie", "low": "r_straight", "shoe": "r_sneaker", "man": 1, "shape": 3, "brow": 3, "lash": 0}, true)
		"m_skin", "m_eye", "m_brow", "m_nose", "m_mouth", "m_ear": look.hair = ""
		"m_shape": look.merge({"hair": "", "shape": 2}, true)
	match k:
		"m_figure", "m_height": at = [-.03, 1.68, .3, 0.0]
		"m_woman", "m_man": at = [.62, 1.70, .3, 0.0]
		"m_eye": at = [1.315, 1.475, .0, .075]
		"m_brow": at = [1.36, 1.52, .0, .075]
		"m_nose": at = [1.255, 1.415, .35, .045]
		"m_mouth": at = [1.175, 1.355, .0, .0]
		"m_ear": at = [1.26, 1.50, 1.2, -.03]
		"m_makeup": look.merge({"lips": 3, "blush": 2, "shade": 2, "lash": 2}, true)
		"m_detail": look.merge({"freckles": 2, "hair": "r_hbraid"}, true)
		"m_age": look.merge({"age": 2, "tint": 8}, true)
	for q: String in look.keys():
		if look[q] is String and look[q] != "" and !Hero.Robe.ALL.has(look[q]):
			look[q] = "r_long"
	b.one.dress(look)
	b.one.complexion.set_shader_parameter("ghost", 0.0)
	b.one.head_mesh.visible = true
	aim(b, at[0], at[1], at[2], at[3], .02)


func start() -> void:
	if OS.get_cmdline_user_args().has("icons"):
		await icons()
		return
	if OS.get_cmdline_user_args().has("looks"):
		await looks()
		return
	DirAccess.make_dir_recursive_absolute(folder)
	var view := SubViewport.new()
	view.size = Vector2i(1600, 560)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera := Camera3D.new()
	view.add_child(camera)
	Kit.light(view, camera)
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("a9cfd8")
	camera.position = Vector3(0, 1.25, 7.6)
	camera.look_at(Vector3(0, .80, 0))
	camera.fov = 14.0
	var all: Array = []
	var want: Array = Array(OS.get_cmdline_user_args()).filter(func(a): return a.begins_with("slot=")).map(func(a): return a.get_slice("=", 1))
	for k: String in Hero.Robe.ALL:
		if want.is_empty() or Hero.Robe.ALL[k].slot in want:
			all.append(k)
	var people: Array = []
	for i in 8:
		var h := Hero.new()
		view.add_child(h)
		h.reduced = true
		h.position.x = (i - 3.5) * .72
		h.rotation.y = -.25 + .5 * (i % 2)
		people.append(h)
	var n := 0
	for start_ in range(0, all.size(), 8):
		for i in 8:
			people[i].visible = start_ + i < all.size()
			if !people[i].visible:
				continue
			var k: String = all[start_ + i]
			var look := {"skin": (start_ + i) % 10, "eyes": i, "hair": ["r_bob", "r_short", "r_wavy", "r_crop", "r_braids", "r_afro", "r_tail", "r_curly"][i], "tint": (i * 3 + start_ / 8) % 10, "freckles": i % 2, "lash": i % 2, "top": "r_tee", "top1": 9 + i, "top2": 0, "low1": 3 + i % 3, "hat1": 6 + i, "extra1": 7 + i, "face1": 4}
			look[Hero.Robe.ALL[k].slot] = k
			if k in ["r_cape", "r_wings"]:
				people[i].rotation.y = 2.5
			people[i].dress(look)
		await process_frame
		await process_frame
		RenderingServer.force_draw()
		view.get_texture().get_image().save_png(folder + "%02d.png" % n)
		n += 1
	print("PASS robe • ", all.size(), " pieces in ", n, " pictures")
	quit()
