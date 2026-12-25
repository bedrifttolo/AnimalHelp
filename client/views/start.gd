extends Control
# The first thing anyone sees: the player's own character and animals in front of the houses, the logo, and a bar with
# good advice while the island is made ready. New players press Play, everyone else walks straight in.
# It is up before the game itself has been fetched, see views/boot.gd, so until then there is no game to ask.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const TIPS = [
	["Fyll fellesskålene, så spiser dyrene selv mens du er borte.", "Top up the bowls before you go. The animals can help themselves."],
	["Blås i fløyta, så kommer alle løpende hjem.", "Blow the whistle and everyone comes running home."],
	["Et rent og fornøyd dyr finner familie raskere.", "A clean and happy animal finds a family sooner."],
	["Om vinteren fryser de korthårede først. Kle på dem noe varmt.", "In winter the short-haired ones get cold first. Dress them in something warm."],
	["Om sommeren er et bad det beste mot varmen.", "A dip in the tub feels good on a hot day."],
	["Et stort hovedhus gir plass til flere dyr og flere bygg.", "A bigger main house makes room for more animals and buildings."],
	["Hold inne og dra for å flytte et hus.", "Press and hold a building, then drag it into place."],
	["Nye valper og kattunger trenger vaksine hos Daria.", "New puppies and kittens need a vaccine from Daria."],
	["Noen dyr vil bli for alltid. Du velger selv hvem.", "You can give an animal a permanent home on the island."],
	["Fra nivå 55 kan du bygge vest på øya.", "At level 55, you can start building on the west coast."],
	["Rydd stubber og steiner for å få mer plass.", "Clear stumps and rocks to make more room."]
]
const Ahead = preload("res://services/ahead.gd")
var game: Node
# The shelter as it was the last time, and whether the player wants things to keep still.
var kept: Dictionary = {}
var quiet := false
var crew: TextureRect
var stage := Control.new()
var art := TextureRect.new()
var sky := ColorRect.new()
var logo := TextureRect.new()
var shade := TextureRect.new()
var snow := preload("res://views/weather.gd").new()
var garland := preload("res://views/garland.gd").new()
var tip: Label
var choices := VBoxContainer.new()
var corner := HBoxContainer.new()
var clock := 0.0
var tips_at := 0.0
var share := 0.0
var goal := .35
var waiting := false
var leaving := false
var loaded := false
var last := 0
var well := Look.Sheet.new().add(Color(.1, .06, .02, .35), 19, Vector4(0, 4, 0, 0)).add(Look.RIM, 19).add(Color("6b4a2c"), 16, Vector4(3, 3, 3, 3))
var fill := Look.Sheet.new().add(Color("d98a17"), 13).add(Color("ffc53a"), 13, Vector4(0, 0, 0, 5)).add(Color(1, 1, 1, .45), 9, Vector4(5, 3, 5, -.62))


func setup() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	var month: int = Time.get_datetime_dict_from_system().month
	var cold := month in [12, 1, 2]
	if game:
		quiet = game.reduced
		kept = game.api.cached()
	add_child(sky)
	sky.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	sky.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage)
	add_child(shade)
	stage.add_child(art)
	for c: Control in [stage, art, shade]:
		c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		c.mouse_filter = MOUSE_FILTER_IGNORE
	sky.material = ShaderMaterial.new()
	sky.material.shader = preload("res://shaders/heaven.gdshader")
	if cold:
		sky.material.set_shader_parameter("high", Color("6fa9cf"))
		sky.material.set_shader_parameter("low", Color("e9f1f4"))
	if quiet:
		sky.material.set_shader_parameter("pace", 0.0)
	art.texture = load("res://art/start-%s.webp" % ("winter" if cold else "summer"))
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var g := Gradient.new()
	g.colors = [Color(.05, .12, .16, 0), Color(.05, .12, .16, .60)]
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, .80)
	t.fill_to = Vector2(0, 1)
	shade.texture = t
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(snow)
	snow.kind = "w" if cold else "s" if month < 6 else "u" if month < 9 else "a"
	snow.visible = !quiet
	add_child(garland)
	garland.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	garland.still = quiet
	add_child(logo)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = MOUSE_FILTER_IGNORE
	tip = Look.words(self, "", 19, Color("fff6e0"), true)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(choices)
	choices.alignment = BoxContainer.ALIGNMENT_END
	choices.add_theme_constant_override("separation", 10)
	add_child(corner)
	corner.add_theme_constant_override("separation", 10)
	var bar := Bar.new()
	bar.home = self
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bar)
	bar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	say()
	if DisplayServer.get_name() != "headless":
		invite()


