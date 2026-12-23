extends SceneTree
# The picture behind the logo: Ada, two children and some animals on the pier, with a grown shelter behind them.
# Made from the game's own models. "summer" or "winter" as argument.
const Person = preload("res://views/person.gd")
const Animal = preload("res://views/animal.gd")
const Ground = preload("res://domain/ground.gd")
const Appearance = preload("res://domain/appearance.gd")
var game: Node


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var season := "winter" if OS.get_cmdline_user_args().has("winter") else "summer"
	root.size = Vector2i(1920, 1080)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	while game.busy:
		await process_frame
	game.hush = true
	await game.act("skip")
	game.ui.visible = false
	var v: Node3D = game.village
	v.visible = true
	game.room.visible = false
	game.residents.visible = false
	game.work.visible = false
	for p: Node3D in [game.actor, game.twin]:
		p.visible = false
	game.set_process(false)
	v.nature = v.Nature.now("fjord", "w" if season == "winter" else "s")
	v.feast = ""
	v.house = 6
	v.cleared = null
	var built := {}
	for i in range(4, 40):
		built[str(i)] = 3
	var plan: Dictionary = Ground.start(40)
	for t: Array in [["lilactree", 3, 1], ["bubblegum", -3, 0], ["mintmaple", -9, 2]]:
		plan.decor.append(Ground.nearest(plan, 40, t[0], Vector2i(t[1], t[2])))
	game.zoom = 16.0
	game.focus = Vector3(0, .2, 4)
	game.set_view()
	v.generate(built, plan, "", [], 0, 40)
	game.set_light(true)
	for who: Array in [["ada", -.55, 6.1, .12, "stand"], ["k00", .55, 6.55, -.15, "kneel"], ["k01", -1.95, 6.0, .35, "stand"], ["p03", 1.95, 5.7, -.30, "stand"], ["p02", -2.9, 5.2, .45, "stand"], ["p13", 3.2, 5.1, -.45, "stand"], ["p12", 1.0, 4.4, -.1, "stand"]]:
		var body: Node3D = Person.new()
		root.add_child(body)
		body.setup(who[0])
		body.position = Vector3(who[1], 0, who[2])
		body.rotation.y = who[3]
		body.pose = who[4]
		body.blink = 99
		if who[0] in ["ada", "p13"]:
			body.wave = 99.0
		if who[0] == "k01":
			body.cheer = 99.0
		body.on_layer(v.LAYER)
	var i := 0
	for a: Array in [[0, -.12, 7.25, .05, "sit"], [1, -1.05, 7.25, .22, "sit"], [6, 1.45, 7.0, -.30, "stand"], [13, -2.35, 6.9, .5, "stand"], [22, 2.55, 6.7, -.5, "sit"], [9, .95, 7.3, -.25, "sit"], [31, -3.4, 6.3, .6, "sit"], [18, 3.5, 6.2, -.6, "stand"]]:
		var pet: Node3D = Animal.new()
		root.add_child(pet)
		Appearance.apply(pet, int(a[0]), preload("res://domain/stories.gd").CASES[int(a[0]) % 40][2])
		pet.scale = Vector3.ONE * pet.size * 1.15
		pet.position = Vector3(a[1], 0, a[2] - .62)
		pet.rotation.y = a[3]
		pet.pose = a[4]
		i += 1
	await create_timer(1.6).timeout
	var c := Camera3D.new()
	root.add_child(c)
	c.environment = game.camera.environment
	c.current = true
	c.projection = Camera3D.PROJECTION_PERSPECTIVE
	c.fov = 40
	c.near = 3.42
	c.position = Vector3(.15, 1.75, 11.2)
	c.look_at(Vector3(.1, 1.72, 4.0))
	c.environment.background_mode = Environment.BG_CLEAR_COLOR
	root.transparent_bg = true
	game.suns[0].directional_shadow_max_distance = 60
	for f in 12:
		await process_frame
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/keyart-%s.png" % season))
	print("PASS keyart ", season)
	quit()
