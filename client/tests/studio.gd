extends SceneTree
# Render actual rigs with the mobile renderer, stable timing, no account or game state.
const Animal = preload("res://views/animal.gd")
const Person = preload("res://views/person.gd")
const Hero = preload("res://views/hero.gd")
const Kit = preload("res://views/village_kit.gd")
const Appearance = preload("res://domain/appearance.gd")


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	seed(16)
	var pets := "pets" in OS.get_cmdline_user_args()
	var close := "close" in OS.get_cmdline_user_args()
	var cast := ["ada","p00","p02","p04","p01","me"] if close else ["p02","p04","p01","k00","ada","me"]
	if close:
		cast = ["ada","p00","p02","p04"]
		root.size = Vector2i(1800, 600)
	if pets:
		cast = ["mixed","housecat","golden","siamese","husky","persian"]
	if !close:
		root.size = Vector2i(1800, 1080)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var sun: DirectionalLight3D = Kit.light(root, camera)
	sun.rotation_degrees = Vector3(-43, -36, 0)
	camera.environment.background_color = Color("e0ece9")
	var spacing := 1.19 if pets else .78 if close else 1.02
	camera.size = 1.65 if close else spacing * 3.6
	camera.position = Vector3(0, 1.5 if pets else 0.3, 10)
	camera.look_at(Vector3.ZERO)
	for i in cast.size():
		var at := Vector3((i % 3 - 1) * spacing * 2, (.90 if i < 3 else -.90) * spacing, 0)
		if pets:
			var pet := Animal.new()
			root.add_child(pet)
			pet.setup(Appearance.by_id(cast[i]), i % 2 == 1, i == 1, false, .5 if i == 1 else 1.0, .88 if i == 4 else 0.0)
			pet.look_after({"nails": 100 if i == 0 else 0, "coat": 15 if i == 0 else 100, "hair": 60 if i in [2,5] else 18}, true)
			pet.pose = "sit" if i in [1,3,5] else "stand"
			pet.clock = 8.7
			pet.settle_now()
			pet.eye.set_shader_parameter("lid", 0.0)
			pet.rotation.y = .48 if i % 2 == 0 else -.46
			pet.scale = Vector3.ONE * (1.88 if i == 1 else 1.68)
			pet.position = at - Vector3(0, .84, .1)
			pet.process_mode = Node.PROCESS_MODE_DISABLED
		else:
			var who: Node3D = Hero.new() if cast[i] == "me" else Person.new()
			root.add_child(who)
			if cast[i] == "me":
				who.dress({"hair":"r_wavy","skin":3,"freckles":1})
			else:
				who.setup(cast[i])
			who.pose = ["listen","think","point","stand","stand","hips"][i]
			who.cheer = 3 if i == 3 else 0
			who.wave = 3 if i == 4 else 0
			who.clock = 5.4
			who.blink = 9
			who.move(1)
			who.rotation.y = .15 if i % 2 == 0 else -.21
			who.scale = Vector3.ONE * (2.1 if close else 1.0)
			who.position = Vector3((i - 1.5) * 1.22, -2.76, 0) if close else at - Vector3(0, .75, 0)
			who.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 12:
		await process_frame
	RenderingServer.force_draw()
	var label := "pets" if pets else "faces" if close else "cast"
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/" + label + "16.png"))
	print("PASS studio ", label)
	quit()
