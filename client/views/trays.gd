extends Control
# The tray that opens beside whatever was tapped: seeds and basket for the beds, goods and queue for a
# workshop, care tools for an animal, and the wish of a visitor. Drag to work. Reduced motion also allows single taps.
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
	"warm": ["Varm", "Warm up"], "cool": ["Kjøl", "Cool off"], "help": ["Hjelp", "Help"], "teeth": ["Tenner", "Teeth"], "ears": ["Ører", "Ears"]
}
# What clears each kind of wild growth, its sound, and the colour of what flies off.
const WILD = [["u_saw", "saw", "c99a62"], ["u_pick", "hammer", "a39c8c"], ["u_loppers", "snip", "6f9440"], ["u_saw", "saw", "c99a62"], ["u_sickle", "leaf", "a9b45a"], ["u_saw", "saw", "c99a62"]]
# Trees that can be shaken and what comes down from them.
const SHAKE = {
	"oak": "7fa644", "birch": "a9bf4c", "pine1": "4d8a3a", "apple": "d9473a", "cherry": "f3b4c8", "maple": "e0762f", "bamboo": "8eb246", "willow": "8eb246", "palm": "5f9440", "peachtree": "f4a988",
	"snowcherry": "fff3f0", "lilactree": "b583c9", "lemontree": "f7d154", "sunsetmaple": "ef7d43", "mintmaple": "9fdcc0", "rubymaple": "c23b3b", "pinkwillow": "f3a9c4", "bluejacaranda": "7f9be0",
	"wisteria": "a88ad8", "goldenrain": "f5c242", "bubblegum": "f59ac0", "mushtree": "8eb246", "xmastree": "f8fbff", "silverfir": "f8fbff", "hearttree": "e8505b", "plumtree": "f3b4c8", "eggtree": "f7d154",
	"spidertree": "8a6040", "moontree": "bcd0ff", "rainbowtree": "f59ac0", "confettitree": "f5c242", "crystaltree": "bfe9ff", "glasstree": "f7a8d0",
	"grandtree": "83bd62"
}
const FRUIT = ["apple", "peachtree", "lemontree"]
const BLOOM = [
	"bush", "berry", "flowerbed", "lupin", "hedge", "tulips", "lavbed", "sunbed", "pumpkins", "cactus", "herbspiral", "topiarydog", "topiarycat", "rosearch", "pawgarden", "daisies", "bubbletulips", "poppies",
	"sunsettulips", "bluebells", "peonies", "cosmos", "redroses", "icetulips", "foxgloves", "whiteroses", "bluehydrangea", "pinkhydrangea", "goldroses", "poinsettia", "heartbed", "daffodils", "springbed",
	"meadowbed", "asters", "catnip", "catgarden", "moonflowers", "rainbowbed", "mandarins", "flowerbarrow", "bootplant", "flowerball", "teacup", "giantsun", "bunnybush", "bonsai", "heartgarden",
	"flowerstairs", "peacockbush", "elephantbush", "rosefence", "hedgemaze", "butterflyhouse", "orangery", "secretgarden"
]
const WET = ["pond", "fountain", "koipond", "dogpool", "dogshower", "fishfount", "hotspring", "waterfall", "crystalfount", "lovefount", "sprinkler", "dogjetty", "dogspa", "watersteps", "splashtower", "pawfountain", "starfountain", "frogpond", "flamingos", "moonbridge"]
# What the hand holds when something on the island has to be gathered.
const GATHER = {"leaves": "u_rake", "snowroof": "u_shovel", "icepath": "u_shovel", "storm": "u_build", "leak": "u_build", "power": "u_build", "eggs": "u_basket", "tricks": "u_basket", "gleaning": "u_basket", "sevenflowers": "u_basket", "blossom": "u_basket"}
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
# Who has been whistled for since the tray was opened.
var asked: Array = []
var rub := 0.0
var sure := false
var away := false
# How far the hand has gone since the last stroke, the slant of the tool, and the time of a tool that works by itself.
var since := 0.0
var slant := 0.0
var told := false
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


var hint_left := 0.0
var hinted := {}


func open(of: String) -> void:
	key = of
	page = 0
	held = -1
	shown = -1
	swept = []
	age = 1.0 if game.reduced else 0.0
	rub = 0.0
	sure = false
	since = 0.0
	slant = 0.0
	told = false
	asked = []
	refresh()
	hint_left = 4.5 if game.drag_hints and int(hinted.get(kind, 0)) < 3 else 0.0
	if hint_left > 0:
		hinted[kind] = int(hinted.get(kind, 0)) + 1
	arrange()
	if key == "w_pot" and game.current_level() <= 4 and kind == "post":
		shown = 0
	if kind == "reap":
		ready("c_%s_3" % game.s.farm.beds[bed()].g)
	visible = kind != ""
	mouse_filter = MOUSE_FILTER_STOP if visible else MOUSE_FILTER_IGNORE
	game.fx.play("pop")


func close() -> void:
	visible = false
	kind = ""
	key = ""
	mouse_filter = MOUSE_FILTER_IGNORE
	held = -1
	game.work.field.leave()


# How many seeds fit on one page, and how many pages there are.
func seeds() -> int:
	return 8 if kind == "reap" else 10


func pages() -> int:
	return maxi(1, ceili(Farm.crops(game.current_level()).size() / float(seeds())))


func seed_chips(level: int) -> void:
	page = clampi(page, 0, pages() - 1)
	for k: String in Farm.crops(level).slice(page * seeds(), (page + 1) * seeds()):
		var g: Dictionary = Goods.GOODS[k]
		chips.append({
			"id": k, "picture": "g_" + k, "n": Farm.have(game.s, k), "locked": int(g.level) if int(g.level) > level else 0,
			"ok": int(game.s.coins) >= int(g.cost)
		})


