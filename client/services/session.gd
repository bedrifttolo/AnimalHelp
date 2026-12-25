extends Node
# What was asked, and what the server said. The tests listen, so that no open button leads to a no.
signal answered(action: String, code: String)
var token := ""
var profile := "guest"
# Another shelter on the same device, opened with a login and a password. It has a key and files of its own, so the
# player's own shelter is never touched. Lives until the game is closed: next time their own one opens again.
static var second := false
const SECOND = "_two"
# The newest round of things this app has drawings of, SINCE in tools/more.py.
const KNOWS := 16
const Things = preload("res://domain/ground_data.gd")
const Robe = preload("res://domain/robe_data.gd")
const Animals = preload("res://domain/life_data.gd")
var last_status := 0
var url := "http://127.0.0.1:7350/v2/"
var server_key := "defaultkey"
var pending := {}
var server_time := 0
var last_tick := 0
var phone: Node
var line: Node
# The last answer, kept in memory and written now and then. Looking at it offline does not need every single tap.
var latest := {}
var kept_at := 0


func _ready() -> void:
	url = String(preload("res://services/settings.gd").value("server_url", url))
	server_key = String(preload("res://services/settings.gd").value("server_key", server_key))
	if !OS.is_debug_build() and (!url.begins_with("https://") or server_key == "defaultkey"):
		push_error("Configure an HTTPS game server and its client key before exporting a release.")
		url = ""
	if OS.get_name() == "Android" and url == "http://127.0.0.1:7350/v2/":
		url = url.replace("127.0.0.1", "10.0.2.2")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("profile="):
			profile = arg.get_slice("=", 1).validate_filename()
	if second:
		profile += SECOND


# The server's clock. Until it has answered once, the one in the phone will do for showing how long is left.
func now() -> int:
	if server_time <= 0:
		return int(Time.get_unix_time_from_system())
	return server_time + int((Time.get_ticks_msec() - last_tick) / 1000.0)


func post(path: String, auth: String, data: Dictionary) -> Dictionary:
	if url.is_empty():
		return {}
	if !line or line.get_meta("url", "") != url:
		if line:
			line.queue_free()
		line = preload("res://services/line.gd").new(url)
		line.set_meta("url", url)
		add_child(line)
	var result: Array = await line.post(path, ["Content-Type: application/json", "Authorization: " + auth], JSON.stringify(data), 18.0 if OS.get_name() == "iOS" else 8.0)
	last_status = result[1]
	if result[1] != 200:
		push_warning("Game server • transport %s • HTTP %d" % [result[0], result[1]])
		if result[1] == 401:
			token = ""
		return {}
	var got: Variant = JSON.parse_string(result[2].get_string_from_utf8())
	return got if got is Dictionary else {}


# A free test server sleeps when nobody plays and needs up to a minute to start. Wait for it before the first load.
func wake() -> void:
	if !url.begins_with("https://"):
		return
	var until := Time.get_ticks_msec() + 100000
	while Time.get_ticks_msec() < until:
		var http := HTTPRequest.new()
		add_child(http)
		http.use_threads = true
		http.timeout = 75
		var sent := http.request(url.trim_suffix("v2/") + "healthcheck")
		var result: Array = await http.request_completed if sent == OK else [HTTPRequest.RESULT_CANT_CONNECT, 0]
		http.queue_free()
		# No network at all: say so at once instead of waiting.
		if result[1] == 200 or result[0] in [HTTPRequest.RESULT_CANT_RESOLVE, HTTPRequest.RESULT_CANT_CONNECT]:
			return
		await get_tree().create_timer(2.0).timeout


func sign_in(id: String) -> bool:
	if id.is_empty():
		return false
	var auth: Dictionary = await post(
		"account/authenticate/device?create=" + str(!second).to_lower(),
		"Basic " + Marshalls.utf8_to_base64(server_key + ":"),
		{"id": id}
	)
	token = auth.get("token", "")
	if !token.is_empty() and !await register_legal():
		token = ""
	return !token.is_empty()


func register_legal() -> bool:
	var legal := ConfigFile.new()
	legal.load("user://" + profile + ".legal")
	var version: String = preload("res://views/legal.gd").VERSION
	if legal.get_value("legal", "terms", "") != version or legal.get_value("legal", "privacy", "") != version:
		return OS.is_debug_build() and DisplayServer.get_name() == "headless"
	var got: Dictionary = await post("rpc/legal?unwrap=true", "Bearer " + token, {"protocol": 1, "terms": version, "privacy": version})
	return got.get("code", "") == "OK"


