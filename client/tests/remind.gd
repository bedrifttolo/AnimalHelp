extends SceneTree
# Notes from the phone: the rules checked hour by hour over a month in several time zones, a long absence, the question
# that comes once, and the switch in the settings.
const R = preload("res://domain/reminders.gd")
const NAMES := ["Tilly", "Basil", "Pip"]
const T0 := 1766000000
const ZONES := [0, 3600, 7200, -28800, 20700, 46800, -36000]
var seen := {}
var folder := ProjectSettings.globalize_path("res://../.local/remind/")


func _initialize() -> void:
	start.call_deferred()


func names(i: int) -> String:
	return NAMES[i % 3]


# Every rule that holds for any plan.
func fair(p: Array, now: int, zone: int, past: Array) -> void:
	var all := past.duplicate()
	for n: Dictionary in p:
		var local := posmod(int(n.at) + zone, 86400) / 3600.0
		ok(local >= 9 and local < 20, "quiet hours %.1f" % local)
		ok(n.at >= now + 1800, "too soon")
		ok(n.title != "" and n.text != "" and !("%" in n.title + n.text), "words")
		ok(!all.any(func(t): return absi(t - n.at) < 5 * 3600), "too close")
		all.append(n.at)
		ok(all.filter(func(t): return R.day(t, zone) == R.day(n.at, zone)).size() <= 2, "more than two in a day")
		seen[n.text] = true
	ok(p.size() <= 14, "%d planned" % p.size())
	ok(p.all(func(n): return n.at < now + 15 * 86400), "still talking after two weeks")


func start() -> void:
	for zone: int in ZONES:
		var past: Array = []
		var planned: Array = []
		var days := {}
		for hour in 24 * 30:
			var now: int = T0 + hour * 3600
			past += planned.filter(func(n): return n.at <= now).map(func(n): return n.at)
			planned = planned.filter(func(n): return n.at > now)
			for t: int in past:
				days[R.day(t, zone)] = true
			if hour % 4 == 1:
				continue
			var s := {
				"jobs": [{"id": 5, "end": now + 5400}] if hour % 5 == 0 else [],
				"sites": [{"k": "doghouse", "x": 1, "z": 1, "end": now + 4000}] if hour % 6 == 0 else [],
				"residents": [{"step": 9, "until": now + 7000, "caseNo": 4}, {"step": 10, "caseNo": 5}] if hour % 3 == 0 else [],
				"album": [{"read": false, "send": now + 9000, "index": 1, "kind": "memory"}, {"read": false, "send": now - 5, "index": 2}],
				"fest": {"next": "easter", "at": T0 + 9 * 86400},
				"today": {},
				"farm": {"beds": [0, {"g": "oats", "end": now + 2400}], "posts": {"pot": {"q": [{"g": "mash", "end": now + 3000}]}, "net": {"next": 1}}, "ferry": {"leave": 0, "at": now + 4000}} if hour % 7 else {}
			}
			R.Lang.use(["en", "nb", "pl"][hour % 3])
			planned = R.plan(s, now, zone, past, names)
			fair(planned, now, zone, past)
		ok(days.size() > 20, "%d days" % days.size())
	# Away for good, with nothing happening: four quiet hellos, then silence. Whatever the hour the player left.
	R.Lang.use("en")
	for zone: int in ZONES:
		for hour in 24:
			var now: int = T0 + hour * 3600
			var p: Array = R.plan({"today": {}, "residents": [{"step": 10, "caseNo": 0}, {"step": 12, "caseNo": 1}]}, now, zone, [], names)
			fair(p, now, zone, [])
			ok(p.size() == 4, "%d hellos" % p.size())
			ok(p[0].at / 86400 > now / 86400, "tasks are new")
			ok(p[2].text.begins_with("Tilly and"), p[2].text)
	ok(R.plan({}, T0, 0, [], names).is_empty(), "nothing to say")
	ok(!R.plan({"farm": {"beds": [{"end": T0 + 60}]}}, T0, 0, [], names).any(func(n): return "garden" in n.text), "never for the next minutes")
	# The nicest first: the ripe garden does not take the place of the finished house.
	var two: Array = R.plan({"jobs": [{"id": 5, "end": 1766059200 + 7200}], "farm": {"beds": [{"end": 1766059200 + 3600}]}}, 1766059200, 0, [], names)
	ok("finished" in two[0].text and !two.any(func(n): return "garden" in n.text), "the nicest first")
	await question()
	print("PASS reminders • two a day, 9 to 20, silent after two weeks, ", seen.size(), " texts: ", ", ".join(seen.keys().slice(0, 4)))
	quit()


# In the game: asked once, not again after an answer, and the settings follow.
func question() -> void:
	var game: Node = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	for k in ["norsk", "polski"]:
		if OS.get_cmdline_user_args().has(k):
			game.speak({"norsk": "nb", "polski": "pl"}[k])
	await game.act("skip")
	await create_timer(1.5).timeout
	ok(game.menu != "remind", "not where the phone cannot do it")
	game.hush = true
	game.asks_notes = true
	var tries := 0
	while game.menu != "remind" and tries < 200:
		tries += 1
		game.s.jobs = [{"id": 5, "start": game.api.now(), "end": game.api.now() + 7200}]
		await create_timer(.05).timeout
	ok(game.menu == "remind" and !game.remind, "the question comes")
	await shot("question")
	await game.act("close")
	await create_timer(1.3).timeout
	ok(game.menu == "" and !game.remind, "closing is not a yes, and it does not come straight back")
	await game.act("remind:yes")
	ok(game.remind and game.menu == "", "yes")
	game.plan_notes()
	var list: Array = game.prefs.get_value("prefs", "notes_next", [])
	ok(!list.is_empty() and list.all(func(t): return t > game.api.now()), "planned %s" % str(list))
	# One of them went off while the player was away: remembered, so the day is not filled up again.
	game.prefs.set_value("prefs", "notes_next", [game.api.now() - 600, game.api.now() + 9000])
	game.clear_notes()
	ok(game.prefs.get_value("prefs", "notes_past", []).size() == 1 and game.prefs.get_value("prefs", "notes_next", []).is_empty(), "back again")
	await game.act("settings")
	await shot("settings")
	await game.act("remind")
	ok(!game.remind and game.menu == "settings", "off again")
	await game.act("remind:no")
	game.prefs.set_value("prefs", "notes_ask", 0)
	await game.act("close")
	await create_timer(1.3).timeout
	ok(game.menu == "", "no means no")


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	DirAccess.make_dir_recursive_absolute(folder)
	await create_timer(.7).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + "-" + R.Lang.code + ".png")


func ok(yes: bool, what: String) -> void:
	if !yes:
		printerr("ERROR: reminders ", what)
		quit(1)