# Takes the plants apart before the swipe begins, so the swipe itself never waits.
func ready(name: String) -> void:
	if !game.work.field.still:
		game.work.field.plants_of(name)


func decor() -> String:
	var i := int(key.substr(1))
	var list: Array = game.ground_of(game.s).decor
	return list[i][0] if i < list.size() else ""


func wild() -> Array:
	return Ground.Data.WILD[int(key.substr(5))]


func bed() -> int:
	return int(key.substr(1))


func post() -> Dictionary:
	return game.s.farm.posts.get(key.substr(2), {})


func anchor() -> Vector2:
	if key == "gather":
		return finger
	var at := Vector3.ZERO
	if key.begins_with("pet:"):
		at = game.residents.find(int(key.get_slice(":", 1))) + Vector3(0, .5, 0)
	elif key == "course":
		at = game.residents.course_at() + Vector3(0, .5, 0)
	elif key.begins_with("guest:"):
		at = game.work.guest_head(int(key.get_slice(":", 1))) - Vector3(0, .8, 0)
	else:
		if key.begins_with("wild:"):
			var w: Array = Ground.Data.WILD[int(key.substr(5))]
			return game.camera.unproject_position(Vector3(int(w[1]) + .5, .4, int(w[2]) + .5))
		if key.begins_with("site:"):
			return game.camera.unproject_position(Vector3(int(key.get_slice(":", 1)) + 1, .5, int(key.get_slice(":", 2)) + 1))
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
				if !b.has("w"):
					chips.append({"id": "can", "picture": "u_can", "n": 0, "locked": 0, "ok": true, "want": true, "tool": "can"})
			else:
				kind = "reap"
				chips.append({"id": "basket", "picture": "u_sickle", "n": 0, "locked": 0, "ok": true, "want": true, "tool": "cut"})
				seed_chips(level)
		else:
			kind = "sow"
			seed_chips(level)
	elif key.begins_with("d") and key.substr(1).is_valid_int():
		var k := decor()
		if k == "":
			return
		kind = "deco"
		if SHAKE.has(k):
			chips.append({"id": "shake", "tool": "shake", "picture": "u_hand", "n": 0, "locked": 0, "ok": true, "want": true})
		elif k in BLOOM:
			chips.append({"id": "water", "tool": "can", "picture": "u_can", "n": 0, "locked": 0, "ok": true, "want": true})
		elif k in WET:
			chips.append({"id": "splash", "tool": "splash", "picture": "u_thirst", "n": 0, "locked": 0, "ok": true, "want": true})
		chips.append({"id": "call", "tool": "call", "picture": "u_whistle", "n": 0, "locked": 0, "ok": true})
		if !game.guide.on():
			chips.append({"id": "move", "tool": "move", "picture": "u_build", "n": 0, "locked": 0, "ok": true})
		friends_near()
	elif key == "course":
		kind = "deco"
		chips.append({"id": "call", "tool": "call", "picture": "u_whistle", "n": 0, "locked": 0, "ok": true, "want": true})
		friends_near()
	elif s.get("bowls", {}).has(key):
		var b: Dictionary = s.bowls[key]
		kind = "bowl"
		if b.k == "food":
			var foods: Array = Life.Data.MEALS.keys().filter(func(k): return Life.Data.MEALS[k].kind == "food" and (Farm.have(s, k) > 0 or int(Goods.GOODS[k].level) <= level))
			foods.sort_custom(func(x, y): return Life.rank(s, x) < Life.rank(s, y))
			for k: String in foods.slice(0, 10):
				var top: bool = k == b.g and int(b.n) >= int(Life.Data.BOWLS.food.cap)
				chips.append({"id": k, "picture": "g_" + k, "n": Farm.have(s, k), "locked": 0, "ok": Farm.have(s, k) > 0 and !top, "want": k == b.g, "top": top})
		else:
			chips.append({"id": "water", "picture": "u_thirst", "n": 0, "locked": 0, "ok": int(b.n) < int(Life.Data.BOWLS.water.cap), "tool": "water", "want": true, "top": int(b.n) >= int(Life.Data.BOWLS.water.cap)})
	elif key.begins_with("wild:"):
		kind = "wild"
		var cost := Life.clear_cost(int(wild()[3]))
		chips.append({"id": "clear", "picture": WILD[int(wild()[0])][0], "n": cost, "locked": 0, "ok": int(s.coins) >= cost, "want": true})
	elif key.begins_with("site:"):
		if !site().is_empty():
			kind = "info"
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
		for t: String in ["help", "vax", "warm", "cool", "teeth", "ears"]:
			if t in urgent:
				chips.append({"id": t, "tool": t, "picture": {"help": "t_bandage", "vax": "u_vaccine", "warm": "u_cold", "cool": "u_hot", "teeth": "t_toothbrush", "ears": "t_drops"}[t], "n": 0, "locked": 0, "ok": true, "want": true})
		var order: Array = ["food", "drink", "cuddle", "play"]
		for t: String in urgent:
			if TOOLS.has(t) and !order.has(t):
				order.append(t)
		var rank := func(t: String) -> int: return TOOLS.keys().find(t) - (100 if t in urgent else 0)
		order.sort_custom(func(x, y): return rank.call(x) < rank.call(y))
		for t: String in order:
			var wanted: bool = open_ and wish.k == t
			chips.append({"id": "wish" if wanted else t, "tool": t, "picture": TOOLS[t], "n": 0, "locked": 0, "ok": true, "want": wanted or t in urgent, "rest": !wanted and !enough_of(t, c).is_empty()})
		chips = chips.slice(0, 10)
	elif key.begins_with("guest:"):
		if !guest().is_empty():
			kind = "guest"
			var g := guest()
			chips.append({"id": "give", "picture": "g_" + g.want[0], "n": Farm.have(s, g.want[0]), "locked": 0, "ok": Farm.have(s, g.want[0]) >= int(g.want[1]), "want": true})


