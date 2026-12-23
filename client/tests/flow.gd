extends SceneTree
var game: Node


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	if game.s.is_empty():
		quit(1)
		return
	game.hush = true
	var initial: String = game.s.animal
	game.en = false
	assert(game.title_for(0) == "Tiril")
	await game.act("lang")
	assert(game.title_for(0) == "Tosia" and game.title_for(1) == "Bazyl")
	await game.act("lang")
	assert(game.title_for(0) == "Tilly" and game.title_for(1) == "Basil")
	game.prefs.set_value(game.api.profile, "0", "Maple")
	await game.act("lang")
	assert(game.title_for(0) == "Maple")
	for a in ["sit", "blanket", "id", "exam", "vet", "dry", "meal", "nest", "corner", "skip"]:
		await game.act(a)
		assert(game.error_text == "")
	assert(game.s.xp == 100 and game.s.coins == 836 and game.s.album.size() == 1)
	assert(game.s.album[0].animal == initial)
	for a in [
		"album",
		"close",
		"edit",
		"move:h1",
		"rotate",
		"undo",
		"save",
		"build",
		"build:2",
		"finish:2",
		"shop",
		"buy:bow:3"
	]:
		await game.act(a)
		assert(game.error_text == "")
	assert(game.s.coins == 536 and game.s.gems == 10)
	for g in 4:
		await game.act("game" + str(g))
		for i in 3:
			await game.act("pick3")
		assert(game.activity.done)
		await game.act("close")
	await game.act("next")
	assert(game.s.caseNo == 1 and game.actor.feline)
	await game.act("book")
	await game.act("close")
	print(
		"PASS Godot UI • name localization, nickname, skip after partial, layout, speedup, bow, four assisted games, cat"
	)
	await process_frame
	quit(0)
