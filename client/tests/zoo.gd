extends SceneTree
# Pictures of the animals. Arguments: names=a,b,c  or  poses=breed  or  all
const Animal = preload("res://views/animal.gd")
const Kit = preload("res://views/village_kit.gd")


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var list: Array = []
	var poses: Array = []
	var close := false
	var out := "zoo"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("names="):
			for id in arg.substr(6).split(","):
				list.append(id)
		if arg.begins_with("poses="):
			for p: String in Animal.POSES:
				list.append(arg.substr(6))
				poses.append(p)
			for p in ["walk", "walk", "trot", "trot"]:
				list.append(arg.substr(6))
				poses.append(p)
		if arg.begins_with("out="):
			out = arg.substr(4)
		if arg == "close":
			close = true
	var all: Array = Animal.Breeds.DOGS + Animal.Breeds.CATS + Animal.Breeds.MIXES
	if list.is_empty():
		list = all.map(func(b): return b.id)
	var columns := ceili(sqrt(list.size() * 1.7))
	var rows := ceili(list.size() / float(columns))
	root.size = Vector2i(1600, 900)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var sun: DirectionalLight3D = Kit.light(root, camera)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60
	camera.environment.background_color = Color("9ac25a")
	var floor_ := MeshInstance3D.new()
	root.add_child(floor_)
	floor_.mesh = PlaneMesh.new()
	floor_.mesh.size = Vector2(60, 60)
	floor_.material_override = StandardMaterial3D.new()
	floor_.material_override.albedo_color = Color("8db54e")
	var pets: Array = []
	for i in list.size():
		for b: Dictionary in all:
			if b.id != list[i]:
				continue
			var pet := Animal.new()
			root.add_child(pet)
			var cat: bool = b.get("cat", b in Animal.Breeds.CATS)
			if poses.size() and i < poses.size():
				pet.pose = poses[i] if Animal.POSES.has(poses[i]) else "stand"
				pet.speed = {"walk": .55, "trot": 1.3}.get(poses[i], 0.0)
			pet.setup(b, cat)
			pet.wear_collar(Color("d8483c"))
			var right := Vector3(.853, 0, -.521)
			var down := Vector3(.521, 0, .853)
			pet.position = right * (i % columns - (columns - 1) / 2.0) * 1.42 + down * (int(i / float(columns)) - (rows - 1) / 2.0) * 2.12
			pet.rotation.y = .35 if i % 2 == 0 or poses.size() else 1.0
			pets.append(pet)
	camera.position = Vector3(11, 14, 18) if !close else Vector3(9, 6, 20)
	camera.look_at(Vector3(0, .35, 0))
	camera.size = maxf(rows * 1.31 + .72, columns * 1.42 * 9 / 16.0 + .1)
	for i in 90:
		await process_frame
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/%s.png" % out))
	print("PASS zoo ", pets.size())
	quit()
