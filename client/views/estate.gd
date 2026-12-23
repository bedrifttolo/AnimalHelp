extends RefCounted
# Pages of the building window: stars on a station, and paint and style for any house.
const Look = preload("res://views/theme.gd")
const Lang = preload("res://domain/lang.gd")
const Life = preload("res://domain/life.gd")
const Farm = preload("res://domain/farm.gd")
const Goods = preload("res://domain/goods.gd")
const Showcase = preload("res://views/showcase.gd")
var win: Control
var page := ""
# Walls, roof and style that are being tried on.
var trial: Array = []
var view: Control


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func paint(key: String) -> Array:
	return win.game.s.get("looks", {}).get(key, [0, 0, 0]).map(func(n): return int(n))


func turn(to: String) -> void:
	var part := to.split(":")
	match part[0]:
		"style":
			page = "style"
			trial = paint(win.building)
		"back":
			page = ""
		"try":
			trial[int(part[1])] = int(part[2])


func picture(parent: Node, key: String, step: int, coat: Array, size: float) -> Control:
	var v := Showcase.new()
	v.custom_minimum_size = Vector2(size, size * .92)
	parent.add_child(v)
	v.display(key, step, coat, int(win.game.s.get("house", 1)))
	return v


# One row of stars, golden up to where it has come.
func stars(parent: Node, got: int, most: int, size := 26) -> void:
	var h: HBoxContainer = win.line(parent, 3)
	for i in most:
		var star := Look.picture(h, "u_star", size)
		if i >= got:
			star.modulate = Color(.3, .25, .2, .3)


func brush(parent: Node) -> void:
	win.button(parent, words("Utseende", "Style"), "estate:style", Look.GOLD, "u_brush")


# What the next step changes, in one glance: now, and in green what it becomes.
func change(parent: Node, picture_: String, about: String, now: String, next: String) -> void:
	var h: HBoxContainer = win.line(parent, 6)
	Look.picture(h, picture_, 26)
	Look.words(h, about, 16)
	Look.words(h, now, 18)
	if next != now:
		Look.words(h, "→", 17, Color(Look.INK, .6))
		Look.words(h, next, 19, Color("3f8a2f"))


func station() -> float:
	var game: Node = win.game
	var s: Dictionary = game.s
	var key: String = win.building
	var k := key.substr(2)
	if !s.farm.posts.has(k):
		return 0
	var post: Dictionary = s.farm.posts[k]
	var at := Farm.star(post)
	var next := Farm.next_star(k, post)
	win.board_title(Farm.title(k))
	var row: HBoxContainer = win.line(win.body, 14)
	var a := VBoxContainer.new()
	row.add_child(a)
	picture(a, key, at, paint(key), 206)
	stars(a, at, 5, 24)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 236
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 7)
	row.add_child(v)
	var act: HBoxContainer = win.line(win.body, 10)
	var pace := Farm.pace(s, k)
	var after := Farm.pace(s, k, at + 1) if !next.is_empty() else pace
	var it: Dictionary = Goods.POSTS[k]
	var step := mini(at, 4)
	if it.has("gives"):
		change(v, "u_clock", words("Hver gang", "Every time"), Look.clock(roundi(int(it.every) * pace), game.en), Look.clock(roundi(int(it.every) * after), game.en))
		change(v, "g_" + it.gives, words("Antall", "Amount"), str(Farm.gives(k, post)), str(int(it.amount) + int(Goods.STAR.more[step])))
	else:
		change(v, "u_bolt", words("Raskere", "Faster"), "%d %%" % roundi(100 - pace * 100), "%d %%" % roundi(100 - after * 100))
		change(v, "u_basket", words("Plasser i køen", "Places in line"), str(Farm.slots(post)), str(int(post.slots) + int(Goods.STAR.slots[step])))
	var help := Farm.helped(s, k)
	if help:
		win.centred(Look.words(v, words("Finere bygg hjelper: %d %% raskere", "Finer buildings help: %d%% faster") % help, 14, Color(Look.INK, .75)), 220)
	if post.has("up"):
		win.countdown(v, int(post.up), words("Ny stjerne om %s", "New star in %s"), 18).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cost := Life.finish_price(maxi(0, int(post.up) - int(game.api.now())))
		win.button(act, words("Ferdig", "Finish") if cost == 0 else " %d" % cost, ("?" if cost else "") + "do:rush:star:%s:%d" % [k, cost], Look.GREEN, "u_bolt" if cost == 0 else "u_gem")
	elif next.is_empty():
		win.centred(Look.words(v, words("Fem stjerner – finere blir det ikke!", "Five stars – as fine as it gets!"), 17, Color("3f8a2f")), 220)
	else:
		var b := VBoxContainer.new()
		row.add_child(b)
		picture(b, key, at + 1, paint(key), 206)
		var wait: HBoxContainer = win.line(b, 4)
		Look.picture(wait, "u_clock", 22)
		Look.words(wait, Look.clock(int(next[2]), game.en), 17)
		if game.current_level() < int(next[0]):
			win.level_tag(act, int(next[0]))
		elif int(post.get("open", 0)) <= int(game.api.now()):
			win.pay_row(act, int(next[1]), "star:%s:%d" % [k, int(next[1])], int(s.coins) >= int(next[1]) and Life.hands_busy(s) < Life.crew(s))
	brush(act)
	win.button(act, "", "move:" + key, Look.CREAM, "u_move").custom_minimum_size.x = 56
	return 0


