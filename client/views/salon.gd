extends Control
# The care room: one animal at full size. Feed, wash, cut, clip nails, vaccinate, play and dress up.
# Everything is done with a finger: lift a thing out of the tray and use it on the animal. Buttons only choose.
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
const CORNER = {"food": "play", "bath": "tub", "clip": "stand", "health": "vet", "play": "play", "clothes": "stand"}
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
var hint_at := 0.0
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
var eating := ""
var bitten := .42
var drops: Dictionary = {}
var bars: Dictionary = {}
var hint := ""
var sure := ""
# A card the finger rests on. Pulled upward it comes along as a thing in the hand.
var lift: Dictionary = {}
var lifted := false
var stuck := 0.0
var help := Button.new()
var stroke := 0.0
var by_hand := DisplayServer.get_name() != "headless"
var play := preload("res://views/toybox.gd").new()
var gym := preload("res://views/gym.gd").new()
var clinic := preload("res://views/clinic.gd").new()
# Where the finger went down in the playroom, and whether it has begun to slide the picture along.
var press_at := Vector2.ZERO
var sliding := false
# The player has slid the picture somewhere else, so the camera does not follow the animal home.
var wander := false
var apart := 0.0
# Where the tray and the tabs stand when they are up.
var stands := [0.0, 0.0]
const BODY = ["back", "chest", "neck", "ear"]
# Rubbing: how many strokes one ring takes.
const TOUGH = {"soap": 1.0, "water": .8, "towel": .7, "comb": 1.0, "clip": 1.1, "calm": .9, "cuddle": 1.0}
const SLOTS = {"neck": "neck", "head": "eyes", "body": "back", "back": "back"}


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
	add_child(help)
	help.visible = false
	help.add_theme_font_size_override("font_size", 16)
	Look.dress(help, Look.STONE, 18, 12, 4)
	help.pressed.connect(func():
		if job.get("kind", "") == "romp":
			put_away()
		elif !job.is_empty():
			job.auto = true
	)
	play.room = self
	gym.room = self
	clinic.room = self
	add_child(clinic)
	clinic.ready()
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
		tab = {"drink": "food", "cool": "bath", "comb": "bath", "nails": "health", "vax": "health", "warm": "health", "cuddle": "health", "teeth": "health", "ears": "health", "help": "health", "exam": "health"}.get(at, at)
	elif !animal().get("asks", []).is_empty():
		var needs: String = Life.ASKS[animal().asks[0]][1]
		tab = {"drink": "food", "cool": "bath", "nails": "health", "vax": "health", "warm": "health", "teeth": "health", "ears": "health", "help": "health"}.get(needs, needs)
	stop()
	visible = true
	game.room.corner = CORNER[tab]


# The toy goes back on the shelf, and the friend strolls home from wherever it was.
func put_away() -> void:
	toy.visible = false
	game.fx.play("pop")
	if play.how == "splash":
		play.mode = "leave"
		gym.come_home(func(): stop())
		return
	var at: Vector3 = game.actor.position
	var turn: float = game.actor.rotation.y
	stop()
	game.actor.position = Vector3(at.x, game.room.PLACES.play[0].y, at.z)
	game.actor.rotation.y = turn
	gym.come_home(func(): pass)


# The next animal, those who need something first.
func step(way: int) -> void:
	var all: Array = game.s.residents.filter(func(c): return !c.get("partner", false) and c.has("life")).map(func(c): return int(c.caseNo))
	if all.size() < 2:
		return
	game.fx.play("pop")
	unname()
	pet = all[posmod(all.find(pet) + way, all.size())]
	game.chosen = pet
	stop()
	game.draw_ui()


func shut() -> void:
	stop()
	unname()
	visible = false


func stop() -> void:
	gym.away()
	clinic.high = 0.0
	if game.actor:
		game.actor.dizzy = 0.0
	if !job.is_empty() and job.kind == "romp":
		play.away()
	job = {}
	hint = ""
	stuck = 0.0
	help.visible = false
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
	if game.twin.visible:
		game.twin.look_after(c.life, true)
		game.twin.dress(c.life.wear)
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
		var here: Array = {"food": ["thirsty", "hungry", "extra"], "bath": ["dirty", "hot"], "clip": ["hair"], "health": ["vaccine", "nails", "cold", "teeth", "ears", "hurt"], "play": ["zoom"]}.get(t[0], [])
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
			var why := no("bath")
			card("u_thirst", words("Rent vann", "Plain water"), words("Gratis", "Free") if why.is_empty() else enough(why[0]), "wash:", why.is_empty(), "" if why.is_empty() else "u_check", Color("fffaf0"), why)
			for k: String in Life.meals(game.s, ["wash"], cat(), game.current_level() + 1):
				goods_card(k, "wash")
			var rested: bool = !c.life.has("combed") or game.api.now() - int(c.life.combed) >= 14400
			card("u_comb", words("Gre pelsen", "Comb the coat"), words("Gratis", "Free") if rested else Look.clock(int(c.life.combed) + 14400 - game.api.now(), game.en), "comb", rested, "", Color("fffaf0"), no("comb"))
		"clip":
			for k: String in Life.Data.STYLES:
				var it: Dictionary = Life.Data.STYLES[k]
				var ok: bool = game.current_level() >= int(it.level)
				card("cut_%s_%s" % [k, "cat" if cat() else "dog"], Lang.of(it), (str(int(it.price)) if int(it.price) else words("Gratis", "Free")) if ok else words("Nivå %d", "Level %d") % int(it.level), "cut:" + k, ok and no("clip", k).is_empty(), "u_coin" if ok and int(it.price) else "", Color("ffe59a") if k == c.life.style else Color("fffaf0"), no("clip", k) if ok else [])
				if ok and int(it.price) and no("clip", k).is_empty():
					swap_chip(list.get_child(-1), int(it.price), "cut:%s:%d" % [k, Life.in_gems(int(it.price))], "cut:" + k)
		"health":
			ailing()
			card("u_nails", words("Klipp klørne", "Trim nails"), words("For lange", "Too long") if float(c.life.nails) >= 60 else words("Litt lange", "A bit long") if float(c.life.nails) >= 30 else words("Fine", "Neat"), "paws", float(c.life.nails) >= 30, "", Color("fffaf0"), no("nails"))
			var due: bool = int(c.life.shots) < 3 and int(c.life.vaxAt) <= game.api.now()
			var price := fee("dose") if game.s.get("clinic", {}).has("first") else [words("Gratis", "Free"), ""]
			card("u_vaccine", words("Vaksine %d av 3", "Vaccine %d of 3") % mini(3, int(c.life.shots) + 1), price[0] if due else words("Ferdig", "Done") if int(c.life.shots) >= 3 else Look.clock(int(c.life.vaxAt) - game.api.now(), game.en), "shot", due, price[1] if due else "", Color("fffaf0"), no("vax"))
			checks()
			card("g_blanket", words("Varmt teppe", "Warm blanket"), words("Gratis", "Free") if float(c.life.temp) < 60 else enough("WARM"), "warm", float(c.life.temp) < 60, "", Color("fffaf0"), no("warm"))
			card("u_heart", words("Kos litt", "Cuddle"), "", "cuddle", true)
			cupboard()
		"play":
			card("u_play", words("Lek sammen", "Play together"), words("Gratis", "Free"), "together")
			if cat() and game.current_level() >= int(Goods.GOODS.catnip.level):
				var bored := no("nip")
				var many := Farm.have(game.s, "catnip")
				if !bored.is_empty():
					card("g_catnip", words("Kattemynte", "Catnip"), enough(bored[0]), "nip", false, "u_clock" if bored[0] == "NIPPED" else "", Color("eee3c8"), bored)
				else:
					card("g_catnip", words("Kattemynte", "Catnip"), "× %d" % many if many else words("Dyrk først", "Grow some"), "nip", many > 0, "", Color("dff2c4") if many else Color("fffaf0"))
			var options: Array = Life.Data.TOYS.keys().filter(func(k): return Life.Data.TOYS[k].who in ["any", "cat" if cat() else "dog"])
			options.sort_custom(func(a, b): return int(Life.Data.TOYS[a].level) < int(Life.Data.TOYS[b].level))
			var near := nearest(options, Life.Data.TOYS, func(k): return game.s.toys.has(k))
			for k: String in near:
				var it: Dictionary = Life.Data.TOYS[k]
				shop_card("y_" + k, it, game.s.toys.has(k), "romp:" + k, "buytoy:" + k, float(c.life.energy) >= 25)
			more(options, near, Life.Data.TOYS)
		"clothes":
			var kinds: Array = Life.Data.WEAR.keys()
			kinds.sort_custom(func(a, b): return worth(a) < worth(b))
			var near := nearest(kinds, Life.Data.WEAR, func(k): return int(game.s.closet.get(k, 0)) > 0)
			for k: String in near:
				var it: Dictionary = Life.Data.WEAR[k]
				var on: bool = c.life.wear.get(it.slot, "") == k
				var free: int = int(game.s.closet.get(k, 0)) - game.s.residents.filter(func(r): return r.has("life") and r.life.wear.get(it.slot, "") == k and int(r.caseNo) != pet).size()
				shop_card("e_" + k, it, free > 0, "wear:%s:%s" % [it.slot, "" if on else k], "buywear:" + k, true, on)
			more(kinds, near, Life.Data.WEAR)
	layout.call_deferred()


