extends SceneTree
# The four finger games, played the way a player does it: with movements on the screen, three rounds each.
var game: Node
var only := -1


func _initialize() -> void:
	start.call_deferred()


func mouse(at: Vector2, pressed := true, move := true) -> void:
	var e: InputEventMouse = InputEventMouseMotion.new() if move else InputEventMouseButton.new()
	e.position = at
	if !move:
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
	game.play_overlay._input(e)


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/games/" + name + ".png"))


func start() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../.local/games"))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("profile="):
			var ok := ConfigFile.new()
			for k in ["terms", "privacy"]:
				ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
			ok.save("user://" + a.get_slice("=", 1) + ".legal")
		if a.begins_with("only="):
			only = int(a.get_slice("=", 1))
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.hush = true
	game.reduced = false
	var o: Control = game.play_overlay
	o.by_hand = true
	await game.act("skip")
	var failed := 0
	for n in 4:
		if only >= 0 and n != only:
			continue
		await game.act("game%d" % n)
		for i in 40:
			await process_frame
		var until := Time.get_ticks_msec() + 24000
		var t := 0
		var miss := 0
		mouse(o.screen(game.actor.position), true, false)
		while !game.activity.done and Time.get_ticks_msec() < until:
			await process_frame
			t += 1
			if o.mode in ["won", "wait", "", "leap"]:
				continue
			if !o.down:
				mouse(o.screen(game.actor.position), true, false)
			var at := Vector2.ZERO
			match n:
				0:
					if o.mode == "dig" and miss < 8:
						mouse(o.screen(o.goal) + Vector2(150 + (miss % 2) * 46, 0))
						miss += 1
						if o.fill > 0:
							push_error("digging away from the cushion counted")
						continue
					at = o.screen(o.road[o.step_no]) if o.mode == "go" else o.screen(o.goal) + (Vector2(sin(t * .8) * 40, 0) if o.mode == "dig" else Vector2.ZERO)
				1:
					at = o.finger if o.mode == "still" else o.screen(game.actor.position + Vector3(sin(t * .05) * .5, .3, .5))
				2:
					at = o.screen(game.actor.head_at())
				3:
					at = o.screen(o.road[mini(o.step_no + 1, o.road.size() - 1)])
			mouse(at)
			if t in [70, 240]:
				shot("%d-%d" % [n, t])
		shot("%d-end" % n)
		if !game.activity.done:
			failed += 1
			printerr("ERROR: games • game %d stopped at %d, %s" % [n, game.activity.score, o.mode])
		await game.act("games")
	if !failed:
		print("PASS games • scent, feather, photo and trail with a finger")
	quit(failed)
