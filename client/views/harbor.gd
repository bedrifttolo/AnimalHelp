extends Node3D
var board: Dictionary = {}
const Lang = preload("res://domain/lang.gd")
const Training = preload("res://domain/training.gd")
const Clues = preload("res://domain/clues.gd")
const Appearance = preload("res://domain/appearance.gd")
const Families = preload("res://domain/families.gd")
const Stories = preload("res://domain/stories.gd")
const Buildings = preload("res://domain/buildings.gd")
var offering := -1
var seen_plot := 0
const Levels = preload("res://domain/levels.gd")
var play_overlay := preload("res://views/play_overlay.gd").new()
var page_index := 0
var build_index := 2
var last_second := 0
var fingers: Dictionary = {}
const Session = preload("res://services/session.gd")
const Ground = preload("res://domain/ground.gd")
const Look = preload("res://views/theme.gd")
const Reminders = preload("res://domain/reminders.gd")
const Farm = preload("res://domain/farm.gd")
const Goods = preload("res://domain/goods.gd")
const Life = preload("res://domain/life.gd")
var care_room := preload("res://views/salon.gd").new()
var sky := preload("res://views/weather.gd").new()
var guide := preload("res://views/guide.gd").new()
var accounts := preload("res://services/accounts.gd").new()
var shop_counter := preload("res://services/store.gd").new()
var films := preload("res://services/films.gd").new()
var phone := preload("res://services/native.gd").new()
var silent := false
var planner := preload("res://views/planner.gd").new()
var work := preload("res://views/work.gd").new()
var host := preload("res://views/hero.gd").new()
var marks := preload("res://views/marks.gd").new()
var hud := preload("res://views/hud.gd").new()
var trays := preload("res://views/trays.gd").new()
var windows := preload("res://views/windows.gd").new()
var fx := preload("res://views/fx.gd").new()
var card := PanelContainer.new()
var plank := PanelContainer.new()
# Left, top, right and bottom margins of the screen, in game units.
var edge := Rect2()
var line_up: Array = []
var sending := false
var level_news := 0
var hush := false
# Tests set this to see the question about counting.
var asks := false
var press_time := -1.0
var glide: Tween
var last_load := 0
var cover: Control
var remind := false
var shelf := "dog"
var page_no := 0
var suns: Array[DirectionalLight3D] = []
var activity := preload("res://views/activities.gd").new()
var offline := false
const Practice = preload("res://domain/practice.gd")
var rehearsal := false
var peer := ""
var snapshot: Dictionary = {}
var feedback := ""
var last_phase := 0
var api := Session.new()
var s: Dictionary = {}
var busy := false
# Everything but Norwegian writes the clock and falls back the English way.
var en: bool:
	get:
		return Lang.code != "nb"
	set(yes):
		Lang.use("en" if yes else "nb")
var ui := CanvasLayer.new()
var panel := VBoxContainer.new()
var top := HBoxContainer.new()
var side := VBoxContainer.new()
const HOME_LETTERS = [
	["Så stor nå! Men teppet fra barnestua må fortsatt være med overalt.", "So big now! But the blanket from the nursery still goes everywhere."],
	["Første bilturen gikk fint. Alle som ville hilse, fikk hilse.", "The first car ride went well. Everyone who wanted to say hello got to."],
	["Vi leste rådene fra Ada to ganger. Det gikk mye lettere enn vi trodde.", "We read Dr. Ada’s advice twice. It was much easier than we feared."],
	["Alle skoene våre er flyttet opp på hylla. Vi angrer ikke et sekund.", "All our shoes have moved to the top shelf. We don’t regret a thing."],
	["Hver kveld klokka åtte blir det stille. Da sover noen på føttene mine.", "Every night at eight it goes quiet. That is when someone falls asleep on my feet."],
	["Naboens gamle hund har fått en liten venn som aldri går tom for krefter.", "The neighbor’s old dog has a small friend who never runs out of energy."],
	["Vi prøvde den fine sengen. Pappesken vant.", "We tried the fancy bed. The cardboard box won."],
	["Takk for at dere tok dere så god tid. Det merkes hver dag.", "Thank you for taking your time. We notice it every day."]
]
var residents := preload("res://views/residents.gd").new()
var chosen := -1
var tap := Vector2.INF
var drag_at := Vector2.INF
var village := preload("res://views/village.gd").new()
var focus := Vector3(0, .2, 4)
var zoom := 14.0
var camera := Camera3D.new()
var actor: Node3D
var twin: Node3D
var room := preload("res://views/room.gd").new()
var care := preload("res://views/care.gd").new()
var sound := preload("res://views/sound.gd").new()
var prefs := ConfigFile.new()
var quiet := false
var reduced := false
var menu := ""
var elapsed := 0.0
var rain := preload("res://views/weather.gd").new()
var error_text := ""
var buzz := true
var grown := preload("res://views/grownup.gd").new()
var tracker := preload("res://services/tracker.gd").new()
const INK = Color("183c49")
const MILK = Color("fff5dd")
const SUN = Color("ffca59")
const SEA = Color("15685f")


func tr2(nb: String, eng: String) -> String:
	return Lang.say(nb, eng)


func _ready() -> void:
	# The simple renderer adds a light with live shadows on top of finished colours, so everything
	# turns too bright. There the animals get a soft spot under them instead.
	var simple := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	if simple and OS.get_name() == "iOS":
		get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	api.phone = phone
	add_child(api)
	add_child(phone)
	shop_counter.delivered.connect(paid)
	for part: Node in [accounts, shop_counter, films]:
		part.phone = phone
		part.api = api
		add_child(part)
	add_child(village)
	add_child(planner)
	add_child(work)
	add_child(host)
	host.visible = false
	village.visible = false
	work.visible = false
	add_child(residents)
	residents.visible = false
	prefs.load("user://" + api.profile + ".cfg")
	# English until the player chooses. Older versions only remembered whether it was English or Norwegian.
	Lang.use(prefs.get_value("prefs", "lang", "en" if prefs.get_value("prefs", "en", true) else "nb"))
	var legal := preload("res://views/legal.gd").new()
	add_child(legal)
	if !await legal.begin(api.profile):
		get_tree().quit()
		return
	legal.queue_free()
	quiet = prefs.get_value("prefs", "quiet", false)
	silent = prefs.get_value("prefs", "silent", false)
	reduced = prefs.get_value("prefs", "reduced", false)
	remind = prefs.get_value("prefs", "remind", false)
	buzz = prefs.get_value("prefs", "buzz", true)
	fx.buzz = buzz
	Look.large = prefs.get_value("prefs", "large", false)
	grown.game = self
	grown.w = windows
	tracker.game = self
	tracker.api = api
	add_child(tracker)
	tracker.open()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff0e2")
	env.ambient_light_energy = 0.48
	camera.environment = env
	add_child(camera)
	for i in [0, 1]:
		var sun := DirectionalLight3D.new()
		add_child(sun)
		sun.rotation_degrees = Vector3(-42, -36 if i == 0 else 145, 0)
		sun.shadow_enabled = i == 0 and !simple
		sun.light_energy = .74 if i == 0 else 1.05
		sun.light_color = Color("ffebce") if i else Color.WHITE
		suns.append(sun)
	add_child(room)
	for i in 2:
		var pet := preload("res://views/animal.gd").new()
		add_child(pet)
		pet.visible = false
		room.pets.append(pet)
	actor = room.pets[0]
	twin = room.pets[1]
	add_child(ui)
	ui.add_child(play_overlay)
	play_overlay.activity = activity
	play_overlay.visible = false
	ui.add_child(rain)
	rain.visible = false
	ui.add_child(sky)
	sky.visible = false
	for part: Control in [marks, hud]:
		part.game = self
		ui.add_child(part)
	hud.setup()
	ui.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 56
	top.offset_right = -56
	top.offset_top = 20
	top.add_theme_constant_override("separation", 12)
	ui.add_child(side)
	side.position = Vector2(56, 142)
	side.add_theme_constant_override("separation", 10)
	care.game = self
	ui.add_child(care)
	care_room.game = self
	ui.add_child(care_room)
	ui.add_child(card)
	card.add_theme_stylebox_override("panel", Look.window())
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	card.offset_left = -478
	card.offset_right = 478
	card.offset_bottom = -26
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	card.add_child(panel)
	panel.add_theme_constant_override("separation", 9)
	ui.add_child(plank)
	plank.add_theme_stylebox_override("panel", Look.board())
	plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Look.words(plank, "", 25, Color.WHITE, true)
	for part: Control in [trays, windows]:
		part.game = self
		ui.add_child(part)
	guide.game = self
	ui.add_child(guide)
	ui.add_child(fx)
	get_viewport().size_changed.connect(fit_screen)
	fit_screen()
	add_child(sound)
	fx.sound = sound
	sound.switches(quiet, silent)
	cover = curtain()
	await get_tree().process_frame
	await act("load")
	if OS.is_debug_build() and OS.get_name() == "iOS":
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var done := FileAccess.open("user://rendered.txt", FileAccess.WRITE)
		done.store_string("offline" if offline else "online")
		done.close()
	if OS.get_cmdline_user_args().has("capture"):
		for arg in OS.get_cmdline_user_args():
			if arg == "english":
				en = true
			if arg == "norsk":
				en = false
			if arg == "polski":
				Lang.use("pl")
			if arg.begins_with("actions="):
				for a in arg.substr(8).split(","):
					await act(a)
		draw_ui()
		await get_tree().create_timer(1.3).timeout
		get_viewport().get_texture().get_image().save_png(
			ProjectSettings.globalize_path("res://../art/previews/step%d.png" % s.get("step", -1))
		)
		sound.hush()
		await get_tree().create_timer(.24).timeout
		get_tree().quit()


