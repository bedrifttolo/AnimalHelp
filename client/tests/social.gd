extends SceneTree
# Two real players: names, finding each other, friendship, a gift, a visit, and the settings windows.
var game: Node
var other := preload("res://services/session.gd").new()
var folder := ProjectSettings.globalize_path("res://../.local/social/")
var seen := DisplayServer.get_name() != "headless"


func _initialize() -> void:
	start.call_deferred()


func shot(name: String, wait := .7) -> void:
	if !seen:
		return
	await create_timer(wait).timeout
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(folder + name + ".png")


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: social ", what, " • ", game.windows.social.note, " • ", game.error_text)
		quit(1)


func start() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.en = !OS.get_cmdline_user_args().has("norsk")
	game.hush = true
	await game.act("skip")
	root.add_child(other)
	other.profile = game.api.profile + "-friend"
	var theirs: Dictionary = (await other.send("load", 0)).state
	theirs = (await other.send("skip", int(theirs.revision))).state
	var tail := str(randi() % 9999999)
	check((await other.online("name", {"name": "Wilma" + tail})).code == "OK", "friend's name")
	var w: RefCounted = game.windows.social
	await game.act("name")
	w.typed_name = "Wilma" + tail
	await game.act("savename")
	check(w.note != "" and game.s.get("user", "") == "", "a taken name is refused")
	w.typed_name = "Nora" + tail
	await game.act("savename")
	check(game.s.user == "Nora" + tail and game.menu == "settings", "own name")
	await shot("settings")
	await game.act("howto")
	await shot("book", 1.2)
	await game.act("account")
	await shot("account")
	await game.act("friends")
	await shot("alone")
	w.typed = "Wilma" + tail
	await game.act("findfriend")
	check(!w.found.is_empty(), "found")
	await shot("found")
	await game.act("friend:invite:" + w.found.id)
	check(game.error_text == "", "invited")
	theirs = (await other.send("load", 0)).state
	check(theirs.social.incoming.size() == 1, "request arrived")
	check((await other.social("accept", game.s.friendCode, int(theirs.revision))).code == "OK", "accepted")
	var good: String = theirs.farm.store.keys()[0]
	theirs = (await other.send("load", 0)).state
	check((await other.social("gift", game.s.friendCode, int(theirs.revision), {"good": good, "n": 1})).code == "OK", "gift sent back")
	await game.act("load")
	w.asked = false
	await game.act("friends")
	await create_timer(.6).timeout
	check(game.s.social.friends.size() == 1 and game.s.social.mail.size() == 1, "friend and mail")
	await shot("friend")
	await game.act("giftto:" + str(theirs.friendCode))
	w.gift_to.good = game.s.farm.store.keys()[0]
	game.draw_ui()
	await shot("gift")
	await game.act("sendgift")
	check(w.note != "", "gift note")
	await shot("sent", .3)
	var before: int = int(game.s.farm.store.get(good, 0))
	await game.work_on("unwrap:0", Vector2(400, 300))
	while game.sending:
		await process_frame
	check(int(game.s.farm.store.get(good, 0)) == before + 1, "unwrapped")
	await game.act("friend:visit:" + str(theirs.friendCode))
	check(game.menu == "visit", "visiting")
	await shot("visit", 1.2)
	print("PASS social")
	quit()
