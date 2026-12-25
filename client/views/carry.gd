extends Control
# What is on the screen while the shelter is being arranged. With something in the hand: a cross, a turn and a check right under
# it, and nothing else. With empty hands: one narrow bar at the bottom. Everything else is the shelter itself.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Ground = preload("res://domain/ground.gd")
const HIGH := 100.0
var game: Node
var tools := Control.new()
var bar := PanelContainer.new()
var row := HBoxContainer.new()
var sign_ := PanelContainer.new()
var text := Label.new()
var check: Button
var cross: Button
var turn: Button
var shed: Button
var small: Dictionary = {}
var shiver := 0.0
var pop := 1.0
var held := ""


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	visible = false
	add_child(tools)
	tools.mouse_filter = MOUSE_FILTER_IGNORE
	cross = tool_("putback", "u_cross", 72, Look.RED)
	turn = tool_("rotate", "u_turn", 60, Look.TEAL)
	shed = tool_("store", "w_barn", 60, Look.CREAM)
	check = tool_("confirm", "u_check", 80, Look.GREEN)
	add_child(sign_)
	sign_.mouse_filter = MOUSE_FILTER_IGNORE
	sign_.add_theme_stylebox_override("panel", Look.plate(Color("fff4d8"), 16, 16, 5))
	sign_.add_child(text)
	text.add_theme_font_size_override("font_size", 19)
	text.add_theme_color_override("font_color", Look.INK)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(bar)
	bar.add_theme_stylebox_override("panel", Look.plate(Color("fbeec9"), 20, 12, 7))
	bar.add_child(row)
	row.add_theme_constant_override("separation", 10)
	small = {
		"add": wide("add", "u_plus", Look.GOLD), "another": wide("another", "u_plus", Look.CREAM), "undo": wide("undo", "", Look.CREAM),
		"redo": wide("redo", "", Look.CREAM), "done": wide("done", "u_check", Look.GREEN)
	}


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func tool_(action: String, picture: String, size_: float, color: Color) -> Button:
	var b := Look.round_button(tools, picture, " ", size_, color)
	b.pressed.connect(func(): game.act(action))
	b.set_meta("action", action)
	return b


func wide(action: String, picture: String, color: Color) -> Button:
	var b := Button.new()
	row.add_child(b)
	b.custom_minimum_size = Vector2(56, 50)
	b.add_theme_font_size_override("font_size", 19)
	Look.dress(b, color)
	if picture != "":
		b.icon = Look.icon(picture)
		b.add_theme_constant_override("icon_max_width", 28)
	b.pressed.connect(func(): game.act(action))
	b.set_meta("action", action)
	return b


func name_tag(b: Button, what: String) -> void:
	for l in b.get_children():
		if l is Label:
			l.text = what


# What the hand holds decides everything here.
func refresh() -> void:
	var plan: Node3D = game.planner
	visible = plan.active and game.menu == "edit"
	if !visible:
		held = ""
		return
	if plan.held != held:
		held = plan.held
		pop = 0.0 if !game.reduced else 1.0
	name_tag(cross, words("Avbryt", "Cancel") if !plan.fresh.is_empty() else words("Tilbake", "Put back"))
	name_tag(turn, words("Snu", "Turn"))
	name_tag(shed, words("Til boden", "Store"))
	name_tag(check, words("Sett her", "Place"))
	small.add.text = words("Ny ting", "Add item")
	small.done.text = words("Ferdig", "Done")
	small.undo.text = words("Angre", "Undo")
	small.redo.text = words("Gjør om", "Redo")
	small.undo.visible = !plan.undo.is_empty()
	small.redo.visible = !plan.redo.is_empty()
	small.another.visible = !plan.last.is_empty()
	if !plan.last.is_empty():
		small.another.icon = Look.icon(plan.last[0])
		small.another.text = words("Én til", "One more")
	bar.visible = held == ""
	shed.visible = held.begins_with("d") and plan.fresh.is_empty()
	var ok: bool = plan.state.code == ""
	check.self_modulate = Color.WHITE if ok else Color(.62, .62, .62)
	for p in check.get_children():
		p.modulate = Color.WHITE if ok else Color(1, 1, 1, .55)
	var line: String = words("Trykk på det du vil flytte.", "Tap what you want to move.")
	if held != "":
		line = "%s   •   %s" % [game.name_of(held), words("Dra den til et grønt sted.", "Drag it to a green place.")]
	if !ok:
		line = game.plan_problem(plan.state.code)
	text.text = line
	text.add_theme_color_override("font_color", Look.INK if ok else Color("b3261e"))
	place()


# The check was tapped where nothing can stand.
func refuse() -> void:
	shiver = .4


func _process(dt: float) -> void:
	if !visible:
		return
	shiver = maxf(0, shiver - dt)
	pop = minf(1, pop + dt * 6)
	place()


func place() -> void:
	var edge: Rect2 = game.edge
	var from := edge.position + Vector2(12, 10)
	var to := size - edge.size - Vector2(12, 12)
	sign_.reset_size()
	sign_.position = Vector2((from.x + to.x - sign_.size.x) / 2, from.y)
	bar.reset_size()
	bar.position = Vector2((from.x + to.x - bar.size.x) / 2, to.y - bar.size.y)
	var plan: Node3D = game.planner
	# Out of the way while the finger drags.
	tools.visible = held != "" and plan.held == held and !plan.moving
	if !tools.visible:
		return
	var box := Ground.box(Ground.info(plan.plan, held))
	var area := Rect2()
	for i in 4:
		var at: Vector2 = game.camera.unproject_position(Vector3(box.position.x + box.size.x * (i % 2), 0, box.position.y + box.size.y * (i / 2)))
		area = Rect2(at, Vector2.ZERO) if i == 0 else area.expand(at)
	var all: Array = [cross, turn, shed, check].filter(func(b): return b.visible)
	var long := -14.0
	for b: Button in all:
		long += b.size.x + 14
	var y := area.end.y + 8
	if y + HIGH > to.y:
		# No room below: over it instead.
		var roof: float = game.camera.unproject_position(Vector3(box.get_center().x, 2.6 if box.size.x > 3 else 1.5, box.position.y)).y
		y = maxf(from.y + 54, minf(roof - HIGH, to.y - HIGH))
	var x := clampf(area.get_center().x - long / 2, from.x, to.x - long)
	y = clampf(y, from.y + 54, to.y - HIGH)
	for b: Button in all:
		b.position = Vector2(x, y + (80 - b.size.y) / 2)
		b.pivot_offset = b.size / 2
		b.scale = Vector2.ONE * (1 - pow(1 - pop, 3) * .6)
		x += b.size.x + 14
	if shiver > 0:
		check.position.x += sin(shiver * 60) * 5
