extends RefCounted
# One window for every new home: a family on a visit, two families in a story, the owner who was found, lasting care,
# and the player's own house. Always the same cards: who, how they live, how well it fits, what is good, what is not.
const Look = preload("res://views/theme.gd")
const Lang = preload("res://domain/lang.gd")
const Life = preload("res://domain/life.gd")
const Homes = preload("res://domain/homes.gd")
const Families = preload("res://domain/families.gd")
const Appearance = preload("res://domain/appearance.gd")
var w: Control
var game: Node


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func show(name: String) -> float:
	var s: Dictionary = game.s
	var n: int = game.chosen
	if name == "suitors" or name == "adopthere" and int(s.step) == 12 and int(s.caseNo) == n:
		story()
	elif name == "families" or s.has("family") and n in s.family.picks.map(func(v): return int(v)):
		visit()
	else:
		waiting(n)
	return 0


# Families have fallen for someone. Who they are, how well it fits, and what they give to the rescue work.
func visit() -> void:
	var s: Dictionary = game.s
	w.board_title(words("En familie på besøk", "A family is visiting"))
	if !s.has("family"):
		w.centred(Look.words(w.body, words("Neste familie er på vei. Stell dyrene så lenge!", "The next family is on the way. Look after the animals meanwhile!"), 19))
		if int(s.get("familyAt", 0)) > game.api.now():
			w.centred(w.countdown(w.body, int(s.familyAt), words("Neste besøk om %s", "Next visit in %s"), 17))
		return
	var f: Dictionary = s.family
	var row: HBoxContainer = w.line(w.body, 10)
	var ready := true
	for n: Variant in f.picks:
		ready = friend(row, int(n), game.resident(int(n)), f.picks.size() == 1) and ready
	var cards: Array = []
	var offers: Array = f.get("offers", [])
	for i in offers.size():
		cards.append(family(offers[i], "do:haggle:%d:%d" % [int(f.no), i], "?do:adopt:%d:%d" % [int(f.no), i], ready))
	var one := int(f.picks[0])
	if f.picks.size() == 1 and may_stay(one, game.resident(one)):
		cards.append(you(one, game.resident(one), ready))
	if cards.size() > 1:
		w.board_title(words("Hvem passer best?", "Who is the best match?"))
	if offers.is_empty():
		w.button(w.line(w.body, 10), words("Ja, bli en familie!", "Yes, become a family!"), "do:adopt:%d" % int(f.no), Look.GREEN if ready else Look.STONE, "u_heart", !ready)
	spread(cards, offers)
	var foot: HBoxContainer = w.line(w.body, 16)
	w.countdown(foot, int(f.until), words("De venter i %s", "They will wait for %s"), 15)
	w.button(foot, words("Ikke denne gangen", "Not this time"), "?do:later:%d" % int(f.no), Look.CREAM)


# The same choice in the story of one friend.
func story() -> void:
	var s: Dictionary = game.s
	var i := int(s.caseNo)
	w.board_title(words("Hvem passer best?", "Who is the best match?"))
	friend(w.line(w.body, 12), i, s, true)
	var offers: Array = s.get("suitors", [])
	var cards: Array = []
	for k in offers.size():
		cards.append(family(offers[k], "do:haggle:0:%d" % k if i > 0 else "", ["left", "right"][k], true))
	if cards.is_empty():
		cards = known(i)
	if !game.rehearsal and may_stay(i, s):
		cards.append(you(i, s, true))
	spread(cards, offers)
	if i % 10 == 8:
		w.centred(Look.words(w.body, words("Varig fosterhjem: Daria følger med og hjelper så lenge det trengs.", "Long-term foster: Daria keeps in touch and helps for as long as it takes."), 15, Color(Look.INK, .8)))


