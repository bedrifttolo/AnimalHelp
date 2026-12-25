extends SceneTree
# Real server, real taps: arrange the shelter by dragging, buying, turning, storing and undoing. With something in the hand there
# are only a cross, a turn, the shed and a check; with empty hands one narrow bar. Nothing else covers the shelter.
var game: Node


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: plan ", what, " ", game.error_text, " ", game.planner.state.code, " ", game.planner.state.bad)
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


# The buttons have to be on the screen, clear of the thing itself, and leave the shelter in view.
func standing(what: String) -> void:
	for i in 3:
		await process_frame
	var view: Rect2 = game.get_viewport().get_visible_rect()
	var spent := 0.0
	for b: Button in game.carry.find_children("*", "Button", true, false):
		if !b.is_visible_in_tree():
			continue
		var r := b.get_global_rect()
		spent += r.get_area()
		check(view.encloses(r), "a button off the screen after %s: %s %s" % [what, b.get_meta("action"), r])
		if game.planner.held != "":
			var middle := point(game.Ground.middle(game.Ground.info(game.planner.plan, game.planner.held)))
			check(!r.has_point(middle), "a button on top of the thing after " + what)
	check(!game.card.visible and spent < view.get_area() * .06, "the buttons take %.1f %% of the screen after %s" % [spent * 100 / view.get_area(), what])


# A place close by where this has room, so the test does not depend on how the yard is furnished.
func room_for(key: String) -> Vector2i:
	var plan: Dictionary = game.planner.whole(game.s.ground)
	var from := Vector2i(plan.spots[key][0], plan.spots[key][1])
	for ring in range(1, 9):
		for x in range(-ring, ring + 1):
			for z in range(-ring, ring + 1):
				if maxi(absi(x), absi(z)) != ring:
					continue
				plan.spots[key] = [from.x + x, from.y + z, 0]
				if game.Ground.survey(plan, game.current_level(), true, game.s.cleared).code == "":
					return from + Vector2i(x, z)
	return from


func at(cell: Vector2i) -> Vector2:
	return point(Vector3(cell.x + .5, 0, cell.y + .5))


func shown() -> Array:
	return game.carry.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree()).map(func(b): return b.get_meta("action"))


