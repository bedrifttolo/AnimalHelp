extends SceneTree
# Tools in the hand: harvest and plant in one swipe, water, saw down a tree, shake, pour, hand over and gather.
# Real server and real finger movements. Nothing may jump, and what is seen must be what the server says.
var game: Node
var wrong := 0
var shots := false
var folder := ProjectSettings.globalize_path("res://../.local/field/")
var old := {}
var worst := 0.0
var before := .016
var finger := Vector2.ZERO


func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.get_slice("=", 1)
	return d


func check(ok: bool, what: String) -> void:
	if !ok:
		wrong += 1
		printerr("ERROR: field • ", what)


func shot(name: String) -> void:
	if !shots:
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func frame() -> void:
	await process_frame
	var now := maxf(.016, minf(.1, root.get_process_delta_time()))
	var dt := maxf(now, before)
	before = now
	var here := {}
	var field: Node3D = game.work.field
	for p: Dictionary in field.plants:
		if p.kind == "gone":
			continue
		here[p.node] = p.node.position
		if old.has(p.node):
			var step: float = p.node.position.distance_to(old[p.node])
			worst = maxf(worst, step)
			if step > 3.2 * dt + .05:
				check(false, "a plant jumped %.2f m" % step)
	var big: Array = field.gone.map(func(g): return g.it.node)
	if !field.thing.is_empty():
		big.append(field.thing.node)
	for n: Node3D in big:
		var up: Vector3 = n.basis.y.normalized()
		here[n] = up
		if old.has(n) and up.angle_to(old[n]) > 7.0 * dt + .1:
			check(false, "the tree snapped %.2f" % up.angle_to(old[n]))
	old = here


func wait(t: float) -> void:
	while t > 0:
		await frame()
		t -= root.get_process_delta_time()


func rest() -> void:
	await frame()
	while game.busy or game.sending:
		await frame()
	await frame()


func press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e, true)
	finger = at


func move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = at
	e.global_position = at
	e.relative = at - finger
	root.push_input(e, true)
	finger = at


func swipe(to: Vector2, steps := 14) -> void:
	var from := finger
	for i in range(1, steps + 1):
		move(from.lerp(to, i / float(steps)))
		await frame()


func bed(i: int) -> Vector2:
	return game.camera.unproject_position(game.work.bed_at(i) + Vector3(0, .1, 0))


func chip(id: String) -> Vector2:
	game.trays.refresh()
	game.trays.arrange()
	for c: Dictionary in game.trays.chips:
		if c.id == id:
			return c.at
	check(false, "no chip " + id)
	return Vector2(5, 5)


func look(at: Vector3, near: float) -> void:
	game.focus = at + Vector3(0, .2, 0)
	game.zoom = near
	game.set_view()
	await wait(.2)


func have(k: String) -> int:
	return game.Farm.have(game.s, k)


