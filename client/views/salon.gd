extends Control
# The care room: one animal at full size. Feed, wash, cut, clip nails, vaccinate, play and dress up.
# Pick something in the tray, then rub it over the animal, or tap once more and let Ada finish it.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Kit = preload("res://views/village_kit.gd")
const Life = preload("res://domain/life.gd")
const Goods = preload("res://domain/goods.gd")
const Farm = preload("res://domain/farm.gd")
const TABS = [
	["food", "u_hungry", "Mat", "Food"], ["bath", "u_soap", "Bad", "Bath"], ["clip", "u_hair", "Pels", "Coat"], ["health", "u_vaccine", "Helse", "Health"],
	["play", "y_tennis", "Lek", "Play"], ["clothes", "u_hanger", "Klær", "Clothes"]
]
const CORNER = {"food": "play", "bath": "tub", "clip": "stand", "health": "stand", "play": "play", "clothes": "stand"}
const PAWS = ["fpL", "fpR", "hpL", "hpR"]
var game: Node
var tab := "food"
var pet := -1
var tray := PanelContainer.new()
var list := HBoxContainer.new()
var scroll := ScrollContainer.new()
var tabs := HBoxContainer.new()
var side := PanelContainer.new()
var info := VBoxContainer.new()
var cross: Button
var arrows: Array = []
var tool := MeshInstance3D.new()
var toy := MeshInstance3D.new()
# What is being done: kind, what to send, phase, share done, and whether it runs by itself.
var job: Dictionary = {}
var finger := Vector2.ZERO
var pressed := false
var clock := 0.0
var showing := 0.0
var drops: Dictionary = {}
var bars: Dictionary = {}
var hint := ""
var sure := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	for m: MeshInstance3D in [tool, toy]:
		game.room.add_child(m)
		m.visible = false
		m.material_override = Kit.plain()
	add_child(tabs)
	tabs.add_theme_constant_override("separation", 4)
	add_child(tray)
	tray.add_theme_stylebox_override("panel", Look.window())
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone = 12
	tray.add_child(scroll)
	scroll.add_child(list)
	list.add_theme_constant_override("separation", 9)
	add_child(side)
	side.add_theme_stylebox_override("panel", Look.plate(Color("fff8e4"), 20, 14, 12))
	side.add_child(info)
	info.add_theme_constant_override("separation", 5)
	cross = Look.round_button(self, "u_cross", "", 56, Look.RED)
	cross.get_child(0).modulate = Color(3, 3, 3)
	cross.pressed.connect(func(): game.act("close"))
	for way in [-1, 1]:
		var b := Button.new()
		add_child(b)
		b.text = "‹" if way < 0 else "›"
		b.size = Vector2(56, 64)
		b.add_theme_font_size_override("font_size", 38)
		Look.dress(b, Look.GOLD, 20, 6, 0)
		b.pressed.connect(func(): step(way))
		arrows.append(b)


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func animal() -> Dictionary:
	return game.resident(pet)


func cat() -> bool:
	return game.feline(pet)


func open(id: int, at := "") -> void:
	pet = id
	if at != "":
		tab = {"drink": "food", "cool": "bath", "comb": "bath", "nails": "health", "vax": "health", "warm": "health", "cuddle": "play"}.get(at, at)
	elif !animal().get("asks", []).is_empty():
		var needs: String = Life.ASKS[animal().asks[0]][1]
		tab = {"drink": "food", "cool": "bath", "nails": "health", "vax": "health", "warm": "health"}.get(needs, needs)
	stop()
	visible = true
	game.room.corner = CORNER[tab]


# The next animal, those who need something first.
func step(way: int) -> void:
	var all: Array = game.s.residents.filter(func(c): return !c.get("partner", false) and c.has("life")).map(func(c): return int(c.caseNo))
	if all.size() < 2:
		return
	game.fx.play("pop")
	pet = all[posmod(all.find(pet) + way, all.size())]
	game.chosen = pet
	stop()
	game.draw_ui()


func shut() -> void:
	stop()
	visible = false


func stop() -> void:
	job = {}
	hint = ""
	tool.visible = false
	toy.visible = false
	pressed = false
	for k: String in drops:
		drops[k].emitting = false
	if game.actor and game.actor.bones:
		game.actor.state.wet = 0.0
		game.actor.state.foam = 0.0


