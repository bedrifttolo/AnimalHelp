extends Control
# The tray that opens beside whatever was tapped: seeds and basket for the beds, goods and queue for a
# workshop, care tools for an animal, and the wish of a visitor. Everything can be dragged or just tapped.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Farm = preload("res://domain/farm.gd")
const Goods = preload("res://domain/goods.gd")
const Ground = preload("res://domain/ground.gd")
const Life = preload("res://domain/life.gd")
# Care tools in the order they are shown. The needed ones glow and come first.
const TOOLS = {
	"food": "u_hungry", "drink": "u_thirst", "bath": "u_soap", "comb": "u_comb", "clip": "u_hair", "nails": "u_nails", "play": "u_zoom",
	"clothes": "u_hanger", "cuddle": "u_hand"
}
const NAMES = {
	"food": ["Mat", "Food"], "drink": ["Vann", "Water"], "bath": ["Bad", "Bath"], "comb": ["Gre", "Comb"], "clip": ["Klipp", "Trim"],
	"nails": ["Klør", "Nails"], "play": ["Lek", "Play"], "clothes": ["Klær", "Clothes"], "cuddle": ["Kos", "Cuddle"], "vax": ["Vaksine", "Vaccine"],
	"warm": ["Varm", "Warm up"], "cool": ["Kjøl", "Cool off"]
}
const R = 34.0
const ROW = 5
var game: Node
var kind := ""
var key := ""
var page := 0
var chips: Array = []
var buttons: Array = []
var held := -1
var shown := -1
var finger := Vector2.ZERO
var start := Vector2.ZERO
var swept: Array = []
var age := 0.0
var rub := 0.0
var sure := false
var away := false
var plate := Rect2()
var paper := Look.Sheet.new().add(Color(.08, .05, .02, .3), 26, Vector4(0, 5, 0, 0)).add(Look.RIM, 26).add(Color("b97b3e"), 24, Vector4(3, 3, 3, 3)).add(Color("fbeec9"), 19, Vector4(8, 8, 8, 9))
var card := Look.plate(Color("fffaf0"), 16, 12, 8)
var disc := Look.Sheet.new().add(Look.RIM, 40).add(Color("e8cf99"), 38, Vector4(2, 2, 2, 2)).add(Color("fffaf0"), 38, Vector4(2, 5, 2, 2))
var glow := Look.Sheet.new().add(Look.RIM, 40).add(Look.GOLD, 38, Vector4(2, 2, 2, 2)).add(Color("fff3b8"), 36, Vector4(6, 6, 6, 6))
var hole := Look.Sheet.new().add(Color("a87a45"), 16).add(Color("dcbd83"), 15, Vector4(2, 4, 2, 2))
var green := Look.face(Look.GREEN, 15, 8, 2)
var gold := Look.face(Look.GOLD, 15, 8, 2)
var red := Look.face(Look.RED, 15, 8, 2)
var cream := Look.face(Look.CREAM, 15, 8, 2)
var well := Look.Sheet.new().add(Look.RIM, 9).add(Color("d9c08c"), 7, Vector4(2, 2, 2, 2))
var fill := Look.Sheet.new().add(Look.BLUE.darkened(.2), 7).add(Look.BLUE, 6, Vector4(0, 0, 0, 3))


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	visible = false


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func now() -> int:
	return game.api.now()


func open(of: String) -> void:
	key = of
	page = 0
	held = -1
	shown = -1
	swept = []
	age = 1.0 if game.reduced else 0.0
	rub = 0.0
	sure = false
	refresh()
	arrange()
	visible = kind != ""
	mouse_filter = MOUSE_FILTER_STOP if visible else MOUSE_FILTER_IGNORE
	game.fx.play("pop")


func close() -> void:
	visible = false
	kind = ""
	key = ""
	mouse_filter = MOUSE_FILTER_IGNORE


func bed() -> int:
	return int(key.substr(1))


func post() -> Dictionary:
	return game.s.farm.posts.get(key.substr(2), {})


func anchor() -> Vector2:
	var at := Vector3.ZERO
	if key.begins_with("pet:"):
		at = game.residents.find(int(key.get_slice(":", 1))) + Vector3(0, .5, 0)
	elif key.begins_with("guest:"):
		at = game.work.guest_head(int(key.get_slice(":", 1))) - Vector3(0, .8, 0)
	else:
		if key.begins_with("wild:"):
			var w: Array = Ground.Data.WILD[int(key.substr(5))]
			return game.camera.unproject_position(Vector3(int(w[1]) + .5, .4, int(w[2]) + .5))
		at = Ground.middle(Ground.info(game.ground_of(game.s), key)) + Vector3(0, .1 if key.begins_with("f") else .9, 0)
	return game.camera.unproject_position(at)


