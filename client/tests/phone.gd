extends SceneTree
# The diamond shop and sign-in against a stand-in phone: prices, a purchase, a cancelled one, one that waits for a
# parent, one that was interrupted, and an account that is deleted.
var game: Node
var asked: Array = []
var receipts: Array = []
var reply: Dictionary = {}


class Desk:
	extends Node
	var test: Object
	var code := "OK"

	func online(_action: String, more := {}) -> Dictionary:
		test.receipts.append(more.receipt)
		return {"code": code, "gems": 80}


func _initialize() -> void:
	start.call_deferred()


func check(ok: bool, what: String) -> void:
	if !ok:
		printerr("ERROR: phone ", what, " • ", asked, receipts, game.error_text)
		quit(1)


func start() -> void:
	game = load("res://scenes/Harbor.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	while game.busy:
		await process_frame
	game.hush = true
	await game.act("skip")
	var counter: Node = game.shop_counter
	check(counter.local(), "a Mac has the test shop")
	game.phone.pretend = func(q: Dictionary) -> Dictionary:
		asked.append(q["do"])
		return {"prices": {counter.PACKS[0].sku: "NOK 29.00"}} if q["do"] == "prices" else {} if q["do"] == "done" else reply
	var desk := Desk.new()
	desk.test = self
	root.add_child(desk)
	counter.api = desk
	await counter.open()
	check(counter.price(counter.PACKS[0]) == "NOK 29.00", "the phone's own price")
	check((await counter.buy(counter.PACKS[1].sku)).code == "SETUP", "a pack the shop does not sell")
	reply = {"code": "PAID", "key": "k1", "receipt": "r1"}
	check((await counter.buy(counter.PACKS[0].sku)).code == "OK", "bought")
	check(asked == ["prices", "buy", "done"] and receipts == ["r1"], "delivered, then the shop is told")
	for code: String in ["NO", "LATER"]:
		reply = {"code": code}
		check((await counter.buy(counter.PACKS[0].sku)).code == code, code)
	check(receipts.size() == 1, "nothing sent without a payment")
	# Paid while the server is away: not marked as delivered, so it comes back.
	desk.code = "SETUP"
	reply = {"code": "PAID", "key": "k2", "receipt": "r2"}
	check((await counter.buy(counter.PACKS[0].sku)).code == "WAIT" and asked.back() == "buy", "kept for later")
	desk.code = "OK"
	var seen: Array = []
	counter.delivered.connect(func(got): seen.append(got.code))
	game.phone.take(JSON.stringify({"id": 0, "code": "PAID", "key": "k2", "receipt": "r2"}))
	for i in 5:
		await process_frame
	check(seen == ["OK"] and asked.back() == "done", "interrupted purchase arrives")
	var settings := preload("res://services/settings.gd")
	settings.pretend = {"accounts/google_web_client_id": ""}
	var before := asked.size()
	check(await game.accounts.sign_in("google") == "SETUP" and asked.size() == before, "no key, no window")
	settings.pretend = {"accounts/google_web_client_id": "test"}
	reply = {"proof": ""}
	check(await game.accounts.sign_in("google") == "NO", "changed their mind")
	reply = {"proof": "x.y.z"}
	check(await game.accounts.sign_in("google") == "NO", "the server refuses a made-up proof")
	check((await game.api.online("erase", {"sure": "erase"})).get("code") == "OK", "erased")
	print("PASS phone")
	quit()
