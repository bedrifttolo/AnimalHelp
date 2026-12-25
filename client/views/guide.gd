extends Control
# Daria shows a new player around: she talks, the camera flies there, a light falls on the thing to tap, and the
# player does it. Three free things are chosen and placed on the way. The server remembers how far they came.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Person = preload("res://views/person.gd")
const Animal = preload("res://views/animal.gd")
const Kit = preload("res://views/village_kit.gd")
const Ground = preload("res://domain/ground.gd")
const KITS = {"home": ["doghouse", "cathouse", "doghouse2"], "play": ["seesaw", "dogpool", "ballpit"], "green": ["bubblegum", "lilactree", "mintmaple"]}
# id, what Daria says (nb, en), what to do (nb, en). An empty task means the step is only told.
const STOPS = [
	["hello", "Hei, jeg heter Daria! Jeg er dyrlegen her på øya. Skal vi gjøre klart til den første gjesten vår?", "Hi, I’m Daria, the island vet. Shall we get ready for our first guest?", "", ""],
	["kit:home", "Vi trenger en lun soveplass. Hvilken liker du best? Jeg spanderer!", "Let’s pick a cosy spot to sleep. This one’s on me!", "Dra på plass og trykk på haken", "Drag into place and tap the tick"],
	["raise", "Alt vi setter opp, må bygges først. Klokka viser hvor lenge det er igjen. Det du får av meg, kan du gjøre ferdig gratis med lynet!", "Everything we put up has to be built first. The clock shows how long is left. Anything I give you, you can finish for free with the lightning!", "Trykk på byggeplassen og så på lynet", "Tap the building site, then the lightning"],
	["intake", "Hørte du det? Det er visst noen på brygga. Kom, så ser vi hvem det er!", "Did you hear that? Someone’s down at the pier. Let’s go say hello!", "Trykk på dyret på brygga", "Tap the animal on the pier"],
	["fill", "Jeg har med tørrfôr. Fyll opp skåla, så kan dyrene ta seg en matbit mens du er borte.", "I brought some kibble. Fill the bowl so the animals can help themselves while you’re away.", "Trykk på skåla og dra fôret bort til den", "Tap the bowl and drag the kibble to it"],
	["wash", "Se på de potene! Her trengs det et bad. Bruk fingeren: først såpe, så vann, så håndkleet.", "Look at those muddy paws! Time for a bath. Use your finger: soap first, then water, then the towel.", "Dra såpen til dyret og gni", "Drag the soap onto the animal and rub"],
	["cuddle", "Så fin! Nå er det bare én ting som mangler, og det er litt kos. Stryk rolig over pelsen.", "So handsome! Only one thing is missing now, and that’s a cuddle. Stroke the coat gently.", "Velg kos og stryk over pelsen", "Choose cuddle and stroke the coat"],
	["kit:play", "Hva skal vi finne på ute i hagen? Velg en leke i gave fra meg.", "What shall we do out in the yard? Pick something to play on. It’s a gift from me.", "Dra på plass og trykk på haken", "Drag into place and tap the tick"],
	["romp", "Dyr vil leke, og de vil leke med deg! Kast ballen, eller la leken løpe over gulvet.", "Animals love to play, and they want to play with you! Throw the ball, or let the toy run along the floor.", "Lek med en leke, helt til hjertene flyr", "Play with a toy until the hearts fly"],
	["reap", "Gulrøttene er klare! Dra sigden over bedene for å høste dem.", "The carrots are ready! Sweep the sickle across the beds to harvest them.", "Høst gulrøttene", "Pick the carrots"],
	["sow", "Tomme bed er litt triste. Dra frø over dem, så vokser det nytt mens vi gjør andre ting.", "Empty beds look a bit sad. Drag seeds over them, and something new grows while we do other things.", "Så i bedene", "Sow the beds"],
	["make", "To gulrøtter gir én porsjon gulrotmos. Dra mosen til gryta på fôrkjøkkenet.", "Two carrots make one serving of carrot mash. Drag the mash to the pot in the feed kitchen.", "Trykk på kjøkkenet og lag mos", "Tap the kitchen and make mash"],
	["take", "Det putrer! Vil du ikke vente, gjør lynet det ferdig. Akkurat nå er det gratis.", "It’s bubbling! If you’d rather not wait, the lightning finishes it. Right now it’s free.", "Gjør mosen ferdig og hent den", "Finish the mash and collect it"],
	["parcel", "På tavla ser du hva fosterhjemmene trenger. De ønsker seg akkurat det vi har laget. Send pakken!", "The foster families leave notes here. They want exactly what we just made. Send the parcel!", "Åpne tavla og send en pakke", "Open the board and send a parcel"],
	["house", "Begynner det å bli trangt? Bygg ut hovedhuset, så får du plass til flere dyr og mer på lageret.", "Running out of room? Upgrade the main house for more storage and extra beds for new arrivals.", "", ""],
	["family", "Snart kommer det familier. Les om hvem de er, og se hvor godt de passer. Noen gir ekstra mye, men passer dårlig. Det er du som velger!", "Families will visit soon. Read about who they are and see how well they match. Some offer a lot but aren’t a good fit. The choice is yours!", "", ""],
	["kit:green", "Her hadde det vært fint med litt skygge. Velg et tre! Du kan flytte det senere.", "A little shade would be lovely here. Pick a tree! You can always move it later.", "Dra på plass og trykk på haken", "Drag into place and tap the tick"],
	["goals", "Er du i tvil om hva du skal gjøre? Se øverst til venstre. Der ligger det alltid et mål, og det viser deg veien.", "Not sure what to do next? Look at the top left. There is always a goal there, and it shows you the way.", "", ""],
	["me", "Nå er det din tur! Velg hvordan du vil se ut når du går rundt på øya.", "Your turn! Pick a look for your walks around the island.", "Lag figuren din", "Make your character"],
	["name", "Hva skal vi kalle deg? Vennene dine kan bruke navnet for å finne deg.", "What should we call you? Your friends can use this name to find you.", "Velg navnet ditt", "Choose your name"]
]
var game: Node
var veil := ColorRect.new()
var box := PanelContainer.new()
var speech: Label
var next := Button.new()
var leave := Button.new()
var choices := HBoxContainer.new()
var task := PanelContainer.new()
var task_text: Label
var view: SubViewport
var stage := TextureRect.new()
var ada: Node3D
var pup: Node3D
var talking := true
var shown := -1
var typed := 0.0
var clock := 0.0
var quiet := 0.0
var flown := false
var praise := 0.0
var dressed := false
var ended := 0
var skipped := false
var known := {}
var light := Vector2.ZERO
var radius := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	add_child(veil)
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	veil.material = ShaderMaterial.new()
	veil.material.shader = preload("res://shaders/spot.gdshader")
	veil.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			onward()
	)
	add_child(stage)
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	stage.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stage.size = Vector2(400, 500)
	add_child(box)
	box.add_theme_stylebox_override("panel", Look.window())
	box.mouse_filter = MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_child(v)
	speech = Look.words(v, "", 22)
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.custom_minimum_size = Vector2(500, 92)
	v.add_child(choices)
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	choices.add_theme_constant_override("separation", 14)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(foot)
	foot.add_child(next)
	next.custom_minimum_size = Vector2(150, 54)
	next.add_theme_font_size_override("font_size", 22)
	Look.dress(next, Look.GREEN)
	next.pressed.connect(onward)
	add_child(leave)
	leave.add_theme_font_size_override("font_size", 16)
	Look.dress(leave, Color("fff4d8"), 14, 12, 3)
	leave.pressed.connect(skip)
	add_child(task)
	task.add_theme_stylebox_override("panel", Look.plate(Color("fff8e4"), 24, 22, 10))
	task.mouse_filter = MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.mouse_filter = MOUSE_FILTER_IGNORE
	task.add_child(h)
	Look.picture(h, "u_paw", 32)
	task_text = Look.words(h, "", 23)


