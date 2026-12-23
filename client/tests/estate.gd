extends SceneTree
# Real server: a second station, stars, faster work, paint and style, by the same taps as a player.
const Lang = preload("res://domain/lang.gd")
const Farm = preload("res://domain/farm.gd")
const Goods = preload("res://domain/goods.gd")
var game: Node
var folder := ProjectSettings.globalize_path("res://../.local/estate/").path_join("en/" if OS.get_cmdline_user_args().has("english") else "pl/" if OS.get_cmdline_user_args().has("polski") else "nb/")
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .7) -> void:
	if !seen:
		await process_frame
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: estate ", what, " ", game.error_text)
		quit(1)


func quiet() -> void:
	for i in 1500:
		await process_frame
		if !game.sending and !game.busy:
			return
	check(false, "never quiet")


func press(text: String) -> void:
	for b in game.windows.find_children("*", "Button", true, false):
		if b.text.strip_edges() == text and !b.disabled and b.is_visible_in_tree():
			b.pressed.emit()
			await quiet()
			await process_frame
			return
	check(false, "no button " + text)


func inside(name: String) -> void:
	await process_frame
	await process_frame
	var box: Rect2 = game.windows.frame.get_global_rect()
	check(box.position.x >= 0 and box.end.x <= root.get_visible_rect().size.x and box.position.y >= 0 and box.end.y <= root.get_visible_rect().size.y, name + " runs off %s" % box)


func seed_(level: int, how: String) -> void:
	var out := []
	var home := ProjectSettings.globalize_path("res://..").simplify_path()
	var code := OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s %d 5 %s" % [home, game.s.friendCode, level, how]], out, true)
	print("\n".join(out).strip_edges())
	check(code == 0, "seed")
	await game.act("load")
	# The jump between two test shelters is not something that was won.
	game.fx.bits.clear()


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = OS.get_cmdline_user_args().has("english")
	if OS.get_cmdline_user_args().has("polski"):
		Lang.use("pl")
	game.hush = true
	await game.act("skip")
	await seed_(30, "plain")
	check(game.village.stars.get("pot2", 0) == 1, "second kitchen on the map")
	game.windows.tab = "work"
	await game.act("shop")
	await inside("shop")
	await shot("shop")
	await game.act("close")
	await game.act("center")
	game.zoom = 20.0
	game.set_view()
	await shot("before", 4.0)
	game.village.nature = "fjord"
	game.draw_ground()
	game.focus = Vector3(4, .2, 0)
	game.zoom = 19.0
	game.set_view()
	await shot("summer-before", 1.0)
	# One more star: price, time, and quicker work afterwards.
	await game.act("plot:w_pot")
	await inside("station")
	await shot("station")
	var next: Array = Farm.next_star("pot", game.s.farm.posts.pot)
	var coins := int(game.s.coins)
	await press(str(int(next[1])))
	check(game.s.farm.posts.pot.has("up") and int(game.s.coins) == coins - int(next[1]), "star paid and on its way")
	await shot("improving")
	var gems := int(game.s.gems)
	for b in game.windows.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.icon and b.text.strip_edges().is_valid_int() and int(b.text) < 50:
			b.pressed.emit()
			await process_frame
			b.pressed.emit()
			await quiet()
			break
	check(int(game.s.farm.posts.pot.get("star", 1)) == 2 and int(game.s.gems) < gems, "star ready")
	# Both kitchens make the same things, the starred one quicker.
	game.windows.shut()
	await game.act("island")
	for k: String in ["pot", "pot2"]:
		await game.work_on("make:kibble:" + k, Vector2(400, 300))
		await quiet()
	var a: Dictionary = game.s.farm.posts.pot.q[-1]
	var b2: Dictionary = game.s.farm.posts.pot2.q[-1]
	check(int(a.end) - int(a.at) < int(b2.end) - int(b2.at), "quicker with a star")
	await game.act("close")
	await game.act("center")
	game.trays.open("w_pot")
	check(game.trays.visible and game.trays.kind == "post" and !game.windows.visible, "tray")
	await shot("tray")
	game.trays.close()
	# The goals about stars and paint lead to the right place.
	game.show_where("star")
	await quiet()
	check(game.windows.visible and game.menu == "house" and game.windows.building.begins_with("w_"), "a goal leads to a star")
	await inside("star goal")
	await game.act("close")
	game.show_where("style")
	await quiet()
	check(game.windows.visible and game.windows.estate.page == "style", "a goal leads to the paint")
	await game.act("close")
	# Paint and style.
	await game.act("plot:2")
	await inside("house")
	await shot("house")
	await press(Lang.say("Utseende", "Style"))
	await inside("style")
	# A colour for later can be tried on, but not bought.
	for to: String in ["try:0:11", "try:1:11", "try:2:2"]:
		game.windows.tapped("estate:" + to, game.windows)
	await inside("style later")
	check(game.windows.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and b.text.strip_edges() == str(Farm.style_price(game.current_level()))).is_empty(), "a locked colour has no price")
	await shot("style-later")
	for to: String in ["try:0:3", "try:1:3", "try:2:1"]:
		game.windows.tapped("estate:" + to, game.windows)
	await inside("style")
	await shot("style")
	await press(str(Farm.style_price(game.current_level())))
	check(game.s.get("looks", {}).has("2") and int(game.s.looks["2"][0]) == 3, "painted")
	# What a grand shelter looks like.
	await seed_(116, "fine")
	game.windows.shut()
	await game.act("island")
	await game.act("center")
	game.zoom = 20.0
	game.set_view()
	await shot("fine", 4.0)
	game.focus = Vector3(18, .2, 2)
	game.zoom = 15.0
	game.set_view()
	await shot("fine-east", 1.5)
	game.focus = Vector3(-15, .2, 2)
	game.set_view()
	await shot("fine-west", 1.0)
	# The same shelter in summer.
	game.village.nature = "fjord"
	game.draw_ground()
	await shot("summer-west", 1.0)
	game.focus = Vector3(4, .2, 0)
	game.zoom = 19.0
	game.set_view()
	await shot("summer", 1.0)
	await game.act("plot:9")
	await inside("house fine")
	await shot("house-fine")
	await game.act("plot:w_oven")
	await inside("station fine")
	await shot("station-fine")
	print("PASS estate • extra stations, stars, quicker work, paint and style")
	game.queue_free()
	await create_timer(.6).timeout
	quit()
