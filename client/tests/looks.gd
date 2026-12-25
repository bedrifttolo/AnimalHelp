extends SceneTree
# A line-up of people close to the camera, with and without the feast hat: names=ada,p03 hat=christmas out=<file>.
func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.get_slice("=", 1)
	return d


func start() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-38, -30, 0)
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("9fc9c4")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("d2e1ee")
	sky.environment.ambient_light_energy = .66
	world.add_child(sky)
	var cam := Camera3D.new()
	world.add_child(cam)
	var names := arg("names", "ada").split(",")
	var wide := names.size()
	cam.fov = 30
	cam.position = Vector3(0, float(arg("high", "1.1")), float(arg("far", "3.4")))
	for i in wide:
		var p := preload("res://views/person.gd").new()
		world.add_child(p)
		p.position.x = (i - (wide - 1) / 2.0) * .72
		p.setup(names[i])
		p.reduced = true
		p.pose = arg("pose", "stand")
		p.celebrate(arg("hat", ""))
		p.rotation.y = .25
	for i in 12:
		await process_frame
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/" + arg("out", "looks") + ".png"))
	quit()
