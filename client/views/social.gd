extends RefCounted
# The windows about people: friends, gifts, the player's own name, settings and account.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Goods = preload("res://domain/goods.gd")
const Farm = preload("res://domain/farm.gd")
const Reminders = preload("res://domain/reminders.gd")
var w: Control
var game: Node
# Friends as the server last told: id, name, level, friend.
var people: Array = []
# The one shelter that is open to everybody: id, name, level, nation, me.
var open_house: Dictionary = {}
# Typed on the account page, and forgotten when it has been used.
var login := ""
var secret := ""
var with_password := false
var asked := false
var found: Dictionary = {}
var typed := ""
var typed_name := ""
var note := ""
var gift_to: Dictionary = {}


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func show(name: String) -> float:
	match name:
		"friends":
			return friends()
		"gift":
			return gift()
		"name":
			return own_name()
		"settings":
			return settings()
		"remind":
			return remind()
		"account":
			return account()
		"howto":
			return book()
	return 0


func call_of(id: String) -> String:
	if !open_house.is_empty() and id == open_house.id:
		return open_house.name
	for p: Dictionary in people:
		if p.id == id and p.name != "":
			return p.name
	# Also somebody from the lists, who is not a friend.
	var lists: Dictionary = game.windows.heart.boards if game else {}
	for k: String in lists:
		for r: Dictionary in lists[k].list:
			if id != "" and r.get("id", "") == id and r.get("name", "") != "":
				return r.name
	return words("En venn", "A friend")


# Asks the server who is who. Drawn again when the answer is here.
func fetch() -> void:
	asked = true
	var got: Dictionary = await game.api.online("people")
	people = got.get("people", [])
	var first: Variant = got.get("host")
	open_house = first if first is Dictionary else {}
	if game.menu in ["friends", "gift", "boards"]:
		game.draw_ui()


