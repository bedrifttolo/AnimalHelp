extends SubViewportContainer
# A live picture of one house or station, with the paint and the surroundings it has or could have.
const Village = preload("res://views/village.gd")
const Kit = preload("res://views/village_kit.gd")
const Ground = preload("res://domain/ground.gd")
var stage := SubViewport.new()
var camera := Camera3D.new()
var things := Node3D.new()


func _init() -> void:
	stretch = true
	mouse_filter = MOUSE_FILTER_IGNORE
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.msaa_3d = Viewport.MSAA_4X
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(stage)
	stage.add_child(things)
	stage.add_child(camera)
	Kit.light(stage, camera)
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL


# step is the building's stage, the station's stars or the main house's level.
func display(key: String, step: int, paint: Array, house: int) -> void:
	for c in things.get_children():
		c.queue_free()
	var k := key.substr(2)
	var model := Village.model_of({}, key, {key: step}, step if key == "h0" else house, {k: step})
	piece(model, Vector3.ZERO, 1.0, Vector2(int(paint[0]), int(paint[1])))
	var wide := 5.0
	if key.begins_with("w_"):
		var size := Ground.size_of(key)
		wide = size.x + 1.2
		for it: Array in Village.around_station(int(paint[2]), size.x, size.y, step) if k not in ["orders", "barn"] else []:
			piece(it[0], it[1], it[2])
	elif !key.begins_with("h"):
		if int(key) in Ground.Data.WIDE:
			wide = 7.0
		for it: Array in Village.around_house(int(paint[2]), step):
			piece(it[0], it[1], it[2])
	var box := Kit.mesh(model).get_aabb()
	var high := box.end.y
	camera.size = maxf(wide * 1.08, high + wide * .45)
	camera.far = 80
	var mid := Vector3(0, high * .42, .2)
	camera.look_at_from_position(mid + Vector3(11, 14, 18), mid)
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE


func piece(model: String, at: Vector3, size: float, coat := Vector2.ZERO) -> void:
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.use_colors = true
	group.use_custom_data = true
	group.mesh = Kit.mesh(model)
	group.instance_count = 1
	group.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * size), at))
	group.set_instance_color(0, Color.WHITE)
	group.set_instance_custom_data(0, Color(coat.x, coat.y, 0, 0))
	var obj := MultiMeshInstance3D.new()
	obj.multimesh = group
	obj.material_override = Kit.plain()
	things.add_child(obj)
