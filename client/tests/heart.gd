extends SceneTree
# The good heart and the lists, by pressing the buttons that are on the screen: a meal, a gift, thanks, four lists for everybody
# and for friends, hidden until a yes, and a visit from both.
var game: Node
var other := preload("res://services/session.gd").new()


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: heart ", what, " • menu ", game.menu, " • ", game.error_text)
		quit(1)


func quiet() -> void:
	await process_frame
	while game.busy or game.sending or game.windows.heart.asking:
		await process_frame
	await process_frame


func buttons(from: Node) -> Array:
	return from.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and !b.is_queued_for_deletion())


func has(action: String) -> bool:
	return buttons(game.windows).any(func(b): return b.get_meta("action", "") == action and !b.disabled)


# Presses the button that does this, as a finger would. It has to be there and not be grey.
func push(action: String) -> void:
	for b: Button in buttons(game.windows):
		if b.get_meta("action", "") == action and !b.disabled:
			var r := b.get_global_rect()
			check(Rect2(Vector2.ZERO, root.get_visible_rect().size).encloses(r), action + " is on the screen")
			b.pressed.emit()
			await quiet()
			return
	check(false, "no button for " + action)


func texts() -> String:
	return " | ".join(game.windows.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree() and !l.is_queued_for_deletion()).map(func(l): return l.text))


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	if is_instance_valid(game.cover) and game.cover:
		game.cover.leave()
	game.en = true
	game.hush = true
	game.hud.refresh(true)
	check(!game.hud.left.heart.visible, "no heart before the first friend has a home")
	await game.act("skip")
	await quiet()
	check(game.hud.left.heart.visible and game.hud.heart_level.text == str(int(game.s.heart.level)) and int(game.s.heart.homes) == 1, "the heart is there")
	root.add_child(other)
	other.profile = game.api.profile + "-friend"
	var theirs: Dictionary = (await other.send("load", 0)).state
	theirs = (await other.send("skip", int(theirs.revision))).state
	var tail := str(randi() % 9999999)
	check((await other.online("name", {"name": "Wilma" + tail})).code == "OK", "a name")
	# The window: a meal gives two hearts, and that is enough for the first gift.
	game.hud.left.heart.pressed.emit()
	await quiet()
	check(game.menu == "heart" and !has("do:thanks:"), "nothing in the jar yet")
	# The first home may have been good enough for a gift already.
	while has("do:heartgift:"):
		await push("do:heartgift:")
	var level := int(game.s.heart.level)
	var food: String = game.windows.heart.food(game.s)
	if food == "" or int(game.s.farm.store[food]) < int(game.s.heart.meal):
		await game.work_on("grocer:dryfood:5:%d" % (5 * int(game.Goods.GOODS.dryfood.cost)), Vector2.ZERO)
		await quiet()
		food = game.windows.heart.food(game.s)
	var n := int(game.s.heart.n)
	await push("do:share:" + food)
	check(int(game.s.heart.n) == n + 2 and "Shared today" in texts(), "a shared meal")
	check(!has("do:share:" + food), "once a day")
	if int(game.s.heart.level) == level:
		# Adopting is worth six, and so is a home for a friend. Here the level is reached with the help of a made-up number.
		game.s.heart.merge({"level": level + 1, "top": level + 1}, true)
		game.hud.refresh(true)
		game.draw_ui()
		await process_frame
		check(game.hud.heart_level.text == str(level + 1) and has("do:heartgift:"), "a gift is waiting")
		await game.act("load")
		await game.act("heart")
		await quiet()
	# The lists.
	await push("boards")
	check(game.menu == "boards", "lists")
	for b: String in ["heart", "money", "homes", "level"]:
		await push("board:" + b)
		await quiet()
		check(texts().contains("You"), "own place in " + b)
	check(!texts().contains("Wilma" + tail), "nobody without a yes")
	await push("shown:no")
	check(int(game.s.shown) == 0 and has("shown:yes"), "no is no")
	await push("shown:yes")
	check(int(game.s.shown) == 1 and has("shown:no") and has("name"), "yes needs a name")
	check((await other.online("shown", {"yes": true})).code == "OK", "the other one says yes")
	# Friends have a list of their own, and the gate stands open from both.
	theirs = (await other.send("load", 0)).state
	await game.act("friend:invite:" + str(theirs.friendCode))
	theirs = (await other.send("load", 0)).state
	check((await other.social("accept", game.s.friendCode, int(theirs.revision))).code == "OK", "friends")
	await game.act("load")
	game.windows.social.asked = false
	await game.act("boards")
	await quiet()
	await push("board:friends")
	await quiet()
	check(texts().contains("Wilma" + tail), "the friend has a name")
	await push("friend:visit:" + str(theirs.friendCode))
	check(game.menu == "visit" and game.snapshot.name == "Wilma" + tail, "visiting a friend")
	await game.act("close")
	theirs = (await other.send("load", 0)).state
	check((await other.social("remove", game.s.friendCode, int(theirs.revision))).code == "OK", "no longer friends")
	await game.act("load")
	# On the list of everybody this one may be far down, so the row is put there as the server would have sent it.
	await game.act("boards")
	await quiet()
	await push("board:")
	await quiet()
	var all: Dictionary = game.windows.heart.boards["level:"]
	if !all.list.any(func(r): return r.get("id", "") == str(theirs.friendCode)):
		all.list.push_front({"place": 1.0, "n": 0.0, "level": 1.0, "you": false, "id": str(theirs.friendCode), "friend": false, "name": "Wilma" + tail, "nation": "", "me": {}})
		game.draw_ui()
		await process_frame
	await push("friend:visit:" + str(theirs.friendCode))
	check(game.menu == "visit" and game.snapshot.name == "Wilma" + tail, "visiting somebody from the list")
	await game.act("close")
	check((await other.online("shown", {"yes": false})).code == "OK", "changed their mind")
	await game.act("friend:visit:" + str(theirs.friendCode))
	check(game.menu != "visit", "and the gate is shut")
	# The card of somebody from the list: a friend can be made there, or it can be reported.
	await game.act("boards")
	await game.act("person:" + str(theirs.friendCode))
	await process_frame
	check(has("friend:invite:" + str(theirs.friendCode)) and has("report:" + str(theirs.friendCode)), "what can be done about a person")
	for l: String in ["nb", "pl"]:
		game.Lang.use(l)
		for m: String in ["heart", "boards"]:
			await game.act(m)
			await quiet()
			await create_timer(.3).timeout
			var r: Rect2 = game.windows.frame.get_global_rect()
			check(Rect2(Vector2.ZERO, root.get_visible_rect().size).encloses(r), "room for %s in %s" % [m, l])
	game.Lang.use("en")
	print("PASS heart • a meal, a gift, four lists, friends, hidden until a yes, visits")
	quit()
