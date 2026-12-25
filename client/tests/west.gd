extends SceneTree
# Every expansion must accept its own collection and have a route from the quay.
const Village = preload("res://views/village.gd")
const Ground = Village.Ground
const Residents = preload("res://views/residents.gd")
const ITEMS = ["cloverden", "honeyhaven", "catloft", "sunseat", "westlight"]


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var village := Village.new()
	var residents := Residents.new()
	var camera := Camera3D.new()
	root.add_child(village)
	root.add_child(residents)
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	Village.Kit.light(root, camera)
	var plan := Ground.start(50)
	var cases := [{"caseNo": 40}, {"caseNo": 41}]
	residents.sync(cases, plan, 50, false, -1, null, {"breedFrom": 42, "wideFrom": 42})
	assert(residents.pets[0].node.breed.id == "poodle")
	assert(residents.pets[1].node.breed.id == "sphynx")
	residents.sync(cases, plan, 50, false, -1, null, {"classicPets": [41], "wideFrom": 42})
	assert(residents.pets[0].node.breed.id == "papillon")
	assert(residents.pets[1].node.breed.id == "sphynx")
	residents.sync(cases, plan, 50, false, -1, null, {"wideFrom": 42})
	assert(residents.pets[1].node.breed.id == "snowshoe")
	# Whoever comes now may be any of them, and an animal keeps its breed and colour for good.
	residents.sync(cases, plan, 50, false)
	assert(residents.pets[0].node.breed.id == Residents.Appearance.MORE_DOGS[0] and residents.pets[1].node.breed.id == Residents.Appearance.MORE_CATS[0])
	residents.sync([], plan, 50, false)
	for i in ITEMS.size():
		var level := int(Ground.Data.ZONES[i + 5][0])
		var z := -8 - i * 10
		plan.decor.append([ITEMS[i], -44, z, 0])
		assert(Ground.survey(plan, level - 1).code == "LAND")
		assert(Ground.survey(plan, level).code == "")
		residents.map(plan, level)
		assert(!residents.grid.get_id_path(Vector2i(0, 7), Vector2i(-44, z + 2)).is_empty())
	for it in [["cloverden",-43,-44,0],["catloft",-47,-43,0],["sunseat",-47,-47,0],["honeyhaven",-40,-45,0],["f_no",-46,-45,0]]:
		plan.decor.append(it)
	assert(Ground.survey(plan, 120).code == "")
	village.generate({"11": 1, "46": 1}, plan, "", [], 0, 120)
	village.still(true)
	for child in village.get_children():
		if child is GPUParticles3D:
			assert(!child.emitting)
	village.still(false)
	if DisplayServer.get_name() != "headless":
		for view in [["west",Vector3(-44.5, 0, -45.5),12],["coast",Vector3(-9, 0, -26),77]]:
			var focus: Vector3 = view[1]
			camera.position = focus + Vector3(11,14,18) * (view[2] / 12.0)
			camera.look_at(focus)
			camera.size = view[2]
			village.zoomed(view[2])
			await create_timer(.8).timeout
			RenderingServer.force_draw()
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../art/previews/%s.png" % view[0]))
	print("PASS west • five level gates, routes, decoration footprints and reduced motion")
	quit()
