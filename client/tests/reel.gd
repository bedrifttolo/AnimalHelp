extends SceneTree
# Records the presentation film: the start, Ada's tour, then a grown shelter in its holiday dress.
var game: Node


func _initialize() -> void:
	record.call_deferred()


func wait(t: float) -> void:
	await create_timer(t).timeout


func stop(why: String) -> void:
	printerr("ERROR: reel ", why, " • ", game.error_text, " step ", game.s.get("step", -1), " menu ", game.menu)
	quit(1)


func quiet() -> void:
	for i in 1500:
		await process_frame
		if !game.sending and !game.busy and game.care_room.job.is_empty() and game.care_room.showing <= 0:
			return
	stop("never quiet")


func reach(n: int) -> void:
	for i in 900:
		await process_frame
		if game.guide.at_stop() == n and !game.sending:
			return
	stop("tour %d" % n)


# Ada finishes her line, then the player answers.
func listen(t := 2.6) -> void:
	await wait(t)
	game.guide.typed = 9999.0
	await wait(.7)
	game.guide.onward()


func job(what: String, t := 0.0) -> void:
	game.care_room.begin(what, game.care_room.list)
	if !game.care_room.job.is_empty():
		game.care_room.job.auto = true
	if t > 0:
		await wait(t)
	await quiet()


func record() -> void:
	game = preload("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	if game.s.is_empty() or game.s.step != 0:
		quit(1)
		return
	if !game.en:
		game.en = true
		game.cover.say()
		game.cover.offer()
	await wait(3.4)
	if game.cover:
		game.cover.leave()
	game.draw_ui()
	# The same tools a player drags, one after another.
	for id in ["rug", "blanket", "scanner", "lens", "stetho", "bandage"]:
		await wait(1.3)
		var step := int(game.s.step)
		for t: Dictionary in game.care.tools():
			if t.id == id:
				game.care.tapped(t)
		for i in 110 if id in ["stetho", "bandage"] else 1500:
			await process_frame
			if int(game.s.step) != step and !game.busy and !game.care.ending:
				break
		if game.error_text != "":
			stop("tool " + id)
			return
	await wait(1.4)
	await game.act("skip")
	# Ada shows the island.
	await reach(0)
	await listen(4.0)
	await reach(1)
	await wait(2.6)
	game.act("gift:home:cathouse")
	await wait(1.8)
	await game.act("confirm")
	await reach(2)
	await listen()
	await wait(1.2)
	await game.act("next")
	var story := ["sit", "blanket", "id", "exam", "vet", "dry", "bowl", "bed", "corner"]
	while int(game.s.step) < 9:
		await game.act(story[int(game.s.step)])
		await wait(.5)
	await game.act("harbor")
	await reach(3)
	await listen()
	await game.work_on("fill:w_dish0:" + game.Life.at_hand(game.s, ["food"], false), Vector2(500, 300))
	await reach(4)
	await listen(2.0)
	await wait(1.4)
	await job("wash:", .2)
	await game.act("close")
	await reach(5)
	await wait(2.4)
	await game.act("gift:play:seesaw")
	await wait(1.4)
	await game.act("confirm")
	await reach(6)
	await wait(1.6)
	await game.act("leave_tour")
	await wait(2.0)
	# Some weeks later: the same shelter at level 34.
	game.hush = true
	var out := []
	var home := ProjectSettings.globalize_path("res://..").simplify_path()
	if OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 34 7" % [home, game.s.friendCode]], out, true) != 0:
		stop("seed " + "\n".join(out))
		return
	await game.act("load")
	await wait(2.5)
	if game.menu != "":
		await game.act("close")
	game.glide_to(Vector3(2, .2, 2), 13)
	await wait(4.5)
	await game.act("whistle")
	await wait(3.5)
	var all: Array = game.s.residents.filter(func(c): return c.has("life") and !c.get("partner", false))
	var id := int(all[1].caseNo)
	game.salon(id, "bath")
	await wait(1.4)
	await job("wash:", .2)
	await wait(1.0)
	game.salon(id, "clip")
	await wait(1.4)
	await job("cut:lion", .2)
	await wait(1.6)
	game.salon(id, "clothes")
	await wait(1.0)
	for k: String in game.s.closet:
		if k in ["santasuit", "elfvest", "santahat", "knitgreen"]:
			await job("wear:%s:%s" % [game.Life.Data.WEAR[k].slot, k])
			break
	await wait(2.0)
	await game.act("close")
	for m in ["orders", "families"]:
		await game.act(m)
		await wait(2.2)
		await game.act("close")
	for t in ["feast", "work", "wear", "green", "flag"]:
		game.windows.tab = t
		await game.act("shop")
		await wait(1.9)
	await game.act("close")
	await game.act("open_house:h0")
	await wait(2.4)
	await game.act("close")
	await game.act("me")
	await wait(1.2)
	for piece: Array in [["hair", "r_braids"], ["tint", "c4512a"], ["hair", "r_curly"], ["hair", "r_afro"]]:
		if piece[0] == "hair":
			game.windows.mirror.choose(piece[0], piece[1])
		await wait(.9)
	await game.act("close")
	# Decorate: move a house and save it.
	game.focus = Vector3(-2, .2, 3)
	await game.act("edit")
	await wait(1.4)
	game.planner.take("h1")
	game.draw_ui()
	await wait(1.1)
	game.planner.remember()
	game.planner.move_to(game.planner.here() + Vector2i.LEFT)
	await wait(1.1)
	await game.act("done")
	await wait(1.0)
	await game.act("undo" if game.planner.state.code != "" else "save")
	if game.menu == "edit":
		await game.act("close")
	if game.error_text != "":
		stop("decorating")
		return
	# What the same shelter looks like on other islands. Shown only, nothing is bought.
	for id_ in ["cherry", "aurora", "palm", "fjord"]:
		game.s.map = id_
		game.focus = Vector3(-2, .2, 0)
		game.zoom = 21.0
		game.draw_ui()
		await wait(2.0)
	game.sound.hush()
	await wait(.25)
	var cut := FileAccess.open(ProjectSettings.globalize_path("res://../.local/cut.txt"), FileAccess.WRITE)
	cut.store_string("0 0")
	cut.close()
	print("REEL COMPLETE • ", game.s.caseNo)
	quit()
