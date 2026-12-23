extends SceneTree
# Every piece of the wardrobe on the player's character, in pictures of eight: .local/robe/.
const Hero = preload("res://views/hero.gd")
const Kit = preload("res://views/village_kit.gd")
var folder := ProjectSettings.globalize_path("res://../.local/robe/")


func _initialize() -> void:
	start.call_deferred()


# One small picture of each piece by itself, for the cards: .local/icons, then tools/icons.py adds the rim.
func icons() -> void:
	var raw := ProjectSettings.globalize_path("res://../.local/icons/")
	DirAccess.make_dir_recursive_absolute(raw)
	var view := SubViewport.new()
	view.size = Vector2i(160, 160)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	Kit.light(view, camera)
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	var hero := Hero.new()
	view.add_child(hero)
	hero.reduced = true
	hero.dress({})
	hero.set_process(false)
	var n := 0
	for k: String in Hero.Robe.ALL:
		var it: Dictionary = Hero.Robe.ALL[k]
		if it.mode == "pet" or it.slot == "beard":
			continue
		var look := {"tint": 3 + n % 4, "hat": "", "extra": "", "face": ""}
		look[it.slot] = k
		if Hero.SLOTS.has(it.slot):
			look[Hero.SLOTS[it.slot][0]] = [13, 7, 9, 11, 14, 8, 16, 10][n % 8]
			if it.slot == "low":
				look.low1 = [15, 3, 7, 12, 14, 9][n % 6]
			if it.slot == "top":
				look.top2 = 0 if n % 8 != 7 else 6
		hero.dress(look)
		for part: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
			part.visible = false
		var m: MeshInstance3D = hero.parts[it.slot]
		m.visible = true
		var box := m.mesh.get_aabb()
		var middle := box.get_center()
		var from := Vector3(2.0, 1.6, 9) if k not in ["r_wings", "r_cape"] else Vector3(-2.4, 1.2, -9)
		camera.position = middle + from
		camera.look_at(middle)
		var side := Vector2.ZERO
		for i in 8:
			var p := camera.global_transform.affine_inverse() * box.get_endpoint(i)
			side = side.max(Vector2(absf(p.x), absf(p.y)))
		camera.size = maxf(side.x, side.y) * 2.05
		await process_frame
		await process_frame
		RenderingServer.force_draw()
		view.get_texture().get_image().save_png(raw + k + ".png")
		n += 1
	print("PASS robe icons • ", n)
	quit()


func start() -> void:
	if OS.get_cmdline_user_args().has("icons"):
		await icons()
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