func box(color: Color, r: int, x: int, y: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(r)
	b.content_margin_left = x
	b.content_margin_right = x
	b.content_margin_top = y
	b.content_margin_bottom = y
	b.shadow_color = Color(.08, .11, .15, .32)
	b.shadow_size = 5
	b.shadow_offset = Vector2(0, 4)
	return b


func label(parent: Control, t: String, size: int) -> Label:
	var l := Label.new()
	parent.add_child(l)
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", INK)
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func button(parent: Control, t: String, action: String, c: Color = SEA) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.text = t
	b.custom_minimum_size = Vector2(72, 54)
	b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_size_override("font_size", 20)
	Look.dress(b, {SEA: Look.TEAL, SUN: Look.GOLD, MILK: Look.CREAM, INK: Color("5d7f95")}.get(c, c))
	b.pressed.connect(act.bind(action))
	if action == "rotate":
		b.text = ""
		b.draw.connect(turn.bind(b))
	var picture: String = {"add": "u_plus", "save": "u_check", "confirm": "u_check"}.get(action, "")
	if picture != "":
		b.icon = Look.icon(picture)
		b.add_theme_constant_override("icon_max_width", 28)
		b.text = t.trim_prefix("+ ").trim_prefix("✓ ")
	return b


func turn(b: Button) -> void:
	# Three quarters of a ring that ends in an arrowhead at the top.
	var c := b.size / 2 + Vector2(-1, 1)
	var head := PackedVector2Array([c + Vector2(-1, -20), c + Vector2(12, -11), c + Vector2(-1, -2)])
	b.draw_arc(c, 11, .1, TAU * .75, 32, Look.RIM, 9, true)
	b.draw_polyline(PackedVector2Array([head[0], head[1], head[2], head[0], head[1]]), Look.RIM, 5, true)
	b.draw_arc(c, 11, .22, TAU * .75, 32, Color("fffaf0"), 4.5, true)
	b.draw_colored_polygon(head, Color("fffaf0"))


func row() -> HBoxContainer:
	var r := HBoxContainer.new()
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation", 14)
	panel.add_child(r)
	return r


func act(action: String) -> void:
	if action.begins_with("legal:"):
		var legal := preload("res://views/legal.gd").new()
		legal.open_page(action.get_slice(":", 1))
		legal.free()
		return
	if cover and action != "load":
		cover.leave()
	while sending:
		await get_tree().process_frame
	if busy:
		return
	error_text = ""
	if (
		action == "practice"
		or rehearsal and action not in ["lang", "sound", "settings", "motion", "close", "book"]
	):
		rehearse(action)
		return
	match action:
		"edit":
			menu = "edit"
			plan_open()
			zoom = clampf(zoom, 9, 26)
		"add":
			menu = "shop"
			if windows.tab in ["build", "work", "style"]:
				windows.tab = "dog"
		_ when action.begins_with("zone:"):
			var area: Array = Ground.Data.ZONES[int(action.get_slice(":", 1))]
			menu = "edit" if planner.active else ""
			glide_to(Vector3(area[5][0], .2, area[5][1]), 16, .85)
		_ when action.begins_with("move:"):
			var key := action.get_slice(":", 1)
			menu = "edit"
			plan_open()
			planner.take(key)
			focus = Ground.middle(Ground.info(planner.plan, key)) + Vector3(0, .2, 1)
			zoom = clampf(zoom, 9, 18)
		"goto":
			menu = ""
			goal_tapped.call_deferred()
		_ when action.begins_with("journal:"):
			chosen = int(action.get_slice(":", 1))
			menu = "notes"
		"plan":
			menu = "edit"
		_ when action.begins_with("take:"):
			var kind := action.get_slice(":", 1)
			if !planner.active:
				plan_open()
				zoom = clampf(zoom, 9, 18)
			if in_storage(kind) < 1:
				var draft: Dictionary = planner.plan.duplicate(true)
				var thing: Dictionary = Ground.Data.CATALOG[kind]
				await act("get:%s:%d" % [kind, Life.shop_price(s, kind)])
				planner.plan = draft
				planner.active = true
				planner.visible = true
			menu = "edit"
			if error_text == "":
				var turned := 0
				if planner.held.begins_with("d"):
					turned = int(planner.plan.decor[int(planner.held.substr(1))][3])
				planner.add(kind, Vector2i(roundi(focus.x), roundi(focus.z) - 1), turned)
		_ when action.begins_with("put:"):
			# A new workshop, bed or bowl: find the place first, then pay.
			var what := action.substr(4).split("|")
			plan_open()
			menu = "edit"
			planner.offer(what[0], what[1], Vector2i(roundi(focus.x), roundi(focus.z) - 1))
			focus = Ground.middle(Ground.info(planner.plan, planner.held)) + Vector3(0, .2, 1)
			zoom = clampf(zoom, 9, 14)
		# Only while decorating. In a story the same word means goodbye and goes to the server.
		"confirm" when planner.active:
			if planner.state.code == "" and !planner.fresh.is_empty():
				var key: String = planner.fresh.key
				var spot: Array = planner.plan.decor[int(key.substr(1))].slice(1) if key.begins_with("d") and !planner.plan.spots.has(key) else planner.plan.spots[key]
				var what := "%s:%d:%d:%d" % [planner.fresh.act, int(spot[0]), int(spot[1]), int(spot[2])]
				var at := camera.unproject_position(Ground.middle(Ground.info(planner.plan, planner.fresh.key)))
				planner.active = false
				planner.visible = false
				planner.fresh = {}
				menu = ""
				work_on.call_deferred(what, at)
		_ when action.begins_with("salon:"):
			salon(int(action.get_slice(":", 1)), action.get_slice(":", 2) if action.get_slice_count(":") > 2 else "")
			return
		"whistle":
			whistle()
		"event", "families", "gems":
			menu = action
		"goto_event":
			show_event()
			return
		_ when action.begins_with("buygems:"):
			buy_gems(action.get_slice(":", 1))
			return
		"film":
			await watch_film()
			return
		"another":
			# Handy for fences and paths: the next one continues in the same direction.
			var it := Ground.info(planner.plan, planner.held)
			var b := Ground.box(it)
			var cell := Vector2i(it.x, it.z) + (Vector2i(0, b.size.y) if b.size.y > b.size.x else Vector2i(b.size.x, 0))
			focus = Vector3(cell.x, .2, cell.y + 1)
			await act("take:" + it.kind)
		"store":
			planner.store()
		"undo":
			planner.step(planner.undo, planner.redo)
		"redo":
			planner.step(planner.redo, planner.undo)
		"rotate":
			if planner.held != "":
				planner.turn()
		"done":
			planner.take("")
		"save":
			await act("ground:" + planner.save_text())
			planner.active = error_text != ""
			if error_text != "":
				menu = "edit"
			else:
				fx.play("done")
		"goals":
			menu = "tasks"
		"build":
			menu = "shop"
			windows.tab = "build"
		"peek", "games", "friends", "shop", "tasks", "orders", "barn", "ferry", "badges", "crowd", "house", "arrivals":
			menu = action
		"nursery":
			windows.nursery.page = ""
			menu = action
		_ when action.begins_with("goto:"):
			menu = ""
			show_where.call_deferred(action.substr(5))
		"show", "join", "leaveclub", "answer0", "answer1":
			busy = true
			var mode := (
				"answer"
				if action.begins_with("answer")
				else "leave" if action == "leaveclub" else action
			)
			var result := await api.club(mode, board, int(action.right(1)))
			if result.get("code", "") == "CONFLICT":
				result = await api.club("show", {}, 0)
			busy = false
			if result.has("turn"):
				board = result
				menu = "club"
			else:
				error_text = tr2("Prøv igjen", "Please retry")
		"refresh":
			await act("load")
			if !offline:
				menu = "friends"
		_ when action.begins_with("friend:"):
			var verb := action.get_slice(":", 1)
			peer = action.get_slice(":", 2)
			busy = true
			var response := await api.social(verb, peer, int(s.revision))
			busy = false
			windows.social.note = social_note(verb, response.get("code", ""))
			if response.has("snapshot"):
				snapshot = response.snapshot
				windows.social.note = ""
				menu = "visit"
			else:
				if response.get("code", "") == "OK":
					windows.social.found = {}
					fx.play("done")
				await act("load")
				if !offline:
					windows.social.asked = false
					menu = "friends"
		"findfriend":
			busy = true
			var hit := await api.online("find", {"name": windows.social.typed})
			busy = false
			windows.social.found = hit if hit.get("code", "") == "OK" else {}
			windows.social.note = "" if hit.get("code", "") == "OK" else tr2("Fant ingen med det navnet.", "Nobody has that name.")
			menu = "friends"
		_ when action.begins_with("giftto:"):
			windows.social.gift_to = {"id": action.get_slice(":", 1), "good": "", "n": 1}
			menu = "gift"
		"giftmore", "giftless":
			var g: Dictionary = windows.social.gift_to
			g.n = clampi(int(g.n) + (1 if action == "giftmore" else -1), 1, mini(5, int(s.farm.store.get(g.good, 0))))
		"sendgift":
			var g: Dictionary = windows.social.gift_to
			busy = true
			var sent := await api.social("gift", g.id, int(s.revision), {"good": g.good, "n": g.n})
			busy = false
			windows.social.note = social_note("gift", sent.get("code", ""))
			if sent.get("code", "") == "OK":
				fx.play("done")
				fx.fly("g_" + g.good, int(g.n), get_viewport().get_visible_rect().size / 2, hud.right.friends.get_global_rect().get_center())
			await act("load")
			menu = "friends"
		"savename":
			busy = true
			var got := await api.online("name", {"name": windows.social.typed_name.strip_edges()})
			busy = false
			var code: String = got.get("code", "")
			windows.social.note = {"NAME": tr2("Bruk 3–15 bokstaver (a–z) og tall, og start med en bokstav.", "Use 3–15 letters (a–z) and numbers, starting with a letter."), "TAKEN": tr2("Det navnet er tatt. Prøv et annet.", "That name is taken. Try another one."), "WAIT": tr2("Navnet kan endres én gang i måneden.", "The name can be changed once a month.")}.get(code, "" if code == "OK" else tr2("Prøv igjen om litt.", "Please try again shortly."))
			if code == "OK":
				fx.play("goal")
				await act("load")
				menu = "" if guide.on() else "settings"
			else:
				menu = "name"
		"laterName":
			guide.skipped = true
			menu = ""
		"name", "account", "gift", "howto":
			windows.social.note = ""
			menu = action
		_ when action.begins_with("signin:"):
			busy = true
			var how := await accounts.sign_in(action.get_slice(":", 1))
			busy = false
			windows.social.note = {"LINKED": tr2("Tilkoblet! Dyresenteret er trygt.", "Connected! Your shelter is safe."), "SETUP": tr2("Innlogging er ikke koblet til i denne utgaven ennå.", "Sign-in is not connected in this version yet."), "NO": tr2("Innloggingen ble ikke fullført.", "Sign-in was not completed."), "OTHER": ""}[how]
			menu = "account"
		"erase":
			busy = true
			var gone: bool = (await api.online("erase", {"sure": "erase"})).get("code", "") == "OK"
			busy = false
			if gone:
				await api.forget()
				get_tree().reload_current_scene()
				return
			windows.social.note = tr2("Det gikk ikke. Prøv igjen.", "That did not work. Please try again.")
			menu = "account"
		"keepthis":
			accounts.other = {}
			menu = "account"
		"openother":
			busy = true
			var moved := await accounts.open_other()
			busy = false
			if moved:
				s = {}
				await act("load")
				return
			windows.social.note = tr2("Det gikk ikke. Prøv igjen.", "That did not work. Please try again.")
			menu = "account"
		_ when action.begins_with("gift:"):
			# One of Ada's free things: placed first, handed over when the check is tapped.
			var part := action.split(":")
			guide.talking = false
			plan_open()
			menu = "edit"
			planner.gift(part[2], "kit:%s:%s" % [part[1], part[2]], {"home": Vector2i(5, 3), "play": Vector2i(9, 3), "green": Vector2i(3, 3)}[part[1]])
			focus = Ground.middle(Ground.info(planner.plan, planner.held)) + Vector3(0, .2, 1)
			zoom = clampf(zoom, 9, 13)
		"leave_tour":
			work_on("tour:99", get_viewport().get_visible_rect().size / 2)
			return
		_ when action.begins_with("task:"):
			for offer: Dictionary in s.get("offers", []):
				if int(offer.hour) == int(action.get_slice(":", 1)):
					offering = int(offer.hour)
					activity.begin(int(task_of(int(offer.id)).game))
					menu = "practice"
		"game0", "game1", "game2", "game3":
			offering = -1
			activity.begin(int(action.right(1)))
			menu = "practice"
		"pick0", "pick1", "pick2", "pick3":
			if activity.game == 2 and action == "pick0" and activity.phase() == 1:
				get_viewport().get_texture().get_image().save_png("user://portrait.png")
			activity.play(int(action.right(1)))
		_ when action.begins_with("open_house:"):
			windows.building = action.get_slice(":", 1)
			windows.estate.page = ""
			menu = "house"
			var spots: Dictionary = ground_of(s).spots
			if spots.has(windows.building):
				glide_to(Ground.middle(Ground.info(ground_of(s), windows.building)) + Vector3(0, .2, 1), minf(zoom, 15))
		"island" when zoom > 40:
			focus = Vector3(0, .2, 4)
			zoom = 14
		"me":
			windows.mirror.game = self
			windows.mirror.open()
			menu = "me"
		"nation":
			windows.wanted = ""
			menu = "nation"
		"feast":
			windows.tab = "feast"
			menu = "shop"
		"island":
			var view := get_viewport().get_visible_rect().size
			focus = Vector3(-9, 0, -26)
			zoom = maxf(77, 120 / view.aspect())
		_ when action.begins_with("plot:"):
			windows.building = action.get_slice(":", 1)
			windows.estate.page = ""
			menu = "house"
		"center":
			focus = Vector3(0, .2, 4)
			zoom = 14
			chosen = -1
		"notes":
			menu = "notes"
		"prev":
			page_index = posmod(page_index - 1, s.album.size())
		"forward":
			page_index = posmod(page_index + 1, s.album.size())
		"earlier":
			build_index = maxi(2, build_index - 1)
		"later":
			build_index = mini(50, build_index + 1)
		"lang":
			Lang.use(Lang.next())
		"sound":
			quiet = !quiet
			tune()
		"music":
			silent = !silent
			prefs.set_value("prefs", "silent", silent)
			tune()
		"remind":
			remind = !remind
			if remind and OS.get_name() == "Android":
				OS.request_permission("android.permission.POST_NOTIFICATIONS")
			plan_reminder()
		"motion":
			reduced = !reduced
		"buzz":
			buzz = !buzz
			fx.buzz = buzz
			prefs.set_value("prefs", "buzz", buzz)
			fx.play("goal")
		"large":
			Look.large = !Look.large
			prefs.set_value("prefs", "large", Look.large)
			hud.setup_text()
		"counting":
			menu = action
		_ when action.get_slice(":", 0) in ["key", "purse", "limit", "count", "person", "report", "partner", "site"]:
			await grown.act(action)
		"close" when menu == "shop" and planner.active:
			menu = "edit"
		"close":
			if menu == "me":
				guide.dressed = true
			menu = ""
			planner.active = false
			snapshot = {}
			feedback = ""
			planner.visible = false
		"settings", "book", "album", "map", "skip?":
			menu = action
		_ when action.begins_with("pet:"):
			chosen = int(action.get_slice(":", 1))
			menu = ""
			residents.greet(chosen)
			fx.play(voice(chosen))
			var spot: Vector3 = residents.find(chosen)
			if spot != Vector3.INF:
				glide_to(Vector3(spot.x, .2, spot.z), minf(zoom, 11))
				trays.open.call_deferred(action)
		_:
			busy = true
			var result: Dictionary = await api.send(action, int(s.get("revision", 0)))
			busy = false
			offline = result.is_empty()
			if offline:
				s = api.cached()
				error_text = tr2(
					"Frakoblet. Sjekk nettet og prøv igjen.",
					"Offline. Check your connection and try again."
				)
			else:
				menu = {
					"swap": "tasks", "offer": "tasks", "collar": "shop", "toggle": "shop", "buy": "shop", "get": menu
				}.get(action.get_slice(":", 0), "")
				if result.code not in ["OK", "REPLAY"]:
					error_text = result.code
				var why := problem(error_text.trim_prefix("Error: ")) if error_text != "Error: FULL" else ""
				if why != "":
					error_text = why
				if error_text == "Error: FULL":
					error_text = tr2(
						"Alle plasser og partnerplassen er i bruk. Finn et hjem, eller bygg et rom til.",
						"Every place and the partner place are in use. Find a home or build another room."
					)
				if error_text == "Error: SAFETY":
					error_text = tr2(
						"Litt stell først, så er alle klare for besøk.",
						"A little care first, then everyone is ready for visits."
					)
				if result.state != null:
					var before := s
					s = result.state
					last_load = api.now()
					celebrate(before, get_viewport().get_visible_rect().size / 2)
				if action.begins_with("map:") and error_text == "":
					# A whole new nature: step back and look at it.
					glide_to(Vector3(-1, .2, 1), 25)
					fx.play("goal")
				if action.begins_with("build:") and error_text == "":
					glide_to(village.slot(int(action.get_slice(":", 1))) + Vector3(0, .2, 1), minf(zoom, 14))
	prefs.set_value("prefs", "lang", Lang.code)
	prefs.set_value("prefs", "quiet", quiet)
	prefs.set_value("prefs", "reduced", reduced)
	prefs.set_value("prefs", "remind", remind)
	prefs.save("user://" + api.profile + ".cfg")
	draw_ui()


# Another language, from now on and at once.
func speak(which: String) -> void:
	Lang.use(which)
	prefs.set_value("prefs", "lang", Lang.code)
	prefs.save("user://" + api.profile + ".cfg")
	draw_ui()


# The first moments: the game's own logo on calm sea blue until the shelter is drawn.
func curtain() -> Control:
	var c := preload("res://views/start.gd").new()
	c.game = self
	ui.add_child(c)
	c.setup()
	return c


# The animal says something in its own voice.
func voice(index: int) -> String:
	var small := Appearance.young(index)
	return ("mew" if small else "meow") if feline(index) else ("yap" if small else "bark")


# Music follows its own switch, the other sounds follow the main one.
func tune() -> void:
	sound.switches(quiet, silent)


func lift_curtain() -> void:
	if !cover:
		return
	if DisplayServer.get_name() == "headless" or hush:
		cover.leave()
	else:
		cover.done()


# Everyone's age and looks, before anything is drawn.
func learn() -> void:
	Appearance.folk.clear()
	if menu == "visit":
		for f: Dictionary in snapshot.get("folk", []):
			Appearance.learn(int(f.n), int(f.m), f if f.has("b") else {})
		return
	for page: Dictionary in s.get("album", []):
		if page.has("born"):
			Appearance.learn(int(page.index), 12, page.born)
	var all: Array = s.get("residents", []).duplicate()
	if int(s.get("step", 15)) < 14:
		all.append(s)
	for c: Dictionary in all:
		if c.has("age"):
			Appearance.learn(int(c.caseNo), int(c.age.months), c.get("born", {}), int(c.age.get("kid", 3)))


func draw_ui() -> void:
	learn()
	lift_curtain.call_deferred()
	trays.close()
	play_overlay.visible = menu == "practice"
	play_overlay.reduced = reduced
	plank.visible = false
	for p in [panel, top, side]:
		for child in p.get_children():
			p.remove_child(child)
			child.queue_free()
	var logo := TextureRect.new()
	logo.texture = preload("res://art/paw_rescue.png")
	logo.custom_minimum_size = Vector2(204, 104)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(logo)
	var start: bool = s.is_empty() or int(s.step) == 0 and int(s.caseNo) == 0
	logo.self_modulate.a = 1.0 if start else 0.0
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(space)
	if start or DisplayServer.get_name() == "headless":
		button(top, Lang.title(Lang.next()), "lang", MILK)
	if start or rehearsal:
		button(top, tr2("Valg", "Options"), "settings", INK)
	if rehearsal:
		button(top, tr2("Øvelse • avslutt", "Practice • exit"), "leave", SUN)
	if s.is_empty():
		label(
			panel,
			tr2(
				"Frakoblet. Sjekk nettet for å spille.",
				"Offline. Check your connection to play."
			),
			22
		)
		var retry := row()
		button(retry, tr2("Prøv igjen", "Retry"), "load")
		button(retry, tr2("Øv uten nett", "Practice offline"), "practice", SUN)
		return
	var step := int(s.step)
	var idx := int(s.album[page_index].index) if menu == "album" else int(s.caseNo)
	if (step == 15 and menu != "album") or menu == "peek":
		idx = next_case() if menu != "peek" else 1
	var feline: bool = Stories.CASES[idx % 40][2]
	var tint: Color = Appearance.collar(int(s.get("collar", -1)))
	if menu == "salon":
		idx = chosen
		feline = Stories.CASES[idx % 40][2]
	Appearance.apply(actor, idx, feline, false, classic_pet(idx))
	twin.visible = Appearance.pair(idx) and menu != "visit"
	if twin.visible:
		Appearance.apply(twin, idx, feline, true, classic_pet(idx))
	actor.visible = menu != "visit"
	for pet: Node3D in [actor, twin]:
		if pet.visible:
			pet.reduced = reduced
			pet.wear_collar(tint)
	actor.wear_bow(s.get("wearing", false) and menu != "salon")
	village.nature = village.Nature.now(str(snapshot.get("map", "fjord") if menu == "visit" else s.get("map", "fjord")), Life.season(s))
	village.visible = step == 15 and menu not in ["album", "games", "practice", "salon"]
	room.visible = !village.visible
	care.visible = room.visible and menu == ""
	groom_actor(step)
	residents.visible = village.visible
	village.point_at(int(windows.building) if menu == "house" and windows.building.is_valid_int() else 0)
	set_light(village.visible)
	var planning: bool = village.visible and planner.active and menu in ["edit", "shop"]
	planner.visible = planning
	work.visible = village.visible and menu != "visit"
	hud.rooms = room.visible and menu != "salon" and !start and !rehearsal
	hud.visible = village.visible and !planning and menu != "visit" or menu == "salon" or hud.rooms
	hud.bare = menu == "salon" or hud.rooms
	if menu != "salon":
		care_room.shut()
	sky.kind = Life.season(s)
	sound.scene(s.get("feast", ""), Life.season(s) == "w", !village.visible)
	sky.visible = village.visible and !reduced and village.nature in ["winter", "spring", "autumn"]
	marks.visible = village.visible and menu == ""
	top.visible = !village.visible and (start or rehearsal or DisplayServer.get_name() == "headless")
	side.visible = false
	fx.still = reduced
	village.still(reduced)
	if village.visible:
		if menu == "visit":
			village.cleared = null
			village.house = int(snapshot.get("house", 1))
			village.looks = snapshot.get("looks", {})
			village.stars = snapshot.get("stars", {})
			village.improving = []
			village.bowls = {}
			village.feast = s.get("feast", "")
			village.generate(snapshot.built, ground_of(snapshot), "", [], 0, int(snapshot.level))
		elif planning:
			dress_village()
			village.generate(s.built, planner.plan, planner.held, s.jobs, api.now(), current_level())
		else:
			draw_ground()
		# The next arrival waits on the pier until there is a place. Some hours nobody is there.
		if menu != "visit" and int(s.get("pier", {}).get("n", 1)) < 1:
			actor.visible = false
			twin.visible = false
		# The animals stand on the map now, so the next room starts anew instead of walking them in from here.
		room.stage = ""
		actor.position = Vector3(-.35, .1, 9.3)
		twin.position = Vector3(.5, .1, 9.5)
		for pet: Node3D in [actor, twin]:
			pet.rotation.y = -.3
			pet.scale = Vector3.ONE * pet.size * residents.BIG
			pet.speed = 0.0
			pet.pose = "sit"
		if menu == "visit":
			var guests: Array = snapshot.get("pets", []).map(func(n): return {"caseNo": int(n)})
			residents.sync(guests, ground_of(snapshot), int(snapshot.level), reduced, -1, null, {"built": snapshot.get("built", {}), "classicPets": snapshot.get("classicPets", snapshot.get("pets", []))})
		else:
			residents.sync(s.get("residents", []), ground_of(s), current_level(), reduced, int(s.get("collar", -1)), s.get("cleared"), {"toys": s.get("toys", {}), "bowls": s.get("bowls", {}), "breedFrom": s.get("breedFrom", 2147483647), "nests": s.get("nests", []), "built": s.get("built", {}), "now": api.now()})
		residents.visible = !planning
		host.visible = menu == "visit"
		if host.visible:
			# Whoever lives here has come down to say hello.
			host.dress(snapshot.get("me", {}))
			host.on_layer(2)
			host.reduced = reduced
			host.position = Vector3(.5, 0, 4.8)
			host.rotation.y = .5
			host.wave = 2.6
		if work.visible:
			work.update(s, planner.plan if planning else ground_of(s), api.now(), reduced)
			marks.gather()
		set_view()
	else:
		room.update(step, menu, s, idx, reduced)
		room.aim(camera, 0)
	rain.visible = step < 2 and !reduced and menu == ""
	card.visible = true
	if menu == "salon" and error_text == "" and !offline:
		card.visible = false
		plank.visible = false
		top.visible = false
		windows.shut()
		hud.refresh()
		care_room.refresh()
		return
	windows.shut_unless(menu if error_text == "" and !offline else "")
	if hud.visible:
		hud.refresh()
	if offline and menu not in ["games", "practice"]:
		label(panel, tr2("Frakoblet • venter på synkronisering", "Offline • awaiting sync"), 23)
		var actions := row()
		button(actions, tr2("Prøv igjen", "Retry"), "load")
		button(actions, tr2("Øv", "Practice"), "games")
		return
	if error_text != "" and !offline:
		label(panel, error_text, 22)
		button(
			row(),
			tr2("Endre planen", "Adjust") if menu == "edit" else tr2("Tilbake", "Refresh"),
			"plan" if menu == "edit" else "load"
		)
		return
	if (village.visible or menu in windows.ANYWHERE) and menu in windows.WINDOWS + ["levelup"]:
		card.visible = false
		windows.show_window(menu)
		return
	if village.visible and menu == "":
		card.visible = false
		return
	show_story(step)
	card.visible = panel.get_child_count() > 0
	fit_card()
	card.offset_top = card.offset_bottom


# The card is only as wide as its words and buttons, so more of the room shows.
func fit_card() -> void:
	var wide := 420.0
	for child: Control in panel.get_children():
		if child is Label:
			for line: String in child.text.split("\n"):
				wide = maxf(wide, child.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, child.get_theme_font_size("font_size")).x + 24)
		else:
			wide = maxf(wide, child.get_combined_minimum_size().x)
	wide = minf(956, wide + 70)
	card.offset_left = -wide / 2
	card.offset_right = wide / 2