# Daria and a puppy in a small room of their own, seen from the front.
func dress_stage() -> void:
	if ada:
		return
	view = SubViewport.new()
	add_child(view)
	view.size = Vector2i(640, 800)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	var camera := Camera3D.new()
	view.add_child(camera)
	var sun: DirectionalLight3D = Kit.light(view, camera)
	sun.rotation_degrees = Vector3(-38, -30, 0)
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	camera.fov = 28
	camera.position = Vector3(.10, 1.26, 3.05)
	camera.look_at(Vector3(.10, 1.06, 0))
	ada = Person.new()
	view.add_child(ada)
	ada.setup("ada")
	ada.rotation.y = .22
	stage.texture = view.get_texture()


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func at_stop() -> int:
	return int(game.s.get("guide", 99)) if int(game.s.get("tour", 99)) < 99 else 99


func on() -> bool:
	return !game.hush and !game.offline and at_stop() < STOPS.size() and int(game.s.get("step", 0)) >= 14 and game.menu not in ["visit", "album", "counting"]


func stat(k: String) -> int:
	return int(game.s.get("farm", {}).get("stats", {}).get(k, 0))


# Has this been done since Daria asked for it? What happened before does not count.
func since(k: String) -> bool:
	return stat(k) > int(known.get(k, 0))


