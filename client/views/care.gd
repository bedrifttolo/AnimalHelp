extends Control
# Hands-on care. Drag a tool from the card and hold it on the animal, or tap the tool and Ada does it for you.
# hold: keep it on each spot. rub: move it over the coat. place: let go over the right place.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Kit = preload("res://views/village_kit.gd")
var game: Node
var held: Dictionary = {}
var done: Dictionary = {}
var key := ""
var auto := false
var clock := 0.0
var time := 0.0
var spot_no := 0
var finger := Vector2.ZERO
var from := Vector2.ZERO
var pressed := 0.0
var tool := MeshInstance3D.new()
var words: Array = []
var ending := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	tool.visible = false
	tool.material_override = Kit.plain()
	game.room.add_child(tool)


func tr2(nb: String, en: String) -> String:
	return Lang.say(nb, en)


# id, picture, model, text, kind, spots, seconds, action when finished ("" = all of them finish together)
func tools() -> Array:
	var i := int(game.s.get("caseNo", 0))
	match int(game.s.get("step", 15)):
		0:
			return [
				tool_of("sit", "u_hand", "", tr2("Sett deg ned", "Sit down"), "place", ["mat"], 0, "sit"),
				tool_of("rug", "t_rug", "t_rug", tr2("Legg ut et teppe", "Lay out a blanket"), "place", ["mat"], 0, "rug")
			]
		1:
			return [tool_of("blanket", "t_rug", "t_rug", tr2("Tørt teppe i buret", "Line the carrier"), "place", ["carrier"], 0, "blanket")]
		2:
			return [tool_of("scanner", "t_scanner", "t_scanner", tr2("Les ID-brikken", "Scan the ID chip"), "hold", ["neck"], 1.1, "id")]
		3:
			return [tool_of("lens", "t_lens", "t_lens", tr2("Se på ører, munn og poter", "Check ears, mouth and paws"), "hold", ["ear", "mouth", "fpL", "fpR"], .5, "exam")]
		4:
			var third := tool_of("brush", "t_brush", "t_brush", tr2("Børst pelsen", "Brush the coat"), "rub", ["back"], 1.2, "")
			if i % 10 == 4 or i == 0:
				third = tool_of("bandage", "t_bandage", "t_bandage", tr2("Støtt poten", "Wrap the paw"), "hold", ["fpL"], 1.2, "")
			return [
				tool_of("stetho", "t_stetho", "t_stetho", tr2("Lytt på hjertet", "Listen to the heart"), "hold", ["chest"], 1.7, ""),
				tool_of("thermo", "t_thermo", "t_thermo", tr2("Mål temperaturen", "Take the temperature"), "hold", ["ear"], 1.3, ""), third
			]
		5:
			return [tool_of("towel", "t_towel", "t_towel", tr2("Tørk pelsen", "Dry the coat"), "rub", ["back"], 1.6, "dry")]
		6:
			return [
				tool_of("bowl", "g_bowl", "g_bowl", tr2("Skål i rolig krok", "Quiet corner"), "place", ["front"], 0, "bowl"),
				tool_of("meal", "g_mash", "g_mash", tr2("Små porsjoner", "Small portions"), "place", ["front"], 0, "meal")
			]
		7:
			return [
				tool_of("bed", "t_rug", "t_rug", tr2("Ved vinduet", "By the window"), "place", ["bed"], 0, "bed"),
				tool_of("nest", "t_rug", "t_rug", tr2("I en lun krok", "In a cozy nook"), "place", ["nest"], 0, "nest")
			]
	return []


func tool_of(id: String, picture: String, model: String, text: String, kind: String, spots: Array, seconds: float, action: String) -> Dictionary:
	return {"id": id, "picture": picture, "model": model, "text": text, "kind": kind, "spots": spots, "seconds": seconds, "act": action}


func hint() -> String:
	return tr2("Dra verktøyet til dyret, eller trykk for å la Ada gjøre det.", "Drag the tool to the animal, or tap to let Ada do it.")


# Large picture buttons in the card.
func fill(row: HBoxContainer) -> void:
	var now := "%d.%d" % [int(game.s.get("caseNo", 0)), int(game.s.get("step", 0))]
	if key != now:
		key = now
		done.clear()
		drop()
	for t: Dictionary in tools():
		var b := Button.new()
		row.add_child(b)
		b.custom_minimum_size = Vector2(150, 84)
		b.disabled = done.has(t.id)
		Look.dress(b, Look.CREAM, 20, 14, 6)
		var box := HBoxContainer.new()
		b.add_child(box)
		box.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		box.offset_left = 12
		box.offset_right = -14
		box.offset_bottom = -6
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.mouse_filter = MOUSE_FILTER_IGNORE
		Look.picture(box, "u_check" if done.has(t.id) else t.picture, 62)
		var l: Label = Look.words(box, t.text, 19)
		l.mouse_filter = MOUSE_FILTER_IGNORE
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.custom_minimum_size.x = 62 + 40 + Look.TITLE.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		b.tooltip_text = t.text
		b.button_down.connect(take.bind(t))
		b.pressed.connect(tapped.bind(t))