func feline(index: int) -> bool:
	return Stories.CASES[index % 40][2]


# The care room for one animal. at: which tab to open.
func salon(id: int, at := "") -> void:
	if !resident(id).has("life"):
		return
	chosen = id
	menu = "salon"
	trays.close()
	fx.play("pop")
	care_room.open(id, at)
	draw_ui()


# Coat, clothes and water for the animal on stage. The first story starts in the rain.
func groom_actor(step: int) -> void:
	if !room.visible or menu == "salon":
		return
	var c: Dictionary = s if menu == "" else {}
	var live: Dictionary = c.get("life", {}).duplicate()
	if live.is_empty():
		live = {"coat": 24 if step < 5 and menu == "" else 95, "hair": 38, "style": "natural"}
	elif step < 5:
		live.coat = minf(float(live.coat), 30)
	for pet: Node3D in [actor, twin]:
		if pet.visible:
			pet.state.wet = .85 if step < 5 and menu == "" else 0.0
			pet.state.foam = 0.0
			pet.look_after(live, true)
			pet.dress(live.get("wear", {}))


func price_of(pack: Dictionary) -> String:
	return shop_counter.price(pack)


func buy_gems(sku: String) -> void:
	if !grown.grown():
		grown.ask("buygems:" + sku)
		draw_ui()
		return
	busy = true
	var may: String = (await api.online("may", {"sku": sku})).get("code", "")
	if may != "OK":
		busy = false
		if may == "LIMIT":
			grown.note = tr2("Det blir mer enn grensen for denne måneden.", "That would go over this month’s limit.")
			menu = "purse"
			draw_ui()
		else:
			say(tr2("Prøv igjen om litt.", "Please try again shortly."))
		return
	# One answer, one purchase.
	grown.until = 0
	var got: Dictionary = await shop_counter.buy(sku)
	busy = false
	paid(got)