func refresh() -> void:
	var c := animal()
	if c.is_empty() or !c.has("life"):
		game.act.call_deferred("close")
		return
	for part in [list, tabs, info]:
		for child in part.get_children():
			part.remove_child(child)
			child.queue_free()
	if job.is_empty():
		game.actor.look_after(c.life, true)
	game.actor.dress(c.life.wear)
	for t: Array in TABS:
		var b := Button.new()
		tabs.add_child(b)
		b.custom_minimum_size = Vector2(88, 64 if t[0] == tab else 56)
		b.size_flags_vertical = SIZE_SHRINK_END
		Look.dress(b, Look.CREAM if t[0] == tab else Color("d9a764"), 15, 4, 2)
		Look.picture(b, t[1], 38).position = Vector2(25, 1)
		var l := Look.words(b, Lang.at(t, 2), 15)
		l.position = Vector2(0, 36)
		l.size = Vector2(88, 18)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var here: Array = {"food": ["thirsty", "hungry", "extra"], "bath": ["dirty", "hot"], "clip": ["hair"], "health": ["vaccine", "nails", "cold"], "play": ["zoom"]}.get(t[0], [])
		if c.asks.any(func(a): return a in here):
			b.size = b.custom_minimum_size
			Look.badge(b, 1, "!")
		b.pressed.connect(func():
			tab = t[0]
			game.fx.play("pop")
			stop()
			game.room.corner = CORNER[tab]
			game.draw_ui()
		)
	facts(c)
	match tab:
		"food":
			for k: String in Life.meals(game.s, ["food", "drink", "treat"], cat(), game.current_level() + 1):
				goods_card(k, "feed")
		"bath":
			card("u_thirst", words("Rent vann", "Plain water"), words("Gratis", "Free"), "wash:", true)
			for k: String in Life.meals(game.s, ["wash"], cat(), game.current_level() + 1):
				goods_card(k, "wash")
			var rested: bool = !c.life.has("combed") or game.api.now() - int(c.life.combed) >= 14400
			card("u_comb", words("Gre pelsen", "Comb the coat"), words("Gratis", "Free") if rested else Look.clock(int(c.life.combed) + 14400 - game.api.now(), game.en), "comb", rested)
		"clip":
			for k: String in Life.Data.STYLES:
				var it: Dictionary = Life.Data.STYLES[k]
				var ok: bool = game.current_level() >= int(it.level)
				card("cut_%s_%s" % [k, "cat" if cat() else "dog"], Lang.of(it), (str(int(it.price)) if int(it.price) else words("Gratis", "Free")) if ok else words("Nivå %d", "Level %d") % int(it.level), "cut:" + k, ok, "u_coin" if ok and int(it.price) else "", Color("ffe59a") if k == c.life.style else Color("fffaf0"))
		"health":
			card("u_nails", words("Klipp klørne", "Trim nails"), words("For lange", "Too long") if float(c.life.nails) >= 60 else words("Litt lange", "A bit long") if float(c.life.nails) >= 30 else words("Fine", "Neat"), "paws", float(c.life.nails) >= 30)
			var due: bool = int(c.life.shots) < 3 and int(c.life.vaxAt) <= game.api.now()
			card("u_vaccine", words("Vaksine %d av 3", "Vaccine %d of 3") % mini(3, int(c.life.shots) + 1), words("Gratis", "Free") if due else words("Ferdig", "Done") if int(c.life.shots) >= 3 else Look.clock(int(c.life.vaxAt) - game.api.now(), game.en), "shot", due)
			card("g_blanket", words("Varmt teppe", "Warm blanket"), words("Gratis", "Free"), "warm", float(c.life.temp) < 60)
			card("u_heart", words("Kos litt", "Cuddle"), "", "cuddle", true)
		"play":
			for k: String in Life.Data.TOYS:
				var it: Dictionary = Life.Data.TOYS[k]
				if it.who != "any" and it.who != ("cat" if cat() else "dog"):
					continue
				shop_card("y_" + k, it, game.s.toys.has(k), "romp:" + k, "buytoy:" + k, float(c.life.energy) >= 25)
		"clothes":
			var kinds: Array = Life.Data.WEAR.keys()
			kinds.sort_custom(func(a, b): return worth(a) < worth(b))
			for k: String in kinds:
				var it: Dictionary = Life.Data.WEAR[k]
				var on: bool = c.life.wear.get(it.slot, "") == k
				var free: int = int(game.s.closet.get(k, 0)) - game.s.residents.filter(func(r): return r.has("life") and r.life.wear.get(it.slot, "") == k and int(r.caseNo) != pet).size()
				shop_card("e_" + k, it, free > 0, "wear:%s:%s" % [it.slot, "" if on else k], "buywear:" + k, true, on)
	layout.call_deferred()


