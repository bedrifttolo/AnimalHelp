extends SubViewport
# Round pictures of players: the face of a look is drawn once and remembered.
const Hero = preload("res://views/hero.gd")
const Kit = preload("res://views/village_kit.gd")
const Look = preload("res://views/theme.gd")
static var faces: Dictionary = {}
var hero := Hero.new()
var queue: Array = []
var busy := false


func _ready() -> void:
	size = Vector2i(192, 192)
	own_world_3d = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	var camera := Camera3D.new()
	add_child(camera)
	var sun: DirectionalLight3D = Kit.light(self, camera)
	sun.rotation_degrees = Vector3(-34, -28, 0)
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("a8dbe2")
	camera.fov = 14.6
	camera.position = Vector3(.10, 1.445, 2.85)
	camera.look_at(Vector3(0, 1.40, 0))
	add_child(hero)
	hero.reduced = true
	hero.lively = false
	hero.rotation.y = .16


# A round frame with the face in it. The face appears as soon as it is drawn.
func frame(parent: Node, look: Dictionary, wide: float) -> Control:
	var hold := Control.new()
	hold.custom_minimum_size = Vector2(wide, wide)
	hold.size = hold.custom_minimum_size
	hold.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(hold)
	var face := TextureRect.new()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.material = ShaderMaterial.new()
	face.material.shader = preload("res://shaders/round.gdshader")
	hold.add_child(face)
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	show_in(face, look)
	return hold


func show_in(face: TextureRect, look: Dictionary) -> void:
	var full := Hero.whole(look)
	var key := str(full.values())
	if faces.has(key):
		face.texture = faces[key]
		return
	queue.append([face, full, key])
	work()


func work() -> void:
	if busy:
		return
	busy = true
	while !queue.is_empty():
		var job: Array = queue.pop_front()
		if !faces.has(job[2]):
			hero.dress(job[1])
			# A friendly face, there at once and not on its way.
			hero.smile += .36
			# Awake while the picture is taken.
			hero.blink = 3
			render_target_update_mode = SubViewport.UPDATE_ONCE
			await get_tree().process_frame
			await get_tree().process_frame
			var picture: Image = null if DisplayServer.get_name() == "headless" else get_texture().get_image()
			if picture == null:
				# Nothing is drawn without a screen.
				picture = Image.create(8, 8, false, Image.FORMAT_RGBA8)
			picture.generate_mipmaps()
			faces[job[2]] = ImageTexture.create_from_image(picture)
		if is_instance_valid(job[0]):
			job[0].texture = faces[job[2]]
	busy = false