# One film, watched because the player asked for it. Every third gives diamonds.
func watch_film() -> void:
	busy = true
	var got: Dictionary = await films.watch()
	busy = false
	# The save has moved on, so the game has to follow before the next step.
	await act("load")
	menu = "gems"
	windows.show_window("gems")
	match got.get("code", ""):
		"OK":
			if int(got.get("gems", 0)):
				fx.fly("u_gem", int(got.gems), get_viewport().get_visible_rect().size / 2, hud.spot("gems"), 0, hud.hit.bind("gems"))
				fx.play("coin")
			else:
				fx.play("pop")
		"NO":
			say(tr2("Filmen ble lukket før den var ferdig, så den teller ikke.", "The film was closed before the end, so it does not count."))
		"NONE":
			say(tr2("Det er ingen film å vise akkurat nå. Prøv igjen senere.", "There is no film to show right now. Try again later."))
		"REST", "LEVEL":
			pass
		_:
			say(tr2("Vi fikk ikke bekreftet filmen ennå. Se på tallet igjen om litt.", "We could not confirm the film yet. Check the count again in a moment."))


# How many films are left, asked each time the diamond shelf opens.
func film_shelf() -> void:
	var before := films.book.duplicate()
	await films.fetch()
	if menu == "gems" and films.book != before:
		windows.show_window("gems")


# The phone's own prices, fetched the first time the diamond shelf is seen.
func price_tags() -> void:
	if phone.here() and shop_counter.prices.is_empty():
		await shop_counter.open()
		if menu == "gems" and shop_counter.prices.size():
			windows.show_window("gems")


func paid(got: Dictionary) -> void:
	if got.get("code", "") == "OK":
		await act("load")
		fx.fly("u_gem", int(got.gems), get_viewport().get_visible_rect().size / 2, hud.spot("gems"), 0, hud.hit.bind("gems"))
		fx.play("coin")
	elif got.get("code", "") == "NO":
		say(tr2("Ingenting er betalt.", "Nothing was paid."))
	elif got.get("code", "") == "LATER":
		say(tr2("Kjøpet venter på godkjenning. Diamantene kommer av seg selv.", "The purchase is waiting for approval. The diamonds arrive by themselves."))
	elif got.get("code", "") == "USED":
		await act("load")
	elif got.get("code", "") != "SETUP":
		say(tr2("Kjøpet er trygt. Diamantene kommer når vi får kontakt igjen.", "Your purchase is safe. The diamonds arrive as soon as we are back online."))
	else:
		say(tr2("Butikken er ikke koblet til ennå. Ingenting er betalt.", "The shop is not connected yet. Nothing was paid."))


func social_note(verb: String, code: String) -> String:
	if code == "OK":
		return {"invite": tr2("Forespørselen er sendt!", "Request sent!"), "heart": tr2("Hjertet er på vei!", "Your heart is on its way!"), "gift": tr2("Gaven er sendt!", "Gift sent!"), "accept": tr2("Dere er venner!", "You are friends now!")}.get(verb, "")
	return {
		"LIMIT": tr2("Én gang om dagen til hver venn, og fem om dagen til sammen.", "Once a day to each friend, five a day in all."), "FULL": tr2("Vennen har mange gaver å pakke opp først.", "Your friend has many gifts to unwrap first."),
		"GOODS": tr2("Du har ikke nok på lageret.", "You don't have enough in storage."), "PRIVATE": tr2("Dere må være venner først.", "You need to be friends first.")
	}.get(code, tr2("Prøv igjen om litt.", "Please try again shortly."))


# Everyone comes running to the yard.
func whistle() -> void:
	menu = ""
	fx.play("whistle")
	glide_to(Vector3(0, .2, 4), 13)
	residents.call_home()
	work.blow()
	if s.has("event") and s.event.id == "escape":
		say(tr2("Hør! Noe rasler bak en busk.", "Listen! Something rustles behind a bush."))


func plan_open() -> void:
	planner.house = int(s.get("house", 1))
	planner.stars = village.stars
	planner.looks = village.looks
	planner.cleared = s.get("cleared")
	planner.open(s.ground, current_level(), s.built)


func dress_village() -> void:
	village.cleared = s.get("cleared")
	village.house = int(s.get("house", 1))
	village.bowls = s.get("bowls", {})
	village.feast = s.get("feast", "")
	village.looks = s.get("looks", {})
	var posts: Dictionary = s.get("farm", {}).get("posts", {})
	village.stars = {}
	for k: String in posts:
		village.stars[k] = int(posts[k].get("star", 1))
	village.improving = posts.keys().filter(func(k): return posts[k].has("up"))


func title_for(index: int) -> String:
	var story: Array = Stories.CASES[index % 40]
	var c := resident(index)
	if c.is_empty() and int(s.get("caseNo", -1)) == index:
		c = s
	if c.get("life", {}).get("name", "") != "":
		return c.life.name
	for page: Dictionary in s.get("album", []):
		if int(page.index) == index and page.get("name", "") != "":
			return page.name
	var custom: String = prefs.get_value(api.profile, str(index), "")
	return custom if custom != "" else Lang.at(story)