# Somebody is hurt or ill: first in the row, and it says what will be used.
func ailing() -> void:
	var ill: Dictionary = clinic.hurt()
	if ill.is_empty():
		return
	var of: Dictionary = clinic.about(ill.k)
	if int(ill.who) != pet:
		return
	var cost := 0
	for q: Array in of.steps:
		if q[1] != "" and int(game.s.clinic.stock.get(q[1], 0)) < 1:
			cost += int(round(Life.from_bag(q[1], game.current_level()) * 1.25))
	card(clinic.STEPS[of.steps[0][0]][0] if clinic.STEPS[of.steps[0][0]][0] != "" else "t_bandage", Lang.of(of), words("Hjelp nå", "Help now") if cost == 0 else str(mini(cost, int(game.s.coins))), "help", true, "" if cost == 0 else "u_coin", Color("ffd2c2"))


# What one use costs: nothing from the cupboard, or the price of one. Never a reason to turn anybody away.
func fee(k: String, gear := "") -> Array:
	var v: Dictionary = game.s.get("clinic", {"gear": {}, "stock": {}})
	var cost := 0 if int(v.stock.get(k, 0)) > 0 else Life.from_bag(k, game.current_level())
	if gear != "" and !v.gear.has(gear) and !(gear == "brush" and v.gear.has("sonic")):
		cost += Life.cure_price(int(Life.Data.CLINIC.borrow[gear]), game.current_level())
	cost = mini(cost, int(game.s.coins))
	return ["× %d" % int(v.stock.get(k, 0)) if cost == 0 and int(v.stock.get(k, 0)) > 0 else words("Gratis", "Free") if cost == 0 else str(cost), "u_coin" if cost else ""]


# Teeth, ears, the tablet and the big check-up.
func checks() -> void:
	if !game.s.has("clinic"):
		return
	var v: Dictionary = game.s.clinic
	var rows := [
		["teeth", "t_sonic" if v.gear.has("sonic") else "t_toothbrush", words("Puss tennene", "Brush teeth"), "paste", "brush", int(Life.Data.CLINIC.gear.brush.level)],
		["ears", "t_earlight", words("Rens ørene", "Clean ears"), "drops", "earlight", int(Life.Data.CLINIC.gear.earlight.level)],
		["exam", "t_stetho", words("Helsesjekk", "Check-up"), "", "", int(Life.Data.CLINIC.gear.stetho.level)],
		["worm", "t_wormtab", words("Ormekur", "Worm tablet"), "wormtab", "", int(Life.Data.CLINIC.stock.wormtab.level)]
	]
	for r: Array in rows:
		if game.current_level() < r[5]:
			continue
		var why := no(r[0])
		if !why.is_empty():
			card(r[1], r[2], enough(why[0]), r[0], false, "u_check", Color("eee3c8"), why)
		elif r[0] == "exam" and !v.gear.has("stetho"):
			# The first time the stethoscope is bought, right here.
			var price := int(Life.Data.CLINIC.gear.stetho.price)
			var b := card(r[1], r[2], str(price), "gear:stetho", int(game.s.coins) >= price, "u_coin", Color("dff2c4"))
			if sure == "buygear:stetho":
				Look.dress(b, Look.RED, 16, 4, 4)
		else:
			var cost: Array = [words("Gratis", "Free"), ""] if r[3] == "" else fee(r[3], r[4])
			card(r[1], r[2], cost[0], r[0], true, cost[1], Color("ffe59a") if r[0] in animal().asks else Color("fffaf0"))


# The medicine cupboard: what is used up is bought five at a time, and what lasts is bought once.
func cupboard() -> void:
	if !game.s.has("clinic"):
		return
	var v: Dictionary = game.s.clinic
	var lvl: int = game.current_level()
	var low: Array = Life.Data.CLINIC.stock.keys().filter(func(k): return int(Life.Data.CLINIC.stock[k].level) <= lvl and v.has("first"))
	low.sort_custom(func(a, b): return int(v.stock.get(a, 0)) < int(v.stock.get(b, 0)))
	for k: String in low:
		var it: Dictionary = Life.Data.CLINIC.stock[k]
		var cost := Life.from_bag(k, lvl) * 5
		var b := card("t_" + k, "%s (%d)" % [Lang.of(it), int(v.stock.get(k, 0))], "+5:  %d" % cost, "stockup:%s:5:%d" % [k, cost], int(game.s.coins) >= cost and int(v.stock.get(k, 0)) <= 45, "u_coin", Color("dff2c4"))
		b.tooltip_text = Lang.of(it)
	var ahead := 0
	for k: String in Life.Data.CLINIC.gear:
		var it: Dictionary = Life.Data.CLINIC.gear[k]
		if v.gear.has(k) or ahead >= 2 or k == "stetho" and int(it.level) <= lvl:
			continue
		var buy := "buygear:" + k
		var picture: String = {"brush": "t_toothbrush"}.get(k, "t_" + k)
		if int(it.level) > lvl:
			ahead += 1
			card(picture, Lang.of(it), words("Nivå %d", "Level %d") % int(it.level), "", false, "u_lock", Color("e6dcc4"))
			continue
		var b := card(picture, Lang.of(it), str(int(it.price)), "gear:" + k, int(game.s.coins) >= int(it.price), "u_coin", Color("dff2c4"))
		b.tooltip_text = "%s. %s" % [Lang.of(it), Lang.say(it.line_nb, it.line_en)]
		if sure == buy:
			Look.dress(b, Look.RED, 16, 4, 4)


