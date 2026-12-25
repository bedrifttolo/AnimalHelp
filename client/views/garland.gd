extends Control
# A string of coloured lights over a window or the start screen while a feast lasts, with its token in the corners.
const Look = preload("res://views/theme.gd")
const Data = preload("res://domain/life_data.gd")
var feast := ""
var still := false
# From, to and how far it hangs, one for each piece of string.
var strings: Array = []
var tokens: Array = []
var small := 1.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func hang(kind: String, over: Rect2, gap := 0.0) -> void:
	feast = kind
	visible = feast != ""
	strings.clear()
	small = 1.0
	tokens.clear()
	if !visible:
		return
	var y := over.position.y + 6
	var a := over.position.x + 14
	var b := over.end.x - 14
	var middle := over.get_center().x
	if gap > 0:
		# On a window it hangs above the frame and stays small, so nothing in the window is ever covered.
		y -= 17
		small = .62
		strings = [[Vector2(a + 14, y), Vector2(middle - gap, y), 7.0], [Vector2(middle + gap, y), Vector2(b - 34, y), 7.0]]
		strings = strings.filter(func(s): return s[1].x - s[0].x > 60)
	else:
		var n := maxi(2, roundi((b - a) / 260.0))
		for i in n:
			strings.append([Vector2(lerpf(a, b, i / float(n)), y), Vector2(lerpf(a, b, (i + 1) / float(n)), y), 34.0])
	tokens = [Vector2(a - 6, y + 4) if small < 1 else Vector2(a + 4, y + 6)]
	if strings.is_empty():
		# No room beside the tabs, and the shop has a tab of its own for the feast.
		tokens = []
	queue_redraw()


func _process(_dt: float) -> void:
	if visible and !still:
		queue_redraw()


func _draw() -> void:
	if feast == "":
		return
	var colors: Array = Data.FEASTS[feast].colors
	var t := 0.0 if still else Time.get_ticks_msec() * .001
	var n := 0
	for s: Array in strings:
		var many := maxi(5, roundi(s[0].distance_to(s[1]) / (34.0 * lerpf(1, small, .5))))
		var points := PackedVector2Array()
		for i in many * 2 + 1:
			var u := i / float(many * 2)
			points.append(s[0].lerp(s[1], u) + Vector2(0, sin(u * PI) * s[2]))
		draw_polyline(points, Look.RIM, 5 * small, true)
		draw_polyline(points, Color("3f6b3a"), 2.4 * small, true)
		for i in many:
			var at := points[i * 2 + 1] + Vector2(0, 9) * small
			var c := Color(colors[n % colors.size()])
			var glow := .5 + .5 * sin(t * 2.2 + n * 1.7)
			n += 1
			draw_circle(at, 13 * small, Color(c, .10 + .16 * glow), true, -1, true)
			draw_circle(at, 8.4 * small, Look.RIM, true, -1, true)
			draw_circle(at, 6.4 * small, c.lerp(Color.WHITE, .22 * glow), true, -1, true)
			draw_circle(at + Vector2(-2, -2.2) * small, 1.9 * small, Color(1, 1, 1, .85), true, -1, true)
			draw_rect(Rect2(at + Vector2(-2.6, -11) * small, Vector2(5.2, 4) * small), Look.RIM)
	for at: Vector2 in tokens:
		draw_texture_rect(Look.icon("u_f_" + feast), Rect2(at - Vector2(27, 27) * lerpf(1, small, .8), Vector2(54, 54) * lerpf(1, small, .8)), false)