func show_story(step: int) -> void:
	var i := int(s.caseNo)
	var story: Array = Stories.CASES[i % 40]
	var pet_name := title_for(i)
	var feline: bool = story[2]
	var first: Array = Families.ALL[(i * 2) % 60]
	var second: Array = Families.ALL[(i * 2 + 1) % 60]
	var people := [Lang.at(first), Lang.at(second)]
	if i % 10 == 3:
		people = [tr2("Eier • Ida", "Owner • Ivy")]
	elif i % 10 == 9:
		people = [tr2("Varig omsorg", "Lasting care"), tr2("Minnebok", "Memory book")]
	var heading := pet_name
	var line := ""
	var choices := []
	var extra := []
	var remaining := int(s.get("until", 0)) - api.now()
	var placing := false
	if menu == "" and step >= 10 and step < 14 and needs_care(s):
		extra.append(["tend", tr2("Kort stell • gratis", "Quick care • free")])
	match menu:
		"notes":
			var c := resident(chosen)
			heading = title_for(chosen)
			line = need_text(c)
			var known := PackedStringArray()
			for clue in c.get("clues", []):
				if clue.has("card"):
					known.append(Lang.at(Clues.ALL[int(clue.card)]))
			if !known.is_empty():
				line += "\n" + "   •   ".join(known)
			choices = [["close", tr2("Tilbake", "Back")]]
		"edit":
			var key: String = planner.held
			var code: String = planner.state.code
			heading = ""
			line = (
				tr2("Dra et hus eller en ting dit du vil. Dra i bakken for å se deg rundt.", "Drag a building or item to move it. Drag the ground to look around.")
				if key == ""
				else tr2("Dra den dit du vil ha den.", "Drag it to where you want it.")
			)
			if !planner.fresh.is_empty():
				line = tr2("Dra den dit du vil ha den, og trykk på haken.", "Drag it to where you want it, then tap the check.")
			if code != "":
				line = plan_problem(code)
			if key != "":
				line = name_of(key) + "   •   " + line
			if !planner.fresh.is_empty():
				choices = [["rotate", "↻"]]
				extra = [["confirm", tr2("✓ Sett den her", "✓ Place it here")]] if code == "" else []
				extra.append(["close", tr2("Avbryt", "Cancel")])
				heading = ""
				placing = true
			else:
				choices = [["add", tr2("+ Ny ting", "+ Add item")]]
			if key != "" and !placing:
				choices.append_array([["rotate", "↻"]])
				if key.begins_with("d"):
					choices.append_array([["another", tr2("Én til", "Another")], ["store", tr2("Til boden", "Store")]])
				choices.append(["done", tr2("Slipp", "Drop")])
			if !planner.undo.is_empty() and !placing:
				extra.append(["undo", tr2("Angre", "Undo")])
			if !planner.redo.is_empty() and !placing:
				extra.append(["redo", tr2("Gjør om", "Redo")])
			if code == "" and !placing:
				extra.append(["save", tr2("Lagre", "Save")])
			if !placing:
				extra.append(["close", tr2("Avbryt", "Cancel")])
		"peek":
			heading = title_for(1)
			line = tr2(
				"Kofferten lukter fortsatt kjent. Vi lar ham hvile mens du hjelper Tiril.",
				"The suitcase still smells familiar. We'll let him rest while you help Tilly."
			)
			choices = [["close", tr2("Tilbake", "Back")]]
		"practice":
			heading = activity.prompt()
			last_phase = activity.phase()
			line = activity.hint + "  •  %d / 3" % activity.score
			if !activity.done:
				var names := activity.names()
				for idx in names.size():
					choices.append(["pick" + str(idx), names[idx]])
				choices.append(["pick3", tr2("Hjelp", "Assist")])
			if offering >= 0:
				if activity.done:
					choices.append(["offer:%d" % offering, tr2("Fullfør oppdraget", "Finish task")])
				choices.append(["tasks", tr2("Tilbake", "Back")])
			elif s.step == 10 and !s.get("plan", false) and !offline:
				if activity.done:
					choices.append(["play", tr2("Lagre sporet", "Save the clue")])
				choices.append(["close", tr2("Tilbake", "Back")])
			else:
				choices.append(["games", tr2("Avslutt", "Exit")])
		"games":
			heading = tr2("Lek uten tidspress", "Free play")
			choices = [
				["game0", tr2("Snusesøk", "Scent hunt")],
				["game1", tr2("Fjær", "Feather")],
				["game2", tr2("Foto", "Photo")],
				["game3", tr2("Løype", "Trail")],
				["close", tr2("Tilbake", "Back")]
			]
		"club":
			heading = (
				tr2("Frivilliglaget", "Volunteer crew")
				+ "   •   %d / %d" % [board.total, board.goal]
			)
			if !board.joined:
				line = tr2(
					"Bli med anonymt. Ti felles øvingssaker per uke. Ingen kjøpsfordeler.",
					"Join anonymously. Ten shared practice cases a week. No paid advantages."
				)
				if board.count < 20:
					choices.append(["join", tr2("Bli med", "Join")])
			else:
				heading += "   •   " + tr2("Plass ", "Rank ") + str(board.rank)
				if board.turn < 10:
					var card: Array = Training.CARDS[int(board.turn)]
					line = "%d / 10     " % (board.turn + 1) + Lang.at(card)
					choices = [["answer0", Lang.at(card, 2)], ["answer1", Lang.at(card, 4)]]
				else:
					line = tr2("Takk for innsatsen denne uka!", "Thank you for helping this week!")
				extra = [["leaveclub", tr2("Forlat laget", "Leave crew")], ["show", "↻"]]
				line += "    •    %d / 1000" % board.score
			choices.append(["close", tr2("Tilbake", "Back")])
		"visit":
			heading = tr2("Hjemme hos %s", "Visiting %s") % windows.social.call_of(peer)
			line = tr2("Nivå %d  •  %d dyr bor her", "Level %d  •  %d animals live here") % [int(snapshot.level), snapshot.get("pets", []).size()]
			choices = [
				["heart", tr2("Legg igjen et hjerte", "Leave a heart")],
				["close", tr2("Hjem", "Home")]
			]
		"skip?":
			heading = tr2("Fullfør med hjelp?", "Finish with help?")
			line = tr2(
				"Ada ordner et trygt hjem og samme oppgjør.",
				"Ada will find a safe home with the same rewards."
			)
			choices = [["skip", tr2("Fullfør", "Finish")], ["close", tr2("Tilbake", "Back")]]
		"book":
			heading = pet_name + "   •   " + age_text(s) + "   •   " + breed_of(i)
			line = need_text(s)
			var details := PackedStringArray()
			for clue in s.clues:
				if clue.has("card"):
					details.append(Lang.at(Clues.ALL[int(clue.card)]))
			if !details.is_empty():
				line += "\n" + "   •   ".join(details)
			var edit := LineEdit.new()
			edit.placeholder_text = tr2("Privat kallenavn", "Private nickname")
			edit.text = prefs.get_value(api.profile, str(i), "")
			edit.max_length = 14
			edit.custom_minimum_size = Vector2(290, 50)
			Look.field(edit)
			edit.add_theme_font_size_override("font_size", 22)
			row().add_child(edit)
			edit.text_changed.connect(
				func(t: String): prefs.set_value(api.profile, str(i), t.strip_edges())
			)
			choices = [["close", tr2("Lagre", "Save")]]
		"album":
			var page: Dictionary = s.album[page_index]
			var idx := int(page.index)
			var src: Array = Stories.CASES[idx % 40]
			heading = title_for(idx) + "  •  %d / %d" % [page_index + 1, s.album.size()]
			if page.has("familyIndex") and idx % 10 != 3 and page.get("kind", "") != "memory":
				heading += "  •  " + Lang.at(Families.ALL[int(page.familyIndex)])
			if page.get("kind", "") == "memory":
				line = memory_text(page)
			elif api.now() >= page.send:
				line = letter(idx) + " " + rest_clue(page.care)
				if idx == 0 and page.care == "nest":
					line = tr2(
						"Teppet ligger i en lun krok ved sofaen.",
						"Her blanket is in a cozy nook beside the sofa."
					)
				if !page.read:
					choices.append(["read:" + str(page_index), tr2("Les brev", "Read letter")])
				if api.now() >= page.later:
					line += (
						" "
						+ tr2(
							"En uke senere er favorittplassen den samme.",
							"A week later, the favorite spot is still the same."
						)
					)
			else:
				line = tr2("Vi sender et kort i morgen.", "We'll send you a card tomorrow.")
			choices.append_array(
				[["prev", "‹"], ["forward", "›"], ["close", tr2("Havn", "Harbor")]]
			)
		_:
			match step:
				0:
					heading = (
						tr2("Noe rører seg bak kassen", "A rustle behind the crate")
						if !i
						else pet_name
					)
					line = (
						tr2(
							"En våt liten hund titter frem. Hvordan vil du hilse?",
							"A soaked little puppy peeks out. How will you say hello?"
						)
						if !i
						else Lang.at(story, 3)
					)
					choices = [
						["sit", tr2("Sett deg ned", "Sit down")],
						["rug", tr2("Legg ut et teppe", "Lay out a blanket")]
					]
				1:
					line = (
						tr2(
							"En pote lander forsiktig på teppet.", "One paw settles on the blanket."
						)
						if s.choice == "rug"
						else tr2(
							"Da du setter deg, kommer snuten nærmere.",
							"As you sit down, a little nose draws closer."
						)
					)
					choices = [
						[
							"blanket",
							(
								tr2("Tørt teppe i buret", "Line the carrier")
								if !i
								else Lang.at(story, 5)
							)
						]
					]
				2:
					heading = tr2("Veterinær Ada", "Dr. Ada")
					line = tr2(
						"Første spor • Mykt underlag. Nå undersøker vi hvem som savner vennen vår.",
						"First clue • Soft bedding. Let's check who's missing our friend."
					)
					if i > 0:
						line = (
							tr2("Første spor • ", "First clue • ")
							+ Lang.at(Clues.ALL[i % 40])
							+ ". "
							+ tr2("Ada går gjennom historien.", "Ada reviews the case.")
						)
					choices = [["id", tr2("Sjekk ID", "Check ID")]]
				3:
					line = tr2(
						"Senere • Eierstatus er avklart. Ada sjekker potene.",
						"Later • Ownership is settled. Ada checks the paws."
					)
					choices = [["exam", tr2("Se på potene", "Inspect paws")]]
				4:
					line = tr2(
						"Våte poter og skitten pels. Ada legger en plan for stell.",
						"Wet paws and muddy fur. Ada prepares a care plan."
					)
					if i > 0:
						line = tr2(
							"Ada følger opp og tilpasser stellet.",
							"Ada will follow up with a personal care plan."
						)
					if i % 10 == 4:
						line = tr2(
							"Etter opptrening godkjenner Ada en kort tur.",
							"After rehab, Ada clears a short walk."
						)
					choices = [["vet", tr2("Fullfør undersøkelse", "Complete exam")]]
				5:
					line = tr2(
						"Dra over pelsen med håndkleet, eller få hjelp av Ada.",
						"Swipe a towel over the fur, or ask Ada for help."
					)
					choices = [["dry", tr2("Hjelp meg", "Help me")]]
				6:
					line = tr2(
						"Ren og tørr. Sett frem mat og vann.",
						"Clean and dry. Set out food and water."
					)
					choices = [
						["bowl", tr2("Skål i rolig krok", "Quiet corner")],
						["meal", tr2("Små porsjoner", "Small portions")]
					]
				7:
					line = tr2(
						"En lang gjesp. Hvor skal vi legge teppet?",
						"A long yawn. Where should the blanket go?"
					)
					choices = [
						["bed", tr2("Ved vinduet", "By the window")],
						["nest", tr2("I en lun krok", "In a cozy nook")]
					]
				8:
					line = rest_clue(s.care)
					choices = [
						[
							"corner",
							(
								tr2("Bygg lekekrok • gratis", "Build play corner • free")
								if !i
								else tr2("Åpne lekekroken", "Open play corner")
							)
						]
					]
				9:
					line = (
						tr2(
							"Personalet har tatt imot Birk. Han sover i en gammel koffert.",
							"The team welcomed Basil. He's asleep in an old suitcase."
						)
						if !i
						else tr2("Lekekroken er klar.", "The play corner is ready.")
					)
					if remaining > 0 and i:
						line = tr2(
							"%s finner seg til rette og trenger litt ro. Klar for lek om %s. Hvert ønske du oppfyller gjør ventetiden kortere.",
							"%s is settling in and needs some quiet. Ready to play in %s. Every wish you fulfil makes the wait shorter."
						) % [pet_name, Look.clock(remaining, en)]
						choices = [
							["harbor", tr2("La %s hvile", "Let %s rest") % pet_name],
							["book", tr2("Les journal", "Read notes")]
						]
					elif remaining > 0:
						line += "  %d s" % remaining
						choices = [
							["peek", tr2("Se til Birk", "Check on Basil")],
							["book", tr2("Les journal", "Read notes")]
						]
					else:
						choices = [["ready", tr2("Se innom", "Visit")]]
				10:
					if s.get("plan", false):
						line = (
							tr2(
								"Ingen treff ennå. Ada passer på. Neste besøk om %d min.",
								"No match yet. Ada is here. Next visit in %d min."
							)
							% maxi(0, ceili((s.next - api.now()) / 60.0))
						)
						choices = [
							["play", tr2("Se etter besøk", "Check visits")],
							["games", tr2("Lek", "Play")]
						]
					else:
						line = tr2(
							"Et øre vipper. Den stille leken vekker nysgjerrighet.",
							"An ear twitches. The quiet game catches attention."
						)
						choices = [
							[
								"play" if rehearsal else "game1" if feline else "game0",
								(
									tr2("Følg fjæren", "Follow the feather")
									if feline
									else tr2("Start snuselek", "Play scent games")
								)
							]
						]
				11:
					line = tr2(
						"Tredje spor • Rolig lek. Hvem har tid til en stille start på dagen?",
						"Third clue • Quiet games. Who has time for a slow morning?"
					)
					if i > 0:
						line = (
							Lang.at(Clues.ALL[42 + i % 8])
							+ ". "
							+ tr2(
								"Kan dere tilrettelegge for det?",
								"Could you make room for that at home?"
							)
						)
					if i % 10 == 3:
						line = tr2(
							"Eieren er funnet. Ada sjekker kjennetegnene.",
							"Owner located. Ada checks identifying marks."
						)
					if i % 10 in [2, 7]:
						line = tr2(
							"Begge må flytte sammen. Hvem har plass?",
							"Both must move together. Who has room?"
						)
					choices = [
						[
							"ask",
							(
								tr2("Spør om hverdagen", "Ask about routines")
								if i % 10 != 3
								else tr2("Bekreft ID", "Confirm ID")
							)
						]
					]
				12:
					line = Lang.at(first, 2) + "     /     " + Lang.at(second, 2)
					if s.care == "nest":
						line += (
							"\n"
							+ tr2(
								"Begge kan tilby en skjermet seng.",
								"Both can provide a sheltered bed."
							)
						)
					else:
						line += (
							"\n"
							+ tr2("Begge har plass ved vinduet.", "Both have space by the window.")
						)
					choices = [["left", people[0] + " • 90"]]
					if people.size() > 1:
						choices.append(["right", people[1] + " • 84"])
						if i % 10 == 8:
							line = tr2("Varig fosterhjem   •   ", "Long-term foster   •   ") + line
						elif i % 10 == 9:
							choices = [["left", people[0]], ["right", people[1]]]
							line = tr2(
								"Ada og en fosterfamilie kan gi varig omsorg.\nDu kan også avslutte historien stille, med en minnebok.",
								"Ada and a foster family can give lasting care.\nYou can also end the story quietly, with a memory book."
							)
					else:
						line = tr2(
							"Ada har bekreftet identiteten til eieren.",
							"Ada has confirmed the owner's identity."
						)
				13:
					line = (
						pet_name
						+ "  →  "
						+ people[int(s.home)]
						+ "  •  "
						+ tr2("Teppet blir med.", "The blanket goes along.")
					)
					if i % 10 == 9 and int(s.home) == 1:
						line = tr2(
							"Minneboken samler sporene dere fant sammen. Ingen belønning.",
							"The memory book keeps the clues you found together. No reward."
						)
					if rehearsal:
						line = tr2(
							"Øvelse • ingen formidling eller belønning lagres.",
							"Practice • placements and rewards are disabled."
						)
					choices = [
						["confirm", tr2("Vink farvel", "Wave goodbye")],
						["back", tr2("Vent litt", "Wait")]
					]
				14:
					var last: Dictionary = s.album.back()
					heading = (
						tr2("Nytt hjem", "A new home")
						+ "   •   +%d − %d   •   100 XP" % [last.money, last.paid]
					)
					line = (
						letter(i)
						if !i
						else tr2(
							"Et postkort kommer om ett døgn.", "A postcard will arrive in a day."
						)
					)
					if i % 10 == 3:
						heading = (
							tr2("Gjenforent", "Reunited")
							+ "   •   +%d − %d   •   100 XP" % [last.money, last.paid]
						)
					if i == 0 and last.care == "nest":
						line = tr2(
							"Teppet ligger i en lun krok ved sofaen. Hun sover der hver kveld.",
							"Her blanket is in a cozy nook beside the sofa. She sleeps there each evening."
						)
					match last.get("kind", "home"):
						"foster":
							heading = heading.replace(tr2("Nytt hjem", "A new home"), tr2("Varig fosterhjem", "Foster home"))
						"comfort":
							heading = heading.replace(tr2("Nytt hjem", "A new home"), tr2("Varig omsorg", "Lasting care"))
						"memory":
							heading = pet_name
							line = memory_text(last)
					choices = [["post", tr2("Til havna", "To the harbor")]]
	if heading != "":
		plank.visible = true
		plank.get_child(0).text = heading
	if line != "":
		label(panel, line, 20)
	if menu == "" and room.visible and !care.tools().is_empty():
		choices = []
		care.fill(row())
		if i < 2 and step in [2, 3]:
			label(panel, care.hint(), 17)
	for items in [choices, extra]:
		if items.is_empty():
			continue
		var r := row()
		for item in items:
			var color: Color = SUN if item == items[0] else SEA
			if menu == "edit":
				# While decorating the colour says what a button does, not which comes first.
				color = {"save": Look.GREEN, "confirm": Look.GREEN, "add": SUN, "close": MILK}.get(item[0], SEA)
			button(r, item[1], item[0], color)
	last_second = api.now()


func rest_clue(c: String) -> String:
	return (
		tr2(
			"Andre spor • Sovner med utsikt mot sjøen.",
			"Second clue • Falls asleep watching the sea."
		)
		if c == "bed"
		else tr2("Andre spor • Sover best i ly.", "Second clue • Sleeps best tucked away.")
	)


# Those who came by boat have a letter of their own. The ones born here are remembered from the nursery.
func letter(index: int) -> String:
	if index < 100000:
		return Lang.at(Stories.CASES[index % 40], 7)
	return Lang.at(HOME_LETTERS[int(index / 10.0) % HOME_LETTERS.size()])


func task_of(id: int) -> Dictionary:
	for e: Dictionary in Buildings.ALL[id - 1].effects:
		if e.type == "activity":
			return e
	return {}


func memory_text(page: Dictionary) -> String:
	var kept := PackedStringArray()
	for clue in page.clues:
		if clue.has("card"):
			kept.append(Lang.at(Clues.ALL[int(clue.card)]))
	return tr2("Dette husker vi: ", "What we remember: ") + ", ".join(kept)


func next_case() -> int:
	return int(s.get("seq", int(s.caseNo) + 1))


func resident(id: int) -> Dictionary:
	for c: Dictionary in s.get("residents", []):
		if int(c.caseNo) == id:
			return c
	return {}


func breed_of(index: int) -> String:
	return Appearance.label(index, Stories.CASES[index % 40][2], classic_pet(index))


# The small round picture of the breed.
func portrait(index: int) -> String:
	return "pet_" + Appearance.breed(index, feline(index), false, classic_pet(index)).id


