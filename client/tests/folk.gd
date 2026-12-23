extends SceneTree
# Everyone in the cast side by side, or one person in every pose: names as arguments, "poses" for the second kind.
const Person = preload("res://views/person.gd")
const Kit = preload("res://views/village_kit.gd")


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var args: Array = Array(OS.get_cmdline_user_args()).filter(func(a): return !a.contains("="))
	var poses := args.has("poses")
	args.erase("poses")
	var close := args.has("close")
	args.erase("close")
	var cast: Array = args if !args.is_empty() else Person.People.ALL.keys()
	if poses:
		cast = []
		for k in ["stand", "kneel", "reach", "listen", "carry", "hips", "point", "think", "work", "walk", "wave", "cheer"]:
			cast.append(args[0])
	root.size = Vector2i(1800, 1000)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var sun: DirectionalLight3D = Kit.light(root, camera)
	sun.rotation_degrees = Vector3(-42, -36, 0)
	camera.environment.background_color = Color("cfe3da")
	var wide := mini(cast.size(), 10 if !poses else 6)
	var rows := ceili(cast.size() / float(wide))
	for i in cast.size():
		var who := Person.new()
		root.add_child(who)
		who.setup(cast[i])
		who.reduced = false
		who.blink = 9
		if poses:
			var k: String = ["stand", "kneel", "reach", "listen", "carry", "hips", "point", "think", "work", "walk", "wave", "cheer"][i]
			who.pose = k if i < 9 else "stand"
			who.speed = 1.2 if k == "walk" else 0.0
			who.wave = 5.0 if k == "wave" else 0.0
			who.cheer = 5.0 if k == "cheer" else 0.0
		who.position = Vector3((i % wide - (wide - 1) / 2.0) * (.78 if !poses else .95), (rows - 1 - int(i / float(wide))) * 1.85, 0)
		who.rotation.y = .38
	var height := 1.85 * rows
	camera.position = Vector3(0, height / 2 - .05 + .9, 9)
	camera.look_at(Vector3(0, height / 2 - .08, 0))
	camera.size = maxf(height + .1, wide * .80 * root.size.y / root.size.x)
	if close:
		camera.position = Vector3(0, 1.45, 9)
		camera.look_at(Vector3(0, 1.28, 0))
		camera.size = wide * .62 * root.size.y / root.size.x
	for i in 26:
		await process_frame
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/folk.png"))
	print("PASS folk • ", cast.size())
	quit()