# What to show follows from the state, so the tray is right again after every answer from the server.
func refresh() -> void:
	chips.clear()
	var s: Dictionary = game.s
	var level: int = game.current_level()
	kind = ""
	if s.is_empty() or !s.has("farm"):
		return
	if key.begins_with("f") and key.substr(1).is_valid_int():
		if bed() >= s.farm.beds.size():
			return
		var b: Variant = s.farm.beds[bed()]
		if b is Dictionary:
			if int(b.end) > now():
				kind = "info"
			else:
				kind = "reap"
				chips.append({"id": "basket", "picture": "u_basket", "n": 0, "locked": 0, "ok": true})
		else:
			kind = "sow"
			var all := Farm.crops(level)
			for k: String in all.slice(maxi(0, all.size() - ROW * 2) if page < 0 else page * ROW * 2):
				var g: Dictionary = Goods.GOODS[k]
				chips.append({
					"id": k, "picture": "g_" + k, "n": Farm.have(s, k), "locked": int(g.level) if int(g.level) > level else 0,
					"ok": int(s.coins) >= int(g.cost)
				})
	elif s.get("bowls", {}).has(key):
		var b: Dictionary = s.bowls[key]
		kind = "bowl"
		if b.k == "food":
			var foods: Array = Life.Data.MEALS.keys().filter(func(k): return Life.Data.MEALS[k].kind == "food" and (Farm.have(s, k) > 0 or int(Goods.GOODS[k].level) <= level))
			foods.sort_custom(func(x, y): return Life.rank(s, x) < Life.rank(s, y))
			for k: String in foods.slice(0, 10):
				chips.append({"id": k, "picture": "g_" + k, "n": Farm.have(s, k), "locked": 0, "ok": Farm.have(s, k) > 0, "want": k == b.g})
		else:
			chips.append({"id": "water", "picture": "u_thirst", "n": 0, "locked": 0, "ok": int(b.n) < int(Life.Data.BOWLS.water.cap), "tool": "water", "want": true})
	elif key.begins_with("wild:"):
		kind = "wild"
	elif key.begins_with("w_"):
		var p := post()
		if p.is_empty():
			return
		if p.has("next") or int(p.get("open", 0)) > now():
			kind = "info"
		else:
			kind = "post"
			for k: String in Farm.made_in(key.substr(2)):
				var g: Dictionary = Goods.GOODS[k]
				chips.append({
					"id": k, "picture": "g_" + k, "n": Farm.have(s, k), "locked": int(g.level) if int(g.level) > level else 0,
					"ok": Farm.can_make(s, k)
				})
	elif key.begins_with("pet:"):
		var c: Dictionary = game.resident(int(key.get_slice(":", 1)))
		if c.is_empty():
			return
		kind = "pet"
		var wish: Dictionary = c.get("wish", {})
		var open_: bool = !wish.is_empty() and int(wish.at) <= now()
		if open_ and wish.g != "":
			chips.append({"id": "wish", "picture": "g_" + wish.g, "n": Farm.have(s, wish.g), "locked": 0, "ok": Farm.have(s, wish.g) > 0, "want": true})
		var urgent: Array = c.get("asks", []).map(func(a): return Life.ASKS[a][1])
		for t: String in ["vax", "warm", "cool"]:
			if t in urgent:
				chips.append({"id": t, "tool": t, "picture": {"vax": "u_vaccine", "warm": "u_cold", "cool": "u_hot"}[t], "n": 0, "locked": 0, "ok": true, "want": true})
		var order: Array = TOOLS.keys()
		var rank := func(t: String) -> int: return TOOLS.keys().find(t) - (100 if t in urgent else 0)
		order.sort_custom(func(x, y): return rank.call(x) < rank.call(y))
		for t: String in order:
			var wanted: bool = open_ and wish.k == t
			chips.append({"id": "wish" if wanted else t, "tool": t, "picture": TOOLS[t], "n": 0, "locked": 0, "ok": true, "want": wanted or t in urgent})
		chips = chips.slice(0, 10)
	elif key.begins_with("guest:"):
		if !guest().is_empty():
			kind = "guest"


func guest() -> Dictionary:
	for g: Dictionary in game.s.farm.guests:
		if int(g.no) == int(key.get_slice(":", 1)):
			return g
	return {}


