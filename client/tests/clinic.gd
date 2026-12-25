extends SceneTree
# The vet's corner with the server: somebody is hurt and gets help step by step, teeth, ears, the check-up and the tablet, the
# medicine cupboard, catnip, and friends who have been whistled together. Every step is done once by the hand of the game.
const Clinic = preload("res://views/clinic.gd")
const Life = preload("res://domain/life.gd")
var game: Node
var salon: Control


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: clinic ", what, " • menu ", game.menu, " • ", game.error_text)
		quit(1)


func quiet() -> void:
	await process_frame
	while game.busy or game.sending:
		await process_frame
	await process_frame


# The card with this in its name. It has to be there; ok says whether it may be used.
func card(text: String) -> Button:
	for b: Button in salon.list.get_children():
		if text in b.tooltip_text and !b.is_queued_for_deletion():
			return b
	check(false, "no card for " + text)
	return null


# Presses the card and lets Daria's hand do every step, as fast as it can. Returns the tools that were used.
func treat(text: String) -> Array:
	salon.by_hand = true
	card(text).pressed.emit()
	check(!salon.job.is_empty() and salon.job.kind == "vet", text + " has begun")
	var used := []
	for i in 6000:
		if salon.job.is_empty():
			break
		if salon.job.steps[salon.job.phase][0] not in used:
			used.append(salon.job.steps[salon.job.phase][0])
			check(salon.guide() != "" and salon.at_ring(0).is_finite(), "a line and a ring for " + used[-1])
			check(Clinic.STEPS[used[-1]][0] == "" or salon.tool.mesh.get_aabb().size.length() > .1, "a tool for " + used[-1])
		salon.job.auto = true
		salon._process(.05)
		if i % 40 == 0:
			await process_frame
	check(salon.job.is_empty(), text + " comes to an end")
	salon.showing = 0.0
	salon.by_hand = false
	await quiet()
	return used


func open(id: int, at: String) -> void:
	game.salon(id, at)
	await quiet()
	await process_frame


