extends SceneTree
# The whole first story with the buttons a player sees, all the way home. Nothing is skipped.
const WAY = ["sit", "blanket", "id", "exam", "vet", "dry", "meal", "nest", "corner", "ready", "play", "ask", "left", "back", "right", "confirm", "post"]
var game: Node


func _initialize() -> void:
	start.call_deferred()


func fail(why: String) -> void:
	push_error("story " + why)
	quit(1)


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	if game.s.is_empty():
		return fail("no server")
	game.hush = true
	for action: String in WAY:
		var before := int(game.s.step)
		var until := Time.get_ticks_msec() + 40000
		# The nap takes some seconds, so "ready" is tried until the animal is awake.
		while int(game.s.step) == before:
			await game.act(action)
			if int(game.s.step) != before:
				break
			if action != "ready" or Time.get_ticks_msec() > until:
				return fail("stuck at step %d on '%s' %s" % [before, action, game.error_text])
			await create_timer(1.0).timeout
	if int(game.s.step) != 15 or game.s.album.size() != 1 or int(game.s.xp) != 100:
		return fail("did not end at home")
	# The same word still puts furniture down while decorating, and only then.
	await game.act("edit")
	if !game.planner.active:
		return fail("decorating did not open")
	var rev := int(game.s.revision)
	await game.act("confirm")
	if int(game.s.revision) != rev or game.error_text != "":
		return fail("the check in decorating was sent as a goodbye")
	await game.act("close")
	print("PASS story • every step by hand, second thoughts, goodbye, postcard")
	quit()
