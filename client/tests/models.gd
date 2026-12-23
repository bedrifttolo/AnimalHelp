extends SceneTree
# Contact sheets of the village kit in the real renderer. Written to .local.


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var village := preload("res://views/village_kit.gd")
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 17
	camera.position = Vector3(11, 14, 18)
	camera.look_at(Vector3(0, .6, 0))
	village.light(root, camera)
	var names := Array(DirAccess.get_files_at("res://art/village")).filter(func(n): return n.ends_with(".glb"))
	for page in ceili(names.size() / 20.0):
		var stage := Node3D.new()
		root.add_child(stage)
		var floor_ := MeshInstance3D.new()
		floor_.mesh = PlaneMesh.new()
		floor_.mesh.size = Vector2(90, 90)
		floor_.position.y = -.03
		floor_.material_override = village.ground_material()
		stage.add_child(floor_)
		for i in 20:
			if page * 20 + i >= names.size():
				break
			var node := MeshInstance3D.new()
			node.mesh = village.mesh(names[page * 20 + i].get_basename())
			node.material_override = village.painted(false)
			stage.add_child(node)
			node.position = camera.basis.x * ((i % 5 - 2) * 5.6) + Vector3(-.52, 0, -.85) * (1.9 - int(i / 5.0)) * 5.6
		await create_timer(.9).timeout
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/kit%d.png" % page))
		stage.queue_free()
		print(page, names.slice(page * 20, page * 20 + 20))
	quit()
