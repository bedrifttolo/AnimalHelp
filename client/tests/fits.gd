extends SceneTree
# Every window with every tab, in three languages, with small and large letters, on a phone, an old phone and a tablet:
# all of it has to be on the screen, and the cross can be tapped.
const Look = preload("res://views/theme.gd")
const Lang = preload("res://domain/lang.gd")
const SIZES = [Vector2i(1152, 648), Vector2i(1404, 648), Vector2i(1152, 864)]
var game: Node
var wrong := {}


func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.substr(k.length() + 1)
	return d


func fault(what: String) -> void:
	wrong[what] = int(wrong.get(what, 0)) + 1


func inside_list(c: Node) -> bool:
	var p := c.get_parent()
	while p:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func look(name_: String) -> void:
	for i in 2:
		await process_frame
	var w: Control = game.windows
	if !w.visible:
		fault(name_ + ": does not open")
		return
	var view := root.get_visible_rect().size
	var where := "%s %s%s %dx%d" % [name_, Lang.code, " large" if Look.large else "", view.x, view.y]
	var f: Rect2 = w.frame.get_global_rect()
	if f.position.y < 0 or f.end.y > view.y or f.position.x < 0 or f.end.x > view.x:
		fault("%s: %s" % [where, f])
	if w.frame.scale.x < .8:
		fault("%s: only %.2f of its size" % [where, w.frame.scale.x])
	var cross: Rect2 = w.cross.get_global_rect()
	if !Rect2(Vector2.ZERO, view).encloses(cross):
		fault("%s: the cross is at %s" % [where, cross])
	for b: Button in w.frame.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and !inside_list(b) and !f.grow(4).encloses(b.get_global_rect()):
			fault("%s: %s sticks out, %s of %s" % [where, b.text, b.get_global_rect(), f])
	seen += 1


var seen := 0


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
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s 24 9" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode]], [], true)
	await game.act("load")
	var w: Control = game.windows
	var who: int = int(game.s.residents.filter(func(c): return int(c.caseNo) % 10 not in [3, 8, 9] and !c.get("partner", false))[0].caseNo)
	for size_: Vector2i in SIZES:
		root.size = size_
		for big in [false, true]:
			Look.large = big
			game.hud.setup_text()
			for l in ["en", "nb", "pl"]:
				Lang.code = l
				for m in ["tasks", "badges", "barn", "ferry", "orders", "families", "adopthere", "crowd", "nursery", "arrivals", "gems", "friends", "settings", "remind", "account", "howto", "me", "nation", "house", "shop"]:
					# Two families and the player side by side, and the window from the care room with nobody at the door.
					game.s.erase("family")
					game.chosen = who
					if m == "families":
						game.s.family = {"no": 3, "who": 12, "picks": [who], "until": game.api.now() + 9000, "offers": [
							{"p": {"n": 2, "f": 4, "m": 12, "w": 1, "h": 1, "c": 3, "d": 3, "q": 3}, "fit": 91, "why": ["pace+", "home+", "yard-", "calm-"], "rate": 1.0, "coins": 1214},
							{"p": {"n": 1011, "f": 24, "m": 7, "w": 4, "h": 3, "c": 5, "d": 0, "q": 4}, "fit": 38, "why": ["pets+", "pace-", "home-"], "rate": 2.1, "rich": 1, "coins": 2449}]}
					var tabs: Array = w.TABS.map(func(q): return q[0]) if m == "shop" else [""]
					for t: String in tabs:
						if t != "":
							w.tab = t
						if m == "house":
							w.building = "h0"
						game.menu = m
						game.draw_ui()
						await look(m + (" " + t if t != "" else ""))
	for k: String in wrong:
		print("%d × %s" % [wrong[k], k])
	if wrong.is_empty():
		print("PASS fits • %d windows looked at" % seen)
	else:
		printerr("ERROR: fits • %d of %d" % [wrong.size(), seen])
	quit(0 if wrong.is_empty() else 1)
