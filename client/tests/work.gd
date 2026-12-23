extends SceneTree
# Real server, real finger movements: sow, wait, harvest, cook, send, serve a visitor and care for an animal.
var game: Node


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: work ", what)
		quit(1)


func rest() -> void:
	await process_frame
	while game.busy or game.sending:
		await process_frame
	await process_frame


func at(key: String) -> Vector2:
	return game.camera.unproject_position(game.Ground.middle(game.Ground.info(game.ground_of(game.s), key)))


func chip(id: String) -> Vector2:
	game.trays.refresh()
	game.trays.arrange()
	for c: Dictionary in game.trays.chips:
		if c.id == id:
			return c.at
	check(false, "no chip " + id)
	return Vector2.ZERO


func drag(from: Vector2, stops: Array) -> void:
	game.trays.press(from)
	var last := from
	for to: Vector2 in stops:
		for i in range(1, 9):
			game.trays.drag(last.lerp(to, i / 8.0))
		last = to
	game.trays.drop(last)
	await rest()


func click(action: String) -> void:
	game.work_on(action, Vector2(300, 300))
	await rest()


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.hush = true
	await game.act("skip")
	for a in ["post", "next", "rug", "blanket", "harbor"]:
		await game.act(a)
	game.focus = Vector3(-19, .2, 5.5)
	game.zoom = 11
	game.set_view()
	var coins := int(game.s.coins)
	# Tap a bed, pull carrots across all four.
	game.touch_world(at("f0"))
	check(game.trays.visible and game.trays.kind == "sow", "seed tray")
	await drag(chip("carrot"), [at("f0"), at("f1"), at("f3"), at("f2")])
	check(game.s.farm.beds.all(func(b): return b is Dictionary and b.g == "carrot"), "four beds sown by one drag")
	check(int(game.s.coins) == coins - 4, "one coin each")
	check(game.work.crops.all(func(m): return m.visible), "sprouts are visible")
	# A growing bed shows its time; the diamond price asks twice.
	game.touch_world(at("f1"))
	check(game.trays.kind == "info", "time card")
	var gems := int(game.s.gems)
	game.trays.tapped("rush|bed:1|2")
	check(game.trays.sure and int(game.s.gems) == gems, "asks first")
	game.trays.tapped("rush|bed:1|2")
	await rest()
	check(int(game.s.farm.beds[1].end) <= game.api.now() and int(game.s.gems) < gems, "then pays")
	game.trays.close()
	game.touch_world(at("f1"))
	check(game.trays.kind == "reap", "basket")
	var had: int = game.Farm.have(game.s, "carrot")
	await drag(chip("basket"), [at("f1"), at("f0")])
	check(game.Farm.have(game.s, "carrot") == had + 2 and !(game.s.farm.beds[1] is Dictionary) and game.s.farm.beds[0] is Dictionary, "only ripe beds")
	# Cook by dragging a dish onto the kitchen, speed up, and collect with a tap.
	game.touch_world(game.camera.unproject_position(game.Ground.middle(game.Ground.info(game.ground_of(game.s), "w_pot")) + Vector3(0, .8, 0)))
	check(game.trays.kind == "post", "kitchen tray")
	await drag(chip("mash"), [game.trays.anchor()])
	check(game.s.farm.posts.pot.q.size() == 1, "in the pot")
	await click("rush:work:pot:9")
	game.trays.close()
	game.route("w_pot")
	await rest()
	check(game.Farm.have(game.s, "mash") == 1, "collected with one tap")
	# Send the first parcel that can be filled, or swap one until it can.
	game.menu = "orders"
	game.draw_ui()
	check(game.windows.visible, "parcel board")
	var sent := false
	for i in game.s.farm.tickets.size():
		if !sent and game.Farm.enough(game.s, game.s.farm.tickets[i].want):
			coins = int(game.s.coins)
			await click("parcel:%d" % i)
			check(int(game.s.coins) > coins and !game.s.farm.tickets[i].has("want"), "parcel paid")
			sent = true
	check(sent, "something could be sent")
	await game.act("close")
	# Give an animal what it wishes for.
	var c: Dictionary = game.s.residents[0]
	var id := int(c.caseNo)
	await game.act("pet:%d" % id)
	await rest()
	if c.wish.g == "" or game.Farm.have(game.s, c.wish.g) > 0:
		var xp := int(game.s.xp)
		await drag(chip("wish"), [game.trays.anchor(), game.trays.anchor() + Vector2(50, 0), game.trays.anchor() - Vector2(50, 0), game.trays.anchor() + Vector2(50, 0), game.trays.anchor() - Vector2(50, 0)])
		check(int(game.s.xp) > xp and int(game.resident(id).wishes) == 1, "wish fulfilled")
	game.trays.close()
	# A full queue, missing goods and a locked good are refused with words, not errors.
	await click("make:kibble")
	await click("make:cake")
	check(game.error_text == "" and game.fx.bits.any(func(b): return b.kind == "say"), "friendly refusals")
	# Goals can be collected and lead on to the next.
	var goal: Dictionary = game.Farm.goal(game.s, game.current_level())
	game.goal_tapped()
	await rest()
	check(int(game.s.farm.goal.i) == int(goal.i) + 1 if goal.got >= goal.need else game.marks.arrow_time > 0, "goal")
	# Every goal points to something that exists.
	for g: Dictionary in game.Goods.GOALS:
		check(ResourceLoader.exists("res://art/icons/%s.png" % game.hud.picture_of(g)), "goal picture " + g.stat)
	# New bed from the shop, on free ground.
	coins = int(game.s.coins)
	await click("newbed:%d" % game.Farm.bed_price(4))
	check(game.s.farm.beds.size() == 5 and game.s.ground.spots.has("f4") and int(game.s.coins) == coins - 15, "fifth bed")
	check(game.Ground.survey(game.s.ground, game.current_level()).code == "", "client agrees about the place")
	# A session that ran out is renewed without the player noticing.
	game.api.token = "expired"
	await game.act("load")
	check(!game.offline and game.api.token != "expired" and game.error_text == "", "signed in again")
	# Leftovers go to the fair, from the storehouse window.
	game.menu = "barn"
	game.draw_ui()
	game.windows.tapped("good:carrot", game.windows.body)
	var left: int = game.Farm.have(game.s, "carrot")
	check(left > 1 and game.windows.good == "carrot", "goods chosen")
	coins = int(game.s.coins)
	await click("sell:carrot:%d" % left)
	check(int(game.s.coins) == coins + game.Farm.fair_price("carrot", left) and game.Farm.have(game.s, "carrot") == 0, "sold at the shown price")
	await game.act("close")
	# Another island is refused politely before its level, and the choice stays.
	await game.act("map:cherry:900")
	check(game.error_text != "" and game.s.get("map", "fjord") == "fjord", "island locked")
	game.error_text = ""
	game.windows.tab = "island"
	await game.act("shop")
	check(game.windows.tab == "island", "island shelf")
	await game.act("zone:5")
	check(game.menu == "" and game.focus.x == -39 and game.focus.z == -8, "preview the west coast")
	print("PASS work • drag seeds, pay twice, basket, kitchen, parcel, wish, refusals, goal, new bed, sale, island")
	game.sound.hush()
	await create_timer(.3).timeout
	quit()