func take(t: Dictionary) -> void:
	if ending or game.busy or done.has(t.id):
		return
	held = t
	auto = false
	words.clear()
	time = 0.0
	spot_no = 0
	pressed = clock
	from = get_viewport().get_mouse_position()
	finger = from
	tool.visible = t.model != ""
	if t.model != "":
		tool.mesh = Kit.mesh(t.model)
		tool.scale = Vector3.ONE * ({"t_rug": .75, "g_bowl": .5, "g_mash": .42}.get(t.model, .95))
		tool.global_position = under(finger)


# A press without a drag, or a key press: the tool does its work by itself.
func tapped(t: Dictionary) -> void:
	if ending or game.busy or done.has(t.id) or auto and !held.is_empty():
		return
	if held.is_empty() or finger.distance_to(from) < 16:
		take(t)
		auto = true
		if game.reduced or DisplayServer.get_name() == "headless":
			finish()


func drop() -> void:
	held = {}
	auto = false
	tool.visible = false


func _input(e: InputEvent) -> void:
	if held.is_empty() or auto or ending or !visible:
		return
	if e is InputEventMouseMotion:
		var before := finger
		finger = e.position
		if held.kind == "rub" and over(finger):
			time += finger.distance_to(before) / 420.0
			if fmod(time, .3) < .06:
				game.fx.play("leaf")
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and !e.pressed:
		finger = e.position
		if finger.distance_to(from) < 16:
			return
		if held.kind == "place" and finger.distance_to(target()) < 150:
			finish()
		else:
			drop()


func place_of(what: String) -> Vector3:
	return game.room.drop_at(what) if held.kind == "place" else game.actor.spot(what)


func target() -> Vector2:
	return game.camera.unproject_position(place_of(held.spots[mini(spot_no, held.spots.size() - 1)]))


# On the animal at all? Used for drying and brushing.
func over(at: Vector2) -> bool:
	for p in ["back", "chest", "neck", "ear", "hpL", "fpL"]:
		if game.camera.unproject_position(game.actor.spot(p)).distance_to(at) < 95:
			return true
	return false


# The finger, at the depth of the animal.
func under(at: Vector2) -> Vector3:
	var cam: Camera3D = game.camera
	var middle: Vector3 = place_of(held.spots[0])
	var depth: float = (middle - cam.global_position).dot(-cam.global_basis.z)
	return cam.project_position(at, maxf(1, depth - .3))


func _process(dt: float) -> void:
	clock += dt
	words = words.filter(func(w): return clock - w.t < w.life)
	if !held.is_empty() and !ending:
		work(dt)
	queue_redraw()


func work(dt: float) -> void:
	var goal := place_of(held.spots[mini(spot_no, held.spots.size() - 1)])
	var cam: Camera3D = game.camera
	var toward: Vector3 = (cam.global_position - goal).normalized()
	var at := under(finger)
	var near := auto or finger.distance_to(target()) < 85
	match held.kind:
		"hold":
			if near:
				at = goal + toward * .16 + cam.global_basis.x * .05
		"rub":
			if auto:
				at = goal + toward * .2 + cam.global_basis.x * sin(clock * 9) * .3 + Vector3(0, .1 * sin(clock * 4), 0)
		"place":
			if auto:
				at = goal + Vector3(0, .25, 0)
	tool.global_position = tool.global_position.lerp(at, 1 - exp(-dt * (9.0 if auto else 22.0)))
	if held.kind == "hold" or held.kind == "rub":
		if tool.global_position.distance_to(goal) > .05:
			tool.look_at(goal, Vector3.UP, true)
	else:
		tool.rotation = Vector3(0, .3, 0)
	game.actor.gaze = Vector2(clampf((tool.global_position - game.actor.global_position).x * .3, -.4, .4), 0)
	if held.kind == "hold" and near and tool.global_position.distance_to(at) < .12 or held.kind == "rub" and auto:
		time += dt
	elif held.kind == "place" and auto and tool.global_position.distance_to(at) < .06:
		finish()
		return
	elif held.kind == "hold" and !near:
		time = maxf(0, time - dt)
	if held.kind != "place" and time >= held.seconds:
		time = 0.0
		note(held.spots[spot_no], target())
		spot_no += 1
		if spot_no >= held.spots.size():
			finish()


