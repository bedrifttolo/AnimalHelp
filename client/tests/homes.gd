extends SceneTree
# Families: the visit with a home-or-money choice, the same choice in the story, and swiping ripe beds from the map.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/homes/")


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		push_error("homes " + what + " • menu " + game.menu)


func shot(name: String, wait := .5) -> void:
	await create_timer(wait if DisplayServer.get_name() != "headless" else .02).timeout
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func quiet() -> void:
	while game.busy or game.sending:
		await process_frame


func mouse(at: Vector2, pressed: Variant) -> void:
	var e: InputEventMouse
	if pressed == null:
		e = InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
	else:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
	e.position = at
	e.global_position = at
	game._unhandled_input(e)


func offers(rich: bool) -> Array:
	return [
		{"p": {"n": 2, "f": 4, "m": 12, "w": 1, "h": 1, "c": 3, "d": 3, "q": 3}, "fit": 91, "why": ["pace+", "home+", "yard+"], "rate": 1.0, "coins": 214},
		{"p": {"n": 1011, "f": 24, "m": 35 if !rich else 7, "w": 4, "h": 3, "c": 5, "d": 0, "q": 4}, "fit": 38, "why": ["pets+", "pace-", "home-"], "rate": 2.1, "rich": 1 if rich else 0, "coins": 449},
	]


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
	await process_frame
	while game.busy:
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.en = !OS.get_cmdline_user_args().has("norsk")
	await game.act("skip")
	# Daria has ripe carrots ready at her tenth stop. From there the guide is left.
	for n in 9:
		await game.work_on("guide:%d" % (n + 1), Vector2.ZERO)
		await quiet()
	await game.act("leave_tour")
	await quiet()
	game.hush = true
	if game.menu != "":
		await game.act("close")
	await create_timer(1.2 if DisplayServer.get_name() != "headless" else .05).timeout
	if game.glide:
		game.glide.kill()
	check(game.menu == "" and !game.guide.visible, "the map is free")
	# One swipe straight over the ripe carrots.
	var before: int = int(game.s.farm.store.get("carrot", 0))
	var ripe: Array = []
	for i in game.s.farm.beds.size():
		var b: Variant = game.s.farm.beds[i]
		if b is Dictionary and int(b.end) <= game.api.now():
			ripe.append(i)
	check(ripe.size() >= 2, "ripe beds to begin with")
	game.focus = game.Ground.middle(game.Ground.info(game.ground_of(game.s), "f%d" % ripe[0]))
	game.zoom = 14
	game.set_view()
	await shot("beds", 1.2)
	var way: Array = ripe.map(func(i): return game.camera.unproject_position(game.Ground.middle(game.Ground.info(game.ground_of(game.s), "f%d" % i))))
	check(way.all(func(p): return root.get_visible_rect().grow(-60).has_point(p)), "beds in view " + str(way))
	mouse(way[0], true)
	check(game.ripe != "", "a ripe bed under the finger")
	mouse(way[0] + Vector2(18, 0), null)
	check(game.sweeping, "the basket follows")
	for p: Vector2 in way.slice(1):
		mouse(p, null)
		await process_frame
	await shot("swipe", .1)
	mouse(way[-1], false)
	await quiet()
	var left: Array = ripe.filter(func(i): return game.s.farm.beds[i] is Dictionary)
	check(left.is_empty(), "every bed was picked, left " + str(left))
	# The visit, on a shelter with animals in it.
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 12 4" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]], [], true)
	await game.act("load")
	var c: Dictionary = game.s.residents[0] if game.s.residents.size() else {}
	check(!c.is_empty(), "somebody lives here")
	game.s.family = {"no": 3, "who": 12, "picks": [int(c.caseNo)], "until": game.api.now() + 9000, "offers": offers(true)}
	game.menu = "families"
	game.draw_ui()
	await shot("visit", .8)
	check(game.windows.body.find_children("*", "Button", true, false).size() >= 5, "both can be asked and chosen")
	var tall: float = game.windows.frame.size.y * game.windows.frame.scale.y
	check(tall <= game.windows.size.y - 46 and game.windows.frame.size.y < 660, "fits on the screen, %d at %.2f" % [tall, game.windows.frame.scale.y])
	game.s.family.offers = offers(false)
	game.s.family.offers[0].asked = 1
	game.s.family.offers[1].asked = 2
	game.draw_ui()
	await shot("asked", .5)
	game.s.family.offers = offers(false).slice(0, 1)
	game.draw_ui()
	await shot("alone", .5)
	# The same choice in the story.
	game.s.step = 12
	game.s.caseNo = 1
	game.s.suitors = offers(true)
	game.menu = ""
	game.draw_ui()
	await shot("story", 1.2)
	game.menu = "suitors"
	game.draw_ui()
	await shot("suitors", .6)
	game.s.step = 15
	game.s.erase("suitors")
	for w in ["shop", "tasks"]:
		game.menu = w
		game.draw_ui()
		await shot(w, 1.0)
	print("PASS homes • %d beds in one swipe, carrots %d before" % [ripe.size(), before])
	quit()
