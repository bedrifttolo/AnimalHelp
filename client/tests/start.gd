extends SceneTree
# The opening: loading, Play for a new player, straight in for a known one, and a kind word without a connection.
var folder := ProjectSettings.globalize_path("res://../.local/start/")


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait: float) -> void:
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: start ", what)
		quit(1)


func open() -> Node:
	var game: Node = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	return game


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var game := await open()
	game.en = OS.get_cmdline_user_args().has("english")
	game.cover.say()
	check(game.cover != null, "opening shown")
	await shot("loading", .9)
	for i in 600:
		await process_frame
		if game.cover.waiting:
			break
	check(game.cover.waiting, "new player is asked")
	await shot("play", .8)
	game.cover.leave()
	await shot("in", .25)
	await create_timer(.8).timeout
	check(game.cover == null, "gone")
	await game.act("skip")
	game.queue_free()
	await process_frame
	game = await open()
	for i in 900:
		await process_frame
		if game.cover == null:
			break
	check(game.cover == null and int(game.s.step) == 15, "known player walks straight in")
	game.queue_free()
	await process_frame
	game = await open()
	game.s = {}
	game.offline = true
	game.cover.done()
	for i in 600:
		await process_frame
		if game.cover == null or game.cover.waiting:
			break
		game.s = {}
	await shot("lost", .6)
	print("PASS start")
	quit()
