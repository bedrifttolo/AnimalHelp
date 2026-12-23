extends SceneTree
# Lines up models beside each other: -- <file> <columns> <name[/wall/roof]> ...
const Kit = preload("res://views/village_kit.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var columns := int(args[1])
	var names := args.slice(2)
	var camera := Camera3D.new()
	root.add_child(camera)
	Kit.light(root, camera)
	var gap := 2.2 if names[0].begins_with("k") else 5.6
	var rows := ceili(names.size() / float(columns))
	for i in names.size():
		var part := names[i].split("/")
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.use_colors = true
		group.use_custom_data = true
		group.mesh = Kit.mesh(part[0])
		group.instance_count = 1
		group.set_instance_transform(0, Transform3D(Basis(), Vector3((i % columns - (columns - 1) / 2.0) * gap, 0, (floori(i / float(columns)) - (rows - 1) / 2.0) * gap * 1.35)))
		group.set_instance_color(0, Color.WHITE)
		group.set_instance_custom_data(0, Color(float(part[1]) if part.size() > 1 else 0.0, float(part[2]) if part.size() > 2 else 0.0, 0, 0))
		var obj := MultiMeshInstance3D.new()
		obj.multimesh = group
		obj.material_override = Kit.painted(false)
		root.add_child(obj)
	var floor_ := MeshInstance3D.new()
	floor_.mesh = PlaneMesh.new()
	floor_.mesh.size = Vector2(200, 200)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("8fb35c")
	floor_.material_override = mat
	floor_.position.y = -.02
	root.add_child(floor_)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(rows * gap * 1.25, columns * gap * .6)
	camera.position = Vector3(11, 14, 18) * 3 + Vector3(0, 1, 0)
	camera.look_at_from_position(camera.position, Vector3(0, 1, 0))
	camera.far = 300
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[0])
	quit()
