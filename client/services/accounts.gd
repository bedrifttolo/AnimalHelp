extends Node
# Sign in with Apple and Google. The phone's own sign-in window gives a short-lived proof, and only that proof is
# sent on. Needs the owner's keys in project.godot; until then the buttons say that it is not ready.
const Settings = preload("res://services/settings.gd")
var api: Node
var phone: Node
# A shelter that already belongs to the account that was just used: kind and proof.
var other: Dictionary = {}


func offered(kind: String) -> bool:
	return OS.get_name() != "Android" if kind == "apple" else true


# Google hands out one key per kind of phone. Neither is secret.
func client() -> String:
	return String(Settings.value("accounts/" + ("google_ios_client_id" if OS.get_name() == "iOS" else "google_web_client_id"), ""))


func ready_for(kind: String) -> bool:
	if !phone.here():
		return false
	return bool(Settings.value("accounts/apple", false)) if kind == "apple" else client() != ""


# Opens the phone's window and waits for the proof. "" when the player changes their mind.
func prove(kind: String) -> String:
	if !ready_for(kind):
		return ""
	return String((await phone.ask(kind, {"client": client()})).get("proof", ""))


# "LINKED", "OTHER" (this account has a shelter already), "SETUP" or "NO".
func sign_in(kind: String, proof := "") -> String:
	other = {}
	if proof == "":
		if !ready_for(kind):
			return "SETUP"
		proof = await prove(kind)
	if proof == "":
		return "NO"
	var code: String = await api.link(kind, proof)
	if code == "OTHER":
		other = {"kind": kind, "proof": proof}
	return code


func open_other() -> bool:
	if other.is_empty():
		return false
	var ok: bool = await api.move_to(other.kind, other.proof)
	other = {}
	return ok
