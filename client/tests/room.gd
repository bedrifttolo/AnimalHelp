extends SceneTree
# Real server: who waits on the pier, letting another in first, a rescue trip, and houses that give places.
const Lang = preload("res://domain/lang.gd")
const Life = preload("res://domain/life.gd")
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/room/").path_join("en/" if OS.get_cmdline_user_args().has("english") else "pl/" if OS.get_cmdline_user_args().has("polski") else "nb/")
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
		printerr("ERROR: room ", what, " ", game.error_text)
		quit(1)


func quiet() -> void:
	for i in 1500:
		await process_frame
		if !game.sending and !game.busy:
			return
	check(false, "never quiet")


func press(text: String) -> void:
	for b in game.windows.find_children("*", "Button", true, false):
		if b.text.strip_edges() == text and !b.disabled and b.is_visible_in_tree():
			b.pressed.emit()
			await quiet()
			await process_frame
			return
	check(false, "no button " + text)


func inside(name: String) -> void:
	await process_frame
	await process_frame
	var box: Rect2 = game.windows.frame.get_global_rect()
	check(box.position.x >= 0 and box.end.x <= root.get_visible_rect().size.x and box.position.y >= 0 and box.end.y <= root.get_visible_rect().size.y, name + " runs off %s" % box)


func seed_(level: int, how: String) -> void:
	var out := []
	var home := ProjectSettings.globalize_path("res://..").simplify_path()
	var code := OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s %d 9 %s" % [home, game.s.friendCode, level, how]], out, true)
	print("\n".join(out).strip_edges())
	check(code == 0, "seed")
	await game.act("load")
	# The jump between two test shelters is not something that was won.
	game.fx.bits.clear()


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = OS.get_cmdline_user_args().has("english")
	if OS.get_cmdline_user_args().has("polski"):
		Lang.use("pl")
	game.hush = true
	await game.act("skip")
	await seed_(20, "plain")
	var s: Dictionary = game.s
	var free: int = int(s.places.total) - int(s.places.used) - int(s.places.kept)
	check(int(s.pier.n) > 1 and int(s.pier.n) <= free, "as many on the pier as there are places %s %s" % [s.pier, s.places])
	await game.act("center")
	game.zoom = 17.0
	game.set_view()
	await shot("yard", 3.0)
	await game.route("pier")
	check(game.menu == "arrivals", "the pier opens the page")
	await inside("arrivals")
	await shot("three")
	var second: int = int(s.line[0]) if !s.get("line", []).is_empty() else game.next_case() + 1
	await press(game.title_for(second))
	check(game.next_case() == second and game.menu == "arrivals", "another one first")
	await shot("chosen")
	# Daria does the check-in for one of them. No experience for it, and the window stays for the next.
	var xp := int(game.s.xp)
	var was: Dictionary = game.s.get("event", {})
	await press(game.windows.words("La Daria gjøre det", "Let Daria do it"))
	var guest: Array = game.s.residents.filter(func(c): return int(c.caseNo) == second)
	check(guest.size() == 1 and int(guest[0].step) == 9 and int(guest[0].until) > game.api.now() and int(guest[0].life.shots) == 1, "moved straight in")
	# An event on the island may ask for just this, and then its own reward comes at the same moment.
	if !was.is_empty() and int(game.s.get("event", {}).get("no", 0)) != int(was.no):
		print("event done by the check-in: ", was.id)
		xp += int(game.Life.event(was.id).xp)
	check(int(game.s.xp) == xp and game.menu == "arrivals", "no experience, still here: %d to %d, page %s" % [xp, int(game.s.xp), game.menu])
	await inside("after")
	await shot("moved")
	await seed_(20, "empty")
	check(int(game.s.pier.n) == 0, "nobody there")
	await game.act("arrivals")
	await inside("empty")
	await shot("empty")
	var coins := int(game.s.coins)
	var cost: int = Life.trip_cost(game.current_level(), "cat")
	var paid := false
	for b in game.windows.find_children("*", "Button", true, false):
		if !paid and b.is_visible_in_tree() and b.text.strip_edges() == str(cost):
			b.pressed.emit()
			await quiet()
			paid = true
	check(paid and game.s.has("trip") and int(game.s.coins) == coins - cost, "the van is off")
	check(int(game.s.trip.end) - int(game.s.trip.start) == Life.trip_time(game.s), "as long as it said")
	await shot("van", 3.2)
	await game.act("arrivals")
	await inside("trip")
	await shot("trip")
	await game.act("home:trip:%d" % Life.finish_price(int(game.s.trip.end) - game.api.now()))
	check(!game.s.has("trip") and int(game.s.pier.n) == 1, "back with someone: " + game.error_text)
	await game.act("arrivals")
	await shot("back")
	# The shop says what a house is worth, and the price is the one the server wants.
	await game.act("goto:shop:dog")
	await inside("shop")
	await shot("houses")
	var price: int = Life.shop_price(game.s, "doghouse")
	await game.act("get:doghouse:%d" % price)
	check(game.error_text == "" and Life.shop_price(game.s, "doghouse") > price, "the next one costs more " + game.error_text)
	await seed_(20, "full")
	check(int(game.s.pier.n) == 0 and int(game.s.places.used) + int(game.s.places.kept) >= int(game.s.places.total), "full, and nobody waits %s" % game.s.places)
	await game.act("arrivals")
	await inside("full")
	await shot("full")
	await game.act("nursery")
	await inside("nursery")
	await shot("nursery")
	# Animals by the houses, helpers in the yard.
	await seed_(60, "fine")
	await game.act("build")
	await inside("buildings")
	await shot("buildings")
	await game.act("open_house:39")
	await shot("building")
	await game.act("close")
	await game.act("center")
	check(game.work.team.size() == game.s.crew.size(), "every helper is out")
	check(game.residents.spots.filter(func(o): return o.kind == "house").size() > 15, "houses are places to be")
	# One job each: a volunteer comes for nothing, the others for a wage.
	game.windows.tab = "crew"
	await game.act("shop")
	await inside("helpers")
	await shot("helpers")
	if 1 not in game.s.crew.map(func(n): return int(n)):
		await press(game.windows.words("Ja takk!", "Yes, please!"))
	game.windows.tab = "crew"
	await game.act("shop")
	await press(game.windows.words("Start vakten", "Start shift"))
	check(game.s.shifts.has("1") and game.error_text == "", "the volunteer is at work")
	await game.act("hire:2:9000")
	var pay: int = Life.wage(game.current_level(), 2)
	coins = int(game.s.coins)
	await game.act("shift:2:%d" % pay)
	check(int(game.s.coins) == coins - pay and game.s.shifts.has("2"), "wage paid " + game.error_text)
	game.windows.tab = "crew"
	await game.act("shop")
	await shot("shift")
	await game.act("close")
	check(!game.work.team[2].places.is_empty(), "off to the garden")
	game.zoom = 15.0
	game.set_view()
	await shot("life", 9.0)
	game.focus = Vector3(-8, .2, -8)
	game.set_view()
	await shot("life2", 6.0)
	game.village.nature = "fjord"
	game.draw_ground()
	await shot("summer", 3.0)
	for i in game.village.get_child_count():
		var jet: Node = game.village.get_child(i)
		if jet is GPUParticles3D and jet.amount == 16:
			game.focus = jet.position * Vector3(1, 0, 1)
			game.zoom = 4.0
			game.set_view()
			await shot("water", 1.0)
			break
	if failed():
		return
	print("PASS room • %s • pier, first in line, trip, houses, helpers" % ("english" if game.en else Lang.code))
	quit()


func failed() -> bool:
	return game.error_text != ""
