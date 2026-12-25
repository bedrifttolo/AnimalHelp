extends SceneTree
# Draws the portrait of every breed in every colour and at every age: .local/kin/. -- <part> <of>, or only=pug,husky
const Animal = preload("res://views/animal.gd")
const Kit = preload("res://views/village_kit.gd")
const Kin = preload("res://domain/kin_sheet.gd")
const MANY = 8


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var out := ProjectSettings.globalize_path("res://../.local/kin/")
	DirAccess.make_dir_recursive_absolute(out)
	var part := 0
	var of := 1
	var only: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5).split(",")
		elif of == 1 and part == 0 and a.is_valid_int() and OS.get_cmdline_user_args().size() > 1:
			part = int(OS.get_cmdline_user_args()[0])
			of = int(OS.get_cmdline_user_args()[1])
	Kin.fill()
	var jobs: Array = []
	var row := 0
	for b: Dictionary in Kin.Breeds.DOGS + Kin.Breeds.CATS + Kin.Breeds.MIXES:
		row += 1
		if row % of != part or !only.is_empty() and b.id not in only:
			continue
		for age: String in Kin.AGES:
			jobs.append([age, b])
	var booths: Array = []
	for i in MANY:
		var view := SubViewport.new()
		view.size = Vector2i(200, 200)
		view.transparent_bg = true
		view.own_world_3d = true
		view.msaa_3d = Viewport.MSAA_4X
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var camera := Camera3D.new()
		view.add_child(camera)
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		var sun: DirectionalLight3D = Kit.light(view, camera)
		sun.rotation_degrees = Vector3(-42, -36, 0)
		camera.environment.background_mode = Environment.BG_CLEAR_COLOR
		booths.append([view, camera])
	var n := 0
	for j: Array in jobs:
		var b: Dictionary = j[1]
		var cat: bool = b.get("cat", b in Kin.Breeds.CATS)
		var little: bool = j[0] == "pup_"
		var pets: Array = []
		for v in b.coats.size():
			var pet := Animal.new()
			booths[v][0].add_child(pet)
			pet.reduced = true
			pet.clock = 7.1
			pet.setup(b, cat, little, false, .5 if little else 1.0, .8 if j[0] == "old_" else 0.0)
			pet.colour(v)
			pet.look_after({"hair": 28, "coat": 95, "style": "natural"}, true)
			pet.scale = Vector3.ONE
			pet.process_mode = Node.PROCESS_MODE_DISABLED
			pet.eye.set_shader_parameter("lid", 0.0)
			pet.rotation.y = .62
			var f: Array = pet.breed.fit
			var middle := Vector3(0, f[4], f[3]).rotated(Vector3.UP, .62) + Vector3(0, -.02, 0)
			booths[v][1].position = middle + Vector3(0, .5, 6)
			booths[v][1].look_at(middle)
			booths[v][1].size = f[5] * 3.5
			pets.append(pet)
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		for v in b.coats.size():
			booths[v][0].get_texture().get_image().save_png(out + "%s%s.%d.png" % [j[0], b.id, v])
			pets[v].free()
			n += 1
	print("PASS kin • ", n)
	quit()
