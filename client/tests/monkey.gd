extends SceneTree
# A child with quick fingers: taps every button there is and everything on the island, in any order, and drags whatever
# can be dragged. Nothing may crash, hang, be out of reach or have no way out, and an open button may not lead to a no.
# level=<n> animals=<n> fine=<fine|full|empty> lang=<en|nb|pl> size=<wide>x<high> secs=<n> seed=<n> only=<window>
var game: Node
var dice := RandomNumberGenerator.new()
var used := {}
var menus := {}
var noes := {}
var bad := {}
var asked := []
var taps := 0
var last := ""
var lost := 0


func _initialize() -> void:
	start.call_deferred()


func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.substr(k.length() + 1)
	return d


# The button is still there, open and in the same place. It may have been taken away since, so it has no type here.
func still(b: Variant, was: String, middle: Vector2) -> bool:
	return (
		is_instance_valid(b) and !b.is_queued_for_deletion() and b.is_visible_in_tree() and !b.disabled and game.menu == was
		and b.get_global_rect().get_center().distance_to(middle) < 4 and !game.top.get_global_rect().has_point(middle)
	)


func wrong(what: String) -> void:
	bad[what] = int(bad.get(what, 0)) + 1


func press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e, true)


func move(at: Vector2, from: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.relative = at - from
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(e, true)


func tap(at: Vector2) -> void:
	taps += 1
	press(at, true)
	await process_frame
	press(at, false)
	await process_frame


func swipe(from: Vector2, to: Vector2, steps := 9) -> void:
	taps += 1
	press(from, true)
	var old := from
	for i in steps:
		await process_frame
		var at := from.lerp(to, (i + 1) / float(steps)) + Vector2(0, sin(i * 1.7) * 9)
		move(at, old)
		old = at
	press(old, false)
	await process_frame


# Everything is quiet again, or something hangs.
func calm() -> void:
	var until := Time.get_ticks_msec() + 9000
	while game.busy or game.sending:
		await process_frame
		if Time.get_ticks_msec() > until:
			wrong("still waiting after " + last)
			return
	await process_frame


# Not here: other people's web pages, signing in, and what is meant to throw the shelter away.
func off(b: BaseButton) -> bool:
	var with := str(b.get_meta("action", ""))
	for c: Dictionary in b.pressed.get_connections():
		with += " " + str(c.callable.get_bound_arguments())
	for k in ["legal:", "site:", "signin:", "erase", "openother", "enter", "second", "withpassword", "lang", "practice"]:
		if k in with:
			return true
	return false


func called(b: BaseButton) -> String:
	var with := str(b.get_meta("action", "")).left(40)
	for c: Dictionary in b.pressed.get_connections():
		if !c.callable.get_bound_arguments().is_empty():
			with = str(c.callable.get_bound_arguments()[0]).left(40)
	var face: String = b.icon.resource_path.get_file() if b is Button and b.icon else ""
	return "%s • %s" % [game.menu if game.menu != "" else "island", with if with != "" else "%s %s%s" % [b.get("text"), face, Vector2i(b.global_position) if face == "" and str(b.get("text")) == "" else ""]]


# Inside a list that scrolls, a card may be cut by the edge. Anywhere else everything has to be on the screen.
func scrolled(c: Control) -> ScrollContainer:
	var p := c.get_parent()
	while p:
		if p is ScrollContainer:
			return p
		p = p.get_parent()
	return null


func look(all: Array) -> void:
	var view := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	for c: Control in all:
		var r := c.get_global_rect()
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			# Only the letters count, not the empty room around them.
			var w: float = c.get_theme_font("font").get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			var x: float = r.position.x + (r.size.x - w) * {HORIZONTAL_ALIGNMENT_CENTER: .5, HORIZONTAL_ALIGNMENT_RIGHT: 1.0}.get(c.horizontal_alignment, 0.0)
			r = Rect2(x, r.position.y, w, r.size.y)
		# The island behind a window has been looked at already.
		if game.menu != "" and game.hud.is_ancestor_of(c):
			continue
		var where := "%s: " % (game.menu if game.menu != "" else "island")
		var list := scrolled(c)
		if list == null and !view.grow(3).encloses(r) and r.size.x > 4:
			wrong("%soff the screen: %s %s" % [where, str(c.get("text")).left(40) if c.get("text") != null else c.name, r])
		if c is Label:
			var l: Label = c
			if l.text != "" and l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.get_visible_line_count() < l.get_line_count() and l.max_lines_visible < 0:
				wrong("%scut text: %s" % [where, l.text.left(60)])
			elif l.clip_text and l.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING and l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x > l.size.x + 2:
				wrong("%scut text: %s" % [where, l.text.left(60)])
		elif c is Button:
			var b: Button = c
			if b.text != "" and b.clip_text:
				var room := b.size.x - (b.get_theme_constant("icon_max_width") if b.icon else 0) - 8
				if b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x > room:
					wrong("%scut button: %s" % [where, b.text.left(60)])


func seen() -> Array:
	return root.find_children("*", "Control", true, false).filter(func(c): return c.is_visible_in_tree() and (c is BaseButton or c is Label) and c.modulate.a > .05)


func start() -> void:
	dice.seed = int(arg("seed", "1"))
	var ok := ConfigFile.new()
	for k in ["terms", "privacy"]:
		ok.set_value("legal", k, preload("res://views/legal.gd").VERSION)
	ok.save("user://" + arg("profile", "x") + ".legal")
	var wide := arg("size", "1404x648").split("x")
	root.size = Vector2i(int(wide[0]), int(wide[1]))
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
	var out := []
	OS.execute("/bin/sh", ["-lc", "cd '%s' && node tools/seed.mjs %s %s %s %s" % [ProjectSettings.globalize_path("res://..").simplify_path(), game.s.friendCode, arg("level", "20"), arg("animals", "8"), arg("fine", "")]], out, true)
	await game.act("load")
	preload("res://domain/lang.gd").code = arg("lang", "en")
	game.draw_ui()
	game.api.answered.connect(func(action: String, code: String):
		asked.append(action.get_slice(":", 0))
		if code not in ["OK", "REPLAY"] and action != "load":
			var k := "%s → %s (after %s)" % [action.left(50), code, last]
			if "build:" in action:
				k += " level %d, built %s, jobs %s, %s" % [game.current_level(), game.s.built.get(action.get_slice(":", action.get_slice_count(":") - 1), 0), game.s.jobs.map(func(j): return [j.id, j.end - game.api.now()]), " < ".join(asked.slice(-5))]
			noes[k] = int(noes.get(k, 0)) + 1)
	var until := Time.get_ticks_msec() + int(arg("secs", "30")) * 1000
	var stay := 0
	var before := ""
	while Time.get_ticks_msec() < until:
		await calm()
		menus[game.menu] = int(menus.get(game.menu, 0)) + 1
		stay = stay + 1 if game.menu == before else 0
		before = game.menu
		var all := seen()
		look(all)
		# Behind an open window nothing can be reached, and the row of test buttons at the top is not in the game.
		var open: Array = all.filter(func(c): return c is BaseButton and !c.disabled and !off(c) and !game.top.is_ancestor_of(c) and (!game.windows.visible or game.windows.is_ancestor_of(c)) and (!game.card.visible or game.card.is_ancestor_of(c) or !game.card.get_global_rect().has_point(c.get_global_rect().get_center())))
		# What has been tapped least comes first.
		var best: BaseButton = null
		var least := INF
		for b: BaseButton in open:
			var list := scrolled(b)
			if list and !list.get_global_rect().has_point(b.get_global_rect().get_center()):
				continue
			var n: float = float(used.get(called(b), 0)) + dice.randf() * .9
			if n < least:
				least = n
				best = b
		if game.menu != "" and stay > 14:
			# Long enough here. There has to be a way out.
			last = "leaving " + game.menu
			var from: String = game.menu
			for i in 4:
				if game.menu != from:
					break
				var cross: BaseButton = game.windows.cross if game.windows.visible else game.care_room.cross if game.menu == "salon" else null
				if cross and cross.is_visible_in_tree():
					await tap(cross.get_global_rect().get_center())
				else:
					for b: BaseButton in open:
						if is_instance_valid(b) and (called(b).ends_with("harbor") or called(b).ends_with("close") or called(b).ends_with("done") or called(b).ends_with("putback")):
							await tap(b.get_global_rect().get_center())
							break
				await calm()
			if game.menu == from and stay > 60:
				wrong("no way out of " + from)
				await game.act("close")
			continue
		if game.menu == "" and game.trays.visible and dice.randf() < .7:
			# A tool from the tray, over what it is for and a little further.
			var t: Control = game.trays
			if !t.chips.is_empty():
				var chip: Dictionary = t.chips[dice.randi() % t.chips.size()]
				var to: Vector2 = t.anchor()
				last = "tray %s %s" % [t.key.get_slice(":", 0).rstrip("0123456789"), chip.id]
				used[last] = int(used.get(last, 0)) + 1
				await swipe(chip.at, to, 14)
				if t.visible and t.held >= 0:
					wrong("a tool that stays in the hand: " + last)
				continue
		if game.menu == "" and game.village.visible and (best == null or dice.randf() < .55):
			var view := root.get_visible_rect().size
			var at := Vector2(dice.randf_range(60, view.x - 60), dice.randf_range(110, view.y - 70))
			if !game.marks.list.is_empty() and dice.randf() < .5:
				var spot: Vector2 = game.marks.where(game.marks.list[dice.randi() % game.marks.list.size()])
				if spot != Vector2.INF and Rect2(Vector2.ZERO, view).has_point(spot):
					at = spot - Vector2(0, 26)
			last = "the island"
			if dice.randf() < .8:
				await tap(at)
			else:
				await swipe(at, at + Vector2(dice.randf_range(-300, 300), dice.randf_range(-160, 160)))
			for i in 3:
				await process_frame
			continue
		if best == null:
			await process_frame
			continue
		last = called(best)
		used[last] = int(used.get(last, 0)) + 1
		var hit := [false]
		var note := func(): hit[0] = true
		best.pressed.connect(note, CONNECT_ONE_SHOT)
		var middle := best.get_global_rect().get_center()
		var was: String = game.menu
		await tap(middle)
		if !hit[0] and still(best, was, middle):
			# An answer can redraw the window under the finger. Anybody taps again; the second time it has to work.
			lost += 1
			await calm()
			if !hit[0] and still(best, was, middle):
				await tap(middle)
		if !hit[0] and still(best, was, middle):
			var over := root.gui_get_hovered_control()
			wrong("cannot be tapped: %s, under %s" % [last, "%s in %s %s" % [over.get("text") if over is Button or over is Label else over.get_class(), over.get_parent().get_class(), over.get_global_rect()] if over else "nothing"])
		if is_instance_valid(best) and best.pressed.is_connected(note):
			best.pressed.disconnect(note)
	await calm()
	print("menus ", menus.keys())
	print("asked ", asked.size(), " ", asked.reduce(func(d, k): d[k] = d.get(k, 0) + 1; return d, {}))
	for k: String in noes:
		print("NO %d × %s" % [noes[k], k])
	for k: String in bad:
		print("BAD %d × %s" % [bad[k], k])
	# One or two are bad luck. More would be a window that is redrawn too often.
	if lost > 3:
		wrong("%d taps were lost" % lost)
	print("lost ", lost)
	if bad.is_empty() and noes.is_empty():
		print("PASS monkey • %d taps, %d different buttons, %d windows" % [taps, used.size(), menus.size()])
	else:
		printerr("ERROR: monkey • %d taps, %d different buttons, %d windows" % [taps, used.size(), menus.size()])
	quit(0 if bad.is_empty() and noes.is_empty() else 1)