# Those who could come, each with a face of its own. Tapped one after the other they all come and play together.
func friends_near() -> void:
	for id: int in game.residents.pals.guests(spot3(), 5):
		if !game.resident(id).is_empty():
			chips.append({"id": "who:%d" % id, "who": id, "picture": game.portrait(id), "n": 0, "locked": 0, "ok": true, "here": id in asked})


func tools() -> int:
	return chips.filter(func(c): return !c.has("who")).size()


func site() -> Dictionary:
	for j: Dictionary in game.s.get("sites", []):
		if "site:%d:%d" % [int(j.x), int(j.z)] == key and int(j.end) > now():
			return j
	return {}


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
	var faces := chips.size() - tools()
	if kind == "deco":
		columns = maxi(1, maxi(tools(), faces))
		lines = 1
	var wide := maxf(columns * (R * 2 + 8) + 30, {"post": 330.0, "info": 300.0, "pet": 420.0, "guest": 390.0, "bowl": 330.0, "wild": 290.0, "sow": 250.0, "reap": 0.0, "deco": 236.0}.get(kind, 200.0))
	var high: float = {"post": 86.0 + 74.0, "info": 104.0, "pet": 202.0, "guest": 190.0, "bowl": 126.0, "wild": 146.0, "sow": 58.0, "reap": 58.0, "deco": 66.0}.get(kind, 40.0) + (lines * (R * 2 + 14) if kind not in ["info", "guest", "wild"] else R * 2 + 14 if kind == "info" and !chips.is_empty() else 0.0) + (20.0 if key.begins_with("site:") else 0.0) + (R * 2 + 50 if kind == "deco" and faces else 0.0)
	if kind == "reap":
		# The blade has a place of its own; the seeds stand beside it.
		var seeds_ := chips.size() - 1
		wide = 122.0 + mini(4, maxi(3, seeds_)) * (R * 2 + 8)
		high = 58.0 + maxi(1, ceili(seeds_ / 4.0)) * (R * 2 + 14)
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
	var top: float = plate.position.y + {"post": 44.0, "pet": 92.0, "bowl": 76.0, "sow": 44.0, "reap": 44.0, "deco": 46.0, "info": 104.0}.get(kind, 14.0)
	for i in chips.size():
		if kind == "reap":
			if i == 0:
				chips[i].at = Vector2(plate.position.x + 56, (top + plate.end.y) / 2 - 14)
			else:
				chips[i].at = Vector2(plate.position.x + 114 + R + (i - 1) % 4 * (R * 2 + 8), top + R + int((i - 1) / 4.0) * (R * 2 + 14))
			continue
		if kind in ["wild", "guest"]:
			chips[i].at = plate.position + (Vector2(58, 92) if kind == "wild" else Vector2(plate.size.x - 56, 58))
			continue
		if kind == "info":
			chips[i].at = plate.position + Vector2(52, top + R - plate.position.y)
			continue
		if kind == "deco":
			# What to do above, and the friends who can be asked below.
			var many := faces if chips[i].has("who") else tools()
			var at_ := i - tools() if chips[i].has("who") else i
			chips[i].at = Vector2(plate.get_center().x - (many * (R * 2 + 8) - 8) / 2.0 + R + at_ * (R * 2 + 8), top + R + (R * 2 + 50 if chips[i].has("who") else 0.0))
			continue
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
			rub = 0.0
			since = 0.0
			told = false
			if held >= 0 and kind in ["sow", "reap"] and chips[i].id != "basket":
				ready("c_%s_1" % chips[i].id)
			game.fx.play("pop")
			return
	if !plate.grow(8).has_point(at):
		close()
		# A button on the edge of the screen answers at the first tap, and nothing behind it is touched.
		var b: Button = game.hud.button_at(at)
		if b:
			b.pressed.emit()
		else:
			game.touch_world(at)


func tapped(id: String) -> void:
	var p := id.split("|")
	match p[0]:
		"run", "den":
			var who := int(key.get_slice(":", 1))
			close()
			if p[0] == "run":
				game.residents.run_course(who)
				game.glide_to(game.residents.course_at(), 14)
				return
			var options: Array = game.available_homes(who)
			if options.is_empty() and !game.resident(who).has("den"):
				game.say(words("Bygg et ledig hus som passer dyret først", "Build a suitable home with enough space first"))
				game.act("goto:shop:" + ("cat" if game.feline(who) else "dog"))
				return
			game.picking_den = who
			game.marks.gather()
			var den: Array = game.resident(who).get("den", [])
			var at := Vector3(den[1], 0, den[2]) if !den.is_empty() else Ground.middle(Ground.info(game.ground_of(game.s), "d%d" % options[0]))
			game.glide_to(at, 16)
			game.say(words("Velg et hus med pote. Trykk utenfor for å avbryte.", "Choose a house marked with a paw. Tap elsewhere to cancel."))
		"rush":
			if !sure:
				sure = true
				game.fx.play("pop")
			else:
				sure = false
				game.work_on(rushed(p[1], int(p[2])), anchor())
		"free":
			game.fx.play("hammer")
			game.work_on(rushed(p[1], 0), anchor())
		"pay":
			if !sure:
				sure = true
				game.fx.play("pop")
			else:
				var at := anchor()
				var what := id.substr(4)
				if key.begins_with("wild:"):
					clear_now(what)
				else:
					close()
					game.work_on(what, at)
		"page":
			page = posmod(page + int(p[1]), pages())
			shown = -1
			refresh()
			arrange()
			game.fx.play("pop")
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


