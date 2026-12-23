extends SceneTree
# Records the short clips in the guide book from the real game: sixteen small pictures side by side for each subject,
# with a small hollow ring at the touch point. client/art/guide/<name>.webp. Names as arguments, or all.
const Look = preload("res://views/theme.gd")
const WIDE = 480
const TALL = 270
const MANY = 16
const ALL = ["feed", "bath", "coat", "play", "garden", "kitchen", "parcels", "house", "family", "decorate", "whistle", "care", "stars", "style", "litter"]
var game: Node
class TouchPoint extends Control:
	func _draw() -> void:
		draw_arc(Vector2.ZERO, 26, 0, TAU, 48, Color("492916cc"), 8, true)
		draw_arc(Vector2.ZERO, 26, 0, TAU, 48, Color("ffea90"), 5, true)

var hand := TouchPoint.new()
var layer := CanvasLayer.new()
var frames: Array[Image] = []
var recording := false
var last := 0.0
var clock := 0.0


func _initialize() -> void:
	start.call_deferred()


func _process(dt: float) -> bool:
	clock += dt
	if recording and frames.size() < MANY and clock - last > .17:
		last = clock
		var i := root.get_texture().get_image()
		i.convert(Image.FORMAT_RGB8)
		i.resize(WIDE, TALL, Image.INTERPOLATE_LANCZOS)
		frames.append(i)
	return false


func wait(t: float) -> void:
	await create_timer(t).timeout


# Show a single tap, then clear the picture.
func tap(at: Vector2, slide := .45) -> void:
	hand.visible = true
	hand.position = at
	hand.modulate.a = 0
	hand.scale = Vector2.ONE * 1.4
	var t := create_tween()
	t.tween_property(hand, "modulate:a", 1.0, slide * .5)
	t.tween_property(hand, "scale", Vector2.ONE, slide * .5)
	t.tween_property(hand, "scale", Vector2.ONE * .82, .10)
	t.tween_property(hand, "scale", Vector2.ONE, .12)
	await t.finished
	hand.visible = false


func see(at: Vector3) -> Vector2:
	return game.camera.unproject_position(at)


func place(key: String) -> Vector3:
	return game.Ground.middle(game.Ground.info(game.ground_of(game.s), key))


func look_at(at: Vector3, zoom: float) -> void:
	game.focus = at
	game.zoom = zoom
	game.set_view()


func save(name: String) -> void:
	while frames.size() < MANY:
		await process_frame
	recording = false
	var sheet := Image.create(WIDE * 4, TALL * 4, false, Image.FORMAT_RGB8)
	for i in MANY:
		sheet.blit_rect(frames[i], Rect2i(0, 0, WIDE, TALL), Vector2i(i % 4 * WIDE, int(i / 4.0) * TALL))
	sheet.save_webp(ProjectSettings.globalize_path("res://art/guide/%s.webp" % name), true, .55)
	print("clip ", name)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/guide"))
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = true
	game.hush = true
	await game.act("skip")
	var out := []
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 14 5" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]], out, true)
	await game.act("load")
	root.add_child(layer)
	layer.layer = 50
	layer.add_child(hand)
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	await wait(1.6)
	var list: Array = Array(OS.get_cmdline_user_args()).filter(func(a): return a in ALL)
	for name: String in list if !list.is_empty() else ALL:
		await game.act("close")
		game.trays.close()
		hand.visible = false
		hand.position = Vector2(root.size) * Vector2(.8, .85)
		frames.clear()
		await call("clip_" + name)
		await save(name)
	print("PASS clips")
	quit()


func roll() -> void:
	last = clock - 1
	recording = true


func pet(i: int) -> int:
	return int(game.s.residents[i].caseNo)


func clip_feed() -> void:
	var at := place("w_dish0")
	look_at(at + Vector3(0, .2, .6), 8)
	await wait(.8)
	roll()
	await tap(see(at + Vector3(0, .3, 0)))
	game.route("w_dish0")
	await wait(.5)
	for c: Dictionary in game.trays.chips:
		if c.get("ok", false):
			await tap(game.trays.global_position + c.at if c.has("at") else see(at))
			break
	var k: String = game.Life.at_hand(game.s, ["food"], false)
	game.trays.close()
	game.work_on("fill:w_dish0:" + k, see(at))
	game.residents.call_to(at)


func clip_bath() -> void:
	game.salon(pet(0), "bath")
	await wait(1.0)
	game.care_room.begin("wash:", game.care_room.list)
	game.care_room.job.auto = true
	await wait(.7)
	roll()
	hand.visible = false


func clip_coat() -> void:
	game.salon(pet(1), "clip")
	await wait(1.0)
	game.care_room.begin("cut:natural", game.care_room.list)
	game.care_room.job.auto = true
	await wait(.3)
	roll()