# What the player owns, everything that can be bought now, and the next three levels away.
func nearest(kinds: Array, catalog: Dictionary, owned: Callable) -> Array:
	var mine := kinds.filter(owned)
	return mine + game.windows.preview_levels(kinds.filter(func(k): return k not in mine and sold(catalog[k])), catalog, game.current_level())


# Holiday things are only sold while the holiday lasts, and some things are presents and never sold.
func sold(it: Dictionary) -> bool:
	return int(it.price) + int(it.gems) > 0 and it.feast in ["", game.s.get("feast", "")]


func more(kinds: Array, shown: Array, catalog: Dictionary) -> void:
	var later: Array = game.windows.later_levels(kinds.filter(func(k): return sold(catalog[k])), shown, catalog)
	if !later.is_empty():
		card("u_lock", "+%d %s" % [later.size(), words("til senere", "more to come")], words("Nivå %d", "Level %d") % int(later.min()), "", false)


# Own things first, then the theme of the season, then by level.
func worth(k: String) -> int:
	var it: Dictionary = Life.Data.WEAR[k]
	var theme: bool = it.theme != "" and it.theme in [game.s.get("feast", ""), {"w": "winter", "s": "spring", "u": "summer", "a": "autumn"}[Life.season(game.s)]]
	return int(it.level) + (0 if int(game.s.closet.get(k, 0)) else 100 if theme else 200)


func layout() -> void:
	var edge: Rect2 = game.edge
	side.custom_minimum_size = Vector2(252, 0)
	side.reset_size()
	side.position = Vector2(16 + edge.position.x, 84 + edge.position.y)
	# The cards stand beside the facts about the animal, never under them.
	var from := 30 + edge.position.x
	if side.position.y + side.size.y > size.y - 194 - edge.size.y - 48:
		from = side.position.x + side.size.x + 12
	var room := size.x - from - 16 - edge.size.x
	tray.custom_minimum_size = Vector2(minf(minf(900, room), list.get_combined_minimum_size().x + 64), 184)
	tray.reset_size()
	tray.position = Vector2(maxf(from, (size.x - tray.size.x) / 2), size.y - tray.size.y - 10 - edge.size.y)
	tabs.reset_size()
	tabs.position = Vector2(maxf(from, tray.position.x + (tray.size.x - tabs.size.x) / 2), tray.position.y - tabs.size.y + 6)
	stands = [tray.position.y, tabs.position.y]
	if tab != "play":
		apart = 0.0
	cross.position = Vector2(size.x - 72 - edge.size.x, 84 + edge.position.y)
	side.position.x -= apart * 310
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
	var stage := HBoxContainer.new()
	info.add_child(stage)
	Look.picture(stage, "u_star" if int(c.get("age", {}).get("stage", 1)) != 0 else "u_family", 20)
	var word: String = game.age_word(c)
	Look.words(stage, word if "•" in word else word + "  •  " + game.coat_name(pet), 14, Color(Look.INK, .8))
	bars.clear()
	var rows := [
		["food", "u_hungry", float(c.life.food)], ["water", "u_thirst", float(c.life.water)], ["coat", "u_soap", float(c.life.coat)],
		["hair", "u_hair", 100 - float(c.life.hair)], ["nails", "u_nails", 100 - float(c.life.nails)], ["temp", "u_thermo", float(c.life.temp)],
		["energy", "u_zoom", float(c.life.energy)]
	]
	if tab == "health" and c.life.has("health"):
		# In the vet's corner: what the vet looks at, and the health passport.
		rows = [["teeth", "t_toothbrush", 100 - float(c.life.health.teeth)], ["ears", "t_earlight", 100 - float(c.life.health.ears)], ["nails", "u_nails", 100 - float(c.life.nails)], ["temp", "u_thermo", float(c.life.temp)]]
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
	if tab == "health" and c.life.has("stamps"):
		passport(c)
	var foot := HBoxContainer.new()
	info.add_child(foot)
	var ready := Life.groomed(c)
	Look.picture(foot, "u_check" if ready else "u_heart", 28)
	if c.has("mine"):
		Look.words(foot, words("Bor hos deg for alltid", "At home with you forever"), 16)
		if tab == "play":
			return
		var play_button := Button.new()
		info.add_child(play_button)
		play_button.text = words("Lek sammen", "Play together")
		play_button.custom_minimum_size.y = 48
		Look.dress(play_button, Look.GREEN, 14, 10, 4)
		play_button.pressed.connect(func(): game.act("together:%d" % pet))
		return
	Look.words(foot, words("Klar for en familie", "Ready for a family") if ready else words("Trivsel %d av 100", "Wellbeing %d of 100") % int(c.well), 16)
	var options := HBoxContainer.new()
	info.add_child(options)
	if int(c.step) >= 9 and !c.get("partner", false):
		# One window for all of it: a family, the owner, or a home here with the player.
		var adopt := Button.new()
		options.add_child(adopt)
		adopt.text = words("Finn et hjem", "Find a home")
		adopt.custom_minimum_size = Vector2(100, 48)
		adopt.add_theme_font_size_override("font_size", 16)
		Look.dress(adopt, Look.GREEN, 14, 10, 4)
		adopt.pressed.connect(func(): game.act("adopthere:%d" % pet))
	var keep := Button.new()
	options.add_child(keep)
	keep.custom_minimum_size.y = 48
	keep.text = words("Tillat besøk", "Allow visits") if c.get("kept", false) else words("Pause besøk", "Pause visits")
	keep.add_theme_font_size_override("font_size", 16)
	Look.dress(keep, Look.PLUM if c.get("kept", false) else Look.TEAL, 14, 10, 4)
	keep.pressed.connect(func(): send("keep:%d" % pet))


# Six stamps. All of them, and the new family gets a friend in the best of health.
func passport(c: Dictionary) -> void:
	var box := PanelContainer.new()
	info.add_child(box)
	box.add_theme_stylebox_override("panel", Look.inset_(Color("eadcb6"), 12, 2, 7))
	var v := VBoxContainer.new()
	box.add_child(v)
	v.add_theme_constant_override("separation", 3)
	var full: bool = range(6).all(func(i): return Life.stamped(c, i))
	Look.words(v, words("Helsepass: alt i orden", "Health passport: all in order") if full else words("Helsepass", "Health passport"), 15)
	var h := HBoxContainer.new()
	v.add_child(h)
	h.add_theme_constant_override("separation", 4)
	for i in 6:
		var p := Look.picture(h, ["u_vaccine", "t_stetho", "t_toothbrush", "t_earlight", "t_wormtab", "u_nails"][i], 32)
		p.modulate = Color.WHITE if Life.stamped(c, i) else Color(.35, .28, .2, .28)
		if Life.stamped(c, i):
			Look.picture(p, "u_check", 15).position = Vector2(19, 18)


var name_box: PanelContainer


# Puts the name box away. The next animal must not get the name that was meant for this one.
func unname() -> bool:
	if !is_instance_valid(name_box) or name_box.is_queued_for_deletion():
		return false
	name_box.queue_free()
	return true


func rename() -> void:
	# The pencil opens the box, and closes it again.
	if unname():
		return
	var box := PanelContainer.new()
	name_box = box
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


