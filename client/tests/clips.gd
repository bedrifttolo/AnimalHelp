extends SceneTree
# Records the short films in the guide book from the real game, with real finger movements: thirty small pictures side by
# side for each subject, and a ring at the touch point. client/art/guide/<name>.webp. Names as arguments, or all.
# Always summer and no holiday, so that the films fit the whole year.
const Look = preload("res://views/theme.gd")
const Person = preload("res://views/person.gd")
const Film = preload("res://views/social.gd").Film
const WIDE = 480
const TALL = 270
const ALL = ["feed", "bath", "coat", "play", "garden", "kitchen", "parcels", "house", "family", "decorate", "whistle", "care", "stars", "style", "together", "heart", "hurt", "litter"]
var game: Node
class TouchPoint extends Control:
	var down := false
	func _process(_dt: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 30, Color(1, .92, .56, .42 if down else .14))
		draw_arc(Vector2.ZERO, 30 if !down else 25, 0, TAU, 48, Color("492916cc"), 11, true)
		draw_arc(Vector2.ZERO, 30 if !down else 25, 0, TAU, 48, Color("ffea90"), 6, true)

var hand := TouchPoint.new()
var layer := CanvasLayer.new()
var frames: Array[Image] = []
var recording := false
var last := 0.0
var clock := 0.0
var calm := 0


func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.get_slice("=", 1)
	return d


func _process(dt: float) -> bool:
	clock += dt
	if game and !game.s.is_empty() and (game.s.get("season", "") != "u" or game.s.get("feast", "") != ""):
		# Every answer from the server knows what day it really is.
		game.s.season = "u"
		game.s.feast = ""
		calm = 0
		if game.village.visible and game.menu != "edit":
			game.village.nature = game.village.Nature.now(str(game.s.get("map", "fjord")), "u")
			game.sky.visible = false
			game.draw_ground()
	if !game or !game.get("work"):
		return false
	for person: Node3D in game.work.find_children("*", "Node3D", true, false).filter(func(n): return n is Person):
		if !person.has_meta("plain"):
			person.set_meta("plain", true)
			person.celebrate("")
	calm += 1
	if recording and calm > 3 and frames.size() < 400 and clock - last > .115:
		last = clock
		var i := root.get_texture().get_image()
		i.convert(Image.FORMAT_RGB8)
		i.resize(WIDE, TALL, Image.INTERPOLATE_LANCZOS)
		frames.append(i)
	return false


func wait(t: float) -> void:
	await create_timer(t).timeout


func send(e: InputEventMouse, at: Vector2) -> void:
	e.position = at
	e.global_position = at
	root.push_input(e, true)
	hand.position = at


