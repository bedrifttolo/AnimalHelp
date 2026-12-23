extends Node
# Diamonds for money. The phone's shop shows its own price and asks the player; the server then checks the
# receipt with Apple or Google before anything is handed out.
signal delivered(result: Dictionary)
const PACKS = preload("res://domain/life_data.gd").PACKS
var api: Node
var phone: Node
var prices: Dictionary = {}


# Asked for when the diamond shelf opens. Also brings back purchases that were interrupted.
func open() -> void:
	if prices.is_empty() and phone.here():
		if !phone.news.is_connected(late):
			phone.news.connect(late)
		prices = (await phone.ask("prices", {"skus": PACKS.map(func(p): return p.sku)}, 20.0)).get("prices", {})


func price(pack: Dictionary) -> String:
	return prices.get(pack.sku, "%d kr" % int(pack.nok))


func local() -> bool:
	return !phone.here() and OS.is_debug_build()


# Asks the shop, then the server. {"code": "OK", "gems": n} when the diamonds are in place.
func buy(sku: String) -> Dictionary:
	if local():
		return await api.online("buy", {"platform": "test", "sku": sku})
	await open()
	if !(sku in prices):
		return {"code": "SETUP"}
	var deal: Dictionary = await phone.ask("buy", {"sku": sku})
	return await deliver(deal) if deal.get("code", "") == "PAID" else deal


func deliver(deal: Dictionary) -> Dictionary:
	var platform := "google" if OS.get_name() == "Android" else "apple"
	var got: Dictionary = await api.online("buy", {"platform": platform, "receipt": deal.receipt})
	# The shop hears that it is delivered only after the server has said yes. Otherwise it is offered again.
	if got.get("code", "") in ["OK", "USED"]:
		phone.say({"id": 0, "do": "done", "key": deal.key})
		return got
	# Paid, but not delivered yet. The phone's shop offers it again next time.
	return {"code": "WAIT"}


func late(deal: Dictionary) -> void:
	if deal.get("code", "") == "PAID":
		delivered.emit(await deliver(deal))
