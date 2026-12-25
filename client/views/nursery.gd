extends RefCounted
# The nursery: mothers, their little ones, who suits whom, and the book of crosses.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Farm = preload("res://domain/farm.gd")
const Life = preload("res://domain/life.gd")
const Appearance = preload("res://domain/appearance.gd")
const Recipes = preload("res://domain/breeds.gd")
var w: Control
var game: Node
# "" the nests, "who" one of our own, "with" the other one, "book" all crosses.
var page := ""
var chosen := 0


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func show() -> float:
	match page:
		"who":
			who()
		"with":
			partner()
		"book":
			book()
		_:
			nests()
	return 0


func turn(to: String) -> void:
	page = to.get_slice(":", 0)
	if to.contains(":"):
		chosen = int(to.get_slice(":", 1))


func breed(id: String) -> String:
	return Lang.of(Appearance.by_id(id))


func looks(p: Dictionary) -> String:
	return " × ".join(p.mix.map(breed)) if p.mix.size() == 2 else breed(p.b)


func sex(s: String) -> String:
	return words("hunn", "female") if s == "f" else words("hann", "male")


func cross(a: String, b: String) -> String:
	var pair := [a, b]
	pair.sort()
	return Recipes.RECIPES.get("+".join(pair), "")


func crosses() -> Array:
	return Recipes.RECIPES.values()


func parent_name(p: Dictionary) -> String:
	return p.name if p.name != "" else words("Ukjent", "Unknown") if p.id is String and p.id == "unknown" else breed(p.b)


# Somebody who lives here has a face of their own. Guests from the village wear one of the colours of their breed.
func likeness(p: Dictionary) -> String:
	if !p.id is String and !game.resident(int(p.id)).is_empty():
		return game.portrait(int(p.id))
	return "pet_%s.%d" % [p.b, absi(hash(p.name)) % 60]


# A picture that stays dark until the cross has been met.
func shadow(parent: Node, id: String, size: float) -> void:
	var picture := Look.picture(parent, "pet_" + id, size)
	if !game.s.get("mixes", {}).has(id):
		picture.modulate = Color(.16, .10, .06, .55)


func nests() -> void:
	var s: Dictionary = game.s
	w.board_title(words("Barnestua", "The nursery"))
	var list: VBoxContainer = w.downwards(392)
	var room := int(s.get("nestRoom", 1))
	var level: int = game.current_level()
	for x: Dictionary in s.get("nests", []):
		var v: VBoxContainer = w.card(list, 0, 92, Color("e9f7cf") if x.has("pups") else Color("fffaf0"))
		v.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var h: HBoxContainer = w.line(v, 10)
		h.alignment = BoxContainer.ALIGNMENT_BEGIN
		Look.picture(h, likeness(x.mom), 58)
		Look.picture(h, "u_heart", 22)
		if x.dad.id is String and x.dad.id == "unknown":
			Look.picture(h, likeness(x.dad), 58).modulate = Color(.16, .10, .06, .55)
		else:
			Look.picture(h, likeness(x.dad), 58)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(text)
		Look.words(text, words("%s og %s", "%s and %s") % [parent_name(x.mom), parent_name(x.dad)], 20)
		if !x.has("pups"):
			w.countdown(text, int(x.due), words("De små kommer om %s", "The little ones arrive in %s"), 17)
			Look.words(text, words("Plasser holdt av: %d", "Places kept ready: %d") % int(x.get("room", 1)), 15, Color("3f8a2f"))
			hurry(h, x, int(x.due))
			continue
		if !x.get("seen", false):
			Look.words(text, words("Det piper i teppene!", "Tiny squeaks from the blankets!"), 17)
			w.button(h, words("Kikk inn", "Peek in"), "do:hello:%d" % int(x.no), Look.GREEN, "u_heart")
			continue
		if int(x.out) > game.api.now():
			w.countdown(text, int(x.out), words("Sover hos mor i %s til. Egne plasser er klare.", "Sleeping with their mother for %s. Their own places are ready."), 17)
			hurry(h, x, int(x.out))
		else:
			Look.words(text, words("Store nok til å klare seg selv", "Big enough to look after themselves"), 17)
			w.button(h, words("Flytt inn", "Move in"), "do:wean:%d" % int(x.no), Look.GREEN, "u_home")
		var row: HBoxContainer = w.line(v, 14)
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		for p: Dictionary in x.pups:
			var one: HBoxContainer = w.line(row, 6)
			Look.picture(one, "pup_%s.%d" % [p.b, int(p.coat) + 5 * int(p.get("tint", 0))], 44)
			Look.words(one, "%s\n%s, %s" % [p.name, looks(p), sex(p.sex)], 15)
	for i in maxi(0, room - s.get("nests", []).size()):
		var free: HBoxContainer = w.entry(list, "g_blanket", words("Et ledig rede", "An empty nest"), 0, 0, Color("fff3c4"))
		if level < int(Life.Data.NEST.level):
			w.level_tag(free, int(Life.Data.NEST.level))
		elif !room_for(false) and !room_for(true):
			Look.snug(Look.words(free, reason("CRIBS"), 15), 330)
			w.button(free, words("Flere hus", "More houses"), "goto:shop:dog", Look.GOLD, "doghouse")
		else:
			w.button(free, words("Planlegg et kull", "Plan a litter"), "nursery:who", Look.GREEN, "u_plus")
	if !s.built.has(str(int(Life.Data.NEST.built))):
		w.entry(list, Look.house(int(Life.Data.NEST.built)), words("Bygg familierommet for ett rede til", "Build the family room for one more nest"), 0, 0, Color("ece2ca"))
	if int(s.get("house", 1)) < int(Life.Data.NEST.house):
		w.entry(list, "u_house", words("Hovedhuset på nivå %d gir ett rede til", "The main house at level %d adds one more nest") % int(Life.Data.NEST.house), 0, 0, Color("ece2ca"))
	var pages: HBoxContainer = w.entry(list, "u_book", words("Blandingsboka", "The book of crosses"), s.get("mixes", {}).size(), crosses().size())
	w.button(pages, words("Åpne", "Open"), "nursery:book", Look.GOLD)
	var calm: bool = s.get("calm", false)
	var switch_: HBoxContainer = w.entry(list, "u_event", words("Overraskelseskull", "Surprise litters"), 0, 0)
	w.button(switch_, words("Av", "Off") if calm else words("På", "On"), "do:calmly", Look.STONE if calm else Look.GREEN)
	w.entry(list, "u_vaccine", words("Daria passer på at begge er voksne, friske og ikke i slekt. Etterpå hviler mor i to uker.", "Dr. Daria makes sure both are grown up, healthy and unrelated. Afterwards the mother rests for two weeks."), 0, 0, Color("ece2ca"))