# Everybody comes walking in as soon as they have been fetched.
func invite() -> void:
	const FILE = "res://views/crew.gd"
	await Ahead.all([FILE], get_tree())
	if leaving or !is_inside_tree():
		return
	crew = load(FILE).new()
	stage.add_child(crew)
	crew.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	crew.setup(kept, quiet)


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func say() -> void:
	logo.texture = preload("res://art/paw_rescue.png")
	tip.text = Lang.at(TIPS[randi() % TIPS.size()])


func button(parent: Node, text: String, color: Color, act: Callable, big := false) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.text = text
	b.custom_minimum_size = Vector2(290 if parent == choices else 0, 74 if big else 52)
	b.size_flags_horizontal = SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 34 if big else 20)
	Look.dress(b, color, 24 if big else 18)
	if big:
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, Color.WHITE)
		b.add_theme_color_override("font_outline_color", Look.RIM)
		b.add_theme_constant_override("outline_size", 9)
	b.pressed.connect(func():
		game.fx.play("pop")
		act.call()
	)
	return b


# The server has answered and the island stands there.
func done() -> void:
	loaded = true
	goal = 1.0
	if crew:
		crew.hurrah()


func clear() -> void:
	for box: Container in [choices, corner]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()


# The bar is full: go in, or let a new player choose first.
func offer() -> void:
	waiting = true
	clear()
	languages()
	if game.s.is_empty():
		tip.text = words("Vi får ikke kontakt akkurat nå. Dyrene dine er trygge.", "We can't connect right now. Your animals are safe.")
		button(choices, words("Prøv igjen", "Try again"), Look.GREEN, again, true)
		button(choices, words("Øv uten nett", "Practice offline"), Look.CREAM, func(): game.act("practice"))
		return
	tip.text = ""
	button(choices, words("Spill", "Play"), Look.GREEN, leave, true)
	for k: Array in [["apple", "Apple", Color("23211f")], ["google", "Google", Color("ffffff")]]:
		if game.accounts.offered(k[0]) and game.accounts.ready_for(k[0]):
			button(choices, words("Fortsett med %s", "Continue with %s") % k[1], k[2], sign_in.bind(k[0]))


# Every language by its own name, at the top right. A tap changes everything at once.
func languages() -> void:
	for l: Array in Lang.ALL:
		var b := button(corner, l[1], Look.GOLD if l[0] == Lang.code else Look.CREAM, func():
			game.speak(l[0])
			offer()
		)
		b.icon = Look.icon(l[2])
		b.add_theme_constant_override("icon_max_width", 30)


func again() -> void:
	waiting = false
	loaded = false
	goal = .7
	share = .2
	clear()
	say()
	game.act("load")


# Someone who has played before gets their own shelter back on this device.
func sign_in(kind: String) -> void:
	var how: String = await game.accounts.sign_in(kind)
	if how == "OTHER":
		if await game.accounts.open_other():
			game.s = {}
			again()
			return
	if how in ["LINKED", "OTHER"]:
		leave()
	else:
		tip.text = words("Innloggingen ble ikke fullført.", "Sign-in was not completed.")


