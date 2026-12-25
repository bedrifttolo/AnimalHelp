extends RefCounted
# The look of every button, frame and sign: driftwood boards, a teal frame, cream paper and gold.
const TITLE = preload("res://art/fonts/PawTitle.ttf")
const RIM = Color("4a2d18")
const INK = Color("3b2a1e")
const CREAM = Color("fff4d8")
const PAPER = Color("f7e5bd")
const GOLD = Color("ffc53a")
const GREEN = Color("7cc242")
const TEAL = Color("2f98a3")
const RED = Color("ec5548")
const WOOD = Color("c98b4c")
const BLUE = Color("4fb0e8")
const PLUM = Color("a878d8")
const STONE = Color("cfc3a6")


# Several rounded shapes on top of each other. Insets are left, top, right, bottom; a bottom below
# zero is a share of the height.
class Sheet:
	extends StyleBox
	var layers: Array = []
	var grain := false

	func add(color: Color, radius: int, inset := Vector4.ZERO) -> Sheet:
		var flat := StyleBoxFlat.new()
		flat.bg_color = color
		flat.set_corner_radius_all(radius)
		flat.corner_detail = 10
		flat.anti_aliasing_size = .7
		layers.append([flat, inset])
		return self

	func pad(x: float, y: float, low := 0.0) -> Sheet:
		content_margin_left = x
		content_margin_right = x
		content_margin_top = y
		content_margin_bottom = y + low
		return self

	func _draw(to: RID, rect: Rect2) -> void:
		for layer: Array in layers:
			var i: Vector4 = layer[1]
			var low := -i.w * rect.size.y if i.w < 0 else i.w
			var r := Rect2(rect.position + Vector2(i.x, i.y), rect.size - Vector2(i.x + i.z, i.y + low))
			if r.size.x > 1 and r.size.y > 1:
				layer[0].draw(to, r)
		if grain:
			var rng := RandomNumberGenerator.new()
			rng.seed = int(rect.size.x)
			for i in int(rect.size.y / 6):
				var y := rect.position.y + 8 + i * 6.0
				if y > rect.end.y - 10:
					break
				var from := rect.position.x + rng.randf_range(12, rect.size.x * .5)
				var line := PackedVector2Array()
				for k in 7:
					line.append(Vector2(minf(from + k * rect.size.x * .07, rect.end.x - 12), y + sin(k * .9 + i) * 1.2))
				RenderingServer.canvas_item_add_polyline(to, line, PackedColorArray([Color(.35, .18, .06, .30)]), 1.4, true)


static func face(color: Color, radius := 18, x := 18.0, y := 6.0, down := false) -> Sheet:
	var skin := Sheet.new()
	skin.add(Color(.12, .07, .02, .26), radius, Vector4(0, 4, 0, 0))
	skin.add(RIM, radius)
	skin.add(color.darkened(.30), radius - 3, Vector4(3, 3, 3, 3))
	skin.add(color, radius - 3, Vector4(3, 5 if down else 3, 3, 4 if down else 8))
	skin.add(Color(1, 1, 1, .30), radius - 6, Vector4(7, 7 if down else 5, 7, -.56))
	return skin.pad(x, y + (2 if down else 0), 0 if down else 4)


static func plate(color: Color, radius := 16, x := 12.0, y := 8.0) -> Sheet:
	return Sheet.new().add(Color(RIM, .85), radius).add(color, radius - 2, Vector4(2, 2, 2, 2)).pad(x, y)


static func inset_(color := Color("e6cf9c"), radius := 14, x := 10.0, y := 6.0) -> Sheet:
	return Sheet.new().add(color.darkened(.26), radius).add(color, radius - 1, Vector4(1, 3, 1, 1)).pad(x, y)


