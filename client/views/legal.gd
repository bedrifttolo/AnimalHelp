extends CanvasLayer
# Terms acceptance is separate from the optional statistics consent.
signal decided(accepted: bool)
const VERSION = "2026-12-25"
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
var terms: CheckBox
var privacy: CheckBox
var accept: Button
var profile := "guest"


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func agreed() -> bool:
	var file := ConfigFile.new()
	file.load("user://" + profile + ".legal")
	return file.get_value("legal", "terms", "") == VERSION and file.get_value("legal", "privacy", "") == VERSION


func begin(which: String, force_ui := false) -> bool:
	profile = which
	if agreed():
		return true
	# Automated desktop suites use synthetic accounts. Mobile builds always present this screen.
	if !force_ui and OS.is_debug_build() and DisplayServer.get_name() == "headless":
		return true
	layer = 100
	var shade := ColorRect.new()
	shade.color = Color("173f45")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(centre)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(650, 650)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	centre.add_child(scroll)
	var body := VBoxContainer.new()
	body.custom_minimum_size.x = 620
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	scroll.add_child(body)
	Look.words(body, "Paw Rescue", 34, Color.WHITE, true)
	Look.words(body, words("Før du spiller", "Before you play"), 25, Color.WHITE, true)
	copy(body, words("Paw Rescue er for både barn og voksne. Er du barn, så les dette sammen med en voksen.", "Paw Rescue is for children and grown-ups alike. If you are a child, read this together with a grown-up."), 19)
	var before := ConfigFile.new()
	before.load("user://" + profile + ".legal")
	if before.get_value("legal", "privacy", "") != "":
		# Whoever has said yes before is told what is different now.
		copy(body, words("Nytt siden sist: topplister og besøk. Andre ser bare «En dyrevenn», nivået ditt og et tall, helt til du selv sier ja til å vise navnet.", "New since last time: leaderboards and visits. Others only see “An animal friend”, your level and a number until you say yes to showing your name."), 19)
	for item: Array in [["terms", words("Les bruksvilkårene", "Read terms of use")], ["privacy", words("Les personverninformasjonen", "Read privacy notice")]]:
		var link := Button.new()
		link.text = item[1]
		link.custom_minimum_size.y = 50
		Look.dress(link, Look.CREAM)
		link.pressed.connect(open_page.bind(item[0]))
		body.add_child(link)
	terms = CheckBox.new()
	terms.text = words("Jeg godtar bruksvilkårene.", "I accept the terms of use.")
	privacy = CheckBox.new()
	privacy.text = words("Jeg har lest personverninformasjonen.", "I have read the privacy notice.")
	for check: CheckBox in [terms, privacy]:
		check.custom_minimum_size.y = 52
		check.add_theme_font_size_override("font_size", 18)
		check.add_theme_color_override("font_color", Color.WHITE)
		check.toggled.connect(func(_on: bool): accept.disabled = !terms.button_pressed or !privacy.button_pressed)
		body.add_child(check)
	copy(body, words("Valgfri statistikk spør vi om separat. Du kan spille selv om du sier nei til den.", "Optional statistics are a separate choice. You can play if you say no to them."), 17)
	accept = Button.new()
	accept.text = words("Godta og fortsett", "Accept and continue")
	accept.disabled = true
	accept.custom_minimum_size.y = 54
	Look.dress(accept, Look.GOLD)
	accept.pressed.connect(save)
	body.add_child(accept)
	var decline := Button.new()
	decline.text = words("Ikke nå", "Not now")
	decline.custom_minimum_size.y = 50
	Look.dress(decline, Look.CREAM)
	decline.pressed.connect(func():
		terms.button_pressed = false
		privacy.button_pressed = false
		decline.text = words("Du kan lukke appen og komme tilbake senere.", "You can close the app and come back later.")
	)
	body.add_child(decline)
	var result: bool = await decided
	shade.queue_free()
	return result


func open_page(kind: String) -> void:
	# The tests run without a window and must never open a browser on somebody's machine.
	if DisplayServer.get_name() == "headless":
		return
	var prefix := "" if Lang.code == "nb" else "/en"
	OS.shell_open("https://www.tolojensentech.no" + prefix + "/paw-rescue/" + kind)


func copy(parent: Node, text: String, size: int) -> void:
	var label := Look.words(parent, text, size, Color.WHITE)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 600


func save() -> void:
	if !terms.button_pressed or !privacy.button_pressed:
		return
	var file := ConfigFile.new()
	file.set_value("legal", "terms", VERSION)
	file.set_value("legal", "privacy", VERSION)
	file.set_value("legal", "accepted_at", int(Time.get_unix_time_from_system()))
	if file.save("user://" + profile + ".legal") == OK:
		decided.emit(true)