func seed_(level: int, animals: int, env := "") -> void:
	var out := []
	check(OS.execute("/bin/sh", ["-c", "cd '%s' && %s node tools/seed.mjs %s %d %d" % [ProjectSettings.globalize_path("res://..").simplify_path(), env, game.s.friendCode, level, animals]], out, true) == 0, "seeded " + str(out))
	await game.act("load")
	await quiet()


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.en = true
	game.hush = true
	await game.act("skip")
	await quiet()
	for n in game.find_children("*", "Control", true, false):
		if n.get_script() and n.get_script().resource_path.ends_with("salon.gd"):
			salon = n
	# Every mishap there is, and all their tools.
	var kinds: Array = Life.Data.CLINIC.hurts.map(func(h): return h.id)
	for h: Dictionary in Life.Data.CLINIC.hurts:
		check(Clinic.SPOTS.has(h.spot) and h.steps.all(func(q): return Clinic.STEPS.has(q[0])), "a plan for " + h.id)
	for k: String in ["thorn", "fever", "snowball", "eye"]:
		await seed_(24, 4, "HURT=" + k)
		var id := int(game.s.clinic.hurt.who)
		check(game.resident(id).asks[0] == "hurt" and !Life.groomed(game.resident(id)), k + " comes first")
		game.act("close")
		await quiet()
		game.marks.gather()
		check(game.marks.list.any(func(m): return m.at is int and int(m.at) == id and m.picture == "t_bandage"), "a bandage above whoever is hurt")
		await open(id, "help")
		check(salon.tab == "health" and salon.visible, "the vet's corner")
		var hearts := int(game.s.heart.n)
		var used := await treat(Life.Data.CLINIC.hurts[kinds.find(k)].en)
		var plan: Array = []
		for q: Array in Life.Data.CLINIC.hurts[kinds.find(k)].steps:
			if q[0] not in plan:
				plan.append(q[0])
		check(used == plan, "%s took %s" % [k, used])
		check(!game.s.clinic.has("hurt") and int(game.s.heart.n) == hearts + 2, k + " is helped")
		check("hurt" not in game.resident(id).asks, "nothing hurts any more")
		if k == "thorn":
			check(game.resident(id).life.sore.wrap == 1.0 and game.actor.wrap and game.actor.wrap.visible and game.actor.sore > .5, "a bandage on the paw")
		check(!salon.clinic.mark.visible, "nothing left in the paw")
	# Teeth and ears that are due, the brush borrowed and then bought.
	await seed_(24, 4, "TEETH=1")
	var c: Dictionary = game.s.residents.filter(func(r): return r.has("life") and !r.get("partner", false) and "teeth" in r.asks)[0]
	var who := int(c.caseNo)
	await open(who, "teeth")
	var coins := int(game.s.coins)
	check(await treat("Brush teeth") == ["teeth", "rinse"], "brushed")
	var lent: int = Life.cure_price(int(Life.Data.CLINIC.borrow.brush), game.current_level()) + Life.from_bag("paste", game.current_level())
	check(int(game.s.coins) == coins - lent and float(game.resident(who).life.health.teeth) < 1, "borrowed for %d" % lent)
	card("Toothbrush").pressed.emit()
	await quiet()
	check(!game.s.clinic.gear.has("brush"), "asked twice")
	card("Toothbrush").pressed.emit()
	await quiet()
	check(game.s.clinic.gear.has("brush"), "bought")
	card("Ear and eye drops").pressed.emit()
	await quiet()
	check(int(game.s.clinic.stock.get("drops", 0)) == 5, "five drops in the cupboard")
	check(await treat("Clean ears") == ["light", "eardrops", "earwipe"], "clean ears")
	check(int(game.s.clinic.stock.drops) == 4, "one used")
	card("Check-up").pressed.emit()
	await quiet()
	card("Check-up").pressed.emit()
	await quiet()
	check(game.s.clinic.gear.has("stetho"), "a stethoscope from the same card")
	check(await treat("Check-up") == ["heart", "thermo", "light", "mouth", "paws"], "the whole check-up")
	check(await treat("Worm tablet") == ["pill"], "a tablet")
	check(range(1, 5).all(func(i): return Life.stamped(game.resident(who), i)), "four new stamps")
	check(card("Check-up").tooltip_text != "" and Life.refuses(game.resident(who), "exam", "", game.api.now()) == "CHECKED", "not again at once")
	# Catnip, for one who cares for it and one who does not.
	var cats: Array = game.s.residents.filter(func(r): return r.has("life") and game.feline(int(r.caseNo)) and !r.get("partner", false) and int(r.age.months) >= 6)
	if !cats.is_empty():
		var cat := int(cats[0].caseNo)
		game.s.farm.store.catnip = maxi(1, int(game.s.farm.store.get("catnip", 0)))
		await open(cat, "play")
		var had := int(game.s.farm.store.catnip)
		var keen := int(cats[0].life.keen) == 1
		await treat("Catnip")
		check(int(game.s.farm.store.catnip) == (had - 1 if keen else had), "used only when it is liked")
	# Two who were whistled for, and six times makes best friends.
	game.act("close")
	await quiet()
	var two: Array = game.s.residents.filter(func(r): return r.has("life") and !r.get("partner", false) and Life.refuses(r, "romp", "", game.api.now()) == "").map(func(r): return int(r.caseNo)).slice(0, 2)
	check(two.size() == 2, "two who are fresh")
	await game.played_together(two)
	await quiet()
	check(game.s.pals.size() == 1 and int(game.s.pals.values()[0]) == 1, "friends")
	var d: Array = game.ground_of(game.s).decor
	var at: int = range(d.size()).filter(func(i): return d[i][0] in ["dogpool", "digbox", "fountain", "cattree", "doghouse"])[0]
	game.trays.open("d%d" % at)
	var faces: Array = game.trays.chips.filter(func(x): return x.has("who"))
	check(!faces.is_empty() and faces.all(func(x): return Rect2(Vector2.ZERO, game.trays.size).has_point(x.at) and game.trays.plate.has_point(x.at)), "faces to whistle for")
	game.trays.press(faces[0].at)
	game.trays.drop(faces[0].at)
	check(game.trays.visible and int(faces[0].who) in game.trays.asked, "one is asked and the menu stays")
	game.trays.open("course")
	check(game.trays.visible and game.trays.tools() == 1, "the course can be whistled at")
	game.trays.press(game.trays.chips[0].at)
	game.trays.drop(game.trays.chips[0].at)
	check(!game.trays.visible, "everybody, and the menu closes")
	# "Show me" on the new tasks leads to where they are done.
	for to: String in ["teeth", "exam", "pals"]:
		for r: Dictionary in game.s.residents:
			if r.has("life") and r.life.has("health"):
				r.life.health.merge({"teeth": 60, "exam": 0}, true)
		await game.act("tasks")
		await quiet()
		await game.act("goto:" + to)
		await quiet()
		check((game.trays.visible and game.trays.chips.any(func(x): return x.id == "call")) if to == "pals" else (salon.visible and salon.tab == "health"), "the way to " + to)
		game.trays.close()
		await game.act("close")
		await quiet()
	print("PASS clinic • four mishaps, teeth, ears, check-up, tablet, cupboard, catnip and friends")
	quit()
