extends RefCounted
# New animals: how much room there is, who waits on the pier, and trips to fetch someone who needs a place.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Life = preload("res://domain/life.gd")
const CREW_FROM = 10
const TRIPS = [
	["dog", "pet_labrador", "En hund", "A dog"],
	["cat", "pet_mainecoon", "En katt", "A cat"],
	["any", "u_heart", "Den som trenger det mest", "Whoever needs it most"]
]
var w: Control
var game: Node


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func show() -> float:
	var s: Dictionary = game.s
	var level: int = game.current_level()
	var room: Dictionary = s.places
	w.board_title(words("Nye dyr", "New arrivals"))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	w.body.add_child(list)
	# Places kept for little ones and for those the van brings count as taken.
	var kept := int(room.get("kept", 0))
	# Room: what the level allows, and what is still missing.
	var top: HBoxContainer = w.entry(list, "u_home", words("Plass til dyr", "Room for animals"), int(room.used) + kept, int(room.total), Color("fff3c4"))
	var most := int(room.get("most", room.total))
	if int(room.total) < most:
		var tell := Look.words(top, words("Nivå %d: opptil %d dyr. Hunde- og kattehus gir flere plasser.", "Level %d: up to %d animals. Dog and cat houses add places.") % [level, most], 15)
		if Look.large:
			tell.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tell.custom_minimum_size.x = 330
		w.button(top, words("Flere hus", "More houses"), "goto:shop:dog", Look.GOLD, "doghouse")
	else:
		var next: Array = Life.next_room(level)
		if !next.is_empty():
			Look.snug(Look.words(top, words("Alt er bygd ut for nivå %d. Nivå %d gir plass til %d dyr.", "All the room for level %d is built. Level %d allows %d animals.") % [level, next[0], next[1]], 15), 330)
	# The pier.
	var n := mini(int(s.get("pier", {}).get("n", 1)), 4)
	var pier: VBoxContainer = w.card(list, 0, 104, Color("e3f3f5"))
	pier.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h: HBoxContainer = w.line(pier, 14)
	h.custom_minimum_size.y = 92
	var line: Array = [game.next_case()] + s.get("line", []).map(func(x): return int(x))
	while line.size() < n:
		line.append(line[-1] + 1)
	var knows: bool = s.get("album", []).size() + s.get("residents", []).size() >= CREW_FROM
	if n > 0:
		for i in n:
			var id: int = line[i]
			var v := VBoxContainer.new()
			h.add_child(v)
			Look.picture(v, game.portrait(id), 60 if i == 0 else 46).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			if i == 0:
				Look.words(v, game.title_for(id), 16).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			else:
				# Anyone on the pier can be let in first.
				var b: Button = w.button(v, game.title_for(id), "do:first:%d" % id, Look.STONE)
				b.custom_minimum_size = Vector2(84, 44)
				b.add_theme_font_size_override("font_size", 14)
		if room.open:
			var ways := VBoxContainer.new()
			ways.alignment = BoxContainer.ALIGNMENT_CENTER
			ways.add_theme_constant_override("separation", 6)
			h.add_child(ways)
			w.button(ways, words("Ta imot %s", "Welcome %s") % game.title_for(game.next_case()), "next", Look.GREEN, "u_paw")
			# For those who know how it is done.
			if knows:
				w.button(ways, words("La Daria gjøre det", "Let Daria do it"), "do:welcome", Look.CREAM, "u_vaccine")
		else:
			Look.snug(Look.words(h, words("Vi må ha en ledig plass først. Noen blir passet på hos Daria så lenge.", "We need a free place first. Daria looks after them until then."), 16), 300)
	elif int(room.used) + kept >= int(room.total):
		Look.picture(h, "u_home", 48)
		Look.snug(Look.words(h, words("Her er det fullt, så ingen nye kommer. Finn et hjem til noen, eller sett opp et hus til.", "The shelter is full, so nobody new comes. Find someone a home, or put up another house."), 18), 700)
	else:
		Look.picture(h, "u_paw", 48).modulate = Color(1, 1, 1, .45)
		Look.snug(Look.words(h, words("Ingen venter på brygga nå. Som regel dukker det opp noen i løpet av noen timer.", "Nobody is waiting on the pier. Someone usually turns up within a few hours."), 18), 560)
	if n > 0 and room.open and knows:
		w.centred(Look.words(list, words("Daria gjør den samme helsesjekken, og dyret flytter rett inn. Gjør du det selv, får du erfaring.", "Daria does the same health check and the animal moves straight in. Do it yourself to earn experience."), 15, Color(Look.INK, .8)))
	if kept:
		w.centred(Look.words(list, words("Holdt av til små og dyr på vei: %d", "Kept for little ones and animals on the way: %d") % kept, 16, Color("3f8a2f")))
	# Trips.
	if s.has("trip"):
		var trip: Dictionary = s.trip
		var row: HBoxContainer = w.entry(list, "van", words("Redningsbilen er på vei", "The rescue van is on its way"), 0, 0, Color("e9f7cf"))
		w.countdown(row, int(trip.end), words("Tilbake om %s", "Back in %s"), 18)
		var cost := Life.finish_price(maxi(0, int(trip.end) - int(game.api.now())))
		w.button(row, words("Ferdig", "Finish") if cost == 0 else " %d" % cost, ("?" if cost else "") + "do:home:trip:%d" % cost, Look.GREEN, "u_bolt" if cost == 0 else "u_gem")
		return 0
	w.centred(Look.words(list, words("Eller dra ut og hent et dyr som trenger plass. Du betaler for turen, aldri for dyret.", "Or go and fetch an animal who needs a place. You pay for the journey, never for the animal."), 16))
	var cards: HBoxContainer = w.line(list, 12)
	var can: Dictionary = room.get("trip", {"dog": room.open, "cat": room.open})
	for t: Array in TRIPS:
		var c: VBoxContainer = w.card(cards, 232, 148)
		w.goods_picture(c, t[1], 52)
		w.centred(Look.words(c, Lang.at(t, 2), 18))
		if level < int(Life.Data.ARRIVALS.trip.level):
			w.level_tag(c, int(Life.Data.ARRIVALS.trip.level))
			continue
		var time: HBoxContainer = w.line(c, 5)
		Look.picture(time, "u_clock", 20)
		Look.words(time, "%d min" % int(Life.trip_time(s) / 60.0), 15)
		var cost := Life.trip_cost(level, t[0])
		w.pay_row(c, cost, "trip:%s:%d" % [t[0], cost], int(s.coins) >= cost, !(can.dog or can.cat if t[0] == "any" else can[t[0]]))
	return 0
