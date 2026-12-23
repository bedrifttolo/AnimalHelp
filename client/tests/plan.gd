extends SceneTree
# Real server, real taps: decorate the shelter by dragging, buying, turning, storing and undoing.
var game: Node


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: plan ", what, " ", game.error_text, " ", game.planner.state)
		quit(1)


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await create_timer(.7).timeout
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../art/previews/%s.png" % name))


func point(cell: Vector3) -> Vector2:
	return game.camera.unproject_position(cell)


func press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	game._unhandled_input(e)


func drag(from: Vector2, to: Vector2) -> void:
	press(from, true)
	for i in range(1, 13):
		var e := InputEventMouseMotion.new()
		e.position = from.lerp(to, i / 12.0)
		e.relative = (to - from) / 12.0
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		game._unhandled_input(e)
	press(to, false)


func tap(at: Vector2) -> void:
	press(at, true)
	press(at, false)


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = OS.get_cmdline_user_args().has("english")
	game.hush = true
	await game.act("skip")
	for a in ["next", "rug", "blanket", "harbor", "next", "sit", "blanket", "harbor"]:
		await game.act(a)
	await shot("shelter")
	var planner: Node3D = game.planner
	var opening: int = game.s.ground.decor.size()
	check(opening == game.Ground.Data.SETS[0].size(), "the yard opens furnished")
	await game.act("edit")
	check(game.menu == "edit" and planner.visible and planner.state.code == "", "starts valid")
	# Pick the west house and drag it one metre; then onto the road, which must be refused.
	var house := Vector3(-6, .6, -2)
	tap(point(house))
	check(planner.held == "h1", "tap picks the house, got " + planner.held)
	await shot("decorate")
	drag(point(Vector3(-6, 0, -2)), point(Vector3(-7, 0, -2)))
	check(planner.plan.spots.h1[0] == -7 and planner.undo.size() == 1, "drag moves by cells")
	drag(point(Vector3(-7, 0, -2)), point(Vector3(-7, 0, 1)))
	check(planner.state.code in ["LAND", "OVERLAP"] and planner.state.bad.has("h1"), "road is refused")
	game.draw_ui()
	await shot("decorate-no")
	check(!game.panel.find_children("*", "Button", true, false).any(func(b): return b.text in ["Lagre", "Save"]), "no save")
	await game.act("undo")
	check(planner.state.code == "" and planner.plan.spots.h1[0] == -7, "undo")
	# Buy a red dog house, turn it, place another beside it.
	game.focus = Vector3(-3, .2, 5)
	await game.act("add")
	await shot("catalog")
	var coins: int = int(game.s.coins)
	await game.act("take:doghouse")
	check(game.error_text == "" and int(game.s.coins) == coins - 60, "price")
	check(planner.held.begins_with("d") and planner.state.code == "", "lands on a free spot")
	await game.act("rotate")
	check(int(planner.plan.decor.back()[3]) == 1, "turn")
	# Put a birch in the shed and take it out again for free.
	var birch := -1
	for i in planner.plan.decor.size():
		if planner.plan.decor[i][0] == "birch":
			birch = i
	planner.take("d%d" % birch)
	await game.act("store")
	check(game.in_storage("birch") == 1, "shed")
	coins = int(game.s.coins)
	await game.act("take:birch")
	check(int(game.s.coins) == coins and game.in_storage("birch") == 0, "free from the shed")
	await game.act("done")
	await game.act("save")
	check(game.error_text == "" and game.menu == "", "server accepts")
	check(int(game.s.ground.spots.h1[0]) == -7 and game.s.ground.decor.size() == opening + 1, "stored on the server")
	await game.act("load")
	check(int(game.s.ground.spots.h1[0]) == -7, "still there after loading")
	# Cancelling leaves everything as it was, and bought items stay owned.
	await game.act("edit")
	check(planner.held == "", "no selection before direct drag")
	drag(point(Vector3(6, 0, -2)), point(Vector3(7, 0, -2)))
	check(planner.plan.spots.h2[0] == 7, "drag before cancel")
	var before: Vector3 = game.focus
	press(point(Vector3(7, 0, -2)), true)
	game.drag_at = Vector2(1, 300)
	game.pan_draft(.25)
	check(game.focus.x < before.x, "edge pan while carrying a building")
	press(game.drag_at, false)
	await game.act("close")
	check(int(game.s.ground.spots.h2[0]) == 6 and game.menu == "", "cancel")
	# The animals use what is there.
	var visits := {}
	for tick in 9000:
		game.residents.stamp = 0
		game.residents._process(.05)
		for pet in game.residents.pets:
			pet.data.needs[3] = 88.0
			if !pet.goal.is_empty():
				visits[pet.goal.kind] = true
	check(visits.size() >= 3, "animals visit %s" % [visits.keys()])
	await shot("shelter-after")
	# A finished shelter with many residents, drawn from a prepared state.
	var full: Dictionary = game.s.duplicate(true)
	full.xp = 104500
	for id in range(2, 51):
		if id not in [4, 17]:
			full.built[str(id)] = 1 + id % 3
	full.ground = game.Ground.start(50)
	check(game.Ground.survey(full.ground, 50).code == "", "every area opens valid")
	for i in range(4, 24):
		var c: Dictionary = full.residents[0].duplicate(true)
		c.caseNo = i
		c.partner = false
		full.residents.append(c)
	game.s = full
	for spot: Array in [["dogs", Vector3(20, .2, -5)], ["park", Vector3(-21, .2, -6)], ["woods", Vector3(22, .2, -30)], ["meeting", Vector3(14, .2, -47)], ["yard-full", Vector3(0, .2, -6)]]:
		game.focus = spot[1]
		game.zoom = 19
		game.draw_ui()
		for tick in 900:
			game.residents.stamp = 0
		game.residents._process(.05)
		await shot("area-" + spot[0])
	# A phone with a camera cutout on the left and a home bar below.
	game.keep_clear(Rect2(186, 0, 2250, 1143), Vector2(2622, 1206))
	await process_frame
	var view: Vector2 = root.get_visible_rect().size
	for bar: Control in [game.hud.goal, game.hud.left.shop, game.hud.right.friends, game.hud.right.settings]:
		var r := bar.get_global_rect()
		check(r.position.x >= view.x * 186 / 2622 and r.end.x <= view.x * 2436 / 2622, "clear of the cutout")
		check(r.end.y <= view.y * 1143 / 1206, "clear of the home bar")
	game.keep_clear(Rect2(Vector2.ZERO, view), view)
	print("PASS plan • drag, refuse, undo, buy, turn, shed, save, cancel, cutout. Animals used ", ", ".join(visits.keys()))
	game.sound.hush()
	await create_timer(.3).timeout
	quit()
