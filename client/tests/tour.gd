extends SceneTree
# A brand new player follows Daria from the first word to the last, against the real server.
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


# The number of a stop by its name.
func nr(id: String) -> int:
	return game.guide.STOPS.map(func(x): return x[0]).find(id)


func care(what: String) -> void:
	game.care_room.begin(what, game.care_room.list)
	if seen:
		game.care_room.job.auto = true
	for i in 2400:
		await process_frame
		if game.care_room.job.is_empty() and game.care_room.showing <= 0 and !game.sending:
			break
	await game.act("close")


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
	var g: Control = game.guide
	await reach(0)
	check(g.visible, "Daria is here")
	await shot("hello", 2.0)
	listen()
	await reach(1)
	await shot("home", 1.6)
	game.act("gift:home:cathouse")
	await shot("place", .8)
	check(game.menu == "edit" and game.planner.state.code == "", "a free place")
	await game.act("confirm")
	# What was a present is put up like everything else, and can be finished at once for nothing.
	await reach(nr("raise"))
	check(game.s.get("sites", []).size() == 1, "under construction")
	await shot("site", 1.6)
	listen()
	await shot("site-tray", .6)
	check(game.trays.kind == "info" and game.trays.cost_of(999, "site") == 0, "free to finish")
	game.trays.tapped("free|site")
	await quiet()
	check(game.s.get("sites", []).is_empty(), "finished for free")
	game.trays.close()
	await reach(nr("intake"))
	await shot("pier", 1.4)
	listen()
	await game.act("next")
	var story := ["sit", "blanket", "id", "exam", "vet", "dry", "bowl", "bed", "corner"]
	while int(game.s.step) < 9:
		await game.act(story[int(game.s.step)])
		check(game.error_text == "", "welcome")
	await game.act("harbor")
	await reach(nr("fill"))
	await shot("bowl", 1.2)
	listen()
	await quiet()
	var k: String = game.Life.at_hand(game.s, ["food"], false)
	check(k != "", "food in store")
	await game.work_on("fill:w_dish0:" + k, Vector2(500, 300))
	await quiet()
	check(g.stat("fill") > 0, "bowl filled with " + k + str(game.s.farm.stats))
	await reach(nr("wash"))
	await shot("mud", 1.2)
	listen()
	await shot("bath", .8)
	check(game.menu == "salon", "care room")
	check(!g.needs_bath() and g.guide_pet().life.coat > 80, "the bath in the story counts")
	await care("comb")
	check(g.stat("groom:comb") > 0, "the comb works without washing twice")
	await reach(nr("cuddle"))
	await shot("cuddle", 1.2)
	listen()
	check(game.menu == "salon", "cuddles in the care room")
	await care("cuddle")
	await reach(nr("kit:play"))
	await shot("play", 1.4)
	await game.act("gift:play:seesaw")
	await game.act("confirm")
	await reach(nr("romp"))
	listen()
	check(game.menu == "salon" and game.care_room.tab == "play", "toys")
	var toy := ""
	for t: String in game.s.toys:
		if game.Life.Data.TOYS[t].who in ["any", "cat" if game.feline(int(game.s.residents[0].caseNo)) else "dog"]:
			toy = t
	check(toy != "", "a toy to begin with")
	if seen:
		await game.work_on("romp:%d:%s" % [int(game.s.residents[0].caseNo), toy], Vector2(500, 300))
		await game.act("close")
	else:
		await care("romp:" + toy)
	await reach(nr("reap"))
	await shot("garden", 1.2)
	listen()
	await game.work_on("reap:x:0,1,2,3", Vector2(500, 300))
	await quiet()
	check(g.stat("reap") > 0, "carrots picked")
	await reach(nr("sow"))
	listen()
	await game.work_on("sow:carrot:0,1", Vector2(500, 300))
	await reach(nr("make"))
	listen()
	await game.work_on("make:mash", Vector2(500, 300))
	await reach(nr("take"))
	await shot("pot", 1.2)
	listen()
	check(game.trays.cost_of(999, "work:pot") == 0, "the first wait is free")
	await game.work_on("rush:work:pot:0", Vector2(500, 300))
	await quiet()
	check(game.error_text == "", "free rush")
	await game.work_on("take:pot", Vector2(500, 300))
	await reach(nr("parcel"))
	await shot("board", 1.2)
	listen()
	await shot("orders", .8)
	check(game.menu == "orders", "the board is open")
	await game.work_on("parcel:0", Vector2(500, 300))
	await quiet()
	check(g.stat("ticket") > 0, "parcel sent " + game.error_text)
	await game.act("close")
	await reach(nr("house"))
	listen()
	await reach(nr("family"))
	await shot("family", 1.2)
	listen()
	await reach(nr("kit:green"))
	await shot("tree", 1.4)
	await game.act("gift:green:bubblegum")
	await game.act("confirm")
	await reach(nr("goals"))
	listen()
	await reach(nr("me"))
	await shot("me", 1.6)
	listen()
	await quiet()
	check(game.menu == "me", "character window")
	await shot("me-window", .8)
	game.windows.mirror.choose("hair", "r_braids")
	await game.work_on(game.windows.mirror.text(), Vector2(500, 300))
	check(game.s.me.hair == "r_braids", "character kept")
	await reach(nr("name"))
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
	check(!g.visible, "Daria waves goodbye")
	print("PASS tour • ", n, " pictures, three free things, name ", mine.length(), " letters")
	quit()