# Beside the object, on the side with most room, and clear of the edges.
func arrange() -> void:
	var at := anchor()
	var columns := mini(ROW, maxi(1, chips.size()))
	var lines := ceili(chips.size() / float(ROW))
	var wide := maxf(columns * (R * 2 + 8) + 30, {"post": 330.0, "info": 300.0, "pet": 420.0, "guest": 390.0, "bowl": 330.0, "wild": 260.0, "sow": 200.0, "reap": 110.0}.get(kind, 200.0))
	var high: float = {"post": 86.0 + 74.0, "info": 104.0, "pet": 150.0, "guest": 190.0, "bowl": 126.0, "wild": 128.0, "sow": 58.0, "reap": 40.0}.get(kind, 40.0) + (lines * (R * 2 + 14) if kind not in ["info", "guest", "wild"] else 0.0)
	var gap := 78.0 if kind != "post" else 110.0
	var left := at.x > size.x * .5
	var x := at.x - gap - wide if left else at.x + gap
	var area := Rect2(16 + game.edge.position.x, 96, size.x - 32 - game.edge.position.x - game.edge.size.x, size.y - 116)
	var y := at.y - high * .55
	if kind in ["sow", "reap"]:
		# Above the beds, so none of them is covered.
		x = at.x - wide * .5
		y = at.y - high - 96
	plate = Rect2(clampf(x, area.position.x, area.end.x - wide), clampf(y, area.position.y, area.end.y - high), wide, high)
	var top: float = plate.position.y + {"post": 44.0, "pet": 92.0, "bowl": 76.0, "sow": 44.0, "reap": 14.0}.get(kind, 14.0)
	for i in chips.size():
		var in_row := mini(ROW, chips.size() - int(i / float(ROW)) * ROW)
		var from := plate.get_center().x - (in_row * (R * 2 + 8) - 8) / 2.0 + R
		chips[i].at = Vector2(from + (i % ROW) * (R * 2 + 8), top + R + int(i / float(ROW)) * (R * 2 + 14))


func button(rect: Rect2, id: String) -> bool:
	buttons.append([rect, id])
	return true


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			press(e.position)
		else:
			drop(e.position)
		accept_event()
	elif e is InputEventMouseMotion and held >= 0:
		drag(e.position)
		accept_event()


func press(at: Vector2) -> void:
	start = at
	finger = at
	for b: Array in buttons:
		if b[0].grow(5).has_point(at):
			tapped(b[1])
			return
	for i in chips.size():
		if chips[i].at.distance_to(at) < R + 4:
			shown = i
			held = i if chips[i].locked == 0 else -1
			swept = []
			away = false
			game.fx.play("pop")
			return
	if !plate.grow(8).has_point(at):
		close()
		game.touch_world(at)


func tapped(id: String) -> void:
	var p := id.split("|")
	match p[0]:
		"rush":
			if !sure:
				sure = true
				game.fx.play("pop")
			else:
				sure = false
				game.work_on("rush:%s:%s" % [p[1], p[2]], anchor())
		"pay":
			if !sure:
				sure = true
				game.fx.play("pop")
			else:
				var at := anchor()
				var what := id.substr(4)
				close()
				game.work_on(what, at)
		"slot":
			if !sure:
				sure = true
			else:
				sure = false
				game.work_on("slot:%s:%s" % [key.substr(2), p[1]], anchor())
		"act":
			var what := p[1]
			close()
			game.act(what)
		"do":
			var at := anchor()
			var what := p[1]
			close()
			game.work_on(what, at)
		"close":
			close()


func over_target(at: Vector2) -> bool:
	return anchor().distance_to(at) < (92.0 if kind == "post" else 78.0) * clampf(14.0 / game.zoom, .7, 1.5)


func drag(at: Vector2) -> void:
	var step := at - finger
	finger = at
	if start.distance_to(at) > 16:
		away = true
	if held < 0 or !away:
		return
	var id: String = chips[held].id
	if kind in ["sow", "reap"]:
		var under: String = game.village.grab(game.camera, at)
		if !under.begins_with("f") or !under.substr(1).is_valid_int():
			return
		var i := int(under.substr(1))
		var b: Variant = game.s.farm.beds[i]
		if i in swept:
			return
		if kind == "sow" and !(b is Dictionary) and int(game.s.coins) >= (swept.size() + 1) * int(Goods.GOODS[id].cost):
			swept.append(i)
			game.work.preview(i, "c_%s_1" % id)
			game.fx.rise("-%d" % int(Goods.GOODS[id].cost), at - Vector2(0, 20), Look.GOLD)
			game.fx.play("leaf")
		elif kind == "reap" and b is Dictionary and int(b.end) <= now():
			if Farm.room_left(game.s) < (swept.size() + 1) * 2:
				game.say(game.problem("STORAGE"))
				return
			swept.append(i)
			game.work.preview(i, "")
			game.fx.burst(at, Color("9bd15a"), 7)
			game.fx.play("leaf")
	elif kind == "pet" and over_target(at):
		rub += step.length()
		if int(rub) % 60 < step.length():
			game.fx.burst(at, Color("ff8fa0") if chips[held].get("tool", "") in ["cuddle", "brush"] else Color("8fd8ee"), 3)
		if rub > 260:
			finish_care()