# Building sites that can be finished for nothing.
func open_site() -> Dictionary:
	for j: Dictionary in game.s.get("sites", []):
		if int(j.free) == 1 and int(j.end) > game.api.now():
			return j
	return {}


# Has the player done what this stop is about?
func guide_pet() -> Dictionary:
	var all: Array = game.s.get("residents", []).filter(func(c): return !c.get("partner", false) and c.has("life"))
	for c: Dictionary in all:
		if int(c.caseNo) == int(game.s.get("guidePet", -1)):
			return c
	return {} if all.is_empty() else all.back()


func needs_bath() -> bool:
	return float(guide_pet().get("life", {}).get("coat", 100)) < 52


func done(id: String) -> bool:
	match id.get_slice(":", 0):
		"kit":
			return game.s.get("kit", {}).has(id.get_slice(":", 1))
		"intake":
			return int(game.s.caseNo) > 0 and int(game.s.step) == 15 and !game.s.get("residents", []).is_empty()
		"fill":
			return stat("fill") > 0
		"wash":
			var life: Dictionary = guide_pet().get("life", {})
			return life.is_empty() or !needs_bath() and (since("groom:bath") or since("groom:comb") or int(life.get("combed", 0)) + 14400 > game.api.now())
		"raise":
			return open_site().is_empty()
		"cuddle":
			return guide_pet().get("wish", {}).get("k", "") != "cuddle" or since("care")
		"romp":
			return guide_pet().is_empty() or since("groom:play") or since("groom:romp") or since("care")
		"sow":
			return since("sow") or game.s.farm.beds.all(func(b): return b is Dictionary)
		"take":
			return since("take") or game.s.farm.posts.get("pot", {}).get("q", []).is_empty()
		"parcel":
			return since("ticket")
		"reap":
			return stat("reap") > 0 or stat("reap:carrot") > 0
		"make":
			return game.s.farm.store.get("mash", 0) > 0 or game.s.farm.posts.get("pot", {}).get("q", []).any(func(j): return j.g == "mash")
		"me":
			return game.s.has("me") or dressed
		"name":
			return game.s.get("user", "") != "" or skipped
	return true


func place(key: String) -> Vector3:
	return Ground.middle(Ground.info(game.ground_of(game.s), key))


# Where to look on the map for each stop.
func spot(id: String) -> Vector3:
	match id:
		"hello":
			return Vector3(0, .2, 1)
		"intake":
			return Vector3(0, .4, 9)
		"fill":
			return place("w_dish0")
		"wash":
			return game.residents.find(int(guide_pet().caseNo)) if !guide_pet().is_empty() else Vector3(0, .2, 4)
		"reap":
			return place("f0")
		"raise":
			var j := open_site()
			if !j.is_empty():
				return Vector3(float(j.x) + 1, .2, float(j.z) + 1)
		"sow":
			return place("f0")
		"make", "take":
			return place("w_pot")
		"parcel":
			return place("w_orders")
		"cuddle", "romp":
			return spot("wash")
		"house":
			return place("h0")
	return Vector3(0, .2, 4)


