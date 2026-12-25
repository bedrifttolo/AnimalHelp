extends Control
# What is always on screen: level and experience top left, coins and diamonds top right, the current
# goal and a few round buttons down the left side, the shop bottom left and friends bottom right.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Farm = preload("res://domain/farm.gd")
const Life = preload("res://domain/life.gd")
const Heart = preload("res://views/heart.gd")
var game: Node
var edge := Rect2()
var values := {"xp": 0.0, "coins": 0.0, "gems": 0.0}
var target := {"xp": 0.0, "coins": 0.0, "gems": 0.0}
var bounce := {"xp": 0.0, "coins": 0.0, "gems": 0.0}
var portrait := preload("res://views/portrait.gd").new()
var primed := false
# In the care room only the numbers at the top are shown.
var bare := false
# In the clinic and the other rooms: also the way back to the island, the notebook and the settings.
var rooms := false
var pill := Look.Sheet.new().add(Color(.1, .06, .02, .25), 17, Vector4(0, 3, 0, 0)).add(Look.RIM, 17).add(Color("fff4d8"), 15, Vector4(2, 2, 2, 2)).add(Color("ead29d"), 14, Vector4(3, 3, 3, -.55))
var well := Look.Sheet.new().add(Look.RIM, 14).add(Color("6b4a2c"), 12, Vector4(2, 2, 2, 2))
var fill := Look.Sheet.new().add(Color("2d86cf"), 11).add(Color("58b9f5"), 11, Vector4(0, 0, 0, 5)).add(Color(1, 1, 1, .35), 8, Vector4(4, 3, 4, -.62))
var chip := Look.Sheet.new().add(Color(.1, .06, .02, .25), 18, Vector4(0, 4, 0, 0)).add(Look.RIM, 18).add(Color("b97b3e"), 16, Vector4(3, 3, 3, 3)).add(Color("fbeec9"), 13, Vector4(6, 6, 6, 7))
var chip_done := Look.Sheet.new().add(Color(.1, .06, .02, .25), 18, Vector4(0, 4, 0, 0)).add(Look.RIM, 18).add(Color("4d8f2a"), 16, Vector4(3, 3, 3, 3)).add(Color("d8f2a8"), 13, Vector4(6, 6, 6, 7))
var left: Dictionary = {}
var right: Dictionary = {}
var more: Dictionary = {}
var goal := Button.new()
var goal_text: Label
var heart_level: Label
var goal_state: Dictionary = {}
var barn_seen := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(goal)
	for state in ["normal", "hover", "pressed", "focus"]:
		goal.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	goal.pressed.connect(func(): game.goal_tapped())
	goal_text = Look.words(goal, "", 15)
	goal_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	resized.connect(layout)


func setup() -> void:
	for b: Array in [["tasks", "u_goal"], ["crowd", "u_paw"], ["island", "u_map"]]:
		left[b[0]] = add(b[0], b[1], 56)
	left["feast"] = add("feast", "u_f_christmas", 58, Look.GOLD)
	left["heart"] = add("heart", "u_heart", 56)
	left["shop"] = add("shop", "u_shop", 88, Look.GOLD)
	left["edit"] = add("edit", "u_move", 62)
	var me := Button.new()
	add_child(me)
	me.custom_minimum_size = Vector2(60, 60)
	me.size = me.custom_minimum_size
	for state in ["normal", "hover", "pressed", "focus"]:
		me.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	me.pressed.connect(func(): game.act("me"))
	add_child(portrait)
	portrait.frame(me, {}, 60)
	left["me"] = me
	right["friends"] = add("friends", "u_friends", 72)
	right["album"] = add("album", "u_book", 58)
	right["badges"] = add("badges", "u_trophy", 58)
	right["settings"] = add("settings", "u_gear", 46)
	right["whistle"] = add("whistle", "u_whistle", 58)
	right["harbor"] = add("harbor", "u_house", 62)
	right["book"] = add("book", "u_paw", 62)
	right["event"] = add("event", "u_event", 64, Look.GOLD)
	right["family"] = add("families", "u_family", 64, Look.GOLD)
	for k in ["coins", "gems"]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(34, 34)
		b.size = Vector2(34, 34)
		Look.dress(b, Look.GREEN, 12, 2, 2)
		add_child(b)
		Look.picture(b, "u_plus", 18).position = Vector2(8, 5)
		b.pressed.connect(func(): game.act("gems"))
		more[k] = b
	heart_level = Look.words(left.heart, "1", 19, Color.WHITE, true)
	heart_level.name = "Level"
	heart_level.size = Vector2(56, 44)
	heart_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heart_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	setup_text()
	layout()