func age_text(c: Dictionary) -> String:
	var months := int(c.get("age", {}).get("months", 7))
	if c.has("born") and months < 4:
		return tr2("%d uker", "%d weeks") % int(c.age.weeks)
	if months < 12:
		return ("" if c.has("born") else tr2("ca. ", "about ")) + str(months) + tr2(" måneder", " months")
	if months % 12 == 0:
		return Lang.fit(tr2("ca. %d år", "about %d yr") % int(months / 12.0))
	return Lang.fit(tr2("ca. %d år og %d mnd.", "about %d yr %d mo") % [int(months / 12.0), months % 12])


func need_text(c: Dictionary) -> String:
	return (
		tr2(
			"Helse %d    Mat %d    Hygiene %d    Trygghet %d    Hvile %d    Aktivitet %d",
			"Health %d    Food %d    Hygiene %d    Trust %d    Rest %d    Activity %d"
		)
		% c.needs
	)


# Matches the server's free basic care after the first care plan.
func needs_care(c: Dictionary) -> bool:
	var due := [1, 2, 4]
	if c.get("plan", false):
		due.append(5)
	return due.any(func(k): return float(c.needs[k]) < 70)


# A calm marker for something to do, never a warning about suffering.
func waiting(c: Dictionary) -> bool:
	return !(int(c.step) == 10 and c.get("plan", false) and int(c.next) > api.now()) and !settling(c)


# New friends rest for a while before the first game.
func settling(c: Dictionary) -> bool:
	return int(c.step) == 9 and int(c.get("until", 0)) > api.now()


func mood(c: Dictionary) -> String:
	if float(c.needs[3]) < 60:
		return tr2(
			"Holder litt avstand. Sett deg rolig ned.", "Keeping some distance. Sit down quietly."
		)
	if float(c.needs[4]) < 60:
		return tr2("Søker en stille krok å hvile i.", "Looking for a quiet place to rest.")
	if float(c.needs[5]) < 60:
		return tr2("Nysgjerrig og klar for en rolig lek.", "Curious and ready for a gentle game.")
	return tr2("Avslappet kropp og nysgjerrig blikk.", "Relaxed body and a curious look.")


func next_step(c: Dictionary) -> String:
	var at := int(c.step)
	if at == 10 and !waiting(c):
		return (
			tr2("Neste besøk om %d min.", "Next visit in %d min.")
			% maxi(1, ceili((int(c.next) - api.now()) / 60.0))
		)
	if settling(c):
		return tr2("Bor her og blir kjent. Klar for en familie om %s, før det hvis du oppfyller ønsker.", "Living here and settling in. Ready for a family in %s, sooner if you grant wishes.") % Look.clock(int(c.until) - api.now(), en)
	if at < 2:
		return tr2("Neste: la vennen vår komme frem", "Next: let our friend come closer")
	if at < 5:
		return tr2("Neste: time hos Ada", "Next: see Dr. Ada")
	if at < 8:
		return tr2("Neste: stell, mat og hvile", "Next: grooming, food and rest")
	if at < 11:
		return tr2("Neste: rolig lek", "Next: a quiet game")
	return tr2("Neste: møt familiene", "Next: meet the families")


func classic_pet(index: int) -> bool:
	return index < int(s.get("breedFrom", 2147483647))


func ground_of(from: Dictionary) -> Dictionary:
	return from.ground if from.get("ground") else Ground.start(1)


# How many of an item wait in the shed, also when nothing is being arranged.
func stored(kind: String) -> int:
	return in_storage(kind) if planner.active else int(s.get("items", {}).get(kind, 0)) - Ground.placed(ground_of(s), kind)


func in_storage(kind: String) -> int:
	return int(s.get("items", {}).get(kind, 0)) - Ground.placed(planner.plan, kind)


func name_of(key: String) -> String:
	if key.begins_with("d"):
		return Lang.of(Ground.Data.CATALOG[planner.plan.decor[int(key.substr(1))][0]])
	if key.begins_with("f"):
		return tr2("Dyrkingsbed", "Garden bed")
	if key == "w_orders":
		return tr2("Pakketavla", "Parcel board")
	if key == "w_barn":
		return tr2("Forrådet", "The storehouse")
	if key.begins_with("w_dish"):
		return tr2("Fellesskål", "Shared bowl")
	if key.begins_with("w_tank"):
		return tr2("Vannfontene", "Water fountain")
	if key == "h0":
		return Lang.of(Life.Data.HOUSE[int(s.get("house", 1)) - 1])
	if key.begins_with("w_"):
		return Farm.title(key.substr(2))
	if key.begins_with("h"):
		return [
			tr2("Mottaket", "Reception"), tr2("Hundehuset", "Dog house"), tr2("Kattehuset", "Cat house"),
			tr2("Lekestua", "Playhouse")
		][int(key.substr(1))]
	return Lang.of(Levels.ALL[int(key) - 1])


func plan_problem(code: String) -> String:
	match code:
		"LAND":
			return tr2("Her er det vei, vann eller et område som ikke er åpnet.", "This is a road, water or an area that is not open yet.")
		"OVERLAP":
			return tr2("To ting står oppå hverandre.", "Two things are on top of each other.")
		"DOOR":
			return tr2("En dør er sperret. La det være fri vei fra brygga.", "A door is blocked. Keep a clear way from the pier.")
		"STOCK", "LAYOUT", "SHAPE":
			return tr2("Planen passer ikke lenger. Åpne den på nytt.", "The plan no longer matches. Please open it again.")
		"FUNDS":
			return tr2("Du trenger flere mynter. Hjelp et dyr eller gjør et timeoppdrag.", "You need more coins. Help an animal or do an hourly task.")
		"LIMIT":
			return tr2("Boden er full.", "The storage shed is full.")
	return ""


# The same short, friendly words wherever something is missing.
func problem(code: String) -> String:
	match code:
		"STORAGE":
			return tr2("Forrådet er fullt. Send en pakke, selg litt eller gjør det større.", "The storehouse is full. Send a parcel, sell something or make it bigger.")
		"GOODS":
			return tr2("Du mangler noen varer.", "Some goods are missing.")
		"QUEUE":
			return tr2("Alle plassene i køen er i bruk.", "Every place in the queue is taken.")
		"WAIT":
			return tr2("Ikke helt klart ennå.", "Not quite ready yet.")
		"LOCKED":
			return tr2("Dette åpnes på et høyere nivå.", "This opens at a higher level.")
		"SEASON":
			return tr2("Dette selges bare mens høytiden varer.", "This is only sold while the holiday lasts.")
		"PRICE":
			return tr2("Du trenger flere diamanter.", "You need more diamonds.")
		"FUNDS":
			return tr2("Du trenger flere mynter. Send en pakke!", "You need more coins. Send a parcel!")
		"BUSY":
			return tr2("Her vokser det allerede noe.", "Something is already growing here.")
		"TASK":
			return tr2("Oppdraget er ikke ferdig ennå.", "This task is not finished yet.")
		"ITEM":
			return tr2("Den finnes ikke her.", "That is not available here.")
		"FULLUP":
			return tr2("God og mett! Prøv igjen litt senere.", "Full and happy! Try again a little later.")
		"TASTE":
			return tr2("Dette passer ikke for dette dyret.", "This is not made for this animal.")
		"TREATS":
			return tr2("Tre godbiter om dagen er nok, sier Ada.", "Three treats a day is enough, says Ada.")
		"NOBODY":
			return tr2("Ingen venter på brygga akkurat nå.", "Nobody is waiting on the pier right now.")
		"AWAY":
			return tr2("Bilen er allerede ute på tur.", "The van is already out on a trip.")
		"AWAKE":
			return tr2("Allerede våken.", "Already awake.")
		"SHIFT":
			return tr2("Fri til i morgen.", "Off until tomorrow.")
		"NESTS":
			return tr2("Alle redene er i bruk.", "Every nest is in use.")
		"MATCH":
			return tr2("De to passer ikke sammen.", "These two are not a match.")
		"YOUNG", "OLD", "NESTING", "RESTING", "PAIR", "OWNER", "KIN", "ADVICE", "CRIBS":
			windows.nursery.game = self
			return windows.nursery.reason(code)
		"CLEAN":
			return tr2("Allerede ren og fin.", "Already clean and neat.")
		"TIRED":
			return tr2("Trenger en pause først.", "Needs a rest first.")
		"NAME":
			return tr2("Bruk opptil 14 bokstaver.", "Use up to 14 letters.")
		"OWNED":
			return tr2("Den har du allerede.", "You already have this.")
		"CREW":
			return tr2("Alle hjelperne er opptatt. Bli ferdig med noe, eller få en hjelper til.", "All helpers are busy. Finish something or hire another one.")
		"HOUSE":
			return tr2("Oppgrader hovedhuset først.", "Upgrade the main house first.")
		"CARE":
			return tr2("Litt stell først, så er alle klare for en familie.", "A little care first, then everyone is ready for a family.")
		"MAIL":
			return tr2("Den er allerede åpnet.", "That is already opened.")
		"FULL":
			return tr2("Alle plasser er i bruk. Finn et hjem, eller bygg et rom til.", "Every place is in use. Find a home or build another room.")
	return plan_problem(code)


# The village has its own light; the animals keep the light they were painted for.
func set_light(outside: bool) -> void:
	var env := camera.environment
	env.background_color = Color("2f7f93") if outside else Color("8fb6c9") if int(s.get("step", 2)) < 2 else Color("b5e0f2")
	var air: Dictionary = village.Nature.of(village.nature)
	env.ambient_light_color = Color(air.sky) if outside else Color("fff0e2")
	env.ambient_light_energy = air.fill if outside else .48
	suns[0].rotation_degrees = village.Kit.SUN if outside else Vector3(-42, -36, 0)
	suns[0].light_color = Color(air.sun) if outside else Color.WHITE
	suns[0].light_energy = air.power if outside else .74
	suns[1].light_energy = .35 if outside else 1.05
	suns[1].light_cull_mask = 1 if outside else 0xFFFFF
	suns[0].directional_shadow_max_distance = 26 * maxf(1, zoom / 12) + zoom if outside else 20.0


# Keep buttons clear of a camera cutout, round corners and the home bar.
func fit_screen() -> void:
	if OS.has_feature("mobile"):
		keep_clear(Rect2(DisplayServer.get_display_safe_area()), Vector2(DisplayServer.window_get_size()))


func keep_clear(safe: Rect2, screen: Vector2) -> void:
	if screen.x < 1 or screen.y < 1 or !safe.has_area():
		return
	var view := get_viewport().get_visible_rect().size
	var ratio := view / screen
	var left := maxf(56, safe.position.x * ratio.x + 14)
	var right := maxf(56, view.x - safe.end.x * ratio.x + 14)
	var above := maxf(20, safe.position.y * ratio.y + 8)
	top.offset_left = left
	top.offset_right = -right
	top.offset_top = above
	side.position = Vector2(left, above + 122)
	card.offset_bottom = -maxf(26, view.y - safe.end.y * ratio.y + 6)
	edge = Rect2(
		maxf(0, safe.position.x * ratio.x), maxf(0, safe.position.y * ratio.y), maxf(0, view.x - safe.end.x * ratio.x),
		maxf(0, view.y - safe.end.y * ratio.y)
	)
	hud.edge = edge
	hud.layout()


func purpose(id: int) -> String:
	return Lang.of(Buildings.ALL[id - 1])


func current_level() -> int:
	return Life.level_of(int(s.xp))


func set_view() -> void:
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.v_offset = 0
	camera.near = .05
	camera.far = 4000
	# Step back as the view widens, so nothing near the camera is cut away.
	camera.position = focus + Vector3(11, 14, 18) * maxf(1, zoom / 12)
	camera.look_at(focus)
	camera.size = zoom
	village.zoomed(zoom)
	residents.zoomed(zoom)


