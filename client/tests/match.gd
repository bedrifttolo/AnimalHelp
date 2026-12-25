extends SceneTree
# One window for every new home: from the care room, on a visit, in the story, for the owner and for lasting care.
# Everybody is shown with what is good and what is not, the player too, and every way out leads back where it came from.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/match/")
var bad := 0


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		bad += 1
		push_error("match " + what + " • menu " + game.menu + " " + game.error_text)


func shot(name: String, wait := .6) -> void:
	await create_timer(wait if DisplayServer.get_name() != "headless" else .02).timeout
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func quiet() -> void:
	await process_frame
	while game.busy or game.sending:
		await process_frame


func buttons(start_: String) -> Array:
	return game.windows.body.find_children("*", "Button", true, false).filter(func(b): return String(b.get_meta("action", "")).trim_prefix("?").begins_with(start_))


func words() -> String:
	return " | ".join(game.windows.body.find_children("*", "Label", true, false).map(func(l): return l.text))


# Presses until it is done: some answers ask to be sure first.
func press(start_: String) -> void:
	for n in 2:
		var all := buttons(start_)
		if all.is_empty():
			return
		all[0].pressed.emit()
		await quiet()


func family(n: int) -> Dictionary:
	return {"no": 3, "who": 12, "picks": [n], "until": game.api.now() + 9000, "offers": [
		{"p": {"n": 2, "f": 4, "m": 12, "w": 1, "h": 1, "c": 3, "d": 3, "q": 3}, "fit": 91, "why": ["pace+", "home+", "yard+"], "rate": 1.0, "coins": 214},
		{"p": {"n": 1011, "f": 24, "m": 7, "w": 4, "h": 3, "c": 5, "d": 0, "q": 4}, "fit": 38, "why": ["pets+", "pace-", "home-"], "rate": 2.1, "rich": 1, "coins": 449}]}


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var ok := ConfigFile.new()
	for k in ["terms", "privacy"]:
		ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("profile="):
			ok.save("user://" + a.get_slice("=", 1) + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await quiet()
	while game.s.is_empty() and game.error_text == "":
		await process_frame
	await quiet()
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	for a: String in OS.get_cmdline_user_args():
		if a in ["nb", "pl"]:
			game.speak(a)
	game.hush = true
	await game.act("skip")
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 14,24,34,4,16,22,18,19,13" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]], [], true)
	# A busy computer may answer later than the game waits. The player would try again, and so does this.
	for n in 3:
		await game.act("load")
		if !game.offline and game.s.get("residents", []).size() >= 5:
			break
	check(game.s.get("residents", []).size() >= 5, "animals live here")
	game.s.erase("family")
	# From the care room, everyone gets the same window: a family, and the player when that is allowed.
	for it: Array in [[14, 2], [22, 2], [18, 1], [19, 1], [13, 1]]:
		var n: int = it[0]
		if game.resident(n).is_empty() or game.resident(n).get("partner", false):
			continue
		game.salon(n)
		await process_frame
		var door: Array = game.care_room.info.find_children("*", "Button", true, false).filter(func(b): return b.text == game.tr2("Finn et hjem", "Find a home"))
		check(door.size() == 1, "a way to a home for %d" % n)
		if door.is_empty():
			continue
		door[0].pressed.emit()
		await quiet()
		check(game.menu == "adopthere" and game.windows.visible, "the window opens for %d" % n)
		check(buttons("mine:").size() == it[1] - 1, "only who may stay can stay, %d" % n)
		check(buttons("open:").size() == 1, "the story is one tap away, %d" % n)
		await shot("care-%d" % n)
		await game.act("close")
		check(game.menu == "salon" and game.chosen == n, "back to the care room from %d" % n)
	# Visits can be paused from here, and the window stays.
	await game.act("adopthere:14")
	await press("do:keep:14")
	await quiet()
	check(game.menu == "adopthere" and !buttons("do:keep:14").is_empty(), "pause keeps the window")
	await game.act("close")
	# With a family at the door the care room shows them, and the player beside them.
	game.s.family = family(14)
	await game.act("adopthere:14")
	check(buttons("do:adopt:3").size() == 2 and buttons("mine:14").size() == 1, "three homes side by side")
	await shot("visit-care")
	game.s.erase("family")
	await game.act("close")
	await game.act("close")
	game.s.family = family(16)
	await game.act("families")
	check(buttons("do:adopt:3").size() == 2 and buttons("mine:16").size() == 1, "the same on the map")
	await shot("visit-map")
	game.s.family.offers = game.s.family.offers.slice(0, 1)
	game.draw_ui()
	await shot("visit-one")
	game.s.family.picks = [16, 14]
	game.draw_ui()
	check(buttons("mine:").is_empty(), "two at once go to a family")
	game.s.erase("family")
	await game.act("close")
	# The words for the player: good and bad.
	var said: Dictionary = game.windows.matching.you(14, game.resident(14), true)
	check(said.why.any(func(k): return k[0]) and said.why.any(func(k): return !k[0]) and int(said.fit) >= 20, "both sides are told")
	var rows: Array = []
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node server/tests/suit.cjs" % ProjectSettings.globalize_path("res://..").simplify_path()], rows)
	var server: Variant = JSON.parse_string(str(rows[0]))
	check(server is Array and server.size() == 400, "answers from the server's own rule")
	for it: Array in server:
		var mine: Dictionary = game.windows.matching.Homes.suit(it[0], game.windows.matching.Homes.ISLAND, false)
		if int(mine.fit) != int(it[1].fit) or mine.why != it[1].why:
			check(false, "measured like a family: %s %s" % [it, mine])
			break
	# The whole way in the story: play, ask, two families and the player.
	# Families come when they like, so the first friend somebody asks for is the one.
	var who := -1
	var tried: Array = []
	for n: int in [16, 22, 14, 24, 34, 4]:
		if game.resident(n).is_empty() or game.resident(n).get("partner", false):
			continue
		await game.act("open:%d" % n)
		if Array(game.s.needs).slice(1).any(func(v): return float(v) < 70):
			await game.act("tend")
		await game.act("play")
		tried.append([n, int(game.s.step), game.error_text])
		if int(game.s.step) == 11:
			await game.act("ask")
		if int(game.s.step) == 12:
			who = n
			break
		await game.act("harbor")
	if who >= 0:
		await create_timer(1.9).timeout
		await quiet()
		check(game.menu == "suitors" and buttons("left").size() == 1 and buttons("right").size() == 1 and buttons("mine:%d" % who).size() == 1, "the window opens by itself")
		await shot("story")
		await press("left")
		check(int(game.s.step) == 13 and game.menu == "", "goodbye scene")
		await game.act("back")
		await create_timer(1.9).timeout
		check(game.menu == "suitors", "and back to the choice")
		await press("mine:%d" % who)
		check(int(game.s.step) == 14, "a home with the player")
		await shot("mine")
		await game.act("post")
		check(game.resident(who).has("mine"), "lives here for good")
	else:
		check(false, "nobody asked for any of them: " + str(tried))
	# The owner, lasting care, and the practice story: same cards, only drawn here.
	for n: int in [13, 19, 18, 20]:
		game.s.step = 12
		game.s.caseNo = n
		game.s.erase("suitors")
		game.menu = "suitors"
		game.draw_ui()
		check(buttons("left").size() == 1 and buttons("right").size() == (0 if n == 13 else 1), "choices of %d" % n)
		check(n != 19 or words().contains(game.tr2("Minnebok", "Memory book")), "quiet choice")
		await shot("known-%d" % n)
	if bad == 0:
		print("PASS match • one window for every new home")
	game.sound.hush()
	quit(1 if bad else 0)
