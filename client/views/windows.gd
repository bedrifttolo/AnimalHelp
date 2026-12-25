extends Control
# Windows in the middle of the screen: a wooden board with the name, a red cross, tabs and cards.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Farm = preload("res://domain/farm.gd")
const Goods = preload("res://domain/goods.gd")
const Ground = preload("res://domain/ground.gd")
const Levels = preload("res://domain/levels.gd")
const Buildings = preload("res://domain/buildings.gd")
const Families = preload("res://domain/families.gd")
const Stories = preload("res://domain/stories.gd")
const Life = preload("res://domain/life.gd")
const WINDOWS = ["shop", "orders", "barn", "ferry", "tasks", "badges", "heart", "boards", "levelup", "greeting", "nation", "me", "house", "crowd", "nursery", "arrivals", "event", "families", "suitors", "adopthere", "gems", "friends", "gift", "name", "settings", "remind", "account", "howto", "gate", "purse", "counting", "person", "report", "partner"]
# These open in the clinic and on the pier too.
# What stands for a surprise that has nothing to tap on the map.
const PICTURES = {
	"picky": "u_hungry", "indoors": "y_tennis", "blizzard": "ev_snow", "photoday": "ev_camera", "bigorder": "w_orders", "market": "u_basket",
	"openday": "u_friends", "stickyburrs": "u_soap", "wishday": "u_heart", "bark": "pet_beagle", "bignight": "u_bolt", "bones": "g_broth",
	"influencer": "ev_camera", "dusk": "pet_husky", "toysgift": "y_tennis", "vetstudent": "u_vaccine", "ducklings": "pond", "radio": "u_music",
	"fog": "westlight", "moose": "u_forest", "storage": "w_barn", "snowman": "ev_snow", "firstwarm": "sunbed", "secret": "u_heart",
	"mother": "g_blanket", "mud": "u_dirty", "heat": "u_hot", "vetday": "u_vaccine", "sick": "g_tea"
}
const ANYWHERE = ["suitors", "adopthere", "me", "settings", "name", "account", "howto"]
var mirror := preload("res://views/mirror.gd").new()
var social := preload("res://views/social.gd").new()
var nursery := preload("res://views/nursery.gd").new()
var arrivals := preload("res://views/arrivals.gd").new()
var estate := preload("res://views/estate.gd").new()
var matching := preload("res://views/matching.gd").new()
var heart := preload("res://views/heart.gd").new()
const TABS = [
	["feast", "u_f_christmas", "Høytid", "Season"],
	["build", "b07", "Bygg", "Buildings"], ["work", "w_oven", "Arbeid", "Workshops"], ["crew", "u_worker", "Hjelpere", "Helpers"],
	["food", "g_wetdog", "Mat", "Food"], ["toys", "y_tennis", "Leker", "Toys"], ["wear", "e_beanie", "Klær", "Clothes"], ["dog", "doghouse", "Hund", "Dogs"],
	["cat", "cattree", "Katt", "Cats"], ["play", "seesaw", "Lek", "Play"], ["people", "picnic", "Besøk", "Visitors"],
	["green", "flowerbed", "Hage", "Garden"], ["path", "fence", "Gjerder", "Fences"], ["flag", "petflag", "Flagg", "Flags"], ["rare", "u_gem", "Sjeldent", "Rare"], ["island", "u_map", "Øyer", "Islands"],
	["style", "g_bow", "Halsbånd", "Collars"]
]
var game: Node
var tab := "build"
var garland := preload("res://views/garland.gd").new()
var pick := 0
var building := ""
var good := ""
var news := 1
var sure := ""
var frame := PanelContainer.new()
var body := VBoxContainer.new()
var sign_ := PanelContainer.new()
var sign_text: Label
var cross := Button.new()
var tabs := HBoxContainer.new()
var scrolls: Dictionary = {}
var now_shown := ""
var second := 0
var timers: Array = []


func _ready() -> void:
	# Long words find their second line a moment later, and then the window is taller than when it was placed.
	frame.resized.connect(func(): if visible and !frame.size.is_equal_approx(placed): place.call_deferred(false))
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	visible = false
	add_child(tabs)
	tabs.add_theme_constant_override("separation", 3)
	add_child(frame)
	frame.add_theme_stylebox_override("panel", Look.window())
	frame.add_child(body)
	body.add_theme_constant_override("separation", 8)
	add_child(sign_)
	sign_.add_theme_stylebox_override("panel", Look.board())
	sign_.mouse_filter = MOUSE_FILTER_IGNORE
	sign_text = Look.words(sign_, "", 27, Color.WHITE, true)
	add_child(garland)
	move_child(garland, sign_.get_index())
	garland.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(cross)
	cross.size = Vector2(52, 52)
	Look.dress(cross, Look.RED, 26, 4, 4)
	Look.picture(cross, "u_cross", 26).position = Vector2(13, 10)
	cross.get_child(0).modulate = Color(3, 3, 3)
	cross.pressed.connect(func(): game.act("close"))


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func named(it: Dictionary) -> String:
	return Lang.of(it)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		game.act("close")


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(.05, .07, .09, .48))


func show_window(name: String) -> void:
	var opening := now_shown != name
	now_shown = name
	timers.clear()
	for p in [body, tabs]:
		for c in p.get_children():
			p.remove_child(c)
			c.queue_free()
	visible = true
	var wide := 860.0
	var high := 0.0
	match name:
		"shop":
			wide = 940
			high = shop()
		"orders":
			wide = 900
			high = orders()
		"barn":
			high = barn()
		"ferry":
			high = ferry()
		"tasks":
			high = tasks()
		"badges":
			high = badges()
		"heart", "boards":
			heart.w = self
			heart.game = game
			# The lists know friends by name, also when the window with friends has not been open.
			social.w = self
			social.game = game
			high = heart.show(name)
		"levelup":
			wide = 640
			high = levelup()
		"nation":
			high = nation()
		"me":
			wide = 1112
			mirror.w = self
			mirror.game = game
			high = mirror.show()
		"greeting":
			wide = 640
			high = greeting()
		"house":
			wide = 640
			high = house()
		"crowd":
			high = crowd()
		"nursery":
			nursery.w = self
			nursery.game = game
			high = nursery.show()
		"arrivals":
			arrivals.w = self
			arrivals.game = game
			high = arrivals.show()
		"event":
			wide = 620
			high = event()
		"families", "suitors", "adopthere":
			wide = 900
			matching.w = self
			matching.game = game
			high = matching.show(name)
		"gems":
			wide = 900
			high = gems()
			game.price_tags()
			game.film_shelf()
		"friends", "gift", "name", "settings", "remind", "account", "howto":
			wide = {"remind": 680, "howto": 900, "friends": 860, "gift": 860, "name": 620, "settings": 860, "account": 620}[name]
			social.w = self
			social.game = game
			high = social.show(name)
		"gate", "purse", "counting", "person", "report", "partner":
			wide = {"gate": 620, "purse": 780, "counting": 680, "person": 520, "report": 620, "partner": 780}[name]
			high = game.grown.show(name)
	frame.size = Vector2(wide, 0)
	frame.custom_minimum_size = Vector2(wide, high)
	frame.reset_size()
	place.call_deferred(opening)


var placed := Vector2.ZERO