# A real press on a real button.
func push(action: String) -> void:
	await process_frame
	await process_frame
	var found: Array = game.carry.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and b.get_meta("action") == action)
	check(found.size() == 1, "%s is there to be tapped, only %s" % [action, shown()])
	if found.is_empty():
		return
	found[0].pressed.emit()
	await process_frame
	await process_frame
	while game.busy or game.sending:
		await process_frame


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
	await standing("opening")
	check(game.menu == "edit" and planner.visible and planner.state.code == "", "starts valid")
	check(shown() == ["add", "done"], "empty hands: add and done, got %s" % [shown()])
	# Pick the west house and drag it one metre; then onto the road, which must be refused.
	var house := Vector3(-6, .6, -2)
	tap(point(house))
	check(planner.held == "h1", "tap picks the house, got " + planner.held)
	await standing("lifting")
	check(shown() == ["putback", "rotate", "confirm"], "in the hand: cross, turn and check, got %s" % [shown()])
	check(planner.lawn.visible and planner.lawn.multimesh.instance_count > 100, "free ground is green")
	await shot("decorate")
	drag(point(Vector3(-6, 0, -2)), point(Vector3(-7, 0, -2)))
	check(planner.plan.spots.h1[0] == -7 and planner.undo.size() == 1, "drag moves by cells")
	drag(point(Vector3(-7, 0, -2)), point(Vector3(-7, 0, 2.6)))
	check(planner.state.code in ["LAND", "OVERLAP"] and planner.state.bad.has("h1"), "road is refused")
	await process_frame
	await shot("decorate-no")
	await push("confirm")
	check(planner.held == "h1" and int(game.s.ground.spots.h1[0]) == -6, "nothing is put down where it is red")
	# The cross brings it all the way back.
	await push("putback")
	check(planner.held == "" and planner.plan.spots.h1[0] == -6 and planner.undo.is_empty() and game.menu == "edit", "back where it was")
	tap(point(house))
	drag(point(Vector3(-6, 0, -2)), point(Vector3(-7, 0, -2)))
	await push("confirm")
	check(game.error_text == "" and game.menu == "edit" and planner.held == "" and int(game.s.ground.spots.h1[0]) == -7, "the check puts it down and the server knows")
	check("undo" in shown(), "can be undone")
	await push("undo")
	check(int(game.s.ground.spots.h1[0]) == -6, "undo")
	await push("redo")
	check(int(game.s.ground.spots.h1[0]) == -7 and planner.state.code == "", "redo")
	# Tapping the next thing leaves the first one where it was dragged.
	var home := Vector2i(6, -2)
	var next := room_for("h2")
	check(next != home, "somewhere to move the cat house")
	tap(point(Vector3(6, .6, -2)))
	drag(at(home), at(next))
	check(planner.changed() and planner.state.code == "", "dragged to %s" % next)
	tap(point(Vector3(-7, .6, -2)))
	check(planner.held == "h1", "on to the next thing, holds " + planner.held)
	await push("putback")
	check(Vector2i(game.s.ground.spots.h2[0], game.s.ground.spots.h2[1]) == next, "and the first one is saved")
	await push("undo")
	check(int(game.s.ground.spots.h2[0]) == 6, "back again")
	# Buy a red dog house, turn it, place another beside it.
	game.focus = Vector3(-3, .2, 5)
	await push("add")
	await shot("catalog")
	var coins: int = int(game.s.coins)
	await game.act("take:doghouse")
	await standing("buying")
	check(game.error_text == "" and int(game.s.coins) == coins - 60, "price")
	check(planner.held.begins_with("d") and planner.state.code == "", "lands on a free spot")
	check(shown() == ["putback", "rotate", "store", "confirm"], "things can go in the shed, got %s" % [shown()])
	await push("rotate")
	check(int(planner.plan.decor.back()[3]) == 1, "turn")
	await push("confirm")
	check(game.s.ground.decor.size() == opening + 1 and "another" in shown(), "stands there, and one more is offered")
	# Put a birch in the shed and take it out again for free.
	var birch := -1
	for i in planner.plan.decor.size():
		if planner.plan.decor[i][0] == "birch":
			birch = i
	planner.take("d%d" % birch)
	game.carry.refresh()
	await push("store")
	check(game.in_storage("birch") == 1 and game.s.ground.decor.size() == opening, "shed")
	coins = int(game.s.coins)
	await game.act("take:birch")
	check(int(game.s.coins) == coins and game.in_storage("birch") == 0, "free from the shed")
	await push("putback")
	check(game.in_storage("birch") == 1, "a cross puts it back in the shed")
	await game.act("take:birch")
	await push("confirm")
	await push("done")
	check(game.error_text == "" and game.menu == "", "back on the map")
	check(int(game.s.ground.spots.h1[0]) == -7 and game.s.ground.decor.size() == opening + 1, "stored on the server")
	await game.act("load")
	check(int(game.s.ground.spots.h1[0]) == -7, "still there after loading")
	# Move, from the card of one building: a check or a cross, and the map is back.
	next = room_for("h2")
	await game.act("move:h2")
	await standing("move")
	drag(at(home), at(next))
	await push("putback")
	check(game.menu == "" and int(game.s.ground.spots.h2[0]) == home.x, "the cross ends a single move")
	await game.act("move:h2")
	drag(at(home), at(next))
	await push("confirm")
	check(game.menu == "" and Vector2i(game.s.ground.spots.h2[0], game.s.ground.spots.h2[1]) == next, "the check ends a single move")
	# Leaving in the middle of something puts it back, and bought items stay owned.
	await game.act("edit")
	check(planner.held == "", "no selection before direct drag")
	drag(at(next), at(home))
	check(Vector2i(planner.plan.spots.h2[0], planner.plan.spots.h2[1]) == home, "drag before cancel")
	var before: Vector3 = game.focus
	press(at(home), true)
	game.drag_at = Vector2(1, 300)
	game.pan_draft(.25)
	check(game.focus.x < before.x, "edge pan while carrying a building")
	press(game.drag_at, false)
	await game.act("close")
	check(Vector2i(game.s.ground.spots.h2[0], game.s.ground.spots.h2[1]) == next and game.menu == "", "cancel")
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