# With a reason why not, the animal shakes its head when somebody tries.
func card(picture: String, name_: String, note: String, what: String, ok := true, tag := "", color := Color("fffaf0"), why := []) -> Button:
	var b := Button.new()
	list.add_child(b)
	b.custom_minimum_size = Vector2(114, 128)
	b.mouse_filter = MOUSE_FILTER_PASS
	Look.dress(b, color, 16, 4, 4)
	var p := Look.picture(b, picture if Look.has(picture) else "u_heart", 58)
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
	if ok and what.get_slice(":", 0) not in ["buy", "shop", ""]:
		b.button_down.connect(func(): lift = {"what": what, "card": b, "from": get_viewport().get_mouse_position()})
	b.pressed.connect(func():
		if lifted:
			return
		if ok:
			begin(what, b)
		elif !why.is_empty():
			stop()
			game.turn_down(pet, why[0], why[1], why[2])
		else:
			game.fx.play("pop")
	)
	return b


# The word on a card for something the animal has had enough of.
func enough(code: String) -> String:
	return {
		"FULLUP": words("Mett", "Full"), "TREATS": words("Nok i dag", "Enough today"), "CLEAN": words("Ren", "Clean"), "SHORT": words("Fin", "Neat"),
		"WARM": words("Varm nok", "Warm enough"), "TIRED": words("Sliten", "Tired"), "TEETHOK": words("Rene", "Clean"), "EARSOK": words("Rene", "Clean"),
		"CHECKED": words("Sjekket", "Checked"), "TABLET": words("Tatt", "Taken"), "NIPPED": words("Senere", "Later"), "KITTEN": words("For ung", "Too young")
	}.get(code, "")


func no(what: String, item := "") -> Array:
	var code := Life.refuses(animal(), what, item, game.api.now())
	return [code, what, item] if code != "" else []


# Food and soap: how many there are, or what one costs.
func goods_card(k: String, verb: String) -> void:
	var it: Dictionary = Goods.GOODS[k]
	var n := Farm.have(game.s, k)
	var open_: bool = int(it.level) <= game.current_level()
	var name_: String = Lang.of(it)
	var why := no("bath" if verb == "wash" else verb, k)
	if n and !why.is_empty():
		card("g_" + k, name_, words("Ikke tørst", "Not thirsty") if why[0] == "FULLUP" and Life.Data.MEALS[k].kind == "drink" else enough(why[0]), "%s:%s" % [verb, k], false, "u_check", Color("eee3c8"), why)
	elif n:
		card("g_" + k, name_, "× %d" % n, "%s:%s" % [verb, k])
	elif !n and it.get("feast", "") not in ["", game.s.get("feast", "")]:
		return
	elif it.kind == "bought" and open_:
		card("g_" + k, name_, str(int(it.cost)), "buy:" + k, int(game.s.coins) >= int(it.cost), "u_coin", Color("dff2c4"))
	elif !open_:
		card("g_" + k, name_, words("Nivå %d", "Level %d") % int(it.level), "", false, "u_lock", Color("e6dcc4"))


# Toys and clothes: use what is owned, buy the rest with coins or diamonds.
func shop_card(picture: String, it: Dictionary, own: bool, use: String, buy: String, ready := true, on := false) -> void:
	var name_: String = Lang.of(it)
	if on:
		card(picture, name_, words("Ta av", "Take off"), use, true, "u_check", Color("ffe59a"))
	elif own and ready and use.begins_with("romp:") and animal().life.get("favoriteToy", "") == use.get_slice(":", 1):
		card(picture, name_, words("Favorittleke", "Favorite toy"), use, true, "u_heart", Color("ffe59a"))
	elif own:
		card(picture, name_, words("Bruk", "Use") if ready else enough("TIRED"), use, ready, "", Color("fffaf0"), [] if ready or !use.begins_with("romp:") else no("romp"))
	elif game.current_level() < int(it.level):
		card(picture, name_, words("Nivå %d", "Level %d") % int(it.level), "", false, "u_lock", Color("e6dcc4"))
	elif !sold(it):
		# Somebody else is wearing it, and there are no more until the holiday comes back.
		card(picture, name_, words("I bruk", "In use"), "", false, "", Color("e6dcc4"))
	else:
		var gems := int(it.gems)
		var cost := gems if gems else int(it.price)
		var b := card(picture, name_, str(cost), "shop:%s:%d%s" % [buy, cost, ":gem" if gems else ""], int(game.s.gems if gems else game.s.coins) >= cost, "u_gem" if gems else "u_coin", Color("ead9f7") if gems else Color("dff2c4"))
		if sure == buy:
			Look.dress(b, Look.RED, 16, 4, 4)
		if !gems:
			swap_chip(b, cost, "shop:%s:%d:swap" % [buy, cost], buy + ":swap")


# A small corner button on a card with a price in coins: the same thing for diamonds, asked twice.
func swap_chip(card_: Button, coins: int, what: String, key: String) -> void:
	var gems := Life.in_gems(coins)
	var b := Button.new()
	card_.add_child(b)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_constant_override("icon_max_width", 17)
	b.add_theme_constant_override("h_separation", 2)
	b.icon = Look.icon("u_gem")
	b.text = words("Ja?", "Yes?") if sure == key else str(gems)
	Look.dress(b, Look.RED if sure == key else Color("cfa5ec") if int(game.s.gems) >= gems else Look.STONE, 13, 5, 1)
	b.custom_minimum_size = Vector2(44, 32)
	b.reset_size()
	b.position = Vector2(card_.custom_minimum_size.x - b.size.x - 1, 1)
	b.pressed.connect(func():
		if int(game.s.gems) < gems:
			sure = ""
			game.fx.play("nope")
			game.say(game.problem("PRICE"))
		elif sure != key:
			sure = key
			game.fx.play("pop")
			refresh()
		else:
			begin(what, card_)
	)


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
	if p[0] not in ["shop", "gear"]:
		sure = ""
	# The same card again puts the thing back.
	if !job.is_empty() and job.what == what:
		stop()
		game.fx.play("pop")
		return
	if p[0] == "romp" and gym.busy() and !game.reduced and by_hand:
		# First out of the pool or down from the tree, and then the toy.
		gym.come_home(func(): begin(what, list))
		return
	stop()
	var ask: Array = {"feed": ["feed", 1], "wash": ["bath", 1], "comb": ["comb", 0], "cut": ["clip", 1], "paws": ["nails", 0], "warm": ["warm", 0], "shot": ["vax", 0], "romp": ["romp", 0], "teeth": ["teeth", 0], "ears": ["ears", 0], "exam": ["exam", 0], "worm": ["worm", 0], "nip": ["nip", 0]}.get(p[0], [])
	if !ask.is_empty():
		var why := no(ask[0], p[1] if int(ask[1]) else "")
		if !why.is_empty():
			game.turn_down(pet, why[0], why[1], why[2])
			return
	match p[0]:
		"together":
			game.act("together:%d" % pet)
		"buy":
			if int(game.s.farm.used) >= int(game.s.farm.room):
				game.fx.play("nope")
				game.say(game.problem("STORAGE"))
				return
			game.work_on("grocer:%s:1:%d" % [p[1], int(Goods.GOODS[p[1]].cost)], at)
		"shop":
			var buy := "%s:%s" % [p[1], p[2]]
			if p.size() > 4 and p[4] == "swap":
				sure = ""
				game.work_on("gem:%d:%s:%s" % [Life.in_gems(int(p[3])), buy, p[3]], at)
				return
			if p.size() > 4 and sure != buy:
				sure = buy
				game.fx.play("pop")
				refresh()
				return
			sure = ""
			game.work_on("%s:%s" % [buy, p[3]], at)
		"feed":
			var treat: bool = Goods.GOODS[p[1]].kind == "treat" or Life.Data.MEALS[p[1]].kind == "treat"
			start(what, "treat" if treat else "feed", "g_" + p[1], "feed:%d:%s" % [pet, p[1]], ["bite"] if treat else ["front"])
		"wear":
			if p[2] == "":
				game.fx.play("pop")
				send("wear:%d:%s:%s" % [pet, p[1], p[2]])
			else:
				start(what, "wear", "e_" + p[2], "wear:%d:%s:%s" % [pet, p[1], p[2]], [SLOTS.get(p[1], "neck")])
		"romp":
			start(what, "romp", "y_" + p[1], "romp:%d:%s" % [pet, p[1]], [])
		"cuddle":
			start(what, "cuddle", "", "", ["back", "neck", "ear", "chest"])
		"warm":
			start(what, "warm", "g_blanket", "warm:%d" % pet, ["back"])
		"wash":
			start(what, "bath", "t_soap", "bath:%d:%s" % [pet, p[1]], BODY)
		"comb":
			start(what, "comb", "t_comb", "comb:%d" % pet, BODY)
		"cut":
			sure = ""
			start(what, "clip", "t_scissors", ("gem:%s:" % p[2] if p.size() > 2 else "") + "clip:%d:%s" % [pet, p[1]], BODY)
		"paws":
			start(what, "nails", "t_clipper", "nails:%d" % pet, PAWS)
		"help", "teeth", "ears", "exam", "worm", "nip":
			if p[0] == "help" and int(clinic.hurt().get("who", -1)) != pet:
				return
			clinic.begin(p[0])
		"gear":
			# Asked twice, and the first time it says what the thing does.
			var it: Dictionary = Life.Data.CLINIC.gear[p[1]]
			if sure != "buygear:" + p[1]:
				sure = "buygear:" + p[1]
				game.fx.play("pop")
				game.say(Lang.say(it.line_nb, it.line_en))
				refresh()
				return
			sure = ""
			game.work_on("buygear:%s:%d" % [p[1], int(it.price)], at)
		"stockup":
			game.work_on("buycure:%s:%s:%s" % [p[1], p[2], p[3]], at)
		"shot":
			start(what, "vax", "", "vax:%d" % pet, ["neck"])
	if game.reduced or !by_hand:
		if !job.is_empty():
			finish()


