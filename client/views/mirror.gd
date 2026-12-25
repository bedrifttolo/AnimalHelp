extends RefCounted
# The dressing room: a living figure to the left and everything there is to choose from to the right, sorted as fashion,
# what the player already has, and the body and the face. Anything may be tried on; what is not owned yet is paid for
# before it can be kept.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Hero = preload("res://views/hero.gd")
const Robe = preload("res://domain/robe_data.gd")
const Life = preload("res://domain/life.gd")
const Kit = preload("res://views/village_kit.gd")
const PAGES = [
	["fashion", "o_date", "Mote", "Fashion"], ["mine", "r_nhoodie", "Klesskap", "Wardrobe"], ["avatar", "m_woman", "Avatar", "Avatar"]
]
const CLOTHES = [
	["outfit", "o_casual", "Antrekk", "Outfits"], ["top", "r_tee", "Overdeler", "Tops"], ["dress", "r_sundress_daisy", "Kjoler og drakter", "Dresses and suits"], ["over", "r_denim", "Jakker", "Jackets"],
	["low", "r_jeans", "Bukser og skjørt", "Bottoms"], ["shoe", "r_sneaker", "Sko", "Shoes"], ["sock", "r_sock", "Sokker", "Socks"], ["hat", "r_cap", "Hodet", "Hats"], ["face", "r_ground_clear", "Briller", "Glasses"],
	["drop", "r_ebighoop", "Øredobber", "Earrings"], ["neck", "r_nscarf", "Hals", "Neck"], ["wrist", "r_wmittens", "Hender", "Hands"], ["extra", "r_bag", "Tilbehør", "Extras"], ["back", "r_bbackpack", "Rygg", "Back"],
	["paint", "r_pcat", "Ansiktsmaling", "Face paint"]
]
const BODY = [
	["figure", "m_figure", "Kropp", "Body"], ["skin", "m_skin", "Hud", "Skin"], ["hair", "r_bob", "Hår", "Hair"], ["dye", "r_d1", "Hårfarger", "Hair dye"], ["beard", "r_beard", "Skjegg", "Beard"],
	["shape", "m_shape", "Ansikt", "Face"], ["eye", "m_eye", "Øyne", "Eyes"], ["brow", "m_brow", "Bryn", "Brows"], ["nose", "m_nose", "Nese", "Nose"], ["mouth", "m_mouth", "Munn", "Mouth"], ["ear", "m_ear", "Ører", "Ears"],
	["makeup", "m_makeup", "Sminke", "Make-up"], ["detail", "m_detail", "Særpreg", "Details"]
]
# Where, what the group is called, and the models in it.
const GROUPS = [
	["top", "T-skjorter", "T-shirts", "tee loosetee longsleeve raglan vneck polo tank vest henley"],
	["top", "Skjorter", "Shirts", "shirt blouse camp puff wrap kimono peplum tunic ruffle"],
	["top", "Gensere", "Sweaters", "sweater vsweater hoodie sweatshirt turtle knitvest cowl fleece"],
	["top", "Sport", "Sport", "jersey basket scrubs"],
	["dress", "Kjoler", "Dresses", "teedress sundress skater shirtdress pinafore sweaterdress maxi robe"],
	["dress", "Fest", "Party", "gown princess tutudress bunad partydress"],
	["dress", "Heldrakter", "One-pieces", "jumpsuit boiler playsuit onesie skisuit"],
	["low", "Bukser", "Trousers", "straight wide ripped dungaree slim flared cargo rolled balloon culottes sidestripe chaps joggers sweats leggings"],
	["low", "Kortbukser", "Shorts", "shorts longshorts bike dungshorts sportshorts"],
	["low", "Skjørt", "Skirts", "aline longskirt pleated midi mini tutu pencil tiered wrapskirt dungdress denimskirt bubble highlow"],
	["hair", "Kort", "Short", "crop short spiky buzz fade hightop curlytop quiff pompadour slick sidepart fringeup anime bowl caesar mohawk fauxhawk pixie balding undercut french shortafro shortlocs"],
	["hair", "Halvlangt", "Medium", "bob bobfringe aline wavybob chinfringe shag flip mullet wolf emo curlybob ringlets"],
	["hair", "Langt", "Long", "long wavy sleek longfringe hime curtain mermaid sidewave layered halfup"],
	["hair", "Satt opp", "Tied up", "bun tail pigtails halfbun messybun lowbun topknot spacebuns hightail lowtail sidetail bubbletail highpigs curlytail afropuff afropuffs boxbun"],
	["hair", "Fletter", "Braids", "braids braid sidebraid crownbraid frenchbraids cornrows boxbraids boxbun locs shortlocs bantu"],
	["hair", "Krøller", "Curls", "curly afro curlytop curlybob ringlets shortafro bigafro afropuffs afropuff curlytail finger bantu"],
	["shoe", "Joggesko", "Trainers", "sneaker hightop runner skate football lightup slipon platform rollers"],
	["shoe", "Støvler", "Boots", "hiking ankleboot rubber combat cowboy furboot snowboot kneeboot"],
	["shoe", "Pensko", "Smart", "loafer ballet maryjane platform"],
	["shoe", "Lette", "Light", "sandal slipper bunnyslipper pawslipper clog flipflop barefoot"],
	["hat", "Luer og caps", "Caps", "cap capback trucker bobble beanie slouch catbeanie paws_beanie beret bucket headscarf aviatorcap ushanka turban durag"],
	["hat", "Hatter", "Hats", "sunhat safari captain fedora cowboyhat panama boater bowler fisher detective tophat2 straw"],
	["hat", "Pynt", "Pretty", "flowercrown2 crown2 laurel2 headband sweatband bandana bowband knotband pearlband leafcrown berrywreath tiara princesscrown starcrown feather hairbow veil visor halo headphones earmuffs"],
	["hat", "Dyr", "Animals", "bunnyears2 catears bearears foxears mouseears froghat duckhat catbeanie sheephorns unicorn antennae antlers"],
	["over", "Jakker", "Jackets", "denim bomber puffer rain biker fleece varsity track openhoodie parka"],
	["over", "Kåper og blazere", "Coats", "blazer coat labcoat longcardigan tail poncho cardigan parka"],
	["over", "Vester", "Waistcoats", "puffvest denimvest waistcoat"]
]
# What a man or a woman starts with. Only what the player has not chosen is changed, and everybody may wear everything.
const HERS = {"hair": "r_long", "brow": 0, "lash": 1, "blush": 1, "shape": 0}
const HIS = {"hair": "r_short", "brow": 3, "lash": 0, "blush": 0, "shape": 3}
const NEEDED = ["top", "low", "shoe"]
const CLOTHING = ["top", "over", "low", "shoe", "sock", "hat", "face", "drop", "neck", "wrist", "extra", "back"]
# A close look at the part that is being chosen: from, to, turn of the head, sideways.
const CLOSE = {"eye": [1.275, 1.525, 0.0, 0.0], "brow": [1.31, 1.56, 0.0, 0.0], "nose": [1.21, 1.48, .5, .02], "mouth": [1.16, 1.37, 0.0, 0.0], "ear": [1.24, 1.52, 1.05, -.02], "liner": [1.275, 1.525, 0.0, 0.0], "lash": [1.275, 1.525, 0.0, 0.0]}
const WIDE := 746.0
const HIGH := 522.0
var w: Node
var game: Node
var page := "fashion"
var tab := "outfit"
var group := ""
var draft: Dictionary = {}
var past: Array = []
var ahead: Array = []
var hero: Node3D
var view: SubViewport
var camera: Camera3D
var turn := .25
var grid: Control
var foot: HBoxContainer
var colors: VBoxContainer
var row: HBoxContainer
var top_row: HBoxContainer
var chips: HBoxContainer
var steps: Array = []
var scrolls: Dictionary = {}
# The cards of a long list are made a few at a time, and only as far down as somebody has looked.
var waiting: Array = []
var cards: GridContainer
var push: ScrollContainer
# Small pictures of faces: every shape on the player's own face.
var studio: SubViewport
var model: Node3D
var lens: Camera3D
var faces: Dictionary = {}
var drawing := false
var queue: Array = []


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func owned(k: String) -> bool:
	return k == "" or int(Robe.ALL[k].price) + int(Robe.ALL[k].gems) == 0 or game.s.get("robe", {}).has(k)


