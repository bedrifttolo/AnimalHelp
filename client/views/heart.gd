extends RefCounted
# The good heart: how kind the shelter is, what happy families send, and the lists where everybody has a place.
const Look = preload("res://views/theme.gd")
const Lang = preload("res://domain/lang.gd")
const Life = preload("res://domain/life.gd")
const Goods = preload("res://domain/goods.gd")
const Ground = preload("res://domain/ground.gd")
const Homes = preload("res://domain/homes.gd")
const TOP = 30
# One name for every three levels.
const TITLES = [
	["Varme hender", "Warm hands"], ["God nabo", "Good neighbor"], ["Trygg venn", "Trusted friend"], ["Dyrevenn", "Animal friend"], ["Trygg havn", "Safe harbor"],
	["Stort hjerte", "Big heart"], ["Hjemfinner", "Homefinder"], ["Beskytter", "Guardian"], ["Hjerte av gull", "Heart of gold"], ["Godhetens legende", "Legend of kindness"]
]
# What made the number go up or down, in a few words.
const NEWS = {
	"right": ["Et hjem som passer", "A home that fits"], "fair": ["Et greit hjem", "A fair home"], "poor": ["Feil hjem", "The wrong home"], "again": ["En ny sjanse", "A second chance"],
	"old": ["Hjem til en gammel venn", "A home for an old friend"], "owner": ["Tilbake til eieren", "Back with the owner"], "care": ["Varig omsorg", "Lasting care"], "mine": ["Adoptert av deg", "Adopted by you"],
	"letter": ["Leste et brev hjemmefra", "Read a letter home"], "meal": ["Delte et måltid", "Shared a meal"], "wait": ["Ventet på den rette", "Waited for the right one"], "trip": ["En redningstur", "A rescue trip"],
	"nurse": ["Stelte en som var skadet", "Nursed someone who was hurt"], "friends": ["To ble bestevenner", "Two became best friends"], "passport": ["Fullt helsekort på reisen", "A full health card for the road"]
}
const BOARDS = [["level", "u_star", "Nivå", "Level"], ["heart", "u_heart", "Godt hjerte", "Good heart"], ["money", "u_coins", "Tjent", "Earned"], ["homes", "u_home", "Hjem funnet", "Homes found"]]
var w: Control
var game: Node
var which := "level"
var who := ""
# What the server last said, for each list.
var boards: Dictionary = {}
var asking := false
var failed := false


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


static func title(level: int) -> String:
	@warning_ignore("integer_division")
	return Lang.at(TITLES[clampi((level - 1) / 3, 0, TITLES.size() - 1)])


# Something is waiting to be opened or fetched.
static func ready(s: Dictionary) -> int:
	var h: Dictionary = s.get("heart", {})
	if !h.has("level"):
		return 0
	return maxi(0, int(h.top) - int(h.paid)) + int(float(h.jar) >= 1 and float(h.jar) >= float(h.day) * .9)


# The food there is most of, which can be shared without anybody here going hungry.
static func food(s: Dictionary) -> String:
	var best := ""
	for k: String in Life.Data.MEALS:
		if Life.Data.MEALS[k].kind == "food" and int(s.farm.store.get(k, 0)) > int(s.farm.store.get(best, 0)):
			best = k
	return best


func show(name: String) -> float:
	return kind() if name == "heart" else lists()