func start() -> void:
	shots = DisplayServer.get_name() != "headless"
	DirAccess.make_dir_recursive_absolute(folder)
	var ok := ConfigFile.new()
	for k in ["terms", "privacy"]:
		ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
	ok.save("user://" + arg("profile", "x") + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.hush = true
	game.reduced = false
	game.en = "english" in OS.get_cmdline_user_args()
	await game.act("skip")
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 24 5 '' leaves" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]])
	game.work.by_hand = true
	await game.act("load")
	await rest()
	game.menu = ""
	game.draw_ui()
	check(!game.work.field.still, "the ground is alive")
	# The gifts of the test account would cover the pictures.
	game.fx.bits.clear()
	var part := arg("part", "beds")
	if part == "beds":
		await beds()
	elif part == "wild":
		await wildness()
	else:
		await things()
		await visitor()
		await leaves()
	if !wrong:
		print("PASS field • ", part, ", largest step of a plant %.3f m" % worst)
	quit(mini(wrong, 1))


func beds() -> void:
	var mid: Vector3 = (game.work.bed_at(0) + game.work.bed_at(3)) / 2
	await look(mid, 7.5)
	for i in 4:
		press(bed(i), true)
		press(bed(i), false)
		await frame()
		check(game.trays.key == "f%d" % i, "hit bed %d" % i)
		game.trays.close()
	press(bed(0), true)
	press(bed(0), false)
	await wait(.4)
	check(game.trays.kind == "reap", "ripe bed offers a choice")
	check(game.trays.chips.any(func(c): return c.id == "basket") and game.trays.chips.any(func(c): return c.id == "wheat" or c.id == "carrot"), "harvest or plant")
	shot("1-choice")
	var count := have("carrot")
	press(chip("basket"), true)
	press(chip("basket"), false)
	await rest()
	check(game.trays.visible and have("carrot") == count and game.trays.swept.is_empty(), "tap never harvests")
	# Seeds over a ripe bed: cut and planted again in the same go.
	var had := have("carrot")
	press(chip("carrot"), true)
	await swipe(bed(0) - Vector2(70, 0))
	await swipe(bed(0), 8)
	await wait(.14)
	shot("2-cut")
	await wait(.32)
	shot("3-seeds")
	await wait(.3)
	shot("4-sprout")
	press(finger, false)
	await rest()
	check(game.s.farm.beds[0] is Dictionary and game.s.farm.beds[0].g == "carrot" and int(game.s.farm.beds[0].end) > game.api.now(), "planted again")
	check(have("carrot") == had + 2, "and harvested")
	# The blade alone leaves bare soil.
	press(bed(1), true)
	press(bed(1), false)
	await wait(.3)
	press(chip("basket"), true)
	await swipe(bed(1) - Vector2(60, 20))
	await swipe(bed(1), 7)
	await wait(.18)
	shot("5-blade")
	press(finger, false)
	await rest()
	await wait(.8)
	check(!(game.s.farm.beds[1] is Dictionary) and !game.work.crops[1].visible, "bare soil")
	check(game.work.field.plants.is_empty(), "nothing is left in the air")
	# Water on what is growing.
	var end := int(game.s.farm.beds[2].end)
	press(bed(2), true)
	press(bed(2), false)
	await wait(.3)
	shot("6-can")
	press(chip("can"), true)
	await swipe(bed(2), 12)
	await swipe(bed(3), 8)
	await wait(.1)
	shot("7-water")
	press(finger, false)
	await rest()
	check(int(game.s.farm.beds[2].end) < end and game.s.farm.beds[3].has("w"), "both grow faster")
	game.trays.open("f2")
	check(!game.trays.chips.any(func(c): return c.id == "can"), "once is enough")
	# All seeds can be reached.
	game.trays.open("f1")
	var seen := {}
	for i in game.trays.pages():
		for c: Dictionary in game.trays.chips:
			seen[c.id] = true
		game.trays.tapped("page|1")
	check(seen.size() == game.Farm.crops(game.current_level()).size(), "every seed is on a page")
	game.trays.close()


func wildness() -> void:
	var done := {}
	var list: Array = game.Ground.wild(game.s.cleared, game.current_level())
	# The ones out in the open first, so they can be seen.
	list.sort_custom(func(a, b): return a.cell.y > b.cell.y)
	for w: Dictionary in list:
		if done.has(w.kind):
			continue
		done[w.kind] = true
		await look(Vector3(w.cell.x + .5, 0, w.cell.y + .5), 9)
		var key := "wild:%d" % w.i
		var coins := int(game.s.coins)
		game.route(key)
		await wait(.4)
		check(game.trays.kind == "wild", "tools for %d" % w.kind)
		shot("w%d-1" % w.kind)
		var at: Vector2 = game.trays.anchor()
		if w.kind in [5, 1, 4]:
			press(chip("clear"), true)
			await swipe(at + Vector2(30, 0), 10)
			await swipe(at - Vector2(40, 0), 5)
			shot("w%d-2" % w.kind)
			if w.kind == 5:
				# Let go too early: it is still there, and nothing is paid.
				press(finger, false)
				await wait(.4)
				check(int(game.s.coins) == coins and !game.s.cleared.has(str(w.i)) and game.trays.visible, "nothing is paid halfway")
				press(chip("clear"), true)
				await swipe(at + Vector2(30, 0), 10)
			for i in 9:
				await swipe(at + Vector2(44 * (1 if i % 2 else -1), 0), 6)
			press(finger, false)
		else:
			press(chip("clear"), true)
			press(chip("clear"), false)
			check(!game.s.cleared.has(str(w.i)), "tap does not clear")
			press(chip("clear"), true)
			await swipe(at, 10)
			for i in 10:
				await swipe(at + Vector2(46 * (1 if i % 2 else -1), 0), 6)
			press(finger, false)
			await wait(.7)
			shot("w%d-2" % w.kind)
			await wait(.6)
		await wait(.3)
		shot("w%d-3" % w.kind)
		await wait(.5)
		shot("w%d-4" % w.kind)
		await rest()
		await wait(2.0)
		check(game.s.cleared.has(str(w.i)) and int(game.s.coins) < coins, "cleared %d" % w.kind)
		check(game.work.field.gone.is_empty() and game.work.field.thing.is_empty(), "and gone")
	check(done.size() == 6, "all six kinds")


func things() -> void:
	# A fruit tree of our own, a bowl and a flower bed.
	for i in game.s.ground.decor.size():
		var k: String = game.s.ground.decor[i][0]
		if k not in ["oak", "apple", "birch", "pine1", "flowerbed", "fountain", "pond"]:
			continue
		var key := "d%d" % i
		await look(game.Ground.middle(game.Ground.info(game.ground_of(game.s), key)), 10)
		game.route(key)
		await wait(.4)
		check(game.trays.kind == "deco", "choices for " + k)
		shot("d-%s-1" % k)
		var first: String = game.trays.chips[0].id
		press(chip(first), true)
		press(chip(first), false)
		await wait(.8)
		shot("d-%s-2" % k)
		await wait(1.2)
		game.trays.close()
	var key := "w_dish0"
	if game.s.bowls.has(key):
		await look(game.Ground.middle(game.Ground.info(game.ground_of(game.s), key)), 9)
		game.route(key)
		await wait(.4)
		var some: Array = game.trays.chips.filter(func(c): return c.ok)
		if check_some(some):
			var k: String = some[0].id
			var n := have(k)
			press(chip(k), true)
			await swipe(game.trays.anchor(), 12)
			await wait(.5)
			shot("bowl")
			await wait(.7)
			press(finger, false)
			await rest()
			check(have(k) < n, "food in the bowl")
	game.trays.close()


func check_some(list: Array) -> bool:
	check(!list.is_empty(), "something to pour")
	return !list.is_empty()


func visitor() -> void:
	if game.s.farm.guests.is_empty():
		check(false, "nobody came")
		return
	var g: Dictionary = game.s.farm.guests[0]
	await look(Vector3(1.4, 0, 2.6), 10)
	await wait(1.0)
	game.route("guest:%d" % int(g.no))
	await wait(.4)
	shot("guest")
	if have(g.want[0]) >= int(g.want[1]):
		var coins := int(game.s.coins)
		press(chip("give"), true)
		await swipe(game.trays.anchor(), 12)
		press(finger, false)
		await rest()
		check(int(game.s.coins) > coins, "paid for the goods")
	game.trays.close()


func leaves() -> void:
	check(game.work.sights.size() == int(game.s.event.left), "leaves are lying about")
	await look(game.work.sights[0].at, 26)
	var coins := int(game.s.coins)
	press(game.camera.unproject_position(game.work.sights[0].at + Vector3(0, .5, 0)), true)
	check(game.sweeping or game.ripe == "catch", "the finger is on the leaves")
	await swipe(finger + Vector2(40, 10), 5)
	for guard in 8:
		if game.work.sights.is_empty():
			break
		await swipe(game.camera.unproject_position(game.work.sights[0].at + Vector3(0, .5, 0)), 14)
		if guard == 0:
			shot("rake")
	press(finger, false)
	await rest()
	check(!game.s.has("event") and int(game.s.coins) > coins, "all gathered in one swipe, left %d, %s" % [game.work.sights.size(), game.s.get("event", {})])
