extends SceneTree


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var api := preload("res://services/session.gd").new()
	root.add_child(api)
	var r: Dictionary = await api.send("load", 0)
	if r.is_empty():
		printerr("Could not load")
		quit(1)
		return
	var animal: String = r.state.animal
	if OS.get_cmdline_user_args().has("choose"):
		r = await api.send("rug", 0)
	print(animal, " • ", r.state.choice, " • ", r.state.needs, " • ", r.state.step)
	quit(0 if animal == r.state.animal and r.state.choice == "rug" and r.state.step == 1 else 1)