func _input(e: InputEvent) -> void:
	# Release over a HUD button must still end the drag.
	if menu == "edit" and planner.moving and e is InputEventMouseButton and !e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		plan_input(e)
		get_viewport().set_input_as_handled()
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			fingers[e.index] = e.position
		else:
			fingers.erase(e.index)
	if e is InputEventScreenDrag:
		var before: Vector2 = fingers.get(e.index, e.position)
		fingers[e.index] = e.position
		if fingers.size() == 2 and menu in ["", "edit"]:
			press_time = -1.0
			var other: Vector2 = fingers.values()[0 if fingers.keys()[1] == e.index else 1]
			var scale_ratio := before.distance_to(other) / maxf(1, e.position.distance_to(other))
			if village.visible:
				zoom = clampf(zoom * scale_ratio, 6, 80)
				set_view()
			else:
				room.near = clampf(room.near * scale_ratio, .7, 1.2)
			get_viewport().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if menu == "edit":
		plan_input(e)
	if s.is_empty() or menu != "" and !(menu == "edit" and !planner.moving):
		return
	if village.visible:
		if menu == "" and e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				tap = e.position
				press_time = 0.0
				if glide:
					glide.kill()
			else:
				press_time = -1.0
				if tap.distance_to(e.position) < 14:
					touch_world(e.position)
					return
		if e is InputEventScreenDrag or (e is InputEventMouseMotion and e.button_mask):
			if tap.distance_to(e.position) > 14:
				press_time = -1.0
			focus -= (
				(camera.basis.x * e.relative.x + Vector3(-.52, 0, -.85) * (-e.relative.y))
				* zoom
				/ 640
			)
			focus = focus.clamp(Vector3(-53, 0, -59), Vector3(33, .2, 9))
		if e is InputEventMagnifyGesture:
			zoom = clampf(zoom / e.factor, 6, 80)
		if e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom = maxf(6, zoom / 1.08)
			if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom = minf(80, zoom * 1.08)
		set_view()
		return
	if !care.held.is_empty():
		return
	if e is InputEventMouseMotion and e.button_mask and room.view != "rest":
		actor.rotation.y = clampf(actor.rotation.y + e.relative.x * .007, -1.4, 1.6)
	if e is InputEventMagnifyGesture:
		room.near = clampf(room.near / e.factor, .7, 1.2)


# Tap picks a thing up, dragging it moves it cell by cell, dragging the ground moves the view.
func plan_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			tap = e.position
			planner.moving = false
			var picked: String = village.grab(camera, e.position)
			# A red preview can overlap another model. Keep the current object within reach.
			if planner.held != "" and Ground.box(Ground.info(planner.plan, planner.held)).has_point(planner.finger(camera, tap)):
				picked = planner.held
			if picked != "" and !picked.begins_with("wild:") and (planner.fresh.is_empty() or picked == planner.held):
				if picked != planner.held:
					planner.take(picked)
					draw_ui()
				planner.moving = true
				planner.drag_changed = false
				drag_at = Vector2.INF
				planner.grip = planner.here() - planner.finger(camera, e.position)
		else:
			var still := tap.distance_to(e.position) < 14
			if planner.moving:
				planner.moving = false
				if planner.drag_changed and planner.undo.size() and planner.undo.back() == planner.plan:
					planner.undo.pop_back()
				planner.refresh()
			elif still:
				var picked: String = village.grab(camera, e.position)
				if planner.fresh.is_empty() and !picked.begins_with("wild:"):
					planner.take(picked)
			else:
				return
			draw_ui()
	elif planner.moving and (e is InputEventMouseMotion or e is InputEventScreenDrag):
		drag_at = e.position
		planner.move_to(planner.finger(camera, e.position) + planner.grip)
		village.ground = planner.plan


# Pan while a dragged item is held near the edge. Keep its original grip as the ground moves.
func pan_draft(dt: float) -> void:
	if drag_at == Vector2.INF or fingers.size() > 1:
		return
	var view := get_viewport().get_visible_rect().size
	var margin := Vector2(62, 62)
	var push := (drag_at - drag_at.clamp(margin, view - margin)).limit_length(62) / 62
	if push.is_zero_approx():
		return
	var shift := camera.basis.x * push.x + Vector3(.52, 0, .85) * push.y
	focus = (focus + shift * dt * zoom * .8).clamp(Vector3(-53, 0, -59), Vector3(33, .2, 9))
	set_view()
	planner.move_to(planner.finger(camera, drag_at) + planner.grip)


func _process(dt: float) -> void:
	if !actor or s.is_empty():
		return
	if menu == "edit" and planner.moving:
		pan_draft(dt)
	if room.visible:
		room.aim(camera, dt)
	if menu == "practice" and activity.game in [1, 2] and last_phase != activity.phase():
		draw_ui()
	if (
		s.step == 9 and menu == ""
		and api.now() != last_second
	):
		draw_ui()
	elapsed += dt
	if plank.visible:
		plank.reset_size()
		plank.position = card.position + Vector2((card.size.x - plank.size.x) / 2, -23)
	daily(dt)


func rehearse(action: String) -> void:
	var idx := int(s.get("step", 0))
	if action == "practice":
		rehearsal = true
		s = Practice.FRAMES[0].duplicate(true)
		menu = ""
		offline = false
	elif action == "leave" or idx == 13 and action == "confirm":
		rehearsal = false
		s = api.cached()
		menu = ""
		offline = true
		error_text = tr2(
			"Øvelsen er avsluttet. Koble til for å spille.", "Practice ended. Connect to play."
		)
	elif action == "back" and idx == 13:
		s.step = 12
	elif action in Practice.ACTIONS[idx]:
		var previous := s
		s = Practice.FRAMES[idx + 1].duplicate(true)
		s.choice = action if idx == 0 else previous.choice
		if idx >= 7:
			s.care = action if idx == 7 else previous.care
		if idx == 12:
			s.home = int(action == "right")
	draw_ui()


# ------------------------------------------------------------------------------- the daily work
func say(text: String) -> void:
	fx.say(text)


# Taps on the map: animals first, then bubbles, then whatever stands there.
func touch_world(at: Vector2) -> void:
	if menu != "" or !village.visible or busy:
		return
	var bubble: String = marks.pick(at)
	if bubble != "":
		route(bubble)
		return
	if zoom < 30 and work.is_me(camera, at):
		act("me")
		return
	if zoom < 30 and work.helper_at(camera, at) >= 0:
		act("goto:shop:crew")
		return
	var hit: int = residents.pick(camera, at) if zoom < 30 else -1
	if hit <= -2:
		act("nursery")
		return
	if hit >= 0:
		act("pet:" + str(hit))
		return
	var key: String = village.grab(camera, at)
	if key == "":
		var lot: int = village.pick(camera, at, clampf(620 / zoom, 22, 54))
		key = str(lot) if lot >= 0 else ""
	if key != "":
		route(key)


func route(key: String) -> void:
	var f: Dictionary = s.get("farm", {})
	if key.begins_with("pet:"):
		act(key)
	elif key.begins_with("guest:"):
		trays.open(key)
	elif key.begins_with("task:"):
		for o: Dictionary in s.get("offers", []):
			if int(o.id) == int(key.get_slice(":", 1)):
				act("task:%d" % int(o.hour))
				return
	elif key.begins_with("catch:"):
		if s.has("event") and !sending:
			var i := int(key.get_slice(":", 1))
			var at: Vector2 = camera.unproject_position(work.sights[i].at + Vector3(0, .6, 0))
			fx.burst(at, Look.GOLD, 14)
			fx.play("caw" if s.event.id == "crows" else "whistle" if s.event.id == "escape" else "leaf")
			work.caught(i)
			marks.gather()
			work_on("event:%d" % int(s.event.no), at)
	elif key == "event":
		act("event")
	elif key == "nest":
		act("nursery")
	elif key == "dig" and s.has("find"):
		var spot: Vector3 = residents.find(int(s.find.who))
		var from: Vector2 = camera.unproject_position(spot if spot != Vector3.INF else focus)
		fx.burst(from, Look.GOLD, 18)
		fx.play("gift")
		work_on("dig", from)
	elif key == "family":
		act("families")
	elif key.begins_with("wild:") or s.get("bowls", {}).has(key):
		trays.open(key)
	elif key == "pier":
		act("arrivals")
	elif key == "ferry":
		act("ferry")
	elif key == "w_orders":
		act("orders")
	elif key == "w_barn":
		act("barn")
	elif key.begins_with("w_"):
		var post: Dictionary = f.posts.get(key.substr(2), {})
		var ready: bool = int(post.next) <= api.now() if post.has("next") else !Farm.finished(post, api.now()).is_empty()
		if ready:
			var at := camera.unproject_position(Ground.middle(Ground.info(ground_of(s), key)) + Vector3(0, 1.4, 0))
			work_on("take:" + key.substr(2), at)
		else:
			trays.open(key)
	elif key.begins_with("d"):
		# A toy, bowl or bed that is tapped gets a visit from the closest animal.
		var it := Ground.info(ground_of(s), key)
		fx.burst(camera.unproject_position(Ground.middle(it) + Vector3(0, .6, 0)), Color("bfe08a"), 6)
		fx.play("leaf")
		residents.call_to(Ground.middle(it))
	elif key.begins_with("f"):
		trays.open(key)
	else:
		act("open_house:" + key)


# Work is sent in order, one at a time, while the player goes on with the next thing.
func work_on(action: String, from: Vector2) -> void:
	line_up.append([action, from])
	if sending:
		return
	sending = true
	while !line_up.is_empty():
		while busy:
			await get_tree().process_frame
		var job: Array = line_up.pop_front()
		busy = true
		var result: Dictionary = await api.send(job[0], int(s.get("revision", 0)))
		busy = false
		if result.is_empty():
			line_up.clear()
			say(tr2("Frakoblet. Prøv igjen om litt.", "Offline. Please try again shortly."))
			work.seen.fill("…")
			work.grow(api.now())
			break
		error_text = ""
		if result.code not in ["OK", "REPLAY"]:
			error_text = String(result.code).trim_prefix("Error: ")
			say(problem(error_text) if problem(error_text) != "" else error_text)
			fx.play("nope")
			error_text = ""
			work.seen.fill("…")
		if result.state != null:
			var before := s
			s = result.state
			last_load = api.now()
			celebrate(before, job[1])
			if job[0].begins_with("me:") and error_text == "":
				menu = ""
				fx.play("goal")
				work.greet_me()
			if job[0].begins_with("robe:") and error_text == "":
				fx.play("gift")
			if job[0].begins_with("nation:") and error_text == "" and s.get("nation", "") != before.get("nation", ""):
				windows.wanted = ""
				fx.play("gift")
				if s.nation != "":
					windows.tab = "flag"
					menu = "shop"
			if job[0] == "welcome" and result.code == "OK":
				fx.play("goal")
				say(tr2("%s har flyttet inn!", "%s has moved in!") % title_for(int(s.residents[-1].caseNo)))
			if job[0] == "greet":
				fx.play("gift")
				windows.tab = "feast"
				menu = "shop"
			if job[0].begins_with("parcel"):
				work.send_van()
			for k: String in s.farm.posts:
				if job[0].begins_with("station:") and !before.farm.posts.has(k):
					menu = ""
					glide_to(Ground.middle(Ground.info(ground_of(s), "w_" + k)) + Vector3(0, .2, 1), minf(zoom, 13))
			if job[0].begins_with("unwrap:") and before.has("social") and s.social.mail.size() < before.social.mail.size():
				fx.play("gift")
			if s.jobs.size() > before.get("jobs", []).size():
				fx.play("hammer")
			if job[0].begins_with("clear:") and error_text == "":
				fx.play("chop")
			if job[0].begins_with("event:") and before.has("event") and !s.has("event"):
				fx.play("goal")
				fx.burst(job[1], Look.GOLD, 26)
				var e: Dictionary = Life.event(before.event.id)
				if e.has("picks"):
					say(Lang.of(e.picks[int(job[0].get_slice(":", 2))], "then_"))
				elif e.how in ["litter", "stray"]:
					menu = "nursery"
					windows.nursery.page = ""
				else:
					say(tr2("Bra jobbet! Alt er i orden igjen.", "Well done! Everything is fine again."))
			if job[0].begins_with("pair:") and error_text == "" and s.nests.size() > before.nests.size():
				fx.play("goal")
				windows.nursery.page = ""
			if job[0].begins_with("hello:") and s.mixes.size() > before.mixes.size():
				fx.play("goal")
				for k: String in s.mixes:
					if !before.mixes.has(k):
						say(tr2("Ny i boka: %s!", "New in the book: %s!") % Lang.of(Appearance.by_id(k)))
			if job[0].begins_with("tuck:") and int(s.xp) > int(before.xp):
				fx.play("pop")
				fx.burst(job[1], Color("bcd0ff"), 12)
			if job[0].begins_with("adopt:") and s.album.size() > before.album.size():
				fx.play("goal")
				menu = ""
			if job[0].contains("trip:") and s.has("trip") and !before.has("trip"):
				# Off along the coast road.
				menu = ""
				glide_to(Vector3(-20, .2, 1), 12)
				work.send_van(-13.0)
				fx.play("whistle")
			if job[0].contains("house:") and s.jobs.size() > before.jobs.size():
				menu = ""
				glide_to(Vector3(0, .2, 0), minf(zoom, 13))
			if job[0].begins_with("newbed") and s.farm.beds.size() > before.farm.beds.size():
				menu = ""
				glide_to(Ground.middle(Ground.info(ground_of(s), "f%d" % before.farm.beds.size())) + Vector3(0, .2, 1), minf(zoom, 13))
	sending = false
	settle()


