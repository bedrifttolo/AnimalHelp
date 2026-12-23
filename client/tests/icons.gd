extends SceneTree
# Draws one small picture per catalog item for the decorating menu: client/art/icons.
const Kit = preload("res://views/village_kit.gd")
const Village = preload("res://views/village.gd")


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	# part=0/3 shares the work between programs. Names as arguments draw only those, "new" only what is missing.
	var part := 0
	var parts := 1
	var only: Array = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("part="):
			part = int(arg.get_slice("=", 1).get_slice("/", 0))
			parts = int(arg.get_slice("/", 1))
		else:
			only.append(arg)
	var raw := ProjectSettings.globalize_path("res://../.local/icons/")
	DirAccess.make_dir_recursive_absolute(raw)
	var view := SubViewport.new()
	view.size = Vector2i(160, 160)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	Kit.light(view, camera)
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	var node := MeshInstance3D.new()
	view.add_child(node)
	node.material_override = Kit.painted(false)
	var jobs: Array = []
	for kind: String in Village.Ground.Data.CATALOG.keys().filter(func(k): return !k.begins_with("f_")) + ["flagpole"]:
		var name: String = Village.model_of({"decor": [[kind, 0, 0, 0]]}, "d0", {})
		jobs.append(["d_slabs" if name == "gravel" else name, kind, Vector3(11, 14, 18), .93])
	for file in DirAccess.get_files_at("res://art/village"):
		if file.ends_with(".glb"):
			var name := file.get_basename()
			if name.substr(0, 2) in ["g_", "u_", "y_"] or name.begins_with("ev_"):
				jobs.append([name, name, Vector3(3.2, 4.2, 14), .86])
			elif name.begins_with("e_"):
				jobs.append([name, name, Vector3(4.2, 5.0, 14), .86])
			elif name.begins_with("hq"):
				jobs.append([name, name, Vector3(11, 14, 18), .84])
			elif name.begins_with("t_"):
				jobs.append([name, name, Vector3(12, 9, 7), .84])
			elif name.begins_with("w_") or name.begins_with("b") and name.substr(1).is_valid_int() or name in ["soil", "van"]:
				jobs.append([name, name, Vector3(11, 14, 18), .84])
	if !only.is_empty():
		jobs = jobs.filter(func(j): return j[1] in only or "new" in only and !FileAccess.file_exists("res://art/icons/%s.png" % j[1]))
	for i_ in jobs.size():
		if i_ % parts != part:
			continue
		var job: Array = jobs[i_]
		node.mesh = Kit.mesh(job[0])
		var bounds := node.mesh.get_aabb()
		var middle := bounds.get_center()
		camera.position = middle + job[2]
		camera.look_at(middle)
		# Fit the drawn outline, not the box around it.
		var side := Vector2.ZERO
		for i in 8:
			var p := camera.global_transform.affine_inverse() * bounds.get_endpoint(i)
			side = side.max(Vector2(absf(p.x), absf(p.y)))
		camera.size = maxf(side.x, side.y) * 2 * (1.06 if job[3] < .9 else 1.12)
		# A covered window is not drawn by macOS, so ask for the picture directly.
		await process_frame
		for i in 2:
			RenderingServer.force_draw(false)
		view.get_texture().get_image().save_png(raw + "%s.png" % job[1])
	print("PASS icons • ", jobs.size())
	quit()
