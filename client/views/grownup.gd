extends RefCounted
# Pages for safety: a question only a grown-up answers easily, how much may be spent, what may be counted, reporting
# another player, and the real shelter when there is one.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const PAGES = ["gate", "purse", "counting", "person", "report", "partner"]
const LIMITS = [0, 200, 700, 1500, 5000]
const REASONS = [
	["name", "Navnet er stygt", "The name is rude", "u_name"], ["look", "Noe ser stygt ut i dyresenteret", "Something in the shelter is rude", "u_home"],
	["bother", "Vil ikke la meg være i fred", "Won’t leave me alone", "u_friends"], ["other", "Noe annet", "Something else", "u_mail"]
]
var w: Control
var game: Node
# What the check was for, and until when it holds.
var after := ""
var until := 0
var sum := Vector2i(14, 7)
var typed := ""
var wrong := 0
var closed_until := 0
var note := ""
var person := ""
var partner: Dictionary = {}
var asked := false


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func show(name: String) -> float:
	match name:
		"gate":
			gate()
		"purse":
			purse()
		"counting":
			counting()
		"person":
			person_page()
		"report":
			report()
		"partner":
			partner_page()
	return 0


func grown() -> bool:
	return game.api.now() < until


# Asks first if needed. The page or purchase it was about opens by itself afterwards.
func ask(action: String) -> void:
	after = action
	typed = ""
	note = ""
	sum = Vector2i(randi_range(12, 19), randi_range(4, 9))
	game.menu = "gate"


func act(action: String) -> void:
	var part := action.split(":")
	match part[0]:
		"key":
			if game.api.now() < closed_until:
				return
			typed = "" if part[1] == "x" else (typed + part[1]).left(3)
			if typed.length() == str(sum.x * sum.y).length():
				if int(typed) == sum.x * sum.y:
					wrong = 0
					until = game.api.now() + 300
					game.menu = ""
					game.fx.play("done")
					game.act.call_deferred(after)
				else:
					wrong += 1
					ask(after)
					note = words("Det stemte ikke. Her er et nytt.", "Not quite. Here’s another one.")
					if wrong >= 3:
						wrong = 0
						closed_until = game.api.now() + 300
					game.fx.play("nope")
		"purse":
			if !grown():
				ask("purse")
			else:
				game.menu = "purse"
		"limit":
			if !grown():
				ask("purse")
				return
			game.busy = true
			var got: Dictionary = await game.api.online("limit", {"limit": int(part[1])})
			game.busy = false
			note = "" if got.get("code", "") == "OK" else words("Prøv igjen om litt.", "Please try again shortly.")
			await game.act("load")
			game.menu = "purse"
		"count":
			game.tracker.reply(part[1] == "yes")
			game.menu = "" if part.size() < 3 else "settings"
		"person", "report":
			if part.size() < 3:
				person = part[1] if part.size() > 1 else person
				game.menu = part[0]
				return
			game.busy = true
			var said: Dictionary = await game.api.social("report", part[1], int(game.s.revision), {"why": part[2]})
			game.busy = false
			var ok: bool = said.get("code", "") == "OK"
			await game.act("load")
			game.windows.social.asked = false
			game.windows.social.note = words("Takk for at du sa fra. Dere ser ikke hverandre lenger.", "Thanks for telling us. You won’t see each other anymore.") if ok else words("Du kan melde fra om fem spillere om dagen.", "You can report five players a day.") if said.get("code", "") == "LIMIT" else words("Prøv igjen om litt.", "Please try again shortly.")
			game.menu = "friends"
		"partner":
			game.menu = "partner"
		"site":
			var to := action.substr(5)
			if !to.begins_with("https://"):
				return
			if grown():
				if DisplayServer.get_name() != "headless":
					OS.shell_open(to)
			else:
				ask(action)