# Own things first, then the theme of the season, then by level.
func worth(k: String) -> int:
	var it: Dictionary = Life.Data.WEAR[k]
	var theme: bool = it.theme != "" and it.theme in [game.s.get("feast", ""), {"w": "winter", "s": "spring", "u": "summer", "a": "autumn"}[Life.season(game.s)]]
	return int(it.level) + (0 if int(game.s.closet.get(k, 0)) else 100 if theme else 200)


func layout() -> void:
	var edge: Rect2 = game.edge
	tray.custom_minimum_size = Vector2(minf(minf(900, size.x - 60 - edge.position.x - edge.size.x), list.get_combined_minimum_size().x + 64), 184)
	tray.reset_size()
	tray.position = Vector2((size.x - tray.size.x) / 2, size.y - tray.size.y - 10 - edge.size.y)
	tabs.reset_size()
	tabs.position = Vector2((size.x - tabs.size.x) / 2, tray.position.y - tabs.size.y + 6)
	side.custom_minimum_size = Vector2(252, 0)
	side.reset_size()
	side.position = Vector2(16 + edge.position.x, 84 + edge.position.y)
	cross.position = Vector2(size.x - 72 - edge.size.x, 84 + edge.position.y)
	arrows[0].position = Vector2(side.position.x + side.size.x + 12, size.y * .36)
	arrows[1].position = Vector2(size.x - 72 - edge.size.x, size.y * .36)


# Name, age and how the animal is doing.
func facts(c: Dictionary) -> void:
	var name_ := HBoxContainer.new()
	info.add_child(name_)
	Look.picture(name_, game.portrait(pet), 46)
	var title := Look.words(name_, game.title_for(pet), 26, Color.WHITE, true)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	var pen := Look.round_button(name_, "u_name", "", 40, Look.GOLD)
	pen.pressed.connect(rename)
	Look.words(info, "%s, %s" % [game.breed_of(pet), game.age_text(c)], 15, Color(Look.INK, .8))
	bars.clear()
	var rows := [
		["food", "u_hungry", float(c.life.food)], ["water", "u_thirst", float(c.life.water)], ["coat", "u_soap", float(c.life.coat)],
		["hair", "u_hair", 100 - float(c.life.hair)], ["nails", "u_nails", 100 - float(c.life.nails)], ["temp", "u_thermo", float(c.life.temp)],
		["energy", "u_zoom", float(c.life.energy)]
	]
	for r: Array in rows:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		info.add_child(h)
		Look.picture(h, r[1], 26)
		var b := ProgressBar.new()
		h.add_child(b)
		b.custom_minimum_size = Vector2(176, 17)
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		b.show_percentage = false
		b.value = r[2]
		b.add_theme_stylebox_override("background", Look.inset_(Color("d9c08c"), 8, 2, 0))
		var good: Color = Look.GREEN if r[2] >= 60 else Look.GOLD if r[2] >= 38 else Look.RED
		b.add_theme_stylebox_override("fill", Look.Sheet.new().add(good.darkened(.2), 7).add(good, 7, Vector4(0, 0, 0, 3)))
		bars[r[0]] = b
	var foot := HBoxContainer.new()
	info.add_child(foot)
	var ready := Life.groomed(c)
	Look.picture(foot, "u_check" if ready else "u_heart", 28)
	Look.words(foot, words("Klar for en familie", "Ready for a family") if ready else words("Trivsel %d av 100", "Wellbeing %d of 100") % int(c.well), 16)
	var keep := Button.new()
	info.add_child(keep)
	keep.text = words("Bor hos oss", "Stays with us") if c.get("kept", false) else words("Kan adopteres", "Up for adoption")
	keep.add_theme_font_size_override("font_size", 16)
	Look.dress(keep, Look.PLUM if c.get("kept", false) else Look.TEAL, 14, 10, 4)
	keep.pressed.connect(func(): send("keep:%d" % pet))


