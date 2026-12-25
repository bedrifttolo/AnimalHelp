extends SceneTree
# Every job in the care room and every kind of toy, done with finger movements. Nothing may jump from one frame to the next.
# part=care, part=toys or part=gym (everything in the playroom, tapped with a finger, by a dog and by a cat; who=dog, who=cat, only=pool,pit).
var game: Node
var room: Control
var wrong := 0
var worst := 0.0
var before := .016
var old_pet := Vector3.INF
var old_turn := 0.0
var old_toy := Vector3.INF
var folder := ProjectSettings.globalize_path("res://../.local/touch/")


func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.get_slice("=", 1)
	return d


func fail(what: String) -> void:
	wrong += 1
	printerr("ERROR: touch • ", what)


func press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	room._input(e)


func drag(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	room._input(e)


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


# One frame, and how far things moved in it.
func frame(what: String) -> void:
	await process_frame
	# The picture on the screen belongs to the frame before, so the longer of the two counts.
	var now := maxf(.016, minf(.1, root.get_process_delta_time()))
	var dt := maxf(now, before)
	before = now
	var pet: Node3D = game.actor
	if old_pet != Vector3.INF:
		var step: float = pet.position.distance_to(old_pet)
		worst = maxf(worst, step)
		if step > 5.0 * dt + .06:
			fail("%s: the animal jumped %.2f m" % [what, step])
		if absf(angle_difference(pet.rotation.y, old_turn)) > 8 * dt + .12:
			fail("%s: the animal spun %.2f" % [what, absf(angle_difference(pet.rotation.y, old_turn))])
	if room.toy.visible and old_toy != Vector3.INF:
		var step: float = room.toy.global_position.distance_to(old_toy)
		# In the hand it goes as fast as the finger. On its own it must not jump.
		if step > 7.0 * dt + .10 and !room.play.held:
			fail("%s: the toy jumped %.2f m" % [what, step])
	old_pet = pet.position
	old_turn = pet.rotation.y
	old_toy = room.toy.global_position if room.toy.visible else Vector3.INF


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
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
	game.hush = true
	game.reduced = false
	await game.act("skip")
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 6" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]])
	await game.act("load")
	room = game.care_room
	room.by_hand = true
	var pets: Array = game.s.residents.filter(func(c): return c.has("life") and !c.get("partner", false)).map(func(c): return int(c.caseNo))
	if arg("part", "care") == "care":
		await care(pets)
	elif arg("part", "care") == "gym":
		await gym(pets, arg("only", "").split(",", false))
	else:
		await toys(pets, arg("only", "").split(",", false))
	if !wrong:
		print("PASS touch • %s, largest step of the animal in one frame %.3f m" % [arg("part", "care"), worst])
	quit(mini(wrong, 1))


func settle(n := 40) -> void:
	old_pet = Vector3.INF
	old_toy = Vector3.INF
	for i in n:
		await process_frame


func care(pets: Array) -> void:
	var done := 0
	var meal: String = game.Life.at_hand(game.s, ["food"], game.feline(pets[0]))
	var treats: Array = game.Life.meals(game.s, ["treat"], game.feline(pets[0]), 30).filter(func(k): return int(game.Farm.have(game.s, k)) > 0)
	var jobs := [["bath", "wash:"], ["bath", "comb"], ["clip", "cut:natural"], ["health", "paws"], ["health", "shot"], ["health", "cuddle"], ["food", "feed:" + meal]]
	if !treats.is_empty():
		jobs.append(["food", "feed:" + treats[0]])
	for it: Array in jobs:
		# Somebody who needs it. A full, clean or neat animal says no.
		var ask: Array = {"wash": ["bath", ""], "comb": ["comb", ""], "cut": ["clip", "natural"], "paws": ["nails", ""], "shot": ["vax", ""], "feed": ["feed", it[1].get_slice(":", 1)]}.get(it[1].get_slice(":", 0), [])
		var who: int = pets[0]
		if !ask.is_empty():
			who = -1
			for p: int in pets:
				if game.Life.refuses(game.resident(p), ask[0], ask[1], game.api.now()) == "" and (ask[1] == "" or ask[0] == "clip" or game.Life.Data.MEALS[ask[1]].get("who", "any") in ["any", "cat" if game.feline(p) else "dog"]):
					who = p
					break
			if who < 0:
				print("nobody needs ", it[1])
				continue
			done += 1
		game.salon(who, it[0])
		await settle()
		room.begin(it[1], room.list)
		if room.job.is_empty():
			fail(it[1] + " was refused by one who needs it")
			continue
		var kind: String = room.job.kind
		var t := 0
		shot("%s-0" % kind)
		press(Vector2(900, 200), true)
		while !room.job.is_empty() and t < 1500:
			t += 1
			var i: int = room.first_ring()
			var at: Vector2 = room.at_ring(i)
			if room.rubbing():
				at += Vector2(sin(t * .8) * 34, cos(t * .5) * 12)
			drag(at)
			if kind in ["feed", "wear", "warm"] and t > 30:
				press(at, false)
			if t == 26:
				shot("%s-1" % kind)
			await frame(kind)
		if !room.job.is_empty():
			fail(it[1] + " was never finished")
		press(Vector2(900, 200), false)
		for i in 30:
			await frame(kind + " after")
		shot("%s-2" % kind)
		while room.showing > 0 or game.sending or game.busy:
			await process_frame
	if done < 4:
		fail("only %d kinds of care were tried" % done)
	# Combed a moment ago: no again, no job, and nothing is sent or used.
	var neat: Array = pets.filter(func(p): return game.Life.refuses(game.resident(p), "comb", "", game.api.now()) != "")
	if !neat.is_empty():
		var before := int(game.s.revision)
		game.salon(neat[0], "bath")
		await settle(10)
		room.begin("comb", room.list)
		await settle(10)
		if !room.job.is_empty() or int(game.s.revision) != before:
			fail("combed twice")
	# Let go in the middle of a job, and nothing is sent.
	var rough: Array = pets.filter(func(p): return !neat.has(p))
	game.salon(rough[0], "bath")
	await settle(10)
	room.begin("comb", room.list)
	var rev := int(game.s.revision)
	room.begin("comb", room.list)
	if !room.job.is_empty() or int(game.s.revision) != rev:
		fail("a thing could not be put back")


func toys(pets: Array, only: PackedStringArray) -> void:
	var seen := {}
	for k: String in game.Life.Data.TOYS:
		var it: Dictionary = game.Life.Data.TOYS[k]
		if seen.has(it.how) or !only.is_empty() and it.how not in only:
			continue
		var id := -1
		for p: int in pets:
			if it.who == "any" or it.who == ("cat" if game.feline(p) else "dog"):
				id = p
				break
		if id < 0:
			continue
		seen[it.how] = true
		game.salon(id, "play")
		await settle()
		# Not everybody owns every toy. The movements are the same, and the server's answer is not what is tested here.
		room.start("romp:" + k, "romp", "y_" + k, "", [])
		var b: RefCounted = room.play
		var t := 0
		var until := Time.get_ticks_msec() + 22000
		var middle: Vector2 = room.spot("bite")
		while !room.job.is_empty() and Time.get_ticks_msec() < until:
			t += 1
			var at := middle
			match it.how:
				"chase", "roll":
					var u := t % 90
					at = middle + Vector2(260 - u * 14, -60)
					if b.mode == "hand" and u == 0:
						press(at, true)
					elif b.held and u == 26:
						press(at, false)
				"tug":
					at = room.spot("bite") if b.mode == "hand" else room.spot("bite") + Vector2(120 + 120 * sin(t * .09), 0)
				"hunt":
					at = middle + Vector2(cos(int(minf(t % 130, 60)) * .10) * 230, 90)
				"bat":
					at = room.spot("bite") + Vector2(sin(t * .05) * 40, -30)
				"splash":
					at = middle + Vector2(90, 90)
				_:
					at = room.spot("bite")
			if !b.held and it.how not in ["chase", "roll"]:
				press(at, true)
			drag(at)
			await frame(it.how)
			if t in [40, 110, 200, 320]:
				shot("%s-%d" % [it.how, t])
		if !room.job.is_empty():
			fail("%s was never finished: %s %.2f" % [it.how, b.mode, b.fun])
		press(middle, false)
		for i in 20:
			await frame(it.how + " after")
	print("toys ", seen.keys())


# Every thing in the playroom at its finest stage. The animal walks there, uses it, and comes back by itself.
func gym(pets: Array, only: PackedStringArray) -> void:
	var g: RefCounted = room.gym
	var finest := {"2": 6, "23": 6}
	game.s.built = finest
	var used := {}
	for cat in [false, true]:
		if arg("who", "cat" if cat else "dog") != ("cat" if cat else "dog"):
			continue
		var id := -1
		for p: int in pets:
			if game.feline(p) == cat:
				id = p
				break
		if id < 0:
			fail("no %s to play with" % ("cat" if cat else "dog"))
			continue
		game.salon(id, "play")
		await settle(60)
		shot("gym-%s" % ("cat" if cat else "dog"))
		for f: Array in g.things():
			var kind: String = g.USE[f[2]][0]
			if !only.is_empty() and kind not in only:
				continue
			game.s.built = finest
			# Slide along until it can be reached, the way a finger would.
			var tries := 0
			while g.hit(g.badge(f)) != f[2] or room.on_panel(g.badge(f)) or g.badge(f).x < 60 or g.badge(f).x > root.size.x / root.content_scale_factor - 100:
				var way := 60.0 if g.badge(f).x < 600 else -60.0
				var from := Vector2(1010, 330)
				press(from, true)
				for i in 6:
					drag(from + Vector2(way * (i + 1) / 2, 0))
					await frame("slide")
				press(from + Vector2(way * 3, 0), false)
				for i in 14:
					await frame("slide")
				# The server's answer after three things brings the real buildings back.
				game.s.built = finest
				tries += 1
				if tries > 24:
					break
			var at: Vector2 = g.badge(f)
			press(at, true)
			press(at, false)
			if !g.busy():
				fail("%s did not answer a tap at %s (menu %s, job %s, showing %.1f, on a panel %s, hit %s, look %s, tries %d)" % [f[2], at, game.menu, room.job.get("what", ""), room.showing, room.on_panel(at), g.hit(at), game.room.look, tries])
				continue
			var t := 0
			var until := Time.get_ticks_msec() + 30000
			while g.busy() and !g.homeward and Time.get_ticks_msec() < until:
				t += 1
				await frame("%s %s" % [kind, g.plan[g.step][0] if g.busy() else "end"])
				if t % 60 == 0 and t <= 720:
					shot("gym-%s-%s-%02d" % ["cat" if cat else "dog", kind, t / 60])
			if g.busy() and !g.homeward:
				fail("%s was never finished: step %s" % [kind, g.plan[g.step]])
				g.away()
			used[kind] = true
			if game.actor.scale.distance_to(g.big) > .04:
				fail("%s left the animal in another size" % kind)
		while g.busy():
			await frame("home")
	print("gym ", used.keys())
