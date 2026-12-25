extends TextureRect
# Everybody on the opening picture, alive: the player's own character, Daria and the animals that live in this very
# shelter. They come walking in one after another while the rest of the game is fetched. A new player meets the crew.
const Person = preload("res://views/hero.gd")
const Animal = preload("res://views/animal.gd")
const Appearance = preload("res://domain/appearance.gd")
const Stories = preload("res://domain/stories.gd")
const Kit = preload("res://views/village_kit.gd")
const Ahead = preload("res://services/ahead.gd")
const Contact = preload("res://views/contact_shadow.gd")
# Where they stand: x, z, turn. The first in each list comes first.
const OWN = [["me", .18, 6.45, -.04], ["ada", -.98, 6.15, .14], ["p12", 1.32, 5.35, -.16], ["k01", -2.05, 5.95, .32], ["p13", 2.55, 5.25, -.36]]
const CREW = [["ada", -.28, 6.2, .06], ["k00", .72, 6.4, -.12], ["k01", -1.55, 6.05, .26], ["p03", 1.75, 5.7, -.24], ["p02", -2.65, 5.3, .4], ["p13", 2.75, 5.25, -.4]]
# On each side of the loading bar, never behind it.
const PAWS = [[-.88, 7.12, .16], [1.24, 7.05, -.24], [-1.48, 6.92, .28], [1.90, 6.75, -.34], [-2.34, 6.62, .42]]
const STRAYS = [0, 9, 1, 6, 13]
var view := SubViewport.new()
var kept: Dictionary = {}
var still := false
var walkers: Array = []
var people: Array = []
var pets: Array = []
var next := 1.6
var clock := 0.0
var leaving := false


func setup(state: Dictionary, reduced: bool) -> void:
	kept = state
	still = reduced
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_COVERED
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(view)
	# As large as the picture is shown, never larger than it is painted.
	var tall := clampi(int(get_viewport().get_visible_rect().size.y * get_viewport().get_final_transform().get_scale().y), 540, 1080)
	view.size = Vector2i(tall * 16 / 9, tall)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X if tall < 900 else Viewport.MSAA_2X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	texture = view.get_texture()
	var camera := Camera3D.new()
	view.add_child(camera)
	var sun: DirectionalLight3D = Kit.light(view, camera)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 14
	camera.environment.background_mode = Environment.BG_CLEAR_COLOR
	camera.environment.ambient_light_energy = .62
	camera.fov = 40
	camera.position = Vector3(.15, 1.75, 11.2)
	camera.look_at(Vector3(.1, 1.72, 4.0))
	gather()


# One at a time: fetch what this one is made of, make it, let it walk in.
func gather() -> void:
	var mine: Array = []
	for c: Dictionary in kept.get("residents", []):
		if c.has("caseNo") and mine.size() < PAWS.size():
			mine.append(c)
	if mine.is_empty():
		mine = STRAYS.map(func(n): return {"caseNo": n})
	# The small ones in the middle, so that nobody hides behind a big dog.
	mine.sort_custom(func(a, b): return bulk(a) < bulk(b))
	var cast: Array = OWN if cast_name() == "own" else CREW
	var turn: Array = []
	for i in maxi(cast.size(), mine.size()):
		if i < cast.size():
			turn.append(["person", cast[i]])
		if i < mine.size():
			turn.append(["pet", mine[i], PAWS[i]])
	for t: Array in turn:
		if leaving or !is_inside_tree():
			return
		if t[0] == "person":
			await person(t[1])
		else:
			await pet(t[1], t[2])
		await get_tree().process_frame


# Whoever has made a character of their own stands in the middle themselves.
func cast_name() -> String:
	var old: bool = int(kept.get("step", 0)) >= 14 or int(kept.get("caseNo", 0)) > 0
	return "own" if old and kept.get("me") is Dictionary and !kept.me.is_empty() else "crew"


func bulk(c: Dictionary) -> float:
	var id := int(c.caseNo)
	var cat: bool = Stories.CASES[id % 40][2]
	return float(Appearance.breed(id, cat).get("size", 1.0)) + (0.0 if cat else .3)


