extends Control
# Games played with a finger, together with the animal on the floor.
# 0 scent hunt: lead the nose, warmer and colder, then dig. 1 feather: tease slowly, hold still, and it leaps.
# 2 photo: keep the frame on a face that moves. 3 trail: pull the friend along the path.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Kit = preload("res://views/village_kit.gd")
const FLOOR = Rect2(2.45, -.78, 3.6, 1.68)
const COLORS = ["ff9db0", "ffd45c", "8fd0f0", "b7e08a", "c9a7f0"]
var activity: RefCounted
var game: Node
var reduced := false
var elapsed := 0.0
var finger := Vector2.ZERO
var down := false
var moved := 0.0
var things: Array[MeshInstance3D] = []
var goal := Vector3.ZERO
var mode := ""
var fill := 0.0
var rest := 0.0
var road: PackedVector3Array = []
const PRIZES = ["t_ball", "g_mouse", "g_biscuit"]
var step_no := 0
var walk_index := 0
var leap: Tween
var toy := MeshInstance3D.new()
var walk_to := Vector3.INF
var round_no := -1
# Help is offered to those who have tried for a while.
var lost := false
var tried := 0.0
var photos: Array = []
var beep := 0.0
var said := ""
var by_hand := DisplayServer.get_name() != "headless"


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	toy.visible = false
	visibility_changed.connect(func():
		if !visible:
			clear()
	)