func start(what: String, kind: String, model: String, action: String, spots: Array) -> void:
	hint_at = clock
	job = {
		"what": what, "kind": kind, "act": action, "phase": 0, "auto": false, "spots": spots, "filled": spots.map(func(_x): return 0.0), "wait": 0.0, "used": false,
		"from": float(animal().life.hair) / 100.0, "dirt": game.actor.state.dirt
	}
	stuck = 0.0
	finger = get_viewport().get_mouse_position()
	game.fx.play("pop")
	if kind == "romp":
		toy.mesh = Kit.mesh(model)
		toy.scale = Vector3.ONE * .42
		toy.visible = true
		play.begin(Life.Data.TOYS[what.get_slice(":", 1)].how)
	else:
		take_up(model)
	hint = guide()


func take_up(model: String) -> void:
	tool.visible = model != ""
	if model == "":
		return
	tool.mesh = Kit.mesh(model)
	var snack: bool = model.begins_with("g_") and job.kind == "treat"
	bitten = game.actor.breed.fit[5] * game.actor.scale.x * 1.15 / maxf(.01, tool.get_aabb().get_longest_axis_size())
	tool.scale = Vector3.ONE * (bitten if snack else .42 if model.begins_with("g_") else game.actor.breed.fit[5] * game.actor.scale.x if model.begins_with("e_") else 1.1)
	tool.rotation = Vector3(0, .4, 0)
	tool.global_position = resting()


# Where a thing hangs, ready to be picked up, until the finger takes it.
func resting() -> Vector3:
	return game.actor.spot("back") + game.camera.global_basis.x * .85 + Vector3(0, .15 + .03 * sin(clock * 2.4), .35)


# One short line that says what the finger should do now.
func guide() -> String:
	if job.is_empty():
		return ""
	match job.kind:
		"feed":
			return words("Sett skålen foran snuten", "Put the bowl by the nose")
		"treat":
			return words("Hold godbiten ved munnen", "Hold the treat by the mouth")
		"wear":
			return words("Dra plagget på", "Drag it on")
		"warm":
			return words("Legg teppet over ryggen", "Lay the blanket over the back")
		"cuddle":
			return words("Stryk over pelsen med fingeren", "Stroke the coat with your finger")
		"bath":
			return [words("Gni inn såpen", "Rub the soap in"), words("Skyll av skummet", "Rinse off the foam"), words("Tørk med håndkleet", "Rub dry with the towel")][job.phase]
		"comb":
			return words("Gre med hårene", "Comb along the coat")
		"clip":
			return words("Klipp over hele pelsen", "Trim all over the coat")
		"nails":
			return words("Hold tanga på hver pote", "Hold the clipper on each paw")
		"vax":
			return words("Stryk rolig over nakken først", "First stroke the neck calmly") if job.phase == 0 else words("Hold sprøyten helt i ro", "Hold the syringe quite still")
		"romp":
			return play.guide()
		"vet":
			return clinic.guide() if job.has("steps") else ""
	return ""


func on_panel(at: Vector2) -> bool:
	return [tray, side, tabs, cross, help].any(func(c): return c.visible and c.get_global_rect().has_point(at)) or arrows.any(func(c): return c.visible and c.get_global_rect().has_point(at))


func _input(e: InputEvent) -> void:
	if !visible:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		finger = e.position
		if e.pressed:
			lifted = false
			pressed = !on_panel(e.position)
			press_at = finger
			sliding = false
			if pressed and !job.is_empty() and job.kind == "romp":
				play.grab()
		else:
			lift = {}
			if pressed and job.is_empty() and tab == "play" and !sliding and showing <= 0 and finger.distance_to(press_at) < 26:
				var model: String = gym.hit(finger)
				if model != "":
					game.fx.play("pop")
					gym.visit(model)
			if pressed and !job.is_empty():
				if job.kind == "romp":
					play.let_go()
				elif job.kind in ["feed", "wear", "warm"] and job.wait <= 0 and finger.distance_to(at_ring(0)) < 135:
					job.filled[0] = 1.0
					finish()
			pressed = false
	elif e is InputEventMouseMotion:
		var before := finger
		finger = e.position
		if !lift.is_empty():
			var up: float = lift.from.y - finger.y
			if up > 18 and up > absf(finger.x - lift.from.x) * .7 and !(!job.is_empty() and job.what == lift.what):
				var it := lift
				lift = {}
				lifted = true
				begin(it.what, it.card)
				pressed = !job.is_empty()
				if pressed and job.kind == "romp":
					play.grab()
			return
		if !pressed:
			return
		var way := finger.distance_to(before)
		if job.is_empty():
			if tab == "play" and (!gym.busy() or gym.homeward) and (sliding or !over(press_at) and finger.distance_to(press_at) > 26):
				# A finger on the floor looks around in the room.
				sliding = true
				wander = true
				game.room.look.x = clampf(game.room.look.x - (finger.x - before.x) * .0125, -5.4, 6.2)
			else:
				pet_freely(way)
		elif !job.auto and job.wait <= 0 and rubbing():
			rub(finger, way)