# A quick swipe passes several beds between two pictures. None of them is skipped.
func drag(at: Vector2) -> void:
	if held >= 0 and (kind in ["sow", "reap", "gather"] or key.begins_with("f")):
		var from := finger
		for i in range(1, int(from.distance_to(at) / 14.0) + 1):
			pass_over(from.move_toward(at, i * 14.0))
	pass_over(at)


# The finger went straight from the map over ripe beds: the basket follows it.
func sweep(bed_key: String, from: Vector2) -> bool:
	open(bed_key)
	if kind != "reap" or chips.is_empty():
		return false
	held = 0
	swept = []
	start = from
	finger = from
	away = true
	pass_over(from)
	return true


# Something lies in several places on the island: the finger goes from one to the next with the right tool.
func gather(from: Vector2) -> void:
	key = "gather"
	kind = "gather"
	chips = [{"id": "gather", "picture": GATHER.get(game.s.event.id, "u_hand"), "n": 0, "locked": 0, "ok": true, "at": from}]
	held = 0
	swept = []
	start = from
	finger = from
	away = true
	age = 1.0
	visible = true
	mouse_filter = MOUSE_FILTER_STOP
	pass_over(from)


# Where the finger is on the ground.
func soil(at: Vector2) -> Vector3:
	var o: Vector3 = game.camera.project_ray_origin(at)
	var way: Vector3 = game.camera.project_ray_normal(at)
	return o + way * ((.2 - o.y) / way.y)


# Harvest, plant or water one bed. With seeds in the hand a ripe bed is cut and planted again in the same go.
func tend(i: int, id: String, at: Vector2) -> bool:
	if i in swept or i >= game.s.farm.beds.size():
		return false
	var b: Variant = game.s.farm.beds[i]
	var ripe: bool = b is Dictionary and int(b.end) <= now()
	var from := soil(at)
	if id == "can":
		if !(b is Dictionary) or ripe or b.has("w"):
			return false
		swept.append(i)
		game.work.field.water(i, from)
		game.fx.play("pour")
		return true
	if b is Dictionary and !ripe or id == "basket" and !ripe:
		return false
	if ripe and Farm.room_left(game.s) < (cut_beds().size() + 1) * 2:
		if !told:
			told = true
			game.say(game.problem("STORAGE"))
		return false
	if id != "basket" and int(game.s.coins) < (swept.size() + 1) * int(Goods.GOODS[id].cost):
		if !told:
			told = true
			game.say(game.problem("FUNDS"))
		return false
	swept.append(i)
	game.work.preview(i, "" if id == "basket" else "c_%s_1" % id, from)
	var spot: Vector2 = game.camera.unproject_position(game.work.bed_at(i) + Vector3(0, .5, 0))
	if ripe:
		slant = -.7
		game.fx.play("snip")
		game.fx.hop("g_" + b.g, 2, spot)
	if id != "basket":
		game.fx.rise("-%d" % int(Goods.GOODS[id].cost), spot - Vector2(0, 20), Look.GOLD)
		game.fx.play("dig")
	return true


# Of the beds in this swipe, those that had something ripe.
func cut_beds() -> Array:
	return swept.filter(func(i): return game.s.farm.beds[i] is Dictionary and int(game.s.farm.beds[i].end) <= now())


func numbers(list: Array) -> String:
	return ",".join(list.map(func(n): return str(n)))


# Everything that was done in one swipe goes to the server together: first the harvest, then the seeds.
func send_beds(id: String, from: Vector2) -> void:
	if swept.is_empty():
		return
	var ripe := cut_beds()
	if id == "can":
		game.work_on("sprinkle:x:" + numbers(swept), from)
		return
	if !ripe.is_empty():
		game.work_on("reap:x:" + numbers(ripe), from)
	if id != "basket":
		game.work_on("sow:%s:%s" % [id, numbers(swept)], from)


# The place in the world the tool is used on.
func spot3() -> Vector3:
	if key.begins_with("wild:"):
		return Vector3(int(wild()[1]) + .5, 0, int(wild()[2]) + .5)
	if key == "course":
		return game.residents.course_at()
	return Ground.middle(Ground.info(game.ground_of(game.s), key))


# Back and forth over the thing: every stroke is felt, and the ring around it fills up.
func stroke(at: Vector2, step: Vector2) -> void:
	if held < 0 or !over_target(at):
		return
	var id: String = chips[held].id
	var field: Node3D = game.work.field
	if id == "clear" and !chips[held].ok:
		if !told:
			told = true
			game.say(game.problem("FUNDS"))
		return
	if id == "clear":
		field.take("wild%d" % int(wild()[0]), spot3())
	elif id == "shake":
		field.take(game.village.model_of(game.ground_of(game.s), key, {}), spot3())
	rub += minf(step.length(), 40.0)
	since += step.length()
	if since > 44:
		since = 0.0
		hit(id, step)
	if rub >= 430:
		rub = 0.0
		enough(id)