# After a change of text size.
func setup_text() -> void:
	goal_text.add_theme_font_size_override("font_size", 17 if Look.large else 15)
	for group in [left, right]:
		for k: String in group:
			for l in group[k].get_children():
				if l is Label and l != heart_level:
					l.add_theme_font_size_override("font_size", 17 if Look.large else 15)


func add(action: String, picture: String, size_: float, color := Look.CREAM) -> Button:
	var b := Look.round_button(self, picture, " ", size_, color)
	b.pressed.connect(func(): game.act(action))
	return b


# The button under a finger, also when an open tray lies on top of it.
func button_at(at: Vector2) -> Button:
	if !is_visible_in_tree():
		return null
	for b: Button in left.values() + right.values() + more.values() + [goal]:
		if b.visible and !b.disabled and b.get_global_rect().has_point(at):
			return b
	return null


func layout() -> void:
	if left.is_empty():
		return
	var x := edge.position.x + 14
	var end := size - Vector2(edge.size.x + 14, edge.size.y + 14)
	var y := edge.position.y + 86
	goal.position = Vector2(x, y)
	goal.size = Vector2(236, 62)
	goal_text.position = Vector2(56, 7)
	goal_text.size = Vector2(170, 36)
	y += 74
	for k in ["tasks", "crowd", "island"]:
		left[k].position = Vector2(x + 2, y)
		y += 66
	left.me.position = Vector2(edge.position.x + 290, edge.position.y + 12)
	left.heart.position = Vector2(edge.position.x + 358, edge.position.y + 14)
	left.feast.position = Vector2(x + 1, y)
	left.shop.position = Vector2(x, end.y - 88)
	left.edit.position = Vector2(x + 98, end.y - 64)
	right.friends.position = Vector2(end.x - 72, end.y - 72)
	right.album.position = Vector2(end.x - 140, end.y - 60)
	right.badges.position = Vector2(end.x - 66, end.y - 142)
	right.settings.position = Vector2(end.x - 46, edge.position.y + 98)
	right.whistle.position = Vector2(x + 172, end.y - 60)
	right.harbor.position = Vector2(end.x - 62, edge.position.y + 160)
	right.book.position = Vector2(x + 6, y - 206)
	right.event.position = Vector2(end.x - 64, edge.position.y + 160)
	right.family.position = Vector2(end.x - 64, edge.position.y + 240)
	more.coins.visible = false
	more.gems.position = spot("gems") + Vector2(-160, -17)


func spot(what: String) -> Vector2:
	match what:
		"xp":
			return Vector2(edge.position.x + 46, edge.position.y + 42)
		"coins":
			return Vector2(size.x - edge.size.x - 34, edge.position.y + 30)
		"gems":
			return Vector2(size.x - edge.size.x - 34, edge.position.y + 70)
	return Vector2(size.x / 2 - 96, edge.position.y + 30)