func finish_care() -> void:
	var id: String = chips[held].id
	var pet := int(key.get_slice(":", 1))
	held = -1
	rub = 0
	quick(id, pet)


# The short way: done right there on the map. Tapping a tool opens the care room instead.
func quick(id: String, pet: int) -> void:
	var c: Dictionary = game.resident(pet)
	var cat: bool = game.feline(pet)
	var asks: Array = c.get("asks", [])
	var what := ""
	match id:
		"wish":
			what = "care:%d" % pet
		"food":
			var k := Life.at_hand(game.s, ["food"], cat)
			if k == "":
				game.salon(pet, "food")
				return
			what = "feed:%d:%s" % [pet, k]
		"drink":
			var k := Life.at_hand(game.s, ["drink"], cat)
			what = "feed:%d:%s" % [pet, k] if k != "" and "thirsty" in asks else "waterall"
		"bath", "cool":
			what = "bath:%d:" % pet
			game.fx.burst(anchor(), Color("9fe0f6"), 16)
		"comb", "nails", "warm", "vax":
			what = "%s:%d" % [id, pet]
		"clip":
			what = "clip:%d:%s" % [pet, c.get("life", {}).get("style", "natural")]
		"play", "clothes":
			game.salon(pet, id)
			return
		_:
			game.fx.fly("u_heart", 3, anchor(), anchor() - Vector2(0, 90))
			game.residents.greet(pet)
			game.fx.play("pop")
			return
	game.residents.greet(pet)
	game.fx.burst(anchor(), Color("ff7d92"), 12)
	game.work_on(what, anchor())


func drop(at: Vector2) -> void:
	if held < 0:
		return
	var chip: Dictionary = chips[held]
	var tap := !away
	held = -1
	var from := anchor()
	match kind:
		"sow":
			if tap and chip.ok:
				swept = [bed()]
				game.work.preview(bed(), "c_%s_1" % chip.id)
				game.fx.play("leaf")
			if !swept.is_empty():
				var beds := ",".join(swept.map(func(n): return str(n)))
				var next := -1
				if tap:
					for i in game.s.farm.beds.size():
						if !(game.s.farm.beds[i] is Dictionary) and i != bed() and next < 0:
							next = i
				game.work_on("sow:%s:%s" % [chip.id, beds], from)
				if next >= 0:
					key = "f%d" % next
				else:
					close()
			elif tap:
				game.say(game.problem("FUNDS"))
		"reap":
			if tap:
				for i in game.s.farm.beds.size():
					var b: Variant = game.s.farm.beds[i]
					if b is Dictionary and int(b.end) <= now() and Farm.room_left(game.s) >= (swept.size() + 1) * 2:
						swept.append(i)
						game.work.preview(i, "")
				game.fx.play("leaf")
			if !swept.is_empty():
				game.work_on("reap:x:" + ",".join(swept.map(func(n): return str(n))), from)
				close()
			elif tap:
				game.say(game.problem("STORAGE"))
		"post":
			if tap or over_target(at):
				if !chip.ok:
					game.say(game.problem("GOODS"))
				elif Farm.waiting(post(), now()).size() >= Farm.slots(post()):
					game.say(game.problem("QUEUE"))
				else:
					game.work_on("make:%s:%s" % [chip.id, key.substr(2)], from)
					game.fx.burst(from, Look.GOLD, 6)
		"bowl":
			if chip.id == "water":
				game.work_on("fill:" + key, from)
				close()
			elif !chip.ok:
				game.say(words("Kjøp litt i butikken først.", "Buy some in the shop first."))
				game.windows.tab = "food"
				close()
				game.act("shop")
			else:
				game.work_on("fill:%s:%s" % [key, chip.id], from)
				game.fx.burst(from, Color("c98b4c"), 9)
				close()
		"pet":
			if tap and chip.get("tool", "") in ["bath", "comb", "clip", "nails", "food", "play", "clothes", "vax"] and chip.id != "wish":
				var pet := int(key.get_slice(":", 1))
				close()
				game.salon(pet, chip.tool)
			elif tap or over_target(at):
				if !chip.ok:
					game.say(game.problem("GOODS"))
				else:
					held = chips.find(chip)
					finish_care()


func _process(dt: float) -> void:
	if !visible:
		return
	if !game.village.visible or game.menu != "":
		close()
		return
	age = minf(1, age + dt * 6)
	var before := kind
	if held < 0:
		refresh()
	if kind == "" or before != kind and held >= 0:
		close()
		return
	arrange()
	queue_redraw()


