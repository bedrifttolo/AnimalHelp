extends SceneTree
# Real server: one story played by hand with the tools, with a picture of every step in .local/rooms.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/rooms/")


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .9) -> void:
	await create_timer(wait).timeout
	# A covered window is not drawn on macOS, so ask for a picture.
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: rooms ", what, " ", game.error_text)


func mouse(at: Vector2, pressed: bool, move := false) -> void:
	var e: InputEventMouse = InputEventMouseMotion.new() if move else InputEventMouseButton.new()
	e.position = at
	if move:
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
	else:
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
	game.care._input(e)


# Drags a tool from the card and does with it what a finger would: hold, sweep, scrub or circle.
func use(id: String, picture := "") -> void:
	var before := int(game.s.step)
	for t: Dictionary in game.care.tools():
		if t.id != id:
			continue
		game.care.take(t)
		game.care.from = Vector2(300, 600)
		mouse(Vector2(320, 580), false, true)
		var i := 0
		while !game.care.held.is_empty() and !game.care.ending and i < 900:
			var at: Vector2 = game.care.target()
			if t.kind == "rub":
				at += Vector2(sin(i * .5) * 40, cos(i * .3) * 20)
			elif t.kind == "wrap":
				at += Vector2(cos(i * .3), sin(i * .3)) * 64
			elif t.kind == "search" and i < 60:
				at += Vector2(260 - i * 4, 0)
			mouse(at, false, true)
			await process_frame
			i += 1
			if id == "soap" and i == 8:
				var before_lift: float = game.care.share()
				mouse(at, false)
				game.care.take(t)
				check(before_lift > 0 and game.care.share() == before_lift, "progress after lifting the soap")
			if i == 34 and picture != "":
				await shot(picture, 0)
			if t.kind == "place" and i > 36:
				mouse(at, false)
				break
		var inside := false
		while game.care.ending or game.busy:
			if id == "blanket" and game.care.ending and !game.care.fast():
				var local_p: Vector3 = game.room.props.t_carrier.to_local(game.actor.global_position)
				if local_p.z < .42:
					check(absf(local_p.x) < .22 and local_p.z >= -.02, "carrier wall")
					inside = inside or local_p.z < .06
			await process_frame
		if id == "blanket" and !game.care.fast():
			check(inside, "puppy did not enter the carrier")
	var whole: Array = game.care.tools()
	check(int(game.s.step) == before + 1 or game.care.done.has(id) and whole.any(func(t): return t.id == id), "tool " + id)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	# With a window the game asks for the terms first; here they are already read.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("profile="):
			var ok := ConfigFile.new()
			for k in ["terms", "privacy"]:
				ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
			ok.save("user://" + a.get_slice("=", 1) + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.en = !OS.get_cmdline_user_args().has("norsk")
	game.hush = true
	game.draw_ui()
	if OS.get_cmdline_user_args().has("part=2"):
		await second()
	else:
		await first()
	print("PASS rooms")
	quit()


# Tilly, by hand, from the pier to her bed.
func first() -> void:
	await shot("00-dock")
	await use("rug", "00-rug")
	await shot("01-carrier")
	await use("blanket")
	await shot("02-clinic", 1.2)
	await use("scanner", "02-scan")
	await shot("03-check", .3)
	await use("lens", "03-lens")
	await shot("04-exam", .3)
	await use("stetho", "04-heart")
	await use("thermo", "04-thermo")
	await use("bandage", "04-wrap")
	await shot("05-mud", .6)
	await use("soap", "05-soap")
	await shot("05-foam", .1)
	await use("shower", "05-shower")
	await shot("05-wet", .1)
	await use("towel", "05-towel")
	await shot("06-food", .3)
	await use("bowl", "06-bowl")
	await shot("07-bed", 1.8)
	await use("nest", "07-nest")
	await shot("08-rest", 2.4)
	await use("ball")
	await use("rope", "08-toys")
	await use("mouse")
	check(int(game.s.step) == 9, "play corner")
	await shot("09-site")
	await game.act("ready")
	check(int(game.s.step) == 10, "finished for free")
	await shot("10-corner")


# Basil, on the harbor's own buttons, all the way home.
func second() -> void:
	await game.act("skip")
	await game.act("next")
	await shot("20-basil")
	for a in ["rug", "blanket"]:
		await game.act(a)
	await shot("22-basil", 1.0)
	for a in ["id", "exam", "vet", "dry"]:
		await game.act(a)
	await game.act("meal")
	await game.act("bed")
	await shot("28-window", 2.4)
	# Which family comes is drawn by the server, so the last scenes are set up here for the pictures.
	game.s.step = 12
	game.draw_ui()
	await shot("32-families", 1.6)
	game.s.step = 13
	game.s.home = 0
	game.draw_ui()
	await shot("33-goodbye", 1.2)
	game.s.album.append(game.s.album[0].duplicate())
	game.s.step = 14
	game.draw_ui()
	await shot("34-home", 1.2)
