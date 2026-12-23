extends RefCounted
# A soft footprint stays under paws and shoes even beyond the dynamic shadow cascades.
static var texture: GradientTexture2D


static func attach(body: Node3D, width: float, length: float, layer := 1) -> void:
	if body.has_node("ContactShadow"):
		return
	if !texture:
		texture = GradientTexture2D.new()
		texture.width = 64
		texture.height = 64
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(.5, .5)
		texture.fill_to = Vector2(1, .5)
		texture.gradient = Gradient.new()
		texture.gradient.colors = PackedColorArray([Color(.07, .09, .12, .46), Color(.07, .09, .12, 0)])
	var spot := Sprite3D.new()
	spot.name = "ContactShadow"
	spot.texture = texture
	spot.layers = layer
	spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spot.pixel_size = 1.0 / texture.width
	spot.scale = Vector3(width, length, 1)
	spot.rotation.x = -PI / 2
	spot.position = Vector3(.025, .012, -.015)
	body.add_child(spot)
