extends Node
# Counts which steps players reach and what breaks, for everyone together, and only after the player has said yes. No
# name, account or device number is sent with the counts. Saying no deletes what was waiting. See docs/PRIVACY.md.
const Stops = preload("res://views/guide.gd").STOPS
const FIRST = 600
const GOALS = 12
# "" not asked yet, "yes" or "no".
var answer := ""
# Closed without an answer: not counted, and not asked again until the next time the game is opened.
var asked := false
var game: Node
var api: Node
var file := ConfigFile.new()
# Waiting to be sent, and what this device has already counted once.
var counts: Dictionary = {}
var faults: Array = []
var seen: Dictionary = {}
var played := 0.0
var step := ""
var menu := ""
var new_player := false
var pause := 0.0
var frames := 0
var watch := 0.0
var told: Dictionary = {}
var sending := false
var ear: Ear


# Hears every error the engine and the scripts report, from any thread.
class Ear:
	extends Logger
	var lock := Mutex.new()
	var heard: Array = []

	func _log_error(function: String, path: String, line: int, code: String, rationale: String, _notify: bool, kind: int, _traces: Array[ScriptBacktrace]) -> void:
		if kind == ERROR_TYPE_WARNING:
			return
		lock.lock()
		if heard.size() < 20:
			heard.append("%s\n%s:%d %s" % [rationale if rationale != "" else code, path, line, function])
		lock.unlock()


	func empty() -> Array:
		lock.lock()
		var all := heard
		heard = []
		lock.unlock()
		return all


func path() -> String:
	return "user://" + api.profile + ".count"


func open() -> void:
	file.load(path())
	answer = file.get_value("count", "answer", "")
	ear = Ear.new()
	OS.add_logger(ear)
	if answer != "yes":
		return
	counts = file.get_value("count", "counts", {})
	faults = file.get_value("count", "faults", [])
	seen = file.get_value("count", "seen", {})
	played = file.get_value("count", "played", 0.0)
	new_player = file.get_value("count", "new", false)
	# The game was in front and never got to say goodbye: it was closed by a crash or by the phone.
	var where: String = file.get_value("count", "running", "")
	if where != "":
		fault("Closed without warning", where)
	var days := today() - int(file.get_value("count", "first", today()))
	for d in [1, 3, 7, 30]:
		if days >= d:
			once("back:day_%02d" % d)
	note("starting")


func _exit_tree() -> void:
	if ear:
		OS.remove_logger(ear)
	rest()


func today() -> int:
	return int((Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60) / 86400)


func reply(yes: bool) -> void:
	answer = "yes" if yes else "no"
	counts = {}
	faults = []
	if yes:
		file.set_value("count", "first", int(file.get_value("count", "first", today())))
		new_player = int(game.s.get("tour", 99)) < 99
		if new_player:
			reached("00_play")
		note()
	else:
		seen = {}
		played = 0.0
		file.clear()
	save()


func save() -> void:
	if answer == "":
		return
	file.set_value("count", "answer", answer)
	if answer == "yes":
		for k: String in ["counts", "faults", "seen", "played"]:
			file.set_value("count", k, get(k))
		file.set_value("count", "new", new_player)
	file.save(path())


func add(key: String, n := 1) -> void:
	if answer == "yes":
		counts[key] = mini(3600, int(counts.get(key, 0)) + n)


func once(key: String) -> void:
	if !seen.has(key):
		seen[key] = true
		add(key)


# A step in the first hour, with how long it took to come this far.
func reached(name: String) -> void:
	if !new_player or seen.has("step:" + name):
		return
	once("step:" + name)
	add("time:" + name, clampi(roundi(played), 1, 3600))
	step = name
	pause = minf(pause, 2)


func fault(text: String, where := "") -> void:
	if answer == "yes" and !told.has(text) and told.size() < 10:
		told[text] = true
		if game and game.s.get("user", "") != "":
			text = text.replace(game.s.user, "<name>")
		faults.append({"text": text.left(400), "where": where if where != "" else place(), "version": str(ProjectSettings.get_setting("application/config/version", "")), "system": OS.get_name()})


func place() -> String:
	return ("%s %s" % [step, menu]).strip_edges()


func look(s: Dictionary) -> void:
	var tour := int(s.get("tour", 99))
	if tour < 99:
		for i in mini(tour + 1, Stops.size()):
			reached("%02d_%s" % [i + 1, Stops[i][0].replace(":", "_")])
	elif s.has("farm"):
		reached("20_after_the_tour")
		for i in mini(int(s.farm.goal.i), GOALS):
			reached("%02d_goal" % (21 + i))


func _process(dt: float) -> void:
	if ear == null or game == null:
		return
	for text: String in ear.empty():
		fault(text)
	if answer != "yes" or game.s.is_empty():
		return
	played += dt
	for m in [2, 5, 10, 20, 30]:
		if new_player and played >= m * 60:
			once("play:minute_%02d" % m)
	look(game.s)
	if game.menu != menu:
		menu = game.menu
		if menu != "":
			add("open:" + menu.to_lower().replace("?", "").left(24))
		note()
	frames += 1
	watch += dt
	if watch >= 60:
		add("slow:under_25" if frames / watch < 25 else "slow:fine")
		frames = 0
		watch = 0
	pause -= dt
	if pause <= 0:
		pause = 90
		save()
		send()


# Written down so that a crash can be told apart from an ordinary goodbye.
func note(where := "") -> void:
	file.set_value("count", "running", where if where != "" else place() + " ")
	save()


func rest() -> void:
	if answer != "yes":
		return
	file.set_value("count", "running", "")
	save()


func _notification(what: int) -> void:
	if answer != "yes":
		return
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		if new_player and played < FIRST and step != "":
			add("left:" + step)
		rest()
		send()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		note()


func send() -> void:
	if sending or answer != "yes" or api.token == "" or counts.is_empty() and faults.is_empty():
		return
	var some := {}
	for k: String in counts.keys().slice(0, 50):
		some[k] = counts[k]
	var bad := faults.slice(0, 5)
	sending = true
	var got: Dictionary = await api.post("rpc/numbers?unwrap=true", "Bearer " + api.token, {"protocol": 1, "yes": true, "counts": some, "faults": bad})
	sending = false
	# Refused as malformed: thrown away, never sent again and again.
	if got.get("code", "") not in ["OK", "INVALID"] or answer != "yes":
		return
	for k: String in some:
		counts[k] = int(counts.get(k, 0)) - int(some[k])
		if counts[k] <= 0:
			counts.erase(k)
	faults = faults.slice(bad.size())
	save()