# Stroking the animal is always allowed, and always welcome.
func pet_freely(way: float) -> void:
	if showing > 0 or !over(finger):
		return
	stroke += way
	game.actor.greet = maxf(game.actor.greet, .5)
	if stroke > 420:
		stroke = 0.0
		game.actor.joy = .8
		game.fx.fly("u_heart", 1, finger, finger - Vector2(randf_range(-40, 40), 110))
		game.fx.play("purr" if cat() else "leaf")


func rubbing() -> bool:
	return job.kind in ["bath", "comb", "clip", "cuddle"] or job.kind == "vax" and job.phase == 0 or job.kind == "vet" and clinic.rubs()


func at_ring(i: int) -> Vector2:
	if job.spots[i] == "front":
		return game.camera.unproject_position(game.room.drop_at("front"))
	return spot(job.spots[i])


func world_ring(i: int) -> Vector3:
	return game.room.drop_at("front") if job.spots[i] == "front" else game.actor.spot(job.spots[i])


func over(at: Vector2) -> bool:
	for p in ["back", "chest", "neck", "ear", "hpL", "fpL"]:
		if spot(p).distance_to(at) < 105:
			return true
	return false


func next_ring(at: Vector2, reach: float) -> int:
	var best := -1
	for i in job.filled.size():
		if job.filled[i] < 1 and at_ring(i).distance_to(at) < reach:
			reach = at_ring(i).distance_to(at)
			best = i
	return best


func first_ring() -> int:
	for i in job.filled.size():
		if job.filled[i] < 1:
			return i
	return maxi(0, job.filled.size() - 1)


func share() -> float:
	var sum := 0.0
	for f: float in job.filled:
		sum += f
	return sum / maxi(1, job.filled.size())


func rub(at: Vector2, way: float) -> void:
	var i := next_ring(at, 96)
	if i < 0 or way <= 0:
		return
	var tough: float = clinic.tough() if job.kind == "vet" else TOUGH[["soap", "water", "towel"][job.phase] if job.kind == "bath" else "calm" if job.kind == "vax" else job.kind]
	job.filled[i] = minf(1, job.filled[i] + minf(way, 60) / (430.0 * tough))
	job.used = true
	stuck = 0.0
	if job.filled[i] >= 1:
		game.fx.burst(at_ring(i), Look.GOLD, 7)
		game.fx.play("pop")
	coat(share())
	if job.filled.all(func(f): return f >= 1):
		next()


# The coat, foam and hair follow the hand, and what comes off falls to the floor.
func coat(u: float) -> void:
	var pet_: Node3D = game.actor
	var from := tool.global_position
	match job.kind:
		"bath":
			if job.phase == 0:
				pet_.state.wet = minf(.8, u * 2)
				pet_.state.foam = u * .95
				pet_.state.dirt = float(job.dirt) * (1 - u * .5)
				spray("bubbles", from, Color(.95, .99, 1, .9))
			elif job.phase == 1:
				pet_.state.foam = .95 * (1 - u)
				pet_.state.wet = .8 + u * .2
				pet_.state.dirt = float(job.dirt) * .5 * (1 - u)
				spray("water", from, Color(.62, .87, .97, .85))
			else:
				pet_.state.wet = 1 - u
			pet_.paint()
		"comb":
			pet_.state.dirt = float(job.dirt) * (1 - u * .4)
			spray("tufts", from, Color(pet_.breed.coat))
			pet_.paint()
		"clip":
			pet_.state.hair = float(job.from) * (1 - u)
			spray("tufts", from, Color(pet_.breed.coat))
			pet_.paint()
		"cuddle", "vax":
			pet_.greet = .6
		"vet":
			clinic.show(u, from)
	if clock - float(job.get("rang", -1.0)) > .24:
		job.rang = clock
		game.fx.play(clinic.step()[3] if job.kind == "vet" else {"bath": "brush" if job.phase == 2 else "splash", "clip": "snip", "comb": "brush", "cuddle": "purr" if cat() else "leaf", "vax": "leaf"}.get(job.kind, "leaf"))
		if job.kind == "cuddle":
			game.fx.fly("u_heart", 1, finger, finger - Vector2(randf_range(-50, 50), 110))


func next() -> void:
	if job.kind == "bath" and job.phase < 2:
		job.phase += 1
		job.filled = job.spots.map(func(_x): return 0.0)
		take_up(["t_soap", "t_shower", "t_towel"][job.phase])
		hint = guide()
		game.fx.play("pop")
		if job.phase == 2:
			# A good shake before the towel.
			job.wait = 1.1
			game.actor.pose = "shake"
			spray("water", game.actor.spot("back"), Color(.62, .87, .97, .85))
		return
	if job.kind == "vet" and !clinic.next():
		return
	if job.kind == "vax" and job.phase == 0:
		job.phase = 1
		job.filled = [0.0]
		take_up("t_syringe")
		hint = guide()
		return
	finish()


