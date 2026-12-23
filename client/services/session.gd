extends Node
var token := ""
var profile := "guest"
var last_status := 0
var url := "http://127.0.0.1:7350/v2/"
var server_key := "defaultkey"
var pending := {}
var server_time := 0
var last_tick := 0
var phone: Node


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


func now() -> int:
	return server_time + int((Time.get_ticks_msec() - last_tick) / 1000.0)


func post(path: String, auth: String, data: Dictionary) -> Dictionary:
	if url.is_empty():
		return {}
	var http := HTTPRequest.new()
	add_child(http)
	http.use_threads = true
	http.timeout = 18 if OS.get_name() == "iOS" else 6
	if (
		http.request(
			url + path,
			["Content-Type: application/json", "Authorization: " + auth],
			HTTPClient.METHOD_POST,
			JSON.stringify(data)
		)
		!= OK
	):
		http.queue_free()
		return {}
	var result: Array = await http.request_completed
	http.queue_free()
	last_status = result[1]
	if result[1] != 200:
		push_warning("Game server • transport %d • HTTP %d" % [result[0], result[1]])
		if result[1] == 401:
			token = ""
		return {}
	return JSON.parse_string(result[3].get_string_from_utf8())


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
		"account/authenticate/device?create=true",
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
	var path := "user://" + profile
	var file := ConfigFile.new()
	file.load(path)
	if action == "load":
		await wake()
	var id: String = await identity(file)
	if token.is_empty() and !await sign_in(id):
		return {}
	pending = file.get_value("local", "pending", {})
	if pending.is_empty():
		pending = {
			"protocol": 1,
			"action": action,
			"command_id": Crypto.new().generate_random_bytes(16).hex_encode(),
			"expected_revision": rev,
			"tz": int(Time.get_time_zone_from_system().bias)
		}
		file.set_value("local", "pending", pending)
		file.save(path)
	var response: Dictionary = await post("rpc/harbor?unwrap=true", "Bearer " + token, pending)
	# A session that has run out is renewed on the spot. The command id makes the second try safe.
	if response.is_empty() and token.is_empty() and await sign_in(id):
		response = await post("rpc/harbor?unwrap=true", "Bearer " + token, pending)
	if response.has("state"):
		pending = {}
		file.set_value("local", "pending", pending)
		file.set_value("local", "cached", response.state)
		file.save(path)
		server_time = int(response.server_time)
		last_tick = Time.get_ticks_msec()
	return response


func cached() -> Dictionary:
	var file := ConfigFile.new()
	file.load("user://" + profile)
	return file.get_value("local", "cached", {})


func social(action: String, peer: String, rev: int, more := {}) -> Dictionary:
	var body := {"protocol": 1, "peer": peer, "action": action, "command_id": Crypto.new().generate_random_bytes(16).hex_encode(), "expected_revision": rev}
	body.merge(more)
	return await post("rpc/community?unwrap=true", "Bearer " + token, body)


# Names, friends by name and diamonds for money.
func online(action: String, more := {}) -> Dictionary:
	var body := {"protocol": 1, "action": action, "command_id": Crypto.new().generate_random_bytes(16).hex_encode()}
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


# The account is gone from the server. The device starts afresh.
func forget() -> void:
	if phone and OS.get_name() in ["iOS", "Android"]:
		await phone.ask("forget_identity", {"profile": profile}, 10.0)
	token = ""
	DirAccess.remove_absolute("user://" + profile)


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
