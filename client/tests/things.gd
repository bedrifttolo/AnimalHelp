extends SceneTree
# Every single thing in the shop, put up on the island: it can be drawn, fits its place, has a name in three languages,
# can be tapped, and the animals find their way to everything they can use.
const Lang = preload("res://domain/lang.gd")
const Kit = preload("res://views/village_kit.gd")
const Village = preload("res://views/village.gd")
const Life = preload("res://domain/life.gd")
const AT = [[-13, 3], [-8, 3], [-3, 3], [2, 3], [7, 3], [-13, -5]]
var game: Node
var wrong := []
var lonely := []


func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.substr(k.length() + 1)
	return d


func start() -> void:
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
	game.reduced = true
	await game.act("skip")
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 119 4" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]], [], true)
	await game.act("load")
	var all: Dictionary = game.Ground.Data.CATALOG
	var kinds: Array = all.keys().filter(func(k): return !k.begins_with("f_"))
	kinds.append("f_no")
	for from in range(0, kinds.size(), AT.size()):
		var some: Array = kinds.slice(from, from + AT.size())
		# Only drawn here. The server never hears about it.
		game.s.ground.decor = range(some.size()).map(func(i): return [some[i], AT[i][0], AT[i][1], 0])
		game.s.items = {}
		game.s.sites = []
		for k: String in some:
			game.s.items[k] = 1
		game.menu = ""
		game.draw_ui()
		await process_frame
		for i in some.size():
			var k: String = some[i]
			var it: Dictionary = all[k]
			for l in ["nb", "en", "pl"]:
				Lang.code = l
				if Lang.of(it).strip_edges() == "":
					wrong.append("%s has no name in %s" % [k, l])
			Lang.code = "en"
			if (it.use != "" or Life.Data.HOMES.has(k)) and !game.residents.spots.any(func(o): return o.kind == k):
				# The place may be to blame: a wide thing next to a house. Then it gets the middle of the lawn to itself.
				lonely.append(k)
			game.trays.open("d%d" % i)
			if !game.trays.visible or game.trays.chips.is_empty():
				wrong.append("%s cannot be tapped" % k)
			game.trays.close()
			if k == "gravel" or k == "f_no":
				continue
			var box: AABB = Kit.mesh(Village.model_of(game.s.ground, "d%d" % i, {})).get_aabb()
			# Crowns and roofs may lean over the edge a little. The thing itself stays on its own ground.
			if box.size.x > int(it.w) + 1.0 or box.size.z > int(it.d) + 1.0:
				wrong.append("%s is %.2f × %.2f on %d × %d" % [k, box.size.x, box.size.z, it.w, it.d])
	for k: String in lonely:
		game.s.ground.decor = [[k, -8, 3, 0]]
		game.draw_ui()
		await process_frame
		if !game.residents.spots.any(func(o): return o.kind == k):
			wrong.append("%s cannot be reached by the animals" % k)
	if game.residents.circuit.is_empty():
		wrong.append("the course is gone")
	# What comes by itself with the level is never offered as something to build.
	for lvl in range(1, 121):
		for id in range(2, 51):
			var it: Dictionary = game.Levels.ALL[id - 1]
			var u: Dictionary = game.Life.upgrade({"xp": game.Life.xp_at(lvl), "built": {}, "jobs": [], "coins": 1e9, "house": 99}, id)
			if u.can and int(it.cost) == 0 or !u.can and int(it.cost) > 0 and lvl >= int(u.level) and u.tier < 7:
				wrong.append("building %d at level %d" % [id, lvl])
	for w: String in wrong:
		print("× ", w)
	if wrong.is_empty():
		print("PASS things • %d kinds put up, named, tapped and reached" % kinds.size())
	else:
		printerr("ERROR: things • %d" % wrong.size())
	quit(0 if wrong.is_empty() else 1)