func text(t: String, at: Vector2, size_ := 18, color := Look.INK, wide := -1.0, middle := false) -> void:
	var font := get_theme_default_font()
	draw_string(font, at, t, HORIZONTAL_ALIGNMENT_CENTER if middle else HORIZONTAL_ALIGNMENT_LEFT, wide, Look.px(size_), color)


func title(t: String, at: Vector2, size_ := 22, wide := -1.0) -> void:
	draw_string_outline(Look.TITLE, at, t, HORIZONTAL_ALIGNMENT_CENTER if wide > 0 else HORIZONTAL_ALIGNMENT_LEFT, wide, size_, 7, Look.RIM)
	draw_string(Look.TITLE, at, t, HORIZONTAL_ALIGNMENT_CENTER if wide > 0 else HORIZONTAL_ALIGNMENT_LEFT, wide, size_, Color.WHITE)


func image(name: String, at: Vector2, r: float, tint := Color.WHITE) -> void:
	draw_texture_rect(Look.icon(name), Rect2(at - Vector2(r, r), Vector2(r, r) * 2), false, tint)


func bar(rect: Rect2, share: float) -> void:
	draw_style_box(well, rect)
	if share > .02:
		draw_style_box(fill, Rect2(rect.position + Vector2(3, 3), Vector2((rect.size.x - 6) * clampf(share, .04, 1), rect.size.y - 6)))


# Lightning with a price in diamonds. The first tap asks, the second one pays.
func rush_button(at: Vector2, left: int, what: String) -> void:
	var price := Look.rush(left)
	var r := Rect2(at, Vector2(104, 42))
	draw_style_box(red if sure else green, r)
	if sure:
		text(words("Bruke", "Spend"), r.position + Vector2(10, 26), 16, Color.WHITE)
		image("u_gem", r.position + Vector2(68, 19), 11)
		title(str(price), r.position + Vector2(80, 27), 18)
	else:
		image("u_bolt", r.position + Vector2(24, 19), 15)
		title(str(price), r.position + Vector2(42, 27), 20)
		image("u_gem", r.position + Vector2(80, 19), 13)
	button(r, "rush|%s|%d" % [what, price])


func _draw() -> void:
	buttons.clear()
	if kind == "" or chips.any(func(c): return !c.has("at")):
		return
	var pop := 1 + sin(age * PI) * .06 if age < 1 else 1.0
	var middle := plate.get_center()
	draw_set_transform(middle * (1 - pop * minf(1, .6 + age * .4)), 0, Vector2.ONE * pop * minf(1, .6 + age * .4))
	draw_style_box(paper, plate)
	var o := plate.position
	match kind:
		"sow":
			text(words("Dra frøene over bedene", "Drag seeds across the beds"), o + Vector2(0, 32), 17, Look.INK, plate.size.x, true)
		"info":
			draw_info(o)
		"post":
			draw_post(o)
		"pet":
			draw_pet(o)
		"bowl":
			draw_bowl(o)
		"wild":
			draw_wild(o)
		"guest":
			draw_guest(o)
	for i in chips.size():
		draw_chip(i)
	if shown >= 0 and shown < chips.size() and kind in ["sow", "post"]:
		draw_tip(chips[shown])
	draw_set_transform(Vector2.ZERO)
	if held >= 0 and away:
		var on := kind in ["post", "pet"] and over_target(finger)
		if on:
			draw_circle(anchor(), 58, Color(1, .9, .4, .35))
		image(chips[held].picture, finger - Vector2(0, 26), 36 if on else 31)
		if !swept.is_empty():
			title("×%d" % (swept.size() * (2 if kind == "reap" else 1)), finger + Vector2(24, -34), 24)


func draw_chip(i: int) -> void:
	var c: Dictionary = chips[i]
	var at: Vector2 = c.at
	draw_style_box(glow if c.get("want", false) else disc, Rect2(at - Vector2(R, R), Vector2(R, R) * 2))
	if c.locked > 0:
		image(c.picture, at, R * .78, Color(.25, .2, .16, .45))
		image("u_lock", at + Vector2(0, -4), 13)
		title(str(c.locked), at + Vector2(-30, 28), 17, 60)
		return
	if i != held or !away:
		image(c.picture, at, R * .84, Color.WHITE if c.ok else Color(1, 1, 1, .5))
	if kind == "pet" and c.has("tool"):
		text(Lang.at(NAMES[c.tool]), at + Vector2(-R - 6, R + 12), 13, Look.INK, R * 2 + 12, true)
	if kind != "reap" and !c.has("tool"):
		var tag := Rect2(at + Vector2(6, 14), Vector2(32, 21))
		draw_style_box(card, tag)
		text(str(c.n), tag.position + Vector2(0, 16), 15, Look.INK if c.n > 0 else Color("b0402f"), 32, true)