func identity(file: ConfigFile) -> String:
	var old: String = file.get_value("local", "device", "")
	if phone and OS.get_name() in ["iOS", "Android"]:
		var got: Dictionary = await phone.ask("identity", {"profile": profile, "legacy": old}, 10.0)
		var key: String = got.get("key", "")
		if key != "":
			file.erase_section_key("local", "device")
			file.save("user://" + profile)
		return key
	if old.is_empty():
		old = Crypto.new().generate_random_bytes(24).hex_encode()
		file.set_value("local", "device", old)
		file.save("user://" + profile)
	return old


func save_identity(id: String) -> bool:
	if phone and OS.get_name() in ["iOS", "Android"]:
		var got: Dictionary = await phone.ask("set_identity", {"profile": profile, "key": id}, 10.0)
		return got.get("code", "") == "OK"
	remember("device", id)
	return true


func send(action: String, rev: int) -> Dictionary:
	var file := ConfigFile.new()
	file.load("user://" + profile)
	if action == "load":
		await wake()
	var id: String = await identity(file)
	if token.is_empty() and !await sign_in(id):
		return {}
	pending = waiting(file)
	if pending.is_empty():
		pending = {
			"protocol": 1,
			"knows": KNOWS,
			"action": action,
			"command_id": Crypto.new().generate_random_bytes(16).hex_encode(),
			"expected_revision": rev,
			"tz": int(Time.get_time_zone_from_system().bias)
		}
		if action != "load":
			note_down(pending)
	var response: Dictionary = await post("rpc/harbor?unwrap=true", "Bearer " + token, pending)
	# A session that has run out is renewed on the spot. The command id makes the second try safe.
	if response.is_empty() and token.is_empty() and await sign_in(id):
		response = await post("rpc/harbor?unwrap=true", "Bearer " + token, pending)
	if response.has("state"):
		if pending.get("action", "") != "load":
			note_down({})
		pending = {}
		if response.state is Dictionary:
			tidy(response.state)
			latest = response.state
			if Time.get_ticks_msec() - kept_at > 20000:
				keep_latest()
		server_time = int(response.server_time)
		last_tick = Time.get_ticks_msec()
	answered.emit(action, str(response.get("code", "")))
	return response


# A command that was sent but never answered is written down in a small file of its own, and sent again first.
func waiting(old: ConfigFile) -> Dictionary:
	if FileAccess.file_exists("user://" + profile + ".sent"):
		var got: Variant = str_to_var(FileAccess.get_file_as_string("user://" + profile + ".sent"))
		return got if got is Dictionary else {}
	return old.get_value("local", "pending", {})


func note_down(what: Dictionary) -> void:
	var f := FileAccess.open("user://" + profile + ".sent", FileAccess.WRITE)
	if f:
		f.store_string(var_to_str(what))


func keep_latest() -> void:
	if latest.is_empty():
		return
	kept_at = Time.get_ticks_msec()
	var f := FileAccess.open("user://" + profile + ".cache", FileAccess.WRITE)
	if f:
		f.store_var(latest)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_EXIT_TREE]:
		keep_latest()


func cached() -> Dictionary:
	if !latest.is_empty():
		return latest
	if FileAccess.file_exists("user://" + profile + ".cache"):
		var got: Variant = FileAccess.open("user://" + profile + ".cache", FileAccess.READ).get_var()
		if got is Dictionary:
			return got
	var file := ConfigFile.new()
	file.load("user://" + profile)
	return file.get_value("local", "cached", {})


# The same shelter may be played on a newer app on another device. What this one has no drawing of is not shown.
static func tidy(v: Dictionary) -> void:
	if v.get("ground") is Dictionary and v.ground.has("decor"):
		v.ground.decor = v.ground.decor.filter(func(t): return Things.CATALOG.has(t[0]))
	var me: Variant = v.get("me")
	if me is Dictionary:
		for k: String in me:
			if me[k] is String and me[k] != "" and !Robe.ALL.has(me[k]):
				me[k] = Robe.START[k]
	for c: Dictionary in v.get("residents", []):
		var wear: Dictionary = c.get("life", {}).get("wear", {})
		for k: String in wear.keys():
			if !Animals.WEAR.has(wear[k]):
				wear.erase(k)


func clean_slate() -> void:
	latest = {}
	pending = {}
	for end in [".sent", ".cache"]:
		if FileAccess.file_exists("user://" + profile + end):
			DirAccess.remove_absolute("user://" + profile + end)


func social(action: String, peer: String, rev: int, more := {}) -> Dictionary:
	var body := {"protocol": 1, "knows": KNOWS, "peer": peer, "action": action, "command_id": Crypto.new().generate_random_bytes(16).hex_encode(), "expected_revision": rev}
	body.merge(more)
	var got := await post("rpc/community?unwrap=true", "Bearer " + token, body)
	if got.get("snapshot") is Dictionary:
		tidy(got.snapshot)
	return got


