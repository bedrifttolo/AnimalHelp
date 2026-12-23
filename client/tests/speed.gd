extends SceneTree
# Frame time with a full shelter and as many animals as the highest level holds. Vsync off, so the number is real work.


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var village := preload("res://views/village.gd").new()
	var residents := preload("res://views/residents.gd").new()
	root.add_child(village)
	root.add_child(residents)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var sun: DirectionalLight3D = village.Kit.light(root, camera)
	sun.shadow_enabled = true
	if "none" in OS.get_cmdline_user_args():
		sun.shadow_enabled = false
	var built := {}
	for id in range(1, 51):
		if id not in [4, 17]:
			# grand: everything at its finest, every station with five stars and all three of each.
			built[str(id)] = 6 if "grand" in OS.get_cmdline_user_args() else 3
	var level := 120 if "west" in OS.get_cmdline_user_args() else 50
	var plan: Dictionary = village.Ground.start(level)
	if "grand" in OS.get_cmdline_user_args():
		village.house = 12
		for k: String in village.Ground.Goods.POSTS:
			village.stars[k] = 5
			var i := village.stars.size()
			plan.spots["w_" + k] = [-30 + i % 12 * 4, -40 + int(i / 12.0) * 5, 0]
	village.generate(built, plan, "", [], 0, level)
	var pets: Array = []
	for i in 42:
		pets.append({"caseNo": i, "needs": [80, 80, 80, 88, 80, 80], "traits": [60, 70, 60, 60, 50]})
	if "empty" not in OS.get_cmdline_user_args():
		residents.sync(pets, plan, level, false, -1, null, {"built": built})
	for view: Array in [["yard", 14.0], ["wide", 26.0], ["island", 70.0]]:
		var focus := Vector3(0, 0, -4) if view[1] < 60 else Vector3(4, 0, -26)
		camera.position = focus + Vector3(11, 14, 18) * maxf(1, view[1] / 12)
		camera.look_at(focus)
		camera.size = view[1]
		village.zoomed(view[1])
		residents.zoomed(view[1])
		sun.directional_shadow_max_distance = 26 * maxf(1, view[1] / 12) + view[1]
		await create_timer(.4).timeout
		var times: Array[float] = []
		for i in 120:
			var from := Time.get_ticks_usec()
			await process_frame
			times.append((Time.get_ticks_usec() - from) / 1000.0)
		times.sort()
		print("%s: median %.1f ms, p95 %.1f ms, %d animals, %d triangles, %d draw calls" % [
			view[0], times[60], times[114], residents.pets.size(),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		])
	quit()