func clip_care() -> void:
	game.salon(pet(2), "health")
	await wait(.8)
	roll()
	await tap(Vector2(root.size) * Vector2(.13, .55))
	await tap(Vector2(root.size) * Vector2(.45, .85))


func clip_play() -> void:
	game.salon(pet(0), "play")
	await wait(.8)
	for toy: String in game.s.toys:
		var it: Dictionary = game.Life.Data.TOYS[toy]
		if it.who == "any" or it.who == ("cat" if game.feline(pet(0)) else "dog"):
			game.care_room.begin("romp:" + toy, game.care_room.list)
			break
	roll()


func clip_garden() -> void:
	var at := place("f0")
	look_at(at + Vector3(1, .2, 1.4), 9)
	for i in mini(8, game.s.farm.beds.size()):
		game.s.farm.beds[i] = {"g": "carrot", "at": 0, "end": 1}
	game.work.grow(game.api.now())
	await wait(.6)
	roll()
	await tap(see(at))
	for i in mini(8, game.s.farm.beds.size()):
		var bed := place("f%d" % i)
		hand.visible = true
		hand.position = see(bed)
		game.work.preview(i, "")
		game.fx.fly("g_carrot", 2, see(bed), game.hud.spot("barn"))
		await wait(.18)


func clip_kitchen() -> void:
	var at := place("w_pot")
	look_at(at + Vector3(0, .2, 1), 9)
	await wait(.6)
	roll()
	await tap(see(at + Vector3(0, .8, 0)))
	game.route("w_pot")
	if !game.trays.visible:
		await wait(.8)
		game.route("w_pot")


func clip_parcels() -> void:
	await game.act("orders")
	await wait(.6)
	roll()
	await tap(Vector2(root.size) * Vector2(.80, .80), .8)
	await game.act("close")
	look_at(Vector3(-6, .2, 3), 13)
	game.work.send_van()


func clip_house() -> void:
	look_at(Vector3(0, .2, -.6), 11)
	await wait(.5)
	roll()
	await tap(see(place("h0") + Vector3(0, 1.2, 0)))
	await game.act("open_house:h0")


func clip_family() -> void:
	look_at(Vector3(-1.5, .2, 4), 9)
	await wait(.5)
	roll()
	await tap(Vector2(root.size) * Vector2(.93, .42))
	await game.act("families")


func clip_decorate() -> void:
	hand.modulate.a = 1
	look_at(Vector3(3, .2, 4), 11)
	game.plan_open()
	game.menu = "edit"
	game.planner.gift("bubblegum", "kit:green:bubblegum", Vector2i(2, 4))
	game.draw_ui()
	game.card.visible = false
	await wait(.4)
	roll()
	for i in 7:
		var it: Dictionary = game.Ground.info(game.planner.plan, game.planner.held)
		hand.visible = true
		hand.position = see(game.Ground.middle(it))
		await wait(.36)
		game.planner.move_to(Vector2i(it.x + (1 if i < 4 else 0), it.z - (1 if i > 3 else 0)))
		game.draw_ui()
		game.card.visible = false


# A bigger shelter, and a wait until everything the new shelter was given has landed in the barn.
func bigger() -> void:
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 14,24,34,4,10,22,25,17,44,54" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]], [], true)
	await game.act("load")
	await wait(12)


func clip_stars() -> void:
	await bigger()
	var at := place("w_pot")
	look_at(at + Vector3(0, .2, 1), 8)
	await wait(.6)
	roll()
	await tap(see(at + Vector3(0, .8, 0)))
	await game.act("plot:w_pot")
	await wait(1.0)
	await game.act("close")
	game.s.farm.posts.pot.star = 5
	game.draw_ground()
	game.fx.burst(see(at + Vector3(0, .8, 0)), Look.GOLD, 14)


func clip_style() -> void:
	await wait(6)
	await game.act("plot:2")
	game.s.built["2"] = 5
	game.windows.estate.turn("style")
	game.windows.show_window("house")
	await wait(.5)
	roll()
	for to: String in ["try:0:3", "try:1:3", "try:0:6", "try:1:5", "try:2:2", "try:0:11", "try:1:11"]:
		await wait(.34)
		game.windows.estate.turn(to)
		game.windows.show_window("house")


func clip_litter() -> void:
	await bigger()
	var at: Vector3 = game.residents.nest_at(int(game.s.nests[0].no))
	look_at(at, 6)
	game.marks.visible = false
	await wait(.6)
	roll()
	await wait(1.4)
	await game.act("nursery")
	game.marks.visible = true


func clip_whistle() -> void:
	look_at(Vector3(0, .2, 3.4), 13)
	await wait(.5)
	roll()
	await tap(Vector2(root.size) * Vector2(.19, .92), .4)
	game.act("whistle")
