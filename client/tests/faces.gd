extends SceneTree
# Draws the round pictures of the helpers for the shop: client/art/icons/h_0.png to h_6.png, and with the word signs the
# buttons with people on them (friends, family, helpers), which tools/icons.py then gives a rim. Needs a window.
const Person = preload("res://views/person.gd")
const Kit = preload("res://views/village_kit.gd")


func _initialize() -> void:
	draw.call_deferred()


func draw() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(224, 224)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera := Camera3D.new()
	view.add_child(camera)
	var sun: DirectionalLight3D = Kit.light(view, camera)
	sun.rotation_degrees = Vector3(-34, -28, 0)
	camera.environment.background_mode = Environment.BG_COLOR
	camera.fov = 17
	camera.position = Vector3(.10, 1.40, 2.75)
	camera.look_at(Vector3(0, 1.335, 0))
	var faces: Array = preload("res://views/work.gd").FACES
	if OS.get_cmdline_user_args().has("signs"):
		await signs(view, camera, faces)
		quit()
		return
	# The first picture needs the model to be ready.
	await create_timer(1.0).timeout
	for i in faces.size():
		camera.environment.background_color = [Color("a8dbe2"), Color("f6d9a8"), Color("cfe6b0"), Color("f3c4d0"), Color("d8cdef"), Color("f7e2a0"), Color("b9dcf2")][i]
		var body: Node3D = Person.new()
		view.add_child(body)
		body.setup(faces[i])
		body.reduced = true
		body.blink = 2.0
		body.rotation.y = .22
		for frame in 40:
			await process_frame
		RenderingServer.force_draw()
		var picture := view.get_texture().get_image()
		picture.convert(Image.FORMAT_RGBA8)
		for x in 224:
			for y in 224:
				var far := Vector2(x - 111.5, y - 111.5).length()
				var c := picture.get_pixel(x, y)
				if far > 102:
					c = Color("5b3a22")
				c.a = clampf(111 - far, 0, 1)
				picture.set_pixel(x, y, c)
		picture.resize(160, 160, Image.INTERPOLATE_LANCZOS)
		picture.save_png("res://art/icons/h_%d.png" % i)
		body.queue_free()
	print("PASS faces")
	quit()


# Heads and shoulders of the same people and animals as on the island, large enough to be read on a small button.
func signs(view: SubViewport, camera: Camera3D, faces: Array) -> void:
	view.size = Vector2i(512, 512)
	view.transparent_bg = true
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	var folder := ProjectSettings.globalize_path("res://../.local/icons/")
	DirAccess.make_dir_recursive_absolute(folder)
	# Name, camera height and distance, then who, where and which way.
	for sign: Array in [
		["u_friends", 1.27, 3.55, [["p13", -.20, 0, .16, 0.0], ["p12", .22, -.12, -.16, .02]]],
		["u_family", 1.19, 3.95, [["p03", -.31, -.10, .20, 0.0], ["p06", .31, -.16, -.20, .02], ["dog", .0, .36, .10, 0.0]]],
		["u_worker", 1.38, 2.75, [[faces[0], 0, 0, .24, 0.0]]]
	]:
		camera.position = Vector3(0, sign[1] + .06, sign[2])
		camera.look_at(Vector3(0, sign[1], 0))
		var all: Array = []
		for w: Array in sign[3]:
			var body: Node3D
			if w[0] == "dog":
				body = preload("res://views/animal.gd").new()
				view.add_child(body)
				preload("res://domain/appearance.gd").apply(body, 9, false)
				body.scale = Vector3.ONE * .92
				body.pose = "sit"
				body.position.y = .06
			else:
				body = Person.new()
				view.add_child(body)
				body.setup(w[0])
				body.blink = 9.0
				body.pose = "welcome"
				body.position.y = w[4]
			body.position.x = w[1]
			body.position.z = w[2]
			body.rotation.y = w[3]
			all.append(body)
		for frame in 60:
			await process_frame
		RenderingServer.force_draw()
		var picture := view.get_texture().get_image()
		picture.convert(Image.FORMAT_RGBA8)
		# Cut in a soft arch below, so nobody ends in a straight line.
		for x in 512:
			for y in range(300, 512):
				var edge := 470.0 - 70.0 * pow(absf(x - 256.0) / 256.0, 2.0)
				if y > edge:
					picture.set_pixel(x, y, Color(0, 0, 0, 0))
		picture.save_png(folder + sign[0] + ".png")
		for b: Node3D in all:
			b.queue_free()
	print("PASS signs")
