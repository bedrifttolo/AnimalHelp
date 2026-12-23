extends Node
# Films the player chooses to watch for a few diamonds. The server counts them and decides when there is a pause;
# this file only asks, shows the film and tells how it went.
const Settings = preload("res://services/settings.gd")
# Google's own practice films. They send no message to the server, so a test server believes the phone instead.
const PRACTICE := "ca-app-pub-3940256099942544/"
var api: Node
var phone: Node
var book: Dictionary = {}


func unit() -> String:
	return String(Settings.value("ads/android_unit" if OS.get_name() == "Android" else "ads/ios_unit", ""))


func local() -> bool:
	return !phone.here() and OS.is_debug_build()


# A game without films set up shows nothing about them.
func ready_here() -> bool:
	return local() or unit() != ""


func fetch() -> void:
	if ready_here():
		take(await api.online("ads"))


func take(got: Dictionary) -> Dictionary:
	if got.has("ads"):
		book = got.ads
	return got


func resting() -> bool:
	return int(book.get("next", 0)) > api.now()


# {"code": "OK", "gems": n} when a film counted; n is 0 until the last one in the round.
func watch() -> Dictionary:
	var start := take(await api.online("ad_start"))
	if start.get("code", "") != "OK":
		return {"code": start.get("code", "WAIT")}
	var code := "SEEN"
	if !local():
		var loud := AudioServer.is_bus_mute(0)
		AudioServer.set_bus_mute(0, true)
		code = (await phone.ask("film", {"unit": unit(), "user": start.user, "ticket": start.ticket}, 240.0)).get("code", "NONE")
		AudioServer.set_bus_mute(0, loud)
	if code != "SEEN":
		return {"code": code}
	if local() or unit().begins_with(PRACTICE):
		return take(await api.online("ad_seen", {"ticket": start.ticket}))
	# Google tells the server itself, usually within a few seconds.
	var before := book.duplicate()
	for i in 10:
		await get_tree().create_timer(1.5).timeout
		take(await api.online("ads"))
		if book.left < before.left:
			return {"code": "OK", "gems": int(book.gems)}
		if book.n > before.n:
			return {"code": "OK", "gems": 0}
	return {"code": "WAIT"}
