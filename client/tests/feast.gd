extends SceneTree
# Every feast of the year: the island, the shelf in the shop and the garland. The clock on the server is left alone,
# so all but today's feast are only shown, and today's things are bought for real.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/feast/")
var failed := false
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .5) -> void:
	if !seen:
		await process_frame
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: feast ", what, " ", game.error_text)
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
	var real: String = game.s.get("feast", "")
	var plan: Dictionary = game.s.fest.duplicate()
	var feasts: Dictionary = preload("res://domain/life_data.gd").FEASTS
	for f: String in feasts:
		game.menu = ""
		game.s.feast = f
		game.s.season = {"newyear": "w", "valentine": "w", "lunar": "w", "christmas": "w", "easter": "s", "may": "s", "midsummer": "u"}.get(f, "a")
		game.s.fest = {"day": 0, "now": f, "until": game.api.now() + 86400 * 5, "next": "easter", "at": game.api.now() + 86400 * 90}
		for g: Dictionary in game.work.guests.values():
			g.body.queue_free()
		game.work.guests.clear()
		game.draw_ground()
		game.draw_ui()
		await shot(f, .9)
		game.act("feast")
		check(game.windows.visible and game.windows.garland.visible and game.windows.tab == "feast", f)
		await shot(f + "-shop")
	game.s.feast = ""
	game.s.fest.now = ""
	game.menu = ""
	game.draw_ground()
	game.draw_ui()
	check(!game.hud.left.feast.visible, "no button between feasts")
	game.act("feast")
	await shot("between")
	await game.act("load")
	check(game.s.get("feast", "") == real and game.s.fest.now == plan.now, "the server decides the date")
	if real != "":
		check(game.s.fest.gift, "a present waits")
		game.menu = "greeting"
		game.draw_ui()
		await shot("greeting")
		var gems := int(game.s.gems)
		await game.work_on("greet", Vector2(600, 400))
		check(int(game.s.gems) == gems + 5 and !game.s.fest.gift and game.menu == "shop", "present")
		var wear: Dictionary = preload("res://domain/life_data.gd").WEAR
		for k: String in wear:
			if wear[k].feast == real and int(wear[k].price):
				var had := int(game.s.closet.get(k, 0))
				await game.act("buywear:%s:%d" % [k, wear[k].price])
				check(int(game.s.closet.get(k, 0)) == had + 1, "bought " + k)
				break
	if failed:
		return
	print("PASS feasts • ", feasts.size(), " • today ", real)
	quit()
