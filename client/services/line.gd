extends Node
# One open line to the game server, used again and again. Opening a new secure connection for every tap costs several
# round trips on a phone; this costs one. A line that has gone quiet is opened again once, and every command carries an
# id, so the same command can never count twice.
var client := HTTPClient.new()
var host := ""
var port := 443
var secure := true
var root := "/"
var open_at := 0
var taken := false
# Seconds left to wait. A phone that stands still while it loads pictures has not waited for the server, so one long
# frame never uses up more than a quarter of a second.
var patience := 0.0


func _init(url := "") -> void:
	secure = url.begins_with("https://")
	var rest := url.trim_prefix("https://").trim_prefix("http://")
	host = rest.get_slice("/", 0)
	root = "/" + rest.substr(host.length() + 1)
	port = 443 if secure else 80
	if ":" in host:
		port = int(host.get_slice(":", 1))
		host = host.get_slice(":", 0)
	client.read_chunk_size = 65536


func _exit_tree() -> void:
	client.close()


func breath() -> void:
	var before := Time.get_ticks_msec()
	await get_tree().process_frame
	patience -= minf(.25, (Time.get_ticks_msec() - before) / 1000.0)


# [transport ok, http status, body]
func post(path: String, headers: PackedStringArray, body: String, seconds: float) -> Array:
	while taken:
		await get_tree().process_frame
	taken = true
	patience = seconds
	var got := [false, 0, PackedByteArray()]
	for attempt in 2:
		var old := client.get_status() == HTTPClient.STATUS_CONNECTED
		got = await once(path, headers, body)
		# Only a line that was already open can have died in silence.
		if got[0] or !old or patience <= 0:
			break
	taken = false
	return got


func once(path: String, headers: PackedStringArray, body: String) -> Array:
	var fail := [false, 0, PackedByteArray()]
	if client.get_status() != HTTPClient.STATUS_CONNECTED or Time.get_ticks_msec() - open_at > 45000:
		client.close()
		if client.connect_to_host(host, port, TLSOptions.client() if secure else null) != OK:
			return fail
		while client.get_status() in [HTTPClient.STATUS_RESOLVING, HTTPClient.STATUS_CONNECTING]:
			client.poll()
			if patience <= 0:
				client.close()
				return fail
			await breath()
		if client.get_status() != HTTPClient.STATUS_CONNECTED:
			client.close()
			return fail
	open_at = Time.get_ticks_msec()
	var all := headers.duplicate()
	all.append("Accept-Encoding: gzip")
	if client.request(HTTPClient.METHOD_POST, root + path, all, body) != OK:
		client.close()
		return fail
	while client.get_status() == HTTPClient.STATUS_REQUESTING:
		client.poll()
		if patience <= 0:
			client.close()
			return fail
		if client.get_status() == HTTPClient.STATUS_REQUESTING:
			await breath()
	if client.get_status() not in [HTTPClient.STATUS_BODY, HTTPClient.STATUS_CONNECTED] or !client.has_response():
		client.close()
		return fail
	var code := client.get_response_code()
	var packed := false
	for h in client.get_response_headers():
		if h.to_lower().begins_with("content-encoding:") and "gzip" in h.to_lower():
			packed = true
	var data := PackedByteArray()
	while client.get_status() == HTTPClient.STATUS_BODY:
		client.poll()
		var piece := client.read_response_body_chunk()
		if !piece.is_empty():
			data.append_array(piece)
		elif patience <= 0:
			client.close()
			return fail
		else:
			await breath()
	open_at = Time.get_ticks_msec()
	if packed and !data.is_empty():
		data = data.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	return [true, code, data]