func press(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	e.pressed = down
	hand.down = down
	send(e, hand.position)


# The finger on its way, on the glass or above it.
func glide(to: Vector2, seconds := .45) -> void:
	hand.visible = true
	var from := hand.position
	var t := 0.0
	while t < seconds:
		await process_frame
		t += root.get_process_delta_time()
		var at := from.lerp(to, smoothstep(0, 1, minf(1, t / seconds)))
		if hand.down:
			var e := InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.relative = at - hand.position
			send(e, at)
		else:
			hand.position = at


func tap(at: Vector2, seconds := .45) -> void:
	await glide(at, seconds)
	press(true)
	await wait(.16)
	press(false)
	await wait(.12)


func away() -> void:
	hand.visible = false


func see(at: Vector3) -> Vector2:
	return game.camera.unproject_position(at)


func place(key: String) -> Vector3:
	return game.Ground.middle(game.Ground.info(game.ground_of(game.s), key))


func look_at(at: Vector3, zoom: float) -> void:
	game.focus = at
	game.zoom = zoom
	game.set_view()


# Where the finger really hits a thing on the island, also when something stands in front of it.
func touch_of(key: String, around: Vector2) -> Vector2:
	for r in range(0, 90, 6):
		for k in 12:
			var at := around + Vector2.from_angle(k * TAU / 12) * r
			if game.residents.pick(game.camera, at) < 0 and game.village.grab(game.camera, at) == key and game.village.grab(game.camera, at + Vector2(6, 3)) == key:
				return at
	printerr("ERROR: clips • cannot touch ", key)
	return around


# A button by what it says or does.
func button(of: Node, text: String) -> Vector2:
	for b: Button in of.find_children("*", "Button", true, false):
		if !b.is_visible_in_tree():
			continue
		var said := b.text + " " + b.tooltip_text + " " + " ".join(b.find_children("*", "Label", true, false).map(func(l): return l.text))
		if said.contains(text):
			return b.get_global_rect().get_center()
	printerr("ERROR: clips • no button ", text)
	return Vector2(root.size) / 2


func chip(id: String) -> Vector2:
	game.trays.refresh()
	game.trays.arrange()
	for c: Dictionary in game.trays.chips:
		if c.id == id or id == "" and c.get("ok", false):
			return c.at
	printerr("ERROR: clips • no chip ", id, " in ", game.trays.chips.map(func(c): return c.id))
	return Vector2(root.size) / 2


func rest() -> void:
	await process_frame
	while game.busy or game.sending:
		await process_frame
	await process_frame


# The strangers in the sky and the bubbles over the houses are left out where they only hide what is shown.
func plain(on: bool) -> void:
	game.hud.modulate.a = 0.0 if on else 1.0
	game.marks.modulate.a = 0.0 if on else 1.0


func save(name: String) -> void:
	recording = false
	var most: int = Film.MANY
	if frames.size() < most:
		printerr("ERROR: clips • only ", frames.size(), " pictures of ", name)
	var sheet := Image.create(WIDE * Film.ACROSS, TALL * Film.DOWN, false, Image.FORMAT_RGB8)
	for i in most:
		var n := clampi(roundi(i * (frames.size() - 1) / float(most - 1)), 0, frames.size() - 1)
		@warning_ignore("integer_division")
		sheet.blit_rect(frames[n], Rect2i(0, 0, WIDE, TALL), Vector2i(i % Film.ACROSS * WIDE, i / Film.ACROSS * TALL))
	sheet.save_webp(ProjectSettings.globalize_path("res://art/guide/%s.webp" % name), true, .72)
	print("clip ", name, " ", frames.size(), " pictures")


func start() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/guide"))
	var ok := ConfigFile.new()
	for k in ["terms", "privacy"]:
		ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
	ok.save("user://" + arg("profile", "x") + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.en = true
	game.hush = true
	game.reduced = false
	await game.act("skip")
	await stock("30 14")
	game.care_room.by_hand = true
	game.work.by_hand = true
	root.add_child(layer)
	layer.layer = 50
	layer.add_child(hand)
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var list: Array = Array(OS.get_cmdline_user_args()).filter(func(a): return a in ALL)
	for name: String in list if !list.is_empty() else ALL:
		await game.act("close")
		await rest()
		game.trays.close()
		plain(false)
		hand.visible = false
		hand.position = Vector2(root.get_visible_rect().size) * Vector2(.72, .72)
		frames.clear()
		await call("clip_" + name)
		await save(name)
	print("PASS clips")
	quit()


# A shelter with everything it needs. What it was given lands in the barn before anything is recorded.
func stock(what: String, more := "") -> void:
	OS.execute("/bin/sh", ["-lc", "cd '%s' && %s node tools/seed.mjs %s %s" % [ProjectSettings.globalize_path("res://..").simplify_path(), more, game.s.friendCode, what]], [], true)
	await game.act("load")
	await wait(5)
	game.fx.bits.clear()


func roll() -> void:
	# Neither the gifts nor a message from the film before.
	game.fx.bits.clear()
	last = clock - 1
	recording = true


# The resident who fits best. score looks at the animal itself, on the stage of the care room.
func who(tab: String, fits: Callable, score: Callable) -> int:
	var best := -1
	var most := -INF
	for c: Dictionary in game.s.residents:
		if c.has("life") and !c.get("partner", false) and int(c.get("age", {}).get("stage", 1)) == 1 and !game.feline(int(c.caseNo)) and fits.call(c):
			game.salon(int(c.caseNo), tab)
			await wait(.1)
			var much := float(score.call(game.actor.breed))
			if much > most:
				most = much
				best = int(c.caseNo)
	if best < 0:
		printerr("ERROR: clips • nobody fits")
		return int(game.s.residents[0].caseNo)
	return best


func needs(c: Dictionary, what: String, item := "") -> bool:
	return game.Life.refuses(c, what, item, game.api.now()) == ""


# A whole job in the care room by finger, from the card on the tray to the happy ending.
func job(what: String, card: String) -> void:
	var room: Control = game.care_room
	await tap(button(room.list, card), .5)
	var t := 0.0
	if room.job.is_empty():
		printerr("ERROR: clips • refused ", what)
		return
	await glide(room.at_ring(room.first_ring()), .4)
	press(true)
	while !room.job.is_empty() and t < 30:
		await process_frame
		t += root.get_process_delta_time()
		if room.job.is_empty():
			break
		var at: Vector2 = room.at_ring(room.first_ring())
		if room.rubbing():
			at += Vector2(sin(t * 13) * 40, cos(t * 8) * 16)
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		at = hand.position.lerp(at, .35)
		e.relative = at - hand.position
		send(e, at)
	press(false)
	away()
	await wait(1.5)
	await rest()


# So many awake animals out on the grass around a place.
func gather_near(cell: Vector2i, many: int, wide := 1) -> Array:
	var pack: Node = game.residents
	var some: Array = []
	for p: Dictionary in pack.pets:
		if some.size() == many or pack.nursing(p):
			continue
		p.data.erase("nap")
		if !p.visit.is_empty():
			pack.outing.drop(p)
		p.path.clear()
		p.abed = false
		p.goal = {}
		p.wait = 30.0
		p.laps = 0
		p.node.pose = "stand"
		@warning_ignore("integer_division")
		var to: Vector2i = pack.free_cell(p, cell + Vector2i(some.size() % 4 * 2, some.size() / 4 * 2) * wide, 3)
		p.node.position = pack.world(to)
		p.node.rotation.y = randf_range(-.6, .9)
		pack.reserve(p, to)
		some.append(p)
	return some


func clip_feed() -> void:
	var at := place("w_dish0")
	look_at(at + Vector3(.4, .3, .7), 6.4)
	plain(true)
	for c: Dictionary in game.s.residents:
		if c.has("life"):
			c.life.food = 20
	game.s.bowls["w_dish0"].n = 0
	game.draw_ground()
	var hungry := gather_near(Vector2i(floori(at.x) + 4, floori(at.z) + 1), 2)
	# Only those who are going to eat, so that it is clear who the food is for.
	for p: Dictionary in game.residents.pets:
		p.node.visible = p in hungry
	await wait(1.0)
	roll()
	await tap(touch_of("w_dish0", see(at)))
	await wait(.5)
	await glide(chip(""), .4)
	press(true)
	await glide(see(at + Vector3(0, 1.0, 0)), .6)
	await wait(1.1)
	press(false)
	away()
	# The answer from the server moves nobody. They have smelled it, and come running.
	for p: Dictionary in hungry:
		for o: Dictionary in game.residents.spots:
			if o.bowl == "w_dish0":
				for cell: Vector2i in o.doors:
					if !game.residents.held.has(cell) or game.residents.held[cell] == p.node:
						game.residents.travel(p, cell)
						p.wait = 0.0
						p.rush = true
						p.goal = o
						if p.path.is_empty():
							game.residents.enjoy(p)
						break
	await wait(7.0)
	for p: Dictionary in game.residents.pets:
		p.node.visible = true


func clip_bath() -> void:
	var id: int = await who("bath", func(c): return needs(c, "bath"), func(b): return Color(b.coats[0][1]).get_luminance() + float(b.size) * .3)
	game.resident(id).life.coat = 12
	game.salon(id, "bath")
	await wait(1.2)
	roll()
	await job("wash:", "Plain water")


func clip_coat() -> void:
	var id: int = await who("clip", func(c): return needs(c, "clip", "lion") and float(c.life.hair) > 45, func(b): return float(b.fluff) + float(b.curly))
	game.salon(id, "clip")
	await wait(1.2)
	roll()
	await job("cut:lion", "Lion cut")


func clip_care() -> void:
	var id: int = await who("health", func(c): return needs(c, "nails"), func(b): return float(b.leg) * 3 - float(b.fluff))
	game.salon(id, "health")
	game.resident(id).life.health.teeth = 88
	game.salon(id, "health")
	await wait(1.4)
	roll()
	await job("teeth", "Brush teeth")


func clip_play() -> void:
	var id: int = await who("play", func(_c): return true, func(b): return -absf(float(b.size) - 1.0) + float(b.fluff) * .3)
	game.salon(id, "play")
	await wait(1.2)
	var gym: RefCounted = game.care_room.gym
	# The pool comes into view first.
	roll()
	await glide(Vector2(1010, 330), .2)
	press(true)
	await glide(Vector2(790, 330), .5)
	press(false)
	await wait(.3)
	await tap(gym.badge(gym.thing("p_pool")), .35)
	away()
	await wait(6.0)


func clip_garden() -> void:
	for i in mini(8, game.s.farm.beds.size()):
		game.s.farm.beds[i] = {"g": "carrot", "at": 0, "end": 1}
	game.s.farm.room = 9999
	game.work.grow(game.api.now())
	var bed := func(i: int) -> Vector2: return see(game.work.bed_at(i) + Vector3(0, .1, 0))
	look_at((game.work.bed_at(0) + game.work.bed_at(3)) / 2 + Vector3(.3, .2, -.3), 7.6)
	plain(true)
	await wait(1.0)
	roll()
	await tap(bed.call(0))
	await wait(.4)
	await glide(chip("basket"), .4)
	press(true)
	await glide(bed.call(0) - Vector2(70, 0), .3)
	for i in mini(4, game.s.farm.beds.size()):
		await glide(bed.call(i), .42)
	away()
	await wait(1.6)
	recording = false
	press(false)


func clip_kitchen() -> void:
	var at := place("w_pot")
	look_at(at + Vector3(0, .5, .4), 7.6)
	plain(true)
	await wait(.8)
	game.route("w_pot")
	await rest()
	await wait(.6)
	game.trays.close()
	await wait(.6)
	roll()
	await tap(see(at + Vector3(0, .6, 0)))
	await wait(.5)
	await glide(chip(""), .4)
	press(true)
	await glide(game.trays.anchor(), .7)
	press(false)
	away()
	await wait(1.6)
	game.trays.close()
	await wait(1.4)


func clip_parcels() -> void:
	look_at(place("w_orders") + Vector3(0, .3, .5), 8)
	plain(true)
	# A request that can be sent right away.
	for i in game.s.farm.tickets.size():
		if game.s.farm.tickets[i].has("want") and game.Farm.enough(game.s, game.s.farm.tickets[i].want):
			game.windows.pick = i
	await wait(.8)
	roll()
	await tap(see(place("w_orders") + Vector3(0, .7, 0)))
	await rest()
	await wait(.7)
	await tap(button(game.windows, "Send"), .5)
	await rest()
	away()
	await wait(.5)
	await game.act("close")
	look_at(Vector3(-6, .2, 3), 12)
	game.work.send_van()
	await wait(2.2)


func clip_house() -> void:
	look_at(place("h0") + Vector3(0, 1.0, .6), 9.5)
	plain(true)
	await wait(.8)
	roll()
	await wait(.4)
	await tap(see(place("h0") + Vector3(0, 1.2, 0)))
	await rest()
	await wait(1.2)
	await glide(Vector2(root.get_visible_rect().size) * Vector2(.5, .72), .6)
	await wait(1.6)
	away()


func clip_family() -> void:
	look_at(Vector3(-1.5, .2, 4), 9)
	game.marks.modulate.a = 0
	var ready: Array = game.s.residents.filter(func(r): return r.has("life") and !r.get("partner", false) and r.get("vet", false) and r.get("owner", false) and int(r.get("step", 0)) >= 10)
	var c: Dictionary = ready[0] if !ready.is_empty() else game.s.residents[0]
	c.life.merge({"food": 95, "water": 95, "coat": 95, "temp": 95, "hair": 8, "nails": 8, "vaxAt": game.api.now() + 900000}, true)
	game.s.family = {"no": 3, "who": 12, "picks": [int(c.caseNo)], "until": game.api.now() + 9000, "offers": [
		{"p": {"n": 2, "f": 4, "m": 12, "w": 1, "h": 1, "c": 3, "d": 3, "q": 3}, "fit": 91, "why": ["pace+", "home+", "yard+"], "rate": 1.0, "coins": 214, "hearts": 16, "thanks": 10},
		{"p": {"n": 1011, "f": 24, "m": 35, "w": 4, "h": 3, "c": 5, "d": 0, "q": 4}, "fit": 38, "why": ["pets+", "pace-", "home-"], "rate": 2.1, "rich": 1, "coins": 449, "hearts": -13}]}
	game.draw_ui()
	await wait(1.2)
	roll()
	await tap(game.hud.right.family.get_global_rect().get_center() if game.hud.right.has("family") else button(game.hud, "Family"))
	await rest()
	await wait(1.4)
	# Down along the first family, and over to the next.
	await glide(Vector2(250, 330), .6)
	await wait(.5)
	await glide(Vector2(580, 330), .6)
	await wait(1.4)
	away()


func clip_decorate() -> void:
	look_at(Vector3(3, .2, 4), 9)
	game.marks.modulate.a = 0
	game.plan_open()
	game.menu = "edit"
	game.planner.gift("bubblegum", "kit:green:bubblegum", Vector2i(2, 4))
	game.draw_ui()
	await wait(.8)
	roll()
	var from: Vector2 = see(game.Ground.middle(game.Ground.info(game.planner.plan, game.planner.held)))
	await glide(from, .5)
	press(true)
	# Over a place with too little room first, and then to one where it fits.
	await glide(from + Vector2(200, 20), .9)
	await wait(.5)
	var held: String = game.planner.held
	var good := from
	for r in range(300, 60, -12):
		for k in 24:
			var at := from + Vector2.from_angle(k * TAU / 24) * r
			var cell: Vector2i = game.planner.finger(game.camera, at)
			var plan: Dictionary = game.planner.plan.duplicate(true)
			plan.decor[int(held.substr(1))][1] = cell.x
			plan.decor[int(held.substr(1))][2] = cell.y
			if good == from and Rect2(330, 210, 560, 330).has_point(at) and !game.Ground.survey(plan, game.planner.level, true, game.s.cleared).bad.has(held):
				good = at
	await glide(good, .9)
	await wait(.2)
	press(false)
	await wait(.5)
	# The check right under it, and there it stands.
	await tap(game.carry.check.get_global_rect().get_center(), .5)
	away()
	await wait(1.0)


func clip_stars() -> void:
	var at := place("w_pot")
	look_at(at + Vector3(0, .7, .4), 6.8)
	plain(true)
	game.s.farm.posts.pot.star = 1
	game.draw_ground()
	await wait(1.0)
	roll()
	await tap(see(at + Vector3(0, .6, 0)))
	await wait(.5)
	await tap(game.trays.plate.position + Vector2(game.trays.plate.size.x - 27, -2), .45)
	await rest()
	away()
	await wait(1.5)
	await game.act("close")
	for star in [2, 3, 5]:
		game.s.farm.posts.pot.star = star
		game.draw_ground()
		game.fx.burst(see(at + Vector3(0, .8, 0)), Look.GOLD, 14)
		await wait(.8)


func clip_style() -> void:
	await game.act("plot:2")
	game.s.built["2"] = 5
	game.windows.estate.turn("style")
	game.windows.show_window("house")
	await wait(1.0)
	roll()
	for to: String in ["try:0:3", "try:1:3", "try:0:6", "try:1:5", "try:2:2", "try:0:11", "try:1:11"]:
		await wait(.5)
		game.windows.estate.turn(to)
		game.windows.show_window("house")
	await wait(.8)


func clip_litter() -> void:
	recording = false
	await stock("30 14,24,34,4,10,22,25,17,44,54")
	var at: Vector3 = game.residents.nest_at(int(game.s.nests[0].no))
	look_at(at + Vector3(0, .1, 0), 4.6)
	plain(true)
	await wait(.8)
	roll()
	await wait(2.4)
	await tap(see(at))
	away()
	game.act("nursery")
	await rest()
	await wait(2.0)


func clip_whistle() -> void:
	look_at(Vector3(-.5, .2, 2.0), 10.5)
	game.marks.modulate.a = 0
	gather_near(Vector2i(-3, 1), 8)
	await wait(.6)
	roll()
	await tap(button(game.hud, "Whistle"), .5)
	away()
	await wait(7.5)


# Everybody is whistled for at the agility course, and those who are awake come running and jump.
func clip_together() -> void:
	var at: Vector3 = game.residents.course_at()
	look_at(at + Vector3(-.4, .4, -.3), 6.6)
	game.marks.modulate.a = 0
	game.hud.modulate.a = 0
	# Three who like it stand by the flag already.
	var some := gather_near(Vector2i(game.residents.circuit[0]) + Vector2i(-2, 0), 3)
	for p: Dictionary in game.residents.pets:
		p.node.visible = p in some
	await wait(.8)
	roll()
	await tap(see(at + Vector3(0, .2, 0)), .3)
	await wait(.7)
	await tap(chip("call"), .5)
	away()
	await wait(.6)
	game.trays.close()
	await wait(9.0)
	for p: Dictionary in game.residents.pets:
		p.node.visible = true
	game.residents.pals.stop_all()


# Made-up players, so that nobody real is in the film.
func clip_heart() -> void:
	plain(true)
	look_at(Vector3(-1, .2, 3), 11)
	var social: Object = game.windows.social
	var heart: Object = game.windows.heart
	social.asked = true
	heart.asking = true
	var some := [["Sunny", "no", 34, 2890], ["Olive", "pl", 31, 2410], ["Maple", "gb", 29, 2205], ["", "", 27, 1980], ["Biscuit", "ca", 25, 1730]]
	for of: String in ["", "friends"]:
		var list := []
		for i in some.size():
			if of == "friends" and i % 2 == 0:
				continue
			var it: Array = some[i]
			var r := {"place": list.size() + 1, "level": it[2], "n": it[3], "you": false, "friend": of == "friends"}
			if it[0] != "":
				r.merge({"id": "x%d" % i, "name": it[0], "me": {"hair": i, "skin": i % 4, "shirt": i + 2}})
			list.append(r)
		list.append({"place": list.size() + 1, "level": 30, "n": 1610, "you": true, "friend": false})
		for k: String in ["heart", "level"]:
			heart.boards[k + ":" + of] = {"list": list, "mine": null, "shown": 1, "which": k, "who": of, "at": game.api.now() + 9000}
	heart.which = "heart"
	heart.who = ""
	await game.act("heart")
	await rest()
	await wait(.8)
	roll()
	await wait(1.0)
	await tap(button(game.windows, "Leaderboards"), .6)
	await rest()
	await wait(1.6)
	await tap(button(game.windows, "Friends"), .6)
	await rest()
	await wait(1.4)
	await glide(button(game.windows, "Visit"), .6)
	await wait(1.0)
	away()
	recording = false
	heart.asking = false
	heart.boards.clear()


# A thorn in the paw, from the sign over the animal to the bandage.
func clip_hurt() -> void:
	recording = false
	await stock("30 14", "HURT=thorn")
	var id := int(game.s.clinic.hurt.who)
	game.salon(id, "health")
	await wait(1.6)
	roll()
	await job("help", "Help now")
