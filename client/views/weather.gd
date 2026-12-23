extends Control
# Rain by the pier in the first story. On the island: snow, blossoms or leaves, few and slow.
var clock := 0.0
var kind := "rain"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if visible:
		clock = fmod(clock + delta, 90.0)
		queue_redraw()


func _draw() -> void:
	if kind != "rain":
		drift()
		return
	for i in 114:
		var t := fposmod(clock * (.62 + .18 * (i % 4)) + i * .279, 1)
		var start := Vector2(fposmod(i * 427.0 - t * 65, size.x), t * size.y)
		draw_line(start, start + Vector2(-1.6, 11 + i % 7), Color(.9, 1, 1, .18), 1.2, true)
	for i in 12:
		var t := fposmod(clock * .91 + i * .13, 1)
		var point := Vector2(fposmod(i * 247.0, size.x), size.y * (.43 + .009 * (i % 5)))
		draw_set_transform(point, 0, Vector2(1, .21))
		draw_arc(Vector2.ZERO, 2 + t * 27, 0, TAU, 26, Color(.85, 1, 1, .44 * (1 - t)), 2, true)
	draw_set_transform(Vector2.ZERO)


func drift() -> void:
	var many: int = {"w": 90, "s": 26, "a": 30}.get(kind, 0)
	for i in many:
		var pace := .05 + .035 * (i % 5) / 4.0 + (.03 if kind == "w" else 0.0)
		var t := fposmod(clock * pace + i * .6180, 1)
		var sway := sin(clock * (.7 + .1 * (i % 4)) + i) * 26
		var at := Vector2(fposmod(i * 331.7 + sway - t * 90, size.x + 40) - 20, t * (size.y + 40) - 20)
		if kind == "w":
			draw_circle(at, 1.4 + (i % 4) * .8, Color(1, 1, 1, .5 + .1 * (i % 4)))
			continue
		var turn := clock * (1.1 + .2 * (i % 3)) + i
		var tint: Color = [Color("ffd3e2"), Color("ffb8d2"), Color("fff0f5")][i % 3] if kind == "s" else [Color("e58a2e"), Color("d8562c"), Color("f0b840")][i % 3]
		draw_set_transform(at, turn, Vector2(1, .45 + .4 * absf(sin(turn * .8))))
		draw_colored_polygon(PackedVector2Array([Vector2(-6, 0), Vector2(-2, -3.4), Vector2(4, -2.4), Vector2(6.5, 0), Vector2(3, 3), Vector2(-3, 3)]), Color(tint, .85))
	draw_set_transform(Vector2.ZERO)
