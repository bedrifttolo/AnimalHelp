extends Control
# Hands-on care. The player does every step with a finger: drag a tool from the card to the glowing ring.
# place: let go over the right place. hold: keep it still on the spot. any: look at each spot, in any order.
# rub: scrub every ring until it is done. search: sweep until it beeps fast. wrap: draw circles round the paw.
# A tap on a tool shows how. Daria can also do it, for anyone who finds dragging hard.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Kit = preload("res://views/village_kit.gd")
const TURNS = 2.5
# Which command a step ends with when all its tools are done.
const WHOLE = {4: "vet", 5: "dry", 8: "corner"}
var game: Node
var held: Dictionary = {}
var done: Dictionary = {}
var key := ""
var auto := false
# Seconds since something was last finished. Daria offers to help when it takes long.
var stuck := 0.0
var helper: Button
var clock := 0.0
var finger := Vector2.ZERO
var from := Vector2.ZERO
var tool := MeshInstance3D.new()
var words: Array = []
var ending := false
# How far each ring of the tool in hand has come, from 0 to 1.
var filled: Array = []
var strokes := {}
var buttons: Dictionary = {}
var demo: Dictionary = {}
var demo_at := 0.0
var quiet := 0.0
var angle := INF
var beep := 0.0
var tick := 0.0
var bandage: BoneAttachment3D


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	tool.visible = false
	tool.material_override = Kit.plain()
	game.room.add_child(tool)


