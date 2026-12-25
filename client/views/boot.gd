extends Node
# The very first scene: small enough to be up at once. It shows the opening picture, and fetches the rest of the game
# behind it on another thread.
const Ahead = preload("res://services/ahead.gd")
const Lang = preload("res://domain/lang.gd")
const GAME = "res://scenes/Harbor.tscn"


func _ready() -> void:
	var profile := "guest"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("profile="):
			profile = arg.get_slice("=", 1).validate_filename()
	var prefs := ConfigFile.new()
	prefs.load("user://" + profile + ".cfg")
	Lang.use(prefs.get_value("prefs", "lang", "en" if prefs.get_value("prefs", "en", true) else "nb"))
	var layer := CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var cover := preload("res://views/start.gd").new()
	cover.kept = remembered(profile)
	cover.quiet = prefs.get_value("prefs", "reduced", false)
	cover.goal = .30
	layer.add_child(cover)
	cover.setup()
	for i in 3:
		await get_tree().process_frame
	# What this shelter looked like the last time will be needed again in a moment.
	var list: Array = [GAME]
	for path: String in cover.kept.get("drawn", []):
		list.append(path)
	await Ahead.all(list, get_tree())
	cover.goal = .55
	await get_tree().process_frame
	var game: Node = load(GAME).instantiate()
	game.cover = cover
	game.patient = true
	cover.game = game
	await get_tree().process_frame
	get_tree().root.add_child(game)
	get_tree().current_scene = game
	cover.tree_exited.connect(func():
		Ahead.done()
		queue_free()
	)


# The shelter as the server last described it, and the models that stood on the island.
func remembered(profile: String) -> Dictionary:
	var out := {}
	if FileAccess.file_exists("user://" + profile + ".cache"):
		var got: Variant = FileAccess.open("user://" + profile + ".cache", FileAccess.READ).get_var()
		if got is Dictionary:
			out = got
	if FileAccess.file_exists("user://" + profile + ".drawn"):
		var got: Variant = FileAccess.open("user://" + profile + ".drawn", FileAccess.READ).get_var()
		if got is Array:
			out.drawn = got.filter(func(p): return p is String and p.begins_with("res://art/"))
	return out
