extends SceneTree
# Flags of the world: say where you are from, get the first flag free, find others by name and put them up.
var game: Node
var failed := false
var folder := ProjectSettings.globalize_path("res://../.local/nation/")
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .4) -> void:
	if !seen:
		await process_frame
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: nation ", what, " ", game.error_text)
		failed = true
		quit(1)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = !OS.get_cmdline_user_args().has("norsk")
	game.hush = true
	await game.act("skip")
	var home := ProjectSettings.globalize_path("res://..").simplify_path()
	check(OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 24 5" % [home, game.s.friendCode]]) == 0, "seed")
	await game.act("load")
	await game.act("nation")
	check(game.windows.visible, "window")
	await shot("choose")
	game.windows.fill_flags(game.windows.body.find_children("*", "GridContainer", true, false)[0], "nor", true)
	await shot("search")
	await game.work_on("nation:f_no", Vector2(600, 400))
	check(game.s.nation == "f_no" and int(game.s.items.f_no) == 1 and game.menu == "shop", "chosen, and the flag is in the shed")
	await shot("shelf")
	game.menu = ""
	for k in ["f_no", "f_us", "f_jp", "f_br"]:
		await game.act("take:" + k)
		check(game.error_text == "" and game.planner.held != "", "take " + k)
		if k == "f_no":
			await shot("hold")
		await game.act("done")
	await game.act("save")
	check(game.error_text == "" and game.menu == "", "saved")
	var up: Array = game.s.ground.decor.filter(func(t): return String(t[0]).begins_with("f_"))
	check(up.size() == 4, "four flags up")
	game.focus = game.Ground.middle(game.Ground.info(game.ground_of(game.s), "d%d" % (game.s.ground.decor.size() - 2))) + Vector3(0, .2, 1)
	game.zoom = 11.0
	await shot("map", 1.2)
	await game.act("friends")
	await shot("friends", .8)
	if failed:
		return
	print("PASS flags • free first, search, buy, place, save")
	quit()