func rename() -> void:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", Look.window())
	add_child(box)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	box.add_child(h)
	var e := LineEdit.new()
	h.add_child(e)
	Look.field(e)
	e.custom_minimum_size = Vector2(260, 52)
	e.max_length = 14
	e.text = game.title_for(pet)
	var b := Button.new()
	h.add_child(b)
	b.text = words("Lagre", "Save")
	b.custom_minimum_size = Vector2(110, 52)
	Look.dress(b, Look.GREEN)
	var done := func(_t := ""):
		var name_ := e.text.strip_edges()
		box.queue_free()
		if name_ != "" and name_ != game.title_for(pet):
			send("name:%d:%s" % [pet, name_])
	b.pressed.connect(done)
	e.text_submitted.connect(done)
	box.reset_size()
	box.position = Vector2((size.x - box.size.x) / 2, 120)
	e.grab_focus()


func card(picture: String, name_: String, note: String, what: String, ok := true, tag := "", color := Color("fffaf0")) -> Button:
	var b := Button.new()
	list.add_child(b)
	b.custom_minimum_size = Vector2(114, 128)
	b.mouse_filter = MOUSE_FILTER_PASS
	Look.dress(b, color, 16, 4, 4)
	var p := Look.picture(b, picture if ResourceLoader.exists("res://art/icons/%s.png" % picture) else "u_heart", 58)
	p.position = Vector2(28, 4)
	p.modulate = Color.WHITE if ok else Color(1, 1, 1, .45)
	var l := Look.words(b, name_, 14)
	l.position = Vector2(3, 61)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.max_lines_visible = 2
	l.add_theme_constant_override("line_spacing", -5)
	l.size = Vector2(108, 36)
	Look.snug(l, 108)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if note != "":
		var h := HBoxContainer.new()
		b.add_child(h)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.position = Vector2(4, 96)
		h.size = Vector2(106, 24)
		h.mouse_filter = MOUSE_FILTER_IGNORE
		if tag != "":
			Look.picture(h, tag, 20)
		Look.words(h, note, 15, Color(Look.INK, .95 if ok else .6))
	b.tooltip_text = name_
	b.pressed.connect(func():
		if ok:
			begin(what, b)
		else:
			game.fx.play("pop")
	)
	return b


# Food and soap: how many there are, or what one costs.
func goods_card(k: String, verb: String) -> void:
	var it: Dictionary = Goods.GOODS[k]
	var n := Farm.have(game.s, k)
	var open_: bool = int(it.level) <= game.current_level()
	var name_: String = Lang.of(it)
	if n:
		card("g_" + k, name_, "× %d" % n, "%s:%s" % [verb, k])
	elif it.kind == "bought" and open_:
		card("g_" + k, name_, str(int(it.cost)), "buy:" + k, int(game.s.coins) >= int(it.cost), "u_coin", Color("dff2c4"))
	elif !open_:
		card("g_" + k, name_, words("Nivå %d", "Level %d") % int(it.level), "", false, "u_lock", Color("e6dcc4"))


# Toys and clothes: use what is owned, buy the rest with coins or diamonds.
func shop_card(picture: String, it: Dictionary, own: bool, use: String, buy: String, ready := true, on := false) -> void:
	var name_: String = Lang.of(it)
	if on:
		card(picture, name_, words("Ta av", "Take off"), use, true, "u_check", Color("ffe59a"))
	elif own:
		card(picture, name_, words("Bruk", "Use") if ready else words("Sliten", "Tired"), use, ready)
	elif game.current_level() < int(it.level):
		card(picture, name_, words("Nivå %d", "Level %d") % int(it.level), "", false, "u_lock", Color("e6dcc4"))
	else:
		var gems := int(it.gems)
		var cost := gems if gems else int(it.price)
		var b := card(picture, name_, str(cost), "shop:%s:%d%s" % [buy, cost, ":gem" if gems else ""], int(game.s.gems if gems else game.s.coins) >= cost, "u_gem" if gems else "u_coin", Color("ead9f7") if gems else Color("dff2c4"))
		if sure == buy:
			Look.dress(b, Look.RED, 16, 4, 4)


