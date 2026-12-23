extends SceneTree
# Draws the round pictures of the helpers for the shop: client/art/icons/h_0.png to h_6.png. Needs a window.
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