func kind() -> float:
	var s: Dictionary = game.s
	var h: Dictionary = s.get("heart", {})
	w.board_title(words("Godt hjerte", "Good heart"))
	if !h.has("level") or int(s.caseNo) == 0 and int(s.step) < 14:
		w.centred(Look.words(w.body, words("Finn et hjem som passer til den første vennen din, så begynner det her.", "Find a home that fits your first friend, and it begins here."), 19))
		return 0
	var top: HBoxContainer = w.line(w.body, 12)
	mine(w.card(top, 372, 178), h)
	thanks(w.card(top, 420, 178, Color("fff3d6")), h)
	var row: HBoxContainer = w.line(w.body, 12)
	gift(w.card(row, 260, 128, Color("e9f7cf") if int(h.paid) < int(h.top) else Color("fffaf0")), h)
	meal(w.card(row, 260, 128), h)
	var c: VBoxContainer = w.card(row, 260, 128, Color("e4f1ff"))
	var line: HBoxContainer = w.line(c, 8)
	Look.picture(line, "u_trophy", 44)
	small(line, words("Se hvor du ligger blant alle spillere.", "See where you stand among all players."), 176)
	bottom(c)
	w.button(w.line(c), words("Topplister", "Leaderboards"), "boards", Look.TEAL, "u_trophy")
	var news: Array = h.get("news", [])
	if !news.is_empty():
		var n: HBoxContainer = w.line(w.body, 14)
		for it: Array in news.slice(0, 3):
			var one: HBoxContainer = w.line(n, 4)
			Look.picture(one, "u_heart", 20)
			Look.words(one, "%+d" % int(it[1]), 17, Color("3f7a2a") if int(it[1]) > 0 else Color("a8432f"))
			Look.words(one, Lang.at(NEWS.get(it[0], NEWS.right)), 15, Color(Look.INK, .85))
	w.centred(Look.words(w.body, words("Pengene sier ingenting om hvem som passer best. Noen ganger er det den som gir mest, andre ganger ikke.", "Money says nothing about who fits best. Sometimes it is the one who gives the most, sometimes not."), 15, Color(Look.INK, .75)))
	return 0


func small(parent: Node, text: String, wide := 0.0, size := 15) -> Label:
	var l := Look.words(parent, text, size, Color(Look.INK, .85))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = wide
	return l


# Pushes what comes after down to the edge of the card, so buttons stand in a row.
func bottom(v: Node) -> void:
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(gap)


func mine(v: VBoxContainer, h: Dictionary) -> void:
	var line: HBoxContainer = w.line(v, 12)
	var hold := Control.new()
	hold.custom_minimum_size = Vector2(104, 100)
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(hold)
	Look.picture(hold, "u_heart", 104).position = Vector2(0, -2)
	var n := Look.words(hold, str(int(h.level)), 38, Color.WHITE, true)
	n.size = Vector2(104, 92)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var t := VBoxContainer.new()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(t)
	small(t, title(int(h.level)), 0, 22)
	if int(h.homes) > 0:
		small(t, words("%d av %d hjem passer godt", "%d of %d homes fit well") % [int(h.good), int(h.homes)])
	var last := int(h.next) == 0
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(330, 22)
	bar.show_percentage = false
	bar.max_value = 1 if last else int(h.next) - int(h.low)
	bar.value = 1 if last else int(h.n) - int(h.low)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", Look.inset_(Color("d9c08c"), 10, 2, 0))
	bar.add_theme_stylebox_override("fill", Look.Sheet.new().add(Look.RED.darkened(.15), 9).add(Look.RED, 8, Vector4(0, 0, 0, 3)))
	v.add_child(bar)
	w.centred(Look.words(v, words("Høyeste nivå!", "Top level!") if last else words("%d hjerter til neste nivå", "%d hearts to the next level") % (int(h.next) - int(h.n)), 15, Color(Look.INK, .8)))


# Families who got the right friend keep sending a little.
func thanks(v: VBoxContainer, h: Dictionary) -> void:
	var from: Array = h.get("from", [])
	var line: HBoxContainer = w.line(v, 8)
	line.alignment = BoxContainer.ALIGNMENT_BEGIN
	Look.words(line, words("Takk fra familiene", "Thanks from the families"), 19)
	Look.words(line, "%d/%d" % [from.size(), int(h.most)], 16, Color(Look.INK, .7))
	if from.is_empty():
		small(v, words("Familier som får en venn som passer (75 % eller mer), sender litt hver dag i fire uker.", "Families who get a friend that fits (75% or more) send a little every day for four weeks."), 396, 16)
	else:
		var faces: HBoxContainer = w.line(v, 4)
		faces.alignment = BoxContainer.ALIGNMENT_BEGIN
		var seen := from.duplicate()
		seen.reverse()
		for g: Dictionary in seen.slice(0, 6):
			w.goods_picture(faces, "who_" + Homes.figure(g.p), 48)
		if from.size() > 6:
			Look.words(faces, "+%d" % (from.size() - 6), 18)
		small(v, words("Sender til sammen %d mynter om dagen", "Send %d coins a day together") % int(h.day))
	bottom(v)
	var act: HBoxContainer = w.line(v, 8)
	Look.picture(act, "u_coin", 30)
	Look.words(act, "%d / %d" % [int(h.jar), int(h.room)], 20)
	var some := int(h.jar) >= 1
	w.button(act, words("Hent", "Collect"), "do:thanks:", Look.GREEN if some else Look.STONE, "u_basket", !some)


