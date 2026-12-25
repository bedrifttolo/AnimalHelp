extends SceneTree
# Real server, real scene. Several residents, taps, parking, partner place and captures.
var game: Node


func _initialize() -> void:
	start.call_deferred()


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await create_timer(.8).timeout
	var folder := ProjectSettings.globalize_path("res://../art/previews/")
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: yard ", what, " ", game.error_text)
		quit(1)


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
	for a in ["next", "rug", "blanket", "harbor", "next", "sit", "harbor", "next", "sit", "blanket"]:
		await game.act(a)
		check(game.error_text == "", a)
	check(game.s.caseNo == 3 and game.s.residents.size() == 2, "two parked, one in hand")
	await game.act("harbor")
	check(game.s.step == 15 and game.s.residents.size() == 3, "three residents")
	check(game.residents.pets.size() == 2, "partner guests stay off the yard")
	await shot("yard")
	# Tap the animal itself, not a button.
	var spot: Vector3 = game.residents.find(1)
	var at: Vector2 = game.camera.unproject_position(spot + Vector3(0, .4, 0))
	check(game.residents.pick(game.camera, at) == 1, "tap target")
	await game.act("pet:1")
	await process_frame
	check(game.trays.visible and game.trays.kind == "pet", "care tray")
	await shot("card")
	await game.act("journal:1")
	check(game.menu == "notes", "journal")
	await game.act("close")
	await game.act("next")
	check(game.error_text != "" and game.s.caseNo == 3, "full center")
	await game.act("load")
	await game.act("open:1")
	check(game.s.caseNo == 1 and game.s.step == 2 and game.s.choice == "rug", "same Birk")
	await shot("resume")
	await game.act("harbor")
	# Ten simulated minutes of behaviour. Nobody may enter a house, leave the yard or overlap.
	# The same individuals are first cautious, then trusting. The difference must be visible.
	var walked := {}
	var poses := {}
	var early := {}
	# Awake all the time here. Naps have their own test.
	game.residents.stamp = 0
	for pet in game.residents.pets:
		pet.abed = false
		game.residents.settle(pet)
	for tick in 12000:
		if tick == 6000:
			early = poses.duplicate()
			# On the way into a kennel everybody stands for a moment.
			early.erase("stand")
			for pet in game.residents.pets:
				pet.data.needs[3] = 88.0
		game.residents.stamp = 0
		game.residents._process(.05)
		for pet in game.residents.pets:
			var p: Vector3 = pet.node.position
			var cell := Vector2i(floori(p.x), floori(p.z))
			check(game.residents.grid.is_in_boundsv(cell), "inside yard")
			# Whoever uses a thing is on it or in it, and no further away than its own ground and one step.
			if pet.visit.is_empty():
				check(!game.residents.grid.is_point_solid(cell), "outside houses")
			else:
				check(p.distance_to(pet.visit.spot.at) < 4.6, "by the thing it uses")
			walked[str(pet.id) + str(cell)] = true
			poses[pet.node.pose] = true
	print("%d cells, %d cautious poses %s, %d in all" % [walked.size(), early.size(), early.keys(), poses.size()])
	check(walked.size() > 30 and early.size() <= 5 and poses.size() >= 9, "trust changes behaviour")
	print("PASS yard • residents, tap, resume, full center, ", walked.size(), " cells, ", early.size(), " cautious and ", poses.size(), " total poses")
	game.sound.hush()
	await create_timer(.3).timeout
	quit()