func hit(id: String, step: Vector2) -> void:
	var field: Node3D = game.work.field
	var at := spot3()
	var way: Vector3 = (game.camera.basis.x * step.x + Vector3(-.52, 0, -.85) * -step.y).normalized()
	match id:
		"clear":
			var w: Array = WILD[int(wild()[0])]
			game.fx.play(w[1])
			field.nudge(way, .5 if int(wild()[0]) in [1, 0, 3] else 1.1)
			field.spray("stone" if int(wild()[0]) == 1 else "leaf" if int(wild()[0]) in [2, 4] else "chip", at + Vector3(0, .35, 0), 5, Color(w[2]), way * .5)
		"shake":
			game.fx.play("leaf")
			field.nudge(way, 1.3)
			var high: float = field.thing.get("high", 2.0)
			field.spray("fall", at + Vector3(0, high * .68, 0), 5, Color("7fa644") if decor() in FRUIT else Color(SHAKE[decor()]))
		"water":
			game.fx.play("pour")
			field.spray("water", at + Vector3(0, 1.1, 0), 12)
		"splash":
			game.fx.play("splash")
			field.spray("stone", at + Vector3(0, .35, 0), 8, Color("a8e6fa"))


# The ring is full.
func enough(id: String) -> void:
	var field: Node3D = game.work.field
	var at := anchor()
	match id:
		"clear":
			clear_now("clear:%s:%d" % [key.substr(5), Life.clear_cost(int(wild()[3]))])
		"shake":
			if decor() in FRUIT:
				for i in 5:
					field.bit(spot3() + Vector3(randf_range(-.6, .6), 1.5, randf_range(-.4, .6)), Vector3(0, .3, 0), Color(SHAKE[decor()]), Vector3.ONE * .15, 2.2, 7.0, .08)
			game.fx.burst(at - Vector2(0, 60), Color(SHAKE[decor()]), 14)
			game.residents.call_to(spot3())
		"water":
			game.fx.burst(at, Color("ffd7e4"), 14)
			game.fx.play("done")
		"splash":
			game.fx.burst(at, Color("9fe0f6"), 18)
			game.residents.pals.invite(spot3(), game.residents.pals.guests(spot3(), 2))


# One, a few, or everybody who feels like it. They come to this thing and play there, or with each other beside it.
func whistle(ids: Array) -> void:
	game.fx.play("whistle")
	game.fx.burst(anchor(), Color("bfe08a"), 6)
	var n: int = game.residents.run_together(ids) if key == "course" else game.residents.pals.invite(spot3(), ids.duplicate())
	if n == 0:
		game.say(words("Alle sover eller er opptatt akkurat nå.", "Everybody is asleep or busy just now."))
		return
	for id: int in ids:
		if !id in asked:
			asked.append(id)
		for c: Dictionary in chips:
			if c.get("who", -1) == id:
				c.here = true
	queue_redraw()


# Pays, and lets it come down. If the server says no it is still standing there afterwards.
func clear_now(what: String) -> void:
	var i := key.substr(5)
	var at := anchor()
	var field: Node3D = game.work.field
	field.take("wild%d" % int(wild()[0]), spot3())
	field.fell(int(wild()[0]), func(): return game.s.get("cleared", {}).has(i))
	close()
	game.work_on(what, at)


func pass_over(at: Vector2) -> void:
	var step := at - finger
	finger = at
	if start.distance_to(at) > 16:
		away = true
	if held < 0 or !away:
		return
	var id: String = chips[held].id
	slant = clampf(lerpf(slant, step.x * .035, .25), -.8, .8)
	if kind == "gather":
		for i in range(game.work.sights.size() - 1, -1, -1):
			var spot: Vector2 = game.camera.unproject_position(game.work.sights[i].at + Vector3(0, .5, 0))
			if minf(spot.distance_to(at), (spot - Vector2(0, 34)).distance_to(at)) < 44:
				slant = -.7
				game.route("catch:%d" % i)
	elif kind in ["wild", "deco"]:
		if id not in ["call", "move"] and !chips[held].has("who"):
			stroke(at, step)
	elif key.begins_with("f"):
		var under: String = game.village.bed_under(game.camera, at)
		if !under.begins_with("f") or !under.substr(1).is_valid_int():
			return
		tend(int(under.substr(1)), id, at)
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


# Why the animal does not want this now: [code, what, item], or nothing.
func enough_of(id: String, c: Dictionary) -> Array:
	var what: String = {"food": "feed", "drink": "drink", "bath": "bath", "cool": "bath", "comb": "comb", "nails": "nails", "warm": "warm", "vax": "vax", "clip": "clip"}.get(id, "")
	if what == "" or !c.has("life"):
		return []
	var item := ""
	if what == "feed":
		item = Life.at_hand(game.s, ["food"], game.feline(int(c.caseNo)))
		item = item if item != "" else "dryfood"
	elif what == "clip":
		item = c.life.get("style", "natural")
	var code := Life.refuses(c, what, item, now())
	return [code, what, item] if code != "" else []