func gift(v: VBoxContainer, h: Dictionary) -> void:
	var next: Array = h.get("gift", [])
	var line: HBoxContainer = w.line(v, 8)
	if next.is_empty():
		Look.picture(line, "u_gift", 44)
		small(line, words("Alle gavene er åpnet. Tusen takk for alt du gjør!", "Every gift is opened. Thank you for all you do!"), 176)
		return
	var thing: String = next[2]
	w.goods_picture(line, thing if thing != "" else "u_gift", 48)
	var t := VBoxContainer.new()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(t)
	small(t, words("Gave på nivå %d", "Gift at level %d") % int(next[0]), 170, 17)
	if thing != "":
		small(t, Lang.of(Ground.Data.CATALOG[thing]), 170)
	var pay: HBoxContainer = w.line(t, 4)
	pay.alignment = BoxContainer.ALIGNMENT_BEGIN
	Look.picture(pay, "u_coin", 20)
	Look.words(pay, str(int(next[1])), 16)
	if int(next[0]) % 5 == 0:
		Look.picture(pay, "u_gem", 20)
		Look.words(pay, "1", 16)
	bottom(v)
	var waits := int(h.paid) < int(h.top)
	w.button(w.line(v), words("Åpne", "Open"), "do:heartgift:", Look.GOLD if waits else Look.STONE, "u_gift", !waits)


# A little food for those who have less. Once a day, and nothing diamonds can buy.
func meal(v: VBoxContainer, h: Dictionary) -> void:
	var many := int(h.get("meal", 0))
	var k := food(game.s)
	var line: HBoxContainer = w.line(v, 8)
	w.goods_picture(line, "g_" + (k if k != "" else "dryfood"), 44)
	small(line, words("Del litt mat med dyr som ikke har så mye.", "Share some food with animals who have less."), 176)
	bottom(v)
	var act: HBoxContainer = w.line(v, 8)
	if many == 0:
		Look.words(act, words("Delt i dag. Takk!", "Shared today. Thank you!"), 16, Color("3f7a2a"))
		return
	var has: bool = k != "" and int(game.s.farm.store.get(k, 0)) >= many
	w.button(act, words("Del %d", "Share %d") % many if has else words("Trenger %d", "Needs %d") % many, "do:share:" + k, Look.RED if has else Look.STONE, "u_heart", !has)


# ------------------------------------------------------------------------------------------ the lists
func fetch() -> void:
	asking = true
	failed = false
	var got: Dictionary = await game.api.online("board", {"which": which, "who": who})
	asking = false
	failed = got.get("code", "") != "OK"
	if !failed:
		boards[got.which + ":" + got.who] = got
		boards[got.which + ":" + got.who].at = game.api.now()
	if game.menu == "boards":
		game.draw_ui()


# A tap on another list. What is known already is shown while the new numbers are on their way.
func turn(to: String) -> void:
	if to in ["", "friends"]:
		who = to
	elif to != "again":
		which = to
	failed = false
	if to == "again":
		boards.erase(which + ":" + who)


func lists() -> float:
	w.board_title(words("Topplister", "Leaderboards"))
	var head: HBoxContainer = w.line(w.body, 8)
	for b: Array in BOARDS:
		w.button(head, Lang.at(b, 2), "board:" + b[0], Look.GOLD if b[0] == which else Look.CREAM, b[1])
	var sides: HBoxContainer = w.line(w.body, 8)
	for k: Array in [["", words("Alle", "Everyone"), "u_globe"], ["friends", words("Venner", "Friends"), "u_friends"]]:
		w.button(sides, k[1], "board:" + k[0], Look.TEAL if k[0] == who else Look.CREAM, k[2])
	var got: Dictionary = boards.get(which + ":" + who, {})
	if !game.windows.social.asked:
		game.windows.social.fetch()
	if !asking and !failed and (got.is_empty() or game.api.now() - int(got.at) > 30):
		fetch()
	var list: VBoxContainer = w.downwards(248)
	if got.is_empty():
		w.centred(Look.words(list, words("Listen kommer når du er på nett.", "The list will be here when you are online.") if failed else words("Henter listen …", "Fetching the list…"), 18))
		if failed:
			w.button(w.line(list), words("Prøv igjen", "Try again"), "board:again", Look.GREEN)
		return 0
	for r: Dictionary in got.list:
		row(list, r)
	if who == "friends" and got.list.size() < 2:
		w.centred(Look.words(list, words("Vennene dine vises her.", "Your friends will show up here."), 17))
	# The player's own place, also when it is far down the list.
	if got.mine != null and !got.list.any(func(r): return r.you):
		row(w.body, got.mine)
	consent(int(got.shown))
	return 0