func finish() -> void:
	if job.is_empty():
		return
	var done := job
	job = {}
	hint = ""
	stuck = 0.0
	help.visible = false
	tool.visible = false
	for k: String in drops:
		drops[k].emitting = false
	var pet_: Node3D = game.actor
	var still: bool = game.reduced or !by_hand
	if done.what == "nip" and int(animal().life.get("keen", 1)) == 0:
		# Not this one. Nothing is used up.
		pass
	elif done.act != "":
		send(done.act)
	else:
		var c := animal()
		if c.has("wish") and c.wish.k == "cuddle" and int(c.wish.at) <= game.api.now():
			send("care:%d" % pet)
	pet_.joy = 1.6
	pet_.greet = 1.6
	match done.kind:
		"feed", "treat":
			var it: Dictionary = Life.Data.MEALS[String(done.what).get_slice(":", 1)]
			if done.kind == "feed" and !still:
				toy.mesh = Kit.mesh("g_" + String(done.what).get_slice(":", 1))
				toy.scale = Vector3.ONE * .42
				toy.rotation = Vector3(0, .4, 0)
				toy.global_position = game.room.drop_at("front") + Vector3(0, .02, 0)
				toy.visible = true
				pet_.joy = 0.0
				pet_.greet = 0.0
				pet_.pose = "drink" if it.kind == "drink" else "eat"
				showing = 3.0
				eating = "lap" if it.kind == "drink" else "crunch"
				return
			toy.visible = false
		"clip":
			pet_.state.style = String(done.what).get_slice(":", 1)
			pet_.state.hair = 0.0
			pet_.paint()
		"bath":
			pet_.state.wet = 0.0
			pet_.state.foam = 0.0
			pet_.state.dirt = 0.0
			pet_.paint()
		"warm":
			game.fx.burst(spot("back"), Color("ffb35c"), 14)
		"cuddle":
			game.fx.play("purr" if cat() else game.voice(pet))
		"vax":
			game.fx.say(words("Så modig!", "So brave!"))
		"vet":
			pet_.pose = "stand"
			game.fx.say(clinic.said(done))
			if done.what == "nip" and !still:
				clinic.sniffed(int(animal().life.get("keen", 1)) == 1)
				return
	game.fx.play("done")
	game.fx.burst(spot("back"), Look.GOLD, 18)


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
		p.amount = {"water": 70, "splash": 60, "bubbles": 34, "tufts": 44}[kind]
		p.lifetime = {"water": .7, "splash": .75, "bubbles": 1.7, "tufts": 1.5}[kind]
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = {"water": .10, "splash": .14, "bubbles": .16, "tufts": .09}[kind]
		p.direction = {"water": Vector3(0, -1, -.4), "splash": Vector3(0, 1, .25), "bubbles": Vector3(0, 1, .3), "tufts": Vector3(0, .5, 1)}[kind]
		p.spread = {"water": 24.0, "splash": 38.0, "bubbles": 60.0, "tufts": 70.0}[kind]
		p.initial_velocity_min = {"water": 1.6, "splash": 1.3, "bubbles": .15, "tufts": .3}[kind]
		p.initial_velocity_max = {"water": 2.6, "splash": 2.9, "bubbles": .5, "tufts": .9}[kind]
		p.gravity = {"water": Vector3(0, -6, 0), "splash": Vector3(0, -7, 0), "bubbles": Vector3(0, .25, 0), "tufts": Vector3(0, -1.5, 0)}[kind]
		p.scale_amount_min = {"water": .010, "splash": .012, "bubbles": .018, "tufts": .012}[kind]
		p.scale_amount_max = {"water": .024, "splash": .036, "bubbles": .062, "tufts": .034}[kind]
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
	var playing: bool = job.get("kind", "") == "romp" or gym.busy() and !gym.homeward
	side.visible = !playing
	for arrow in arrows:
		arrow.visible = !playing
	for k: String in drops:
		if clock > float(drops[k].get_meta("until", 0)):
			drops[k].emitting = false
	if showing > 0:
		showing -= dt
		if clinic.high > 0:
			clinic.purring(dt)
		if eating != "" and int(showing * 2.2) != int((showing + dt) * 2.2):
			game.fx.play(eating)
			if eating == "crunch":
				spray("tufts", game.room.drop_at("front") + Vector3(0, .12, 0), Color("b9793d"))
		if showing <= 0:
			eating = ""
			toy.visible = false
			game.actor.joy = 1.2
			game.actor.pose = "sit" if tab == "play" or tab == "food" else "stand"
	elif !job.is_empty():
		work(dt)
	if tab == "play" and game.room.stage == "play":
		roam(dt)
	elif tab == "health":
		lean(dt)
	queue_redraw()


# At the vet: while something is being done the tray goes down and the camera comes close to the paw, the ear or the mouth.
func lean(dt: float) -> void:
	var room: Node3D = game.room
	var on: bool = job.get("kind", "") == "vet"
	if on:
		var at: Vector3 = game.actor.spot(job.spots[first_ring()]).lerp(game.actor.spot("neck"), .40)
		room.sore_spot = at if room.hug < .02 or game.reduced else room.sore_spot.lerp(at, 1 - exp(-dt * 4.0))
	room.hug = float(on) if game.reduced else lerpf(room.hug, float(on), 1 - exp(-dt * 3.6))
	tray.position.y = stands[0] + 280 * room.hug
	tabs.position.y = stands[1] + 280 * room.hug


# The playroom: whoever is running about is followed by the camera.
func roam(dt: float) -> void:
	var room: Node3D = game.room
	var toying: bool = job.get("kind", "") == "romp"
	if !toying or play.how != "splash":
		gym.move(dt)
	# What is held by the mouth or the paws is seen up close; what is thrown needs the whole floor.
	room.toying = toying and play.how in ["chase", "roll", "hunt"]
	var home: float = room.PLACES.play[0].x
	var goal := Vector3.ZERO
	if gym.busy() and !gym.homeward or toying:
		wander = false
	if toying and play.how == "splash" or gym.busy() and !wander:
		goal.x = clampf(game.actor.position.x - home, -6.0, 6.4)
		goal.y = clampf(game.actor.position.y * .55, 0, .9)
		# Back a little for whoever is at the front of the floor.
		goal.z = clampf(game.actor.position.z - .3, 0, 1.6) * .9
	elif toying:
		goal.x = (game.actor.position.x - home) * .35
	else:
		goal.x = room.look.x
	# While somebody is at it the tray goes down and the camera comes close.
	var near: float = 1.0 if toying or gym.busy() and !gym.homeward or clinic.high > 0 or job.get("kind", "") == "vet" else 0.0
	room.hug = near if game.reduced else lerpf(room.hug, near, 1 - exp(-dt * 3.0))
	tray.position.y = stands[0] + 280 * room.hug
	tabs.position.y = stands[1] + 280 * room.hug
	# The facts about the animal slide away while the finger looks at the far left of the room, where they would cover things.
	apart = lerpf(apart, 1.0 if room.look.x < -3.4 and wander else 0.0, 1 - exp(-dt * 7.0))
	side.position.x = 16 + game.edge.position.x - apart * 310
	arrows[0].position.x = side.position.x + side.size.x + 12
	room.look = goal if game.reduced else room.look.lerp(goal, 1 - exp(-dt * 2.6))


# Three different things in one go counts as playing together. Too tired animals do it just for fun.
func had_fun() -> void:
	if Life.refuses(animal(), "romp", "", game.api.now()) == "":
		send("frolic:%d" % pet)


func work(dt: float) -> void:
	stuck += dt
	help.visible = stuck > 14 and !job.auto and job.kind != "romp"
	if help.visible:
		help.text = words("La Daria gjøre det", "Let Daria do it")
		help.reset_size()
		help.position = Vector2((size.x - help.size.x) / 2, 84 + game.edge.position.y)
	if job.wait > 0:
		job.wait -= dt
		if job.wait <= 0:
			game.actor.pose = "paw" if job.kind == "vet" and "fpR" in job.spots and job.get("hurt", "") != "" else "stand"
		return
	if job.kind == "romp":
		play.move(dt)
		help.visible = !job.is_empty() and play.mode not in ["win", "home", "leave"]
		if help.visible:
			help.text = words("Legg bort leken", "Put the toy away")
			help.reset_size()
			help.position = Vector2((size.x - help.size.x) / 2, size.y - help.size.y - 18 - game.edge.size.y)
		return
	var cam: Camera3D = game.camera
	var i := first_ring()
	if rubbing() and pressed and !job.auto:
		var mine := next_ring(finger, 96)
		i = mine if mine >= 0 else i
	elif job.kind == "nails" and !job.auto:
		var mine := next_ring(finger, 90)
		i = mine if mine >= 0 else i
	var goal := world_ring(i)
	var toward: Vector3 = (cam.global_position - goal).normalized()
	var at := under(finger) if pressed else resting()
	var near: bool = job.auto or pressed and finger.distance_to(at_ring(i)) < 90
	if job.kind == "vet" and pressed and !job.auto:
		# Small places near the camera: the tool stays on the skin under the finger.
		at = cam.project_position(finger, maxf(.5, (goal - cam.global_position).dot(-cam.global_basis.z) - .06)) + clinic.slant(cam) * clinic.gap()
	if rubbing():
		if job.auto:
			at = goal + toward * .24 + cam.global_basis.x * sin(clock * 9) * .13 + Vector3(0, .05 * sin(clock * 5), 0)
			if job.kind == "vet":
				at = goal + clinic.slant(cam) * clinic.gap() + cam.global_basis.x * sin(clock * 9) * .05 + Vector3(0, .02 * sin(clock * 5), 0)
			rub(at_ring(i), 900 * dt)
			if job.is_empty():
				return
	elif job.kind in ["nails", "vax", "treat", "vet"]:
		if near:
			at = goal - tool.global_basis * tool.get_aabb().get_center() if job.kind == "treat" else goal + (clinic.slant(cam) * clinic.gap() if job.kind == "vet" else toward * .13)
			bite_or_clip(i, dt)
			if job.is_empty():
				return
		else:
			job.filled[i] = maxf(0, job.filled[i] - dt * .5) if job.kind not in ["treat", "vet"] else job.filled[i]
	else:
		if job.auto:
			at = goal + Vector3(0, .1, 0)
			if tool.global_position.distance_to(at) < .1:
				finish()
				return
		elif near:
			at = at.lerp(goal + Vector3(0, .06, 0), .6)
	if job.kind == "bath" and job.phase == 1 and (pressed or job.auto):
		at += Vector3(0, .30, 0)
	tool.global_position = tool.global_position.lerp(at, 1 - exp(-dt * 16))
	if tool.visible and job.kind in ["bath", "comb", "clip", "nails", "vax", "vet"] and (job.kind == "vet" or tool.global_position.distance_to(goal) > .06):
		var way := Basis.looking_at(-clinic.slant(cam), Vector3.UP, true) if job.kind == "vet" else tool.global_transform.looking_at(goal, Vector3.UP, true).basis.orthonormalized()
		var big := tool.scale
		tool.global_basis = tool.global_basis.orthonormalized().slerp(way, 1 - exp(-dt * 12)).scaled(big)
	if job.kind == "clip" and pressed:
		tool.rotate_object_local(Vector3.BACK, sin(clock * 22) * .05)
	var look := tool.global_position if tool.visible else under(finger)
	game.actor.gaze = game.actor.gaze.lerp(Vector2(clampf((look.x - game.actor.global_position.x) * .3, -.4, .4), 0), 1 - exp(-dt * 6))