func leave() -> void:
	if leaving:
		return
	leaving = true
	mouse_filter = MOUSE_FILTER_IGNORE
	clear()
	game.cover = null
	if crew:
		crew.leaving = true
	if quiet or DisplayServer.get_name() == "headless":
		queue_free()
		return
	pivot_offset = size / 2
	var t := create_tween().set_parallel()
	t.tween_property(self, "scale", Vector2.ONE * 1.12, .55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(self, "modulate:a", 0.0, .5).set_delay(.08)
	t.chain().tween_callback(queue_free)


func _process(dt: float) -> void:
	# Real time, so that a slow phone with few pictures a second does not wait longer. The film counts pictures.
	var tick := Time.get_ticks_msec()
	var passed := dt if OS.has_feature("movie") else (tick - last) / 1000.0 if last else dt
	last = tick
	passed = minf(passed, 1.0)
	clock += passed
	# Never quite still: it creeps on while it waits, and runs when something has come.
	share = move_toward(share, goal, passed * (.9 if loaded else .30 if share < goal - .06 else .03))
	if tips_at < clock and !waiting and !loaded:
		tips_at = clock + 4.5
		if clock > 1:
			say()
	if loaded and game and share >= 1 and !waiting and !leaving and clock > 1.6:
		if game.s.is_empty() or int(game.s.step) == 0 and int(game.s.caseNo) == 0:
			offer()
		else:
			leave()
	var edge := rim()
	# The logo falls in and swings to rest.
	var wide := minf(size.x * .44, 560)
	var tall := wide * .512
	var fall := 1.0 if quiet else 1 - exp(-clock * 5.5) * cos(clock * 11)
	logo.size = Vector2(wide, tall)
	logo.pivot_offset = logo.size / 2
	if garland.feast == "":
		var plan: Dictionary = kept.get("fest", {})
		if plan.get("now", "") != "" and int(plan.until) > Time.get_unix_time_from_system() and size.x > 0:
			garland.hang(plan.now, Rect2(-20, -8, size.x + 40, 10))
		else:
			garland.feast = "-"
			garland.visible = false
	logo.position = Vector2((size.x - wide) / 2, lerpf(-tall, 14 + edge.position.y, fall))
	logo.rotation = 0.0 if quiet else sin(clock * 1.3) * .010
	if !quiet:
		stage.pivot_offset = Vector2(size.x / 2, size.y)
		stage.scale = Vector2.ONE * (1.03 + .012 * sin(clock * .45))
	sky.material.set_shader_parameter("wide", size.x / maxf(1, size.y))
	tip.size = Vector2(size.x - 80, 30)
	tip.position = Vector2(40, size.y - 48 - edge.size.y)
	choices.reset_size()
	choices.position = Vector2((size.x - choices.size.x) / 2, size.y - choices.size.y - (62 if tip.text != "" else 26) - edge.size.y)
	corner.reset_size()
	corner.position = Vector2(size.x - corner.size.x - 20 - edge.size.x, 18 + edge.position.y)


# What the camera cutout and the home bar take, also before the game can tell.
func rim() -> Rect2:
	if game:
		return game.edge
	if !OS.has_feature("mobile"):
		return Rect2()
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var by := size / Vector2(DisplayServer.window_get_size()).max(Vector2.ONE)
	return Rect2(safe.position * by, (size - safe.end * by).max(Vector2.ZERO)) if safe.has_area() else Rect2()


# The bar lies on top of the picture, so it is drawn by a child.
class Bar:
	extends Control
	var home: Control


	func _process(_dt: float) -> void:
		visible = !home.waiting
		queue_redraw()


	func _draw() -> void:
		var r := Rect2(size.x / 2 - 220, size.y - 98 - home.rim().size.y, 440, 38)
		draw_style_box(home.well, r)
		var w: float = (r.size.x - 10) * home.share
		if w > 26:
			draw_style_box(home.fill, Rect2(r.position + Vector2(5, 5), Vector2(w, r.size.y - 10)))
		var hop := absf(sin(home.clock * 7)) * 5 if !home.quiet else 0.0
		draw_texture_rect(Look.icon("u_paw"), Rect2(r.position + Vector2(maxf(4, w - 24), -11 - hop), Vector2(54, 54)), false)
