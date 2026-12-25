extends SceneTree
# Late-game screens drawn from a prepared state. No writes: the server rules have their own tests.
var game: Node
var labels := 0


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: late ", what)
		quit(1)


func show_menu(menu: String, name: String) -> String:
	game.menu = menu
	game.draw_ui()
	await process_frame
	var text := ""
	for part in [game.panel, game.windows, game.top]:
		for node in part.find_children("*", "", true, false):
			if (node is Label or node is Button) and node.is_visible_in_tree():
				text += node.text + "\n"
				labels += 1
	# Nothing may run off a 16:9 screen in either language.
	await process_frame
	var box: Rect2 = game.windows.frame.get_global_rect() if game.windows.visible else game.card.get_global_rect()
	if game.windows.visible or game.card.visible:
		check(box.end.x <= root.get_visible_rect().size.x and box.position.x >= 0, name + " width")
		check(box.position.y >= 40 and box.end.y <= root.get_visible_rect().size.y, name + " height %s" % box)
	if DisplayServer.get_name() != "headless":
		await create_timer(.4).timeout
		var folder := ProjectSettings.globalize_path("res://../.local/")
		root.get_texture().get_image().save_png(folder + "late-" + name + ".png")
	return text


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.hush = true
	game.reduced = true
	await game.act("skip")
	var s: Dictionary = game.s
	s.xp = 104500
	for id in range(1, 51):
		if id not in [4, 17]:
			s.built[str(id)] = 1 + id % 3
	s.collar = 3
	s.marks = 2
	s.offers = [{"hour": 1, "id": 47}, {"hour": 2, "id": 12}, {"hour": 3, "id": 44}, {"hour": 4, "id": 13}]
	s.album.append(s.album[0].duplicate(true))
	s.album[1].index = 9
	s.album[1].kind = "memory"
	s.places = {"used": 0, "total": 22, "partner": false, "open": true}
	for english in [false, true]:
		game.en = english
		var tag := "en" if english else "nb"
		var goals: String = await show_menu("tasks", tag + "-goals")
		check(goals.contains("Island route" if english else "Seil øyruta"), "task names")
		game.windows.tab = "style"
		check((await show_menu("shop", tag + "-shop")).contains("Plum" if english else "Plomme"), "collar")
		for window in ["orders", "barn", "ferry", "badges", "crowd", "levelup", "friends", "settings"]:
			check((await show_menu(window, tag + "-" + window)).length() > 20, window)
		for shelf: Array in game.windows.TABS:
			game.windows.tab = shelf[0]
			await show_menu("shop", tag + "-shop-" + shelf[0])
		for id in range(2, 51):
			game.windows.building = str(id)
			var seen: String = await show_menu("house", tag + "-build") if id in [2, 50] else ""
			if seen != "":
				check(seen.contains(game.purpose(id)), "purpose")
			check(game.purpose(id) != "", "purpose text")
		game.page_index = 1
		var book: String = await show_menu("album", tag + "-memory")
		check(book.contains("remember" if english else "husker"), "memory book")
		await game.act("task:1")
		check(game.menu == "practice" and game.activity.game == 3, "task opens its game")
		for i in 3:
			await game.act("pick3")
		check((await show_menu("practice", tag + "-task")).contains("Finish task" if english else "Fullfør oppdraget"), "task done")
		game.menu = ""
		# Every outcome has its own words in the family step and afterwards.
		var before: Dictionary = s.duplicate(true)
		for number in [3, 8, 9]:
			s.caseNo = number
			s.step = 12
			# The server never invites two families to these cases. The save this starts from has them.
			s.erase("suitors")
			await show_menu("", tag + "-choice%d" % number)
			var ask: String = await show_menu("suitors", tag + "-homes%d" % number)
			if number == 9:
				check(ask.contains("Memory book" if english else "Minnebok"), "quiet choice")
		game.s = before
		s = before
	print("PASS late • tasks, collars, badges, 49 purposes, memory book and outcomes, ", labels, " texts")
	game.sound.hush()
	await create_timer(.6).timeout
	quit()
