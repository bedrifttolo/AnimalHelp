extends RefCounted
# The window where players make their own character: a live figure to the left, everything to choose from to the right.
# Anything may be tried on; what is not owned yet is paid for before it can be kept.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Hero = preload("res://views/hero.gd")
const Robe = preload("res://domain/robe_data.gd")
const Life = preload("res://domain/life.gd")
const Kit = preload("res://views/village_kit.gd")
const TABS = [
	["body", "u_name", "Utseende", "Looks"], ["hair", "r_bob", "Hår", "Hair"], ["top", "r_teepaw", "Overdel", "Tops"], ["low", "r_trousers", "Bukser og skjørt", "Bottoms"], ["shoe", "r_sneakers", "Sko", "Shoes"],
	["hat", "r_cap", "Hodet", "Hats"], ["face", "r_glasses", "Briller", "Glasses"], ["extra", "r_bag", "Tilbehør", "Extras"]
]
var w: Node
var game: Node
var tab := "body"
var draft: Dictionary = {}
var hero: Node3D
var view: SubViewport
var turn := .25
var grid: Control
var foot: HBoxContainer
var colors: VBoxContainer
var row: HBoxContainer


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func owned(k: String) -> bool:
	return k == "" or int(Robe.ALL[k].price) + int(Robe.ALL[k].gems) == 0 or game.s.get("robe", {}).has(k)


# Pieces that are tried on but not owned yet.
func missing() -> Array:
	var out: Array = []
	for slot in ["top", "low", "shoe", "hat", "face", "extra"]:
		if !owned(draft[slot]):
			out.append(draft[slot])
	return out


func open() -> void:
	draft = Hero.whole(game.s.get("me", {}))


func text() -> String:
	return "me:" + ".".join(Robe.START.keys().map(func(k): return str(draft[k])))


func show() -> float:
	if draft.is_empty():
		open()
	w.board_title(words("Dette er meg", "This is me"))
	var h: HBoxContainer = w.line(w.body, 14)
	h.alignment = BoxContainer.ALIGNMENT_BEGIN
	var left: VBoxContainer = w.card(h, 250, 430, Color("bfe4ea"))
	var glass := TextureRect.new()
	glass.custom_minimum_size = Vector2(234, 362)
	glass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glass.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	glass.mouse_filter = Control.MOUSE_FILTER_STOP
	glass.gui_input.connect(spin)
	left.add_child(glass)
	stage()
	glass.texture = view.get_texture()
	var under: HBoxContainer = w.line(left, 8)
	if game.s.get("nation", "") != "":
		Look.picture(under, game.s.nation, 34)
	Look.words(under, game.s.user if game.s.get("user", "") != "" else words("Velg navnet ditt", "Choose your name"), 18)
	w.button(under, "", "name", Look.GOLD, "u_name").custom_minimum_size = Vector2(44, 40)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(610, 430)
	right.add_theme_constant_override("separation", 8)
	h.add_child(right)
	row = w.line(right, 6)
	grid = VBoxContainer.new()
	grid.custom_minimum_size = Vector2(610, 238)
	right.add_child(grid)
	colors = VBoxContainer.new()
	colors.add_theme_constant_override("separation", 6)
	colors.custom_minimum_size.y = 74
	right.add_child(colors)
	foot = w.line(right, 12)
	foot.custom_minimum_size.y = 48
	fill()
	return 0


func stage() -> void:
	if is_instance_valid(view):
		hero.dress(draft)
		return
	view = SubViewport.new()
	game.add_child(view)
	view.size = Vector2i(468, 724)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	var camera := Camera3D.new()
	view.add_child(camera)
	var sun: DirectionalLight3D = Kit.light(view, camera)
	sun.rotation_degrees = Vector3(-38, -30, 0)
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	camera.fov = 18
	camera.position = Vector3(0, 1.10, 6.1)
	camera.look_at(Vector3(0, .86, 0))
	hero = Hero.new()
	view.add_child(hero)
	hero.dress(draft)
	hero.reduced = game.reduced
	hero.rotation.y = turn


