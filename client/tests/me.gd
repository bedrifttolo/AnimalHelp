extends SceneTree
# The player's own character against the real server: make a look, try on, buy, keep, meet it on the island.
var game: Node
var failed := false
var folder := ProjectSettings.globalize_path("res://../.local/me/")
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
		printerr("ERROR: me ", what, " ", game.error_text)
		failed = true
		quit(1)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("profile=") and seen:
			# This made-up player has already read what comes before the game.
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
	game.en = !OS.get_cmdline_user_args().has("norsk")
	game.hush = true
	await game.act("skip")
	var home := ProjectSettings.globalize_path("res://..").simplify_path()
	check(OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 24 5" % [home, game.s.friendCode]]) == 0, "seed")
	await game.act("load")
	while game.cover:
		await process_frame
	check(!game.s.has("me"), "no look yet")
	await game.act("me")
	var m: RefCounted = game.windows.mirror
	check(game.windows.visible and m.hero != null, "window")
	check(m.page == "avatar" and m.tab == "figure", "the first question is who you are")
	await shot("who", 3.0)
	m.sex(1)
	check(m.draft.man == 1 and m.draft.hair == m.HIS.hair, "a man")
	await shot("man", 2.0)
	m.sex(0)
	check(m.draft.man == 0 and m.draft.hair == m.HERS.hair, "a woman")
	for pick: Array in [["skin", 4], ["eyes", 3], ["tint", 5], ["hair", "r_curly"], ["freckles", 1]]:
		m.choose(pick[0], pick[1])
	m.sex(1)
	check(m.draft.hair == "r_curly", "what is chosen by hand stays")
	m.undo(true)
	check(m.draft.man == 0 and m.draft.hair == "r_curly", "undo")
	m.undo(false)
	check(m.draft.man == 1, "redo")
	m.sex(0)
	for page: String in ["avatar", "fashion", "mine"]:
		for t: Array in m.BODY if page == "avatar" else m.CLOTHES:
			m.go(page, t[0])
			m.fill()
			await process_frame
			check(m.grid.get_child_count() > 0, "nothing on the page " + page + " " + t[0])
			if page != "mine":
				await shot(page + "_" + t[0], 1.4 if page == "avatar" else .7)
	m.go("fashion", "outfit")
	m.fill()
	await process_frame
	# Everything an outfit has is put on, and what is not owned is listed.
	m.outfit("casual")
	check(m.wears("casual") and !m.missing().is_empty() and m.missing().all(func(k): return !m.owned(k)), "outfit")
	await shot("outfit")
	m.turn_to("off", Vector2.ZERO)
	check(m.missing().is_empty(), "taken off")
	# A dress takes the place of trousers, and trousers bring an ordinary top back.
	m.choose("top", "r_sundress_daisy")
	check(m.is_dress(m.draft.top), "dress")
	m.choose("low", "r_trousers")
	check(!m.is_dress(m.draft.top), "trousers again")
	m.go("fashion", "top")
	m.choose("top", "r_nordic")
	await process_frame
	await process_frame
	check(m.missing() == ["r_nordic"], "tried on, not owned")
	await shot("try")
	var coins := int(game.s.coins)
	m.turn_to("buy", Vector2(600, 400))
	while game.sending:
		await process_frame
	check(game.s.robe.has("r_nordic") and int(game.s.coins) == coins - 160 and m.missing().is_empty(), "bought")
	await shot("bought")
	await game.work_on(m.text(), Vector2(600, 400))
	check(game.s.me.top == "r_nordic" and int(game.s.me.skin) == 4 and game.menu == "", "kept")
	check(game.work.me.worn.top == "r_nordic", "the character on the island wears it")
	game.glide_to(game.work.me.position + Vector3(0, .2, 0), 9.0)
	await shot("island", 1.2)
	var me: Node3D = game.work.me
	print("ME at ", me.global_position, " seen ", me.is_visible_in_tree(), " screen ", game.camera.unproject_position(me.global_position), " of ", root.size, " layers ", me.find_children("*", "MeshInstance3D", true, false).map(func(m): return [m.name, m.layers, m.is_visible_in_tree(), m.skeleton]), " bones ", me.bones.get_bone_count(), " zoom ", game.zoom, " focus ", game.focus)
	check(game.work.is_me(game.camera, game.camera.unproject_position(game.work.me.position + Vector3(0, .8, 0))) or !seen, "can be tapped")
	game.work.mine.rest = 0.0
	await shot("stroll", 3.0)
	for i in 900:
		if game.work.me.pose == "kneel" or !seen:
			break
		if game.work.mine.road.is_empty():
			game.work.mine.rest = 0.0
		await process_frame
	game.glide_to(game.work.me.position + Vector3(0, .2, 0), 9.0)
	await shot("company", 1.0)
	check(game.reduced or !seen or game.work.me.speed > 0 or game.work.me.pose == "kneel" or game.work.me.position.distance_to(Vector3(1.4, 0, 4.6)) > .5, "walks about")
	await game.act("friends")
	await shot("friends")
	if failed:
		return
	print("PASS me • look, try on, buy, keep, on the island")
	quit()