# Name, time and what it takes, with what is already in the storage.
func draw_tip(c: Dictionary) -> void:
	var g: Dictionary = Goods.GOODS[c.id]
	var needs: Dictionary = g.get("needs", {})
	var wide := maxf(218, 40 + needs.size() * 74.0)
	var high := 122.0 if !needs.is_empty() else 66.0
	var y := plate.position.y - high - 6 if plate.position.y - high > 60 else plate.end.y + 6
	var r := Rect2(clampf(c.at.x - wide / 2, 10, size.x - wide - 10), y, wide, high)
	draw_style_box(paper, r)
	title(Lang.of(g), r.position + Vector2(0, 34), 20, wide)
	image("u_clock", r.position + Vector2(wide / 2 - 52, 48), 10)
	var line := Look.clock(roundi(int(g.time) * (Farm.pace(game.s, key.substr(2)) if kind == "post" else 1.0)), game.en)
	if g.has("cost"):
		line += "   •   %d" % int(g.cost)
		image("u_coin", r.position + Vector2(wide / 2 + 62, 48), 10)
	text(line, r.position + Vector2(wide / 2 - 38, 54), 16)
	var x := r.position.x + wide / 2 - needs.size() * 37.0
	for k: String in needs:
		var got := Farm.have(game.s, k)
		image("g_" + k, Vector2(x + 24, r.position.y + 86), 19)
		text("%d/%d" % [got, int(needs[k])], Vector2(x + 40, r.position.y + 106), 16, Color("3f8a2f") if got >= int(needs[k]) else Color("c23b2a"))
		x += 74


func draw_bowl(o: Vector2) -> void:
	var b: Dictionary = game.s.bowls[key]
	var cap := int(Life.Data.BOWLS[b.k].cap)
	title(words("Fellesskål", "Shared bowl") if b.k == "food" else words("Vannfontene", "Water fountain"), o + Vector2(0, 32), 20, plate.size.x)
	bar(Rect2(o + Vector2(22, 44), Vector2(plate.size.x - 118, 18)), Life.bowl_share(b))
	text("%d / %d" % [int(b.n), cap], o + Vector2(plate.size.x - 88, 59), 16)
	var line := words("De spiser selv når de blir sultne.", "They eat by themselves when they get hungry.") if b.k == "food" else words("De drikker selv når de blir tørste.", "They drink by themselves when they get thirsty.")
	text(line, Vector2(o.x, plate.end.y - 22), 14, Color(Look.INK, .8), plate.size.x, true)


# Something to clear away: what it costs, in coins or a few diamonds.
func draw_wild(o: Vector2) -> void:
	var w: Array = Ground.Data.WILD[int(key.substr(5))]
	var cost := Life.clear_cost(int(w[3]))
	var gems := Life.in_gems(cost)
	title([words("Gammel stubbe", "Old stump"), words("Stor stein", "Big rock"), words("Bringebærkratt", "Bramble"), words("Veltet stokk", "Fallen log"), words("Høyt gress", "Tall grass"), words("Steinrøys", "Pile of stones")][int(w[0])], o + Vector2(0, 34), 20, plate.size.x)
	text(words("Rydd og få mer plass.", "Clear it for more room."), o + Vector2(0, 58), 15, Look.INK, plate.size.x, true)
	var y := o.y + 72
	var wide := (plate.size.x - 44) / 2
	var enough := int(game.s.coins) >= cost
	var a := Rect2(o.x + 16, y, wide, 42)
	draw_style_box(green if enough else cream, a)
	image("u_coin", a.position + Vector2(22, 19), 13)
	title(str(cost), a.position + Vector2(38, 27), 18)
	button(a, "do|clear:%s:%d" % [key.substr(5), cost])
	var b := Rect2(o.x + 28 + wide, y, wide, 42)
	draw_style_box(red if sure else Look.face(Look.PLUM, 15, 8, 2), b)
	image("u_gem", b.position + Vector2(22, 19), 13)
	title(str(gems) + ("?" if sure else ""), b.position + Vector2(38, 27), 18)
	button(b, "pay|gem:%d:clear:%s:%d" % [gems, key.substr(5), cost])