static func window() -> Sheet:
	return (
		Sheet.new().add(Color(.06, .05, .05, .35), 34, Vector4(-2, 8, -2, 0)).add(RIM, 32)
		. add(Color("1f7480"), 29, Vector4(3, 3, 3, 3)).add(Color("56bcc0"), 28, Vector4(4, 4, 4, 9))
		. add(TEAL, 26, Vector4(7, 8, 7, 10)).add(RIM, 21, Vector4(13, 13, 13, 15))
		. add(Color("e9cf98"), 19, Vector4(15, 15, 15, 17)).add(CREAM, 18, Vector4(15, 19, 15, 17)).pad(28, 34, 0)
	)


static func board() -> Sheet:
	var skin := (
		Sheet.new().add(Color(.06, .05, .05, .3), 16, Vector4(0, 5, 0, -.0)).add(RIM, 15)
		. add(Color("8f5a2b"), 13, Vector4(3, 3, 3, 3)).add(WOOD, 12, Vector4(3, 3, 3, 7))
		. add(Color(1, .92, .7, .28), 10, Vector4(7, 5, 7, -.7)).pad(38, 7, 5)
	)
	skin.grain = true
	return skin


static var icons: Dictionary = {}


# Pictures a window will need soon are fetched on another thread, one at a time, so opening it does not stop the game.
static var wanted: Array = []


static func warm(names: Array) -> void:
	for n: String in names:
		if !icons.has(n) and n not in wanted and n.left(2) not in ["f_", "r_", "o_", "m_"] and n.left(4) not in ["pet_", "pup_", "old_"]:
			wanted.append(n)


static func fetch() -> void:
	if wanted.is_empty():
		return
	var path := "res://art/icons/%s.png" % wanted[0]
	match ResourceLoader.load_threaded_get_status(path):
		ResourceLoader.THREAD_LOAD_LOADED:
			if !icons.has(wanted[0]):
				icons[wanted[0]] = ResourceLoader.load_threaded_get(path)
			wanted.pop_front()
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			pass
		_:
			if icons.has(wanted[0]) or !ResourceLoader.exists(path) or ResourceLoader.load_threaded_request(path) != OK:
				wanted.pop_front()


# Is there such a picture? Animals and clothes lie on shared sheets and have no file of their own.
static func has(name: String) -> bool:
	if name.left(4) in ["pet_", "pup_", "old_"]:
		return preload("res://domain/kin_sheet.gd").knows(name)
	return name.left(2) in ["f_", "r_", "o_", "m_"] or ResourceLoader.exists("res://art/icons/%s.png" % name)


# Kept in memory: a picture that is only drawn, never held by a node, would be freed too early.
static func icon(name: String) -> Texture2D:
	if !icons.has(name):
		if name.begins_with("f_"):
			var n := int(preload("res://domain/ground_data.gd").CATALOG[name].flag)
			var piece := AtlasTexture.new()
			piece.atlas = preload("res://art/flags.webp")
			piece.region = Rect2(n % 16 * 128 + 1, n / 16 * 96 + 1, 126, 94)
			icons[name] = piece
		elif name.left(2) in ["r_", "o_", "m_"]:
			# Everything people wear lies on shared sheets, one picture beside the other.
			icons[name] = preload("res://domain/robe_sheet.gd").picture(name)
		elif name.left(4) in ["pet_", "pup_", "old_"]:
			icons[name] = preload("res://domain/kin_sheet.gd").picture(name)
		else:
			icons[name] = load("res://art/icons/%s.png" % name)
	return icons[name]


static func dress(b: Button, color: Color, radius := 18, x := 18.0, y := 6.0) -> void:
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var tint := color.lightened(.07) if state == "hover" else STONE if state == "disabled" else color
		b.add_theme_stylebox_override(state, face(tint, radius, x, y, state == "pressed") if state != "focus" else StyleBoxEmpty.new())
	var dark := color.get_luminance() > .62
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, INK if dark else Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(INK, .55))
	b.add_theme_color_override("font_outline_color", Color(RIM, .0 if dark else .8))
	b.add_theme_constant_override("outline_size", 0 if dark else 5)


# Larger text: the small letters grow most, headings stay as they are.
static var large := false


static func px(size: int) -> int:
	return size if !large or size >= 26 else mini(26, size + (4 if size < 18 else 3))