func tr2(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func fast() -> bool:
	return game.reduced or DisplayServer.get_name() == "headless"


func bandaged() -> bool:
	var i := int(game.s.get("caseNo", 0))
	return i % 10 == 4 or i == 0


# id, picture, model, text, kind, spots, seconds, action when finished ("" = all of them finish together)
func tools() -> Array:
	var step := int(game.s.get("step", 15))
	match step:
		0:
			return [
				tool_of("sit", "u_hand", "", tr2("Sett deg ned", "Sit down"), "place", ["mat"], 0, "sit"),
				tool_of("rug", "t_rug", "t_rug", tr2("Legg ut et teppe", "Lay out a blanket"), "place", ["mat"], 0, "rug")
			]
		1:
			return [tool_of("blanket", "t_rug", "t_rug", tr2("Teppet i buret", "Blanket in the carrier"), "place", ["carrier"], 0, "blanket")]
		2:
			return [tool_of("scanner", "t_scanner", "t_scanner", tr2("Finn ID-brikken", "Find the ID chip"), "search", ["neck"], .9, "id")]
		3:
			return [tool_of("lens", "t_lens", "t_lens", tr2("Se på ører, munn og poter", "Check ears, mouth and paws"), "any", ["ear", "mouth", "fpL", "fpR"], .55, "exam")]
		4:
			var third := tool_of("brush", "t_brush", "t_brush", tr2("Børst pelsen", "Brush the coat"), "rub", ["back", "chest", "hpL"], .8, "")
			if bandaged():
				third = tool_of("bandage", "t_bandage", "t_bandage", tr2("Bandasjer poten", "Wrap the paw"), "wrap", ["fpL"], 1, "")
			return [
				tool_of("stetho", "t_stetho", "t_stetho", tr2("Lytt på hjertet", "Listen to the heart"), "hold", ["chest"], 1.7, ""),
				tool_of("thermo", "t_thermo", "t_thermo", tr2("Mål temperaturen", "Take the temperature"), "hold", ["ear"], 1.3, ""), third
			]
		5:
			var body := ["back", "chest", "neck", "ear"]
			return [
				tool_of("soap", "u_soap", "t_soap", tr2("Såpe", "Soap"), "rub", body, 1.0, ""),
				tool_of("shower", "u_water", "t_shower", tr2("Skyll", "Rinse"), "rub", body, .9, ""),
				tool_of("towel", "t_towel", "t_towel", tr2("Tørk", "Towel dry"), "rub", body, .8, "")
			]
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
		8:
			return [
				tool_of("ball", "t_ball", "t_ball", tr2("Ball", "Ball"), "place", ["toy0"], 0, ""),
				tool_of("rope", "g_rope", "g_rope", tr2("Tau", "Rope"), "place", ["toy1"], 0, ""),
				tool_of("mouse", "g_mouse", "g_mouse", tr2("Mus", "Mouse"), "place", ["toy2"], 0, "")
			]
	return []


func tool_of(id: String, picture: String, model: String, text: String, kind: String, spots: Array, seconds: float, action: String) -> Dictionary:
	return {"id": id, "picture": picture, "model": model, "text": text, "kind": kind, "spots": spots, "seconds": seconds, "act": action}


# The bath has an order: soap, water, towel. Everything else can be done as the player likes.
func waits(t: Dictionary) -> bool:
	var order := ["soap", "shower", "towel"]
	var i := order.find(t.id)
	return i > 0 and !done.has(order[i - 1])


func following() -> Dictionary:
	for t: Dictionary in tools():
		if !done.has(t.id) and !waits(t):
			return t
	return {}


func hint(t: Dictionary = {}) -> String:
	if t.is_empty():
		t = held if !held.is_empty() else following()
	if t.is_empty():
		return ""
	match t.kind:
		"place":
			return tr2("Dra den til ringen som lyser.", "Drag it to the glowing ring.")
		"hold":
			return tr2("Dra den til ringen og hold den i ro.", "Drag it to the ring and hold it still.")
		"any":
			return tr2("Dra den til hver ring og se nøye etter.", "Drag it to each ring and take a close look.")
		"search":
			return tr2("Sveip sakte over pelsen til den piper fort.", "Sweep slowly over the coat until it beeps fast.")
		"wrap":
			return tr2("Tegn ringer rundt poten med fingeren.", "Draw circles around the paw with your finger.")
	return {
		"soap": tr2("Gni inn såpe på alle ringene.", "Rub soap into every ring."),
		"shower": tr2("Dra dusjen over skummet til alt er borte.", "Move the shower over the foam until it is gone."),
		"towel": tr2("Gni over pelsen til den er tørr.", "Rub the coat until it is dry.")
	}.get(t.id, tr2("Stryk over alle ringene.", "Stroke over every ring."))


# Large picture buttons in the card.
func fill(row: HBoxContainer) -> void:
	var now := "%d.%d" % [int(game.s.get("caseNo", 0)), int(game.s.get("step", 0))]
	if key != now:
		key = now
		done.clear()
		strokes.clear()
		stuck = 0.0
		demo = {}
		quiet = 0.0
		drop()
	buttons.clear()
	for t: Dictionary in tools():
		var b := Button.new()
		row.add_child(b)
		b.custom_minimum_size = Vector2(120, 84)
		b.disabled = done.has(t.id) or waits(t)
		if waits(t):
			b.modulate = Color(1, 1, 1, .6)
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
		buttons[t.id] = b
	if following().is_empty():
		return
	# Nobody has to drag. This does the same with one tap.
	var help := Button.new()
	row.add_child(help)
	help.text = tr2("La Daria gjøre det", "Let Daria do it")
	help.add_theme_font_size_override("font_size", 16)
	Look.dress(help, Look.STONE, 18, 12, 4)
	help.size_flags_vertical = SIZE_SHRINK_CENTER
	help.pressed.connect(func(): assist(following()))
	help.visible = fast() or stuck > 18
	helper = help


func take(t: Dictionary) -> void:
	if ending or game.busy or done.has(t.id) or waits(t):
		return
	held = t
	demo = {}
	auto = false
	words.clear()
	# Resting a finger keeps the strokes and checked spots. A reading still needs a steady hold.
	filled = []
	if t.kind in ["rub", "wrap", "any"]:
		if !strokes.has(t.id):
			strokes[t.id] = []
		filled = strokes[t.id]
	if filled.is_empty():
		for spot in t.spots:
			filled.append(0.0)
	angle = INF
	beep = 0.0
	from = get_viewport().get_mouse_position()
	finger = from
	tool.visible = false
	if t.model != "":
		tool.mesh = Kit.mesh(t.model)
		tool.scale = Vector3.ONE * ({"t_rug": .75, "g_bowl": .5, "g_mash": .42, "g_rope": .5, "g_mouse": .42, "t_ball": .9, "t_bandage": .55}.get(t.model, .95))
		tool.global_position = under(finger)


# A tap without a drag shows how it is done. With calm movements on, a tap is enough.
func tapped(t: Dictionary) -> void:
	if ending or game.busy or done.has(t.id) or waits(t) or auto and !held.is_empty():
		return
	if fast():
		take(t)
		finish()
	elif held.is_empty() or finger.distance_to(from) < 16:
		drop()
		show_how(t)


func show_how(t: Dictionary) -> void:
	demo = t
	demo_at = clock


# Daria does it, with the same movements.
func assist(t: Dictionary) -> void:
	if t.is_empty() or ending or game.busy or !held.is_empty():
		return
	take(t)
	auto = true
	if t.model == "t_rug":
		game.room.blanket(false)
	tool.visible = t.model != ""
	if fast():
		finish()


func drop() -> void:
	held = {}
	auto = false
	tool.visible = false
	quiet = 0.0
	game.room.blanket(true)
	for k: String in game.care_room.drops:
		game.care_room.drops[k].emitting = false


func _input(e: InputEvent) -> void:
	if held.is_empty() or auto or ending or !visible:
		return
	if e is InputEventMouseMotion:
		var before := finger
		finger = e.position
		if finger.distance_to(from) > 12:
			tool.visible = held.model != ""
			if held.model == "t_rug":
				game.room.blanket(false)
		if held.kind == "rub":
			scrub(finger, finger.distance_to(before))
		elif held.kind == "wrap":
			circle(finger)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and !e.pressed:
		finger = e.position
		if finger.distance_to(from) < 16:
			return
		if held.kind == "place" and finger.distance_to(target()) < (78 if held.model == "t_rug" else 98):
			finish()
		else:
			drop()


func place_of(what: String, kind := "") -> Vector3:
	if kind == "":
		kind = held.kind
	return game.room.drop_at(what) if kind == "place" else game.actor.spot(what)


func on_screen(what: String, kind := "") -> Vector2:
	return game.camera.unproject_position(place_of(what, kind))


# The first ring that is not finished.
func now_at() -> int:
	for i in filled.size():
		if filled[i] < 1:
			return i
	return maxi(0, held.spots.size() - 1)


func target() -> Vector2:
	return on_screen(held.spots[now_at()])


# The unfinished ring closest to the finger, or -1.
func closest(at: Vector2, reach: float) -> int:
	var best := -1
	for i in held.spots.size():
		if filled[i] < 1:
			var far := on_screen(held.spots[i]).distance_to(at)
			if far < reach:
				reach = far
				best = i
	return best


func scrub(at: Vector2, way: float) -> void:
	var i := closest(at, 88)
	if i < 0 or way <= 0:
		return
	var before: float = share()
	filled[i] = minf(1, filled[i] + minf(way, 60) / (420.0 * held.seconds))
	groom(share())
	if int(before * 12) != int(share() * 12):
		game.fx.play({"soap": "splash", "shower": "splash", "towel": "brush", "brush": "brush"}.get(held.id, "leaf"))
	var look := {"soap": ["bubbles", Color(.95, .99, 1, .9)], "shower": ["water", Color(.62, .87, .97, .85)]}
	if look.has(held.id):
		game.care_room.spray(look[held.id][0], tool.global_position, look[held.id][1])
	if filled[i] >= 1:
		note(held.spots[i], on_screen(held.spots[i]), share() >= 1)


func share() -> float:
	var sum := 0.0
	for f: float in filled:
		sum += f
	return sum / maxi(1, filled.size())


# What the coat looks like while it is washed: mud goes with the soap and water, and the towel dries it.
func groom(u: float) -> void:
	for pet: Node3D in [game.actor, game.twin]:
		if !pet.visible:
			continue
		match held.id if !held.is_empty() else "":
			"soap":
				pet.state.foam = u * .95
				pet.state.wet = maxf(.45, u * .8)
				pet.state.dirt = 1 - u * .5
			"shower":
				pet.state.foam = .95 * (1 - u)
				pet.state.wet = .8 + u * .2
				pet.state.dirt = .5 * (1 - u)
			"towel":
				pet.state.foam = 0.0
				pet.state.wet = 1 - u
				pet.state.dirt = 0.0
			_:
				return
		pet.paint()


# How the animal looks between the tools of the bath, whenever the scene is drawn again.
func coat_now(pet: Node3D, step: int) -> void:
	pet.state.foam = 0.0
	if step < 5:
		pet.state.wet = .85 if step < 2 else .45
	elif step == 5:
		var mine := key == "%d.%d" % [int(game.s.get("caseNo", 0)), step]
		var soaped := mine and done.has("soap")
		var rinsed := mine and done.has("shower")
		pet.state.foam = .95 if soaped and !rinsed else 0.0
		pet.state.dirt = 0.0 if rinsed else .5 if soaped else 1.0
		pet.state.wet = (0.0 if done.has("towel") else 1.0) if rinsed else .8 if soaped else .45
	else:
		pet.state.wet = 0.0


# Round and round the paw. Either way is fine, as long as it goes on.
func circle(at: Vector2) -> void:
	var middle := on_screen(held.spots[0])
	var way := at - middle
	if way.length() < 14 or way.length() > 190:
		angle = INF
		return
	if angle != INF:
		var more := absf(angle_difference(angle, way.angle()))
		if more < 1.6:
			wind(more)
	angle = way.angle()


func wind(more: float) -> void:
	var before: float = filled[0]
	filled[0] = minf(1, before + more / (TAU * TURNS))
	bind_paw(filled[0])
	if int(before * TURNS * 2) != int(filled[0] * TURNS * 2):
		game.fx.play("leaf")


# The bandage grows round by round, and stays on for the rest of the story.
func bind_paw(u: float) -> void:
	if !game.actor.bones:
		return
	if !is_instance_valid(bandage) or bandage.get_parent() != game.actor.bones:
		if is_instance_valid(bandage):
			bandage.queue_free()
		bandage = BoneAttachment3D.new()
		game.actor.bones.add_child(bandage)
		bandage.bone_name = game.actor.bones.get_bone_name(game.actor.ids.fpL)
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color("fff7ee")
		paint.roughness = 1
		for i in 4:
			var ring := MeshInstance3D.new()
			var shape := TorusMesh.new()
			shape.inner_radius = .030
			shape.outer_radius = .086 - i * .003
			shape.rings = 20
			shape.ring_segments = 8
			ring.mesh = shape
			ring.scale.y = 1.25
			ring.material_override = paint
			ring.position = Vector3(0, .022 + i * .027, -.012)
			ring.rotation = Vector3(.14 * (1 if i % 2 else -1), 0, .1)
			ring.layers = game.actor.skins[0].layers
			bandage.add_child(ring)
	bandage.visible = u > 0
	for i in bandage.get_child_count():
		bandage.get_child(i).visible = u * 4 > i + .25


# On from the vet's table to the farewell.
func keep_bandage(step: int) -> void:
	var on: bool = bandaged() and game.menu == "" and (step == 4 and done.has("bandage") or step > 4 and step < 14)
	if on:
		bind_paw(1)
	elif is_instance_valid(bandage) and (held.is_empty() or held.id != "bandage"):
		bandage.visible = false


# The finger, at the depth of the animal.
func under(at: Vector2) -> Vector3:
	var cam: Camera3D = game.camera
	var middle: Vector3 = place_of(held.spots[0])
	var depth: float = (middle - cam.global_position).dot(-cam.global_basis.z)
	return cam.project_position(at, maxf(1, depth - .3))


func _process(dt: float) -> void:
	clock += dt
	words = words.filter(func(w): return clock - w.t < w.life and w.step == key)
	if !visible:
		return
	stuck += dt
	if stuck > 18 and is_instance_valid(helper) and !helper.visible and held.is_empty():
		helper.visible = true
	if !held.is_empty() and !ending:
		work(dt)
	elif demo.is_empty() and !ending and !game.busy and !buttons.is_empty() and !fast():
		# Nothing for a while: the hand shows the next thing to do.
		quiet += dt
		if quiet > (1.6 if int(game.s.get("caseNo", 0)) == 0 else 6.0):
			quiet = -5.0
			var t := following()
			if !t.is_empty():
				show_how(t)
	if !demo.is_empty() and clock - demo_at > 3.4:
		demo = {}
	queue_redraw()


func work(dt: float) -> void:
	var i := now_at()
	if !auto and held.kind in ["any", "rub"]:
		var near_one := closest(finger, 90)
		i = near_one if near_one >= 0 else i
	var goal := place_of(held.spots[i])
	var cam: Camera3D = game.camera
	var toward: Vector3 = (cam.global_position - goal).normalized()
	var at := under(finger)
	var near := auto or finger.distance_to(on_screen(held.spots[i])) < (58 if held.kind == "search" else 85)
	match held.kind:
		"hold", "any":
			if near:
				at = goal + toward * .16 + cam.global_basis.x * .05
		"search":
			if auto:
				at = goal + toward * .16
		"rub":
			if auto:
				at = goal + toward * .2 + cam.global_basis.x * sin(clock * 9) * .12 + Vector3(0, .05 * sin(clock * 4), 0)
				scrub(on_screen(held.spots[i]), 760 * dt)
		"wrap":
			if auto:
				at = goal + toward * .12 + (cam.global_basis.x * cos(clock * 7) + cam.global_basis.y * sin(clock * 7)) * .14
				wind(dt * 7)
		"place":
			if auto:
				at = goal + Vector3(0, .25, 0)
	tool.global_position = tool.global_position.lerp(at, 1 - exp(-dt * (9.0 if auto else 26.0)))
	if held.kind != "place":
		if tool.global_position.distance_to(goal) > .05:
			tool.look_at(goal, Vector3.UP, true)
	else:
		tool.rotation = Vector3(0, .3, 0)
	game.actor.gaze = Vector2(clampf((tool.global_position - game.actor.global_position).x * .3, -.4, .4), 0)
	if held.kind == "place":
		if auto and tool.global_position.distance_to(at) < .06:
			finish()
		return
	if held.kind == "search":
		seek(dt, on_screen(held.spots[0]).distance_to(game.camera.unproject_position(tool.global_position) if auto else finger))
	if held.kind in ["hold", "any", "search"]:
		if near and tool.global_position.distance_to(at) < .14:
			filled[i] = minf(1, filled[i] + dt / held.seconds)
			if held.id == "stetho" and clock - tick > .62:
				tick = clock
				game.fx.play("leaf")
			if filled[i] >= 1:
				note(held.spots[i], on_screen(held.spots[i]))
		elif held.kind != "any":
			filled[i] = maxf(0, filled[i] - dt)
	if filled.all(func(f): return f >= 1):
		finish()


# Warmer and colder: the closer, the quicker it beeps.
func seek(dt: float, far: float) -> void:
	beep -= dt
	if beep <= 0 and far < 420:
		beep = lerpf(.12, .8, clampf(far / 360.0, 0, 1))
		tick = clock
		game.fx.play("leaf" if far > 58 else "pop")


# What the tool found, in a small bubble.
func note(what: String, at: Vector2, last := true) -> void:
	var text := ""
	match held.id:
		"stetho":
			text = tr2("%d slag i minuttet", "%d beats a minute") % (150 + int(game.s.caseNo) * 7 % 40 if game.actor.feline else 92 + int(game.s.caseNo) * 5 % 30)
		"thermo":
			text = ("38.%d °C" if Lang.code == "en" else "38,%d °C") % (3 + int(game.s.caseNo) % 5)
		"scanner":
			text = tr2("Brikken er funnet!", "Found the chip!")
		"lens":
			text = {"ear": tr2("Fine ører", "Clean ears"), "mouth": tr2("Fine tenner", "Healthy teeth")}.get(what, tr2("Poten er sjekket", "Paw checked"))
		"bandage":
			text = tr2("Godt støttet", "Nicely wrapped")
		"brush", "towel":
			text = tr2("Så mykt!", "So soft!") if last else ""
		"soap":
			text = tr2("Så mye skum!", "So much foam!") if last else ""
		"shower":
			text = tr2("Skinnende ren!", "Sparkling clean!") if last else ""
	if text != "":
		words = words.filter(func(w): return w.at.distance_to(at - Vector2(0, 60)) > 190)
		words.append({"text": text, "at": at - Vector2(0, 60), "t": clock, "life": 1.7, "step": key})
	game.fx.burst(at, Look.GOLD, 8)
	game.fx.play("coin" if held.id == "scanner" else "pop")
	game.actor.joy = maxf(game.actor.joy, .6)


func finish() -> void:
	var t := held
	done[t.id] = true
	ending = true
	stuck = 0.0
	if t.id == "bandage":
		bind_paw(1)
		if !fast():
			note("fpL", on_screen("fpL"))
	groom(1.0)
	if t.kind == "place":
		game.fx.play("pop")
		if t.model != "":
			tool.visible = true
			tool.global_position = place_of(t.spots[0])
			if t.id in ["bowl", "meal"] and !fast():
				game.actor.pose = "eat"
				game.fx.play("crunch")
				await get_tree().create_timer(2.0).timeout
			elif t.id == "blanket" and !fast():
				# In the puppy goes, on its own four paws. Only then does the scene change.
				game.room.blanket(true, "carrier")
				tool.visible = false
				await game.room.walk_in()
	game.actor.joy = 1.4
	game.actor.greet = 1.6
	game.actor.gaze = Vector2.ZERO
	if t.id == "towel" and !fast():
		game.actor.pose = "shake"
		await get_tree().create_timer(1.1).timeout
	if !fast():
		await get_tree().create_timer(.45).timeout
	ending = false
	var all := tools()
	var last: bool = t.act != "" or all.all(func(o): return done.has(o.id))
	if last:
		held = {}
		auto = false
		game.fx.play("done")
		await game.act(t.act if t.act != "" else WHOLE[int(game.s.step)])
		drop()
	else:
		drop()
		game.draw_ui()


func ring(at: Vector2, u: float, mine: bool, wide := 40.0) -> void:
	var r := wide + (4 * sin(clock * 5) if mine else 0.0)
	draw_circle(at, r, Color(1, .93, .55, .16 if mine else .06))
	draw_arc(at, r, 0, TAU, 40, Color(Look.RIM, .55), 11, true)
	draw_arc(at, r, 0, TAU, 40, Color(1, 1, 1, .95 if mine else .55), 6, true)
	if u > 0:
		draw_arc(at, r, -PI / 2, -PI / 2 + TAU * minf(1, u), 40, Look.GOLD, 9, true)


func _draw() -> void:
	if !visible or !game.actor or game.s.is_empty():
		return
	if !held.is_empty():
		if held.model == "" and !auto and finger.distance_to(from) > 12:
			draw_texture_rect(Look.icon(held.picture), Rect2(finger - Vector2(36, 36), Vector2(72, 72)), false)
		if !ending:
			guides()
	elif !demo.is_empty() and game.drag_hints:
		hand()
	for w: Dictionary in words:
		var age: float = clock - w.t
		var wide := Look.TITLE.get_string_size(w.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var p: Vector2 = w.at - Vector2(wide / 2 + 16, 14 * minf(1, age * 3) + 30)
		p.x = clampf(p.x, 12, size.x - wide - 44)
		draw_style_box(Look.plate(Look.CREAM, 18), Rect2(p, Vector2(wide + 32, 44)))
		draw_string(Look.TITLE, p + Vector2(16, 30), w.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Look.INK)


# Rings, a dotted circle or the signal waves, depending on what the hand should do.
func guides() -> void:
	if held.kind == "search":
		var at := game.camera.unproject_position(tool.global_position) as Vector2 if auto else finger
		var warm := 1 - clampf(on_screen(held.spots[0]).distance_to(at) / 360.0, 0, 1)
		var age := clampf((clock - tick) / .5, 0, 1)
		for i in 3:
			draw_arc(at, 34 + i * 18 + age * 16, 0, TAU, 40, Color(Color("8fd0f0").lerp(Look.GOLD, warm), (1 - age) * (.95 - i * .22)), 6, true)
		var bar := Rect2(at + Vector2(-60, -104), Vector2(120, 20))
		draw_style_box(Look.plate(Look.CREAM, 10), bar.grow(5))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * maxf(warm * .85, filled[0]), bar.size.y)), Color("8fd0f0").lerp(Look.GOLD, warm))
		return
	if held.kind == "wrap":
		var at := on_screen(held.spots[0])
		for i in 20:
			var a := i * TAU / 20 + clock * 1.6
			draw_circle(at + Vector2(cos(a), sin(a)) * 66, 5.5, Color(1, 1, 1, .25 + .75 * i / 20.0))
		draw_arc(at, 88, -PI / 2, -PI / 2 + TAU * filled[0], 48, Look.GOLD, 10, true)
		return
	var next := now_at()
	var wide := 40.0
	for i in held.spots.size():
		for j in i:
			wide = minf(wide, on_screen(held.spots[i]).distance_to(on_screen(held.spots[j])) * .52)
	for i in held.spots.size():
		var at := on_screen(held.spots[i])
		if filled[i] >= 1:
			draw_texture_rect(Look.icon("u_check"), Rect2(at - Vector2(17, 17), Vector2(34, 34)), false)
			continue
		ring(at, filled[i], i == next or held.kind in ["any", "rub"], maxf(wide, 20))
		if held.id == "stetho" and filled[i] > 0:
			beat(at + Vector2(0, -74))