func draw_info(o: Vector2) -> void:
	var name := ""
	var from := 0
	var end := 0
	var what := ""
	var picture := ""
	if key.begins_with("f"):
		var b: Dictionary = game.s.farm.beds[bed()]
		name = Lang.of(Goods.GOODS[b.g])
		picture = "g_" + b.g
		from = int(b.at)
		end = int(b.end)
		what = "bed:%d" % bed()
	else:
		var k := key.substr(2)
		var p := post()
		name = Farm.title(k)
		star_button(o, p)
		what = "work:" + k
		if p.has("next"):
			end = int(p.next)
			from = end - roundi(int(Goods.POSTS[k].every) * Farm.pace(game.s, k))
			picture = "g_" + Goods.POSTS[k].gives
		else:
			end = int(p.open)
			from = end - int(Goods.POSTS[k].time)
			picture = "u_build"
	image(picture, o + Vector2(44, 50), 28)
	title(name, o + Vector2(80, 36), 20)
	bar(Rect2(o + Vector2(80, 46), Vector2(plate.size.x - 100, 16)), (now() - from) / maxf(1, end - from))
	text(Look.clock(end - now(), game.en), o + Vector2(80, 86), 17)
	rush_button(o + Vector2(plate.size.x - 122, 60), end - now(), what)


# Its stars, and the way to the next one.
func star_button(o: Vector2, p: Dictionary) -> void:
	var r := Rect2(o + Vector2(plate.size.x - 62, -22), Vector2(70, 40))
	draw_style_box(Look.face(Look.GOLD, 15, 8, 2), r)
	image("u_star", r.position + Vector2(20, 18), 14)
	title(str(Farm.star(p)), r.position + Vector2(38, 27), 19)
	button(r, "act|plot:" + key)


func draw_post(o: Vector2) -> void:
	var p := post()
	var k := key.substr(2)
	title(Farm.title(k), o + Vector2(0, 34), 21, plate.size.x)
	star_button(o, p)
	# The queue: what is being made now is larger and shows its time.
	var y := plate.end.y - 74
	var line := Farm.waiting(p, now())
	var slots := Farm.slots(p)
	var bought := int(p.slots)
	var x := o.x + 18
	if !line.is_empty():
		var j: Dictionary = line[0]
		draw_style_box(hole, Rect2(x, y, 58, 58))
		image("g_" + j.g, Vector2(x + 29, y + 27), 24)
		bar(Rect2(x + 64, y + 3, 92, 14), (now() - int(j.at)) / maxf(1, int(j.end) - int(j.at)))
		text(Look.clock(int(j.end) - now(), game.en), Vector2(x + 64, y + 34), 15)
		image("u_bolt", Vector2(x + 72, y + 47), 9)
		var price := Look.rush(int(j.end) - now())
		var r := Rect2(x + 62, y + 36, 78, 25)
		draw_style_box(red if sure else green, r)
		title(str(price) + ("?" if sure else ""), r.position + Vector2(12, 18), 16)
		image("u_gem", r.position + Vector2(56, 11), 10)
		button(r, "rush|work:%s|%d" % [k, price])
	else:
		draw_style_box(hole, Rect2(x, y, 58, 58))
		text(words("Dra en vare til bygget", "Drag something to the workshop"), Vector2(x + 66, y + 34), 14, Color(Look.INK, .7))
	x += 166
	if line.is_empty():
		return
	# Every place in line is shown; many places stand closer together.
	var step := minf(44, (plate.end.x - 12 - (52 if bought < 6 else 0) - x) / maxf(1, slots - 1))
	for i in range(1, slots):
		draw_style_box(hole, Rect2(x, y + 29 - (step - 4) / 2, step - 4, step - 4))
		if i < line.size():
			image("g_" + line[i].g, Vector2(x + step / 2 - 2, y + 28), (step - 4) * .4)
		x += step
	if bought < 6:
		var r := Rect2(x, y + 8, 48, 42)
		draw_style_box(red if sure else cream, r)
		title("+", r.position + Vector2(5, 26), 20)
		text(str(6 * (bought - 1)), r.position + Vector2(18, 26), 15, Color.WHITE if sure else Look.INK)
		image("u_gem", r.position + Vector2(37, 19), 8)
		button(r, "slot|%d" % (6 * (bought - 1)))


