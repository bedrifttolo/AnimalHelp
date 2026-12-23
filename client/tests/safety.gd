extends SceneTree
# The question about counting, the check for grown-ups, the spending limit, reporting a player, larger text, and that
# nothing is counted or sent before a yes.
var game: Node
var other := preload("res://services/session.gd").new()
var lang := "nb"
var folder := ""
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .6) -> void:
	if !seen:
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: safety ", what, " • ", game.menu, " • ", game.error_text)
		quit(1)


func solve() -> void:
	for k in str(game.grown.sum.x * game.grown.sum.y):
		await game.act("key:" + k)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame


func start() -> void:
	for k in ["english", "polski"]:
		if OS.get_cmdline_user_args().has(k):
			lang = {"english": "en", "polski": "pl"}[k]
	folder = ProjectSettings.globalize_path("res://../.local/safety/%s/" % lang)
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.speak(lang)
	var t: Node = game.tracker
	await game.act("skip")
	# Nothing before the answer.
	await create_timer(.5).timeout
	check(t.answer == "" and t.counts.is_empty() and t.seen.is_empty() and !FileAccess.file_exists(t.path()), "nothing is counted before the answer")
	game.asks = true
	var tries := 0
	while game.menu != "counting" and tries < 200:
		tries += 1
		await create_timer(.05).timeout
	check(game.menu == "counting", "the question comes")
	await shot("counting")
	await game.act("close")
	await create_timer(1.3).timeout
	check(game.menu == "" and t.answer == "", "closing is not an answer, and it is not asked twice")
	await game.act("count:no")
	await create_timer(.3).timeout
	check(t.answer == "no" and t.counts.is_empty() and game.menu == "", "no means no")
	game.hush = true
	await game.act("settings")
	await shot("settings")
	await game.act("counting")
	await game.act("count:yes:again")
	check(t.answer == "yes" and game.menu == "settings", "changed to yes")
	await create_timer(.4).timeout
	check(t.seen.has("step:00_play"), "first step")
	t.fault("Test fault at res://x.gd:1")
	while t.sending:
		await process_frame
	await t.send()
	check(t.faults.is_empty() and !t.counts.has("step:00_play"), "sent and forgotten")
	# Gone without a goodbye is told next time, an ordinary goodbye is not.
	for fell in [true, false]:
		t.note("shop")
		if !fell:
			t.rest()
		var next := preload("res://services/tracker.gd").new()
		next.api = game.api
		next.open()
		check(next.faults.size() == int(fell) and (!fell or next.faults[0].where == "shop"), "closed without warning %s" % fell)
		OS.remove_logger(next.ear)
		next.ear = null
		next.answer = "no"
		next.free()
	await game.act("counting")
	await game.act("count:no:again")
	check(t.answer == "no" and t.counts.is_empty() and t.seen.is_empty(), "a no wipes it")
	# Bigger letters.
	await game.act("large")
	await game.act("settings")
	await shot("settings-large")
	for m in ["shop", "tasks", "crowd", "friends", "gems", "arrivals", "howto"]:
		await game.act(m)
		await shot(m + "-large", .4)
	await game.act("close")
	await shot("yard-large")
	await game.act("large")
	# A purchase needs a grown-up, then room in the month.
	var packs: Array = game.shop_counter.PACKS
	var gems := int(game.s.gems)
	await game.act("gems")
	await shot("gems")
	await game.act("buygems:" + packs[0].sku)
	check(game.menu == "gate" and int(game.s.gems) == gems, "asks for a grown-up")
	await shot("gate")
	await game.act("key:x")
	for i in 3:
		for k in "999".left(str(game.grown.sum.x * game.grown.sum.y).length()):
			await game.act("key:" + k)
	check(game.grown.closed_until > game.api.now() and !game.grown.grown(), "three wrong answers close it")
	await shot("closed", .3)
	game.grown.closed_until = 0
	await solve()
	var waited := 0
	while int(game.s.gems) == gems and waited < 100:
		waited += 1
		await create_timer(.05).timeout
	check(int(game.s.gems) == gems + int(packs[0].gems) and !game.grown.grown(), "one answer, one purchase")
	check(int(game.s.purse.spent) == int(packs[0].nok), "counted in the month")
	await game.act("purse")
	check(game.menu == "gate", "the limit is behind the check")
	await solve()
	check(game.menu == "purse", "the page for grown-ups")
	await game.act("limit:5000")
	check(int(game.s.purse.limit) == 700 and int(game.s.purse.next.limit) == 5000, "a raise waits")
	await shot("purse")
	await game.act("limit:0")
	check(int(game.s.purse.limit) == 0 and !game.s.purse.has("next"), "a cut counts at once")
	await game.act("buygems:" + packs[0].sku)
	await create_timer(.6).timeout
	check(game.menu == "purse" and game.grown.note != "", "over the limit nothing is bought")
	# The shelter page is empty until there is an agreement.
	await game.grown.fetch()
	check(game.grown.partner.is_empty(), "no partner is shown")
	if seen:
		game.grown.partner = {"name": "Eksempel", "percent": 10, "given": 0, "url": "https://example.org", "animals": [{"name": "Luna", "age": "3", "nb": "Rolig hund som liker lange turer.", "en": "A calm dog who loves long walks.", "pl": "Spokojna suczka, lubi długie spacery.", "url": "https://example.org"}]}
		await game.act("gems")
		await shot("gems-partner")
		await game.act("partner")
		await shot("partner")
		game.grown.partner = {}
	# Reporting.
	root.add_child(other)
	other.profile = game.api.profile + "-friend"
	var theirs: Dictionary = (await other.send("load", 0)).state
	theirs = (await other.send("skip", int(theirs.revision))).state
	check((await other.social("invite", game.s.friendCode, int(theirs.revision))).code == "OK", "invited")
	await game.act("load")
	await game.act("friends")
	await shot("friends")
	await game.act("person:" + str(theirs.friendCode))
	await shot("person")
	await game.act("report:" + str(theirs.friendCode))
	await shot("report")
	await game.act("report:%s:name" % theirs.friendCode)
	check(game.menu == "friends" and str(theirs.friendCode) in game.s.social.blocked and game.s.social.incoming.is_empty(), "reported and blocked")
	await shot("reported")
	print("PASS safety")
	quit()
