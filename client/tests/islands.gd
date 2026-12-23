extends SceneTree
# Every island with the same shelter on it. Large pictures in .local/islands, small ones for the shop in client/art/islands.


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var folder := ProjectSettings.globalize_path("res://../.local/islands/")
	var small := ProjectSettings.globalize_path("res://art/islands/")
	for f in [folder, small]:
		DirAccess.make_dir_recursive_absolute(f)
	root.size = Vector2i(1200, 720)
	var village := preload("res://views/village.gd").new()
	var residents := preload("res://views/residents.gd").new()
	root.add_child(village)
	root.add_child(residents)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var sun: DirectionalLight3D = village.Kit.light(root, camera)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60
	var built := {}
	for id in range(2, 20):
		if id not in [4, 17]:
			built[str(id)] = 2
	var plan: Dictionary = village.Ground.start(10)
	var pets: Array = []
	for i in 10:
		pets.append({"caseNo": i, "needs": [80, 80, 80, 88, 80, 80], "traits": [60, 70, 60, 60, 50]})
	residents.sync(pets, plan, 10, false)
	camera.position = Vector3(-1, 0, -4) + Vector3(11, 14, 18) * 2
	camera.look_at(Vector3(-1, 0, -4))
	camera.size = 24
	var wanted := OS.get_cmdline_user_args()
	for id: String in village.Nature.ALL:
		if !wanted.is_empty() and id not in wanted:
			continue
		village.nature = id
		village.generate(built, plan, "", [], 0, 10)
		camera.environment.ambient_light_color = Color(village.look.sky)
		camera.environment.ambient_light_energy = village.look.fill
		sun.light_color = Color(village.look.sun)
		sun.light_energy = village.look.power
		for i in 4:
			await process_frame
		RenderingServer.force_draw()
		var shot := root.get_texture().get_image()
		shot.save_png(folder + id + ".png")
		shot = shot.get_region(Rect2i(230, 130, 640, 420))
		shot.resize(320, 210, Image.INTERPOLATE_LANCZOS)
		shot.save_png(small + id + ".png")
	print("PASS islands ", village.Nature.ALL.size())
	quit()