func refresh() -> void:
	var was := visible
	visible = on() and (game.village.visible or game.menu in ["name", "me"])
	if !visible:
		return
	dress_stage()
	var n := at_stop()
	if n != shown or !was:
		var fresh := n != shown
		shown = n
		if fresh:
			talking = true
			typed = 0.0
			flown = false
			known = game.s.get("farm", {}).get("stats", {}).duplicate()
	var stop: Array = STOPS[n]
	if stop[0] == "intake" and done("intake"):
		talking = false
	if talking and !flown and game.menu == "":
		flown = true
		game.trays.close()
		# The very first look sweeps in from high above.
		if stop[0] == "hello":
			game.focus = Vector3(0, .2, -4)
			game.zoom = 30.0
			game.set_view()
		game.glide_to(spot(stop[0]) + Vector3(0, .2, 1.2), 15.0 if stop[0] in ["hello", "house"] else 10.5, 1.6 if stop[0] == "hello" else .8)
		ada.wave = 2.6 if stop[0] == "hello" else 0.0
		ada.pose = "stand" if stop[0] == "hello" else "point" if stop[0] in ["raise", "intake", "fill", "reap", "sow", "make", "take", "parcel", "house", "goals"] else "hips"
	speech.text = words(stop[1], stop[2])
	next.text = words("Kom igjen!", "Let's go!") if n == 0 else words("Den er grei", "Got it") if stop[3] != "" else words("Neste", "Next")
	leave.text = "%s   %d / %d" % [words("Hopp over", "Skip"), n + 1, STOPS.size()]
	task_text.text = words(stop[3], stop[4])
	if stop[0] == "intake":
		if done("intake"):
			task_text.text = words("Velkommen til tunet!", "Welcome to the yard!")
		elif game.menu == "arrivals":
			task_text.text = words("Velg Ta imot", "Choose Welcome")
		elif int(game.s.get("pier", {}).get("n", 1)) == 0:
			task_text.text = words("Neste dyr er på vei", "The next animal is on the way")
	if stop[0] == "wash" and !needs_bath():
		speech.text = words("Pelsen er allerede ren! Nå kan du gre den forsiktig med kammen.", "The coat is already clean! Gently comb it to smooth out the tangles.")
		task_text.text = words("Dra kammen over pelsen", "Drag the comb across the coat")
	if stop[0] == "family":
		speech.text = words("Les om familiene, sammenlign treff og be om mer. Du kan også adoptere selv i stellerommet. Da bor dyret hos deg for alltid.", "Compare families and ask for more. You can also adopt in the care room. Your pets stay with you forever.")
	for c in choices.get_children():
		choices.remove_child(c)
		c.queue_free()
	var kit: bool = stop[0].begins_with("kit:")
	next.visible = !kit
	choices.visible = kit
	if kit:
		for k: String in KITS[stop[0].substr(4)]:
			offer(k, stop[0].substr(4))
	layout()