func friends() -> float:
	var social: Dictionary = game.s.get("social", {})
	if !asked:
		fetch()
	w.board_title(words("Venner", "Friends"))
	var top: HBoxContainer = w.line(w.body, 10)
	var me: VBoxContainer = w.card(top, 330, 64, Color("e9f7cf"))
	var h: HBoxContainer = w.line(me, 10)
	game.hud.portrait.frame(h, game.s.get("me", {}), 50)
	if game.s.get("nation", "") != "":
		Look.picture(h, game.s.nation, 34)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	Look.words(v, game.s.get("user", "") if game.s.get("user", "") != "" else words("Velg navnet ditt", "Choose your name"), 20)
	Look.words(v, words("Nivå %d", "Level %d") % game.current_level(), 14, Color(Look.INK, .75))
	w.button(h, "", "nation", Look.TEAL, "petflag").custom_minimum_size.x = 50
	w.button(h, "", "name", Look.GOLD, "u_name").custom_minimum_size.x = 50
	var find := LineEdit.new()
	top.add_child(find)
	Look.field(find)
	find.custom_minimum_size = Vector2(290, 54)
	find.max_length = 15
	find.placeholder_text = words("Finn en venn med navnet", "Find a friend by name")
	find.text = typed
	find.text_changed.connect(func(t): typed = t.strip_edges())
	find.text_submitted.connect(func(_t): game.act("findfriend"))
	w.button(top, words("Søk", "Search"), "findfriend", Look.GREEN)
	if note != "":
		w.centred(Look.words(w.body, note, 17, Color("a8621f")))
	if !found.is_empty():
		var row: HBoxContainer = w.entry(w.body, "u_friends", found.name, 0, 0, Color("fff3c4"))
		w.button(row, words("Bli venner", "Add friend"), "friend:invite:" + found.id, Look.GREEN, "u_plus")
	var list: VBoxContainer = w.downwards(300)
	if !open_house.is_empty():
		var row: HBoxContainer = w.entry(list, open_house.nation if open_house.get("nation", "") != "" else "u_star", open_house.name, 0, 0, Color("ffe08a"))
		row.move_child(game.hud.portrait.frame(row, open_house.get("me", {}), 58), 0)
		Look.words(row.get_child(2), words("Se hvor fint et ferdig dyresenter kan bli. Pyntes om til hver årstid og høytid.", "See how lovely a finished shelter can be. Decorated anew for every season and holiday."), 15, Color(Look.INK, .8)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		Look.picture(row, "u_star", 30)
		w.button(row, words("Besøk", "Visit"), "friend:visit:" + open_house.id, Look.GREEN, "u_home")
	var mail: Array = social.get("mail", [])
	for i in mail.size():
		var m: Dictionary = mail[i]
		if m.get("kind", "heart") == "gift":
			var row: HBoxContainer = w.entry(list, "u_gift", words("%s har sendt deg en gave!", "%s sent you a gift!") % call_of(m.from), 0, 0, Color("ffe9c4"))
			w.button(row, words("Pakk opp", "Unwrap"), "do:unwrap:%d" % i, Look.GOLD, "u_gift")
	for id: String in social.get("incoming", []):
		var row: HBoxContainer = w.entry(list, "u_friends", words("%s vil være venn med deg", "%s wants to be friends") % call_of(id), 0, 0, Color("e4f1ff"))
		w.button(row, words("Ja!", "Yes!"), "friend:accept:" + id, Look.GREEN)
		w.button(row, words("Nei", "No"), "friend:remove:" + id, Look.CREAM)
		w.button(row, "", "report:" + id, Look.CREAM, "u_bell").custom_minimum_size.x = 50
	var hearts := mail.filter(func(m): return m.get("kind", "heart") == "heart").size()
	for id: String in social.get("friends", []):
		var level := 0
		var flag := ""
		var look := {}
		for p: Dictionary in people:
			if p.id == id:
				level = int(p.level)
				flag = p.get("nation", "")
				look = p.get("me", {})
		var row: HBoxContainer = w.entry(list, flag if flag != "" else "u_star", "%s\n%s" % [call_of(id), words("Nivå %d", "Level %d") % level if level else ""], 0, 0)
		var face: Control = game.hud.portrait.frame(row, look, 50)
		row.move_child(face, 0)
		if flag == "":
			row.get_child(1).visible = false
		w.button(row, words("Besøk", "Visit"), "friend:visit:" + id, Look.TEAL, "u_home")
		w.button(row, "", "friend:heart:" + id, Look.RED if id not in social.get("sent", []) or int(social.get("day", -1)) != int(game.api.now() / 86400) else Look.STONE, "u_heart").custom_minimum_size.x = 56
		w.button(row, "", "giftto:" + id, Look.GOLD, "u_gift").custom_minimum_size.x = 56
		w.button(row, "", "person:" + id, Look.CREAM, "u_cross").custom_minimum_size.x = 50
	if social.get("friends", []).is_empty():
		w.centred(Look.words(list, words("Spør en venn om navnet i spillet, og søk etter det her. Venner kan besøke hverandre, sende hjerter og gi gaver.", "Ask a friend for their name in the game and search for it here. Friends can visit each other, send hearts and give gifts."), 18))
	var foot: HBoxContainer = w.line(w.body, 12)
	if hearts:
		Look.words(foot, words("%d hjerter fra venner", "%d hearts from friends") % hearts, 17)
	w.button(foot, words("Topplister", "Leaderboards"), "boards", Look.TEAL, "u_trophy")
	w.button(foot, words("Frivilliglag og ukeliga", "Volunteer crew and weekly league"), "show", Look.GOLD, "u_trophy")
	w.centred(Look.words(w.body, words("Ingen fri prat. Bare navn, besøk, hjerter og gaver.", "No free chat. Only names, visits, hearts and gifts."), 14, Color(Look.INK, .7)))
	return 0


# A gift comes from the player's own storage. One a day to each friend.
func gift() -> float:
	w.board_title(words("Gave til %s", "A gift for %s") % call_of(gift_to.get("id", "")))
	w.centred(Look.words(w.body, words("Velg noe fra lageret ditt.", "Choose something from your storage."), 18))
	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var list: VBoxContainer = w.downwards(290)
	list.add_child(grid)
	for k: String in game.s.farm.store:
		if Farm.have(game.s, k) < 1 or Goods.GOODS[k].kind == "special":
			continue
		var b := Button.new()
		grid.add_child(b)
		b.custom_minimum_size = Vector2(92, 92)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		Look.dress(b, Look.GOLD if gift_to.get("good", "") == k else Color("fffaf0"), 16, 4, 4)
		Look.picture(b, "g_" + k, 56).position = Vector2(18, 4)
		var l := Look.words(b, "× %d" % Farm.have(game.s, k), 16)
		l.position = Vector2(0, 60)
		l.size = Vector2(92, 20)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(func():
			gift_to.good = k
			gift_to.n = 1
			game.fx.play("pop")
			game.draw_ui()
		)
	var foot: HBoxContainer = w.line(w.body, 12)
	if gift_to.get("good", "") != "":
		var it: Dictionary = Goods.GOODS[gift_to.good]
		w.button(foot, "−", "giftless", Look.CREAM)
		Look.words(foot, "%d × %s" % [gift_to.n, Lang.of(it)], 21)
		w.button(foot, "+", "giftmore", Look.CREAM)
		w.button(foot, words("Send gaven", "Send gift"), "sendgift", Look.GREEN, "u_gift")
	return 0


# The guide book: what to do, with a short clip from the game for every subject.
const BOOK = [
	["feed", "w_dish", "Fyll skåla", "Fill the bowl", "Trykk på skåla og velg fôr. Fyll på når den er tom, så kan dyrene spise når de vil.", "Tap the bowl to pick a food. Keep it topped up so everyone can help themselves."],
	["bath", "u_soap", "Bad", "Bath", "Velg Bad, gni inn såpen og skyll bort skummet.", "Choose Bath, work up a lather and rinse off the suds."],
	["coat", "u_hair", "Pels og klipp", "Coat and trim", "På tide med en stuss? Gre pelsen og prøv en ny frisyre.", "Time for a trim? Brush out the tangles and try a new look."],
	["care", "u_vaccine", "Helse", "Health", "Under Helse ser Daria på dyret. Puss tenner, sjekk ører og hold helsepasset i orden, så får du flere hjerter når dyret flytter hjem.", "Daria looks after everyone under Health. Brush teeth, check ears and keep the health passport in order. It gives more hearts on moving day."],
	["hurt", "t_thermo", "Førstehjelp", "First aid", "Noen ganger tråkker et dyr på en torn eller får feber. Trykk på skiltet over dyret og følg ringen, ett steg om gangen.", "Now and then someone steps on a thorn or runs a fever. Tap the sign above them and follow the ring, one step at a time."],
	["play", "y_tennis", "Lek", "Play", "Prøv ulike leker, eller trykk på bassenget og de andre tingene i lekerommet. Kattemynte fra hagen gjør kattene helt tussete.", "Try a few toys, or tap the pool and the other things in the playroom. Catnip from the garden makes cats delightfully silly."],
	["garden", "g_carrot", "Hagen", "Garden", "Så frø i bedene. Når det er tid for å høste, drar du sigden over dem.", "Plant seeds in the beds. When the crop is ready, sweep the sickle across it."],
	["kitchen", "w_pot", "Verksteder", "Workshops", "Dra det du vil lage, til verkstedet. Arbeidet fortsetter mens du er borte.", "Drag what you’d like to make onto a workshop. The crew keeps working while you’re away."],
	["parcels", "w_orders", "Pakker", "Parcels", "Se hva fosterhjemmene trenger på tavla. Send en pakke og få mynter og stjerner.", "Check the board for requests from foster families. Send parcels to earn coins and stars."],
	["house", "u_house", "Hovedhuset", "Main house", "Bygg ut hovedhuset for å få plass til flere dyr. Da kan du også sette opp nye bygg.", "Upgrade the main house to welcome more animals and unlock new buildings."],
	["family", "u_family", "Familier", "Families", "Du velger hvor dyret skal bo. Mest penger er ikke alltid det beste hjemmet. Gode hjem gir hjerter, og takk i flere uker.", "You choose where your friend will live. The most money isn’t always the best home. Good homes give hearts, and thanks for weeks."],
	["decorate", "u_move", "Innred", "Decorate", "Hold inne på noe og dra det til et grønt sted. Trykk på haken når det står fint, eller krysset for å angre.", "Press and hold something, then drag it to a green spot. Tap the check to place it, or the cross to put it back."],
	["stars", "u_star", "Stjerner", "Stars", "Trykk på et verksted og så på stjerna. Med flere stjerner går alt raskere, og stedet blir finere.", "Tap a workshop, then its star. Every new star makes it faster and a little grander."],
	["style", "u_brush", "Utseende", "Style", "Velg farge på vegger og tak, og hva som skal stå rundt huset.", "Pick colors for the walls and roof, then choose what stands around the house."],
	["litter", "u_home", "Barnestua", "The nursery", "Finn to som passer sammen, eller vent på en overraskelse. De små sover hos mor til de er store nok, og egne plasser holdes av så lenge.", "Match two who suit each other, or wait for a surprise. The little ones sleep with their mother until they’re big enough, and places are kept ready for them."],
	["whistle", "u_whistle", "Fløyta", "Whistle", "Velg hus på dyrets kort. Fløyta sender våkne dyr hjem, eller til tunet hvis de ikke har eget hus.", "Choose a home on the animal’s card. The whistle calls awake pets home or to the yard if they have no house."],
	["together", "ballpit", "Lek sammen", "Play together", "Trykk på ballgropa, bassenget eller hinderløypa. Fløyt på alle, eller velg hvem som skal komme. De som leker mye sammen, blir bestevenner.", "Tap the ball pit, the pool or the agility course. Whistle for everyone, or pick who should come. Those who play together often become best friends."],
	["heart", "u_heart", "Godt hjerte", "Good heart", "Gode valg gir hjerter og nye nivåer. Se topplistene for alle eller bare for venner, og besøk øyene deres.", "Kind choices give hearts and new levels. See the leaderboards for everyone or just your friends, and visit their islands."]
]
var leaf := 0


func book() -> float:
	w.board_title(words("Slik spiller du", "How to play"))
	var both: HBoxContainer = w.line(w.body, 16)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	both.add_child(grid)
	for i in BOOK.size():
		var b := Button.new()
		grid.add_child(b)
		b.custom_minimum_size = Vector2(98, 62)
		Look.dress(b, Look.GOLD if i == leaf else Color("fffaf0"), 16, 4, 4)
		Look.picture(b, BOOK[i][1], 36).position = Vector2(31, 2)
		var l := Look.words(b, Lang.at(BOOK[i], 2), 13)
		l.position = Vector2(2, 37)
		l.size = Vector2(94, 20)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.clip_text = true
		Look.shrink(l, 92)
		l.set_deferred("size", Vector2(94, 20))
		b.pressed.connect(func():
			leaf = i
			game.fx.play("pop")
			game.draw_ui()
		)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 496
	v.add_theme_constant_override("separation", 10)
	both.add_child(v)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", Look.plate(Color("fffaf0"), 16, 7, 7))
	v.add_child(frame)
	var film := Film.new()
	film.sheet = load("res://art/guide/%s.webp" % BOOK[leaf][0])
	film.still = game.reduced
	film.custom_minimum_size = Vector2(480, 270)
	frame.add_child(film)
	var t: Label = Look.words(v, Lang.at(BOOK[leaf], 2), 24, Color.WHITE, true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var l := Look.words(v, Lang.at(BOOK[leaf], 4), 18)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(490, 52)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return 0


# Thirty pictures on one sheet, shown one after another. The last one stays a moment before it starts again.
class Film:
	extends Control
	const ACROSS = 5
	const DOWN = 6
	const MANY = 30
	const EACH = .14
	var sheet: Texture2D
	var still := false
	var clock := 0.0


	func _process(dt: float) -> void:
		if !still:
			clock += dt
			queue_redraw()


	func _draw() -> void:
		@warning_ignore("integer_division")
		var i := mini(MANY - 1, int(fmod(clock, MANY * EACH + .8) / EACH)) if !still else MANY / 2
		var piece := sheet.get_size() / Vector2(ACROSS, DOWN)
		@warning_ignore("integer_division")
		draw_texture_rect_region(sheet, Rect2(Vector2.ZERO, size), Rect2(Vector2(i % ACROSS, i / ACROSS) * piece, piece))


func own_name() -> float:
	w.board_title(words("Navnet ditt", "Your name"))
	var mine: String = game.s.get("user", "")
	w.centred(Look.words(w.body, words("Venner finner deg med dette navnet. Ingen andre kan ha det samme.", "Friends find you by this name. Nobody else can have the same."), 19))
	var h: HBoxContainer = w.line(w.body, 12)
	var e := LineEdit.new()
	h.add_child(e)
	Look.field(e)
	e.add_theme_font_size_override("font_size", 26)
	e.custom_minimum_size = Vector2(340, 62)
	e.max_length = 15
	e.placeholder_text = words("3–15 bokstaver og tall", "3–15 letters and numbers")
	e.text = typed_name if typed_name != "" else mine
	e.text_changed.connect(func(t): typed_name = t)
	e.text_submitted.connect(func(_t): game.act("savename"))
	w.button(h, words("Lagre", "Save"), "savename", Look.GREEN, "u_check")
	if note != "":
		w.centred(Look.words(w.body, note, 18, Color("c23b2a")))
	w.centred(Look.words(w.body, words("Bruk ikke ditt ekte navn.", "Please don't use your real name."), 15, Color(Look.INK, .7)))
	if mine == "":
		w.button(w.line(w.body), words("Senere", "Later"), "laterName", Look.CREAM)
	return 0


func switch_(list: Node, picture: String, text: String, state: String, on: bool, action: String) -> void:
	var row: HBoxContainer = w.entry(list, picture, text, 0, 0)
	var b: Button = w.button(row, state, action, Look.GREEN if on else Look.STONE)
	b.custom_minimum_size.x = 118


func settings() -> float:
	w.board_title(words("Innstillinger", "Settings"))
	var both: HBoxContainer = w.line(w.body, 14)
	var yes := words("På", "On")
	var no := words("Av", "Off")
	var blocked: bool = game.remind and Reminders.blocked()
	for side in 2:
		var v := VBoxContainer.new()
		v.custom_minimum_size.x = 384
		v.add_theme_constant_override("separation", 8)
		both.add_child(v)
		if side == 0:
			switch_(v, "u_sound", words("Lyder", "Sounds"), no if game.quiet else yes, !game.quiet, "sound")
			switch_(v, "u_music", words("Musikk", "Music"), no if game.silent else yes, !game.silent, "music")
			switch_(v, "u_move", words("Drahjelp", "Drag hints"), yes if game.drag_hints else no, game.drag_hints, "drag_hints")
			switch_(v, "u_zoom", words("Bevegelse", "Motion"), no if game.reduced else yes, !game.reduced, "motion")
			switch_(v, "u_hand", words("Vibrasjon", "Vibration"), yes if game.buzz else no, game.buzz, "buzz")
			switch_(v, "u_book", words("Større tekst", "Larger text"), yes if Look.large else no, Look.large, "large")
		else:
			switch_(v, "u_globe", words("Språk", "Language"), Lang.title(), true, "lang")
			switch_(v, "u_bell", words("Påminnelser", "Reminders"), yes if game.remind and !blocked else no, game.remind and !blocked, "remind")
			switch_(v, "u_friends", game.s.get("user", "") if game.s.get("user", "") != "" else words("Navn", "Name"), words("Endre", "Change"), true, "name")
			switch_(v, "u_goal", words("Hjelp oss å bli bedre", "Help us improve"), yes if game.tracker.answer == "yes" else no, game.tracker.answer == "yes", "counting")
			switch_(v, "u_lock", words("For voksne", "For grown-ups"), words("Åpne", "Open"), true, "purse")
			var legal: HBoxContainer = w.line(v, 8)
			for k: Array in [["legal:terms", words("Bruksvilkår", "Terms of use")], ["legal:privacy", words("Personvern", "Privacy notice")]]:
				w.button(legal, k[1], k[0], Look.CREAM).custom_minimum_size = Vector2(188, 54)
	var rule := words("Høyst to hyggelige beskjeder om dagen, aldri om natten.", "Two friendly notes a day at most, never at night.")
	if blocked:
		rule = words("Telefonen stopper påminnelsene. Slå på varsler for Paw Rescue i telefonens innstillinger.", "Your phone is stopping the reminders. Turn on notifications for Paw Rescue in the phone’s settings.")
	w.centred(Look.words(w.body, rule, 15, Color("a8621f") if blocked else Color(Look.INK, .7)))
	var foot: HBoxContainer = w.line(w.body, 12)
	w.button(foot, words("Konto", "Account"), "account", Look.TEAL, "u_key")
	if int(game.s.get("caseNo", 0)) == 0 and int(game.s.get("step", 0)) < 14 and !game.rehearsal:
		w.button(foot, words("Hopp over opplæringen", "Skip tutorial"), "skip?", Look.CREAM)
	w.button(foot, words("Slik spiller du", "How to play"), "howto", Look.GOLD, "u_book")
	return 0


# Comes by itself once, before the phone's own question. Yes and no are equally big and equally easy.
func remind() -> float:
	w.board_title(words("Skal vi si fra?", "Shall we let you know?"))
	w.centred(Look.words(w.body, words("Noe på øya trenger litt tid. Vi kan si fra når det er klart, så slipper du å passe på.", "Something on the island needs a little time. We can tell you when it’s ready, so you don’t have to keep checking."), 20))
	# What such a note looks like on the phone.
	var note_: HBoxContainer = w.entry(w.body, "u_tilly", words("Alt i hagen er klart til høsting.", "Everything in the garden is ready to pick."), 0, 0)
	note_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.centred(Look.words(w.body, words("Høyst to hyggelige beskjeder om dagen, aldri om natten. Du kan ombestemme deg i innstillingene.", "Two friendly notes a day at most, never at night. You can change your mind in Settings."), 16, Color(Look.INK, .8)))
	var row: HBoxContainer = w.line(w.body, 16)
	for k: Array in [["remind:no", words("Nei takk", "No thanks")], ["remind:yes", words("Ja, si fra", "Yes, tell me")]]:
		w.button(row, k[1], k[0], Look.TEAL).custom_minimum_size = Vector2(230, 60)
	return 0


# The other shelter on this device: opened with a login and a password, and left again with one tap.
func second_door() -> void:
	if game.api.second:
		w.centred(Look.words(w.body, words("Du er inne hos %s. Ditt eget dyresenter venter, urørt.", "You are in %s. Your own shelter is waiting, untouched.") % game.s.get("user", "…"), 18))
		w.button(w.line(w.body), words("Tilbake til mitt dyresenter", "Back to my shelter"), "leavesecond", Look.GREEN, "u_home")
		return
	if !with_password:
		return
	w.centred(Look.words(w.body, words("Har du fått innlogging og passord av oss? Ditt eget dyresenter blir liggende som det er.", "Did you get a login and password from us? Your own shelter stays just as it is."), 16))
	var h: HBoxContainer = w.line(w.body, 10)
	for hidden in 2:
		var e := LineEdit.new()
		h.add_child(e)
		Look.field(e)
		e.custom_minimum_size = Vector2(150 if !hidden else 220, 54)
		e.max_length = 60
		e.placeholder_text = words("Passord", "Password") if hidden else words("Innlogging", "Login")
		e.secret = hidden == 1
		e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD if hidden else LineEdit.KEYBOARD_TYPE_DEFAULT
		e.text = secret if hidden else login
		if hidden:
			e.text_changed.connect(func(t): secret = t)
		else:
			e.text_changed.connect(func(t): login = t.strip_edges())
		e.text_submitted.connect(func(_t): game.act("enter"))
	w.button(h, words("Åpne", "Open"), "enter", Look.GREEN)


# Google and Apple keep the shelter safe when the phone is lost. Without one it lives on this device only.
func account() -> float:
	w.board_title(words("Ta vare på dyresenteret", "Keep your shelter safe"))
	if game.api.second:
		# Not a place to tie the player's own Apple or Google sign-in to, or to delete by mistake.
		second_door()
		return 0
	w.centred(Look.words(w.body, words("Logg inn, så finner du dyrene igjen på en ny telefon. Vi får aldri passordet ditt.", "Sign in and you will find your animals again on a new phone. We never see your password."), 18))
	var linked: Array = game.api.linked()
	for k: Array in [["apple", "u_key", words("Fortsett med Apple", "Continue with Apple")], ["google", "u_key", words("Fortsett med Google", "Continue with Google")]]:
		if !game.accounts.offered(k[0]):
			continue
		var h: HBoxContainer = w.line(w.body, 12)
		var on: bool = k[0] in linked
		var b: Button = w.button(h, "   " + (words("Tilkoblet", "Connected") if on else k[2]), "signin:" + k[0], Color("2b2b2b") if k[0] == "apple" else Color("ffffff"), k[1], on)
		b.custom_minimum_size = Vector2(360, 60)
	second_door()
	if note != "":
		w.centred(Look.words(w.body, note, 17, Color("a8621f")))
	if game.accounts.other.size():
		w.centred(Look.words(w.body, words("Denne kontoen har allerede et dyresenter. Vil du åpne det i stedet for det du har her?", "This account already has a shelter. Would you like to open it instead of the one you have here?"), 18))
		var h: HBoxContainer = w.line(w.body, 12)
		w.button(h, words("Behold dette", "Keep this one"), "keepthis", Look.CREAM)
		w.button(h, words("Åpne det andre", "Open the other"), "?openother", Look.GREEN)
	w.centred(Look.words(w.body, words("Du kan slette alt når som helst: navn, dyr, venner og innlogging. Det kan ikke angres.", "You can delete everything at any time: name, animals, friends and sign-in. It cannot be undone."), 15))
	var out: HBoxContainer = w.line(w.body, 12)
	if game.api.has_second() != "":
		w.button(out, words("Åpne %s", "Open %s") % game.api.has_second(), "second", Look.CREAM, "u_key")
	elif !game.api.second and !with_password:
		w.button(out, words("Logg inn med passord", "Sign in with a password"), "withpassword", Look.CREAM, "u_key")
	w.button(out, words("Slett kontoen", "Delete my account"), "?erase", Look.STONE)
	return 0