# Homes the server has no numbers for: the owner who was found, lasting care, and the practice story without a net.
func known(i: int) -> Array:
	match i % 10:
		3:
			w.board_title(words("Eieren er funnet!", "The owner is found!"))
			return [{
				"face": "who_" + Homes.stranger(i * 2), "name": words("Ida", "Ivy"), "sub": words("Eieren", "The owner"),
				"facts": [["u_check", words("Daria har bekreftet identiteten.", "Daria has confirmed the identity.")], ["u_home", words("Hjemme venter den gamle kurven.", "The old basket is waiting at home.")]],
				"fit": 98, "why": [[true, words("De kjenner hverandre fra før", "They already know each other")], [true, words("Har lett hele tiden", "Never stopped looking")]],
				"yes": "left", "ready": true
			}]
		9:
			w.board_title(words("Hva er best nå?", "What is best now?"))
			return [
				{
					"face": "who_ada", "name": words("Varig omsorg", "Lasting care"), "sub": words("Daria og en fosterfamilie", "Daria and a foster family"),
					"facts": [["u_home", words("En rolig krok og faste folk.", "A quiet corner and people it knows.")]],
					"fit": -1, "why": [[true, words("Aldri alene, med Daria like ved", "Never alone, with Daria close by")], [true, words("Mynter til redningsarbeidet", "Coins for the rescue work")]],
					"yes": "left", "ready": true
				},
				{
					"face": "u_book", "name": words("Minnebok", "Memory book"), "sub": words("En stille slutt på historien", "A quiet end to the story"),
					"facts": [["u_heart", words("Boken samler sporene dere fant sammen.", "The book keeps the clues you found together.")]],
					"fit": -1, "why": [[true, words("Alt dere husker, blir tatt vare på", "Everything you remember is kept")], [false, words("Ingen belønning", "No reward")]],
					"yes": "right", "ready": true
				}
			]
	var out: Array = []
	for k in 2:
		var it: Array = Families.ALL[(i * 2 + k) % 60]
		var facts: Array = Array(Lang.at(it, 2).split(", ")).map(func(t): return ["u_home" if out.is_empty() else "u_paw", t.substr(0, 1).to_upper() + t.substr(1)])
		out.append({
			"face": "who_" + Homes.stranger(i * 2 + k), "name": Lang.at(it), "sub": words("Godkjent av Daria", "Approved by Daria"), "facts": facts,
			"fit": 90 - 6 * k, "why": [[true, Homes.why("calm+" if k == 0 else "yard+")]], "yes": ["left", "right"][k], "ready": true
		})
	return out


# Nobody has asked for this one yet. What a family would mean, when they may come, and what it means to keep the friend.
func waiting(n: int) -> void:
	var c: Dictionary = game.resident(n)
	if c.is_empty() or c.has("mine"):
		w.board_title(words("Hvem passer best?", "Who is the best match?"))
		w.centred(Look.words(w.body, words("%s har funnet hjemmet sitt.", "%s has found a home.") % game.title_for(n), 19))
		return
	w.board_title(words("Et hjem til %s", "A home for %s") % game.title_for(n))
	var ready := friend(w.line(w.body, 12), n, c, true)
	var now: int = game.api.now()
	var settling: bool = game.settling(c)
	var paused: bool = c.get("kept", false)
	var facts: Array = []
	var card := {"face": "u_family", "name": words("En familie", "A family"), "fit": -1, "coins": -1, "ready": true}
	if n % 10 == 3:
		card.merge({"name": words("Eieren", "The owner"), "sub": words("Noen savner %s", "Somebody misses %s") % game.title_for(n)}, true)
		facts.append(["u_paw", words("Følg historien, så finner Daria eieren.", "Follow the story, and Daria finds the owner.")])
		card.why = [[true, words("De kjenner hverandre fra før", "They already know each other")]]
	else:
		card.sub = words("Besøk er satt på pause", "Visits are paused") if paused else words("Ingen spør akkurat nå", "Nobody is asking just now")
		facts.append(["u_paw", words("Følg historien, så kommer to familier for å hilse på.", "Follow the story, and two families come to say hello.")])
		if !paused:
			facts.append(["u_family", words("Familier kommer også på besøk av seg selv.", "Families also drop by on their own.")])
		card.why = [[true, words("Du ser hvor godt de passer før du velger", "You see how well they fit before you choose")], [true, words("Mynter til redningsarbeidet", "Coins for the rescue work")], [false, words("Flytter fra øya, men skriver hjem", "Moves off the island, but writes home")]]
	if settling:
		facts.append(["u_clock", words("Blir kjent her først: %s", "Settling in first: %s"), int(c.until)])
	elif n % 10 != 3 and !paused and !game.s.has("family") and int(game.s.get("familyAt", 0)) > now:
		facts.append(["u_clock", words("Neste besøk om %s", "Next visit in %s"), int(game.s.familyAt)])
	card.facts = facts
	card.more = []
	if n % 10 != 3:
		card.more.append([words("Tillat besøk", "Allow visits") if paused else words("Pause besøk", "Pause visits"), "do:keep:%d" % n, Look.PLUM if paused else Look.CREAM])
	if !settling:
		card.more.append([words("Følg historien", "Follow the story"), "open:%d" % n, Look.GOLD])
	var cards: Array = [card]
	if may_stay(n, c):
		cards.append(you(n, c, ready))
	spread(cards, [])
	if n % 10 in [8, 9]:
		w.centred(Look.words(w.body, words("Daria: Denne vennen trenger et fosterhjem med ekstra tid, så den kan ikke flytte inn hos deg.", "Daria: This friend needs a foster home with extra time, so it cannot move in with you."), 15, Color(Look.INK, .8)))