func offer(k: String, slot: String) -> void:
	var it: Dictionary = Ground.Data.CATALOG[k]
	var b := Button.new()
	choices.add_child(b)
	b.custom_minimum_size = Vector2(150, 164)
	Look.dress(b, Color("fffaf0"), 18, 6, 4)
	Look.picture(b, k, 94).position = Vector2(28, 8)
	var l := Look.words(b, Lang.of(it), 16)
	l.position = Vector2(4, 104)
	l.size = Vector2(142, 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var free := Look.words(b, words("GRATIS", "FREE"), 20, Color("8fe04f"), true)
	free.position = Vector2(4, 125)
	free.size = Vector2(142, 26)
	free.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.pressed.connect(func():
		talking = false
		game.act("gift:%s:%s" % [slot, k])
	)


func onward() -> void:
	if !visible or !talking:
		return
	var stop: Array = STOPS[at_stop()]
	if typed < speech.text.length():
		typed = 9999.0
		return
	if stop[0].begins_with("kit:"):
		return
	game.fx.play("pop")
	if stop[3] == "" or stop[0] in ["wash", "cuddle", "romp"] and done(stop[0]):
		advance()
		return
	talking = false
	match stop[0]:
		"parcel":
			game.act("orders")
		"raise":
			var j := open_site()
			if !j.is_empty():
				game.trays.open("site:%d:%d" % [int(j.x), int(j.z)])
		"cuddle":
			game.salon(int(guide_pet().caseNo), "health")
		"romp":
			game.salon(int(guide_pet().caseNo), "play")
		"name", "me":
			game.act(stop[0])
		"wash":
			game.salon(int(guide_pet().caseNo), "bath")
	layout()


func skip() -> void:
	game.act("leave_tour")


func advance() -> void:
	var n := at_stop() + 1
	if n >= STOPS.size():
		ended = game.api.now()
		game.fx.play("level")
		for i in 5:
			game.fx.burst(Vector2(size.x * (.15 + .175 * i), size.y * .4), [Look.GOLD, Look.TEAL, Look.RED, Look.GREEN, Look.PLUM][i], 26)
	game.work_on("guide:%d" % n, size / 2)


func layout() -> void:
	var edge: Rect2 = game.edge
	var calm: bool = game.menu == "" and !game.trays.visible
	veil.visible = talking and calm
	stage.visible = veil.visible
	box.visible = veil.visible
	leave.visible = veil.visible
	task.visible = !talking and STOPS[at_stop()][3] != "" and calm
	box.reset_size()
	stage.position = Vector2(edge.position.x - 8, size.y - stage.size.y + 26)
	box.position = Vector2(minf(stage.position.x + 336, size.x - box.size.x - 16), size.y - box.size.y - 28 - edge.size.y)
	leave.reset_size()
	leave.position = Vector2((size.x - leave.size.x) / 2, 16 + edge.position.y)
	task.reset_size()
	task.position = Vector2((size.x - task.size.x) / 2, 74 + edge.position.y)


func _process(dt: float) -> void:
	if !visible:
		if game and !game.s.is_empty() and on() and game.village.visible:
			refresh()
		return
	if !on() or !(game.village.visible or game.menu == "name"):
		visible = false
		return
	clock += dt
	if talking or game.menu != "" or game.trays.visible or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		quiet = 0.0
	else:
		quiet += dt
	var stop: Array = STOPS[at_stop()]
	if at_stop() != shown:
		refresh()
	layout()
	if ada:
		ada.speaking = talking and typed < speech.text.length() and !ada.reduced
	if talking:
		typed += dt * 62
		speech.visible_characters = int(typed)
		if ada:
			ada.nod = .2 if typed < speech.text.length() and int(clock * 1.2) % 3 == 0 else 0.0
	elif done(stop[0]) and !game.sending and game.menu == "" and !game.trays.visible:
		# A moment to enjoy it before Daria goes on.
		praise += dt
		if praise > .9:
			praise = 0.0
			game.fx.play("goal")
			advance()
	elif !game.sending and stop[0].begins_with("kit:") and game.menu == "" and praise == 0.0 and !done(stop[0]):
		# The placing was cancelled: choose again.
		talking = true
	# The light and the hand follow the thing on the map.
	var show_at: bool = stop[0] not in ["hello", "name", "family", "goals"] and !stop[0].begins_with("kit:")
	var to: Vector2 = game.camera.unproject_position(spot(stop[0]) + Vector3(0, .8, 0)) if show_at else size / 2
	light = to
	radius = lerpf(radius, 92.0 if show_at else 0.0, 1 - exp(-dt * 6))
	veil.material.set_shader_parameter("size", size)
	veil.material.set_shader_parameter("at", light)
	veil.material.set_shader_parameter("radius", radius if game.reduced else (radius + 5 * sin(clock * 3) if show_at else 0.0))
	queue_redraw()


func _draw() -> void:
	if at_stop() >= STOPS.size() or talking or !visible or game.menu != "" or game.trays.visible:
		return
	var stop: Array = STOPS[at_stop()]
	if stop[3] == "" or stop[0] in ["name", "me"] or stop[0].begins_with("kit:") or done(stop[0]):
		return
	# Let the player look first. A brief ripple returns only after a long pause.
	if !game.drag_hints or game.reduced or quiet < 2.5 or fmod(quiet - 2.5, 9.0) > 1.8:
		return
	var at := light.clamp(Vector2(72, 220), size - Vector2(72, 135))
	if task.get_rect().grow(64).has_point(at):
		return
	var phase := fmod(quiet - 2.5, .9) / .9
	var fade := sin(phase * PI)
	draw_arc(at, 32 + 22 * phase, 0, TAU, 48, Color(Look.RIM, .48 * fade), 8, true)
	draw_arc(at, 32 + 22 * phase, 0, TAU, 48, Color(1, .93, .62, fade), 4, true)