# Held in place: each paw is clipped, the vaccine is given, and a treat goes down in three bites.
func bite_or_clip(i: int, dt: float) -> void:
	job.used = true
	stuck = 0.0
	var before: float = job.filled[i]
	job.filled[i] = minf(1, before + dt / (clinic.tough() if job.kind == "vet" else {"nails": .6, "vax": 1.2, "treat": 1.9}[job.kind]))
	if job.kind == "vet":
		clinic.held(before, job.filled[i], dt)
	if job.kind == "nails":
		game.actor.nail_length(PAWS[i], game.actor.state.nails * (1.0 - job.filled[i]))
	if job.kind == "treat":
		game.actor.pose = "sit"
		if int(before * 3) != int(job.filled[i] * 3) or before == 0:
			game.actor.bite = .5
			game.fx.play("crunch")
			spray("tufts", game.actor.spot("bite"), Color("c98b4c"))
			tool.scale = Vector3.ONE * bitten * (1 - .27 * float(int(job.filled[i] * 3)))
	if job.filled[i] < 1:
		return
	game.fx.play("snip" if job.kind == "nails" else "pop")
	game.fx.burst(at_ring(i), Color("fff6e2"), 7)
	if job.filled.all(func(f): return f >= 1):
		next()


func _draw() -> void:
	var free: bool = job.is_empty() and tab == "play" and game.room.stage == "play" and showing <= 0
	if job.is_empty() and !free:
		return
	var text := guide()
	if free:
		text = gym.name_of(gym.where) if gym.busy() and !gym.homeward and gym.where != "" else words("Trykk på noe i lekerommet", "Tap something in the playroom")
	var wide := maxf(230, Look.TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 60)
	var r := Rect2((size.x - wide) / 2, 12 + game.edge.position.y, wide, 66)
	draw_style_box(Look.plate(Color("fff8e4"), 18), r)
	draw_string(Look.TITLE, r.position + Vector2(0, 30), text, HORIZONTAL_ALIGNMENT_CENTER, wide, 23, Look.INK)
	var bar := Rect2(r.position + Vector2(30, 40), Vector2(wide - 60, 14))
	draw_style_box(Look.Sheet.new().add(Look.RIM, 7).add(Color("d9c08c"), 6, Vector4(2, 2, 2, 2)), bar)
	var done: float = gym.share() if free else play.fun if job.kind == "romp" else (float(job.phase) + share()) / {"bath": 3.0, "vax": 2.0, "vet": float(job.get("steps", [0]).size())}.get(job.kind, 1.0)
	if done > .03:
		draw_style_box(Look.Sheet.new().add(Look.GREEN, 5), Rect2(bar.position + Vector2(2, 2), Vector2((bar.size.x - 4) * minf(1, done), 10)))
	if free:
		if !gym.busy() or gym.homeward:
			gym.paint(self)
		return
	if job.kind == "romp":
		play.paint(self)
		return
	if job.kind == "vet" and clinic.degrees > 0 and clinic.name_of_step() == "thermo":
		# The display of the thermometer, large enough to read.
		var box := Rect2(game.camera.unproject_position(tool.global_position) + Vector2(44, -92), Vector2(124, 46))
		box.position = box.position.clamp(Vector2(12, 90), size - box.size - Vector2(12, 12))
		draw_style_box(Look.plate(Color("ffd9cf") if clinic.degrees >= 39.6 else Color("dff5e4"), 14), box)
		draw_string(Look.TITLE, box.position + Vector2(0, 32), clinic.heat(clinic.degrees), HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 24, Look.INK)
	if job.wait > 0:
		return
	var mine := first_ring()
	# On a small animal the rings are smaller too, so each one can be seen.
	var r_ := 38.0
	for i in job.filled.size():
		for j in i:
			r_ = minf(r_, at_ring(i).distance_to(at_ring(j)) * .52)
	r_ = maxf(r_, 19)
	for i in job.filled.size():
		var at := at_ring(i)
		if job.filled[i] >= 1:
			draw_texture_rect(Look.icon("u_check"), Rect2(at - Vector2(16, 16), Vector2(32, 32)), false)
			continue
		var u := r_ + (3 * sin(clock * 5) if i == mine else 0.0)
		draw_arc(at, u, 0, TAU, 40, Color(Look.RIM, .5), 8, true)
		draw_arc(at, u, 0, TAU, 40, Color(1, 1, 1, .95 if i == mine else .6), 4, true)
		if job.filled[i] > 0:
			draw_arc(at, u, -PI / 2, -PI / 2 + TAU * float(job.filled[i]), 40, Look.GOLD, 7, true)
	if pressed and !tool.visible:
		draw_texture_rect(Look.icon("u_hand"), Rect2(finger - Vector2(30, 24), Vector2(64, 64)), false)
	elif !pressed and !job.auto and game.drag_hints and clock - hint_at < 5.0:
		# The hand shows the movement until the player takes over.
		var from: Vector2 = game.camera.unproject_position(tool.global_position) if tool.visible else at_ring(mine) + Vector2(90, 60)
		var u := fposmod(clock * .55, 1.0)
		var at := from.lerp(at_ring(mine), smoothstep(.1, .5, u))
		if u > .5 and rubbing():
			at += Vector2(sin((u - .5) * 26) * 30, 0)
		draw_texture_rect(Look.icon("u_hand"), Rect2(at - Vector2(8, 4), Vector2(62, 62)), false, Color(1, 1, 1, smoothstep(0, .1, u) * (1 - smoothstep(.9, 1, u))))
