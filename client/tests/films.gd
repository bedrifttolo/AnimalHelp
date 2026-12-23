extends SceneTree
# Films for diamonds against a stand-in phone and server: a new player waits, three films pay, a film closed early does
# not count, no film, the pause, and that sound comes back on.
var game: Node
var desk := Desk.new()
var reply := "SEEN"
var asked: Array = []


class Desk:
	extends Node
	var game: Node
	var said: Array = []
	var book := {"n": 0, "need": 3, "gems": 2, "level": 3, "left": 3, "rounds": 3, "next": 0}

	func now() -> int:
		return game.api.now()

	func online(action: String, more := {}) -> Dictionary:
		said.append(action)
		if action == "ad_start":
			if book.next > now():
				return {"code": "REST", "ads": book.duplicate()}
			return {"code": "OK", "ticket": "t1", "user": "me", "ads": book.duplicate()}
		var gems := 0
		if action == "ad_seen":
			assert(more.ticket == "t1")
			book.n += 1
			if book.n == 3:
				book.merge({"n": 0, "left": 2, "next": now() + 14400}, true)
				gems = 2
		return {"code": "OK", "gems": gems, "ads": book.duplicate()}


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: films ", what, " • ", desk.said, desk.book, asked, " menu=", game.menu, " shown=", game.windows.now_shown, " step=", game.s.get("step"), " busy=", game.busy, " offline=", game.offline, " ", game.error_text)
		quit(1)


func has_button(part: String) -> bool:
	return game.windows.find_children("*", "Button", true, false).any(func(b): return b.is_visible_in_tree() and b.text.contains(part))


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await create_timer(.7).timeout
	RenderingServer.force_draw()
	var folder := ProjectSettings.globalize_path("res://../.local/films/")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder + name + ".png")


func start() -> void:
	create_timer(60).timeout.connect(func(): check(false, "took too long"))
	# In a window the terms cover the game. This made-up profile has read them.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("profile="):
			var file := ConfigFile.new()
			for k in ["terms", "privacy"]:
				file.set_value("legal", k, preload("res://views/legal.gd").VERSION)
			file.save("user://" + arg.get_slice("=", 1).validate_filename() + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.hush = true
	await game.act("skip")
	desk.game = game
	root.add_child(desk)
	game.films.api = desk
	preload("res://services/settings.gd").pretend = {"ads/ios_unit": game.films.PRACTICE + "1", "ads/android_unit": ""}
	game.phone.pretend = func(q: Dictionary) -> Dictionary:
		asked.append(q)
		return {"code": reply} if q.do == "film" else {"prices": {}} if q.do == "prices" else {"code": "NONE"}
	for lang: String in ["nb", "en", "pl"]:
		game.speak(lang)
		await game.act("gems")
		await create_timer(.2).timeout
		check(!has_button({"nb": "Se film", "en": "Watch ad", "pl": "Reklama"}[lang]), "level first " + lang)
		await shot("low-" + lang)
	game.speak("nb")
	desk.book.level = 0
	await game.act("gems")
	await create_timer(.2).timeout
	check(has_button("Se film 1 av 3"), "offer")
	for lang: String in ["en", "pl", "nb"]:
		game.speak(lang)
		await game.act("gems")
		await shot("offer-" + lang)
	reply = "NO"
	await game.act("film")
	check(desk.book.n == 0 and !desk.said.has("ad_seen"), "closed early")
	check(!AudioServer.is_bus_mute(0), "sound is back")
	reply = "NONE"
	await game.act("film")
	check(desk.book.n == 0 and game.menu == "gems", "nothing to show")
	reply = "SEEN"
	await game.act("film")
	check(desk.book.n == 1 and has_button("Se film 2 av 3"), "one of three")
	check(asked.any(func(q): return q.get("ticket", "") == "t1" and q.user == "me"), "ticket goes along")
	await game.act("film")
	await game.act("film")
	await create_timer(.2).timeout
	check(desk.book.next > game.api.now() and !has_button("Se film"), "rest")
	await shot("rest-nb")
	preload("res://services/settings.gd").pretend = {"ads/ios_unit": "", "ads/android_unit": ""}
	check(!game.films.ready_here(), "no ads without a unit")
	print("PASS films")
	quit()
