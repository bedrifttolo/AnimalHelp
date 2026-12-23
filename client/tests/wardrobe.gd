extends SceneTree
# Pictures of coats and clothes up close: breeds against hair length, mud, water, foam, styles and garments.
const Animal = preload("res://views/animal.gd")
const Kit = preload("res://views/village_kit.gd")
const ROWS = [
	["labrador", {"hair": 5, "coat": 90}, {}, {}], ["labrador", {"hair": 95, "coat": 90}, {}, {}], ["golden", {"hair": 60, "coat": 12}, {}, {}],
	["golden", {"hair": 40, "coat": 90}, {}, {"wet": 1.0, "foam": .8}], ["samoyed", {"hair": 60, "coat": 90}, {"body": "tartan", "head": "beanie"}, {}],
	["persian", {"hair": 80, "coat": 90, "style": "lion"}, {"neck": "bowtie"}, {}], ["housecat", {"hair": 30, "coat": 90}, {"body": "knitgreen", "head": "santahat"}, {}],
	["poodle", {"hair": 70, "coat": 90, "style": "curls"}, {"head": "flowercrown"}, {}], ["husky", {"hair": 50, "coat": 90, "style": "mohawk"}, {"neck": "scarfred"}, {}],
	["dachshund", {"hair": 20, "coat": 90}, {"body": "rainyellow"}, {}], ["corgi", {"hair": 30, "coat": 90}, {"body": "batwings", "head": "witchhat"}, {}], ["maltese", {"hair": 95, "coat": 90}, {}, {"wet": 1.0}]
]


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	root.size = Vector2i(1600, 1000)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var sun: DirectionalLight3D = Kit.light(root, camera)
	sun.rotation_degrees = Vector3(-42, -36, 0)
	camera.environment.background_color = Color("b7d6e4")
	for i in ROWS.size():
		var it: Array = ROWS[i]
		for b: Dictionary in Animal.Breeds.DOGS + Animal.Breeds.CATS:
			if b.id != it[0]:
				continue
			var pet := Animal.new()
			root.add_child(pet)
			pet.reduced = true
			pet.setup(b, b in Animal.Breeds.CATS)
			pet.wear_collar(Color("d8483c"))
			pet.state.merge(it[3], true)
			pet.look_after(it[1], true)
			pet.dress(it[2])
			pet.scale = Vector3.ONE * 1.0
			pet.position = Vector3((i % 4 - 1.5) * 1.35, (1 - int(i / 4.0)) * 1.12, 0)
			pet.rotation.y = .75
	camera.position = Vector3(0, 1.5, 12)
	camera.look_at(Vector3(0, .42, 0))
	camera.size = 3.45
	for i in 8:
		await process_frame
		RenderingServer.force_draw()
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/wardrobe.png"))
	print("PASS wardrobe")
	quit()
