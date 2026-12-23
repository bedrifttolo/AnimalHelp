extends SceneTree


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	game.api.url = "http://127.0.0.1:1/"
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	assert(game.offline and game.s.is_empty())
	for a in [
		"practice",
		"rug",
		"blanket",
		"id",
		"exam",
		"vet",
		"dry",
		"meal",
		"nest",
		"corner",
		"ready",
		"play",
		"ask",
		"right"
	]:
		await game.act(a)
	assert(game.s.step == 13 and game.s.home == 1 and game.s.care == "nest")
	assert(game.s.coins == 0 and game.s.xp == 0 and game.s.album.is_empty())
	await game.act("confirm")
	assert(game.offline and game.s.is_empty() and game.api.cached().is_empty())
	print("PASS offline rehearsal without rewards")
	quit()