# ------------------------------------------------------------------------------------- doing things
func send(action: String) -> void:
	game.work_on(action, spot("back"))


func spot(name_: String) -> Vector2:
	return game.camera.unproject_position(game.actor.spot(name_))


func begin(what: String, from: Control) -> void:
	if game.busy or game.sending or showing > 0:
		return
	var p := what.split(":")
	var at := from.get_global_rect().get_center()
	if p[0] != "shop":
		sure = ""
	# The same card again while something is going on: Ada takes over.
	if !job.is_empty() and job.what == what:
		job.auto = true
		return
	stop()
	match p[0]:
		"buy":
			game.work_on("grocer:%s:1:%d" % [p[1], int(Goods.GOODS[p[1]].cost)], at)
		"shop":
			var buy := "%s:%s" % [p[1], p[2]]
			if p.size() > 4 and sure != buy:
				sure = buy
				game.fx.play("pop")
				refresh()
				return
			sure = ""
			game.work_on("%s:%s" % [buy, p[3]], at)
		"feed":
			serve(p[1])
		"wear":
			game.fx.play("pop")
			game.fx.burst(spot("neck"), Look.GOLD, 12)
			game.actor.joy = 1.4
			send("wear:%d:%s:%s" % [pet, p[1], p[2]])
		"romp":
			romp(p[1])
		"cuddle":
			game.actor.greet = 2.4
			game.actor.joy = 1.6
			game.fx.fly("u_heart", 5, spot("back"), spot("ear") - Vector2(0, 110))
			game.fx.play("purr" if cat() else game.voice(pet))
			var c := animal()
			if c.has("wish") and c.wish.k == "cuddle" and int(c.wish.at) <= game.api.now():
				send("care:%d" % pet)
		"warm":
			game.fx.burst(spot("back"), Color("ffb35c"), 14)
			game.actor.joy = 1.2
			send("warm:%d" % pet)
		"wash":
			start(what, "bath", "t_soap", "bath:%d:%s" % [pet, p[1]], words("Skrubb inn såpen", "Scrub the soap in"))
		"comb":
			start(what, "comb", "t_comb", "comb:%d" % pet, words("Gre med hårene", "Comb along the coat"))
		"cut":
			start(what, "clip", "t_scissors", "clip:%d:%s" % [pet, p[1]], words("Klipp over pelsen", "Trim all over the coat"))
		"paws":
			start(what, "nails", "t_clipper", "nails:%d" % pet, words("Klipp én pote om gangen", "One paw at a time"))
		"shot":
			start(what, "vax", "t_syringe", "vax:%d" % pet, words("Hold rolig ved nakken", "Hold it still by the neck"))
	if game.reduced or DisplayServer.get_name() == "headless":
		if !job.is_empty():
			finish()


func start(what: String, kind: String, model: String, action: String, text: String) -> void:
	job = {"what": what, "kind": kind, "act": action, "phase": 0, "share": 0.0, "auto": false, "from": float(animal().life.hair) / 100.0, "dirt": game.actor.state.dirt}
	hint = text
	tool.mesh = Kit.mesh(model)
	tool.visible = true
	tool.scale = Vector3.ONE * 1.1
	tool.global_position = game.actor.spot("back") + Vector3(.4, .5, .6)
	finger = get_viewport().get_mouse_position()
	game.fx.play("pop")


func serve(k: String) -> void:
	var it: Dictionary = Life.Data.MEALS[k]
	send("feed:%d:%s" % [pet, k])
	if game.reduced or DisplayServer.get_name() == "headless":
		return
	toy.mesh = Kit.mesh("g_" + k)
	toy.scale = Vector3.ONE * .42
	toy.rotation = Vector3(0, .4, 0)
	toy.global_position = game.room.drop_at("front") + Vector3(0, .02, 0)
	toy.visible = true
	game.actor.pose = "drink" if it.kind == "drink" else "eat"
	game.fx.play("lap" if it.kind == "drink" else "crunch")
	showing = 2.6
	get_tree().create_timer(1.25).timeout.connect(func(): if visible and showing > 0: game.fx.play("lap" if it.kind == "drink" else "crunch"))