# The little ones need places of their own later, so a litter is only planned when there is one free.
func room_for(cat: bool) -> bool:
	return int(game.s.places.get("cribs", {}).get("cat" if cat else "dog", 1)) > 0


func hurry(h: Node, x: Dictionary, end: int) -> void:
	var cost := Look.rush(end - game.api.now())
	w.button(h, " %d" % cost, "?do:rush:nest:%d:%d" % [int(x.no), cost], Look.CREAM, "u_gem", int(game.s.get("gems", 0)) < cost)


# Why someone has to wait, in the vet's words.
func reason(code: String) -> String:
	return {
		"YOUNG": words("Ikke voksen ennå", "Not grown up yet"), "OLD": words("Nyter pensjonisttilværelsen", "Enjoying retirement"),
		"NESTING": words("Venter allerede små", "Already expecting"), "RESTING": words("Hviler etter forrige kull", "Resting after the last litter"),
		"CARE": words("Trenger vaksine og godt stell først", "Needs a vaccine and good care first"), "PAIR": words("Kom hit sammen med familien", "Came here with family"),
		"OWNER": words("Eieren leter etter denne vennen", "The owner is looking for this friend"), "KIN": words("I slekt", "Related"),
		"CRIBS": words("De små trenger en ledig plass først", "Little ones need a free place first"),
		"ADVICE": words("Daria fraråder det. De små kunne blitt syke.", "Dr. Daria advises against it. The little ones could be ill.")
	}.get(code, "")


func who() -> void:
	w.board_title(words("Hvem skal bli forelder?", "Who will be a parent?"))
	var list: VBoxContainer = w.downwards(392)
	w.button(w.line(list, 10), words("‹ Tilbake", "‹ Back"), "nursery:", Look.CREAM)
	var all: Array = game.s.get("residents", []).filter(func(c): return !c.get("partner", false) and c.has("life"))
	if all.is_empty():
		w.centred(Look.words(list, words("Ta imot noen dyr først.", "Welcome some animals first."), 19))
	all.sort_custom(func(a, b): return int(a.get("bar", "") != "") < int(b.get("bar", "") != ""))
	for c: Dictionary in all:
		var id := int(c.caseNo)
		var bar: String = c.get("bar", "")
		if bar == "" and !room_for(game.feline(id)):
			bar = "CRIBS"
		var h: HBoxContainer = w.entry(list, game.portrait(id), "%s  •  %s, %s, %s%s" % [game.title_for(id), game.breed_of(id), sex(c.get("sex", "f")), game.age_text(c), "" if bar == "" else "\n" + reason(bar)], 0, 0, Color("fffaf0") if bar == "" else Color("ece2ca"))
		if bar == "":
			w.button(h, words("Velg", "Choose"), "nursery:with:%d" % id)