# Names, friends by name and diamonds for money.
func online(action: String, more := {}) -> Dictionary:
	var body := {"protocol": 1, "knows": KNOWS, "action": action, "command_id": Crypto.new().generate_random_bytes(16).hex_encode()}
	body.merge(more)
	return await post("rpc/online?unwrap=true", "Bearer " + token, body)


# Which sign-ins this shelter has. Remembered on the device, the server decides.
func linked() -> Array:
	var file := ConfigFile.new()
	file.load("user://" + profile)
	return file.get_value("local", "linked", [])


func remember(key: String, value: Variant) -> void:
	var file := ConfigFile.new()
	file.load("user://" + profile)
	file.set_value("local", key, value)
	file.save("user://" + profile)


func proof_of(kind: String, proof: String) -> Dictionary:
	return {"id": proof} if kind == "custom" else {"token": proof}


# Ties the shelter on this device to an Apple or Google account.
func link(kind: String, proof: String) -> String:
	var got: Dictionary = await post("account/link/" + kind, "Bearer " + token, proof_of(kind, proof))
	if last_status == 200:
		remember("linked", linked() + [kind])
		return "LINKED"
	return "OTHER" if last_status == 409 else "NO"


# Opens an account that was made on the owner's side. "OK", "NO" for a wrong login or password, or "NET".
func enter(login: String, password: String) -> String:
	var auth: Dictionary = await post(
		"account/authenticate/email?create=false&username=" + login.to_lower().uri_encode(),
		"Basic " + Marshalls.utf8_to_base64(server_key + ":"),
		{"email": "", "password": password}
	)
	if auth.get("token", "") == "":
		return "NO" if last_status in [400, 401, 403, 404] else "NET"
	# The password is not kept. This device gets a key of its own, like with Apple and Google.
	var id := Crypto.new().generate_random_bytes(24).hex_encode()
	await post("account/link/device", "Bearer " + auth.token, {"id": id})
	if last_status != 200:
		return "NET"
	var own := profile
	profile = own + SECOND
	clean_slate()
	var kept := await save_identity(id)
	profile = own
	if !kept:
		return "NET"
	remember("second", login.to_lower())
	open_second()
	return "OK"


# The login of the other shelter on this device, or "".
func has_second() -> String:
	if second:
		return ""
	var file := ConfigFile.new()
	file.load("user://" + profile)
	return file.get_value("local", "second", "")


# From here the scene is started again. The same person has already said yes to the terms on this device.
func open_second() -> void:
	keep_latest()
	for end in [".legal", ".cfg"]:
		if FileAccess.file_exists("user://" + profile + end) and (end == ".legal" or !FileAccess.file_exists("user://" + profile + SECOND + end)):
			DirAccess.copy_absolute("user://" + profile + end, "user://" + profile + SECOND + end)
	second = true


func leave_second() -> void:
	keep_latest()
	second = false


# The account is gone from the server. The device starts afresh.
func forget() -> void:
	if phone and OS.get_name() in ["iOS", "Android"]:
		await phone.ask("forget_identity", {"profile": profile}, 10.0)
	token = ""
	clean_slate()
	DirAccess.remove_absolute("user://" + profile)
	if second:
		second = false
		profile = profile.trim_suffix(SECOND)
		remember("second", "")


# Opens the shelter that already belongs to that account. This device gets a new key of its own to it.
func move_to(kind: String, proof: String) -> bool:
	var auth: Dictionary = await post("account/authenticate/%s?create=false" % kind, "Basic " + Marshalls.utf8_to_base64(server_key + ":"), proof_of(kind, proof))
	if auth.get("token", "") == "":
		return false
	var id := Crypto.new().generate_random_bytes(24).hex_encode()
	await post("account/link/device", "Bearer " + auth.token, {"id": id})
	if last_status != 200:
		return false
	if !await save_identity(id):
		return false
	token = auth.token
	if !await register_legal():
		token = ""
		return false
	clean_slate()
	remember("pending", {})
	remember("cached", {})
	remember("linked", [kind])
	return true


func club(action: String, board: Dictionary, choice: int) -> Dictionary:
	return await post(
		"rpc/volunteer?unwrap=true",
		"Bearer " + token,
		{
			"action": action,
			"choice": choice,
			"week": board.get("week", -1),
			"turn": board.get("turn", 0),
			"protocol": 1,
			"expected_revision": board.get("revision", 0),
			"command_id": Crypto.new().generate_random_bytes(16).hex_encode()
		}
	)
