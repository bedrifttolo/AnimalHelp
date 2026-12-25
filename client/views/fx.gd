extends Control
# Rewards that fly to where they are kept, short words that rise, and small bursts.
const Look = preload("res://views/theme.gd")
var still := false
var modal: Control
var bits: Array = []
var sound: Node
var plate := Look.plate(Color("fff8e4"), 20)


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


# A light touch in the hand for taps, a little more for a reward. Milliseconds and strength.
const TOUCH = {"pop": [12, .25], "coin": [16, .35], "leaf": [10, .25], "gift": [28, .5], "done": [26, .45], "goal": [34, .55], "level": [60, .7], "nope": [30, .5]}
var buzz := true
var touched := 0


func play(name: String) -> void:
	if buzz and TOUCH.has(name) and OS.has_feature("mobile") and Time.get_ticks_msec() - touched > 70:
		touched = Time.get_ticks_msec()
		Input.vibrate_handheld(TOUCH[name][0], TOUCH[name][1])
	if sound:
		sound.play(name)


func fly(picture: String, n: int, from: Vector2, to: Vector2, delay := 0.0, landed := Callable()) -> void:
	if still:
		if landed.is_valid():
			landed.call()
		return
	var count := clampi(n, 1, 6)
	for i in count:
		bits.append({
			"kind": "fly", "picture": Look.icon(picture), "from": from, "to": to, "t": -delay - i * .07, "life": .72,
			"bend": Vector2(randf_range(-90, 90), randf_range(-130, -50)), "text": "+%d" % n if i == 0 and n > 0 else "",
			"landed": landed if i == count - 1 else Callable()
		})


# Just harvested: up in a small bow and down into the hand. The numbers come with the answer.
func hop(picture: String, n: int, at: Vector2) -> void:
	if still:
		return
	for i in n:
		bits.append({
			"kind": "fly", "picture": Look.icon(picture), "from": at + Vector2((i - .5) * 34, 0), "to": at + Vector2((i - .5) * 70, 6), "t": -.1 - i * .06, "life": .62,
			"bend": Vector2((i - .5) * 20, -105), "text": ""
		})


func rise(text: String, at: Vector2, color := Color.WHITE) -> void:
	bits.append({"kind": "rise", "text": text, "from": at, "t": 0.0, "life": 1.3, "color": color})


# A short message in the upper middle. A new one replaces the old.
func say(text: String) -> void:
	bits = bits.filter(func(b): return b.kind != "say")
	bits.append({"kind": "say", "text": text, "t": 0.0, "life": 2.8})


func burst(at: Vector2, color := Look.GOLD, n := 10) -> void:
	if still:
		return
	for i in n:
		var a := i * TAU / n + randf() * .5
		bits.append({
			"kind": "dot", "from": at, "way": Vector2(cos(a), sin(a)) * randf_range(60, 150), "t": 0.0,
			"life": randf_range(.4, .75), "color": color.lightened(randf() * .4), "r": randf_range(3, 7)
		})


func _process(dt: float) -> void:
	if bits.is_empty():
		return
	for b: Dictionary in bits:
		b.t += dt
		if b.t >= b.life and b.get("landed", Callable()).is_valid():
			b.landed.call()
	bits = bits.filter(func(b): return b.t < b.life)
	queue_redraw()


func write(text: String, at: Vector2, size_: int, color: Color, alpha := 1.0) -> void:
	var wide := Look.TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x
	var p := at - Vector2(wide / 2, 0)
	draw_string_outline(Look.TITLE, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 9, Color(Look.RIM, alpha))
	draw_string(Look.TITLE, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, Color(color, alpha))


func _draw() -> void:
	for b: Dictionary in bits:
		if b.t < 0 or (modal and modal.visible and b.kind != "say"):
			continue
		var u: float = b.t / b.life
		match b.kind:
			"fly":
				# A short hop first, then home.
				var e := u * u * (3 - 2 * u)
				var p: Vector2 = b.from.lerp(b.to, e) + b.bend * sin(u * PI)
				var r := 23.0 * (1.15 - .45 * u) * minf(1, u * 8)
				draw_texture_rect(b.picture, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false)
				if b.text != "" and u < .7:
					write(b.text, p + Vector2(26, 6), 24, Color.WHITE, 1 - u)
			"rise":
				write(b.text, b.from + Vector2(0, -56 * (1 - pow(1 - u, 3))), 27, b.color, minf(1, (1 - u) * 2.4))
			"say":
				var font := get_theme_default_font()
				var wide := font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 52
				var a := minf(1, minf(b.t * 8, (b.life - b.t) * 4))
				draw_set_transform(Vector2(size.x / 2, size.y - 54 if modal and modal.visible else 92 - 20 * (1 - a)))
				draw_style_box(plate, Rect2(-wide / 2, 0, wide, 44))
				draw_string(font, Vector2(-wide / 2, 29), b.text, HORIZONTAL_ALIGNMENT_CENTER, wide, 20, Look.INK)
				draw_set_transform(Vector2.ZERO)
			"dot":
				draw_circle(b.from + b.way * (1 - pow(1 - u, 2)) + Vector2(0, 90 * u * u), b.r * (1 - u), b.color)
