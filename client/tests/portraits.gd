extends SceneTree
# Small pictures of every haircut on a dog and a cat, or with the argument people: the faces of the families.
# The portraits of the animals are drawn by tests/kin.gd.
const Animal = preload("res://views/animal.gd")
const Kit = preload("res://views/village_kit.gd")
const Life = preload("res://domain/life.gd")


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var only: Array = Array(OS.get_cmdline_user_args())
	var raw := ProjectSettings.globalize_path("res://../.local/icons/")
	if OS.has_environment("PAW_PORTRAITS"):
		raw = OS.get_environment("PAW_PORTRAITS") + "/"
	DirAccess.make_dir_recursive_absolute(raw)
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
	var jobs: Array = []
	for b: Dictionary in Animal.Breeds.DOGS + Animal.Breeds.CATS + Animal.Breeds.MIXES:
		var cat: bool = b.get("cat", b in Animal.Breeds.CATS)
		if b.id in ["golden", "persian"]:
			for k: String in Life.Data.STYLES:
				jobs.append(["cut_%s_%s" % [k, "cat" if cat else "dog"], b, cat, k, true])
	var n := 0
	if "people" in only:
		# The faces of the families.
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = 16
		for id: String in preload("res://domain/people.gd").ALL:
			var one: Node3D = preload("res://views/person.gd").new()
			view.add_child(one)
			one.reduced = true
			one.clock = 0
			one.blink = 9
			one.setup(id)
			one.rotation.y = .22
			var head: Vector3 = one.bones.global_transform * one.bones.get_bone_global_pose(one.ids.head).origin + Vector3(0, .13, 0)
			camera.position = head + Vector3(.10, .06, 2.75)
			camera.look_at(head)
			await process_frame
			await process_frame
			for i in 3:
				RenderingServer.force_draw(false)
			view.get_texture().get_image().save_png(raw + "who_%s.png" % id)
			one.free()
			n += 1
		jobs = []
	for j: Array in jobs:
		if "new" in only and FileAccess.file_exists("res://art/icons/%s.png" % j[0]):
			continue
		n += 1
		var pet := Animal.new()
		view.add_child(pet)
		pet.reduced = true
		pet.clock = 7.1
		pet.setup(j[1], j[2], false, false)
		pet.look_after({"hair": 88 if j[4] else 28, "coat": 95, "style": j[3]}, true)
		pet.scale = Vector3.ONE
		pet.lid = 0.0
		pet.process_mode = Node.PROCESS_MODE_DISABLED
		pet.eye.set_shader_parameter("lid", 0.0)
		pet.rotation.y = .62
		var f: Array = pet.breed.fit
		var middle := Vector3(0, f[4] * .56, .02)
		camera.position = middle + Vector3(0, .5, 6)
		camera.look_at(middle)
		camera.size = 1.30
		await process_frame
		for i in 3:
			RenderingServer.force_draw(false)
		view.get_texture().get_image().save_png(raw + "%s.png" % j[0])
		pet.free()
	print("PASS portraits • ", n)
	quit()