func place(opening: bool) -> void:
	frame.reset_size()
	tabs.reset_size()
	placed = frame.size
	var middle := Vector2(size.x / 2, size.y / 2 + (24 if tabs.get_child_count() else 10))
	# Large letters and long words can make a window taller than the phone. Then all of it becomes a little smaller,
	# so every button can still be reached.
	# The cross hangs a little outside the corner.
	var room := size - Vector2(38, 86 if tabs.get_child_count() else 48)
	frame.scale = Vector2.ONE * minf(1.0, minf(room.x / frame.size.x, room.y / frame.size.y))
	var real := frame.size * frame.scale
	frame.position = (middle - real / 2).round()
	frame.position.y = minf(frame.position.y, size.y - 6 - real.y)
	sign_.reset_size()
	sign_.position = Vector2(middle.x - sign_.size.x / 2, frame.position.y - 24)
	cross.position = Vector2(frame.position.x + real.x - 38, frame.position.y - 14)
	tabs.position = Vector2(middle.x - tabs.size.x / 2, frame.position.y - tabs.size.y + 4)
	if tabs.get_child_count():
		sign_.position.y = maxf(4, tabs.position.y - sign_.size.y + 2)
	garland.still = game.reduced
	garland.hang(game.s.get("feast", ""), Rect2(frame.position, real), maxf(sign_.size.x, tabs.size.x if tabs.get_child_count() else 0.0) / 2 + 10)
	if opening and !game.reduced:
		pivot_offset = size / 2
		scale = Vector2(.86, .86)
		modulate.a = .3
		var t := create_tween().set_parallel()
		t.tween_property(self, "scale", Vector2.ONE, .24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(self, "modulate:a", 1.0, .12)


func shut_unless(menu: String) -> void:
	if menu not in WINDOWS:
		shut()


func shut() -> void:
	visible = false
	now_shown = ""
	sure = ""


func _process(_dt: float) -> void:
	if !visible or game.api.now() == second:
		return
	second = game.api.now()
	for t: Array in timers:
		if is_instance_valid(t[0]):
			t[0].text = t[2] % Look.clock(int(t[1]) - second, game.en)
			if int(t[1]) == second:
				game.quiet_load()


func countdown(parent: Node, end: int, form := "%s", size_ := 18) -> Label:
	var l := Look.words(parent, form % Look.clock(end - game.api.now(), game.en), size_)
	timers.append([l, end, form])
	return l


func board_title(t: String) -> void:
	sign_text.text = t


func line(parent: Node, gap := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", gap)
	parent.add_child(h)
	return h


func button(parent: Node, t: String, action: String, color := Look.GREEN, picture := "", off := false) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(96, 48)
	b.add_theme_font_size_override("font_size", Look.px(19))
	b.add_theme_constant_override("icon_max_width", 26)
	b.add_theme_constant_override("h_separation", 6)
	Look.dress(b, color)
	if picture != "":
		b.icon = Look.icon(picture)
	b.disabled = off
	b.mouse_filter = MOUSE_FILTER_PASS
	# Grey with a price on it: there is not enough. That is said at once, before anybody is asked to be sure.
	if color == Look.STONE and !off and (picture in ["u_gem", "u_coin"] or action.contains("grocer:") or action.contains("shift:")):
		b.set_meta("lack", "PRICE" if picture == "u_gem" else "FUNDS")
	b.set_meta("action", action)
	b.pressed.connect(func(): tapped(action, b))
	parent.add_child(b)
	return b


# Anything that costs diamonds asks once more on the same button.
func tapped(action: String, from: Control) -> void:
	var at := from.get_global_rect().get_center()
	if from.has_meta("lack"):
		sure = ""
		game.fx.play("nope")
		game.say(game.problem(from.get_meta("lack")))
		if !game.reduced:
			from.pivot_offset = from.size / 2
			var t := from.create_tween()
			for lean: float in [.05, -.05, .03, 0.0]:
				t.tween_property(from, "rotation", lean, .06)
		return
	if action.begins_with("?"):
		if sure != action:
			sure = action
			from.text = words("Sikker?", "Sure?")
			Look.dress(from, Look.RED)
			game.fx.play("pop")
			return
		sure = ""
		action = action.substr(1)
	if action.begins_with("do:"):
		game.work_on(action.substr(3), at)
	elif action.begins_with("salon:"):
		game.act(action)
	elif action.begins_with("estate:"):
		estate.turn(action.substr(7))
		game.fx.play("pop")
		show_window(now_shown)
	elif action.begins_with("board:"):
		heart.turn(action.substr(6))
		game.fx.play("pop")
		show_window(now_shown)
	elif action.begins_with("nursery:"):
		nursery.turn(action.substr(8))
		game.fx.play("pop")
		show_window(now_shown)
	elif action.begins_with("mirror:"):
		mirror.turn_to(action.substr(7), at)
	elif action.begins_with("tab:"):
		tab = action.substr(4)
		game.fx.play("pop")
		show_window(now_shown)
	elif action.begins_with("good:"):
		good = "" if good == action.substr(5) else action.substr(5)
		game.fx.play("pop")
		show_window(now_shown)
	elif action.begins_with("pick:"):
		pick = int(action.substr(5))
		game.fx.play("pop")
		show_window(now_shown)
	else:
		game.act(action)


func card(parent: Node, wide: float, high: float, color := Color("fffaf0")) -> VBoxContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(wide, high)
	p.add_theme_stylebox_override("panel", Look.plate(color, 16, 8, 8))
	p.mouse_filter = MOUSE_FILTER_PASS
	parent.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = MOUSE_FILTER_PASS
	p.add_child(v)
	return v


func centred(l: Label, width := 0.0) -> Label:
	if width > 0:
		Look.snug(l, width)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	return l


func sideways(high: float) -> HBoxContainer:
	var s := ScrollContainer.new()
	s.custom_minimum_size.y = high
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	s.scroll_deadzone = 12
	body.add_child(s)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = MOUSE_FILTER_PASS
	s.add_child(h)
	keep(s)
	return h


func downwards(high: float) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.custom_minimum_size.y = high
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone = 12
	s.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_child(s)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.mouse_filter = MOUSE_FILTER_PASS
	s.add_child(v)
	keep(s)
	return v


# A list stays where it was when the window is drawn again.
func keep(s: ScrollContainer) -> void:
	var id := now_shown + tab
	var at: Vector2i = scrolls.get(id, Vector2i.ZERO)
	restore.call_deferred(s.get_instance_id(), at)
	s.get_h_scroll_bar().value_changed.connect(func(v): scrolls[id] = Vector2i(int(v), scrolls.get(id, Vector2i.ZERO).y))
	s.get_v_scroll_bar().value_changed.connect(func(v): scrolls[id] = Vector2i(scrolls.get(id, Vector2i.ZERO).x, int(v)))


# The window may have been built again before this runs, so the list is looked up by its number.
func restore(number: int, at: Vector2i) -> void:
	var s := instance_from_id(number) as ScrollContainer
	if s:
		s.scroll_horizontal = at.x
		s.scroll_vertical = at.y


func tab_row(list: Array) -> void:
	for t: Array in list:
		var b := Button.new()
		b.custom_minimum_size = Vector2(62, 58 if t[0] == tab else 50)
		b.size_flags_vertical = SIZE_SHRINK_END
		Look.dress(b, Look.CREAM if t[0] == tab else Color("d9a764"), 14, 4, 2)
		b.tooltip_text = Lang.at(t, 2)
		Look.picture(b, t[1], 40).position = Vector2(11, 4)
		b.pressed.connect(func(): tapped("tab:" + t[0], b))
		tabs.add_child(b)


func price(parent: Node, picture: String, n: int, enough: bool, size_ := 19) -> void:
	var h := line(parent, 4)
	Look.picture(h, picture, 22)
	Look.words(h, str(n), size_, Look.INK if enough else Color("c23b2a"))


# ---------------------------------------------------------------------------------------------- shop
# Show available items and a small preview of the next unlocks in this category.
func preview_levels(kinds: Array, catalog: Dictionary, level: int) -> Array:
	var unlocked := kinds.filter(func(k): return int(catalog[k].level) <= level)
	var later := kinds.filter(func(k): return int(catalog[k].level) > level)
	later.sort_custom(func(a, b): return catalog[a].level < catalog[b].level)
	return unlocked + later.slice(0, 3)


# Nothing is a secret: how many more things are on their way after the ones shown, and when the first of them opens.
func more_card(parent: Node, levels: Array, wide: float, high: float) -> void:
	if levels.is_empty():
		return
	var c := card(parent, wide, high, Color("e6dcc4"))
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	centred(Look.words(c, "+%d" % levels.size(), 30, Color(Look.INK, .8)))
	centred(Look.words(c, words("til senere", "more to come"), 14, Color(Look.INK, .8)))
	level_tag(c, int(levels.min()))


func later_levels(kinds: Array, shown: Array, catalog: Dictionary) -> Array:
	return kinds.filter(func(k): return k not in shown).map(func(k): return int(catalog[k].level))


func shop() -> float:
	if tab not in TABS.map(func(t): return t[0]):
		tab = "build"
	var level: int = game.current_level()
	var s: Dictionary = game.s
	var row := TABS.duplicate()
	var plan: Dictionary = s.get("fest", {})
	var feast: String = plan.get("now", "") if plan.get("now", "") != "" else plan.get("next", "")
	if feast == "":
		row.pop_front()
	else:
		row[0] = ["feast", "u_f_" + feast, Life.Data.FEASTS[feast].nb, Life.Data.FEASTS[feast].en]
	for t: Array in row:
		if t[0] == tab:
			board_title(words("Butikk", "Shop") + "  •  " + Lang.at(t, 2))
	tab_row(row)
	var list := sideways(292)
	match tab:
		"feast":
			feast_shelf(list, feast, plan, level)
		"flag":
			flag_shelf(list, false)
		"build":
			var ids := range(2, 51)
			ids.sort_custom(func(a, b): return rank(a) < rank(b))
			var upcoming := 0
			var later: Array = []
			for id: int in ids:
				var u := upgrade(id)
				if !u.level_ok:
					upcoming += 1
					if upcoming > 3:
						later.append(int(u.level))
						continue
				var v := card(list, 178, 284, Color("fffaf0") if u.level_ok else Color("e6dcc4"))
				goods_picture(v, Look.house(id), 104, !u.level_ok)
				centred(Look.words(v, named(Levels.ALL[id - 1]), 18))
				var why := centred(Look.words(v, named(Buildings.ALL[id - 1]), 13, Color(Look.INK, .75)))
				why.size_flags_vertical = SIZE_EXPAND_FILL
				if u.tier > 6:
					centred(Look.words(v, words("Ferdig utbygd", "Fully upgraded"), 16, Color("3f8a2f")))
				elif !u.level_ok:
					level_tag(v, u.level)
				elif !u.house_ok:
					house_tag(v, u.house)
				else:
					if u.tier > 1:
						centred(Look.words(v, words("Trinn %d", "Stage %d") % u.tier, 14))
					pay_row(v, u.cost, "build:%d" % id, u.can, u.busy)
			more_card(list, later, 178, 284)
		"work":
			var beds: int = s.farm.beds.size()
			var v := card(list, 178, 284)
			goods_picture(v, "soil", 104)
			centred(Look.words(v, words("Dyrkingsbed", "Garden bed"), 18))
			var note := centred(Look.words(v, words("Du har %d av %d", "You have %d of %d") % [beds, Farm.bed_limit(level)], 14, Color(Look.INK, .75)))
			note.size_flags_vertical = SIZE_EXPAND_FILL
			if beds < Farm.bed_limit(level):
				pay_row(v, Farm.bed_price(beds), "newbed:%d" % Farm.bed_price(beds), int(s.coins) >= Farm.bed_price(beds), false, "f%d" % beds)
			else:
				level_tag(v, level + 1)
			for bowl: String in ["food", "water"]:
				if !Life.bowls_left(s, bowl):
					continue
				var c := card(list, 178, 284)
				goods_picture(c, "w_dish" if bowl == "food" else "w_tank", 104)
				centred(Look.words(c, words("Fellesskål", "Shared bowl") if bowl == "food" else words("Vannfontene", "Water fountain"), 18))
				centred(Look.words(c, words("Dyrene forsyner seg selv.", "Animals help themselves."), 14, Color(Look.INK, .75))).size_flags_vertical = SIZE_EXPAND_FILL
				var n: int = s.bowls.values().filter(func(b): return b.k == bowl).size()
				var cost := Life.bowl_price(s, bowl)
				pay_row(c, cost, "newbowl:%s:%d" % [bowl, cost], int(s.coins) >= cost, false, ("w_dish%d" if bowl == "food" else "w_tank%d") % n)
			var shown := 0
			var order: Array = Goods.POSTS.keys().filter(func(k): return !s.farm.posts.has(k))
			order.sort_custom(func(a, b): return int(Goods.POSTS[a].level) < int(Goods.POSTS[b].level))
			for k: String in order:
				var it: Dictionary = Goods.POSTS[k]
				# Number three waits until there is a number two.
				if int(it.get("n", 1)) == 3 and !s.farm.posts.has(it.of + "2"):
					continue
				if level < int(it.level):
					shown += 1
					if shown > 5:
						continue
				var c := card(list, 178, 284, Color("fffaf0") if level >= int(it.level) else Color("e6dcc4"))
				goods_picture(c, "w_" + Farm.base(k), 104, level < int(it.level))
				centred(Look.words(c, Farm.title(k), 18))
				var h := line(c, 2)
				h.size_flags_vertical = SIZE_EXPAND_FILL
				for g: String in Farm.made_in(k).slice(0, 4) if !it.has("gives") else [it.gives]:
					Look.picture(h, "g_" + g, 34)
				if level < int(it.level):
					level_tag(c, int(it.level))
				else:
					pay_row(c, int(it.cost), "station:%s:%d" % [k, int(it.cost)], int(s.coins) >= int(it.cost), false, "w_" + k)
		"crew":
			helpers(list, level)
		"food":
			food(list, level)
		"toys":
			things(list, Life.Data.TOYS, "y_", "buytoy", level)
		"wear":
			things(list, Life.Data.WEAR, "e_", "buywear", level)
		"style":
			style(list)
		"island":
			islands(list, level)
		_:
			var kinds: Array = Ground.Data.CATALOG.keys().filter(
				func(k): return Ground.Data.CATALOG[k].has("gems") and !Ground.Data.CATALOG[k].has("feast") if tab == "rare" else Ground.Data.CATALOG[k].group == tab and !Ground.Data.CATALOG[k].has("gems")
			)
			kinds.sort_custom(func(a, b): return int(Ground.Data.CATALOG[a].level) < int(Ground.Data.CATALOG[b].level))
			var every := kinds
			kinds = preview_levels(kinds, Ground.Data.CATALOG, level)
			var grid := GridContainer.new()
			grid.columns = maxi(6, ceili(kinds.size() / 2.0))
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			grid.mouse_filter = MOUSE_FILTER_PASS
			list.add_child(grid)
			for k: String in kinds:
				decor_card(grid, k, level)
			more_card(grid, later_levels(every, kinds, Ground.Data.CATALOG), 138, 142)
	return 0


func decor_card(grid: Node, k: String, level: int, sold := true) -> void:
	var s: Dictionary = game.s
	var it: Dictionary = Ground.Data.CATALOG[k]
	var stored: int = game.stored(k)
	var open := level >= int(it.level) and sold or stored > 0
	var c := card(grid, 138, 142, Color("fffaf0") if open else Color("e6dcc4"))
	goods_picture(c, k, 58, !open and sold)
	centred(Look.words(c, named(it), 14), 122).size_flags_vertical = SIZE_EXPAND_FILL
	if Life.Data.HOMES.has(k):
		# A home is worth something to somebody.
		var beds := int(Life.Data.HOMES[k][1])
		var row := line(c, 2)
		for i in beds:
			Look.picture(row, "u_paw", 16)
		Look.words(row, words("+1 plass", "+1 place") if beds == 1 else Lang.fit(words("+%d plasser", "+%d places") % beds), 13, Color("3f8a2f"))
	if !open:
		if sold:
			level_tag(c, int(it.level))
		return
	var gems := int(it.get("gems", 0))
	if stored or gems:
		var afford: bool = stored > 0 or int(s.gems) >= gems
		var b := button(c, words("I boden: %d", "Stored: %d") % stored if stored else " %d" % gems, "take:" + k if stored else "?take:" + k, (Look.PLUM if !stored else Look.GREEN) if afford else Look.STONE, "" if stored else "u_gem")
		b.custom_minimum_size.y = 40
		b.add_theme_font_size_override("font_size", 16)
		return
	# Everything that is not premium is paid with coins or with diamonds, as the player likes.
	var cost: int = Life.shop_price(s, k)
	pay_row(c, cost, "take:" + k, int(s.coins) >= cost)


# Everything that is only sold while the feast lasts, on one shelf: a card with the days left, then things to place,
# food, toys and clothes. Between the feasts it shows what comes next.
func feast_shelf(list: Node, feast: String, plan: Dictionary, level: int) -> void:
	var on: bool = plan.now == feast
	var about: Dictionary = Life.Data.FEASTS[feast]
	var c := card(list, 196, 292, Color(about.colors[0]).lerp(Color("fffaf0"), .72))
	goods_picture(c, "u_f_" + feast, 104)
	centred(Look.words(c, Lang.of(about, "hi_"), 20))
	var note := centred(Look.words(c, words("Bare nå. Det du kjøper, beholder du.", "Only now. What you buy is yours to keep.") if on else words("Kommer snart. Her er det du kan glede deg til.", "Coming soon. Here is what to look forward to."), 14, Color(Look.INK, .8)))
	note.size_flags_vertical = SIZE_EXPAND_FILL
	var h := line(c, 5)
	Look.picture(h, "u_clock" if ResourceLoader.exists("res://art/icons/u_clock.png") else "u_goal", 24)
	countdown(h, int(plan.until if on else plan.at), words("%s igjen", "%s left") if on else words("om %s", "in %s"), 17)
	var decor: Array = Ground.Data.CATALOG.keys().filter(func(k): return Ground.Data.CATALOG[k].get("feast", "") == feast)
	var toys: Dictionary = {}
	for k: String in Life.Data.TOYS:
		if Life.Data.TOYS[k].feast == feast:
			toys[k] = Life.Data.TOYS[k]
	var wear: Dictionary = {}
	for k: String in Life.Data.WEAR:
		if Life.Data.WEAR[k].feast == feast:
			wear[k] = Life.Data.WEAR[k]
	var eat: Array = Goods.GOODS.keys().filter(func(k): return Goods.GOODS[k].get("feast", "") == feast)
	var all: Array = decor + toys.keys() + wear.keys() + eat
	var grid := shelf(list, all.size())
	if on:
		decor.sort_custom(func(a, b): return int(Ground.Data.CATALOG[a].level) < int(Ground.Data.CATALOG[b].level))
		for k: String in decor:
			decor_card(grid, k, level)
		things(grid, wear, "e_", "buywear", level, grid)
		things(grid, toys, "y_", "buytoy", level, grid)
		food(grid, level, eat, grid)
		return
	for k: String in decor:
		decor_card(grid, k, level, false)
	for part: Array in [[wear, "e_"], [toys, "y_"]]:
		for k: String in part[0]:
			var v := card(grid, 138, 142, Color("e6dcc4"))
			goods_picture(v, part[1] + k, 58)
			centred(Look.words(v, named(part[0][k]), 14), 118)
	for k: String in eat:
		var v := card(grid, 138, 142, Color("e6dcc4"))
		goods_picture(v, "g_" + k, 58)
		centred(Look.words(v, named(Goods.GOODS[k]), 14), 118)


# All flags of the world: the player's own first, then by name. A few letters are enough to find one.
# choosing: the window where players say which country they come from.
var wanted := ""


func flag_shelf(list: Node, choosing: bool) -> void:
	var home: String = game.s.get("nation", "")
	if !choosing:
		var c := card(list, 196, 292, Color("dff0fb"))
		if home != "":
			goods_picture(c, home, 112)
			centred(Look.words(c, named(Ground.Data.CATALOG[home]), 19))
		else:
			goods_picture(c, "flagpole", 96)
		var note := centred(Look.words(c, words("Flagget ditt vises ved navnet ditt.", "Your flag is shown beside your name.") if home != "" else words("Hvor er du fra? Det første flagget er gratis.", "Where are you from? Your first flag is free."), 14, Color(Look.INK, .85)))
		note.size_flags_vertical = SIZE_EXPAND_FILL
		button(c, words("Velg land", "Choose country") if home == "" else words("Bytt land", "Change country"), "nation", Look.GOLD).add_theme_font_size_override("font_size", 16)
		seek(c, 176).text_changed.connect(func(t): fill_flags(list.get_child(1), t, false))
	var grid := shelf(list, 200)
	fill_flags(grid, wanted, choosing)


func seek(parent: Node, wide: float) -> LineEdit:
	var e := LineEdit.new()
	parent.add_child(e)
	Look.field(e)
	e.custom_minimum_size = Vector2(wide, 46)
	e.add_theme_font_size_override("font_size", 17)
	e.placeholder_text = words("Søk etter land", "Find a country")
	e.text = wanted
	return e


func fill_flags(grid: GridContainer, text: String, choosing: bool) -> void:
	wanted = text
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	var home: String = game.s.get("nation", "")
	var look := text.strip_edges().to_lower()
	var all: Array = []
	for k: String in Ground.Data.CATALOG:
		var it: Dictionary = Ground.Data.CATALOG[k]
		if it.group == "flag" and (look == "" or look in String(it.nb).to_lower() or look in String(it.en).to_lower() or look in named(it).to_lower()):
			var n := Lang.order(named(it))
			all.append([("0" if k == home else "1" if look != "" and named(it).to_lower().begins_with(look) else "2") + n, k])
	all.sort()
	grid.columns = maxi(5, ceili(all.size() / 2.0))
	# Down each column, so the names run in order while the shelf is pushed along.
	var half := ceili(all.size() / 2.0)
	if half > 5:
		var down: Array = []
		for row in 2:
			for i in half:
				if i * 2 + row < all.size():
					down.append(all[i * 2 + row])
		all = down
	for a: Array in all:
		if !choosing:
			decor_card(grid, a[1], game.current_level())
			continue
		var c := card(grid, 138, 142, Color("e9f7cf") if a[1] == home else Color("fffaf0"))
		goods_picture(c, a[1], 66)
		var land := centred(Look.words(c, named(Ground.Data.CATALOG[a[1]]), 14))
		land.size_flags_vertical = SIZE_EXPAND_FILL
		land.max_lines_visible = 2
		land.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var b := button(c, words("Valgt", "Chosen") if a[1] == home else words("Velg", "Choose"), "do:nation:" + a[1], Look.STONE if a[1] == home else Look.GREEN)
		b.custom_minimum_size.y = 40
		b.add_theme_font_size_override("font_size", 16)


func nation() -> float:
	board_title(words("Hvor er du fra?", "Where are you from?"))
	var top := line(body, 12)
	var note := Look.words(top, words("Vennene dine ser flagget ved navnet ditt.", "Your friends see the flag beside your name.") if game.s.get("nation", "") != "" else words("Du får flagget på en stang, helt gratis.", "You get the flag on a pole, for free."), 17)
	note.size_flags_vertical = SIZE_SHRINK_CENTER
	var e := seek(top, 260)
	var list := sideways(292)
	flag_shelf(list, true)
	e.text_changed.connect(func(t): fill_flags(list.get_child(0), t, true))
	button(line(body), words("Vil ikke si det", "Rather not say"), "do:nation:", Look.CREAM)
	return 0


# New houses first, then better ones, those that wait for the main house, later levels in order, and the finished last.
func rank(id: int) -> int:
	var u := upgrade(id)
	if u.tier > 6:
		return 1000 + id
	if !u.level_ok:
		return 300 + int(u.level)
	return id + (200 if !u.house_ok else 0 if u.tier == 1 else 100)


func goods_picture(parent: Node, name: String, size_: float, dim := false) -> TextureRect:
	var p := Look.picture(parent, name, size_)
	p.size_flags_horizontal = SIZE_SHRINK_CENTER
	if dim:
		p.modulate = Color(.66, .62, .57, .8)
	return p


func level_tag(parent: Node, n: int) -> void:
	var h := line(parent, 4)
	Look.picture(h, "u_lock", 22)
	Look.words(h, words("Nivå %d", "Level %d") % n, 17, Color(Look.INK, .8))


# What the next step of a building costs, by the same rule as the server.
func upgrade(id: int) -> Dictionary:
	return Life.upgrade(game.s, id)


func house_tag(parent: Node, n: int) -> void:
	var h := line(parent, 4)
	Look.picture(h, "u_house", 24)
	Look.words(h, words("Hovedhus %d", "Main house %d") % n, 16, Color(Look.INK, .8))


# One price in coins and one in a few diamonds. key: something that needs a place on the map first.
func pay_row(parent: Node, coins: int, action: String, enough: bool, off := false, key := "") -> void:
	var h := line(parent, 6)
	h.mouse_filter = MOUSE_FILTER_PASS
	var way := ("put:%s|" % key if key != "" else "" if action.get_slice(":", 0) in ["build", "take", "map"] else "do:")
	# Building needs a pair of free hands as well.
	var hands: bool = action.get_slice(":", 0) not in ["build", "house", "star"] or Life.hands_busy(game.s) < Life.crew(game.s)
	var a := button(h, " %d" % coins if coins else words("Gratis", "Free"), way + action, Look.GREEN if enough and hands and !off else Look.STONE, "u_coin", off)
	a.custom_minimum_size = Vector2(88, 44)
	a.add_theme_font_size_override("font_size", 17)
	if coins < 1:
		return
	var gems_ := Life.in_gems(coins)
	var way2 := "put:%s|" % key if key != "" else "?" if action.get_slice(":", 0) in ["take", "map"] else "?do:"
	var b := button(h, str(gems_), way2 + (action + ":gem" if action.begins_with("take:") else "gem:%d:%s" % [gems_, action]), Look.PLUM if int(game.s.gems) >= gems_ and hands and !off else Look.STONE, "u_gem", off)
	b.custom_minimum_size = Vector2(62, 44)
	b.add_theme_font_size_override("font_size", 16)
	if !hands:
		a.set_meta("lack", "CREW")
		b.set_meta("lack", "CREW")
	for state in ["normal", "hover", "pressed", "disabled"]:
		for each: Button in [a, b]:
			each.get_theme_stylebox(state).content_margin_left = 7
			each.get_theme_stylebox(state).content_margin_right = 7


# Everyone has one job. A shift is four hours, once a day, and only when the player asks. Everyone also builds.
func helpers(list: Node, level: int) -> void:
	var s: Dictionary = game.s
	var now: int = game.api.now()
	for i in Life.Data.WORKERS.size():
		var it: Dictionary = Life.Data.WORKERS[i]
		var here: bool = i in s.crew.map(func(n): return int(n))
		var open_ := level >= int(it.level)
		var c := card(list, 214, 300, Color("e9f7cf") if here else Color("fffaf0") if open_ else Color("e6dcc4"))
		goods_picture(c, "h_%d" % i, 92, !open_)
		centred(Look.words(c, named(it), 19))
		var wage := Life.wage(level, i)
		centred(Look.words(c, words("Frivillig", "Volunteer") if wage == 0 else words("Lønn: %d per vakt", "Wage: %d a shift") % wage, 15, Color("3f8a2f") if wage == 0 else Color("9a6410")))
		centred(Look.words(c, Lang.of(it, "line_"), 14, Color(Look.INK, .85)), 200)
		centred(Look.words(c, words("Bygger også én ting om gangen.", "Also builds one thing at a time.") if int(it.most) else words("Én ting om gangen.", "One thing at a time."), 13, Color(Look.INK, .65)), 200).size_flags_vertical = SIZE_EXPAND_FILL
		if !open_:
			level_tag(c, int(it.level))
		elif !here:
			if int(it.gems):
				button(c, " %d" % int(it.gems), "?do:hire:%d:%d" % [i, int(it.gems)], Look.PLUM if int(s.gems) >= int(it.gems) else Look.STONE, "u_gem")
			elif int(it.price):
				pay_row(c, int(it.price), "hire:%d:%d" % [i, int(it.price)], int(s.coins) >= int(it.price))
			else:
				button(c, words("Ja takk!", "Yes, please!"), "do:hire:%d:0" % i, Look.GREEN, "u_heart")
		elif int(it.most) == 0:
			centred(Look.words(c, words("Klar til å bygge", "Ready to build"), 16, Color("3f8a2f")))
		else:
			var x: Dictionary = s.get("shifts", {}).get(str(i), {})
			if !x.is_empty() and int(x.end) > now:
				centred(Look.words(c, words("Gjort: %d av %d", "Done: %d of %d") % [int(x.did), int(it.most)], 16, Color("3f8a2f")))
				countdown(c, int(x.end), words("På jobb i %s til", "At work for %s"), 14).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			elif !x.is_empty() and int(x.day) == floori(now / 86400.0):
				centred(Look.words(c, words("Ingenting å gjøre. Lønna er tilbake.", "Nothing to do. The wage is returned.") if x.get("back", false) else words("Gjort: %d av %d", "Done: %d of %d") % [int(x.did), int(it.most)], 15), 200)
				centred(Look.words(c, words("Fri til i morgen", "Off until tomorrow"), 16, Color(Look.INK, .75)))
			else:
				var b := button(c, words("Start vakten", "Start shift") if wage == 0 else " %d  %s" % [wage, words("Start vakten", "Start shift")], "do:shift:%d:%d" % [i, wage], Look.GREEN if int(s.coins) >= wage else Look.STONE, "" if wage == 0 else "u_coin")
				b.add_theme_font_size_override("font_size", 17)


# Ready-made food, drinks, treats and shampoo. One or five at a time.
func food(list: Node, level: int, only: Array = [], into: Node = null) -> void:
	var s: Dictionary = game.s
	var feast: String = s.get("feast", "")
	var kinds: Array = only if only.size() else Goods.GOODS.keys().filter(func(k): return Goods.GOODS[k].kind == "bought" and int(Goods.GOODS[k].level) <= level + 6 and Goods.GOODS[k].get("feast", feast) == feast)
	kinds.sort_custom(func(a, b): return int(Goods.GOODS[a].level) - (100 if Goods.GOODS[a].has("feast") else 0) < int(Goods.GOODS[b].level) - (100 if Goods.GOODS[b].has("feast") else 0))
	var grid := into if into else shelf(list, kinds.size())
	for k: String in kinds:
		var it: Dictionary = Goods.GOODS[k]
		var open_ := level >= int(it.level)
		var meal: Dictionary = Life.Data.MEALS.get(k, {"who": "any", "kind": "wash"})
		var c := card(grid, 150, 142, Color("fffaf0") if open_ else Color("e6dcc4"))
		var top := line(c, 4)
		Look.picture(top, "g_" + k, 54).modulate = Color.WHITE if open_ else Color(.66, .62, .57, .8)
		var v := VBoxContainer.new()
		v.mouse_filter = MOUSE_FILTER_IGNORE
		top.add_child(v)
		Look.words(v, "× %d" % Farm.have(s, k), 16)
		Look.words(v, {"any": words("Alle", "All"), "dog": words("Hund", "Dogs"), "cat": words("Katt", "Cats")}[meal.who], 13, Color(Look.INK, .75))
		centred(Look.words(c, named(it), 14), 122).size_flags_vertical = SIZE_EXPAND_FILL
		if !open_:
			level_tag(c, int(it.level))
			continue
		var h := line(c, 5)
		for n: int in [1, 5]:
			var cost := int(it.cost) * n
			var fits: bool = int(s.farm.used) + n <= int(s.farm.room)
			var b := button(h, "%d× %d" % [n, cost], "do:grocer:%s:%d:%d" % [k, n, cost], Look.GREEN if int(s.coins) >= cost and fits else Look.STONE)
			if !fits:
				b.set_meta("lack", "STORAGE")
			b.custom_minimum_size = Vector2(62, 38)
			b.add_theme_font_size_override("font_size", 14)
			for state in ["normal", "hover", "pressed"]:
				b.get_theme_stylebox(state).content_margin_left = 6
				b.get_theme_stylebox(state).content_margin_right = 6


func shelf(list: Node, n: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = maxi(5, ceili(n / 2.0))
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(grid)
	return grid


# Toys and clothes. Things for the feast or season that is here now come first.
func things(list: Node, all: Dictionary, letter: String, verb: String, level: int, into: Node = null) -> void:
	var s: Dictionary = game.s
	var themes := [s.get("feast", ""), {"w": "winter", "s": "spring", "u": "summer", "a": "autumn"}[Life.season(s)]]
	var kinds: Array = all.keys().filter(func(k): return int(all[k].price) + int(all[k].gems) > 0 and all[k].feast in ["", s.get("feast", "")])
	var place_ := func(k: String) -> int:
		return int(all[k].level) + (0 if all[k].get("theme", "") != "" and all[k].theme in themes and int(all[k].level) <= level else 100)
	kinds.sort_custom(func(a, b): return place_.call(a) < place_.call(b))
	var every := kinds
	if !into:
		kinds = preview_levels(kinds, all, level)
	var grid := into if into else shelf(list, kinds.size())
	for k: String in kinds:
		var it: Dictionary = all[k]
		var open_ := level >= int(it.level)
		var own := int(s.toys.get(k, 0)) if verb == "buytoy" else int(s.closet.get(k, 0))
		var c := card(grid, 138, 142, Color("ffe9c4") if place_.call(k) < 100 else Color("fffaf0") if open_ else Color("e6dcc4"))
		goods_picture(c, letter + k, 58, !open_)
		centred(Look.words(c, named(it) + ("  ×%d" % own if own and verb == "buywear" else ""), 14), 118).size_flags_vertical = SIZE_EXPAND_FILL
		if !open_:
			level_tag(c, int(it.level))
		elif own and verb == "buytoy":
			centred(Look.words(c, words("I lekekassa", "In the toy box"), 14, Color("3f8a2f")))
		elif int(it.gems):
			button(c, " %d" % int(it.gems), "?do:%s:%s:%d" % [verb, k, int(it.gems)], Look.PLUM if int(s.gems) >= int(it.gems) else Look.STONE, "u_gem").custom_minimum_size.y = 40
		else:
			pay_row(c, int(it.price), "%s:%s:%d" % [verb, k, int(it.price)], int(s.coins) >= int(it.price))
	more_card(grid, later_levels(every, kinds, all), 138, 142)


# Another nature for the whole shelter. Everything built stays where it is, and friends see it when they visit.
func islands(list: Node, level: int) -> void:
	var s: Dictionary = game.s
	var mine: Array = s.get("maps", ["fjord"])
	# The island skins share one layout. Preview the next expansion directly from the map.
	var next_area := mini(Ground.areas(level), Ground.Data.ZONES.size() - 1)
	var area: Array = Ground.Data.ZONES[next_area]
	var preview := card(list, 214, 284, Color("fff1c4"))
	goods_picture(preview, "u_map", 94)
	centred(Look.words(preview, Lang.at(area, 1), 20))
	var info := words("Åpner på nivå %d", "Opens at level %d") % area[0] if level < int(area[0]) else words("Hele øya er åpen!", "The whole island is yours!")
	centred(Look.words(preview, info, 16)).size_flags_vertical = SIZE_EXPAND_FILL
	button(preview, words("Vis på kartet", "Show on map"), "zone:%d" % next_area, Look.GOLD)
	for id: String in Ground.Data.ISLANDS:
		var it: Array = Ground.Data.ISLANDS[id]
		var owned := id in mine
		# Spring, autumn and winter come by themselves at home now.
		if id in Ground.Data.SEASONS and !owned:
			continue
		var here: bool = s.get("map", "fjord") == id
		var open := owned or level >= int(it[2])
		var c := card(list, 236, 284, Color("fff1c4") if here else Color("fffaf0") if open else Color("e6dcc4"))
		var p := TextureRect.new()
		p.texture = load("res://art/islands/%s.png" % id)
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		p.custom_minimum_size = Vector2(218, 146)
		p.mouse_filter = MOUSE_FILTER_IGNORE
		p.modulate = Color.WHITE if open else Color(.62, .6, .58)
		c.add_child(p)
		centred(Look.words(c, Lang.at(it), 19)).size_flags_vertical = SIZE_EXPAND_FILL
		var gems := int(it[4])
		var cost := gems if gems else int(it[3])
		if here:
			centred(Look.words(c, words("Her er dere nå", "You are here"), 17))
		elif owned:
			button(c, words("Dra hit", "Move here"), "map:%s:0" % id, Look.GOLD)
		elif !open:
			level_tag(c, int(it[2]))
		else:
			if gems:
				button(c, " %d" % cost, "?map:%s:%d" % [id, cost], Look.PLUM if int(s.gems) >= cost else Look.STONE, "u_gem")
			else:
				pay_row(c, cost, "map:%s:%d" % [id, cost], int(s.coins) >= cost)


func style(list: Node) -> void:
	var s: Dictionary = game.s
	var v := card(list, 178, 284)
	goods_picture(v, "g_bow", 104)
	centred(Look.words(v, words("Korallsløyfe", "Coral bow"), 18)).size_flags_vertical = SIZE_EXPAND_FILL
	if "bow" in s.get("owned", []):
		button(v, words("Ta av", "Take off") if s.wearing else words("Ta på", "Wear"), "toggle", Look.GOLD)
	else:
		button(v, " 3", "?buy:bow:3", Look.PLUM if int(s.gems) >= 3 else Look.STONE, "u_gem")
	var names := [["Sjø", "Teal"], ["Korall", "Coral"], ["Sol", "Sun"], ["Plomme", "Plum"], ["Mose", "Moss"], ["Fjord", "Fjord"]]
	for i in 6:
		var c := card(list, 126, 284, Color("fffaf0") if s.built.has("37") else Color("e6dcc4"))
		goods_picture(c, "u_collar%d" % i, 88, !s.built.has("37"))
		centred(Look.words(c, words("Halsbånd", "Collar") + "\n" + Lang.at(names[i]), 17)).size_flags_vertical = SIZE_EXPAND_FILL
		if s.built.has("37"):
			button(c, words("Bruk", "Use"), "collar:%d" % i, Look.GOLD if int(s.get("collar", -1)) != i else Look.GREEN)
		else:
			level_tag(c, 37)


# -------------------------------------------------------------------------------------------- orders
func orders() -> float:
	var s: Dictionary = game.s
	board_title(words("Pakker til fosterhjem", "Parcels for foster homes"))
	var both := line(body, 14)
	var cork := PanelContainer.new()
	cork.custom_minimum_size = Vector2(494, 384)
	var wood: Look.Sheet = Look.Sheet.new().add(Look.RIM, 16).add(Color("8f5a2b"), 14, Vector4(3, 3, 3, 3)).add(Color("d8a566"), 9, Vector4(11, 11, 11, 11)).pad(17, 17)
	wood.grain = true
	cork.add_theme_stylebox_override("panel", wood)
	both.add_child(cork)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 4)
	cork.add_child(grid)
	pick = clampi(pick, 0, s.farm.tickets.size() - 1)
	for i in s.farm.tickets.size():
		var t: Dictionary = s.farm.tickets[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(150, 116)
		b.rotation = 0.0
		Look.dress(b, Look.GOLD if i == pick else Look.CREAM, 12, 4, 4)
		grid.add_child(b)
		b.pressed.connect(func(): tapped("pick:%d" % i, b))
		if !t.has("want"):
			Look.picture(b, "van", 58).position = Vector2(46, 12)
			var l := countdown(b, int(t.ready), "%s", 15)
			l.position = Vector2(0, 76)
			l.size = Vector2(150, 20)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			continue
		var n: int = t.want.size()
		for j in n:
			var w: Array = t.want[j]
			var x := 75 - n * 23 + j * 46.0
			Look.picture(b, "g_" + w[0], 44).position = Vector2(x, 12)
			var l := Look.words(b, "%d/%d" % [Farm.have(s, w[0]), int(w[1])], 14, Color("3f8a2f") if Farm.have(s, w[0]) >= int(w[1]) else Color("c23b2a"))
			l.position = Vector2(x + 4, 54)
		Look.picture(b, "u_coin", 20).position = Vector2(20, 80)
		Look.words(b, str(int(t.coins)), 16).position = Vector2(42, 80)
		Look.picture(b, "u_star", 20).position = Vector2(82, 80)
		Look.words(b, str(int(t.xp)), 16).position = Vector2(104, 80)
		if Farm.enough(s, t.want):
			Look.picture(b, "u_check", 30).position = Vector2(118, -4)
	# The board grows with the shelter. Free places show when the next one opens.
	for i in range(s.farm.tickets.size(), 9):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(150, 116)
		slot.add_theme_stylebox_override("panel", Look.Sheet.new().add(Color("8f5a2b", .35), 12).add(Color("e6bd84", .75), 10, Vector4(2, 2, 2, 2)).pad(4, 4))
		grid.add_child(slot)
		var inside := VBoxContainer.new()
		inside.alignment = BoxContainer.ALIGNMENT_CENTER
		slot.add_child(inside)
		var lock := line(inside, 0)
		lock.alignment = BoxContainer.ALIGNMENT_CENTER
		Look.picture(lock, "u_lock", 30).modulate = Color(1, 1, 1, .75)
		centred(Look.words(inside, words("Nivå %d", "Level %d") % ((i - 2) * 3), 15, Color(Look.INK, .7)))
	var t: Dictionary = s.farm.tickets[pick]
	var v := card(both, 320, 384, Color("fff8e4"))
	v.add_theme_constant_override("separation", 7)
	if !t.has("want"):
		goods_picture(v, "van", 130)
		centred(Look.words(v, words("Bilen er på vei tilbake", "The van is on its way back"), 20))
		var l := countdown(v, int(t.ready), words("Ny bestilling om %s", "New request in %s"), 18)
		centred(l).size_flags_vertical = SIZE_EXPAND_FILL
		var left := int(t.ready) - int(game.api.now())
		if left > 90:
			button(v, " %d" % Look.rush(left), "?do:rush:parcel:%d:%d" % [pick, Look.rush(left)], Look.GREEN, "u_gem")
		return 0
	var family: Array = Families.ALL[int(t.who) % Families.ALL.size()]
	centred(Look.words(v, Lang.at(family).get_slice("•", 0).strip_edges(), 23, Color.WHITE, true))
	centred(Look.words(v, words("trenger dette til fosterdyret sitt", "need this for their foster pet"), 15, Color(Look.INK, .75)))
	for w: Array in t.want:
		var h := line(v, 8)
		Look.picture(h, "g_" + w[0], 44)
		var name := Look.words(h, named(Goods.GOODS[w[0]]), 18)
		name.custom_minimum_size.x = 160
		Look.words(h, "%d/%d" % [Farm.have(s, w[0]), int(w[1])], 19, Color("3f8a2f") if Farm.have(s, w[0]) >= int(w[1]) else Color("c23b2a"))
	var space := Control.new()
	space.size_flags_vertical = SIZE_EXPAND_FILL
	space.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(space)
	var pay := line(v, 6)
	Look.picture(pay, "u_coin", 28)
	Look.words(pay, "+%d   " % int(t.coins), 22)
	Look.picture(pay, "u_star", 28)
	Look.words(pay, "+%d" % int(t.xp), 22)
	var act := line(v, 10)
	button(act, words("Bytt", "Swap"), "do:pass:%d" % pick, Look.CREAM, "u_turn")
	button(act, words("Send", "Send"), "do:parcel:%d" % pick, Look.GREEN, "u_check", !Farm.enough(s, t.want)).custom_minimum_size.x = 150
	return 0


# ------------------------------------------------------------------------------------------- storage
func barn() -> float:
	var s: Dictionary = game.s
	board_title(words("Forrådet", "The storehouse"))
	var top := line(body, 10)
	Look.picture(top, "w_barn", 40)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(420, 26)
	bar.size_flags_vertical = SIZE_SHRINK_CENTER
	bar.max_value = int(s.farm.room)
	bar.value = int(s.farm.used)
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", Look.inset_(Color("d9c08c"), 12))
	bar.add_theme_stylebox_override("fill", Look.Sheet.new().add(Look.BLUE.darkened(.2), 11).add(Look.BLUE, 10, Vector4(0, 0, 0, 4)))
	top.add_child(bar)
	Look.words(top, "%d / %d" % [s.farm.used, s.farm.room], 22)
	var list := downwards(208)
	var grid := GridContainer.new()
	grid.columns = 9
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(grid)
	var kinds: Array = s.farm.store.keys().filter(func(k): return Goods.GOODS[k].kind != "special")
	for k: String in Goods.GOODS:
		if k in kinds:
			var c := card(grid, 78, 88, Color("ffe08a") if k == good else Color("fffaf0"))
			goods_picture(c, "g_" + k, 48)
			c.get_parent().gui_input.connect(func(e: InputEvent):
				if e is InputEventMouseButton and !e.pressed and e.button_index == MOUSE_BUTTON_LEFT and !e.canceled:
					tapped("good:" + k, c)
			)
			centred(Look.words(c, str(Farm.have(s, k)), 17))
			c.get_parent().tooltip_text = named(Goods.GOODS[k])
	if kinds.is_empty():
		centred(Look.words(list, words("Tomt. Høst litt i hagen!", "Empty. Pick something in the garden!"), 19))
	var up := line(body, 14)
	Look.words(up, words("Større plass:", "More room:"), 19)
	var need := Farm.barn_needs(s)
	for k: String in Farm.SPECIAL:
		var h := line(up, 3)
		Look.picture(h, "g_" + k, 42)
		Look.words(h, "%d/%d" % [Farm.have(s, k), need], 19, Color("3f8a2f") if Farm.have(s, k) >= need else Color("c23b2a"))
	var gems := Farm.barn_gems(s)
	button(up, " +20" if gems == 0 else " %d" % gems, ("?" if gems else "") + "do:barn:%d" % gems, Look.GREEN if gems <= int(s.gems) else Look.STONE, "u_plus" if gems == 0 else "u_gem")
	if good in kinds:
		var n := Farm.have(s, good)
		var h := line(body, 8)
		Look.picture(h, "g_" + good, 40)
		Look.words(h, words("Selg %s:", "Sell %s:") % named(Goods.GOODS[good]).to_lower(), 18)
		var amounts: Array = [1, 5, n] if n > 5 else [1, n] if n > 1 else [1]
		for i: int in amounts:
			button(h, "%d for %d" % [i, Farm.fair_price(good, i)], "do:sell:%s:%d" % [good, i], Look.GREEN, "u_coin").icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		return 0
	centred(Look.words(body, words("Trykk på en vare for å selge den. Pakker og gjester betaler mye mer.", "Tap goods to sell them. Parcels and visitors pay much more."), 15, Color(Look.INK, .8)))
	centred(Look.words(body, words("Planker, spiker og maling dukker opp når du høster, lager og hjelper.", "Planks, nails and paint turn up when you harvest, make things and help."), 14, Color(Look.INK, .7)))
	return 0


# --------------------------------------------------------------------------------------------- ferry
func ferry() -> float:
	var s: Dictionary = game.s
	board_title(words("Fjordferja", "The fjord ferry"))
	var f: Dictionary = s.farm.get("ferry", {})
	if f.is_empty():
		goods_picture(body, "u_ferry", 150)
		centred(Look.words(body, words("Fra nivå 9 henter ferja varer til hele kysten.", "From level 9 the ferry carries goods along the coast."), 20))
		return 0
	if int(f.leave) <= game.api.now():
		goods_picture(body, "u_ferry", 150)
		centred(countdown(body, int(f.at), words("Ferja er tilbake om %s", "The ferry returns in %s"), 21))
		var h := line(body)
		var cost := Look.rush(int(f.at) - int(game.api.now()))
		button(h, " %d" % cost, "?do:rush:ferry:x:%d" % cost, Look.GREEN, "u_gem")
		return 0
	var left := 1 + posmod(-int(s.farm.stats.get("ferry", 0)), 3)
	var next := words("Drar om %s. Full last gir en diamant.", "Leaves in %s. A full load earns a diamond.")
	if left > 1:
		next = words("Drar om %s. Fyll ferja {n} ganger til for en diamant.", "Leaves in %s. {n} more full loads earn a diamond.").replace("{n}", str(left))
	centred(countdown(body, int(f.leave), next, 18))
	var grid := GridContainer.new()
	grid.columns = mini(5, f.crates.size())
	grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	for i in f.crates.size():
		var c: Dictionary = f.crates[i]
		var ok := Farm.have(s, c.g) >= int(c.n)
		var v := card(grid, 140, 138, Color("d9b27a") if !c.done else Color("cfe9a8"))
		goods_picture(v, "u_check" if c.done else "g_" + c.g, 58)
		var l := centred(Look.words(v, named(Goods.GOODS[c.g]) if c.done else "%d/%d" % [Farm.have(s, c.g), int(c.n)], 17, Look.INK if ok or c.done else Color("a8321f")))
		l.size_flags_vertical = SIZE_EXPAND_FILL
		if !c.done:
			button(v, words("Last", "Load"), "do:crate:%d" % i, Look.GREEN, "", !ok).custom_minimum_size.y = 40
	var h := line(body, 8)
	Look.picture(h, "u_coin", 26)
	Look.words(h, "+%d   " % int(f.coins), 20)
	Look.picture(h, "u_star", 26)
	Look.words(h, "+%d   " % int(f.xp), 20)
	if left == 1:
		Look.picture(h, "u_gem", 26)
		Look.words(h, "+1      ", 20)
	var full: bool = f.crates.all(func(c): return c.done)
	button(h, words("Kast loss", "Set sail"), ("" if full else "?") + "do:sail", Look.GREEN if full else Look.CREAM, "u_ferry")
	return 0


# --------------------------------------------------------------------------------------------- tasks
func reward(parent: Node, coins: int, xp: int, gems: int) -> void:
	for r: Array in [["u_coin", coins], ["u_star", xp], ["u_gem", gems]]:
		if r[1]:
			Look.picture(parent, r[0], 24)
			Look.words(parent, "%d  " % r[1], 18)


func entry(parent: Node, picture: String, title: String, got: int, need: int, color := Color("fffaf0")) -> HBoxContainer:
	var v := card(parent, 0, 64, color)
	v.get_parent().size_flags_horizontal = SIZE_EXPAND_FILL
	var h := line(v, 10)
	Look.picture(h, picture, 46)
	var words_ := VBoxContainer.new()
	words_.size_flags_horizontal = SIZE_EXPAND_FILL
	words_.alignment = BoxContainer.ALIGNMENT_CENTER
	words_.add_theme_constant_override("separation", 2)
	words_.mouse_filter = MOUSE_FILTER_PASS
	h.mouse_filter = MOUSE_FILTER_PASS
	h.add_child(words_)
	Look.words(words_, title, 18).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if need:
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(200, 16)
		bar.max_value = need
		bar.value = mini(got, need)
		bar.show_percentage = false
		bar.mouse_filter = MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background", Look.inset_(Color("d9c08c"), 8, 2, 0))
		bar.add_theme_stylebox_override("fill", Look.Sheet.new().add(Look.GREEN, 7))
		words_.add_child(bar)
		Look.words(h, "%d/%d" % [mini(got, need), need], 18)
	return h


func tasks() -> float:
	var s: Dictionary = game.s
	board_title(words("Oppdrag", "Tasks"))
	var list := downwards(392)
	var g := Farm.goal(s, game.current_level())
	if !g.is_empty():
		var h := entry(list, game.hud.picture_of(g.goal), named(g.goal), g.got, g.need, Color("e9f7cf") if g.got >= g.need else Color("fff3c4"))
		reward(h, int(g.goal.coins), int(g.goal.xp), int(g.goal.gems))
		if g.got >= g.need:
			button(h, words("Hent", "Collect"), "do:goal:%d" % g.i)
		else:
			button(h, words("Vis meg", "Show me"), "goto", Look.GOLD)
	var level: int = game.current_level()
	if s.has("theme") and level >= 3:
		var theme: Dictionary = Life.Data.THEMES[int(s.theme)]
		entry(list, theme.icon, "%s  •  %s" % [named(theme), Lang.of(theme, "line_")], 0, 0, Color("dcefff"))
	# Small ones that can be done at any hour.
	shelf_title(list, words("Akkurat nå", "Right now"))
	var quick: Array = s.get("quick", [])
	for i in quick.size():
		var q: Dictionary = quick[i]
		if int(q.i) < 0:
			var wait := entry(list, "u_clock", words("Et nytt oppdrag er på vei", "A new task is on its way"), 0, 0, Color("ece2ca"))
			countdown(wait, int(q.at))
			continue
		var h := task_row(list, q, q)
		if int(q.got) >= int(q.n):
			button(h, words("Hent", "Collect"), "do:quick:%d" % i)
		else:
			button(h, "", "do:quick:%d:swap" % i, Look.CREAM, "u_turn").custom_minimum_size.x = 52
			button(h, words("Vis meg", "Show me"), "goto:" + Life.Data.TODAY[int(q.i)].go, Look.GOLD)
	# Four for the whole day. Three of them open the chest.
	var midnight := (floori(game.api.now() / 86400.0) + 1) * 86400
	countdown(shelf_title(list, words("I dag", "Today")), midnight, words("Nye om %s", "New ones in %s"), 15)
	var today: Dictionary = s.get("today", {})
	for i in today.get("list", []).size():
		var d: Dictionary = today.list[i]
		var h := task_row(list, d, today)
		if d.done:
			Look.picture(h, "u_check", 34)
		elif int(d.got) >= int(d.n):
			button(h, words("Hent", "Collect"), "do:today:%d" % i)
		else:
			button(h, words("Vis meg", "Show me"), "goto:" + Life.Data.TODAY[int(d.i)].go, Look.GOLD)
	var t: Dictionary = s.get("tasks", {})
	var events: int = t.get("events", []).size()
	var days := int(t.get("days", 0))
	var day := entry(list, "u_gift", words("Dagens kiste: tre av oppgavene", "Chest of the day: three of the tasks"), events, 3)
	reward(day, 45 + 9 * (level - 1), 25, 0)
	Look.picture(day, "g_plank", 26)
	Look.picture(day, "g_nail", 26)
	Look.picture(day, "g_paint", 26)
	if events >= 3 and !t.get("claimed", false):
		button(day, words("Hent", "Collect"), "do:daily")
	elif t.get("claimed", false):
		Look.picture(day, "u_check", 34)
	var week := entry(list, "u_trophy", words("Ukens kiste: fem dager med tre oppgaver", "Chest of the week: three tasks on five days"), days, 5)
	reward(week, 200 + 40 * (level - 1), 150, 3)
	if days >= 5 and !t.get("bonus", false):
		button(week, words("Hent", "Collect"), "do:weekly")
	shelf_title(list, words("Hver time", "Every hour"))
	var open: Array = s.get("offers", [])
	if open.is_empty():
		entry(list, "u_clock", words("Snusehagen på nivå 8 åpner timeoppdrag. De kommer hver time og kan spares.", "The scent garden at level 8 opens hourly tasks. One arrives every hour and they can be saved.") if !s.built.has("8") else words("Et nytt timeoppdrag kommer snart.", "A new hourly task is on its way."), 0, 0)
	for i in open.size():
		var o: Dictionary = open[i]
		var h := entry(list, Look.house(int(o.id)), named(game.task_of(int(o.id))), 0, 0)
		reward(h, 12, 5, 0)
		if i == 0:
			button(h, "", "swap:%d" % int(o.hour), Look.CREAM, "u_turn").custom_minimum_size.x = 52
		button(h, words("Start", "Start"), "task:%d" % int(o.hour))
	# The next goals, so there is always something to look forward to.
	shelf_title(list, words("Senere", "Later on"))
	for i in range(int(s.farm.goal.i) + 1, mini(Goods.GOALS.size(), int(s.farm.goal.i) + 4)):
		var next: Dictionary = Goods.GOALS[i]
		var h := entry(list, game.hud.picture_of(next), named(next), 0, 0, Color("ece2ca"))
		reward(h, int(next.coins), int(next.xp), int(next.gems))
	return 0


func shelf_title(list: Node, text: String) -> HBoxContainer:
	var h := line(list, 14)
	h.alignment = BoxContainer.ALIGNMENT_BEGIN
	Look.words(h, "  " + text, 20)
	return h


func task_row(list: Node, t: Dictionary, pay: Dictionary) -> HBoxContainer:
	var kind: Dictionary = Life.Data.TODAY[int(t.i)]
	var full: bool = int(t.got) >= int(t.n)
	var h := entry(list, kind.icon, Life.task(int(t.i), int(t.n)), maxi(0, int(t.got)), int(t.n), Color("e9f7cf") if full else Color("fffaf0"))
	reward(h, int(pay.coins), int(pay.xp), 0)
	return h


func badges() -> float:
	var s: Dictionary = game.s
	board_title(words("Merker", "Badges"))
	var list := downwards(392)
	var order := range(Goods.BADGES.size())
	var level: int = game.current_level()
	var waits := func(i: int) -> bool:
		var at := int(s.farm.badges.get(str(i), 0))
		return at < 3 and Farm.stat(s, level, Goods.BADGES[i].stat) >= int(Goods.BADGES[i].n[at])
	order.sort_custom(func(a, b): return a - (1000 if waits.call(a) else 0) < b - (1000 if waits.call(b) else 0))
	for i: int in order:
		var b: Dictionary = Goods.BADGES[i]
		var at := int(s.farm.badges.get(str(i), 0))
		var need := int(b.n[mini(at, 2)])
		var ready: bool = waits.call(i)
		var h := entry(list, game.hud.picture_of(b), "%s  •  %s" % [named(b), Lang.fit(Lang.of(b, "line_") % need)], Farm.stat(s, level, b.stat), need, Color("e9f7cf") if ready else Color("fffaf0"))
		for k in 3:
			var star := Look.picture(h, "u_star", 28)
			if k >= at:
				star.modulate = Color(.3, .25, .2, .3)
		if ready:
			button(h, " %d" % [1, 1, 2][at], "do:badge:%d" % i, Look.GREEN, "u_gem")
	return 0


# ------------------------------------------------------------------------------------------ level up
func levelup() -> float:
	var feast: String = game.s.get("feast", "")
	board_title(words("Nytt nivå!", "New level!"))
	var row := line(body, 0)
	var hold := Control.new()
	hold.custom_minimum_size = Vector2(150, 140)
	row.add_child(hold)
	var star := Look.picture(hold, "u_star", 150)
	star.position = Vector2(0, -6)
	star.pivot_offset = Vector2(75, 75)
	var l := Look.words(hold, str(news), 52, Color.WHITE, true)
	l.size = Vector2(150, 140)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if !game.reduced:
		star.scale = Vector2(.2, .2)
		star.rotation = -2
		var t := create_tween().set_parallel()
		t.tween_property(star, "scale", Vector2.ONE, .6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(star, "rotation", 0.0, .6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var list := Farm.opened(news)
	if Ground.Data.GIFTS.has(str(news)):
		var gift: String = Ground.Data.GIFTS[str(news)]
		var item: Dictionary = Ground.Data.CATALOG[gift]
		centred(Look.words(body, words("Gave i boden • %s", "Gift in storage • %s") % named(item), 18))
		button(body, words("Plasser gaven", "Place gift"), "take:" + gift, Look.GREEN, gift)
	for area: Array in Ground.Data.ZONES:
		if area[0] == news and news > 1:
			list.push_front(["u_map", {"nb": area[1], "en": area[2]}])
	if news > 1 and news <= 50 and news not in [4, 17]:
		list.push_front([Look.house(news), Levels.ALL[news - 1]])
	for k: String in Ground.Data.CATALOG:
		if int(Ground.Data.CATALOG[k].level) == news and Ground.Data.CATALOG[k].get("feast", feast) == feast:
			list.append([k, Ground.Data.CATALOG[k]])
	for shelf_: Array in [[Life.Data.TOYS, "y_"], [Life.Data.WEAR, "e_"]]:
		for k: String in shelf_[0]:
			if int(shelf_[0][k].level) == news and shelf_[0][k].feast in ["", feast]:
				list.append([shelf_[1] + k, shelf_[0][k]])
	for i in Life.Data.HOUSE.size():
		if int(Life.Data.HOUSE[i].level) == news and i:
			list.push_front(["hq%02d" % (i + 1), Life.Data.HOUSE[i]])
	if !list.is_empty():
		centred(Look.words(body, words("Dette er nytt:", "Now available:"), 20))
		var h := line(body, 10)
		for it: Array in list.slice(0, 5):
			var v := card(h, 108, 124)
			goods_picture(v, it[0], 66)
			centred(Look.words(v, it[2] if it.size() > 2 else named(it[1]), 14), 118)
	var b := line(body)
	for i in range(1, Ground.Data.ZONES.size()):
		if Ground.Data.ZONES[i][0] == news:
			button(b, words("Se det nye området", "Explore new land"), "zone:%d" % i, Look.GOLD, "u_map")
	button(b, words("Fint!", "Great!"), "close").custom_minimum_size.x = 160
	return 0


# The first time the shelter is opened during a feast: a greeting, a small present and what the shop has now.
func greeting() -> float:
	var feast: String = game.s.fest.now
	var about: Dictionary = Life.Data.FEASTS[feast]
	board_title(Lang.of(about))
	var top := line(body, 18)
	Look.picture(top, "u_f_" + feast, 120)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.custom_minimum_size.x = 380
	top.add_child(v)
	Look.words(v, Lang.of(about, "hi_"), 28)
	var note := Look.words(v, words("Butikken har fått ting du bare kan kjøpe nå. Her er en liten gave fra Daria.", "The shop has things you can only buy now. Here is a small present from Daria."), 17, Color(Look.INK, .85))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var h := line(body, 10)
	var some: Array = Ground.Data.CATALOG.keys().filter(func(k): return Ground.Data.CATALOG[k].get("feast", "") == feast)
	for k: String in some.slice(0, 5):
		var c := card(h, 108, 118)
		goods_picture(c, k, 62)
		centred(Look.words(c, named(Ground.Data.CATALOG[k]), 14), 118)
	var b := line(body, 12)
	button(b, words("Ta imot 5", "Collect 5"), "do:greet", Look.PLUM, "u_gem").custom_minimum_size.x = 180
	return 0


# --------------------------------------------------------------------------------------- one building
func house() -> float:
	var s: Dictionary = game.s
	var home := building.begins_with("h")
	estate.win = self
	if estate.page == "style":
		return estate.style()
	if building.begins_with("w_"):
		return estate.station()
	if building == "h0":
		return mainhouse()
	board_title(game.name_of(building))
	var row := line(body, 16)
	var id := 0 if home else int(building)
	var got := int(s.built.get(building, 0))
	if home or got:
		var side := VBoxContainer.new()
		row.add_child(side)
		estate.picture(side, building, got, estate.paint(building), 206)
	else:
		Look.picture(row, Look.house(id) if ResourceLoader.exists("res://art/icons/%s.png" % Look.house(id)) else "u_build", 132)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 380 if home or !got or got >= 6 else 230
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(v)
	# What the next stage looks like stands on the other side.
	if got and got < 6 and !home:
		estate.picture(row, building, got + 1, estate.paint(building), 206)
	var act := line(body, 10)
	if home:
		var line_: String = [
			words("Her tar vi imot dyr som trenger oss.", "This is where we welcome animals who need us."),
			words("Hundene bor og hviler her.", "Our dogs live and rest here."), words("Kattene bor og hviler her.", "Our cats live and rest here."),
			words("Rolig lek uten tidspress.", "Gentle play without a clock.")
		][int(building.substr(1))]
		centred(Look.words(v, line_, 19))
		if building == "h0":
			var room: Dictionary = s.get("places", {"used": 0, "total": 2, "open": true})
			centred(Look.words(v, words("Plasser: %d av %d", "Places: %d of %d") % [room.used, room.total], 18))
			welcome(act)
		elif building == "h3":
			button(act, words("Lek", "Play"), "games", Look.GREEN, "u_play")
		else:
			button(act, words("Se alle", "See everyone"), "crowd", Look.GREEN, "u_paw")
		estate.brush(act)
		button(act, "", "move:" + building, Look.CREAM, "u_move").custom_minimum_size.x = 56
		return 0
	var u := upgrade(id)
	var stars := line(v, 4)
	for i in 6 if u.tier > 3 else 3:
		var star := Look.picture(stars, "u_star", 32 if u.tier < 4 else 26)
		if i >= u.tier - 1:
			star.modulate = Color(.3, .25, .2, .3)
	centred(Look.words(v, named(Buildings.ALL[id - 1]), 19 if !got else 16), 0.0 if !got or got >= 6 else 230.0)
	for base: String in Goods.HELP:
		if Goods.HELP[base].any(func(n): return int(n) == id):
			var h := line(v, 5)
			Look.picture(h, "w_" + base, 34)
			Look.words(h, words("%d %% raskere", "%d%% faster") % maxi(0, got - 1), 16)
			if got and got < 6:
				Look.words(h, "→ %d %%" % got, 16, Color("3f8a2f"))
	for job: Dictionary in s.jobs:
		if int(job.id) == id:
			countdown(v, int(job.end), words("Ferdig om %s", "Ready in %s"), 20).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hurry(act, job)
			return 0
	if u.tier > 6:
		centred(Look.words(v, words("Ferdig utbygd", "Fully upgraded"), 18, Color("3f8a2f")))
	elif !u.level_ok:
		level_tag(v, u.level)
	elif !u.house_ok:
		house_tag(v, u.house)
	else:
		var h := line(v, 6)
		Look.picture(h, "u_clock", 24)
		Look.words(h, Look.clock(u.time, game.en), 18)
		pay_row(act, u.cost, "build:%d" % id, u.can)
	for o: Dictionary in s.get("offers", []):
		if int(o.id) == id:
			button(act, named(game.task_of(id)), "task:%d" % int(o.hour), Look.GOLD, "u_play")
			break
	if id == int(Life.Data.NEST.built) and s.built.has(str(id)):
		button(act, words("Barnestua", "The nursery"), "nursery", Look.GOLD, "u_heart")
	if s.built.has(str(id)):
		estate.brush(act)
	if s.built.has(str(id)) and id not in Ground.Data.DOCKS:
		button(act, "", "move:" + building, Look.CREAM, "u_move").custom_minimum_size.x = 56
	return 0


# Diamonds finish a job at once; the last minute is always free.
func hurry(act: Node, job: Dictionary) -> void:
	var cost: int = 0 if game.free_rush() else Life.finish_price(maxi(0, int(job.end) - int(game.api.now())))
	button(act, words("Ferdig nå • GRATIS", "Finish now • FREE") if cost == 0 else " %d" % cost, ("?" if cost else "") + "do:finish:%d:%d" % [cost, int(job.id)], Look.GREEN, "u_bolt" if cost == 0 else "u_gem")
	button(act, words("Avbryt", "Cancel"), "?do:cancel:%d" % int(job.id), Look.CREAM)


# Whoever stands first on the pier, or the page about new animals when nobody can come in now.
func welcome(act: Node) -> void:
	var s: Dictionary = game.s
	if s.places.open and int(s.get("pier", {}).get("n", 1)):
		button(act, words("Ta imot %s", "Welcome %s") % game.title_for(game.next_case()), "next", Look.GREEN, "u_paw")
	else:
		button(act, words("Nye dyr", "New arrivals"), "arrivals", Look.GOLD, "u_paw")


# The heart of the shelter. It decides how far everything else can grow.
func mainhouse() -> float:
	var s: Dictionary = game.s
	var at := int(s.get("house", 1))
	var steps: Array = Life.Data.HOUSE
	board_title(words("Hovedhuset", "Main house"))
	var row := line(body, 18)
	var left := VBoxContainer.new()
	row.add_child(left)
	goods_picture(left, "hq%02d" % at, 168)
	centred(Look.words(left, named(steps[at - 1]), 20))
	centred(Look.words(left, words("Nivå %d av %d", "Level %d of %d") % [at, steps.size()], 15, Color(Look.INK, .75)))
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 360
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	row.add_child(v)
	var act := line(body, 10)
	var room: Dictionary = s.get("places", {"used": 0, "total": 2, "open": true})
	for job: Dictionary in s.jobs:
		if int(job.id) == 0:
			centred(Look.words(v, words("Bygges om til %s", "Becoming the %s") % named(steps[at]), 19))
			countdown(v, int(job.end), words("Ferdig om %s", "Ready in %s"), 21).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hurry(act, job)
			welcome(act)
			return 0
	if at < steps.size():
		var next: Dictionary = steps[at]
		var h := line(v, 10)
		goods_picture(h, "hq%02d" % (at + 1), 92)
		var facts := VBoxContainer.new()
		h.add_child(facts)
		Look.words(facts, words("Neste: %s", "Next: %s") % named(next), 18)
		var wait := line(facts, 6)
		wait.alignment = BoxContainer.ALIGNMENT_BEGIN
		Look.picture(wait, "u_clock", 22)
		Look.words(wait, Look.clock(int(next.time), game.en), 17)
		var news := PackedStringArray([words("+25 plass i forrådet", "+25 storage")])
		if (at + 1) % 3 == 0:
			news.append(words("+2 dyreplasser", "+2 animal places"))
		if at <= 6:
			news.append(words("nye bygg", "new buildings"))
		if at + 1 in [7, 9, 11]:
			news.append(words("bygg på trinn %d", "stage %d buildings") % {7: 4, 9: 5, 11: 6}[at + 1])
		news.append(words("flere skåler", "more bowls"))
		centred(Look.words(v, words("Gir: ", "Brings: ") + ", ".join(news), 15, Color(Look.INK, .85)))
		if game.current_level() < int(next.level):
			level_tag(v, int(next.level))
		else:
			pay_row(act, int(next.cost), "house:%d" % int(next.cost), int(s.coins) >= int(next.cost) and Life.hands_busy(s) < Life.crew(s))
	else:
		centred(Look.words(v, words("Det fineste huset på hele kysten!", "The finest house on the whole coast!"), 19, Color("3f8a2f")))
	centred(Look.words(v, words("Dyreplasser: %d av %d", "Animal places: %d of %d") % [room.used, room.total], 16))
	welcome(act)
	button(act, "", "move:h0", Look.CREAM, "u_move").custom_minimum_size.x = 56
	return 0


# Something happened. What it is, what helps and what it gives.
func event() -> float:
	var s: Dictionary = game.s
	if !s.has("event"):
		board_title(words("Alt er rolig", "All is calm"))
		centred(Look.words(body, words("Ingenting skjer akkurat nå.", "Nothing is going on right now."), 19))
		return 0
	var e: Dictionary = Life.event(s.event.id)
	board_title(named(e))
	var row := line(body, 18)
	var picture: String = game.work.SIGHTS.get(e.id, PICTURES.get(e.id, "u_event"))
	Look.picture(row, picture if Look.has(picture) else "u_event", 124)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 380
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 8)
	row.add_child(v)
	centred(Look.words(v, Lang.of(e, "line_"), 19))
	var pay := line(v, 6)
	if !e.has("picks"):
		reward(pay, roundi(int(e.coins) * (1 + game.current_level() / 20.0)), int(e.xp), 1 if e.bonus == "gem" else 0)
	if e.bonus not in ["", "gem"]:
		Look.picture(pay, "g_" + e.bonus, 30)
	centred(countdown(v, int(s.event.until), words("Går over om %s", "Passes in %s"), 15))
	var act := line(body, 10)
	var how: PackedStringArray = e.how.split(":")
	match how[0]:
		"good":
			var n := int(how[2])
			var have := Farm.have(s, how[1])
			Look.picture(act, "g_" + how[1], 44)
			Look.words(act, "%d/%d" % [have, n], 20, Color("3f8a2f") if have >= n else Color("c23b2a"))
			button(act, words("Gi", "Give"), "do:event:%d" % int(s.event.no), Look.GREEN if have >= n else Look.STONE, "u_gift", have < n)
		"tap":
			button(act, words("Vis meg", "Show me"), "goto_event", Look.GOLD, "u_hand")
		"pick":
			# Two ways to solve it. What comes of it is told afterwards.
			var both := VBoxContainer.new()
			both.add_theme_constant_override("separation", 8)
			act.add_child(both)
			for i in e.picks.size():
				button(both, named(e.picks[i]), "do:event:%d:%d" % [int(s.event.no), i], [Look.GREEN, Look.TEAL][i]).custom_minimum_size.x = 430
		"do":
			var need := int(how[-1])
			Look.words(act, "%d/%d" % [need - int(s.event.left), need], 22)
			for t: Dictionary in Life.Data.TODAY:
				if t.stat == ":".join(how.slice(1, -1)):
					button(act, words("Vis meg", "Show me"), "goto:" + t.go, Look.GOLD, t.icon)
					break
		"litter":
			button(act, words("Red opp et mykt hjørne", "Make up a soft corner"), "do:event:%d" % int(s.event.no), Look.GREEN, "u_heart")
		"stray":
			button(act, words("Kom inn, du", "Come on in"), "do:event:%d" % int(s.event.no), Look.GREEN, "u_heart")
		"intake":
			button(act, words("Ta imot %s", "Welcome %s") % game.title_for(game.next_case()), "next", Look.GREEN if s.places.open else Look.STONE, "u_paw")
		_:
			for c: Dictionary in s.residents:
				if c.has("life") and !c.get("partner", false) and (e.how == "hot" and float(c.life.temp) < 60 or e.how == "muddy" and int(c.caseNo) in s.event.get("pets", []).map(func(n): return int(n)) and float(c.life.coat) < 60 or e.how == "groomed"):
					button(act, words("Stell %s", "Groom %s") % game.title_for(int(c.caseNo)), "salon:%d:bath" % int(c.caseNo), Look.GREEN, "u_soap")
					break
	return 0


# Films for diamonds. What to do and what it gives is said before every film, and saying no costs nothing.
func film_strip() -> void:
	var f: Dictionary = game.films.book
	if f.is_empty():
		return
	var offer := words("Se {need} reklamefilmer og få {gems} diamanter", "Watch {need} ads and get {gems} diamonds").format({"need": int(f.need), "gems": int(f.gems)})
	var low: bool = game.current_level() < int(f.level)
	var rest: bool = game.films.resting()
	var row := entry(body, "u_gem", offer, int(f.n), int(f.need), Color("e9f7cf") if !rest and !low else Color("fffaf0"))
	if low:
		Look.words(row, words("Fra nivå %d", "From level %d") % int(f.level), 16)
	elif rest:
		countdown(row, int(f.next), words("Neste runde om %s", "Next round in %s"), 16)
	else:
		button(row, words("Se film {n} av {need}", "Watch ad {n} of {need}").format({"n": int(f.n) + 1, "need": int(f.need)}), "film", Look.GREEN)
	if !low and !rest:
		Look.words(row, words("Reklame for alle aldre. Den bygger ikke på hvem du er.", "Ads for all ages. They are not based on who you are."), 14)


# Diamonds for money. The phone's own shop shows the real price and asks before anything is paid.
func gems() -> float:
	board_title(words("Diamanter", "Diamonds"))
	var row := line(body, 10)
	for i in Life.Data.PACKS.size():
		var it: Dictionary = Life.Data.PACKS[i]
		var c := card(row, 128, 232, Color("ead9f7") if i > 2 else Color("fffaf0"))
		goods_picture(c, "u_gems" if i else "u_gem", 58 + i * 7)
		centred(Look.words(c, str(int(it.gems)), 24, Color.WHITE, true))
		centred(Look.words(c, named(it), 13, Color(Look.INK, .8))).size_flags_vertical = SIZE_EXPAND_FILL
		button(c, game.price_of(it), "buygems:" + it.sku, Look.GREEN)
	film_strip()
	centred(Look.words(body, words("Diamanter kan også tjenes: hvert femte nivå, mål, merker og fulle ferger. Alt i spillet kan nås uten å betale, bortsett fra noen få pynteting og hjelpere.", "Diamonds can also be earned: every fifth level, goals, badges and full ferries. Everything can be reached without paying, except a few decorations and helpers."), 15, Color(Look.INK, .85)))
	game.grown.fetch()
	game.grown.strip(body)
	var foot := line(body, 14)
	Look.words(foot, words("Spør en voksen før du kjøper.", "Ask a grown-up before you buy."), 15, Color(Look.INK, .8))
	button(foot, words("For voksne", "For grown-ups"), "purse", Look.CREAM, "u_lock")
	return 0


func crowd() -> float:
	var s: Dictionary = game.s
	board_title(words("Dyrene våre", "Our animals"))
	var list := downwards(392)
	var pets: Dictionary = s.get("pets", {"used": 0, "total": 3})
	var mine := entry(list, "u_heart", words("Mine dyr %d/%d", "My pets %d/%d") % [int(pets.used), int(pets.total)], 0, 0, Color("ffe7cf"))
	for pet: Dictionary in s.get("residents", []):
		if pet.has("mine"):
			button(mine, "", "salon:%d:play" % int(pet.caseNo), Look.CREAM, game.portrait(int(pet.caseNo))).custom_minimum_size.x = 58
	if int(pets.used) == 0:
		Look.words(mine, words("Adopter i stellerommet etter mottak.", "Adopt in the care room after check-in."), 16)
	var room: Dictionary = s.get("places", {"used": 0, "total": 2, "open": true})
	var h := entry(list, "u_home", words("Neste gjest: %s", "Next guest: %s") % game.title_for(game.next_case()), int(room.used), int(room.total), Color("fff3c4"))
	button(h, words("Nye dyr", "New arrivals"), "arrivals", Look.GREEN if room.get("open", true) and int(s.get("pier", {}).get("n", 1)) else Look.GOLD, "u_paw")
	var ready: bool = s.get("nests", []).any(func(x): return int(x.get("out", x.due)) <= game.api.now() or x.has("pups") and !x.get("seen", false))
	var nest := entry(list, "pet_cavapoo", words("Barnestua", "The nursery"), s.get("nests", []).size(), int(s.get("nestRoom", 1)), Color("e9f7cf") if ready else Color("fffaf0"))
	button(nest, words("Åpne", "Open"), "nursery", Look.GREEN if ready else Look.GOLD)
	var all := line(list, 10)
	# Only what somebody needs: full bowls and full tummies are a tick instead of a button.
	if s.bowls.values().any(func(b): return b.k == "water" and int(b.n) < int(Life.Data.BOWLS.water.cap)):
		button(all, words("Fyll alt vannet", "Fill all water"), "do:waterall", Look.BLUE, "u_thirst")
	else:
		Look.picture(all, "u_check", 28)
		Look.words(all, words("Vannet er fullt", "Water is full"), 16)
	var empty: Array = s.get("residents", []).filter(func(c): return !c.get("partner", false) and c.has("life") and Life.level_now(c, "food", game.api.now()) < 80)
	var hungry := func(meal: String) -> bool:
		return empty.any(func(c): return Life.meal_fits(Life.Data.MEALS[meal], game.feline(int(c.caseNo))))
	for cat in [false, true]:
		var meal := Life.at_hand(s, ["food"], cat)
		if meal != "" and Life.Data.MEALS[meal].who in ["any", "cat" if cat else "dog"] and !(cat and Life.Data.MEALS[meal].who == "any"):
			if hungry.call(meal):
				button(all, words("Mat alle", "Feed all") if Life.Data.MEALS[meal].who == "any" else words("Mat kattene", "Feed cats") if cat else words("Mat hundene", "Feed dogs"), "do:feedall:" + meal, Look.GREEN, "g_" + meal)
	if empty.is_empty() and !s.get("residents", []).is_empty():
		Look.picture(all, "u_check", 28)
		Look.words(all, words("Alle er mette", "Everybody is full"), 16)
	button(all, words("Fløyt", "Whistle"), "whistle", Look.GOLD, "u_whistle")
	for c: Dictionary in s.get("residents", []):
		var id := int(c.caseNo)
		var e := entry(list, game.portrait(id), "%s  •  %s, %s\n%s" % [game.title_for(id), game.breed_of(id), game.age_text(c), words("Hos en partner", "With a partner") if c.get("partner", false) else game.next_step(c)], 0, 0)
		if int(c.get("nap", 0)) > game.api.now():
			Look.words(e, "zZ", 20, Color("6f86b5"))
		for i in 5:
			Look.picture(e, "u_heart", 18).modulate = Color.WHITE if float(c.needs[3]) > i * 20 + 8 else Color(.3, .2, .2, .3)
		if c.has("wish") and int(c.wish.at) <= game.api.now() and !c.get("partner", false):
			Look.picture(e, "g_" + c.wish.g if c.wish.g != "" else {"cuddle": "u_heart", "play": "u_play"}[c.wish.k], 34)
		for k: String in c.get("asks", []).slice(0, 3):
			Look.picture(e, Life.ASKS[k][0], 34)
		if !c.get("partner", false) and c.has("life"):
			button(e, "", "salon:%d" % id, Look.TEAL, "u_soap").custom_minimum_size.x = 56
		button(e, words("Gå til", "Go to"), "pet:%d" % id, Look.GOLD)
	return 0