func romp(k: String) -> void:
	var it: Dictionary = Life.Data.TOYS[k]
	send("romp:%d:%s" % [pet, k])
	if game.reduced or DisplayServer.get_name() == "headless":
		return
	toy.mesh = Kit.mesh("y_" + k)
	toy.scale = Vector3.ONE * .42
	toy.visible = true
	showing = 5.2
	job = {"what": "", "kind": "romp", "how": it.how, "home": game.room.PLACES.play[0] + (game.actor.position - game.room.PLACES.play[0]) * Vector3(1, 0, 1), "turn": game.actor.rotation.y, "auto": true, "share": 0.0, "phase": 0, "act": ""}
	game.fx.play("squeak" if it.how in ["chew", "tug"] else game.voice(pet))


func _input(e: InputEvent) -> void:
	if !visible or job.is_empty() or job.kind == "romp":
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pressed = e.pressed and !tray.get_global_rect().has_point(e.position)
		finger = e.position
	elif e is InputEventMouseMotion:
		var before := finger
		finger = e.position
		if pressed and !job.auto and job.kind not in ["nails", "vax"] and over(finger):
			forward(finger.distance_to(before) / {"bath": 1300.0, "comb": 1100.0, "clip": 1700.0}[job.kind])


func over(at: Vector2) -> bool:
	for p in ["back", "chest", "neck", "ear", "hpL", "fpL"]:
		if spot(p).distance_to(at) < 105:
			return true
	return false


# Something moved on: the coat, foam and hair follow, and what comes off falls to the floor.
func forward(more: float) -> void:
	var pet_: Node3D = game.actor
	var before := float(job.share)
	job.share = minf(1, before + more)
	var u: float = job.share
	match job.kind:
		"bath":
			if job.phase == 0:
				pet_.state.wet = minf(1, u * 3)
				pet_.state.foam = u * .95
				pet_.state.dirt = float(job.dirt) * (1 - u)
				spray("bubbles", tool.global_position, Color(.95, .99, 1, .9))
			elif job.phase == 1:
				pet_.state.foam = .95 * (1 - u)
				spray("water", tool.global_position, Color(.62, .87, .97, .85))
			pet_.paint()
		"comb":
			pet_.state.dirt = float(job.dirt) * (1 - u * .4)
			spray("tufts", tool.global_position, Color(pet_.breed.coat))
			pet_.paint()
		"clip":
			pet_.state.hair = float(job.from) * (1 - u)
			spray("tufts", tool.global_position, Color(pet_.breed.coat))
			pet_.paint()
	if int(before * 7) != int(u * 7):
		game.fx.play({"bath": "splash", "clip": "snip", "comb": "brush"}.get(job.kind, "leaf"))
	if u >= 1:
		next()


func next() -> void:
	if job.kind == "bath" and job.phase == 0:
		job.phase = 1
		job.share = 0.0
		tool.mesh = Kit.mesh("t_shower")
		hint = words("Skyll av skummet", "Rinse off the foam")
		return
	finish()


func finish() -> void:
	var done := job
	job = {}
	hint = ""
	tool.visible = false
	for k: String in drops:
		drops[k].emitting = false
	send(done.act)
	game.fx.play("done")
	game.fx.burst(spot("back"), Look.GOLD, 18)
	var pet_: Node3D = game.actor
	pet_.joy = 1.6
	pet_.greet = 1.6
	if done.kind == "clip":
		pet_.state.style = String(done.act).get_slice(":", 2)
		pet_.state.hair = 0.0
		pet_.paint()
	if done.kind == "bath" and !game.reduced and DisplayServer.get_name() != "headless":
		# A good shake, then dry.
		pet_.pose = "shake"
		pet_.joy = 0.0
		showing = 1.7
		spray("water", pet_.spot("back"), Color(.62, .87, .97, .85))
		var t := create_tween()
		t.tween_method(func(v):
			pet_.state.wet = v
			pet_.state.foam = 0.0
			pet_.paint()
		, 1.0, 0.0, 1.6)


