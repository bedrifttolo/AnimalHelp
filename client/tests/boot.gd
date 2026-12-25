extends SceneTree
# The app the way it really opens, from Start.tscn: the picture is up at once, the bar never stops, a new player meets the
# crew and is asked to play, and a known player sees their own character and their own animals, also with calm movements.
# Pictures in .local/boot when it runs with a window.
var folder := ProjectSettings.globalize_path("res://../.local/boot/")
var profile := "boot"
var wrong := 0
var last := 0
var worst := 0
var cover: Control
var still_for := 0.0
var longest := 0.0
var share := 0.0


func _initialize() -> void:
	start.call_deferred()


func _process(dt: float) -> bool:
	var now := Time.get_ticks_msec()
	if last and is_instance_valid(cover) and !cover.waiting:
		worst = maxi(worst, now - last)
		if cover.share < share - .001:
			fail("the bar went backwards")
		still_for = 0.0 if cover.share > share + .0002 or cover.share >= .999 else still_for + dt
		longest = maxf(longest, still_for)
		share = cover.share
	last = now
	return false


func fail(what: String) -> void:
	wrong += 1
	printerr("ERROR: boot • ", what)


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func open(name: String) -> Dictionary:
	worst = 0
	longest = 0.0
	share = 0.0
	var begun := Time.get_ticks_msec()
	var first: Node = load("res://scenes/Start.tscn").instantiate()
	root.add_child(first)
	cover = first.get_child(0).get_child(0)
	var up := Time.get_ticks_msec() - begun
	var seen := {}
	while is_instance_valid(cover) and !cover.waiting and !cover.leaving and Time.get_ticks_msec() - begun < 25000:
		await process_frame
		if is_instance_valid(cover) and cover.crew:
			seen = {"people": cover.crew.people.size(), "pets": cover.crew.pets.map(func(p): return p.breed.id), "me": cover.crew.people.map(func(p): return p.get("look").get("top", "") if p.get("look") is Dictionary else ""), "walking": cover.crew.walkers.size()}
	shot(name)
	seen.time = Time.get_ticks_msec() - begun
	seen.up = up
	print("%s: picture after %d ms, in after %d ms, longest stop %d ms, bar still %.1f s, %s" % [name, up, seen.time, worst, longest, seen])
	if seen.time > 20000:
		fail(name + " never opened")
	if longest > 1.2:
		fail("%s: the bar stood still for %.1f s" % [name, longest])
	return seen


func shut() -> void:
	var game: Node = current_scene
	if game:
		game.queue_free()
	current_scene = null
	for i in 5:
		await process_frame


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("profile="):
			profile = a.get_slice("=", 1)
	var ok := ConfigFile.new()
	for k in ["terms", "privacy"]:
		ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
	ok.save("user://" + profile + ".legal")
	# Nobody has been here before.
	var seen := await open("new")
	# Without a screen the game goes straight in and nobody comes to meet anybody. That part needs a window.
	var seen_by_eye := DisplayServer.get_name() != "headless"
	if seen_by_eye and !cover.waiting:
		fail("a new player was not asked")
	if seen_by_eye and (int(seen.get("people", 0)) < 3 or seen.get("pets", []).size() < 3):
		fail("too few came to meet the new player")
	var game: Node = current_scene
	if is_instance_valid(cover):
		cover.leave()
	await create_timer(1.2).timeout
	if is_instance_valid(cover):
		fail("the picture stayed")
	if !game or !game.has_method("draw_ui"):
		fail("the game is not the scene that runs")
		quit(1)
		return
	game.hush = true
	await game.act("skip")
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 16" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]])
	await game.act("load")
	var mine: Array = game.s.residents.slice(0, 5).map(func(c): return int(c.caseNo))
	# A character of one's own, as the mirror saves it.
	var hero := preload("res://views/hero.gd")
	var look: Dictionary = hero.whole({})
	for k in {"hair": "r_hcurlybob", "skin": 9, "eyes": 3, "mouth": 1}:
		look[k] = {"hair": "r_hcurlybob", "skin": 9, "eyes": 3, "mouth": 1}[k]
	game.windows.mirror.draft = look
	await shut()
	var file := FileAccess.open("user://" + profile + ".cache", FileAccess.READ)
	var got: Dictionary = file.get_var()
	file.close()
	got.me = look
	file = FileAccess.open("user://" + profile + ".cache", FileAccess.WRITE)
	file.store_var(got)
	file.close()
	for calm: bool in [false, true]:
		var prefs := ConfigFile.new()
		prefs.load("user://" + profile + ".cfg")
		prefs.set_value("prefs", "reduced", calm)
		prefs.save("user://" + profile + ".cfg")
		seen = await open("calm" if calm else "known")
		if seen_by_eye and (seen.get("people", 0) < 2 or seen.get("pets", []).is_empty()):
			fail("the player's own were not there")
		if is_instance_valid(cover) and cover.crew and !cover.crew.OWN.is_empty() and seen.get("people", 0) and cover.crew.cast_name() != "own":
			fail("somebody else stood where the player's own character belongs")
		await create_timer(1.5).timeout
		if is_instance_valid(cover) or !current_scene or int(current_scene.s.get("step", 0)) != 15:
			fail("a known player does not walk straight in")
		await shut()
	print("own animals: ", mine)
	await no_line()
	if !wrong:
		print("PASS boot • ", "with a window" if seen_by_eye else "without a window: who comes to meet the player is not looked at")
	quit(mini(wrong, 1))


# Without a connection: a known player sees the island as it was, and somebody new is told kindly. Both can try again or
# practice.
func no_line() -> void:
	node_added.connect(func(n: Node):
		if n.get_script() and n.get_script().resource_path.ends_with("services/session.gd"):
			n.ready.connect(func(): n.url = "http://127.0.0.1:9/v2/")
	)
	for new: bool in [false, true]:
		if new:
			for end: String in ["cache", "drawn", "sent", "session", "auth", "id"]:
				DirAccess.remove_absolute("user://" + profile + "." + end)
		share = 0.0
		var first: Node = load("res://scenes/Start.tscn").instantiate()
		root.add_child(first)
		cover = first.get_child(0).get_child(0)
		var until := Time.get_ticks_msec() + 20000
		while is_instance_valid(cover) and !cover.waiting and Time.get_ticks_msec() < until:
			await process_frame
		await create_timer(1.5).timeout
		var name := "lost" if new else "away"
		shot(name)
		if is_instance_valid(cover) != new and DisplayServer.get_name() != "headless":
			fail(name + ": the opening picture does not know who is there")
		var said := ""
		for b: Button in root.find_children("*", "Button", true, false):
			if b.is_visible_in_tree():
				said += b.text + " "
		if !said.contains("Practice"):
			fail(name + ": no way to practice without a connection")
		if !new and current_scene.api.now() < 1700000000:
			fail("the clock is unknown without a connection")
		if is_instance_valid(cover):
			cover.leave()
			await create_timer(1.0).timeout
		await shut()
