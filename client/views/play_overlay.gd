extends Control
var activity: RefCounted
var reduced := false
var elapsed := 0.0
const GOLD = Color("ffce55")
const MILK = Color("fff3d9")
const SEA = Color("146557")


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(dt: float) -> void:
	if visible:
		elapsed = 0 if reduced else elapsed + dt
		queue_redraw()


func _draw() -> void:
	if !activity:
		return
	var mid := Vector2(size.x * .5, size.y * .40)
	if activity.done:
		for i in 7:
			var theta := i * PI / 6 + PI
			sparkle(
				mid + Vector2(cos(theta) * 236, sin(theta) * 148), 15 + sin(elapsed * 3 + i) * 4
			)
		return
	match activity.game:
		0:
			var x := float(activity.target - 1)
			for i in 14:
				var t := fmod(elapsed * .54 + i / 14.0, 1.0)
				var start := Vector2(x * 380, 100)
				var p := (
					mid
					+ start.lerp(Vector2(0, 12), t)
					+ Vector2(36 * sin(t * TAU), sin(i * 4 + t * TAU) * 22)
				)
				draw_circle(p, 3 + sin(t * PI) * 3, Color(1, .98, .71, (1 - t) * .85))
			sparkle(mid + Vector2(x * 380, 100), 18)
		1:
			var tip := mid + Vector2(245 + cos(elapsed * 2) * 30, 35 + sin(elapsed * 2) * 60)
			draw_line(Vector2(size.x * .86, 0), tip, MILK, 3, true)
			draw_set_transform(tip, .52 + sin(elapsed * 2) * .42)
			draw_colored_polygon(
				PackedVector2Array(
					[
						Vector2.ZERO,
						Vector2(-19, 23),
						Vector2(-17, 57),
						Vector2(0, 85),
						Vector2(15, 58),
						Vector2(8, 49),
						Vector2(19, 43),
						Vector2(20, 20)
					]
				),
				Color("ed693e")
			)
			draw_line(Vector2.ZERO, Vector2(0, 76), GOLD, 3, true)
			draw_circle(Vector2.ZERO, 8, MILK)
			draw_set_transform(Vector2.ZERO)
		2:
			for a in [-1, 1]:
				for b in [-1, 1]:
					var corner := mid + Vector2(196 * a, 145 * b)
					draw_line(corner, corner - Vector2(34 * a, 0), MILK, 6, true)
					draw_line(corner, corner - Vector2(0, 34 * b), MILK, 6, true)
			if activity.phase():
				sparkle(mid + Vector2(135, -94), 20)
		3:
			for i in range(3):
				var p := mid + Vector2((i - 1) * 280, 145)
				for k in range(3):
					draw_circle(
						p + Vector2((k % 2) * 12, -k * 19), 8, GOLD if i == activity.target else SEA
					)


func sparkle(pos: Vector2, r: float) -> void:
	var points := PackedVector2Array()
	for j in 8:
		points.append(pos + Vector2.from_angle(j * PI / 4) * r * (1 if j % 2 == 0 else .35))
	draw_colored_polygon(points, GOLD)
	draw_circle(pos, r * .23, MILK)