func gate() -> void:
	w.board_title(words("Er en voksen her?", "Is a grown-up here?"))
	if game.api.now() < closed_until:
		w.centred(Look.words(w.body, words("Hent en voksen, så prøver dere sammen om litt.", "Go and get a grown-up, then try again together in a little while."), 20))
		w.countdown(w.body, closed_until, words("Prøv igjen om %s", "Try again in %s")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	w.centred(Look.words(w.body, words("Dette er for voksne. Hva blir", "This part is for grown-ups. What is"), 19))
	w.centred(Look.words(w.body, "%d × %d = %s" % [sum.x, sum.y, typed if typed != "" else "?"], 40, Color.WHITE, true))
	if note != "":
		w.centred(Look.words(w.body, note, 17, Color("a8621f")))
	for keys in ["12345", "67890"]:
		var row: HBoxContainer = w.line(w.body, 8)
		for k: String in keys:
			w.button(row, k, "key:" + k, Look.CREAM).custom_minimum_size = Vector2(76, 58)
	w.button(w.line(w.body), words("Visk ut", "Clear"), "key:x", Look.STONE)


func purse() -> void:
	w.board_title(words("For voksne", "For grown-ups"))
	var p: Dictionary = game.s.get("purse", {"limit": 700, "spent": 0})
	w.centred(Look.words(w.body, words("Hvor mye kan brukes på diamanter hver måned?", "How much may be spent on diamonds each month?"), 21))
	var row: HBoxContainer = w.line(w.body, 8)
	for n: int in LIMITS:
		var b: Button = w.button(row, words("Ingenting", "Nothing") if n == 0 else "%d kr" % n, "limit:%d" % n, Look.GREEN if int(p.limit) == n else Look.CREAM)
		b.custom_minimum_size = Vector2(118, 62)
	w.centred(Look.words(w.body, words("Brukt denne måneden: %d kr", "Spent this month: %d kr") % int(p.spent), 19))
	if p.has("next"):
		w.countdown(w.body, int(p.next.at), words("%d kr gjelder om", "%d kr starts in") % int(p.next.limit) + " %s").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if note != "":
		w.centred(Look.words(w.body, note, 17, Color("a8621f")))
	w.centred(Look.words(w.body, words("En lavere grense gjelder med en gang, en høyere først i morgen. Beløpene er i norske kroner etter vår egen prisliste.", "A lower limit counts at once, a higher one from tomorrow. The amounts are Norwegian kroner from our own price list."), 16, Color(Look.INK, .8)))
	w.centred(Look.words(w.body, words("Telefonen kan også kreve passord for kjøp. Det slår du på i telefonens innstillinger.", "Your phone can also ask for a password before every purchase. You turn that on in the phone’s settings."), 16, Color(Look.INK, .8)))


# Yes and no are equally big and equally easy, and nothing is counted before the answer.
func counting() -> void:
	w.board_title(words("Kan vi telle litt?", "May we count a little?"))
	w.centred(Look.words(w.body, words("Vi vil gjerne vite hvor nye spillere stopper opp og om spillet krasjer, så vi kan gjøre det bedre.", "We’d like to know where new players get stuck and if the game crashes, so we can make it better."), 20))
	w.centred(Look.words(w.body, words("Vi teller alle sammen under ett. Navnet ditt, dyrene dine og hvem du er, blir ikke sendt med.", "We count everyone together. Your name, your animals and who you are aren’t sent along."), 18))
	w.centred(Look.words(w.body, words("Er du barn? Spør en voksen først. Du kan ombestemme deg i innstillingene.", "Are you a child? Ask a grown-up first. You can change your mind in Settings."), 16, Color(Look.INK, .8)))
	var row: HBoxContainer = w.line(w.body, 16)
	for k: Array in [["count:no", words("Nei takk", "No thanks")], ["count:yes", words("Ja, det er greit", "Yes, that’s fine")]]:
		w.button(row, k[1], k[0] + (":again" if game.tracker.answer != "" else ""), Look.TEAL).custom_minimum_size = Vector2(230, 60)


func person_page() -> void:
	w.board_title(game.windows.social.call_of(person))
	# From the lists it may well be somebody who is not a friend yet.
	if person in game.s.get("social", {}).get("friends", []):
		w.button(w.line(w.body), words("Fjern som venn", "Remove friend"), "?friend:remove:" + person, Look.CREAM).custom_minimum_size = Vector2(360, 56)
	else:
		w.button(w.line(w.body), words("Bli venner", "Add friend"), "friend:invite:" + person, Look.GREEN, "u_plus").custom_minimum_size = Vector2(360, 56)
	w.button(w.line(w.body), words("Blokker", "Block"), "?friend:block:" + person, Look.CREAM, "u_cross").custom_minimum_size = Vector2(360, 56)
	w.button(w.line(w.body), words("Meld fra", "Report"), "report:" + person, Look.RED, "u_bell").custom_minimum_size = Vector2(360, 56)
	w.centred(Look.words(w.body, words("Den andre får ikke vite det.", "They won’t be told."), 16, Color(Look.INK, .8)))


func report() -> void:
	w.board_title(words("Hva er galt?", "What’s wrong?"))
	for r: Array in REASONS:
		w.button(w.line(w.body), Lang.at(r, 1), "report:%s:%s" % [person, r[0]], Look.CREAM, r[3]).custom_minimum_size = Vector2(440, 54)
	w.centred(Look.words(w.body, words("Vi ser på det, og dere blir skilt med en gang. Den andre får ikke vite hvem som sa fra.", "We’ll look into it, and you’ll be kept apart right away. They won’t know who told us."), 16, Color(Look.INK, .8)))


# Only filled in when an agreement with a real shelter is signed. Until then the server says "nobody" and nothing is shown.
func fetch() -> void:
	if asked:
		return
	asked = true
	var got: Dictionary = await game.api.online("partner")
	partner = got if got.get("code", "") == "OK" else {}
	if partner.size() and game.menu == "gems":
		game.draw_ui()


func strip(parent: Node) -> void:
	if partner.is_empty():
		return
	var row: HBoxContainer = w.entry(parent, "u_heart", words("%d %% av det vi sitter igjen med, går til %s", "%d%% of what we’re left with goes to %s") % [int(partner.percent), partner.name], 0, 0, Color("ffe3e0"))
	w.button(row, words("Se dyrene", "Meet the animals"), "partner", Look.RED, "u_paw")


func partner_page() -> void:
	w.board_title(partner.get("name", ""))
	w.centred(Look.words(w.body, words("Et ekte dyresenter. Så langt har de fått %d kr fra spillet.", "A real shelter. So far they have received %d kr from the game.") % int(partner.get("given", 0)), 19))
	var list: VBoxContainer = w.downwards(300)
	for a: Dictionary in partner.get("animals", []):
		var row: HBoxContainer = w.entry(list, "u_paw", "%s, %s\n%s" % [a.name, a.age, Lang.of(a)], 0, 0)
		w.button(row, words("Les mer", "Read more"), "site:" + a.url, Look.GOLD)
	w.button(w.line(w.body), words("Besøk nettsiden", "Visit their website"), "site:" + partner.get("url", ""), Look.TEAL, "u_globe")