# The animal it is all about: picture, age, manners, and whether it needs care before anybody moves.
func friend(row: Node, n: int, c: Dictionary, alone: bool) -> bool:
	var story_: bool = int(game.s.step) == 12 and int(game.s.caseNo) == n
	var ok := story_ or Life.groomed(c)
	var h: HBoxContainer = w.line(w.card(row, 0, 74, Color("e9f7cf") if ok else Color("fffaf0")), 10)
	w.goods_picture(h, game.portrait(n), 58)
	var t := VBoxContainer.new()
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.add_theme_constant_override("separation", 0)
	h.add_child(t)
	Look.words(t, game.title_for(n), 20)
	if c.has("age"):
		Look.words(t, "%s, %s" % [game.breed_of(n), game.age_text(c)], 14, Color(Look.INK, .75))
	if alone:
		ways(h, c)
	if !ok:
		w.button(h, words("Stell først", "Care first"), "salon:%d" % n, Look.GOLD, "u_soap")
	return ok


# What this animal is like, in a few words, so the percentages make sense.
func ways(row: Node, c: Dictionary) -> void:
	var t: Array = c.get("traits", [])
	if t.size() < 5:
		return
	var said := PackedStringArray()
	for it: Array in [[1, words("rolig", "calm"), words("full av fart", "full of energy")], [0, words("sjenert", "shy"), words("glad i folk", "loves people")], [4, words("selvstendig", "independent"), words("vil ha selskap", "wants company")], [3, "", words("nysgjerrig ute", "curious outdoors")]]:
		if float(t[it[0]]) >= 55 and it[2] != "":
			said.append(it[2])
		elif float(t[it[0]]) < 36 and it[1] != "":
			said.append(it[1])
	if !said.is_empty():
		Look.words(row, "•  " + ",  ".join(said.slice(0, 3)), 16, Color(Look.INK, .85))


# The same rule as on the server: only a friend who lives here, is not on the way to an owner or in lasting care.
func may_stay(n: int, c: Dictionary) -> bool:
	return n % 10 not in [3, 8, 9] and !c.is_empty() and !c.has("mine") and !c.get("partner", false) and int(c.step) >= 9


func family(o: Dictionary, ask: String, yes: String, ready: bool) -> Dictionary:
	return {
		"face": "who_" + Homes.figure(o.p), "name": Homes.whole(o.p), "sub": Homes.habit(o.p), "facts": Homes.about(o.p), "fit": int(o.fit),
		"why": o.why.map(func(k): return [k.ends_with("+"), Homes.why(k)]) + ([[true, words("Sender ca. %d mynter om dagen i takk", "Sends about %d coins a day in thanks") % int(o.thanks)]] if int(o.get("thanks", 0)) else []),
		"hearts": int(o.get("hearts", 0)), "coins": int(o.get("coins", 0)), "ask": ask, "asked": int(o.get("asked", 0)),
		"yes": yes, "ready": ready
	}


# The player as a home, measured just like everybody else.
func you(n: int, c: Dictionary, ready: bool) -> Dictionary:
	var beds: Dictionary = game.s.get("pets", {"used": 0, "total": 3})
	var need := 2 if Appearance.pair(n) else 1
	var room := int(beds.used) + need <= int(beds.total)
	var match_ := Homes.suit(c, Homes.ISLAND, game.feline(n))
	var why: Array = [[true, words("Blir hos deg for alltid", "Stays with you for good")]]
	for k: String in match_.why.filter(func(q): return q.ends_with("+")).slice(0, 2) + match_.why.filter(func(q): return q.ends_with("-")).slice(0, 1):
		why.append([k.ends_with("+"), Homes.why(k)])
	why.append([false, words("Ingen mynter til redningsarbeidet", "No coins for the rescue work")])
	var facts: Array = [["u_bag", words("Driver dyresenteret og er her hele dagen", "Runs the shelter and is here all day")], ["u_home", words("En hage ved sjøen og venner å leke med", "A seaside garden and friends to play with")], ["u_heart", words("Mine dyr %d/%d", "My pets %d/%d") % [int(beds.used), int(beds.total)]]]
	if need == 2:
		facts.append(["u_paw", words("De to blir sammen og trenger to plasser.", "They stay together and need two beds.")])
	if !room:
		why.append([false, words("Fullt hos deg. Mer plass på nivå 10, 25 og 50.", "Your home is full. More room at levels 10, 25 and 50.")])
	return {"face": "", "name": words("Du", "You"), "sub": words("Adopter selv", "Adopt yourself"), "facts": facts, "fit": match_.fit, "why": why, "coins": 0, "hearts": 6, "yes": "?mine:%d" % n, "ready": ready and room, "label": words("Adopter", "Adopt"), "own": true}