# A hand that takes the tool from the card and does the movement once.
func hand() -> void:
	if !buttons.has(demo.id) or !is_instance_valid(buttons[demo.id]):
		return
	var start: Vector2 = buttons[demo.id].get_global_rect().get_center()
	var goal := on_screen(demo.spots[0], demo.kind)
	var u := clock - demo_at
	var at := start.lerp(goal, smoothstep(.35, 1.45, u))
	if u > 1.45:
		match demo.kind:
			"rub":
				at = goal + Vector2(sin((u - 1.45) * 9) * 44, sin((u - 1.45) * 4) * 12)
			"wrap":
				at = goal + Vector2(cos((u - 1.45) * 6), sin((u - 1.45) * 6)) * 66
			"search":
				at = goal + Vector2(sin((u - 1.45) * 2.4) * 110, -8)
	var see := smoothstep(0, .25, u) * (1 - smoothstep(3.0, 3.4, u))
	if demo.kind != "search":
		for i in demo.spots.size():
			ring(on_screen(demo.spots[i], demo.kind), 0, i == 0)
	draw_texture_rect(Look.icon(demo.picture), Rect2(at - Vector2(34, 40), Vector2(68, 68)), false, Color(1, 1, 1, see * .95))
	draw_texture_rect(Look.icon("u_hand"), Rect2(at + Vector2(-4, 4), Vector2(66, 66)), false, Color(1, 1, 1, see))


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
