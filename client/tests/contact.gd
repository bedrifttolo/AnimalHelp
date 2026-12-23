extends SceneTree
# Contact sheet of every breed profile, or every pose with "poses".
const Appearance = preload("res://domain/appearance.gd")
const Motion = preload("res://views/pet_motion.gd")


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var poses := OS.get_cmdline_user_args().has("poses")
	var stage := Node3D.new()
	root.add_child(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.9
	camera.position = Vector3(0, 4.2, 9)
	camera.look_at(Vector3(0, -.05, 0))
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("fff3d9")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff0e2")
	env.ambient_light_energy = .48
	camera.environment = env
	for i in 2:
		var sun := DirectionalLight3D.new()
		stage.add_child(sun)
		sun.rotation_degrees = Vector3(-42, -36 if i == 0 else 145, 0)
		sun.light_energy = .74 if i == 0 else 1.05
	var names: Array = Motion.POSES.keys()
	names.append("walk")
	for n in 24 if poses else 20:
		var cat: bool = n % 2 == 1 if poses else n >= 12
		var pet: Node3D = load("res://art/Birk.glb" if cat else "res://art/Tiril.glb").instantiate()
		stage.add_child(pet)
		var table: Array = Appearance.CATS if cat else Appearance.DOGS
		var kind := 0 if poses else (n - 12 if cat else n)
		var spec: Array = table[kind]
		Appearance.paint(pet, spec, kind, poses, 0, cat)
		var columns := 6 if poses else 5
		pet.position = Vector3((n % columns - (columns - 1) * .5) * (1.2 if poses else 1.45), 0, 0)
		pet.position.y = 1.5 - int(n / columns) * 1.12
		pet.scale = Vector3(1, spec[4], spec[3]) * 1.25
		pet.rotation.y = -.75
		if poses:
			var motion := Motion.new()
			pet.add_child(motion)
			motion.setup(pet, cat)
			var pose: String = names[int(n / 2) % names.size()]
			motion.pose = "stand" if pose == "walk" else pose
			motion.speed = .5 if pose == "walk" else 0.0
	await create_timer(1.6).timeout
	root.get_texture().get_image().save_png(
		ProjectSettings.globalize_path("res://../art/previews/" + ("poses" if poses else "breeds") + ".png")
	)
	quit()
