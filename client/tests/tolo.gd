extends SceneTree
# The open house: on top for everybody without being friends, a walk around it, home again, and the owner's own way in.
# The password comes from .env.tolo. Without that file only the visit is tested.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/tolo/")
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .8) -> void:
	if !seen:
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + "ui_" + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: tolo ", what, " • ", game.windows.social.note, " • ", game.error_text)
		quit(1)


func open() -> void:
	await process_frame
	await process_frame
	game = current_scene
	while game.busy or game.s.is_empty():
		await process_frame
	game.hush = true
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()


func press(at: Vector2, to := Vector2.INF) -> void:
	for down in [true, false]:
		if !down and to != Vector2.INF:
			var m := InputEventMouseMotion.new()
			m.button_mask = MOUSE_BUTTON_MASK_LEFT
			m.position = to
			m.relative = to - at
			game._unhandled_input(m)
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = down
		b.position = at if down or to == Vector2.INF else to
		game._unhandled_input(b)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	if seen:
		# A window shows the terms first. This synthetic player has said yes.
		var ok := ConfigFile.new()
		for k in ["terms", "privacy"]:
			ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
		for a in OS.get_cmdline_user_args():
			if a.begins_with("profile="):
				ok.save("user://" + a.get_slice("=", 1) + ".legal")
	change_scene_to_file("res://scenes/Harbor.tscn")
	await open()
	await game.act("skip")
	var mine: String = game.s.friendCode
	var social: RefCounted = game.windows.social
	check(social.call_of("") != "", "no name to look up yet")
	# Nobody is a friend, and there it is.
	await game.act("friends")
	var until := Time.get_ticks_msec() + 8000
	while social.open_house.is_empty() and Time.get_ticks_msec() < until:
		await process_frame
	check(social.open_house.get("name", "") == "Tolo (Owner)", "on top for a new player")
	check(game.s.get("social", {}).get("friends", []).is_empty(), "no friends needed")
	var first: Button = null
	for b: Button in game.windows.find_children("*", "Button", true, false):
		if b.text.strip_edges() in ["Visit", "Besøk", "Odwiedź"]:
			first = b
			break
	check(first != null, "a button to visit")
	await shot("friends")
	game.focus = Vector3(-9, .2, 2)
	game.zoom = 11.0
	var t := Time.get_ticks_msec()
	await game.act("friend:visit:" + str(social.open_house.id))
	print("visit opened in ", Time.get_ticks_msec() - t, " ms")
	check(game.menu == "visit" and game.snapshot.name == "Tolo (Owner)", "visiting")
	check(game.snapshot.ground.decor.size() > 380 and game.snapshot.pets.size() > 30 and int(game.snapshot.level) == 120, "everything is there")
	check(game.work.on_show.size() == 8, "the beds are full")
	check(!game.panel.find_children("*", "Button", true, false).any(func(b): return "heart" in b.text), "no hearts to a stranger")
	await shot("visit", 1.2)
	# Dragging walks, a tap tells the name and changes nothing.
	var before: Vector3 = game.focus
	press(Vector2(500, 300), Vector2(380, 260))
	check(game.focus.distance_to(before) > .5, "can walk around")
	press(Vector2(640, 300))
	check(game.menu == "visit", "looking is allowed")
	await shot("name", .3)
	for i in 10:
		await game.act("stroll")
		if i in [0, 1, 3]:
			await shot("place%d" % i, 1.4)
	check(game.stroll == 0, "ten places and back at the first")
	await game.act("close")
	check(game.menu == "" and game.focus.distance_to(Vector3(-9, .2, 2)) < .1 and game.work.on_show.is_empty(), "home again, where I was")
	await game.act("account")
	await shot("account")
	await game.act("withpassword")
	social.login = "tolo_owner"
	social.secret = "not the password at all"
	await game.act("enter")
	check(social.note != "" and !game.api.second and social.secret == "", "a wrong password is refused and forgotten")
	await shot("password")
	await game.act("load")
	check(game.s.friendCode == mine, "still in my own")
	var file := ProjectSettings.globalize_path("res://../.env.tolo")
	if FileAccess.file_exists(file):
		for l in FileAccess.get_file_as_string(file).split("\n"):
			if l.begins_with("TOLO_PASSWORD="):
				social.secret = l.trim_prefix("TOLO_PASSWORD=")
		var own: String = game.api.profile
		game.act("enter")
		while !game.api.second:
			await process_frame
		await create_timer(.3).timeout
		await open()
		check(game.s.user == "Tolo (Owner)" and game.api.profile == own + "_two" and game.s.friendCode != mine, "inside Tolo's")
		check(game.offline == false and int(game.s.house) == 12 and game.s.farm.posts.size() == 28, "all of it")
		await shot("inside", 2.5)
		await game.act("friends")
		await create_timer(.6).timeout
		check(game.windows.social.open_house.is_empty(), "not a guest in its own house")
		await game.act("account")
		await shot("inside_account")
		game.act("leavesecond")
		while game.api.second:
			await process_frame
		await create_timer(.3).timeout
		await open()
		check(game.s.friendCode == mine and game.api.profile == own, "back in my own, untouched")
		check(game.api.has_second() == "tolo_owner", "the way back is remembered")
	print("PASS tolo")
	quit()