func row(parent: Node, r: Dictionary) -> void:
	var v: VBoxContainer = w.card(parent, 0, 54, Color("e9f7cf") if r.you else Color("fffaf0"))
	v.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h: HBoxContainer = w.line(v, 10)
	h.mouse_filter = Control.MOUSE_FILTER_PASS
	var place := int(r.place)
	var number := Look.words(h, "%d." % place, 22 if place < 4 else 19, [Color("c98a12"), Color("7c8794"), Color("a8622f")][place - 1] if place < 4 else Look.INK)
	number.custom_minimum_size.x = 64
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Friends have a name here also when they stay hidden from everybody else.
	for p: Dictionary in game.windows.social.people:
		if r.get("friend", false) and p.id == r.id and !r.has("name"):
			r = r.merged({"name": p.name, "nation": p.get("nation", ""), "me": p.get("me", {})})
	var known: bool = r.you or r.has("name")
	if known:
		game.hud.portrait.frame(h, game.s.get("me", {}) if r.you else r.get("me", {}), 42)
	else:
		Look.picture(h, "u_paw", 38).custom_minimum_size.x = 42
	var flag: String = game.s.get("nation", "") if r.you else r.get("nation", "")
	if flag != "":
		Look.picture(h, flag, 28)
	var name: String = words("Du", "You") if r.you else r.get("name", words("En dyrevenn", "An animal friend"))
	var t := Look.words(h, name, 19, Look.INK if known else Color(Look.INK, .7))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size.x = 150
	t.clip_text = true
	if which != "level":
		Look.words(h, words("Nivå %d", "Level %d") % int(r.level), 14, Color(Look.INK, .7))
	var picture: String = BOARDS.filter(func(b): return b[0] == which)[0][1]
	Look.picture(h, picture, 26)
	Look.words(h, str(int(r.level)) if which == "level" else game.hud.grouped(int(r.n)), 20).custom_minimum_size.x = 92
	if r.has("id"):
		w.button(h, words("Besøk", "Visit"), "friend:visit:" + r.id, Look.GREEN if !r.friend else Look.TEAL, "u_home").custom_minimum_size = Vector2(112, 40)
		w.button(h, "", "person:" + r.id, Look.CREAM, "u_friends" if !r.friend else "u_cross").custom_minimum_size = Vector2(48, 40)
	else:
		var gap := Control.new()
		gap.custom_minimum_size.x = 170
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(gap)


# Nobody sees a name before the player has said yes. Yes and no are equally big, and it can be changed here at any time.
func consent(shown: int) -> void:
	var h: HBoxContainer = w.line(w.body, 12)
	if shown == -1:
		small(h, words("Andre ser bare «En dyrevenn». Vil du vise spillnavnet, figuren og flagget ditt, og la andre besøke øya di? Er du barn, så spør en voksen først.", "Others only see “An animal friend”. Would you like to show your player name, character and flag, and let others visit your island? If you are a child, ask a grown-up first."), 0, 16)
		w.button(h, words("Nei takk", "No thanks"), "shown:no", Look.TEAL).custom_minimum_size.x = 130
		w.button(h, words("Ja, vis meg", "Yes, show me"), "shown:yes", Look.TEAL).custom_minimum_size.x = 130
		return
	var named: bool = game.s.get("user", "") != ""
	small(h, words("Andre ser spillnavnet, figuren og flagget ditt, og kan besøke øya di.", "Others see your player name, character and flag, and can visit your island.") if shown == 1 and named else words("Velg et spillnavn, så vises det her.", "Choose a player name, and it will show here.") if shown == 1 else words("Andre ser bare «En dyrevenn».", "Others only see “An animal friend”."), 0, 16)
	if shown == 1 and !named:
		w.button(h, words("Velg navn", "Choose name"), "name", Look.GOLD, "u_name")
	w.button(h, words("Skjul meg", "Hide me") if shown == 1 else words("Vis meg", "Show me"), "shown:no" if shown == 1 else "shown:yes", Look.CREAM)
