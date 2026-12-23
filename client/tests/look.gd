extends SceneTree
# Real server: walks through the daily work by hand and takes pictures of every window and tray.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/look/")


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .7) -> void:
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: look ", what, " ", game.error_text)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = OS.get_cmdline_user_args().has("english")
	game.hush = true
	await game.act("skip")
	await game.act("post")
	for a in ["next", "rug", "blanket", "harbor"]:
		await game.act(a)
	await shot("yard", 1.4)
	game.focus = game.residents.find(1)
	game.zoom = 7.5
	game.set_view()
	await shot("near", 1.0)
	game.zoom = 14.0
	game.focus = Vector3(0, .2, 4)
	game.set_view()
	game.windows.good = "carrot"
	# "short" takes only the windows that are usually being worked on.
	if OS.get_cmdline_user_args().has("short"):
		for m in ["orders", "badges", "shop"]:
			await game.act(m)
			await shot(m)
			await game.act("close")
		game.s.step = 9
		game.s.until = game.api.now() + 4000
		game.draw_ui()
		await shot("settled", 3.5)
		print("PASS look")
		quit()
		return
	for m in ["shop", "orders", "barn", "tasks", "badges", "crowd", "ferry", "friends", "settings"]:
		await game.act(m)
		await shot(m)
		await game.act("close")
	for t in ["work", "dog", "people", "rare", "island", "style"]:
		game.windows.tab = t
		await game.act("shop")
		await shot("shop-" + t)
	await game.act("close")
	await game.act("open_house:7")
	await shot("house")
	await game.act("close")
	game.glide_to(Vector3(-19, .2, 5.5), 11)
	await create_timer(.6).timeout
	game.route("f0")
	await shot("sow")
	game.trays.close()
	game.route("w_pot")
	await shot("pot")
	game.trays.close()
	await game.act("pet:1")
	await shot("pet", 1.0)
	game.trays.close()
	var c: Dictionary = game.s.residents[0]
	c.step = 9
	c.until = game.api.now() + 4000
	await game.trays.open("pet:1")
	await shot("resting", .5)
	game.trays.close()
	game.s.step = 9
	game.s.caseNo = 1
	game.s.until = c.until
	game.draw_ui()
	await shot("settling", 1.0)
	await shot("settled", 3.0)
	game.s.step = 15
	for id in ["aurora", "winter"]:
		game.s.map = id
		game.menu = ""
		game.focus = Vector3(-2, .2, 0)
		game.zoom = 17.0
		game.draw_ui()
		await shot("at-" + id, 1.0)
	print("PASS look")
	quit()
