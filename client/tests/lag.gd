extends SceneTree
# How long the game stands still when something changes: each part timed on a full shelter.
var game: Node


func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.get_slice("=", 1)
	return d


func time(what: String, f: Callable) -> void:
	var from := Time.get_ticks_usec()
	f.call()
	print("%-34s %7.1f ms" % [what, (Time.get_ticks_usec() - from) / 1000.0])


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	game.hush = true
	await game.act("skip")
	var out := []
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s %s %s" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode, arg("level", "30"), arg("pets", "16")]], out, true)
	await game.act("load")
	await process_frame
	print("save ", JSON.stringify(game.s).length(), " bytes")
	time("second look, nothing changed", game.draw_ground)
	game.s.bowls.w_dish0.n = 0 if int(game.s.bowls.w_dish0.n) else 3
	time("a bowl runs empty", game.draw_ground)
	game.s.bowls.w_dish0.n = 0 if int(game.s.bowls.w_dish0.n) else 3
	time("and is filled again", game.draw_ground)
	game.s.jobs = [{"id": 20.0, "tier": 1.0, "start": game.api.now() - 50, "end": game.api.now() + 5000}]
	time("a building starts", game.draw_ground)
	time("draw_ui", game.draw_ui)
	time("settle", game.settle)
	time("marks", game.marks.gather)
	time("hud", game.hud.refresh)
	time("decorate opens", func(): game.menu = "edit"; game.plan_open(); game.draw_ui())
	time("something is lifted", func(): game.planner.take("d3"); game.draw_ui())
	time("and moved one cell", func(): game.planner.moving = true; game.planner.move_to(game.planner.here() + Vector2i(1, 0)))
	time("and let go", func(): game.planner.moving = false; game.planner.refresh(); game.draw_ui())
	time("decorate closes", func(): game.menu = ""; game.planner.active = false; game.draw_ui())
	for i in 240:
		await process_frame
	time("shop", func(): game.menu = "shop"; game.draw_ui())
	time("shop closes", func(): game.menu = ""; game.draw_ui())
	time("care room", func(): game.salon(int(game.s.residents[0].caseNo), "bath"))
	time("next animal", func(): game.care_room.step(1))
	time("back to the yard", func(): game.menu = ""; game.draw_ui())
	var a := Time.get_ticks_usec()
	for i in 10:
		await game.api.send("load", 0)
	print("ten loads ", (Time.get_ticks_usec() - a) / 10000.0, " ms each")
	quit()