# After an answer: the map, bubbles, numbers and an open window follow the new state.
func settle() -> void:
	learn()
	if menu == "salon":
		hud.refresh()
		care_room.refresh()
		return
	if !village.visible or s.is_empty():
		return
	if menu in windows.WINDOWS:
		windows.show_window(menu)
	else:
		windows.shut()
		if menu == "":
			hud.visible = true
			marks.visible = true
	if !planner.active and menu != "visit":
		draw_ground()
		residents.sync(s.get("residents", []), ground_of(s), current_level(), reduced, int(s.get("collar", -1)), s.get("cleared"), {"toys": s.get("toys", {}), "bowls": s.get("bowls", {}), "breedFrom": s.get("breedFrom", 2147483647), "nests": s.get("nests", []), "built": s.get("built", {}), "now": api.now()})
		work.update(s, ground_of(s), api.now(), reduced)
	marks.gather()
	hud.refresh()


func draw_ground() -> void:
	village.fresh = {}
	for k: String in s.get("farm", {}).get("posts", {}):
		var post: Dictionary = s.farm.posts[k]
		if int(post.get("open", 0)) > api.now():
			var whole: float = maxf(1, float(Goods.POSTS[k].time))
			village.fresh["w_" + k] = clampi(int(6 * (1 - (float(post.open) - api.now()) / whole)), 0, 5)
	dress_village()
	village.generate(s.built, ground_of(s), "", s.jobs, api.now(), current_level())


# Everything that was won or spent flies between the place it happened and the top of the screen.
func celebrate(before: Dictionary, from: Vector2) -> void:
	if before.is_empty() or !(village.visible or menu == "salon") or !before.has("farm"):
		return
	var wait := 0.0
	for k: String in ["xp", "coins", "gems"]:
		var more := int(s.get(k, 0)) - int(before.get(k, 0))
		if more > 0:
			fx.fly({"xp": "u_star", "coins": "u_coin", "gems": "u_gem"}[k], more, from, hud.spot(k), wait, hud.hit.bind(k))
			wait += .12
		elif more < 0 and k != "xp":
			fx.rise(str(more), hud.spot(k) + Vector2(-60, 60), Color("ffb09a"))
	if int(s.coins) > int(before.coins):
		fx.play("coin")
	var moved := false
	for k: String in Goods.GOODS:
		var more := Farm.have(s, k) - Farm.have(before, k)
		if more != 0:
			moved = true
		if more > 0:
			fx.fly("g_" + k, more, from + Vector2(randf_range(-20, 20), 0), hud.spot("barn"), wait)
			wait += .08
			if Goods.GOODS[k].kind == "special":
				say(tr2("Du fant: %s!", "You found: %s!") % Lang.of(Goods.GOODS[k]))
	if moved:
		hud.barn_seen = 2.6
	news(before)
	var now_level := current_level()
	if now_level > level_at(int(before.xp)) and !hush:
		level_news = now_level


# What came of it: a task that is done, someone who has grown up, new little ones.
func news(before: Dictionary) -> void:
	for list: Array in [[s.get("quick", []), before.get("quick", [])], [s.get("today", {}).get("list", []), before.get("today", {}).get("list", [])]]:
		for i in mini(list[0].size(), list[1].size()):
			var t: Dictionary = list[0][i]
			var was: Dictionary = list[1][i]
			if int(t.i) >= 0 and t.i == was.i and int(t.get("from", 0)) == int(was.get("from", 0)) and int(t.got) >= int(t.n) and int(was.got) < int(was.n):
				say(tr2("Oppdrag klart: %s", "Task done: %s") % Life.task(int(t.i), int(t.n)))
				fx.play("goal")
	for c: Dictionary in s.get("residents", []):
		if c.get("small", false):
			continue
		for old: Dictionary in before.get("residents", []):
			if old.caseNo == c.caseNo and old.get("small", false):
				say(tr2("%s er voksen nå!", "%s is all grown up!") % title_for(int(c.caseNo)))
	for x: Dictionary in s.get("nests", []):
		if x.has("pups") and before.get("nests", []).any(func(o): return o.no == x.no and !o.has("pups")):
			say(tr2("De små er her!", "The little ones are here!"))
			fx.play("goal")
	if before.has("event") and !s.has("event") and int(s.farm.stats.get("event", 0)) > int(before.farm.stats.get("event", 0)) and Life.event(before.event.id).how.begins_with("do:"):
		say(tr2("Bra jobbet! Alt er i orden igjen.", "Well done! Everything is fine again."))


func level_at(xp: int) -> int:
	return Life.level_of(xp)


func glide_to(to: Vector3, close: float, time := .45) -> void:
	to = to.clamp(Vector3(-53, 0, -59), Vector3(33, .2, 9))
	if reduced or DisplayServer.get_name() == "headless":
		focus = to
		zoom = close
		set_view()
		return
	if glide:
		glide.kill()
	glide = create_tween().set_parallel()
	glide.tween_property(self, "focus", to, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	glide.tween_property(self, "zoom", close, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	glide.tween_method(func(_v): set_view(), 0.0, 1.0, time + .01)


# A finished goal is collected with one tap, an open one shows where to go.
func goal_tapped() -> void:
	var g := Farm.goal(s, current_level())
	if g.is_empty():
		return
	if g.got >= g.need:
		fx.play("done")
		work_on("goal:%d" % g.i, hud.goal.position + Vector2(120, 30))
		return
	show_where(g.goal.go)


func show_where(to: String) -> void:
	if to.begins_with("shop:"):
		windows.tab = to.get_slice(":", 1)
		act("shop")
	elif to in ["friends", "album", "badges", "edit", "orders", "barn", "tasks", "crowd"]:
		act(to)
	elif to == "nest":
		act("nursery")
	elif to == "star":
		# The station whose next star comes first.
		var best := ""
		for k: String in s.farm.posts:
			var next := Farm.next_star(k, s.farm.posts[k])
			if !next.is_empty() and !s.farm.posts[k].has("up") and (best == "" or int(next[0]) < int(Farm.next_star(best, s.farm.posts[best])[0])):
				best = k
		if best != "":
			act("plot:w_" + best)
	elif to == "style":
		var there: Array = s.built.keys().filter(func(id): return int(id) > 1 and !s.get("looks", {}).has(id))
		act("plot:" + (there[0] if !there.is_empty() else "w_pot"))
		windows.estate.turn("style")
		windows.show_window("house")
	elif to == "finder":
		var spot: Vector3 = residents.find(int(s.find.who)) if s.has("find") else Vector3.INF
		if spot == Vector3.INF:
			say(tr2("Noen finner noe nytt i morgen.", "Someone will find something new tomorrow."))
		else:
			glide_to(spot + Vector3(0, .2, 1), 12)
	elif to == "sleeper":
		for c: Dictionary in s.get("residents", []):
			if int(c.get("nap", 0)) > api.now() and c.get("tucked", 0) != c.nap and !c.get("partner", false):
				act("pet:%d" % int(c.caseNo))
				return
		say(tr2("Alle er våkne nå. Prøv igjen om litt.", "Everyone is awake. Try again in a while."))
	elif to == "pet":
		for c: Dictionary in Life.waiting(s):
			act("pet:%d" % int(c.caseNo))
			return
		for c: Dictionary in s.get("residents", []):
			if c.has("wish") and int(c.wish.at) <= api.now() and !c.get("partner", false):
				act("pet:%d" % int(c.caseNo))
				return
		act("crowd")
	elif to == "wild":
		var list: Array = Ground.wild(s.get("cleared", {}), current_level())
		if list.is_empty():
			say(tr2("Alt er ryddet her. Nye områder åpnes med nivået ditt.", "All clear here. New areas open with your level."))
		else:
			var at := Vector3(list[0].cell.x + .5, 0, list[0].cell.y + .5)
			glide_to(at + Vector3(0, .2, 1), 12)
			marks.point(at + Vector3(0, 1.2, 0))
	elif to == "event":
		if s.has("event"):
			show_event()
		else:
			say(tr2("Alt er rolig nå. Noe skjer snart!", "All is calm now. Something will happen soon!"))
	elif to == "family":
		if s.has("family"):
			act("families")
		else:
			say(tr2("Neste familie er på vei. Stell dyrene så lenge!", "The next family is on the way. Look after the animals meanwhile!"))
	elif to == "guest":
		if s.farm.guests.is_empty():
			say(tr2("Neste besøk er på vei.", "The next visitor is on the way."))
		else:
			glide_to(Vector3(2.5, .2, 3), 12)
			marks.point(work.QUEUE[0] + Vector3(0, 2.2, 0))
	elif to == "ferry":
		glide_to(Vector3(4, .2, 9), 14)
		marks.point(Vector3(4.6, 2, 11.4))
	elif to == "pier":
		act("arrivals")
	elif ground_of(s).spots.has(to):
		var at := Ground.middle(Ground.info(ground_of(s), to))
		glide_to(at + Vector3(0, .2, 1), 12)
		marks.point(at + Vector3(0, 1.4 if to.begins_with("f") else 3.0, 0))
	elif to.begins_with("w_"):
		windows.tab = "work"
		act("shop")
	else:
		act("open_house:" + to)


# Takes the player to whatever is happening.
func show_event() -> void:
	menu = ""
	draw_ui()
	if work.sights.is_empty():
		act("event")
		return
	glide_to(work.sights[0].at + Vector3(0, .2, 1), 12)
	marks.point(work.sights[0].at + Vector3(0, 1.4, 0))


# Once a second: crops and clocks. New visitors, wishes and parcels are fetched when they are due.
func daily(dt: float) -> void:
	if !village.visible or offline or rehearsal:
		return
	if press_time >= 0 and menu == "":
		press_time += dt
		if press_time > .55 and get_viewport().get_mouse_position().distance_to(tap) < 14 and !trays.visible:
			press_time = -1.0
			var key: String = village.grab(camera, tap)
			if key != "" and !key.begins_with("wild:") and !guide.on() and !busy and !sending:
				fx.play("pop")
				menu = "edit"
				plan_open()
				planner.take(key)
				planner.drag_changed = false
				drag_at = Vector2.INF
				planner.grip = planner.here() - planner.finger(camera, tap)
				planner.moving = true
				draw_ui()
				return
	if level_news and menu == "" and !trays.visible and !sending and !busy:
		windows.news = level_news
		level_news = 0
		fx.play("level")
		menu = "levelup"
		draw_ui()
		return
	if tracker.answer == "" and !tracker.asked and (api.profile == "guest" or asks) and menu == "" and !trays.visible and !sending and !busy and !hush and !is_instance_valid(cover):
		tracker.asked = true
		menu = "counting"
		draw_ui()
		return
	if s.get("fest", {}).get("gift", false) and menu == "" and !trays.visible and !sending and !busy and !hush and !guide.on() and api.now() > guide.ended + 6:
		menu = "greeting"
		fx.play("level")
		draw_ui()
		return
	if api.now() == last_second:
		return
	last_second = api.now()
	if menu == "visit":
		return
	work.grow(api.now())
	if menu == "":
		marks.gather()
		draw_ground()
	if !busy and !sending and menu == "" and api.now() >= next_due():
		quiet_load()


# Next moment something new can appear. At least five seconds apart, at most a minute.
func next_due() -> int:
	var due := last_load + 60
	var f: Dictionary = s.get("farm", {})
	var times: Array = f.get("tickets", []).filter(func(t): return !t.has("want")).map(func(t): return int(t.ready))
	if f.get("guests", []).size() < 3:
		times.append(int(f.get("guestAt", due)))
	if f.has("ferry"):
		times.append(int(f.ferry.leave) if int(f.ferry.leave) else int(f.ferry.at))
	for job: Dictionary in s.jobs:
		times.append(int(job.end))
	times.append(int(s.event.until if s.has("event") else s.get("eventAt", due)))
	times.append(int(s.family.until if s.has("family") else s.get("familyAt", due)))
	for q: Dictionary in s.get("quick", []):
		if int(q.i) < 0:
			times.append(int(q.at))
	for x: Dictionary in s.get("nests", []):
		if !x.has("pups"):
			times.append(int(x.due))
	for t: int in times:
		due = mini(due, maxi(t + 1, last_load + 5))
	return due


# Planned again each time the player leaves, from what is really going on.
func plan_reminder() -> void:
	if s.is_empty() or !Reminders.native():
		return
	var planned := int(prefs.get_value("prefs", "remind_at", 0))
	if planned and planned <= api.now():
		prefs.set_value("prefs", "remind_sent", planned)
	var p: Dictionary = Reminders.plan(s, api.now(), int(Time.get_time_zone_from_system().bias) * 60, int(prefs.get_value("prefs", "remind_sent", 0)), title_for) if remind else {}
	prefs.set_value("prefs", "remind_at", int(p.get("at", 0)))
	prefs.save("user://" + api.profile + ".cfg")
	Reminders.send(p, remind)


func _notification(what: int) -> void:
	if remind and what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		plan_reminder()


func quiet_load() -> void:
	if busy or sending:
		return
	work_on("load", Vector2.ZERO)