func names() -> void:
	var words := {
		"tasks": ["Oppdrag", "Tasks"], "crowd": ["Dyrene", "Animals"], "island": ["Kart", "Map"], "shop": ["Butikk", "Shop"], "heart": ["Godhet", "Kindness"],
		"edit": ["Innred", "Decorate"], "friends": ["Venner", "Friends"], "album": ["Album", "Album"], "badges": ["Merker", "Badges"],
		"settings": ["", ""], "whistle": ["Fløyte", "Whistle"], "harbor": ["Hjem", "Island"], "book": ["", ""], "event": ["", ""], "family": ["Familie", "Family"], "feast": ["", ""]
	}
	for group in [left, right]:
		for k: String in group:
			for l in group[k].get_children():
				if l is Label and l != heart_level:
					l.text = Lang.at(words[k])


# instant: no counting up, for the first state after start.
func refresh(instant := false) -> void:
	var s: Dictionary = game.s
	if s.is_empty():
		return
	names()
	for group in [left, right]:
		for k: String in group:
			group[k].visible = !bare and k not in ["harbor", "book", "feast"]
	if rooms and game.menu == "":
		var step := int(s.step)
		right.settings.visible = true
		right.harbor.visible = int(s.caseNo) > 0 and step < 14
		right.book.visible = step > 0 and step < 14
		for l in right.book.get_children():
			if l is Label:
				l.text = game.title_for(int(s.caseNo))
		Look.badge(right.book, 0, "%d/3" % s.get("clues", []).size() if step > 0 else "")
	for k: String in target:
		target[k] = float(s.get(k, 0))
		if instant or !primed or game.reduced:
			values[k] = target[k]
	primed = true
	if !s.has("farm"):
		return
	goal_state = Farm.goal(s, game.current_level())
	goal.visible = !goal_state.is_empty() and !bare
	if goal.visible:
		goal_text.text = Lang.of(goal_state.goal)
	var tasks: Dictionary = s.get("tasks", {})
	var ready := int(tasks.get("events", []).size() >= 3 and !tasks.get("claimed", false)) + int(int(tasks.get("days", 0)) >= 5 and !tasks.get("bonus", false))
	ready += s.get("today", {}).get("list", []).filter(func(t): return !t.done and int(t.got) >= int(t.n)).size() + s.get("quick", []).filter(func(t): return int(t.i) >= 0 and int(t.got) >= int(t.n)).size()
	Look.badge(left.tasks, ready + s.get("offers", []).size())
	Look.badge(left.crowd, s.get("residents", []).filter(func(c): return !c.get("partner", false) and (game.waiting(c) and int(c.step) != 10 or c.get("asks", []).any(func(k): return k not in ["zoom", "extra"]))).size())
	var plan: Dictionary = s.get("fest", {})
	left.feast.visible = plan.get("now", "") != "" and !bare
	if left.feast.visible:
		var days := ceili((int(plan.until) - game.api.now()) / 86400.0)
		for c in left.feast.get_children():
			if c is TextureRect:
				c.texture = Look.icon("u_f_" + plan.now)
			elif c is Label:
				c.text = Lang.say("%d dager", "%d days") % days if days > 1 else Lang.say("Siste dag", "Last day")
	# It begins when the first friend has a home.
	left.heart.visible = !bare and s.get("heart", {}).has("level") and (int(s.caseNo) > 0 or int(s.step) >= 14)
	Look.badge(left.heart, Heart.ready(s), "")
	heart_level.text = str(int(s.get("heart", {}).get("level", 1)))
	portrait.show_in(left.me.get_child(0).get_child(0), s.get("me", {}))
	Look.badge(left.me, 0, "" if s.has("me") else "!")
	right.event.visible = s.has("event") and !bare
	right.family.visible = s.has("family") and !bare
	if s.has("event"):
		var picture: String = game.work.SIGHTS.get(s.event.id, "u_event").trim_prefix("d_")
		for t in right.event.get_children():
			if t is TextureRect:
				t.texture = Look.icon(picture if Look.has(picture) else "u_event")
		var left_ := int(s.event.left)
		Look.badge(right.event, left_ if left_ > 1 else 0, "!" if left_ <= 1 else "")
	Look.badge(right.badges, Farm.badges_ready(s, game.current_level()))
	Look.badge(right.album, s.get("album", []).filter(func(p): return p.has("send") and !p.get("read", true) and game.api.now() >= int(p.send)).size())
	Look.badge(right.friends, s.get("social", {}).get("incoming", []).size() + s.get("social", {}).get("mail", []).size())
	queue_redraw()


