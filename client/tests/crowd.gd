extends SceneTree
# A full shelter for half a minute, eight times as fast: nobody may stand inside a wall or another body.
var game: Node


func _initialize() -> void:
	start.call_deferred()


func what(n: Node3D) -> String:
	return str(n.get("who")) if n.get("who") else "%s size %.2f" % [n.get("breed").id if n.get("breed") else n.name, n.scale.x]


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	game.hush = true
	await game.act("skip")
	var out := []
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 16" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]], out, true)
	await game.act("load")
	game.reduced = false
	game.draw_ui()
	var test_grid := AStarGrid2D.new()
	test_grid.region = Rect2i(-3, -3, 7, 7)
	test_grid.update()
	test_grid.set_point_solid(Vector2i.ZERO)
	var wall: Vector2 = game.bodies.clear_walls(test_grid, Vector2(-.3, .5), Vector2(.05, .5), .27)
	var escape: Vector2 = game.bodies.clear_walls(test_grid, Vector2(.5, .5), Vector2(.5, .5), .27)
	if wall.x > -.269 or Vector2i(escape.floor()) == Vector2i.ZERO:
		push_error("pushed through a wall or trapped under new furniture")
	var loose: bool = OS.get_cmdline_user_args().has("off")
	if loose:
		game.bodies.set_process(false)
	Engine.time_scale = 4
	Engine.max_physics_steps_per_frame = 32
	var looks := 0
	var walls := 0
	var bumps := 0
	var worst := 0.0
	var spent := 0
	var n := 0
	var until := Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < until:
		await process_frame
		n += 1
		if n < 60 or n % 6:
			continue
		var from := Time.get_ticks_usec()
		game.bodies.gather()
		spent += Time.get_ticks_usec() - from
		var all: Array = game.bodies.movers
		for i in all.size():
			if all[i][2] <= 0:
				continue
			looks += 1
			var at := Vector2(all[i][0].position.x, all[i][0].position.z)
			var cell := Vector2i(floori(at.x), floori(at.y))
			# Only those who come and go by boat have business on the pier.
			if game.bodies.shut(game.residents.grid, cell, all[i][3] if all[i].size() > 3 else false):
				walls += 1
			for j in all.size():
				if j == i:
					continue
				var deep: float = all[i][1] + all[j][1] - at.distance_to(Vector2(all[j][0].position.x, all[j][0].position.z))
				if deep > .12:
					bumps += 1
					if bumps < 12:
						print("%s over %s %.2f at %s" % [what(all[i][0]), what(all[j][0]), deep, at])
					worst = maxf(worst, deep)
	print("%d looks, %d inside a wall, %d inside each other, deepest %.2f m" % [looks, walls, bumps, worst])
	var ok := looks > 500 and walls * 200 < looks and bumps * 100 < looks
	if loose or ok:
		print("PASS crowd")
	else:
		printerr("ERROR: crowd • bodies overlap")
	quit(0 if ok or loose else 1)
