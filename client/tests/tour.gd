extends SceneTree
# A brand new player follows Ada from the first word to the last, against the real server.
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/tour/")
var seen := DisplayServer.get_name() != "headless"
var n := 0


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .6) -> void:
	if !seen:
		await process_frame
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + "%02d-%s.png" % [n, name])
	n += 1


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: tour ", what, " • stop ", game.guide.at_stop(), " menu ", game.menu, " ", game.error_text)
		quit(1)


func quiet() -> void:
	for i in 600:
		await process_frame
		if !game.sending and !game.busy:
			return
	check(false, "never quiet")


# Waits until the tour has moved on to this stop.
func reach(stop: int) -> void:
	for i in 900:
		await process_frame
		if game.guide.at_stop() == stop and !game.sending:
			await process_frame
			return
	check(false, "stop %d" % stop)


func listen() -> void:
	game.guide.typed = 9999.0
	game.guide.onward()


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = !OS.get_cmdline_user_args().has("norsk")
	await game.act("skip")
	var g: Control = game.guide
	await reach(0)
	check(g.visible, "Ada is here")
	await shot("hello", 2.4)
	listen()
	await reach(1)
	await shot("home", 2.0)
	for kit: Array in [["home", "cathouse", 1]]:
		game.act("gift:%s:%s" % [kit[0], kit[1]])
	await shot("place", 1.0)
	check(game.menu == "edit" and game.planner.state.code == "", "a free place")
	await game.act("confirm")
	await reach(2)
	await shot("pier", 1.8)
	listen()
	await shot("pier-hand", .8)
	await game.act("next")
	var story := ["sit", "blanket", "id", "exam", "vet", "dry", "bowl", "bed", "corner"]
	while int(game.s.step) < 9:
		await game.act(story[int(game.s.step)])
		check(game.error_text == "", "welcome")
	await shot("clinic", .8)
	await game.act("harbor")
	await reach(3)
	await shot("bowl", 1.6)
	listen()
	await quiet()
	var k: String = game.Life.at_hand(game.s, ["food"], false)
	check(k != "", "food in store")
	await game.work_on("fill:w_dish0:" + k, Vector2(500, 300))
	await quiet()
	check(g.stat("fill") > 0, "bowl filled with " + k + str(game.s.farm.stats))
	await reach(4)
	await shot("mud", 1.6)
	listen()
	await shot("bath", 1.0)
	check(game.menu == "salon", "care room")
	game.care_room.begin("wash:", game.care_room.list)
	if seen:
		game.care_room.job.auto = true
	for i in 1500:
		await process_frame
		if g.stat("groom:bath") > 0 and game.care_room.showing <= 0:
			break
	await game.act("close")
	await reach(5)
	await shot("play", 1.8)
	await game.act("gift:play:seesaw")
	await game.act("confirm")
	await reach(6)
	await shot("garden", 1.6)
	listen()
	await game.work_on("reap:x:0,1,2,3", Vector2(500, 300))
	await quiet()
	check(g.stat("reap") > 0, "carrots picked")
	await reach(7)
	listen()
	await game.work_on("make:mash", Vector2(500, 300))
	await reach(8)
	await shot("board", 1.6)
	listen()
	await shot("orders", .8)
	await game.act("close")
	await reach(9)
	await shot("house", 1.6)
	listen()
	await reach(10)
	await shot("tree", 1.8)
	await game.act("gift:green:bubblegum")
	await game.act("confirm")
	await reach(11)
	await shot("me", 1.6)
	listen()
	await quiet()
	check(game.menu == "me", "character window")
	await shot("me-window", .8)
	game.windows.mirror.choose("hair", "r_braids")
	await game.work_on(game.windows.mirror.text(), Vector2(500, 300))
	check(game.s.me.hair == "r_braids", "character kept")
	await reach(12)
	await shot("name", 1.6)
	listen()
	await quiet()
	check(game.menu == "name", "name window")
	var mine := "Tour%d" % (randi() % 99999999)
	game.windows.social.typed_name = "1x"
	await game.act("savename")
	check(game.windows.social.note != "", "short names are refused")
	await shot("name-window", .5)
	game.windows.social.typed_name = mine
	await game.act("savename")
	check(game.s.get("user", "") == mine, "name stored")
	var gems := int(game.s.gems)
	for i in 900:
		await process_frame
		if game.guide.at_stop() == 99:
			break
	check(game.guide.at_stop() == 99 and int(game.s.gems) == gems + 3, "finished with a present")
	await shot("done", .5)
	check(!g.visible, "Ada waves goodbye")
	print("PASS tour • ", n, " pictures, three free things, name ", mine.length(), " letters")
	quit()