func related(a: Dictionary, b: Dictionary) -> bool:
	var ka: Array = a.get("born", {}).get("kin", [])
	var kb: Array = b.get("born", {}).get("kin", [])
	return ka.any(func(k): return k is float and (int(k) == int(b.caseNo) or k in kb)) or kb.any(func(k): return k is float and int(k) == int(a.caseNo))


func partner() -> void:
	var s: Dictionary = game.s
	var c: Dictionary = game.resident(chosen)
	if c.is_empty() or c.get("bar", "") != "":
		page = ""
		nests()
		return
	var cat: bool = game.feline(chosen)
	var mine: String = Appearance.breed(chosen, cat, false, game.era_of(chosen)).id
	w.board_title(words("Hvem passer til %s?", "Who suits %s?") % game.title_for(chosen))
	var list: VBoxContainer = w.downwards(392)
	var head: HBoxContainer = w.line(list, 10)
	w.button(head, words("‹ Tilbake", "‹ Back"), "nursery:who", Look.CREAM)
	Look.words(head, words("Redet trenger", "The nest needs"), 18)
	var enough := true
	for k: String in Life.Data.NEST.needs:
		var need := int(Life.Data.NEST.needs[k])
		var have := Farm.have(s, k)
		enough = enough and have >= need
		Look.picture(head, "g_" + k, 34)
		Look.words(head, "%d/%d" % [have, need], 18, Color("3f8a2f") if have >= need else Color("c23b2a"))
	var some := false
	for o: Dictionary in s.get("residents", []):
		var id := int(o.caseNo)
		if o.get("partner", false) or !o.has("life") or game.feline(id) != cat or o.get("sex", "f") == c.get("sex", "f") or o.get("bar", "") in ["PAIR", "OWNER", "YOUNG", "OLD"]:
			continue
		some = true
		var b: String = Appearance.breed(id, cat, false, game.era_of(id)).id
		var bar: String = o.get("bar", "")
		if bar == "" and related(c, o):
			bar = "KIN"
		match_row(list, game.portrait(id), "%s  •  %s\n%s" % [game.title_for(id), game.breed_of(id), words("Bor her", "Lives here") if bar == "" else reason(bar)], mine, b, "do:pair:%d:%d" % [chosen, id], enough, bar)
	var guests: Array = s.get("mates", {}).get("list", [])
	for i in guests.size():
		var m: Dictionary = guests[i]
		if m.cat != cat or m.sex == c.get("sex", "f"):
			continue
		some = true
		match_row(list, likeness({"id": "m", "b": m.b, "name": m.name}), "%s  •  %s\n%s" % [m.name, breed(m.b), words("På besøk fra bygda i dag", "Visiting from the village today")], mine, m.b, "do:pair:%d:m%d" % [chosen, i], enough, "")
	if !some:
		w.centred(Look.words(list, words("Ingen passer i dag. Nye gjester kommer i morgen.", "No match today. New guests come by tomorrow."), 19))


func match_row(list: Node, picture: String, text: String, a: String, b: String, action: String, enough: bool, bar: String) -> void:
	if bar == "" and a == b and a in ["scottish", "manx", "munchkin"]:
		bar = "ADVICE"
		text = text.get_slice("\n", 0) + "\n" + reason(bar)
	var h: HBoxContainer = w.entry(list, picture, text, 0, 0, Color("fffaf0") if bar == "" else Color("ece2ca"))
	var special := cross(a, b)
	if special != "" and bar == "":
		shadow(h, special, 46)
		Look.words(h, breed(special) if game.s.get("mixes", {}).has(special) else words("Noe nytt?", "Something new?"), 15)
	if bar == "":
		w.button(h, words("Sett sammen", "Pair up"), action, Look.GREEN if enough else Look.STONE, "u_heart", !enough)


func book() -> void:
	w.board_title(words("Blandingsboka", "The book of crosses"))
	var list: VBoxContainer = w.downwards(392)
	var head: HBoxContainer = w.line(list, 10)
	w.button(head, words("‹ Tilbake", "‹ Back"), "nursery:", Look.CREAM)
	Look.words(head, words("%d av %d funnet. Omtrent seks av ti små blir en ny blanding når foreldrene passer.", "%d of %d found. About six in ten little ones are a cross when the parents match.") % [game.s.get("mixes", {}).size(), crosses().size()], 16)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	list.add_child(grid)
	for pair: String in Recipes.RECIPES:
		var id: String = Recipes.RECIPES[pair]
		var known: bool = game.s.get("mixes", {}).has(id)
		var v: VBoxContainer = w.card(grid, 190, 138, Color("e9f7cf") if known else Color("fffaf0"))
		var middle: HBoxContainer = w.line(v, 0)
		shadow(middle, id, 74)
		w.centred(Look.words(v, breed(id) if known else "?", 18), 172)
		w.centred(Look.words(v, " + ".join(Array(pair.split("+")).map(breed)), 14), 172)