func within(k: String) -> bool:
	return owned(k) or game.current_level() >= int(Robe.ALL[k].level)


# Pieces that are tried on but not owned yet.
func missing() -> Array:
	var out: Array = []
	for slot: String in Robe.START:
		if Robe.START[slot] is String and !owned(draft[slot]):
			out.append(draft[slot])
	return out


func open() -> void:
	draft = Hero.whole(game.s.get("me", {}))
	past = []
	ahead = []
	if !game.s.has("me"):
		# The very first question is who you are.
		page = "avatar"
		tab = "figure"
		draft.merge(HERS, true)


func text() -> String:
	return "me:" + ".".join(Robe.START.keys().map(func(k): return str(draft[k])))


func show() -> float:
	if draft.is_empty():
		open()
	w.board_title(words("Dette er meg", "This is me"))
	var h: HBoxContainer = w.line(w.body, 14)
	h.alignment = BoxContainer.ALIGNMENT_BEGIN
	figure(h)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(WIDE, HIGH)
	right.add_theme_constant_override("separation", 7)
	h.add_child(right)
	top_row = w.line(right, 7)
	top_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row = w.line(right, 3)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	chips = w.line(right, 6)
	chips.alignment = BoxContainer.ALIGNMENT_BEGIN
	grid = VBoxContainer.new()
	grid.custom_minimum_size = Vector2(WIDE, 0)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(grid)
	colors = VBoxContainer.new()
	colors.add_theme_constant_override("separation", 5)
	right.add_child(colors)
	foot = w.line(right, 10)
	fill()
	return 0


# ------------------------------------------------------------------ the figure
func figure(parent: Node) -> void:
	var left := PanelContainer.new()
	left.custom_minimum_size = Vector2(296, HIGH)
	var back := Look.plate(Color("cfe6ea"), 20, 0, 0)
	left.add_theme_stylebox_override("panel", back)
	parent.add_child(left)
	var inside := Control.new()
	left.add_child(inside)
	var glass := TextureRect.new()
	inside.add_child(glass)
	glass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glass.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	glass.mouse_filter = Control.MOUSE_FILTER_STOP
	glass.gui_input.connect(spin)
	stage()
	glass.texture = view.get_texture()
	var name_ := HBoxContainer.new()
	name_.add_theme_constant_override("separation", 6)
	inside.add_child(name_)
	name_.position = Vector2(10, 8)
	if game.s.get("nation", "") != "":
		Look.picture(name_, game.s.nation, 30)
	var l := Look.words(name_, game.s.user if game.s.get("user", "") != "" else words("Velg navn", "Choose a name"), 17)
	Look.shrink(l, 150)
	var pen := Look.round_button(inside, "u_name", "", 42, Look.CREAM)
	pen.position = Vector2(246, 6)
	pen.tooltip_text = words("Velg navn", "Choose a name")
	pen.pressed.connect(func(): game.act("name"))
	steps = []
	for t: Array in [["back", 1.0, 10.0], ["again", -1.0, 62.0]]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(46, 44)
		b.draw.connect(arrow.bind(b, t[1]))
		Look.dress(b, Look.CREAM, 16, 4, 2)
		inside.add_child(b)
		b.position = Vector2(t[2], HIGH - 56)
		b.pressed.connect(func(): undo(t[0] == "back"))
		b.tooltip_text = words("Angre", "Undo") if t[0] == "back" else words("Gjør om", "Redo")
		steps.append(b)
	var mood := Look.round_button(inside, "u_heart", "", 46, Look.CREAM)
	mood.position = Vector2(240, HIGH - 57)
	mood.tooltip_text = words("Vis en bevegelse", "Show a move")
	mood.pressed.connect(func():
		game.fx.play("pop")
		hero.play(["dance", "spin", "love", "laugh", "clap", "bow", "stretch", "point"].filter(func(a): return Hero.ACTS.has(a)).pick_random())
	)


