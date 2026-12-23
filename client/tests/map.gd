extends SceneTree
# The whole harbor at mixed tiers, with one job under construction.


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var village := preload("res://views/village.gd").new()
	root.add_child(village)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	preload("res://views/village_kit.gd").light(root, camera)
	# Level 2, 24 and 50, each as a whole island, then two closer looks at the finished one.
	for n in (range(7) if OS.get_cmdline_user_args().is_empty() else Array(OS.get_cmdline_user_args()).map(func(a): return int(a))):
		var level: int = [2, 24, 50, 50, 50, 24, 3][n]
		var built := {"1": 1}
		for id in range(2, level):
			if id not in [4, 17]:
				built[str(id)] = 1 + id % 3
		if level == 50:
			built["50"] = 3
			built.erase("44")
		var jobs := [{"id": 44 if level == 50 else level, "start": 0, "end": 10}]
		var began := Time.get_ticks_msec()
		village.Lang.use("en" if n % 2 == 1 else "nb")
		village.generate(built, village.Ground.start(level), "", jobs, 6, level)
		print("map%d built in %d ms" % [n, Time.get_ticks_msec() - began])
		var zoom: float = [70, 70, 70, 26, 26, 24, 14][n]
		var focus: Vector3 = [Vector3(4, 0, -26), Vector3(4, 0, -26), Vector3(4, 0, -26), Vector3(6, 0, -50), Vector3(-20, 0, 0), Vector3(22, 0, -4), Vector3(0, 0, 0)][n]
		camera.position = focus + Vector3(11, 14, 18) * maxf(1, zoom / 12)
		camera.look_at(focus)
		camera.size = zoom
		village.zoomed(zoom)
		await create_timer(.5).timeout
		print("  %d triangles, %d draw calls" % [
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		])
		root.get_texture().get_image().save_png(
			ProjectSettings.globalize_path("res://../art/previews/map%d.png" % n)
		)
	quit()
