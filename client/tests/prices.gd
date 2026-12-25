extends SceneTree
# Paying with coins or diamonds, tapped on the real buttons: decor, toys and clothes, a new island, animal haircuts and an
# outfit for the player. Diamonds leave the purse, coins stay, and premium things show one price only. Pictures in .local/prices.
var game: Node
var wrong := 0
var folder := ProjectSettings.globalize_path("res://../.local/prices/")


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		wrong += 1
		printerr("ERROR: prices • ", what)


func wait(t := .3) -> void:
	await create_timer(t).timeout
	while game.busy or game.sending:
		await process_frame


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func buttons(from: Node) -> Array:
	return from.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and !b.is_queued_for_deletion())


# The first button whose action begins with this, pressed twice when it asks to be sure.
func tap(prefix: String, what: String, times := 2) -> bool:
	for b: Button in buttons(game.windows):
		if String(b.get_meta("action", "")).begins_with(prefix) and !b.has_meta("lack"):
			for i in times:
				if is_instance_valid(b):
					b.pressed.emit()
			await wait(.5)
			return true
	check(false, "no button for " + what)
	return false


func purse(what: String, before: Array) -> void:
	check(int(game.s.gems) < before[1] and int(game.s.coins) >= before[0], "%s: coins %d → %d, diamonds %d → %d" % [what, before[0], int(game.s.coins), before[1], int(game.s.gems)])


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var profile := "prices"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("profile="):
			profile = a.get_slice("=", 1)
	var ok := ConfigFile.new()
	for k in ["terms", "privacy"]:
		ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
	ok.save("user://" + profile + ".legal")
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy or game.s.is_empty():
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.hush = true
	await game.act("skip")
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 30 6" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]])
	await game.act("load")
	await wait()
	var w: Control = game.windows
	var now := func(): return [int(game.s.coins), int(game.s.gems)]
	for t: Array in [["toys", "?do:gem:"], ["wear", "?do:gem:"], ["island", "?gem:"]]:
		w.tab = t[0]
		await game.act("shop")
		await wait()
		shot(t[0])
		var before: Array = now.call()
		if await tap(t[1], t[0]):
			purse(t[0], before)
	w.tab = "green"
	await game.act("shop")
	await wait()
	shot("decor")
	var before: Array = now.call()
	if await tap("?take:", "decor"):
		purse("decor", before)
	await game.act("close")
	# Beside an animal: a toy with the corner button, and a haircut.
	var pets: Array = game.s.residents.filter(func(c): return c.has("life")).map(func(c): return int(c.caseNo))
	var room: Control = game.care_room
	for t: Array in [["play", "shop:"], ["clothes", "shop:"], ["clip", "cut:"]]:
		game.salon(pets[0], t[0])
		await wait(1.0)
		shot("room-" + t[0])
		var chips: Array = buttons(room.list).filter(func(b): return b.icon and b.get_parent() is Button)
		if chips.is_empty():
			# Everything that fits this animal may be owned already.
			check(buttons(room.list).all(func(b): return "coin" not in str(b.find_children("*", "TextureRect", true, false).map(func(p): return p.texture.resource_path if p.texture else ""))), "a price in coins without a corner button in " + t[0])
			continue
		before = now.call()
		chips[0].pressed.emit()
		await wait(.2)
		check(int(game.s.gems) == before[1], t[0] + " was bought without asking")
		shot("room-%s-sure" % t[0])
		chips = buttons(room.list).filter(func(b): return b.icon and b.get_parent() is Button)
		chips[0].pressed.emit()
		if t[0] == "clip":
			room.finish()
		await wait(.7)
		purse(t[0], before)
	await game.act("close")
	await game.act("me")
	await wait(1.0)
	var m: RefCounted = w.mirror
	check(m != null, "no mirror")
	if m:
		m.page = "clothes"
		var all: Dictionary = m.Robe.ALL
		for slot: String in ["top", "low", "shoe"]:
			for k: String in all:
				if all[k].get("slot", "") == slot and int(all[k].price) > 0 and int(all[k].level) <= 30 and String(all[k].get("feast", "")) == "":
					m.draft[slot] = k
					break
		m.fill()
		await wait(.6)
		shot("me")
		before = now.call()
		if await tap("?mirror:buygems", "a whole outfit"):
			await wait(1.0)
			purse("outfit", before)
			check(m.missing().is_empty(), "the outfit was not bought: %s" % [m.missing()])
	if !wrong:
		print("PASS prices • premium for diamonds, the rest for coins or diamonds")
	quit(mini(wrong, 1))
