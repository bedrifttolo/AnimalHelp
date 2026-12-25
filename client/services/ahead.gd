extends RefCounted
# Fetches models and pictures on another thread, so that the picture on the screen never stands still. What has come is
# kept until everything is in use, then it is let go of.
static var kept := {}
static var asked := {}


static func ask(path: String) -> void:
	if kept.has(path) or asked.has(path) or !ResourceLoader.exists(path):
		return
	if ResourceLoader.load_threaded_request(path) == OK:
		asked[path] = true


# Is it here? Something that could not be fetched is not waited for: it is loaded in the ordinary way later.
static func here(path: String) -> bool:
	if !asked.has(path):
		return true
	match ResourceLoader.load_threaded_get_status(path):
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
		ResourceLoader.THREAD_LOAD_LOADED:
			kept[path] = ResourceLoader.load_threaded_get(path)
	asked.erase(path)
	return true


static func all(paths: Array, tree: SceneTree) -> void:
	for p: String in paths:
		ask(p)
	for p: String in paths:
		while !here(p):
			await tree.process_frame


static func done() -> void:
	kept.clear()