static func words(parent: Node, text: String, size := 19, color := INK, title := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size if title else px(size))
	l.add_theme_color_override("font_color", color)
	if title:
		l.add_theme_font_override("font", TITLE)
		l.add_theme_color_override("font_outline_color", RIM)
		l.add_theme_constant_override("outline_size", int(size * .32))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


# The whole line in one row, with smaller letters if it has to.
static func shrink(l: Label, width: float) -> void:
	var size := l.get_theme_font_size("font_size")
	while size > 9 and l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
		size -= 1
	l.add_theme_font_size_override("font_size", size)


# Long names get smaller letters instead of being cut in the middle of a word.
static func snug(l: Label, width: float) -> void:
	var font := l.get_theme_font("font")
	var size := l.get_theme_font_size("font_size")
	for word in l.text.split(" "):
		while size > 9 and font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width - 2:
			size -= 1
	l.add_theme_font_size_override("font_size", size)


# Two of the fifty have no house of their own on the map, so something that fits stands for them.
static func house(id: int) -> String:
	return {4: "mailbox", 17: "minilight"}.get(id, "b%02d" % id)


static func picture(parent: Node, name: String, size: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = icon(name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.size = Vector2(size, size)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	if name.begins_with("f_"):
		# A flag is wider than high and gets a rim like everything else.
		t.custom_minimum_size.y = roundf(size * .75)
		t.size.y = t.custom_minimum_size.y
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var rim := Panel.new()
		var line := StyleBoxFlat.new()
		line.draw_center = false
		line.set_border_width_all(2 if size < 60 else 3)
		line.border_color = RIM
		line.set_corner_radius_all(4)
		line.set_expand_margin_all(1)
		rim.add_theme_stylebox_override("panel", line)
		rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_child(rim)
		rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return t


# A round button with a picture, a small name under it and room for a red count.
static func round_button(parent: Node, picture_name: String, text: String, size: float, color := CREAM) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.size = b.custom_minimum_size
	dress(b, color, int(size / 2), 4, 4)
	parent.add_child(b)
	var p := picture(b, picture_name, size * .74)
	p.position = Vector2(size * .13, size * .08)
	if text != "":
		var l := words(b, text, 15, Color.WHITE)
		l.add_theme_color_override("font_outline_color", RIM)
		l.add_theme_constant_override("outline_size", 7)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(size + 40, 20)
		l.position = Vector2(-20, size - 17)
	return b


static func badge(b: Control, n: int, text := "") -> void:
	var old := b.get_node_or_null("Badge")
	if old:
		b.remove_child(old)
		old.queue_free()
	if n < 1 and text == "":
		return
	var plate_ := PanelContainer.new()
	plate_.name = "Badge"
	plate_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate_.add_theme_stylebox_override("panel", face(RED, 13, 7, 0))
	b.add_child(plate_)
	var l := words(plate_, text if text != "" else str(mini(n, 99)), 15, Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 12
	plate_.position = Vector2(b.size.x - 22, -6)


static func clock(seconds: int, en := false) -> String:
	var s := maxi(0, seconds)
	if s >= 86400:
		return "%d%s %d%s" % [int(s / 86400.0), "d", int(s / 3600.0) % 24, "h" if en else "t"]
	if s >= 3600:
		return "%d%s %d min" % [int(s / 3600.0), "h" if en else "t", int(s / 60.0) % 60]
	if s >= 60:
		return "%d min %d s" % [int(s / 60.0), s % 60]
	return "%d s" % s


# The same price as the server: it falls as the time runs out.
static func rush(left: int) -> int:
	return 0 if left <= 0 else maxi(1, ceili(sqrt(left / 60.0) / 1.6))


static func field(e: LineEdit) -> void:
	for state in ["normal", "focus", "read_only"]:
		e.add_theme_stylebox_override(state, inset_(Color("fffaf0"), 14, 14, 8))
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("caret_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(INK, .5))
	e.add_theme_font_size_override("font_size", 20)