# The short way: done right there on the map. Tapping a tool opens the care room instead.
func quick(id: String, pet: int) -> void:
	var c: Dictionary = game.resident(pet)
	var cat: bool = game.feline(pet)
	var asks: Array = c.get("asks", [])
	var what := ""
	var why := enough_of(id, c)
	if !why.is_empty():
		game.turn_down(pet, why[0], why[1], why[2])
		return
	match id:
		"wish":
			var want: String = c.get("wish", {}).get("g", "")
			if want != "" and Farm.have(game.s, want) < 1:
				game.fx.play("nope")
				game.say(words("%s ønsker seg %s. Høst eller lag det først.", "%s would like %s. Harvest or make it first.") % [game.title_for(pet), game.windows.named(Goods.GOODS[want]).to_lower()])
				return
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
			var bowls: Dictionary = game.s.get("bowls", {})
			if what == "waterall" and !bowls.values().any(func(b): return b.k == "water" and int(b.n) < int(Life.Data.BOWLS.water.cap)):
				game.fx.play("nope")
				game.say(words("Vannskåla er full. %s drikker når den vil.", "The water bowl is full. %s can drink any time.") % game.title_for(pet))
				return
		"bath", "cool":
			what = "bath:%d:" % pet
			game.fx.burst(anchor(), Color("9fe0f6"), 16)
		"comb", "nails", "warm", "vax":
			what = "%s:%d" % [id, pet]
		"clip":
			what = "clip:%d:%s" % [pet, c.get("life", {}).get("style", "natural")]
		"play", "clothes", "help", "teeth", "ears":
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
	if tap and !game.reduced and (kind in ["sow", "reap", "wild", "post", "guest", "bowl"] or chip.id in ["can", "shake", "water", "splash"]):
		hint_left = 3.0 if game.drag_hints else 0.0
		game.say(words("Hold og dra utstyret dit du vil bruke det", "Hold and drag the item where you want to use it"))
		return
	match kind:
		"gather":
			close()
		"sow", "reap", "info":
			var next := -1
			if tap and tend(bed(), chip.id, from):
				for i in game.s.farm.beds.size():
					var b: Variant = game.s.farm.beds[i]
					if i != bed() and next < 0 and (!(b is Dictionary) if kind == "sow" else b is Dictionary and int(b.end) <= now()):
						next = i
			if !swept.is_empty():
				send_beds(chip.id, from if tap else at)
				if next >= 0:
					key = "f%d" % next
				else:
					close()
		"wild":
			if tap:
				if !chip.ok:
					game.say(game.problem("FUNDS"))
					return
				enough("clear")
			else:
				# Not finished: it stays as it was, and nothing is paid.
				rub = 0.0
				game.work.field.leave()
		"deco":
			if chip.id == "move":
				var what := key
				close()
				game.pick_up(what)
			elif chip.has("who"):
				if tap or over_target(at):
					whistle([int(chip.who)])
			elif chip.id == "call" and (tap or over_target(at)):
				whistle([])
				close()
			elif tap:
				enough(chip.id)
			else:
				rub = 0.0
				game.work.field.leave()
		"guest":
			if tap or over_target(at):
				if chip.ok:
					var what := "guest:%d" % int(guest().no)
					game.fx.fly(chip.picture, int(guest().want[1]), at, from - Vector2(0, 30))
					close()
					game.work_on(what, from)
				else:
					game.say(game.problem("GOODS"))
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
			if !tap and !over_target(at):
				return
			if chip.get("top", false):
				game.fx.play("nope")
				game.say(game.problem("BOWL"))
			elif chip.id == "water":
				fill_bowl(chip)
			elif !chip.ok:
				game.say(words("Kjøp litt i butikken først.", "Buy some in the shop first."))
				game.windows.tab = "food"
				close()
				game.act("shop")
			else:
				fill_bowl(chip)
		"pet":
			if chip.get("tool", "") in ["help", "teeth", "ears"] or tap and chip.get("tool", "") in ["bath", "comb", "clip", "nails", "play", "clothes", "vax"] and chip.id != "wish":
				var pet := int(key.get_slice(":", 1))
				close()
				game.salon(pet, chip.tool)
			elif tap or over_target(at):
				if !chip.ok:
					game.say(game.problem("GOODS"))
				else:
					held = chips.find(chip)
					finish_care()


func fill_bowl(chip: Dictionary) -> void:
	var from := anchor()
	var what := key
	close()
	if chip.id == "water":
		game.work_on("fill:" + what, from)
	else:
		game.work_on("fill:%s:%s" % [what, chip.id], from)
		game.fx.burst(from, Color("c98b4c"), 9)


# Food or water runs out of the hand for as long as it is held over the bowl.
func pour(dt: float) -> void:
	if kind != "bowl" or held < 0 or !away or !chips[held].ok or !over_target(finger):
		return
	var chip: Dictionary = chips[held]
	var wet: bool = chip.id == "water"
	slant = lerpf(slant, -.8, minf(1, dt * 12))
	if rub == 0.0:
		game.fx.play("pour" if wet else "crunch")
	rub += dt
	since += dt
	if since > .05:
		since = 0.0
		game.work.field.spray("water" if wet else "seed", spot3() + Vector3(0, .95, 0), 3, Color("b97b3e"))
	if rub > .9:
		held = -1
		fill_bowl(chip)


func _process(dt: float) -> void:
	if !visible:
		return
	hint_left = maxf(0, hint_left - dt)
	slant = lerpf(slant, 0.0, minf(1, dt * 7))
	pour(dt)
	if !visible:
		return
	if kind == "gather":
		queue_redraw()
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


# What it costs to be finished now. Presents and the first waits are free, and so is the last minute of a building site.
func cost_of(left: int, what: String) -> int:
	if game.free_rush() or what == "site" and int(site().get("free", 0)) == 1:
		return 0
	return Life.finish_price(left) if what == "site" else Look.rush(left)


func rushed(what: String, price: int) -> String:
	return "raise:%s:%d" % [key.substr(5), price] if what == "site" else "rush:%s:%d" % [what, price]


