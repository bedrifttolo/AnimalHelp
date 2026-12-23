extends SceneTree
# Hands-on care against the real server: every tab in the care room, each tool, and what it leaves behind.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/care/")
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .6) -> void:
	if !seen:
		await process_frame
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: care ", what, " ", game.error_text)
		quit(1)


# Waits until the last action has been answered.
func quiet() -> void:
	for i in 1200:
		await process_frame
		if !game.sending and !game.busy and game.care_room.job.is_empty() and game.care_room.showing <= 0:
			return
	check(false, "never quiet")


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
	var level := "24"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("level="):
			level = a.get_slice("=", 1)
	var home := ProjectSettings.globalize_path("res://..").simplify_path()
	var code := OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s %s 5" % [home, game.s.friendCode, level]], out, true)
	print("\n".join(out).strip_edges())
	check(code == 0, "seed")
	await game.act("load")
	if OS.get_cmdline_user_args().has("part=windows"):
		await windows()
		return
	await shot("map", 1.6)
	var all: Array = game.s.residents.filter(func(c): return c.has("life") and !c.get("partner", false))
	check(all.size() > 2, "animals")
	var id := int(all[0].caseNo)
	for t in ["food", "bath", "clip", "health", "play", "clothes"]:
		game.salon(id, t)
		check(game.care_room.visible and game.care_room.list.get_child_count() > 0, t)
		await shot(t)
	game.salon(id, "bath")
	var dirty: float = game.resident(id).life.coat
	game.care_room.begin("wash:", game.care_room.list)
	if seen:
		game.care_room.job.auto = true
		await shot("foam", 1.6)
		await shot("rinse", 1.6)
	await quiet()
	check(game.resident(id).life.coat > dirty, "bath")
	await shot("clean", 1.8)
	id = int(all[1].caseNo)
	game.salon(id, "clip")
	await shot("long")
	game.care_room.begin("cut:natural", game.care_room.list)
	if seen:
		game.care_room.job.auto = true
		await shot("cutting", 1.1)
	await quiet()
	check(game.resident(id).life.hair < 20, "clip")
	await shot("short", 1.8)
	id = int(all[0].caseNo)
	game.salon(id, "health")
	game.care_room.begin("paws", game.care_room.list)
	if seen:
		game.care_room.job.auto = true
		await shot("nails", 1.0)
	await quiet()
	check(game.resident(id).life.nails < 10, "nails")
	game.salon(id, "food")
	var meal: String = game.Life.at_hand(game.s, ["food"], game.feline(id))
	var eaten: float = game.resident(id).life.food
	game.care_room.begin("feed:" + meal, game.care_room.list)
	await shot("eating", 1.0)
	await quiet()
	check(game.resident(id).life.food > eaten, "food")
	game.salon(id, "play")
	for toy: String in game.s.toys:
		var it: Dictionary = game.Life.Data.TOYS[toy]
		if it.who != "any" and it.who != ("cat" if game.feline(id) else "dog"):
			continue
		game.care_room.begin("romp:" + toy, game.care_room.list)
		await shot("romp", 1.4)
		break
	await quiet()
	game.salon(id, "clothes")
	var worn := 0
	for k: String in game.s.closet:
		if worn == 3:
			break
		worn += 1
		game.care_room.begin("wear:%s:%s" % [game.Life.Data.WEAR[k].slot, k], game.care_room.list)
		await quiet()
		check(game.resident(id).life.wear.values().has(k), "wear")
	await shot("dressed", 1.0)
	await game.act("close")
	check(!game.care_room.visible and game.village.visible, "back on the island")
	await shot("home", 1.2)
	print("PASS care • food, bath, coat, nails, play and clothes by hand")
	quit()


# Every window that sells, asks or tells, with a shelter that has reached the middle of the game.
func windows() -> void:
	game.fx.bits.clear()
	for t in ["build", "work", "crew", "food", "toys", "wear", "dog", "people", "rare", "island", "style"]:
		game.windows.tab = t
		await game.act("shop")
		check(game.windows.visible, "shop " + t)
		await shot("s-" + t, .45)
	await game.act("close")
	for m in ["open_house:h0", "open_house:7", "event", "families", "gems", "crowd", "tasks", "badges", "orders", "barn", "ferry", "friends", "settings"]:
		await game.act(m)
		await shot("m-" + m.replace(":", ""), .45)
		await game.act("close")
	await shot("m-map", .5)
	print("PASS care • windows")
	quit()