# Try colours and a style on the live picture; nothing is paid before the brush is used.
func style() -> float:
	var game: Node = win.game
	var s: Dictionary = game.s
	var key: String = win.building
	var stage := Farm.stage(s, key)
	var step: int = int(s.get("house", 1)) if key == "h0" else stage
	win.board_title(words("Mal og pynt", "Paint and style"))
	var row: HBoxContainer = win.line(win.body, 14)
	var left := VBoxContainer.new()
	row.add_child(left)
	# A colour that is not open yet is shown on the house as it will be then.
	var need := maxi(int(Goods.STYLE.walls[int(trial[0])][3]), int(Goods.STYLE.roofs[int(trial[1])][3]))
	view = picture(left, key, step if key == "h0" else maxi(step, need), trial, 250)
	win.centred(Look.words(left, game.name_of(key), 18))
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 5)
	row.add_child(right)
	if key != "h0":
		palette(right, words("Vegger", "Walls"), 0, Goods.STYLE.walls, stage)
		palette(right, words("Tak", "Roof"), 1, Goods.STYLE.roofs, stage)
	if !key.begins_with("h") and key not in ["w_orders", "w_barn"]:
		Look.words(right, words("Stil rundt huset", "Style around it") if stage > 1 else words("Stil rundt huset – vises fra trinn 2", "Style around it – shows from stage 2"), 16)
		var h: HBoxContainer = win.line(right, 8)
		h.alignment = BoxContainer.ALIGNMENT_BEGIN
		for i in Goods.STYLE.kits.size():
			var b: Button = win.button(h, Lang.at(Goods.STYLE.kits[i]), "estate:try:2:%d" % i, Look.GOLD if int(trial[2]) == i else Look.CREAM)
			b.add_theme_font_size_override("font_size", 16)
	var act: HBoxContainer = win.line(win.body, 10)
	win.button(act, words("Tilbake", "Back"), "estate:back", Look.CREAM)
	if need > stage and key != "h0":
		var line := words("Åpnes med %d stjerner", "Unlocks with %d stars") if key.begins_with("w_") else words("Åpnes på trinn %d", "Unlocks at stage %d")
		Look.picture(act, "u_lock", 26)
		Look.words(act, line % need, 18)
	elif trial != paint(key):
		var cost := Farm.style_price(game.current_level())
		win.pay_row(act, cost, "style:%s:%d:%d:%d" % [key, trial[0], trial[1], trial[2]], int(s.coins) >= cost)
	return 0


func palette(parent: Node, name: String, which: int, list: Array, stage: int) -> void:
	Look.words(parent, "%s: %s" % [name, Lang.at(list[int(trial[which])])], 16)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	parent.add_child(grid)
	for i in list.size():
		var open: bool = stage >= int(list[i][3])
		var b := Button.new()
		b.custom_minimum_size = Vector2(48, 40)
		var color := Color(list[i][2]) if list[i][2] != "" else Color("fffaf0")
		# A locked colour shows itself too: something to look forward to, and it can be tried on.
		Look.dress(b, color if open else color.lerp(Color("b9ae98"), .18))
		if !open and i != int(trial[which]):
			b.icon = Look.icon("u_lock")
			b.add_theme_constant_override("icon_max_width", 20)
			b.text = str(int(list[i][3]))
			b.add_theme_font_size_override("font_size", 14)
		elif i == int(trial[which]):
			b.icon = Look.icon("u_check")
			b.add_theme_constant_override("icon_max_width", 24)
		elif i == 0:
			b.icon = Look.icon("u_home") if ResourceLoader.exists("res://art/icons/u_home.png") else null
			b.add_theme_constant_override("icon_max_width", 22)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.pressed.connect(func(): win.tapped("estate:try:%d:%d" % [which, i], b))
		grid.add_child(b)