# Water, bubbles and tufts of hair in the air.
func spray(kind: String, at: Vector3, color: Color) -> void:
	if game.reduced or DisplayServer.get_name() == "headless":
		return
	if !drops.has(kind):
		var p := CPUParticles3D.new()
		game.room.add_child(p)
		var shape: PrimitiveMesh = SphereMesh.new()
		shape.radius = .5
		shape.height = 1.0
		shape.radial_segments = 10
		shape.rings = 6
		p.mesh = shape
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = .25
		p.material_override = mat
		p.local_coords = false
		p.amount = {"water": 70, "bubbles": 34, "tufts": 44}[kind]
		p.lifetime = {"water": .7, "bubbles": 1.7, "tufts": 1.5}[kind]
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = {"water": .10, "bubbles": .16, "tufts": .09}[kind]
		p.direction = {"water": Vector3(0, -1, -.4), "bubbles": Vector3(0, 1, .3), "tufts": Vector3(0, .5, 1)}[kind]
		p.spread = {"water": 24.0, "bubbles": 60.0, "tufts": 70.0}[kind]
		p.initial_velocity_min = {"water": 1.6, "bubbles": .15, "tufts": .3}[kind]
		p.initial_velocity_max = {"water": 2.6, "bubbles": .5, "tufts": .9}[kind]
		p.gravity = {"water": Vector3(0, -6, 0), "bubbles": Vector3(0, .25, 0), "tufts": Vector3(0, -1.5, 0)}[kind]
		p.scale_amount_min = {"water": .010, "bubbles": .018, "tufts": .012}[kind]
		p.scale_amount_max = {"water": .024, "bubbles": .062, "tufts": .034}[kind]
		if kind == "tufts":
			p.angular_velocity_max = 260
		drops[kind] = p
	var q: CPUParticles3D = drops[kind]
	q.global_position = at
	q.color = color
	q.emitting = true
	q.set_meta("until", clock + .22)


func under(at: Vector2) -> Vector3:
	var cam: Camera3D = game.camera
	var middle: Vector3 = game.actor.spot("back")
	return cam.project_position(at, maxf(1, (middle - cam.global_position).dot(-cam.global_basis.z) - .36))


func _process(dt: float) -> void:
	if !visible:
		return
	clock += dt
	for k: String in drops:
		if clock > float(drops[k].get_meta("until", 0)):
			drops[k].emitting = false
	if showing > 0:
		showing -= dt
		if !job.is_empty() and job.kind == "romp":
			dance(dt)
		if showing <= 0:
			toy.visible = false
			game.actor.speed = 0.0
			if !job.is_empty() and job.kind == "romp":
				game.actor.position = job.home
				game.actor.rotation.y = job.turn
			job = {}
			game.actor.pose = "sit" if tab == "play" or tab == "food" else "stand"
	elif !job.is_empty():
		work(dt)
	queue_redraw()


func work(dt: float) -> void:
	var cam: Camera3D = game.camera
	var toward: Vector3 = (cam.global_position - game.actor.spot("back")).normalized()
	var at := under(finger)
	match job.kind:
		"nails", "vax":
			var where: Vector3 = game.actor.spot(PAWS[int(job.phase)] if job.kind == "nails" else "neck")
			var near: bool = job.auto or pressed and finger.distance_to(cam.unproject_position(where)) < 90
			if near:
				at = where + toward * .13
				job.share += dt / (.55 if job.kind == "nails" else 1.3)
				if job.share >= 1:
					job.share = 0.0
					game.fx.play("snip" if job.kind == "nails" else "pop")
					game.fx.burst(cam.unproject_position(where), Color("fff6e2"), 6)
					if job.kind == "nails" and job.phase < 3:
						job.phase += 1
					else:
						finish()
						return
			tool.look_at_from_position(tool.global_position, where, Vector3.UP, true)
		_:
			if job.auto:
				at = game.actor.spot("back") + toward * .34 + cam.global_basis.x * sin(clock * 5.2) * .42 + Vector3(0, .20 * sin(clock * 2.3), 0)
				forward(dt / 2.4)
				if job.is_empty():
					return
			tool.look_at_from_position(tool.global_position, game.actor.spot("back"), Vector3.UP, true)
	if job.kind == "bath" and job.phase == 1:
		at += Vector3(0, .34, 0)
	tool.global_position = tool.global_position.lerp(at, 1 - exp(-dt * 18))
	if job.kind == "clip":
		tool.rotation.z += sin(clock * 22) * .12
	game.actor.gaze = Vector2(clampf((tool.global_position - game.actor.global_position).x * .3, -.4, .4), 0)