# A bent arrow: back for undo, and the other way round for redo.
func arrow(b: Button, way: float) -> void:
	var at := Vector2(23, 21)
	var ring := PackedVector2Array()
	for i in 15:
		var a := lerpf(-PI * .95, PI * .32, i / 14.0)
		ring.append(at + Vector2(cos(a) * way, sin(a)) * 8.5)
	b.draw_polyline(ring, Look.INK, 3.2, true)
	var tip := ring[0]
	b.draw_colored_polygon(PackedVector2Array([tip + Vector2(-6.5 * way, -1), tip + Vector2(5.5 * way, -1), tip + Vector2(-.8 * way, 7.5)]), Look.INK)


func stage() -> void:
	if is_instance_valid(view):
		hero.dress(draft)
		return
	view = SubViewport.new()
	game.add_child(view)
	view.size = Vector2i(592, 1044)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	camera = Camera3D.new()
	view.add_child(camera)
	var sun: DirectionalLight3D = Kit.light(view, camera)
	sun.rotation_degrees = Vector3(-38, -32, 0)
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	camera.fov = 18
	camera.position = Vector3(0, .90, 6.9)
	hero = Hero.new()
	view.add_child(hero)
	hero.dress(draft)
	hero.reduced = game.reduced
	hero.rotation.y = turn