func say(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func _exit_tree() -> void:
	if !toy.get_parent():
		toy.free()


func clear() -> void:
	if leap:
		leap.kill()
		leap = null
	for t in things:
		t.queue_free()
	things.clear()
	toy.visible = false
	mode = ""
	lost = false
	tried = 0.0
	round_no = -1
	photos.clear()
	down = false
	walk_to = Vector3.INF
	if game and game.room:
		game.room.where = ["", ""]
		if game.actor:
			game.actor.speed = 0.0
			game.actor.gaze = Vector2.ZERO


func thing(model: String, at: Vector3, big: float, turn := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	game.room.add_child(m)
	m.mesh = Kit.mesh(model)
	m.material_override = Kit.plain()
	m.position = at
	m.scale = Vector3.ONE * big
	m.rotation.y = turn
	things.append(m)
	return m


func spot(far_from: Vector3, least: float) -> Vector3:
	var at := Vector3.ZERO
	for i in 40:
		at = Vector3(randf_range(FLOOR.position.x, FLOOR.end.x), .03, randf_range(FLOOR.position.y, FLOOR.end.y))
		if at.distance_to(far_from) >= least and things.all(func(t): return t.position.distance_to(at) > .55):
			break
	return at


# A new round: something new to find, chase, photograph or walk.
func begin() -> void:
	for t in things:
		t.queue_free()
	things.clear()
	if !toy.get_parent():
		game.room.add_child(toy)
		toy.material_override = Kit.plain()
	round_no = activity.score
	tried = 0.0
	fill = 0.0
	rest = 0.0
	moved = 0.0
	mode = "go"
	walk_to = Vector3.INF
	var pet: Node3D = game.actor
	match activity.game:
		0:
			# A different object and a longer trail on each hunt. The search
			# stays on the mat between the furniture and the card.
			var sites := [Vector3(3.23, .03, -.36), Vector3(4.28, .03, -.47), Vector3(5.32, .03, -.34), Vector3(5.47, .03, .62), Vector3(3.20, .03, .60)]
			sites.shuffle()
			sites.sort_custom(func(a, b): return a.distance_to(pet.position) > b.distance_to(pet.position))
			goal = sites[randi_range(0, 1)]
			for site: Vector3 in sites:
				if site.distance_to(pet.position) > .62:
					thing("d_cushion", site, .41, randf_range(-.4, .4))
			road.clear()
			step_no = 0
			var start := pet.position
			var middle := Vector3(4.25 + randf_range(-.32, .32), .03, .2 + randf_range(-.16, .22))
			if absf(goal.x - start.x) < 1.15:
				middle.x += .5 if start.x < 4.25 else -.5
			for i in 2 + round_no:
				var u := (i + 1.0) / (3.0 + round_no)
				var mark := start.lerp(middle, u).lerp(middle.lerp(goal, u), u)
				if mark.distance_to(goal) > .36 and (road.is_empty() or road[-1].distance_to(mark) > .28):
					road.append(mark)
			if road.is_empty():
				road.append(start.lerp(goal, .5))
			road.append(goal)
		1:
			toy.mesh = Kit.mesh("t_feather")
			toy.scale = Vector3.ONE * 1.2
			toy.position = pet.position + Vector3(.7, .7, .3)
			toy.visible = true
		2:
			walk_to = spot(pet.position, .8)
		3:
			road.clear()
			var left := round_no % 2 == 0
			var from := Vector3(FLOOR.position.x + .1 if left else FLOOR.end.x - .1, .03, .3)
			var to := Vector3(FLOOR.end.x - .1 if left else FLOOR.position.x + .1, .03, randf_range(-.2, .7))
			var bend := randf_range(.35, .6) * (1 if randf() < .5 else -1)
			for i in 15:
				var u := i / 14.0
				var p := from.lerp(to, u)
				p.z = clampf(p.z + sin(u * TAU * (1.0 if round_no < 2 else 1.5)) * bend, FLOOR.position.y, FLOOR.end.y)
				road.append(p)
			step_no = 0
			# Start where the last walk ended. Touch may run ahead, paws still visit every point.
			walk_index = 0
			# Place markers only on the outside of bends and clear of the whole route.
			for i in [3, 7, 11]:
				var at := road[i]
				at.z += .61 if at.z >= .28 else -.61
				if at.z > -.77 and at.z < 1.23 and Array(road).all(func(q): return at.distance_to(q) > .48):
					thing("d_cushion", at, .3, i)
	tell()


func tell() -> void:
	var text := ""
	match activity.game:
		0:
			match mode:
				"dig":
					text = say("Gni over puten for å finne skatten!", "Rub the cushion to uncover the treasure!")
				"seek":
					text = say("Følg duften. Hold over riktig pute til snuten er fremme.", "Follow the scent. Hold over a cushion until the nose catches up.")
				_:
					text = say("Dra langs potesporene for å fange duften.", "Trace the paw prints to pick up the scent.")
		1:
			text = say("Hold helt stille …", "Hold it quite still…") if mode == "still" else say("Dra fjæren sakte frem og tilbake foran nesen.", "Drag the feather slowly back and forth by the nose.")
		2:
			text = say("Hold rammen på fjeset til den blir gul.", "Keep the frame on the face until it turns gold.")
		3:
			text = say("Dra vennen din langs stien med fingeren.", "Lead your friend along the path with your finger.")
	if text != said:
		said = text
		game.say_play(text)


func _input(e: InputEvent) -> void:
	if !visible or !activity or activity.done or game.busy or mode in ["won", "wait", "leap"]:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		down = e.pressed and !game.card.get_global_rect().has_point(e.position)
		finger = e.position
	elif e is InputEventMouseMotion and down:
		if mode != "dig" or (finger.distance_to(screen(goal)) < 86 and e.position.distance_to(screen(goal)) < 86):
			moved += finger.distance_to(e.position)
		finger = e.position


func screen(p: Vector3) -> Vector2:
	return game.camera.unproject_position(p)


# Where on the floor the finger points.
func ground(at: Vector2, height := 0.0) -> Vector3:
	var from: Vector3 = game.camera.project_ray_origin(at)
	var way: Vector3 = game.camera.project_ray_normal(at)
	var p := from + way * ((height - from.y) / minf(way.y, -.01))
	return Vector3(clampf(p.x, FLOOR.position.x - .2, FLOOR.end.x + .2), height, clampf(p.z, FLOOR.position.y - .1, FLOOR.end.y + .1))


# Walks there at a steady pace. True when it has arrived.
func walk(to: Vector3, pace: float, dt: float) -> bool:
	var pet: Node3D = game.actor
	var way := to - pet.position
	way.y = 0
	if way.length() < .06:
		pet.speed = move_toward(pet.speed, 0, dt * 6)
		return true
	pet.rotation.y += clampf(angle_difference(pet.rotation.y, atan2(way.x, way.z)) * (1 - exp(-dt * 9)), -7.5 * dt, 7.5 * dt)
	var turn := absf(angle_difference(pet.rotation.y, atan2(way.x, way.z)))
	pet.speed = move_toward(pet.speed, minf(pace, way.length() * 5 + .2) * (1.0 - smoothstep(.35, 1.45, turn)), dt * 6)
	pet.position += way.limit_length(pet.speed * dt)
	pet.position.y = .03
	return false


func _process(dt: float) -> void:
	if !visible or !game or !activity:
		return
	dt = minf(dt, .045)
	elapsed += dt
	if by_hand and !activity.done:
		tried += dt
		if tried > 20 and !lost and !down:
			lost = true
			game.draw_ui.call_deferred()
		if round_no != activity.score or mode == "":
			begin()
		elif mode == "won":
			cheer(dt)
		elif mode != "":
			call(["scent", "feather", "photo", "trail"][activity.game], dt)
	queue_redraw()


func win(at: Vector3) -> void:
	mode = "won"
	rest = 1.3
	var pet: Node3D = game.actor
	pet.speed = 0.0
	pet.joy = 1.6
	pet.greet = 1.4
	game.fx.play("goal")
	game.fx.burst(screen(at), Look.GOLD, 16)
	game.fx.fly("u_heart", 4, screen(at), screen(at) - Vector2(0, 150))


func cheer(dt: float) -> void:
	rest -= dt
	if rest <= 0:
		mode = "wait"
		down = false
		game.act("pick3")


# Nose to the floor. The scent draws it to the right cushion.
func scent(dt: float) -> void:
	var pet: Node3D = game.actor
	if mode == "wait":
		return
	if mode == "dig":
		pet.pose = "sniff"
		pet.speed = 0.0
		if !down or finger.distance_to(screen(goal)) > 86:
			moved = 0.0
		if moved > 20:
			fill += minf(moved, 76) / (550.0 + 90.0 * round_no)
			moved = 0.0
			game.fx.play("brush")
			var c: Node3D = nearest(goal)
			c.rotation.z = sin(elapsed * 30) * .16
			c.position.y = .03 + fill * .10
			game.fx.burst(screen(goal), Color("d9b98a"), 3)
		if fill >= 1:
			var c: Node3D = nearest(goal)
			var t := create_tween().set_parallel()
			var away := (goal - pet.position).normalized()
			t.tween_property(c, "position", goal + Vector3(away.x * .32, .0, away.z * .28), .4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(c, "rotation:z", 0.0, .4)
			var prize := thing(PRIZES[round_no], goal + Vector3(0, .085 if round_no == 0 else .014, 0), [.74, .42, .42][round_no])
			prize.visible = false
			t.chain().tween_callback(prize.show)
			pet.pose = "eat" if round_no == 2 else "bow"
			game.fx.play("crunch" if round_no == 2 else "pop")
			win(goal)
		return
	pet.pose = "sniff"
	if down:
		if mode == "go" and finger.distance_to(screen(road[step_no])) < 54:
			step_no += 1
			game.fx.play("leaf")
			if step_no >= road.size() - 1:
				mode = "seek"
				tell()
		var to := ground(finger)
		if mode == "go":
			to = road[maxi(0, step_no - 1)] if step_no else pet.position
		else:
			for pad in things:
				if finger.distance_to(screen(pad.position)) < 42:
					to = pad.position
					break
		var line := to - pet.position
		line.y = 0
		if line.length() > .01:
			var reach := nose_length()
			var aim := line.normalized()
			if line.length() < reach + .07:
				pet.speed = 0
				if mode == "seek" and to == goal and line.length() < reach - .08:
					pet.position -= aim * minf(dt * .68, reach - line.length())
				pet.rotation.y = rotate_toward(pet.rotation.y, atan2(aim.x, aim.z), dt * 6.0)
			else:
				walk(to - aim * reach, 1.62, dt)
	else:
		pet.speed = move_toward(pet.speed, 0, dt * 6)
	var far := nose_at().distance_to(Vector2(goal.x, goal.z))
	pet.tail_swing = lerpf(.6, .1, clampf(far / 1.2, 0, 1))
	beep -= dt
	if down and beep <= 0:
		beep = lerpf(.16, .9, clampf(far / 1.3, 0, 1))
		game.fx.play("leaf")
	fill = fill + dt * 2.4 if mode == "seek" and far < .31 and down and finger.distance_to(screen(goal)) < 58 else 0.0
	if fill > 1:
		fill = 0.0
		moved = 0.0
		mode = "dig"
		game.fx.play("meow" if pet.feline else "bark")
		tell()


func nose_length() -> float:
	var pet: Node3D = game.actor
	var f: Array = pet.breed.fit
	return clampf((f[3] + f[5]) * pet.scale.x, .26, .69)


func nose_at() -> Vector2:
	var pet: Node3D = game.actor
	return Vector2(pet.position.x + sin(pet.rotation.y) * nose_length(), pet.position.z + cos(pet.rotation.y) * nose_length())


func nearest(at: Vector3) -> Node3D:
	var best: Node3D = things[0]
	for t in things:
		if t.position.distance_to(at) < best.position.distance_to(at):
			best = t
	return best


# Slow teasing builds the curiosity, rushing scares it. Then hold still, and it leaps.
func feather(dt: float) -> void:
	var pet: Node3D = game.actor
	if mode in ["wait", "leap"]:
		return
	var pace := moved / maxf(dt, .001)
	moved = 0.0
	if down:
		var at := ground(finger, .32)
		toy.position = toy.position.lerp(at, 1 - exp(-dt * 14))
	toy.rotation = Vector3(.4 * sin(elapsed * 5), elapsed * .6, .5 + .3 * sin(elapsed * 3))
	var way := toy.position - pet.position
	pet.rotation.y = lerp_angle(pet.rotation.y, atan2(way.x, way.z), 1 - exp(-dt * 4))
	pet.gaze = Vector2(clampf(sin(elapsed * 3) * .2, -.4, .4), -.1)
	if mode == "go":
		pet.pose = "crouch" if fill > .35 else "look"
		if down and pace > 40 and pace < 1500 and way.length() < 1.7:
			fill += dt * .42
		elif pace >= 2400:
			fill = maxf(0, fill - dt * 1.4)
		if int(elapsed * 3) != int((elapsed - dt) * 3) and down:
			game.fx.play("leaf")
		if fill >= 1:
			mode = "still"
			fill = 0.0
			tell()
	elif mode == "still":
		pet.pose = "bow" if !pet.feline else "crouch"
		if down and pace < 260:
			fill += dt * 1.1
		else:
			fill = maxf(0, fill - dt * .8)
		if fill >= 1:
			mode = "leap"
			var to := Vector3(toy.position.x, .03, toy.position.z)
			var t := create_tween()
			leap = t
			t.set_parallel()
			t.tween_property(pet, "position:x", to.x, .34)
			t.tween_property(pet, "position:z", to.z, .34)
			t.tween_method(func(u): pet.position.y = .03 + sin(u * PI) * .42, 0.0, 1.0, .36)
			t.chain().tween_callback(func():
				if mode == "leap":
					toy.position.y = .1
					pet.pose = "bow"
					win(pet.position)
			)


# It never stands still for long. Follow the face with the frame.
func photo(dt: float) -> void:
	var pet: Node3D = game.actor
	if mode == "wait":
		return
	if walk(walk_to, .55 + round_no * .2, dt):
		rest += dt
		pet.pose = ["sit", "look", "beg", "bow"][(round_no + int(walk_to.x * 7)) % 4]
		var to: Vector3 = game.camera.global_position - pet.position
		pet.rotation.y = lerp_angle(pet.rotation.y, atan2(to.x, to.z), 1 - exp(-dt * 4))
		if rest > 2.4 - round_no * .4:
			rest = 0.0
			walk_to = spot(pet.position, .7)
	var on := down and finger.distance_to(screen(pet.head_at())) < 82
	fill = clampf(fill + dt * (.62 if on else -.5), 0, 1)
	if fill >= 1:
		snap()
		win(pet.head_at())


func snap() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var from := get_viewport().get_texture().get_image()
	var u := float(from.get_width()) / get_viewport().get_visible_rect().size.x
	var middle := finger * u
	var part := Rect2i(int(middle.x - 130 * u), int(middle.y - 100 * u), int(260 * u), int(200 * u)).intersection(Rect2i(Vector2i.ZERO, from.get_size()))
	var cut := from.get_region(part)
	cut.save_png("user://portrait.png")
	photos.append([ImageTexture.create_from_image(cut), elapsed, finger])
	game.fx.play("pop")


# The friend follows the finger along the path, one step at a time.
func trail(dt: float) -> void:
	var pet: Node3D = game.actor
	if mode == "wait":
		return
	pet.pose = "stand"
	while down and step_no < road.size() - 1 and finger.distance_to(screen(road[step_no + 1])) < 60:
		step_no += 1
		game.fx.play("leaf")
	if walk(road[walk_index], 1.52, dt):
		if walk_index < step_no:
			walk_index += 1
		elif walk_index == road.size() - 1:
			win(road[walk_index])


func _draw() -> void:
	if !activity or !game or !game.actor:
		return
	var pet: Node3D = game.actor
	for i in photos.size():
		var it: Array = photos[i]
		var u: float = smoothstep(0, .6, elapsed - it[1])
		var at: Vector2 = Vector2(it[2]).lerp(Vector2(size.x - 130, 190 + i * 112), u)
		draw_set_transform(at, (.1 - i * .08) * u, Vector2.ONE * lerpf(1.0, .5, u))
		draw_style_box(Look.plate(Color("fffaf0"), 8), Rect2(-142, -112, 284, 246))
		draw_texture_rect(it[0], Rect2(-130, -100, 260, 200), false)
		draw_set_transform(Vector2.ZERO)
	if activity.done or mode in ["", "won", "wait"]:
		return
	match activity.game:
		0:
			var far := nose_at().distance_to(Vector2(goal.x, goal.z))
			var warm := 1 - clampf(far / 1.4, 0, 1)
			var at := screen(Vector3(nose_at().x, .1, nose_at().y))
			if mode == "go":
				for i in road.size() - 1:
					var at_paw := screen(road[i])
					var tint := Look.GREEN if i < step_no else Look.GOLD if i == step_no else Look.CREAM
					draw_circle(at_paw, 24, Look.RIM, true, -1, true)
					draw_circle(at_paw, 21, tint, true, -1, true)
					draw_texture_rect(Look.icon("u_check" if i < step_no else "u_paw"), Rect2(at_paw - Vector2(15, 15), Vector2(30, 30)), false)
				meter(float(step_no) / (road.size() - 1), PRIZES[round_no])
			elif mode == "dig":
				ring(screen(goal), 58, fill, true)
				if game.drag_hints:
					draw_texture_rect(Look.icon("u_hand"), Rect2(screen(goal) + Vector2(sin(elapsed * 12) * 34 - 28, 0), Vector2(60, 60)), false)
			else:
				# Threads of scent drift toward the nose, more and more golden.
				for i in 12:
					var t := fposmod(elapsed * (.5 + warm * .5) + i / 12.0, 1.0)
					var from := at + (screen(goal) - at).limit_length(70 + warm * 60).rotated((i % 5 - 2) * lerpf(.65, .12, warm))
					var p := from.lerp(at, t) + Vector2(0, sin(t * TAU + i) * 9)
					draw_circle(p, 3.0 + warm * 4 * sin(t * PI), Color(Color("a9dcf5").lerp(Look.GOLD, warm), sin(t * PI) * (.25 + warm * .7)))
				meter(warm, PRIZES[round_no])
				if fill > 0:
					ring(screen(goal), 44, fill, true)
		1:
			meter(fill, "u_heart" if mode == "go" else "u_star")
			if mode == "still":
				ring(screen(toy.position), 52, fill, true)
		2:
			var at := finger if down else screen(pet.head_at()) + Vector2(sin(elapsed * 1.4) * 120, 60)
			var c := Color.WHITE.lerp(Look.GOLD, fill)
			for a in [-1, 1]:
				for b in [-1, 1]:
					var corner := at + Vector2(130 * a, 100 * b)
					for wide in [[13, Color(Look.RIM, .6)], [7, c]]:
						draw_polyline([corner - Vector2(38 * a, 0), corner, corner - Vector2(0, 38 * b)], wide[1], wide[0], true)
			draw_arc(at, 16, -PI / 2, -PI / 2 + TAU * fill, 24, Look.GOLD, 7, true)
		3:
			for i in road.size():
				var p := screen(road[i])
				draw_circle(p, 13, Color(Look.RIM, .5))
				draw_circle(p, 9.5, Look.GOLD if i <= step_no else Color.WHITE)
			var last := screen(road[-1])
			ring(last, 40, step_no / float(road.size() - 1), true)
			draw_texture_rect(Look.icon("u_home"), Rect2(last - Vector2(26, 60), Vector2(52, 52)), false)
	if game.drag_hints and tried < 5 and !down and mode != "dig":
		show_hand()


# Where to put the finger, until the player does.
func show_hand() -> void:
	var pet: Node3D = game.actor
	var at := screen(pet.position + Vector3(0, .2, 0))
	var u := fposmod(elapsed * .5, 1.0)
	match activity.game:
		0:
			if mode == "go":
				at = screen(road[step_no]).lerp(screen(road[mini(road.size() - 2, step_no + 1)]), smoothstep(.2, .85, u)) + Vector2(0, 15)
			else:
				at += Vector2(sin(elapsed * 1.6) * 120, cos(elapsed * 1.6) * 34)
		1:
			at = screen(toy.position) + Vector2(sin(elapsed * 2) * 70, 0)
		2:
			at = screen(pet.head_at()) + Vector2(sin(elapsed * 1.4) * 120, 60)
		3:
			at = screen(road[int(u * (road.size() - 1))])
	draw_texture_rect(Look.icon("u_hand"), Rect2(at - Vector2(10, 4), Vector2(66, 66)), false, Color(1, 1, 1, .95))


func ring(at: Vector2, r: float, u: float, mine: bool) -> void:
	draw_arc(at, r, 0, TAU, 40, Color(Look.RIM, .5), 12, true)
	draw_arc(at, r, 0, TAU, 40, Color(1, 1, 1, .9 if mine else .5), 6, true)
	draw_arc(at, r, -PI / 2, -PI / 2 + TAU * clampf(u, 0, 1), 40, Look.GOLD, 9, true)


func meter(u: float, picture: String) -> void:
	var at := Vector2(size.x / 2 - 130, 64)
	draw_style_box(Look.plate(Look.CREAM, 16), Rect2(at, Vector2(260, 34)))
	if u > .03:
		draw_style_box(Look.plate(Color("8fd0f0").lerp(Look.GOLD, clampf(u, 0, 1)), 12), Rect2(at + Vector2(5, 5), Vector2(250 * clampf(u, .08, 1), 24)))
	draw_texture_rect(Look.icon(picture), Rect2(at + Vector2(-34, -10), Vector2(54, 54)), false)