# Play that looks like play: chase, bat, chew, tug, hunt, splash and roll.
func dance(dt: float) -> void:
	var pet_: Node3D = game.actor
	var t := 5.2 - showing
	var home: Vector3 = job.home
	var nose: Vector3 = pet_.spot("mouth")
	match job.how:
		"chase", "roll":
			var u := sin(t * 1.5)
			var x := u * 1.15
			toy.global_position = home + Vector3(x + .5 * signf(cos(t * 1.5)), .16 + absf(sin(t * 5.0)) * (.34 if job.how == "chase" else .02), .15)
			toy.rotation = Vector3(0, 0, -x * 5)
			pet_.position = home + Vector3(x * .75, 0, 0)
			pet_.rotation.y = lerp_angle(pet_.rotation.y, 1.35 * signf(cos(t * 1.5)), minf(1, dt * 7))
			pet_.pose = "stand"
			pet_.speed = absf(cos(t * 1.5)) * 1.5
		"bat":
			toy.global_position = pet_.spot("eyes") + Vector3(sin(t * 3.1) * .22, .30 + sin(t * 4.3) * .10, .22)
			toy.rotation = Vector3(0, t, sin(t * 6) * .3)
			pet_.pose = "beg" if fmod(t, 2.2) > .8 else "paw"
		"hunt":
			var jump := fmod(t, 1.8)
			toy.global_position = home + Vector3(.55 + .12 * sin(t * 9), .10, .45)
			pet_.pose = "crouch" if jump < 1.25 else "bow"
			pet_.joy = .4 if jump > 1.25 else 0.0
		"splash":
			toy.global_position = home + Vector3(.5, .12, .5)
			spray("water", toy.global_position + Vector3(0, .5, 0), Color(.62, .87, .97, .85))
			pet_.pose = "bow" if fmod(t, 1.4) > .7 else "stand"
			pet_.joy = .5
		_:
			# Chew and tug: held in the mouth, with a playful pull.
			toy.global_position = nose + Vector3(0, -.02, .05)
			toy.rotation = Vector3(0, pet_.rotation.y + PI / 2, sin(t * (13 if job.how == "tug" else 5)) * .35)
			pet_.pose = "bow" if job.how == "tug" else "lie"
			pet_.gaze = Vector2(sin(t * (12 if job.how == "tug" else 4)) * .3, 0)
	if fmod(t, 1.3) < dt:
		game.fx.fly("u_heart", 1, spot("ear"), spot("ear") - Vector2(randf_range(-60, 60), 100))


func _draw() -> void:
	if job.is_empty() or job.kind == "romp":
		return
	var wide := Look.TITLE.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 60
	var r := Rect2((size.x - wide) / 2, 12 + game.edge.position.y, wide, 66)
	draw_style_box(Look.plate(Color("fff8e4"), 18), r)
	draw_string(Look.TITLE, r.position + Vector2(30, 30), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Look.INK)
	var bar := Rect2(r.position + Vector2(30, 40), Vector2(wide - 60, 14))
	draw_style_box(Look.Sheet.new().add(Look.RIM, 7).add(Color("d9c08c"), 6, Vector4(2, 2, 2, 2)), bar)
	var share: float = (float(job.phase) + float(job.share)) / {"bath": 2.0, "nails": 4.0}.get(job.kind, 1.0)
	if share > .03:
		draw_style_box(Look.Sheet.new().add(Look.GREEN, 5), Rect2(bar.position + Vector2(2, 2), Vector2((bar.size.x - 4) * minf(1, share), 10)))
	if job.kind in ["nails", "vax"]:
		var at := spot(PAWS[int(job.phase)] if job.kind == "nails" else "neck")
		draw_arc(at, 34 + 4 * sin(clock * 5), 0, TAU, 36, Color(Look.RIM, .5), 10, true)
		draw_arc(at, 34 + 4 * sin(clock * 5), 0, TAU, 36, Color.WHITE, 5, true)
		draw_arc(at, 34 + 4 * sin(clock * 5), -PI / 2, -PI / 2 + TAU * minf(1, float(job.share)), 36, Look.GOLD, 8, true)