func person(at: Array) -> void:
	var look: Dictionary = kept.me if at[0] == "me" else Person.People.ALL[at[0]].look
	await Ahead.all(Person.files(look), get_tree())
	if !is_inside_tree():
		return
	var body: Node3D = Person.new()
	view.add_child(body)
	if at[0] == "me":
		body.dress(look)
	else:
		body.setup(at[0])
	body.reduced = still
	if at[0] == "ada" and kept.get("feast", "") != "":
		body.celebrate(kept.feast)
	Contact.attach(body, .62, .46)
	people.append(body)
	walk(body, Vector3(at[1], 0, at[2]), at[3], 3.0)


func pet(c: Dictionary, at: Array) -> void:
	var id := int(c.caseNo)
	if c.has("age"):
		Appearance.learn(id, int(c.age.months), c.get("born", {}), int(c.age.get("kid", 3)))
	var cat: bool = Stories.CASES[id % 40][2]
	var era := Appearance.era(id, {} if kept.get("residents", []).is_empty() else {"breedFrom": kept.get("breedFrom", 2147483647), "wideFrom": kept.get("wideFrom", 2147483647)})
	var kind: String = Appearance.breed(id, cat, false, era).id
	await Ahead.all(["res://art/pets/%s.glb" % kind, "res://art/pets/%s.png" % kind], get_tree())
	if !is_inside_tree():
		return
	var node: Node3D = Animal.new()
	view.add_child(node)
	Appearance.apply(node, id, cat, false, era)
	node.scale = Vector3.ONE * node.size * 1.15
	node.reduced = still
	var life: Dictionary = c.get("life", {})
	if !life.is_empty():
		node.look_after(life, false)
		node.dress(life.get("wear", {}))
	pets.append(node)
	walk(node, Vector3(at[0], 0, at[1]), at[2], 3.4)


# In from the nearest side. Nobody stands there yet, so nobody is walked through.
func walk(body: Node3D, to: Vector3, turn: float, pace: float) -> void:
	body.pose = "stand"
	if still:
		body.position = to
		body.rotation.y = turn
		settle(body)
		return
	var side := -1.0 if to.x < 0 else 1.0
	# Just outside the picture at that distance.
	body.position = Vector3(side * ((11.2 - to.z) * .647 + .45), 0, to.z)
	body.rotation.y = -side * PI / 2
	walkers.append({"body": body, "to": to, "turn": turn, "pace": pace})


func settle(body: Node3D) -> void:
	body.speed = 0.0
	if body in pets:
		body.pose = "sit" if pets.find(body) % 3 != 1 else "stand"
		if !still:
			body.greet = 1.6
	elif !still and people.find(body) < 2:
		body.wave = 2.4


func _process(dt: float) -> void:
	dt = minf(dt, .05)
	clock += dt
	for w: Dictionary in walkers.duplicate():
		var body: Node3D = w.body
		var left: float = w.to.x - body.position.x
		if absf(left) > .02:
			body.speed = move_toward(body.speed, minf(w.pace, absf(left) * 3.2 + .3), dt * 7)
			body.position.x += signf(left) * minf(absf(left), body.speed * dt)
			# Turns to the front over the last steps.
			var share := smoothstep(.75, .1, absf(left))
			body.rotation.y = lerp_angle(signf(left) * PI / 2, w.turn, share)
		else:
			body.position = w.to
			body.rotation.y = lerp_angle(body.rotation.y, w.turn, 1 - exp(-dt * 9))
			if body.speed > 0:
				settle(body)
			if absf(angle_difference(body.rotation.y, w.turn)) < .02:
				walkers.erase(w)
	# Now and then somebody does something, so the picture is never quiet.
	next -= dt
	if next < 0 and !still and people.size() + pets.size() > 2:
		next = randf_range(.7, 1.5)
		if randf() < .5 and !pets.is_empty():
			var one: Node3D = pets.pick_random()
			if one.speed == 0:
				one.greet = 1.8
				one.joy = 1.0
		elif !people.is_empty():
			var one: Node3D = people.pick_random()
			if one.speed == 0 and one.wave <= 0 and one.cheer <= 0:
				if randf() < .6:
					one.wave = 2.2
				else:
					one.cheer = 1.6


# The bar is full: everybody is glad.
func hurrah() -> void:
	if still:
		return
	for p: Node3D in people:
		if p.speed == 0:
			p.cheer = 1.8
	for p: Node3D in pets:
		p.greet = 2.2
		p.joy = 1.0