# Lightning with a price in diamonds. The first tap asks, the second one pays.
func rush_button(at: Vector2, left: int, what: String) -> void:
	var price := cost_of(left, what)
	var r := Rect2(at, Vector2(104, 42))
	if price == 0 and left > 0:
		# On the house: one tap, nothing to ask about.
		draw_style_box(green, r)
		image("u_bolt", r.position + Vector2(20, 19), 14)
		title(words("GRATIS", "FREE"), r.position + Vector2(35, 27), 16)
		button(r, "free|" + what)
		return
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
	if held >= 0 and away and (kind in ["sow", "reap", "gather", "wild", "deco"] or kind == "info"):
		# The tool is in the hand, so there is nothing left to choose from.
		draw_set_transform(Vector2.ZERO)
		in_hand()
		return
	reach()
	draw_style_box(paper, plate)
	var o := plate.position
	match kind:
		"sow":
			text(words("Dra frøene over bedene", "Drag seeds across the beds"), o + Vector2(0, 32), 17, Look.INK, plate.size.x, true)
			turn_page()
		"reap":
			text(words("Høst eller plant nytt", "Harvest or plant again"), o + Vector2(106, 32), 17, Look.INK, plate.size.x - 114, true)
			turn_page()
			draw_style_box(hole, Rect2(o + Vector2(14, 16), Vector2(84, plate.size.y - 34)))
		"deco":
			title(words("Løypa", "The course") if key == "course" else Lang.of(Ground.Data.CATALOG[decor()]), o + Vector2(8, 34), 19, plate.size.x - 16)
			if tools() < chips.size():
				text(words("Fløyt på:", "Whistle for:"), o + Vector2(0, 46 + R * 2 + 42), 15, Color(Look.INK, .85), plate.size.x, true)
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
	if hint_left > 0 and held < 0 and !chips.is_empty() and kind in ["post", "sow", "reap", "wild", "bowl", "guest", "pet", "info"]:
		var i := chips.find_custom(func(c): return c.ok and c.locked == 0 and !c.get("rest", false))
		if i >= 0:
			var at: Vector2 = chips[i].at
			var alpha := minf(hint_left, 1)
			draw_arc(at, R + 2, 0, TAU, 48, Color("158c83", alpha), 4, true)
			if !game.reduced:
				var u := fposmod(-hint_left, 1.5) / 1.5
				image("u_hand", at.lerp(anchor(), smoothstep(.1, .9, u)), 21, Color(Color.WHITE, alpha * sin(u * PI)))
	if shown >= 0 and shown < chips.size() and !chips[shown].has("tool") and kind in ["sow", "post", "reap"]:
		draw_tip(chips[shown])
	draw_set_transform(Vector2.ZERO)
	if held >= 0 and away:
		in_hand()


# A soft beam of light from the choices to the thing they are for, with small arrows on their way there.
func reach() -> void:
	if chips.is_empty() or held >= 0:
		return
	var to := anchor()
	var from := Vector2(clampf(to.x, plate.position.x + 40, plate.end.x - 40), clampf(to.y, plate.position.y + 34, plate.end.y - 34))
	var way := to - from
	if way.length() < 60:
		return
	var side := way.normalized().orthogonal()
	draw_colored_polygon(PackedVector2Array([from + side * 26, to + side * 58, to - side * 58, from - side * 26]), Color(1, .97, .8, .2))
	draw_circle(to, 58, Color(1, .97, .8, .2))
	var ahead := way.normalized()
	var clock := 0.5 if game.reduced else fmod(Time.get_ticks_msec() / 1100.0, 1.0)
	for i in 3:
		var u := fmod(clock + i / 3.0, 1.0)
		var p := from + way * lerpf(.3, .95, u)
		var line := PackedVector2Array([p + side * 13 - ahead * 9, p + ahead * 5, p - side * 13 - ahead * 9])
		draw_polyline(line, Color(Look.RIM, sin(u * PI) * .8), 10)
		draw_polyline(line, Color(Color("fff3b8"), sin(u * PI)), 5)


func turn_page() -> void:
	if pages() < 2:
		return
	for i in 2:
		var r := Rect2(plate.end.x - (92 if i == 0 else 50), plate.position.y - 18, 40, 36)
		draw_style_box(gold, r)
		var c := r.get_center() - Vector2(0, 2)
		var d := -1.0 if i == 0 else 1.0
		draw_polyline(PackedVector2Array([c + Vector2(-4 * d, -8), c + Vector2(5 * d, 0), c + Vector2(-4 * d, 8)]), Look.INK, 4)
		button(r, "page|%d" % int(d))


# The same picture, leaning the way the hand moves.
func tool(name: String, at: Vector2, r: float) -> void:
	draw_set_transform(at, slant)
	image(name, Vector2.ZERO, r)
	draw_set_transform(Vector2.ZERO)


# How much is left to do, as a ring around the thing.
func ring() -> void:
	var share := clampf(rub / (430.0 if kind != "bowl" else .9), 0, 1)
	if share < .02 or kind not in ["wild", "deco", "bowl"]:
		return
	var at := anchor()
	draw_arc(at, 60, 0, TAU, 48, Color(Look.RIM, .55), 13, true)
	draw_arc(at, 60, -PI / 2, -PI / 2 + TAU * share, 48, Look.GOLD, 8, true)


# What the finger carries, and how much it has gathered so far.
func in_hand() -> void:
	ring()
	var on := kind in ["post", "pet", "guest", "bowl"] and over_target(finger)
	if on:
		draw_circle(anchor(), 58, Color(1, .9, .4, .35))
	var name: String = chips[held].picture
	tool(name, finger - Vector2(0, 26), 44.0 if name in ["u_sickle", "u_saw", "u_pick", "u_loppers", "u_can", "u_shovel", "u_rake"] else 36.0 if on else 31.0)
	if !swept.is_empty():
		title("×%d" % (swept.size() * (2 if chips[held].id == "basket" else 1)), finger + Vector2(24, -34), 24)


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
		image(c.picture, at, R * .84, Color.WHITE if c.ok and !c.get("rest", false) else Color(1, 1, 1, .5))
	if kind == "pet" and c.has("tool"):
		text(Lang.at(NAMES[c.tool]), at + Vector2(-R - 6, R + 12), 13, Look.INK, R * 2 + 12, true)
	if kind in ["deco", "reap"] and c.has("tool"):
		var named := {"shake": words("Rist", "Shake"), "can": words("Vann", "Water"), "splash": words("Plask", "Splash"), "call": words("Alle", "Everybody"), "move": words("Flytt", "Move"), "cut": words("Høst", "Harvest")}
		text(named[c.tool], at + Vector2(-R - 8, R + 14), 14, Look.INK, R * 2 + 16, true)
	if c.has("who"):
		var name_: String = game.title_for(c.who)
		text(name_ if name_.length() < 11 else name_.get_slice(" ", 0), at + Vector2(-R - 4, R + 14), 13, Look.INK, R * 2 + 8, true)
		if c.here:
			image("u_check", at + Vector2(R * .62, -R * .62), 12)
		return
	if kind == "wild":
		# The price hangs on the tool.
		var r := Rect2(at + Vector2(-R + 2, 18), Vector2(R * 2 - 4, 24))
		draw_style_box(card, r)
		image("u_coin", r.position + Vector2(13, 12), 9)
		text(str(c.n), r.position + Vector2(24, 18), 15, Look.INK if c.ok else Color("b0402f"))
	elif kind == "guest":
		return
	elif !c.has("tool"):
		var tag := Rect2(at + Vector2(6, 14), Vector2(32, 21))
		draw_style_box(card, tag)
		text(str(c.n), tag.position + Vector2(0, 16), 15, Look.INK if c.n > 0 else Color("b0402f"), 32, true)