func spread(cards: Array, offers: Array) -> void:
	if Homes.dilemma(offers):
		w.centred(Look.words(w.body, words("Daria: Den ene gir mye mer til redningsarbeidet. Det kan være det rette hjemmet, eller feil. Hvor blir vennen vår lykkeligst?", "Daria: One of them gives much more to the rescue work. It may be the right home, or the wrong one. Where would our friend be happiest?"), 16, Color("8a3f1f")))
	var both: HBoxContainer = w.line(w.body, 14 if cards.size() < 3 else 10)
	for d: Dictionary in cards:
		draw(both, d, 560 if cards.size() == 1 else 412 if cards.size() == 2 else 366)


func draw(parent: Node, d: Dictionary, wide: float) -> void:
	var v: VBoxContainer = w.card(parent, wide, 0, Color("fff1dc") if d.has("own") else Color("fffaf0"))
	v.add_theme_constant_override("separation", 5 if wide > 400 else 3)
	var big := 78 if wide > 400 else 62
	var top: HBoxContainer = w.line(v, 10)
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	if d.face == "":
		game.hud.portrait.frame(top, game.s.get("me", {}), big)
	else:
		w.goods_picture(top, d.face, big)
	var t := VBoxContainer.new()
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_constant_override("separation", 0)
	top.add_child(t)
	Look.words(t, d.name, 21).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Look.words(t, d.get("sub", ""), 14, Color(Look.INK, .7)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for it: Array in d.facts:
		var h: HBoxContainer = w.line(v, 7)
		h.alignment = BoxContainer.ALIGNMENT_BEGIN
		Look.picture(h, it[0], 22)
		var l: Label = w.countdown(h, it[2], it[1], 15) if it.size() > 2 else Look.words(h, it[1], 15)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if int(d.fit) >= 0:
		meter(v, int(d.fit))
	var g := VBoxContainer.new()
	g.add_theme_constant_override("separation", 1)
	v.add_child(g)
	for k: Array in d.why:
		var h: HBoxContainer = w.line(g, 6)
		h.alignment = BoxContainer.ALIGNMENT_BEGIN
		Look.picture(h, "u_check" if k[0] else "u_cross", 17)
		var l: Label = Look.words(h, k[1], 14, Color("3f7a2a") if k[0] else Color("a8432f"))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(space)
	var act: HBoxContainer = w.line(v, 8)
	if int(d.get("coins", -1)) >= 0:
		Look.picture(act, "u_coin", 28)
		Look.words(act, str(int(d.coins)), 22)
	if int(d.get("hearts", 0)) != 0:
		Look.picture(act, "u_heart", 26)
		Look.words(act, "%+d" % int(d.hearts), 20, Color("3f7a2a") if int(d.hearts) > 0 else Color("a8432f"))
	if d.get("ask", "") != "":
		match int(d.asked):
			0:
				w.button(act, words("Be om litt mer", "Ask for more"), d.ask, Look.CREAM)
			1:
				Look.words(act, words("Ga litt ekstra!", "Added a little!"), 14, Color("3f7a2a"))
			2:
				Look.words(act, words("Det er alt de kan gi", "That is all they can give"), 14, Color(Look.INK, .7))
	for b: Array in d.get("more", []):
		w.button(act, b[0], b[1], b[2])
	if d.has("yes"):
		# Three cards side by side are narrower, and then the choice gets a line of its own.
		w.button(act if wide > 400 or d.get("ask", "") == "" else w.line(v, 8), d.get("label", words("Velg", "Choose")), d.yes, Look.GREEN if d.ready else Look.STONE, "u_heart", !d.ready)


func meter(v: Node, fit: int) -> void:
	var tint := Homes.tint(fit)
	var m: HBoxContainer = w.line(v, 8)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(120, 20)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.value = fit
	bar.add_theme_stylebox_override("background", Look.inset_(Color("d9c08c"), 10))
	bar.add_theme_stylebox_override("fill", Look.Sheet.new().add(tint.darkened(.2), 9).add(tint, 8, Vector4(0, 0, 0, 3)))
	m.add_child(bar)
	Look.words(m, words("%d %% match", "%d%% match") % fit, 19, tint.darkened(.25))