# What the tool found, in a small bubble.
func note(what: String, at: Vector2) -> void:
	var text := ""
	match held.id:
		"stetho":
			text = tr2("%d slag i minuttet", "%d beats a minute") % (150 + int(game.s.caseNo) * 7 % 40 if game.actor.feline else 92 + int(game.s.caseNo) * 5 % 30)
		"thermo":
			text = ("38.%d °C" if Lang.code == "en" else "38,%d °C") % (3 + int(game.s.caseNo) % 5)
		"scanner":
			text = tr2("Brikken er lest", "Chip found")
		"lens":
			text = {"ear": tr2("Fine ører", "Clean ears"), "mouth": tr2("Fine tenner", "Healthy teeth")}.get(what, tr2("Poten er sjekket", "Paw checked"))
		"bandage":
			text = tr2("Godt støttet", "Nicely wrapped")
		"brush", "towel":
			text = tr2("Så mykt!", "So soft!")
	words = words.filter(func(w): return w.at.distance_to(at - Vector2(0, 60)) > 190)
	words.append({"text": text, "at": at - Vector2(0, 60), "t": clock, "life": 1.7})
	game.fx.burst(at, Look.GOLD, 8)
	game.fx.play("coin" if held.id == "scanner" else "leaf")


func finish() -> void:
	var t := held
	var all := tools()
	done[t.id] = true
	var fast: bool = game.reduced or DisplayServer.get_name() == "headless"
	ending = true
	if t.kind == "place":
		game.fx.play("pop")
		if t.model != "":
			tool.global_position = place_of(t.spots[0])
			if t.id in ["bowl", "meal"] and !fast:
				game.actor.pose = "eat"
				await get_tree().create_timer(2.0).timeout
	game.actor.joy = 1.4
	game.actor.greet = 1.6
	game.actor.gaze = Vector2.ZERO
	if !fast:
		await get_tree().create_timer(.45).timeout
	ending = false
	drop()
	var last: bool = t.act != "" or all.all(func(o): return done.has(o.id))
	if last:
		game.fx.play("done")
		await game.act(t.act if t.act != "" else "vet")
	else:
		game.draw_ui()


func _draw() -> void:
	if !visible or !game.actor or game.s.is_empty():
		return
	if !held.is_empty():
		if held.model == "" and !auto:
			var tex := Look.icon(held.picture)
			draw_texture_rect(tex, Rect2(finger - Vector2(36, 36), Vector2(72, 72)), false)
		for i in held.spots.size():
			var at: Vector2 = game.camera.unproject_position(place_of(held.spots[i]))
			if i < spot_no:
				draw_texture_rect(Look.icon("u_check"), Rect2(at - Vector2(17, 17), Vector2(34, 34)), false)
				continue
			var r := 40.0 + 4 * sin(clock * 5)
			var mine: bool = i == spot_no
			draw_arc(at, r, 0, TAU, 40, Color(Look.RIM, .55), 11, true)
			draw_arc(at, r, 0, TAU, 40, Color(1, 1, 1, .95 if mine else .5), 6, true)
			if mine and held.seconds > 0 and time > 0:
				draw_arc(at, r, -PI / 2, -PI / 2 + TAU * minf(1, time / held.seconds), 40, Look.GOLD, 9, true)
			if mine and held.id == "stetho" and time > 0:
				beat(at + Vector2(0, -r - 34))
	for w: Dictionary in words:
		var age: float = clock - w.t
		var wide := Look.TITLE.get_string_size(w.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var p: Vector2 = w.at - Vector2(wide / 2 + 16, 14 * minf(1, age * 3) + 30)
		draw_style_box(Look.plate(Look.CREAM, 18), Rect2(p, Vector2(wide + 32, 44)))
		draw_string(Look.TITLE, p + Vector2(16, 30), w.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Look.INK)


# A heartbeat line that runs while the stethoscope rests on the chest.
func beat(at: Vector2) -> void:
	draw_style_box(Look.plate(Color("fff8e4"), 16), Rect2(at - Vector2(84, 26), Vector2(168, 52)))
	var line := PackedVector2Array()
	for i in 60:
		var x := i / 59.0
		var u := fposmod(x * 2.0 - clock * 1.6, 1.0)
		var y := 15.0 * exp(-pow((u - .5) * 26, 2)) - 8.0 * exp(-pow((u - .58) * 24, 2)) + 3.0 * exp(-pow((u - .3) * 14, 2))
		line.append(at + Vector2(-72 + 144 * x, 4 - y))
	draw_polyline(line, Color("e2504b"), 4, true)