# Close to the face when the face is chosen, and all of the figure otherwise.
func look_at_tab() -> void:
	if !is_instance_valid(camera):
		return
	var near: bool = tab in ["skin", "hair", "dye", "beard", "shape", "eye", "brow", "nose", "mouth", "ear", "makeup", "detail", "face", "drop", "paint", "hat"]
	var by: float = Hero.Face.TALL[int(draft.tall)]
	var at := Vector3(0, 1.345 * by, 2.95) if near else Vector3(0, .90, 6.9)
	if tab == "shoe" or tab == "sock":
		at = Vector3(0, .34, 3.4)
	if camera.position.is_equal_approx(at):
		return
	if game.reduced:
		camera.position = at
		return
	view.create_tween().tween_property(camera, "position", at, .45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func spin(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask or e is InputEventScreenDrag:
		turn += e.relative.x * .012
		hero.rotation.y = turn


# ------------------------------------------------------------------ choosing
func remember() -> void:
	past.append(draft.duplicate())
	if past.size() > 60:
		past.pop_front()
	ahead = []


func undo(back: bool) -> void:
	var from := past if back else ahead
	if from.is_empty():
		game.fx.play("nope")
		return
	(ahead if back else past).append(draft.duplicate())
	draft = from.pop_back()
	game.fx.play("pop")
	hero.dress(draft)
	fill.call_deferred()


func slot_of(tab_: String) -> String:
	return "top" if tab_ == "dress" else tab_


func is_dress(k: String) -> bool:
	return k != "" and Robe.SHAPES.get(Robe.ALL[k].look.s, {}).get("dress", false)


func choose(key: String, value: Variant) -> void:
	remember()
	if value is String and value != "" and value == draft[key] and key not in NEEDED + ["hair"]:
		value = ""
	draft[key] = value
	if value is String:
		if value != "" and Hero.SLOTS.has(key):
			var its: Dictionary = Robe.ALL[value].look
			for i in 2:
				if Hero.SLOTS[key][i] != "":
					draft[Hero.SLOTS[key][i]] = int(its.get(["a", "b"][i], 0))
		var kept := Hero.whole(game.s.get("me", {}))
		if key == "low" and is_dress(draft.top):
			# Trousers are not seen under a dress, so an ordinary top comes back.
			draft.top = kept.top if !is_dress(kept.top) else String(Robe.START.top)
			draft.top1 = kept.top1
			draft.top2 = kept.top2
		if key == "top" and is_dress(value) and !owned(draft.low):
			draft.low = kept.low
		hero.nod = .5
		hero.admire = 1.4
	game.fx.play("pop")
	hero.dress(draft)
	fill.call_deferred()


func outfit(k: String) -> void:
	remember()
	for slot: String in CLOTHING:
		if slot not in NEEDED:
			draft[slot] = ""
	draft.merge(Robe.OUTFITS[k].look, true)
	var kept := Hero.whole(game.s.get("me", {}))
	if is_dress(draft.top) and !owned(draft.low):
		draft.low = kept.low
	hero.admire = 1.4
	game.fx.play("pop")
	hero.dress(draft)
	fill.call_deferred()


func wears(k: String) -> bool:
	var o: Dictionary = Robe.OUTFITS[k].look
	return CLOTHING.all(func(slot): return draft[slot] == o.get(slot, "") or slot == "low" and !o.has("low"))


# Man or woman. What the player has picked by hand stays.
func sex(v: int) -> void:
	if int(draft.man) == v:
		return
	remember()
	var was: Dictionary = HIS if int(draft.man) == 1 else HERS
	var next: Dictionary = HIS if v == 1 else HERS
	for k: String in next:
		if draft[k] == was[k] or draft[k] is String and draft[k] == String(Robe.START.hair):
			draft[k] = next[k]
	draft.man = v
	game.fx.play("pop")
	hero.dress(draft)
	hero.admire = 1.4
	fill.call_deferred()


func take_off(slot: String) -> void:
	choose(slot, Hero.whole(game.s.get("me", {}))[slot])


# ------------------------------------------------------------------ the page
func go(page_: String, tab_ := "") -> void:
	page = page_
	var list: Array = BODY if page == "avatar" else CLOTHES
	tab = tab_ if tab_ != "" else tab if list.any(func(t): return t[0] == tab) else String(list[0][0])
	group = ""


func fill() -> void:
	if !is_instance_valid(grid):
		return
	if push != null and is_instance_valid(push) and push.has_meta("id"):
		scrolls[push.get_meta("id")] = push.scroll_vertical
	waiting = []
	queue = []
	for box: Node in [top_row, row, chips, grid, colors, foot]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	if tab in BODY.map(func(t): return t[0]):
		page = "avatar"
	elif page == "avatar":
		page = "fashion"
	head()
	look_at_tab()
	for t: Array in BODY if page == "avatar" else CLOTHES:
		var size := 46.5 if page != "avatar" else 54.0
		var b := Button.new()
		b.custom_minimum_size = Vector2(size, 50)
		Look.dress(b, Look.GOLD if t[0] == tab else Look.CREAM, 14, 2, 2)
		row.add_child(b)
		var p := Look.picture(b, t[1], 40)
		p.position = Vector2(size / 2 - 20, 2)
		b.tooltip_text = Lang.at(t, 2)
		b.pressed.connect(func(): tab = t[0]; group = ""; game.fx.play("pop"); fill.call_deferred())
	var title := Look.words(chips, title_of(), 18)
	title.custom_minimum_size.y = 32
	match tab:
		"outfit":
			outfits()
		"figure":
			bodies()
		"skin":
			tones()
		"shape", "nose", "ear", "eye", "brow", "mouth", "makeup", "detail":
			features()
		_:
			pieces()
	last()


func title_of() -> String:
	for t: Array in CLOTHES + BODY:
		if t[0] == tab:
			return Lang.at(t, 2)
	return ""


func plain(parent: Node, name: String, color: Color, what: Callable, high := 46.0) -> Button:
	var b := Button.new()
	b.text = name
	b.custom_minimum_size = Vector2(0, high)
	b.add_theme_font_size_override("font_size", Look.px(18 if high > 40 else 15))
	Look.dress(b, color, 16 if high > 40 else 13, 16 if high > 40 else 11, 3 if high > 40 else 0)
	b.pressed.connect(what)
	parent.add_child(b)
	return b


func head() -> void:
	for t: Array in PAGES:
		var b := plain(top_row, Lang.at(t, 2), Look.GOLD if t[0] == page else Look.CREAM, func(): go(t[0]); game.fx.play("pop"); fill.call_deferred())
		b.custom_minimum_size.x = 148
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(gap)
	for t: Array in [["u_coin", game.s.coins], ["u_gem", game.s.gems]]:
		Look.picture(top_row, t[0], 26)
		Look.words(top_row, str(int(t[1])), 17)
	var save: Button = w.button(top_row, words("Lagre", "Save"), "do:" + text(), Look.GREEN if missing().is_empty() else Look.STONE, "u_check")
	save.custom_minimum_size = Vector2(128, 46)
	if !missing().is_empty():
		save.set_meta("lack", "UNPAID")


# ------------------------------------------------------------------ cards
func columns(n: int, high := 0.0) -> void:
	push = ScrollContainer.new()
	push.size_flags_vertical = Control.SIZE_EXPAND_FILL
	push.custom_minimum_size = Vector2(WIDE, high)
	push.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	push.scroll_deadzone = 12
	push.set_meta("id", page + tab + group)
	grid.add_child(push)
	cards = GridContainer.new()
	cards.columns = n
	cards.add_theme_constant_override("h_separation", 7)
	cards.add_theme_constant_override("v_separation", 7)
	cards.mouse_filter = Control.MOUSE_FILTER_PASS
	push.add_child(cards)


func card(size: Vector2, on: bool, open_: bool, feast: bool, what: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = size
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.clip_contents = true
	var tint := Color("fff0cf") if feast else Color("fffdf8") if open_ else Color("ece4d2")
	for state in ["normal", "hover", "pressed", "focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color = tint
		s.set_corner_radius_all(16)
		s.set_border_width_all(4 if on else 2)
		s.border_color = Look.TEAL if on else Color(Look.RIM, .28)
		b.add_theme_stylebox_override(state, s)
	b.pressed.connect(what)
	return b


# What it costs, where a card shows it: at the bottom, small.
func tag(b: Button, k: String) -> void:
	var it: Dictionary = Robe.ALL[k]
	var size := b.custom_minimum_size
	if owned(k):
		return
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 3)
	b.add_child(h)
	h.position = Vector2(0, size.y - 28)
	h.size = Vector2(size.x, 24)
	if !within(k):
		Look.picture(h, "u_lock", 18)
		Look.words(h, words("Nivå %d", "Level %d") % int(it.level), 14)
	else:
		# Premium pieces cost diamonds. The rest are paid with coins or diamonds, and both prices are on the card.
		Look.picture(h, "u_gem" if int(it.gems) else "u_coin", 19 if int(it.gems) else 16)
		Look.words(h, str(int(it.gems) if int(it.gems) else int(it.price)), 15 if int(it.gems) else 13)
		if !int(it.gems):
			Look.picture(h, "u_gem", 16)
			Look.words(h, str(Life.in_gems(int(it.price))), 13)


func piece_card(k: String) -> void:
	var size := Vector2(116, 132)
	var slot := slot_of(tab)
	if k == "":
		var none := card(size, draft[slot] == "", true, false, func(): if draft[slot] != "": choose(slot, ""))
		var x := Look.picture(none, "u_cross", 40)
		x.position = Vector2(38, 34)
		x.modulate.a = .55
		var l := Look.words(none, words("Ingen", "None"), 15)
		l.size = Vector2(size.x, 24)
		l.position = Vector2(0, size.y - 30)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cards.add_child(none)
		return
	var it: Dictionary = Robe.ALL[k]
	var open_ := within(k)
	var b := card(size, draft[slot] == k, open_, it.feast != "", func(): if open_: choose(slot, k) else: too_early(k))
	b.tooltip_text = Lang.of(it)
	var p := Look.picture(b, k, 106)
	p.position = Vector2(5, 3 if !owned(k) else 12)
	if !open_:
		p.modulate = Color(.80, .78, .74, .75)
	tag(b, k)
	cards.add_child(b)


func too_early(k: String) -> void:
	game.fx.play("nope")
	game.say(words("Dette åpner på nivå %d.", "This opens at level %d.") % int(Robe.ALL[k].level))


func in_season(k: String) -> bool:
	return Robe.ALL[k].feast in ["", game.s.get("feast", "")] or owned(k)


func pieces() -> void:
	var slot := slot_of(tab)
	var feast: String = game.s.get("feast", "")
	var names: Array = [["", words("Alle", "All")]]
	for g: Array in GROUPS:
		if g[0] == tab:
			names.append([g[3], Lang.at(g, 1)])
	if names.size() > 1:
		for n: Array in names:
			plain(chips, n[1], Look.TEAL if n[0] == group else Look.CREAM, func(): group = n[0]; game.fx.play("pop"); fill.call_deferred(), 32)
	var shapes := group.split(" ", false)
	var all: Array = Robe.ALL.keys().filter(func(k):
		var it: Dictionary = Robe.ALL[k]
		return it.slot == slot and (tab != "dress" and tab != "top" or is_dress(k) == (tab == "dress")) and in_season(k) and (page != "mine" or owned(k)) and (group == "" or it.look.s in shapes)
	)
	var at := {}
	for i in all.size():
		var it: Dictionary = Robe.ALL[all[i]]
		at[all[i]] = (0 if it.feast != "" and it.feast == feast else 100000) + (int(it.level) * 1000 if !within(all[i]) else 0) + i
	all.sort_custom(func(a, b): return at[a] < at[b])
	if slot not in NEEDED and slot != "hair":
		all.push_front("")
	columns(6)
	if all.is_empty():
		Look.words(grid, words("Her er det tomt ennå. Se under Mote.", "Nothing here yet. Look under Fashion."), 18)
	waiting = all.map(func(k): return piece_card.bind(k))
	pour()
	if tab == "hair" or tab == "beard" or tab == "dye":
		var key: String = {"hair": "tint", "beard": "beard1", "dye": "dye1"}[tab]
		if tab == "beard":
			swatches("", Robe.HAIRS, key, true)
		else:
			swatches("", Robe.HAIRS, key)
	elif draft[slot] != "" and Hero.SLOTS.has(slot) and (slot != "top" or is_dress(draft.top) == (tab == "dress")):
		var keys: Array = Hero.SLOTS[slot]
		var n := int(Robe.ALL[draft[slot]].look.get("n", 0))
		if n & 1:
			swatches("", Robe.CLOTH, keys[0])
		if n & 2 and keys[1] != "":
			swatches("", Robe.CLOTH, keys[1])


# Cards come eighteen at a time, and only as far as the list has been pulled.
func pour() -> void:
	var list := cards
	var from := push
	var back: int = scrolls.get(from.get_meta("id"), 0)
	var first := true
	while is_instance_valid(list) and list.is_inside_tree() and list == cards and !waiting.is_empty():
		var bottom := list.get_combined_minimum_size().y
		if first or bottom < maxf(from.scroll_vertical, back) + from.size.y + 560:
			for i in mini(18, waiting.size()):
				(waiting.pop_front() as Callable).call()
			if back > 0 and list.get_combined_minimum_size().y > back + from.size.y:
				from.set_deferred("scroll_vertical", back)
				back = 0
			if first:
				first = false
				continue
		await game.get_tree().process_frame
	if back > 0 and is_instance_valid(from):
		from.set_deferred("scroll_vertical", back)


func outfits() -> void:
	columns(6)
	var all: Array = Robe.OUTFITS.keys().filter(func(k):
		var parts: Array = CLOTHING.map(func(slot): return Robe.OUTFITS[k].look.get(slot, "")).filter(func(p): return p != "")
		return parts.all(in_season) and (page != "mine" or parts.all(owned))
	)
	# Those drawn for the player's own figure come first. Everybody may wear all of them.
	var mine: int = int(draft.man)
	all = all.filter(func(k): return int(Robe.OUTFITS[k].man) == mine) + all.filter(func(k): return int(Robe.OUTFITS[k].man) != mine)
	all = all.filter(func(k): return outfit_level(k) == 0) + all.filter(func(k): return outfit_level(k) > 0)
	if all.is_empty():
		Look.words(grid, words("Her er det tomt ennå. Se under Mote.", "Nothing here yet. Look under Fashion."), 18)
	waiting = all.map(func(k): return outfit_card.bind(k))
	pour()


# The highest level any part of it still waits for.
func outfit_level(k: String) -> int:
	var need := 0
	for slot: String in CLOTHING:
		var p: String = Robe.OUTFITS[k].look.get(slot, "")
		if p != "" and !within(p):
			need = maxi(need, int(Robe.ALL[p].level))
	return need


func outfit_card(k: String) -> void:
	var o: Dictionary = Robe.OUTFITS[k]
	var need := outfit_level(k)
	var size := Vector2(116, 196)
	var b := card(size, wears(k), need == 0, false, func():
		if need == 0:
			outfit(k)
		else:
			game.fx.play("nope")
			game.say(words("Dette åpner på nivå %d.", "This opens at level %d.") % need)
	)
	b.tooltip_text = Lang.of(o)
	var p := Look.picture(b, "o_" + k, 108)
	p.size = Vector2(108, 151)
	p.position = Vector2(4, 4)
	if need > 0:
		p.modulate = Color(.80, .78, .74, .75)
	var l := Look.words(b, Lang.of(o), 14)
	l.position = Vector2(3, size.y - 44)
	l.size = Vector2(size.x - 6, 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Look.shrink(l, size.x - 10)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 3)
	b.add_child(h)
	h.position = Vector2(0, size.y - 26)
	h.size = Vector2(size.x, 22)
	var sum := cost(CLOTHING.map(func(slot): return o.look.get(slot, "")).filter(func(q): return !owned(q)))
	if need > 0:
		Look.picture(h, "u_lock", 17)
		Look.words(h, words("Nivå %d", "Level %d") % need, 13)
	else:
		for t: Array in [["u_coin", sum.x], ["u_gem", sum.y]]:
			if t[1] > 0:
				Look.picture(h, t[0], 17)
				Look.words(h, str(t[1]), 13)
	cards.add_child(b)


func cost(list: Array) -> Vector2i:
	var sum := Vector2i.ZERO
	for k: String in list:
		if int(Robe.ALL[k].gems):
			sum.y += int(Robe.ALL[k].gems)
		else:
			sum.x += int(Robe.ALL[k].price)
	return sum


# ------------------------------------------------------------------ the body and the face
func bodies() -> void:
	var h: HBoxContainer = w.line(grid, 12)
	h.alignment = BoxContainer.ALIGNMENT_BEGIN
	for t: Array in [[0, "m_woman", words("Dame", "Woman")], [1, "m_man", words("Mann", "Man")]]:
		var b := card(Vector2(160, 176), int(draft.man) == t[0], true, false, func(): sex(t[0]))
		var p := Look.picture(b, t[1], 146)
		p.position = Vector2(7, 2)
		var l := Look.words(b, t[2], 18)
		l.position = Vector2(0, 148)
		l.size = Vector2(160, 24)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_child(b)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 8)
	h.add_child(side)
	stepper(side, words("Høyde", "Height"), "tall")
	stepper(side, words("Alder", "Age"), "age")
	Look.words(side, words("Alle klær og frisyrer passer alle.", "All clothes and hairstyles fit everybody."), 15, Color(Look.INK, .75))
	Look.words(grid, words("Kroppsbygning", "Build"), 17)
	options("build", 6, 6, Vector2(116, 146))


func stepper(parent: Node, name: String, key: String) -> void:
	var h: HBoxContainer = w.line(parent, 6)
	h.alignment = BoxContainer.ALIGNMENT_BEGIN
	var l := Look.words(h, name, 16)
	l.custom_minimum_size.x = 104
	for i in int(Robe.MOST[key]):
		var b := plain(h, "", Look.TEAL if int(draft[key]) == i else Look.CREAM, func(): choose(key, i), 34)
		b.custom_minimum_size = Vector2(40, 34)
		var dot := Panel.new()
		var s := StyleBoxFlat.new()
		s.bg_color = Color.WHITE if int(draft[key]) == i else Look.INK
		s.set_corner_radius_all(12)
		dot.add_theme_stylebox_override("panel", s)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var r := 7.0 + i * 3.0
		dot.size = Vector2(r, r)
		dot.position = Vector2(20 - r / 2, 15 - r / 2)
		b.add_child(dot)


func tones() -> void:
	columns(6)
	# From the lightest to the darkest, however many there are.
	var row: Array = range(Robe.SKIN.size())
	row.sort_custom(func(a: int, b: int) -> bool: return Color(Robe.SKIN[a]).get_luminance() > Color(Robe.SKIN[b]).get_luminance())
	for order: int in row:
		var b := card(Vector2(116, 76), int(draft.skin) == order, true, false, func(): choose("skin", order))
		for state in ["normal", "hover", "pressed", "focus"]:
			b.get_theme_stylebox(state).bg_color = Color(Robe.SKIN[order])
		cards.add_child(b)


func features() -> void:
	match tab:
		"shape":
			options("shape", 12, 6, Vector2(116, 128))
		"nose":
			options("nose", 12, 6, Vector2(116, 128))
		"ear":
			options("ear", 6, 6, Vector2(116, 128))
		"eye":
			options("eye", 12, 6, Vector2(116, 92), 196)
			var h: HBoxContainer = w.line(grid, 22)
			h.alignment = BoxContainer.ALIGNMENT_BEGIN
			stepper(h, words("Størrelse", "Size"), "eyesize")
			stepper(h, words("Avstand", "Distance"), "eyegap")
			var g: HBoxContainer = w.line(grid, 22)
			g.alignment = BoxContainer.ALIGNMENT_BEGIN
			stepper(g, words("Skråstilling", "Tilt"), "eyetilt")
			stepper(g, words("Pupill", "Pupil"), "pupil")
			swatches("", Robe.EYES, "eyes")
			swatches(words("To farger", "Two colours"), Robe.EYES, "eyes2", true)
		"brow":
			options("brow", 12, 6, Vector2(116, 92), 196)
			stepper(grid, words("Høyde", "Height"), "browup")
			swatches("", Robe.HAIRS, "brow1", true)
		"mouth":
			options("mouth", 12, 6, Vector2(116, 92), 196)
			swatches(words("Leppestift", "Lipstick"), Robe.LIPS, "lips", true)
		"makeup":
			Look.words(grid, words("Vipper og eyeliner", "Lashes and eyeliner"), 17)
			var h: HBoxContainer = w.line(grid, 7)
			h.alignment = BoxContainer.ALIGNMENT_BEGIN
			for i in 4:
				option(h, "lash", i, Vector2(116, 92))
			for i in 3:
				option(h, "liner", i, Vector2(116, 92))
			stepper(grid, words("Rouge", "Blush"), "blush")
			swatches(words("Øyenskygge", "Eye shadow"), Robe.SHADES, "shade", true)
			swatches(words("Leppestift", "Lipstick"), Robe.LIPS, "lips", true)
		"detail":
			Look.words(grid, words("Fregner og føflekker", "Freckles and moles"), 17)
			var h: HBoxContainer = w.line(grid, 7)
			h.alignment = BoxContainer.ALIGNMENT_BEGIN
			for i in 2:
				option(h, "freckles", i, Vector2(116, 128))
			for i in 4:
				option(h, "mole", i, Vector2(116, 128))
			stepper(grid, words("Alder", "Age"), "age")
	draw_faces()


func options(key: String, n: int, wide: int, size: Vector2, high := 0.0) -> void:
	columns(wide, high)
	if high > 0:
		push.size_flags_vertical = Control.SIZE_FILL
	for i in n:
		option(cards, key, i, size)
	if key == "build":
		draw_faces()


# One choice, shown on the player's own face or body.
func option(parent: Node, key: String, i: int, size: Vector2) -> void:
	var b := card(size, int(draft[key]) == i, true, false, func(): if int(draft[key]) != i: choose(key, i))
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(t)
	t.position = Vector2(4, 4)
	t.size = size - Vector2(8, 8)
	parent.add_child(b)
	var same := draft.duplicate()
	for slot: String in CLOTHING + ["paint"]:
		same[slot] = ""
	if key in ["eye", "brow", "lash", "liner"]:
		same.hair = ""
	same[key] = i
	for k: String in same.keys():
		if same[k] is int and (k.left(-1) in Hero.SLOTS or k == "tall"):
			same.erase(k)
	if key == "build":
		same.merge({"top": "r_tee", "low": "r_slim", "top1": 18, "top2": 18, "low1": 50}, true)
	var id := "%s %s" % [key, JSON.stringify(same)]
	if faces.has(id):
		t.texture = faces[id]
	else:
		queue.append([t, id, key, same])


# Draws them one after the other in a small room of their own, and keeps the pictures.
func draw_faces() -> void:
	if drawing or DisplayServer.get_name() == "headless":
		return
	drawing = true
	if !is_instance_valid(studio):
		studio = SubViewport.new()
		studio.size = Vector2i(224, 224)
		studio.own_world_3d = true
		studio.transparent_bg = true
		studio.msaa_3d = Viewport.MSAA_4X
		studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		game.add_child(studio)
		lens = Camera3D.new()
		lens.projection = Camera3D.PROJECTION_ORTHOGONAL
		studio.add_child(lens)
		var sun: DirectionalLight3D = Kit.light(studio, lens)
		sun.rotation_degrees = Vector3(-38, -32, 0)
		lens.environment.background_mode = Environment.BG_CLEAR_COLOR
		model = Hero.new()
		studio.add_child(model)
		model.lively = false
		model.reduced = true
	studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	while !queue.is_empty() and is_instance_valid(studio):
		var job: Array = queue.pop_front()
		var at: Array = CLOSE.get(job[2], [1.10, 1.70, .28, 0.0])
		if job[2] == "build":
			at = [-.02, 1.16, .3, 0.0]
		model.dress(job[3])
		model.head_mesh.visible = job[2] != "build"
		if job[2] == "build" and model.parts.get("hair") != null:
			model.parts.hair.visible = false
		model.blink = 3
		model.rotation.y = at[2]
		lens.size = at[1] - at[0]
		lens.position = Vector3(at[3], (at[0] + at[1]) / 2, 6)
		await game.get_tree().process_frame
		await RenderingServer.frame_post_draw
		if faces.size() > 160:
			faces.clear()
		faces[job[1]] = ImageTexture.create_from_image(studio.get_texture().get_image())
		if is_instance_valid(job[0]):
			job[0].texture = faces[job[1]]
	if is_instance_valid(studio):
		studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
	drawing = false


# ------------------------------------------------------------------ colours
# In the order of a rainbow, whatever order they are kept in. zero: the first choice is no colour, or the same as the hair.
func swatches(name: String, all: Array, key: String, zero := false) -> void:
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(WIDE, 40)
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	s.scroll_deadzone = 12
	s.set_meta("id", key)
	colors.add_child(s)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_PASS
	s.add_child(h)
	if name != "":
		Look.words(h, name + " ", 15, Color(Look.INK, .85))
	var order: Array = range(all.size())
	order.sort_custom(func(a, b): return hue(all[a]) < hue(all[b]))
	if zero:
		order = [-1] + order
	var here: Button = null
	for i: int in order:
		var value := i + 1 if zero else i
		var b := Button.new()
		b.custom_minimum_size = Vector2(38, 38)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		var on: bool = int(draft[key]) == value
		for state in ["normal", "hover", "pressed", "focus"]:
			var f := StyleBoxFlat.new()
			f.bg_color = Color(all[i]) if i >= 0 else Color("fffdf8")
			f.set_corner_radius_all(19)
			f.set_border_width_all(4 if on else 2)
			f.border_color = Look.TEAL if on else Color(Look.RIM, .35)
			b.add_theme_stylebox_override(state, f)
		if i < 0:
			var x := Look.picture(b, "u_cross", 18)
			x.position = Vector2(10, 10)
			x.modulate.a = .6
		b.pressed.connect(func(): if int(draft[key]) != value: choose(key, value))
		h.add_child(b)
		if on:
			here = b
	var kept: Variant = scrolls.get("c" + key)
	s.get_h_scroll_bar().value_changed.connect(func(v): scrolls["c" + key] = int(v))
	if kept != null:
		s.set_deferred("scroll_horizontal", kept)
	elif here != null:
		reveal.call_deferred(s, here)


func reveal(s: ScrollContainer, b: Control) -> void:
	await game.get_tree().process_frame
	if is_instance_valid(s) and is_instance_valid(b):
		s.ensure_control_visible(b)


static func hue(code: String) -> float:
	var c := Color(code)
	if c.s < .16 or c.v < .20:
		return 1.0 - c.v
	return 2.0 + fposmod(c.h + .04, 1.0) * 10.0 + (1.0 - c.v) * .3


# ------------------------------------------------------------------ paying
# What is left to pay for. Nothing is there when everything worn is already owned.
func last() -> void:
	var left := missing()
	for b: Button in steps:
		if is_instance_valid(b):
			b.modulate.a = 1.0 if !(past if b == steps[0] else ahead).is_empty() else .45
	if left.is_empty():
		return
	foot.custom_minimum_size.y = 50
	for k: String in left.slice(0, 5):
		var b := Button.new()
		b.custom_minimum_size = Vector2(46, 46)
		Look.dress(b, Look.CREAM, 14, 2, 2)
		foot.add_child(b)
		Look.picture(b, k, 38).position = Vector2(4, 1)
		b.tooltip_text = words("Ta av", "Take off")
		b.pressed.connect(func(): take_off(Robe.ALL[k].slot))
	if left.size() == 1:
		var it: Dictionary = Robe.ALL[left[0]]
		var l := Look.words(foot, Lang.of(it), 17)
		Look.shrink(l, 230)
		if int(it.gems):
			var enough: bool = int(game.s.gems) >= int(it.gems)
			var b: Button = w.button(foot, " %d" % int(it.gems), "?do:robe:%s:%d" % [left[0], int(it.gems)], Look.PLUM if enough else Look.STONE, "u_gem")
			b.custom_minimum_size.x = 110
		else:
			w.pay_row(foot, int(it.price), "robe:%s:%d" % [left[0], int(it.price)], int(game.s.coins) >= int(it.price))
	else:
		var sum := cost(left)
		var enough: bool = int(game.s.coins) >= sum.x and int(game.s.gems) >= sum.y
		if left.size() > 5:
			Look.words(foot, "+%d" % (left.size() - 5), 17)
		for t: Array in [["u_coin", sum.x], ["u_gem", sum.y]]:
			if t[1] > 0:
				Look.picture(foot, t[0], 26)
				Look.words(foot, str(t[1]), 18)
		var all: Button = w.button(foot, words("Kjøp alt", "Buy all"), "?mirror:buy" if sum.y > 0 else "mirror:buy", (Look.PLUM if sum.y > 0 else Look.GREEN) if enough else Look.STONE)
		if !enough:
			all.set_meta("lack", "FUNDS" if int(game.s.coins) < sum.x else "PRICE")
		if sum.x > 0:
			# The whole outfit with diamonds only.
			var gems := all_gems(left)
			var plum: Button = w.button(foot, " %d" % gems, "?mirror:buygems", Look.PLUM if int(game.s.gems) >= gems else Look.STONE, "u_gem")
			plum.custom_minimum_size.x = 84
	w.button(foot, words("Ta av", "Take off"), "mirror:off", Look.CREAM)


func all_gems(list: Array) -> int:
	var sum := 0
	for k: String in list:
		sum += int(Robe.ALL[k].gems) if int(Robe.ALL[k].gems) else Life.in_gems(int(Robe.ALL[k].price))
	return sum


func turn_to(what: String, at: Vector2) -> void:
	match what:
		"buygems":
			for k: String in missing():
				var it: Dictionary = Robe.ALL[k]
				game.work_on("robe:%s:%d" % [k, int(it.gems)] if int(it.gems) else "gem:%d:robe:%s:%d" % [Life.in_gems(int(it.price)), k, int(it.price)], at)
		"buy":
			for k: String in missing():
				var it: Dictionary = Robe.ALL[k]
				game.work_on("robe:%s:%d" % [k, int(it.gems) if int(it.gems) else int(it.price)], at)
		"off":
			remember()
			var kept := Hero.whole(game.s.get("me", {}))
			for k: String in missing():
				var slot: String = Robe.ALL[k].slot
				draft[slot] = kept[slot]
				for c: String in Hero.SLOTS.get(slot, []):
					if c != "":
						draft[c] = kept[c]
			game.fx.play("pop")
			hero.dress(draft)
			fill.call_deferred()
