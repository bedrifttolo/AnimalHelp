extends SceneTree
# Real server: litters, growing up, naps, tasks, finds and choices, by the same taps as a player.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/nest/").path_join("en/" if OS.get_cmdline_user_args().has("english") else "nb/")
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .7) -> void:
	if !seen:
		await process_frame
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: nest ", what, " ", game.error_text)
		quit(1)


func quiet() -> void:
	for i in 1500:
		await process_frame
		if !game.sending and !game.busy:
			return
	check(false, "never quiet")


func press(text: String) -> bool:
	for b in game.windows.find_children("*", "Button", true, false):
		if b.text == text and !b.disabled and b.is_visible_in_tree():
			b.pressed.emit()
			await quiet()
			await process_frame
			return true
	check(false, "no button " + text)
	return false


func inside(name: String) -> void:
	await process_frame
	await process_frame
	var box: Rect2 = game.windows.frame.get_global_rect()
	check(box.position.x >= 0 and box.end.x <= root.get_visible_rect().size.x and box.position.y >= 0 and box.end.y <= root.get_visible_rect().size.y, name + " runs off %s" % box)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = OS.get_cmdline_user_args().has("english")
	game.hush = true
	await game.act("skip")
	var out := []
	var home := ProjectSettings.globalize_path("res://..").simplify_path()
	var code := OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 14,24,34,4,10,22,25,17,44,54" % [home, game.s.friendCode]], out, true)
	print("\n".join(out).strip_edges())
	check(code == 0, "seed")
	await game.act("load")
	var s: Dictionary = game.s
	check(s.nests.size() == 2 and s.nests[0].has("pups"), "nests")
	check(s.quick.size() == 3 and s.today.list.size() == 4, "tasks")
	check(game.residents.litters.size() == 1, "litter on the map")
	# Small ones are small, and grow with their age.
	var size_of := func(id: int) -> float: return game.residents.pets.filter(func(p): return p.id == id)[0].node.size / game.residents.pets.filter(func(p): return p.id == id)[0].node.breed.size
	check(size_of.call(14) == 1.0 and size_of.call(10) < .95, "sizes")
	await shot("map", 5.0)
	var at: Vector3 = game.residents.nest_at(int(s.nests[0].no))
	game.focus = Vector3(at.x, .2, at.z)
	game.zoom = 7.0
	game.set_view()
	await shot("litter", 1.2)
	# Without bubbles and from close up: do they lie well beside each other, and is everyone the right size?
	game.marks.visible = false
	game.zoom = 3.6
	game.set_view()
	await shot("close", .5)
	for id: int in [10, 22, 25]:
		var p: Vector3 = game.residents.find(id)
		game.focus = Vector3(p.x, .2, p.z)
		game.set_view()
		await shot("small%d" % id, .5)
	game.marks.visible = true
	await game.act("nursery")
	await inside("nest")
	await shot("nest-new")
	await press("Peek in" if game.en else "Kikk inn")
	check(game.s.nests[0].seen, "seen")
	await inside("nest")
	await shot("nest")
	await press("Open" if game.en else "Åpne")
	await inside("book")
	await shot("book")
	game.windows.nursery.page = "who"
	game.windows.show_window("nursery")
	await inside("who")
	await shot("who")
	var free: Array = game.s.residents.filter(func(c): return c.get("bar", "") == "")
	print("free: ", free.size(), " bars: ", game.s.residents.map(func(c): return "%d %s" % [int(c.caseNo), c.get("bar", "")]))
	check(!free.is_empty(), "someone free")
	if !free.is_empty():
		game.windows.nursery.turn("with:%d" % int(free[0].caseNo))
		game.windows.show_window("nursery")
		await inside("with")
		await shot("with")
	await game.act("close")
	await game.act("tasks")
	for scroll: ScrollContainer in game.windows.find_children("*", "ScrollContainer", true, false):
		await process_frame
		scroll.scroll_vertical = 330
	await shot("tasks2")
	await game.act("close")
	for m in ["tasks", "crowd"]:
		await game.act(m)
		await inside(m)
		await shot(m)
		await game.act("close")
	# The find of the day is one tap on the bubble.
	check(game.s.has("find"), "find")
	game.route("dig")
	await quiet()
	check(!game.s.has("find") and int(game.s.farm.stats.dig) == 1, "dug")
	# Asleep: a letter z over the head, and a blanket.
	var sleepers: Array = game.residents.pets.filter(func(p): return game.residents.asleep(p))
	print("asleep: ", sleepers.size(), " of ", game.residents.pets.size())
	if sleepers.is_empty():
		var one: Dictionary = game.residents.pets[0]
		one.data.nap = game.api.now() + 900
		game.residents.settle(one)
		sleepers = [one]
	var id: int = sleepers[0].id
	var spot: Vector3 = game.residents.find(id)
	game.focus = Vector3(spot.x, .2, spot.z)
	game.zoom = 7.0
	game.set_view()
	await shot("asleep", 1.4)
	check(sleepers[0].node.pose in ["sleep", "curl"], "sleeping pose")
	await game.act("pet:%d" % id)
	await shot("tray", 1.0)
	game.trays.close()
	# The grooming room fits the smallest ones too.
	for small: int in [10, 22, 25]:
		game.salon(small, "bath")
		check(game.care_room.visible, "care room")
		await shot("room%d" % small, 1.2)
	await game.act("close")
	# Every event draws its own window, also the ones with a choice.
	var kept: Dictionary = game.s.duplicate(true)
	for e: Dictionary in game.windows.Life.Data.EVENTS:
		var how: PackedStringArray = e.how.split(":")
		game.s.event = {"id": e.id, "no": 9, "left": int(how[-1]) if how[0] in ["tap", "do"] else 1, "until": game.api.now() + 9000, "pets": []}
		game.menu = "event"
		game.windows.show_window("event")
		await inside("event " + e.id)
		if e.id in ["bark", "picky", "secret", "mother"]:
			await shot("event-" + e.id, .5)
	game.s = kept
	await game.act("close")
	print("PASS nest • %s • litter, book, choice, tasks, find, nap, %d events" % ["english" if game.en else "norsk", game.windows.Life.Data.EVENTS.size()])
	game.sound.hush()
	await create_timer(.3).timeout
	quit()
