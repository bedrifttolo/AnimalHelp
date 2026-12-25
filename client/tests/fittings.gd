extends SceneTree
# Every room at a chosen stage of its buildings, with a picture of each in .local/fittings. stage=0 to 6.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/fittings/")
var stage := 0


func _initialize() -> void:
	start.call_deferred()


func shot(name: String) -> void:
	for i in 24:
		await process_frame
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + "%s-%d.png" % [name, stage])


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: fittings ", what)
		quit(1)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stage="):
			stage = int(a.get_slice("=", 1))
		if a.begins_with("profile="):
			# In a window the terms cover the game. This made-up profile has read them.
			var ok := ConfigFile.new()
			for k in ["terms", "privacy"]:
				ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
			ok.save("user://" + a.get_slice("=", 1) + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.hush = true
	await game.act("skip")
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 3" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]])
	await game.act("load")
	game.reduced = false
	var now := func():
		for k in ["2", "6", "7", "23", "26"]:
			game.s.built[k] = stage
	now.call()
	var who := int(game.s.residents[0].caseNo)
	for it: Array in [["bath", "bath"], ["coat", "clip"], ["fetch", "play"]]:
		game.salon(who, it[1])
		now.call()
		game.draw_ui()
		await shot(it[0])
	await game.act("close")
	game.menu = "games"
	now.call()
	game.draw_ui()
	await shot("games")
	game.menu = ""
	for it: Array in [["exam", 3], ["rest", 7]]:
		game.s.step = it[1]
		now.call()
		game.draw_ui()
		await shot(it[0])
	for room: String in game.room.Fittings.ALL:
		var things: Array = game.room.Fittings.of(room, game.s.built)
		# The playroom has its pool, pit, tunnel and trampoline from the first day. The others start bare.
		var first := 4 if room == "play" else 0
		check(things.size() == first if stage == 0 else things.size() > first, room + " furniture")
	print("PASS fittings • stage %d" % stage)
	quit()