func spin(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask or e is InputEventScreenDrag:
		turn += e.relative.x * .012
		hero.rotation.y = turn


func swatches(name: String, all: Array, key: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	colors.add_child(h)
	if name != "":
		var l := Look.words(h, name, 14, Color(Look.INK, .8))
		l.custom_minimum_size.x = 62
	for i in all.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(26, 32) if all.size() > 14 else Vector2(34, 34)
		var on: bool = int(draft[key]) == i
		for state in ["normal", "hover", "pressed", "focus"]:
			var face := StyleBoxFlat.new()
			face.bg_color = Color(all[i])
			face.set_corner_radius_all(9)
			face.set_border_width_all(4 if on else 2)
			face.border_color = Color("fffaf0") if on else Look.RIM
			if on:
				face.shadow_color = Look.RIM
				face.shadow_size = 2
			b.add_theme_stylebox_override(state, face)
		b.pressed.connect(func(): choose(key, i))
		h.add_child(b)


func choose(key: String, value: Variant) -> void:
	draft[key] = value
	game.fx.play("pop")
	hero.dress(draft)
	if value is String:
		hero.nod = .5
	fill.call_deferred()


func fill() -> void:
	if !is_instance_valid(grid):
		return
	for box: Node in [row, grid, colors, foot]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	for t: Array in TABS:
		var b := Look.round_button(row, t[1], "", 54, Look.GOLD if t[0] == tab else Look.CREAM)
		b.tooltip_text = Lang.at(t, 2)
		b.pressed.connect(func(): tab = t[0]; game.fx.play("pop"); fill.call_deferred())
	if tab == "body":
		looks()
	else:
		pieces()
	last()


func toggle(parent: Node, name: String, on: bool, what: Callable) -> void:
	var b: Button = w.button(parent, name, "", Look.GREEN if on else Look.CREAM, "u_check" if on else "")
	for c in b.pressed.get_connections():
		b.pressed.disconnect(c.callable)
	b.pressed.connect(what)


func looks() -> void:
	var hold := grid
	colors = colors
	var keep := colors
	colors = VBoxContainer.new()
	colors.add_theme_constant_override("separation", 12)
	hold.add_child(colors)
	swatches(words("Hud", "Skin"), Robe.SKIN, "skin")
	swatches(words("Øyne", "Eyes"), Robe.EYES, "eyes")
	swatches(words("Hår", "Hair"), Robe.HAIRS, "tint")
	colors = keep
	var h: HBoxContainer = w.line(hold, 8)
	toggle(h, words("Fregner", "Freckles"), draft.freckles == 1, func(): choose("freckles", 1 - int(draft.freckles)))
	toggle(h, words("Lange vipper", "Long lashes"), draft.lash == 1, func(): choose("lash", 1 - int(draft.lash)))
	var beard: HBoxContainer = w.line(hold, 8)
	for b: Array in [["", "Uten skjegg", "No beard"], ["r_stubble", "Kort skjegg", "Short beard"], ["r_beard", "Helskjegg", "Full beard"]]:
		toggle(beard, words(b[1], b[2]), draft.beard == b[0], func(): choose("beard", b[0]))


func pieces() -> void:
	var s: Dictionary = game.s
	var level: int = game.current_level()
	var feast: String = s.get("feast", "")
	var all: Array = Robe.ALL.keys().filter(func(k): return Robe.ALL[k].slot == tab and (Robe.ALL[k].feast in ["", feast] or owned(k)))
	var order := func(k: String) -> int:
		return (0 if Robe.ALL[k].feast != "" and Robe.ALL[k].feast == feast else 1000) + (0 if owned(k) else 100) + int(Robe.ALL[k].level)
	all.sort_custom(func(a, b): return order.call(a) < order.call(b))
	if tab not in ["top", "low", "shoe"]:
		all.push_front("")
	var push := ScrollContainer.new()
	push.custom_minimum_size = Vector2(610, 238)
	push.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	push.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	grid.add_child(push)
	var cards := GridContainer.new()
	cards.columns = maxi(5, ceili(all.size() / 2.0))
	cards.add_theme_constant_override("h_separation", 7)
	cards.add_theme_constant_override("v_separation", 7)
	cards.mouse_filter = Control.MOUSE_FILTER_PASS
	push.add_child(cards)
	for k: String in all:
		var b := Button.new()
		b.custom_minimum_size = Vector2(114, 114)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		var open: bool = k == "" or owned(k) or level >= int(Robe.ALL[k].level)
		var on: bool = draft[tab] == k
		for state in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(state, Look.plate(Color("d8f2a8") if on else Color("ffe9c4") if k != "" and Robe.ALL[k].feast != "" else Color("fffaf0") if open else Color("e6dcc4"), 14, 6, 6))
		cards.add_child(b)
		if k == "":
			var none := Look.picture(b, "u_cross", 40)
			none.position = Vector2(37, 26)
			none.modulate.a = .55
		else:
			var p := Look.picture(b, k, 68)
			p.position = Vector2(23, 5)
			if !open:
				p.modulate = Color(.7, .66, .6, .85)
		var under := HBoxContainer.new()
		under.mouse_filter = Control.MOUSE_FILTER_IGNORE
		under.alignment = BoxContainer.ALIGNMENT_CENTER
		under.add_theme_constant_override("separation", 3)
		b.add_child(under)
		under.position = Vector2(4, 80)
		under.size = Vector2(106, 28)
		if k == "":
			Look.words(under, words("Ingen", "None"), 14)
		elif owned(k):
			var l := Look.words(under, Lang.of(Robe.ALL[k]), 13)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = 104
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.add_theme_constant_override("line_spacing", -4)
		elif !open:
			Look.picture(under, "u_lock", 20)
			Look.words(under, words("Nivå %d", "Level %d") % int(Robe.ALL[k].level), 14)
		else:
			Look.picture(under, "u_gem" if int(Robe.ALL[k].gems) else "u_coin", 20)
			Look.words(under, str(int(Robe.ALL[k].gems) if int(Robe.ALL[k].gems) else int(Robe.ALL[k].price)), 16)
		if open:
			b.pressed.connect(func(): choose(tab, k))
		else:
			b.pressed.connect(func(): game.fx.play("nope"))
	if tab == "hair":
		swatches(words("Farge", "Colour"), Robe.HAIRS, "tint")
	elif draft[tab] != "" and Robe.ALL[draft[tab]].mode == "two":
		var keys: Array = Hero.SLOTS[tab]
		swatches(words("Farge", "Colour"), Robe.CLOTH, keys[0])
		if keys[1] != "" and draft[tab] not in ["r_tee", "r_jacket", "r_scrubs", "r_trousers", "r_shorts", "r_wide", "r_longskirt", "r_dungaree"]:
			swatches(words("Mønster", "Pattern"), Robe.CLOTH, keys[1])


# Either what is left to pay for, or the button that keeps the look.
func last() -> void:
	var left := missing()
	if left.is_empty():
		w.button(foot, words("Ferdig", "Done"), "do:" + text(), Look.GREEN, "u_check").custom_minimum_size.x = 190
		return
	var k: String = left[0]
	var it: Dictionary = Robe.ALL[k]
	Look.picture(foot, k, 44)
	Look.words(foot, Lang.of(it), 18)
	if int(it.gems):
		var b: Button = w.button(foot, " %d" % int(it.gems), "?do:robe:%s:%d" % [k, int(it.gems)], Look.PLUM if int(game.s.gems) >= int(it.gems) else Look.STONE, "u_gem")
		b.custom_minimum_size.x = 110
	else:
		w.pay_row(foot, int(it.price), "robe:%s:%d" % [k, int(it.price)], int(game.s.coins) >= int(it.price))
	w.button(foot, words("Ta av", "Take off"), "undress:" + it.slot, Look.CREAM)


func take_off(slot: String) -> void:
	choose(slot, Hero.whole(game.s.get("me", {}))[slot])
