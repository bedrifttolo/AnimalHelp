extends SceneTree
# The other ending to Tilly's first visit. Play, reload and meet the next rescue.
var game: Node
var failed := false


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, why: String) -> void:
	if !ok:
		failed = true
		push_error("companions " + why + " " + game.error_text)


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await create_timer(.95).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/" + name + ".png"))


func start() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("profile=companions-"):
			var ok := ConfigFile.new()
			for k in ["terms", "privacy"]:
				ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
			ok.save("user://" + a.get_slice("=", 1) + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	if game.s.is_empty():
		return quit(1)
	game.en = true
	game.hush = true
	await shot("title10")
	for action in ["sit", "blanket", "id", "exam", "vet", "dry", "meal", "nest", "corner", "ready", "play"]:
		await game.act(action)
		check(game.error_text == "", action)
	var family: Array = game.s.get("suitors", []).duplicate(true)
	await game.act("ask")
	check(family.size() == 2 and family == game.s.get("suitors", []), "visitors changed")
	await shot("choose10")
	await game.act("suitors")
	await shot("families10")
	await game.act("close")
	await game.act("adopthere:0")
	await shot("adopt10")
	await game.act("mine:0")
	check(int(game.s.step) == 14 and game.room.own_home, "welcome")
	await shot("welcome10")
	await game.act("post")
	await game.act("load")
	check(game.resident(0).has("mine") and int(game.s.places.used) == 0, "missing after reload")
	var pier: Vector2 = game.camera.unproject_position(game.actor.position + Vector3.UP * .42)
	game.touch_world(pier)
	await process_frame
	check(game.menu == "arrivals", "tap newcomer")
	await game.act("close")
	var center: Vector2 = game.camera.unproject_position(game.residents.find(0) + Vector3.UP * .4)
	game.touch_world(center)
	await process_frame
	check(game.trays.kind == "pet", "tap resident")
	await shot("resident11")
	game.trays.tapped("den")
	check(game.picking_den == 0 and !game.marks.list.is_empty(), "home markers")
	if game.picking_den == 0 and !game.marks.list.is_empty():
		await shot("house11")
		var pin: Vector2 = game.marks.where(game.marks.list[0]) - Vector2(0, 26)
		game.touch_world(pin)
		while game.sending:
			await process_frame
		await game.act("load")
		check(game.resident(0).has("den"), "saved home")
		var pack: Node = game.residents
		var pet: Dictionary = pack.pets[0]
		await game.work_on("wake:0", Vector2.ZERO)
		check(!pack.asleep(pet), "wake from card")
		# It gets up from its own bed first.
		var up := 0.0
		while !pet.visit.is_empty() and up < 30:
			pack.outing.leave(pet)
			pack._process(.04)
			up += .04
		check(up < 30, "out of the kennel")
		var toy: Vector2 = game.camera.unproject_position(pack.equipment[0].position)
		check(pack.play_at(game.camera, toy) and !pet.toy.is_empty(), "loose toy")
		pack.run_course(0)
		check(pet.toy.is_empty() and pack.equipment[0].visible, "toy returned")
		check((pet.course or pet.laps > 0) and pack.circuit.size() >= 3, "course")
		# All the way round: past every cone, over the bar and a bow at the end.
		check(!pack.course.is_empty() and pack.gear.size() == 5 and pack.grid.is_point_solid(pack.circuit[6]), "course on the map")
		var top := 0.0
		var close := INF
		var spent := 0.0
		while pet.course and spent < 60:
			pack._process(.04)
			spent += .04
			top = maxf(top, pet.node.position.y)
			for item in pack.gear.slice(0, 4):
				close = minf(close, Vector2(pet.node.position.x - item.position.x, pet.node.position.z - item.position.z).length())
		print("course: %.0f s, %.2f m over the bar, %.2f m from the nearest cone" % [spent, top, close])
		check(!pet.course and spent < 60, "course finished")
		check(top > .4, "jump")
		check(close > .25, "round the cones")
		for i in 80:
			pack._process(.04)
		while !pet.visit.is_empty():
			pack.outing.leave(pet)
			pack._process(.04)
		pack.call_home()
		var home: Dictionary = pack.den(pet)
		check(!home.is_empty() and pet.cell in home.spot.doors, "recall to house")
		for i in 1000:
			if pet.path.is_empty():
				break
			pack._process(.04)
		check(!home.is_empty() and pet.node.position.distance_to(home.spot.at) < 2.6, "reaches door")
	await game.act("settings")
	await process_frame
	check(game.windows.frame.size.y <= root.get_visible_rect().size.y - 40, "settings fit")
	await game.act("drag_hints")
	check(!game.drag_hints, "disable hints")
	await game.act("drag_hints")
	await game.act("close")
	await game.act("next")
	check(int(game.s.caseNo) == 1, "wrong newcomer")
	await game.act("harbor")
	check(float(game.resident(1).life.coat) < 40, "mud vanished")
	await game.act("salon:0:play")
	check(game.room.sets.room_play.visible and !game.room.sets.room_salon.visible, "separate playroom")
	check(game.room.stage == "play" and game.actor.breed.id == "mixed" and game.care_room.visible, "wrong companion in care")
	await shot("together10")
	await game.act("together:0")
	await game.act("game0")
	check(game.actor.breed.id == "mixed" and game.playmate == 0 and !game.care_room.visible, "wrong playmate")
	await shot("scent10")
	await game.act("close")
	await game.act("album")
	check(game.room.own_home and game.actor.breed.id == "mixed", "wrong album")
	await shot("album10")
	if !failed:
		print("PASS companions • adoption, pier, home choice, wake, toy, course, recall, hints, playroom and album")
	quit(1 if failed else 0)