func draw_pet(o: Vector2) -> void:
	var id := int(key.get_slice(":", 1))
	var c: Dictionary = game.resident(id)
	var wish: Dictionary = c.get("wish", {})
	title(game.title_for(id), o + Vector2(18, 36), 23)
	text("%s, %s, %s" % [game.breed_of(id), words("hunn", "female") if c.get("sex", "f") == "f" else words("hann", "male"), game.age_text(c)], o + Vector2(18, 57), 14, Color(Look.INK, .75))
	# Trust as five hearts; it grows with every kind moment.
	for i in 5:
		image("u_heart", o + Vector2(plate.size.x - 112 + i * 21, 28), 10, Color.WHITE if float(c.needs[3]) > i * 20 + 8 else Color(.3, .2, .2, .3))
	var line := ""
	var dozing: bool = int(c.get("nap", 0)) > now()
	var cozy: bool = dozing and c.get("tucked", 0) != c.nap
	var asks: Array = c.get("asks", [])
	if !asks.is_empty():
		line = "%s %s" % [game.title_for(id), Lang.at(Life.ASKS[asks[0]], 2)]
	elif dozing:
		line = words("Sover søtt. Våkner om %s", "Fast asleep. Wakes in %s") % Look.clock(int(c.nap) - now(), game.en)
	elif !wish.is_empty() and int(wish.at) <= now():
		line = "%s %s" % [game.title_for(id), Lang.of(Goods.WISHES[wish.k])]
	else:
		var left := int(c.get("wishAt", wish.get("at", 0))) - now()
		line = words("Fornøyd. Nytt ønske om %s", "Content. Next wish in %s") % Look.clock(maxi(1, left), game.en)
	text(line, o + Vector2(18, 80), 17, Look.INK, plate.size.x - 36)
	var y := plate.end.y - 50
	var wide := (plate.size.x - 44) / 2 if !cozy else (plate.size.x - 56) / 3
	if cozy:
		var third := Rect2(o.x + 40 + wide * 2, y, wide, 38)
		draw_style_box(green, third)
		text(words("Bre over", "Tuck in"), third.position + Vector2(0, 24), 16, Look.INK, wide, true)
		button(third, "do|tuck:%d" % id)
	var left_ := Rect2(o.x + 16, y, wide, 38)
	draw_style_box(gold if game.waiting(c) else cream, left_)
	var rest: String = Look.clock(int(c.until) - now(), game.en) if game.settling(c) else ""
	text((words("Historien", "Story") if cozy else words("Følg historien", "Follow the story")) if rest == "" else words("Blir kjent • %s", "Settling • %s") % rest, left_.position + Vector2(0, 24), 16, Look.INK, wide, true)
	button(left_, "act|open:%d" % id)
	var right_ := Rect2(o.x + 28 + wide, y, wide, 38)
	draw_style_box(cream, right_)
	text(words("Stell", "Care") if cozy else words("Stellerommet", "Care room"), right_.position + Vector2(0, 24), 16, Look.INK, wide, true)
	button(right_, "act|salon:%d" % id)


func draw_guest(o: Vector2) -> void:
	var g := guest()
	var k: String = g.want[0]
	var n := int(g.want[1])
	var person: Array = Goods.GUESTS[int(g.who)]
	title(Lang.at(person), o + Vector2(18, 36), 22)
	var name: String = Lang.of(Goods.GOODS[k]).to_lower()
	var lines := [
		words("Hei! Har dere %d %s til fosterhunden min?", "Hi! Could you spare %d %s for my foster dog?"),
		words("Naboen min har fått katt. %d %s hadde vært fint!", "My neighbor has a new cat. %d %s would be lovely!"),
		words("Jeg vil gjerne kjøpe %d %s og støtte dere.", "I'd like to buy %d %s to support you."),
		words("Vi skal på tur. Kan jeg få %d %s?", "We're going on a hike. May I have %d %s?")
	]
	var font := get_theme_default_font()
	draw_multiline_string(font, o + Vector2(18, 62), lines[int(g.no) % 4] % [n, name], HORIZONTAL_ALIGNMENT_LEFT, plate.size.x - 118, 16, 3, Look.INK)
	draw_style_box(hole, Rect2(plate.end.x - 92, o.y + 20, 72, 72))
	image("g_" + k, Vector2(plate.end.x - 56, o.y + 52), 30)
	var got := Farm.have(game.s, k)
	text("%d/%d" % [got, n], Vector2(plate.end.x - 92, o.y + 90), 16, Color("3f8a2f") if got >= n else Color("c23b2a"), 72, true)
	image("u_coin", o + Vector2(32, 116), 13)
	text("+%d" % int(g.coins), o + Vector2(48, 122), 18)
	image("u_star", o + Vector2(112, 116), 13)
	text("+%d" % int(g.xp), o + Vector2(128, 122), 18)
	var y := plate.end.y - 54
	var wide := (plate.size.x - 52) / 3
	for i in 3:
		var r := Rect2(o.x + 16 + i * (wide + 10), y, wide, 40)
		var ok := i > 0 or got >= n
		draw_style_box([green if ok else cream, cream, red][i], r)
		text([words("Ja, gjerne", "Yes, sure"), words("Vent litt", "Wait"), words("Ikke nå", "Not now")][i], r.position + Vector2(0, 25), 16, Color.WHITE if i == 2 or i == 0 and ok else Look.INK, wide, true)
		if i == 0 and ok:
			button(r, "do|guest:%d" % int(g.no))
		elif i == 1:
			button(r, "close")
		elif i == 2:
			button(r, "do|sorry:%d" % int(g.no))