# Name, time and what it takes, with what is already in the storage.
func draw_tip(c: Dictionary) -> void:
	var g: Dictionary = Goods.GOODS[c.id]
	var needs: Dictionary = g.get("needs", {})
	var wide := maxf(218, 40 + needs.size() * 74.0)
	var high := 148.0 if !needs.is_empty() else 66.0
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
	if !needs.is_empty():
		var recipe := PackedStringArray()
		for k: String in needs:
			recipe.append("%d × %s" % [int(needs[k]), Lang.of(Goods.GOODS[k])])
		text(" + ".join(recipe), r.position + Vector2(4, 134), 14, Look.INK, wide - 8, true)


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
	title([words("Gammel stubbe", "Old stump"), words("Stor stein", "Big rock"), words("Bringebærkratt", "Bramble"), words("Veltet stokk", "Fallen log"), words("Høyt gress", "Tall grass"), words("Dødt tre", "Dead tree")][int(w[0])], o + Vector2(0, 34), 20, plate.size.x)
	text(words("Dra verktøyet frem", "Swipe the tool back"), o + Vector2(104, 60), 15, Look.INK)
	text(words("og tilbake.", "and forth."), o + Vector2(104, 78), 15, Look.INK)
	var b := Rect2(o.x + 104, o.y + 90, 112, 40)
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
	if key.begins_with("site:"):
		var j := site()
		if j.is_empty():
			close.call_deferred()
			return
		name = Lang.of(Ground.Data.CATALOG[j.k])
		picture = j.k
		from = int(j.start)
		end = int(j.end)
		what = "site"
		text(words("Under bygging", "Under construction"), o + Vector2(80, 109), 14, Color(Look.INK, .75))
	elif key.begins_with("f"):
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
	if !chips.is_empty():
		text(words("Dra kanna over bedene.", "Drag the can over the beds."), o + Vector2(96, 132), 15, Look.INK)
		text(words("Da vokser det litt fortere.", "They grow a little faster."), o + Vector2(96, 151), 15, Color(Look.INK, .75))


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
		var price := cost_of(int(j.end) - now(), "work:" + k)
		var r := Rect2(x + 62, y + 36, 78, 25)
		draw_style_box(red if sure and price else green, r)
		if price == 0:
			title(words("GRATIS", "FREE"), r.position + Vector2(8, 18), 14)
			button(r, "free|work:" + k)
		else:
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
	var choose := Rect2(o.x + 16, y - 50, plate.size.x - 180, 38)
	draw_style_box(cream, choose)
	var home := Lang.of(Ground.Data.CATALOG[c.den[0]]) if c.has("den") else words("Velg hus", "Choose home")
	image("u_home", choose.position + Vector2(22, 19), 15)
	text(home, choose.position + Vector2(40, 25), 15, Look.INK, choose.size.x - 46, true)
	button(choose, "den")
	var run := Rect2(choose.end.x + 12, y - 50, 136, 38)
	draw_style_box(green if !dozing else cream, run)
	text(words("Løp løypa", "Run course") if !dozing else words("Vekk", "Wake up"), run.position + Vector2(0, 25), 16, Look.INK, 136, true)
	button(run, "do|wake:%d" % id if dozing else "run")
	var wide := (plate.size.x - 44) / 2 if !cozy else (plate.size.x - 56) / 3
	if cozy:
		var third := Rect2(o.x + 40 + wide * 2, y, wide, 38)
		draw_style_box(green, third)
		text(words("Bre over", "Tuck in"), third.position + Vector2(0, 24), 16, Look.INK, wide, true)
		button(third, "do|tuck:%d" % id)
	var left_ := Rect2(o.x + 16, y, wide, 38)
	draw_style_box(gold if game.waiting(c) else cream, left_)
	var rest: String = Look.clock(int(c.until) - now(), game.en) if game.settling(c) else ""
	text(words("Lek sammen", "Play together") if c.has("mine") else (words("Historien", "Story") if cozy else words("Følg historien", "Follow the story")) if rest == "" else words("Blir kjent • %s", "Settling • %s") % rest, left_.position + Vector2(0, 24), 16, Look.INK, wide, true)
	button(left_, ("act|together:%d" if c.has("mine") else "act|open:%d") % id)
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
	var got := Farm.have(game.s, k)
	text("%d/%d" % [got, n], Vector2(plate.end.x - 92, o.y + 110), 16, Color("3f8a2f") if got >= n else Color("c23b2a"), 72, true)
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