# The heart gets a little bigger when somebody has been kind.
func beat() -> void:
	var b: Button = left.heart
	b.pivot_offset = b.size / 2
	var t := b.create_tween()
	t.tween_property(b, "scale", Vector2(1.22, 1.22), .1)
	t.tween_property(b, "scale", Vector2.ONE, .25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hit(what: String) -> void:
	bounce[what] = 1.0


func _process(dt: float) -> void:
	if !is_visible_in_tree():
		return
	for k: String in values:
		values[k] = move_toward(values[k], target[k], maxf(absf(target[k] - values[k]) * dt * 5, dt * 12))
		bounce[k] = maxf(0, bounce[k] - dt * 3.2)
	barn_seen = maxf(0, barn_seen - dt)
	queue_redraw()


func text(t: String, at: Vector2, size_: int, color := Color.WHITE, outline := 7, wide := -1.0) -> void:
	var align := HORIZONTAL_ALIGNMENT_CENTER if wide > 0 else HORIZONTAL_ALIGNMENT_LEFT
	if outline:
		draw_string_outline(Look.TITLE, at, t, align, wide, size_, outline, Look.RIM)
	draw_string(Look.TITLE, at, t, align, wide, size_, color)


func image(name: String, at: Vector2, r: float) -> void:
	draw_texture_rect(Look.icon(name), Rect2(at - Vector2(r, r), Vector2(r, r) * 2), false)


static func grouped(n: int) -> String:
	var t := str(n)
	for i in range(t.length() - 3, 0, -3):
		t = t.insert(i, " ")
	return t


func _draw() -> void:
	if game.s.is_empty():
		return
	var o := Vector2(edge.position.x + 14, edge.position.y + 14)
	var level := Life.level_of(values.xp)
	var from := Life.xp_at(level)
	var to := Life.xp_at(level + 1) if level < Life.Data.TOP else from + 1
	var share := clampf((values.xp - from) / float(maxi(1, to - from)), 0, 1)
	var bar := Rect2(o.x + 44, o.y + 12, 194, 30)
	draw_style_box(well, bar)
	if share > .03:
		draw_style_box(fill, Rect2(bar.position + Vector2(3, 3), Vector2((bar.size.x - 6) * share, bar.size.y - 6)))
	text("%s / %s" % [grouped(int(values.xp) - from), grouped(to - from)] if level < Life.Data.TOP else str(Life.Data.TOP), bar.position + Vector2(18, 21), 15, Color.WHITE, 6, bar.size.x - 22)
	image("u_star", spot("xp") - Vector2(0, 2), 36 + bounce.xp * 6)
	text(str(level), spot("xp") + Vector2(-30, 9), 25, Color.WHITE, 8, 60)
	# How many animals live here, just under the bar.
	var room: Dictionary = game.s.get("places", {"used": 0, "total": 2})
	var tag := Rect2(o.x + 66, o.y + 44, 92, 25)
	draw_style_box(pill, tag)
	image("u_home", tag.position + Vector2(17, 11), 12)
	draw_string(get_theme_default_font(), tag.position + Vector2(33, 18), "%d / %d" % [room.used, room.total], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.INK)
	for k: String in ["coins", "gems"]:
		var at := spot(k)
		var r := Rect2(at.x - 126, at.y - 16, 128, 32)
		draw_style_box(pill, r)
		draw_string(get_theme_default_font(), r.position + Vector2(8, 22), grouped(int(values[k])), HORIZONTAL_ALIGNMENT_RIGHT, 94, 20, Look.INK)
		image("u_coin" if k == "coins" else "u_gem", at, 21 + bounce[k] * 6)
	if goal.visible:
		var done: bool = goal_state.got >= goal_state.need
		var r := Rect2(goal.position, goal.size)
		var push := absf(sin(Time.get_ticks_msec() * .004)) * 2.0 if done and !game.reduced else 0.0
		draw_style_box(chip_done if done else chip, r.grow(push))
		image("u_check" if done else picture_of(goal_state.goal), r.position + Vector2(31, 29), 21)
		var line := Rect2(r.position + Vector2(56, 43), Vector2(118, 11))
		draw_style_box(well, line)
		draw_style_box(fill, Rect2(line.position + Vector2(2, 2), Vector2((line.size.x - 4) * maxf(.06, goal_state.got / float(goal_state.need)), 7)))
		draw_string(get_theme_default_font(), line.position + Vector2(124, 11), "%d/%d" % [goal_state.got, goal_state.need], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.INK)
	# The storage shows itself while something goes in or out.
	if barn_seen > 0 and game.s.has("farm"):
		var a := minf(1, barn_seen * 3)
		draw_set_transform(Vector2(0, -60 * (1 - a)))
		var r := Rect2(size.x / 2 - 100, edge.position.y + 16, 220, 30)
		draw_style_box(well, r)
		var used := float(game.s.farm.get("used", 0)) / float(game.s.farm.get("room", 60))
		draw_style_box(fill, Rect2(r.position + Vector2(3, 3), Vector2((r.size.x - 6) * clampf(used, .06, 1), r.size.y - 6)))
		text("%d / %d" % [game.s.farm.used, game.s.farm.room], r.position + Vector2(0, 21), 16, Color.WHITE, 6, r.size.x)
		image("w_barn", r.position + Vector2(-2, 13), 24)
		draw_set_transform(Vector2.ZERO)


func picture_of(g: Dictionary) -> String:
	var part: PackedStringArray = g.stat.split(":")
	if part.size() > 1 and ResourceLoader.exists("res://art/icons/g_%s.png" % part[1]):
		return "g_" + part[1]
	if part[0] == "wish":
		return {"cuddle": "u_heart", "play": "u_play", "food": "u_hungry", "toy": "y_tennis", "cozy": "u_cold", "treat": "g_biscuit"}.get(part[1], "u_heart")
	if part[0] == "groom":
		return {"bath": "u_soap", "comb": "u_comb", "vax": "u_vaccine", "clip": "u_hair", "nails": "u_nails", "play": "u_play", "feed": "u_hungry", "tuck": "g_blanket"}.get(part[1], "u_heart")
	if part.size() > 1 and part[0] == "own":
		return "w_" + part[1]
	return {
		"today": "u_check", "quick": "u_clock", "dig": "u_gift", "litter": "u_family", "mix": "pet_labradoodle", "grown": "u_star",
		"ticket": "w_orders", "guest": "u_friends", "intake": "u_paw", "home": "u_home", "care": "u_heart", "ferry": "u_ferry",
		"crate": "u_ferry", "fill": "w_dish", "groom": "u_soap", "house": "u_house", "clear": "u_forest", "toys": "y_tennis", "dress": "u_hanger",
		"event": "u_event", "adopted": "u_family", "gift": "u_gift", "named": "u_name", "barn": "w_barn", "beds": "soil", "built": "u_build", "decor": "u_shop", "level": "u_star", "homecat": "cathouse", "homedog": "doghouse", "reap": "u_basket", "make": "w_pot",
		"take": "w_net", "rare": "u_gem", "tier3": "u_tools", "works": "u_worker", "letters": "u_mail", "earned": "u_coins", "maps": "u_map"
	}.get(part[0], "u_goal")
