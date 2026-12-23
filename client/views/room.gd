extends Node3D
# Rooms seen from inside at full size: the pier in rain, Ada's clinic with a rest corner, and a new home.
# The same animals, people and light as on the island. Each step says where everyone is and what they do.
const Kit = preload("res://views/village_kit.gd")
const Person = preload("res://views/person.gd")
const Appearance = preload("res://domain/appearance.gd")
# Where animals can be: position and which way they face.
const PLACES = {
	"hide": [Vector3(.72, 0, -.55), -.75], "pier": [Vector3(-.15, 0, .55), .25],
	"table": [Vector3(.05, .84, .02), .55], "meal": [Vector3(-.28, .84, .02), 1.15],
	"rug": [Vector3(4.3, .03, .45), .3], "bed": [Vector3(4.72, .53, -1.48), .5], "nest": [Vector3(2.72, .17, -1.18), .15],
	"tub": [Vector3(-2.72, .33, -.22), .55], "stand": [Vector3(0, .85, -.08), .6], "play": [Vector3(2.9, .04, .35), .35],
	"home": [Vector3(.1, .03, .45), .3], "basket": [Vector3(-1.75, .21, -.85), .4]
}
# Camera: where it stands, what it looks at.
const VIEWS = {
	"dock": [Vector3(.3, 1.4, 4.7), Vector3(.1, .62, 0)],
	"exam": [Vector3(.75, 1.95, 4.1), Vector3(.0, 1.18, 0)],
	"rest": [Vector3(4.2, 1.8, 5.2), Vector3(4.2, .78, -.3)],
	"home": [Vector3(.2, 1.7, 5.2), Vector3(.05, .8, 0)],
	"wash": [Vector3(-2.35, 1.95, 4.1), Vector3(-2.55, 1.02, -.3)],
	"style": [Vector3(.35, 1.85, 3.7), Vector3(.05, 1.22, -.1)],
	"play": [Vector3(2.9, 1.7, 4.9), Vector3(2.9, .72, -.2)]
}
# Windows the sun comes in through: left, right, sill, top. And the painted wall behind them.
const LIGHT = {
	"room_clinic": [Vector4(-3.35, -.35, 1.12, 2.75), Vector4(3.3, 5.9, 1.05, 2.7)], "room_salon": [Vector4(-4.2, -1.7, 1.08, 2.8), Vector4()],
	"room_home": [Vector4(-.9, 2.3, 1.05, 2.7), Vector4()]
}
const FAMILY = [Vector3(2.75, 0, -.15), Vector3(5.95, 0, -.15)]
var stage := ""
var sets: Dictionary = {}
var ada := Person.new()
var folk: Array[Node3D] = []
var props: Dictionary = {}
var pets: Array = []
var where: Array = ["", ""]
var walks: Array = [null, null]
var view := "exam"
var eye := Transform3D.IDENTITY
var fresh := true
var reduced := false
var close := 1.0
var near := 1.0
# Where in the care room the animal is: tub, stand or play.
var corner := "play"
var outside: ShaderMaterial
var deck: ShaderMaterial
var shown_season := ""


func _ready() -> void:
	for id in ["room_clinic", "room_home", "room_salon", "room_dock", "room_view", "room_garden"]:
		var m := MeshInstance3D.new()
		add_child(m)
		m.name = id
		m.visible = false
		sets[id] = m
	add_child(ada)
	ada.scale = Vector3.ONE * 1.12
	for i in 2:
		var p: Node3D = Person.new()
		add_child(p)
		p.scale = Vector3.ONE * (1.12 if i == 0 else 1.06)
		folk.append(p)


func paint(id: String) -> ShaderMaterial:
	if !LIGHT.has(id):
		# Outside the window it is the same season as on the island.
		if outside == null:
			outside = Kit.plain().duplicate()
		if id == "room_dock":
			if deck == null:
				deck = outside.duplicate()
			return deck
		return outside
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/room.gdshader")
	mat.set_shader_parameter("brush", Kit.brush())
	mat.set_shader_parameter("window_a", LIGHT[id][0])
	mat.set_shader_parameter("window_b", LIGHT[id][1])
	return mat


func weather(season: String) -> void:
	if outside == null or season == shown_season and (deck == null or deck.has_meta("dressed")):
		return
	shown_season = season
	var leaf: Array = {"w": ["b9c8d6", "a9bccd"], "a": ["c78a3a", "b8702f"], "s": ["8cc062", "7fb556"], "u": ["6fa84a", "7fae55"]}[season]
	outside.set_shader_parameter("leaf_a", Color(leaf[0]))
	outside.set_shader_parameter("leaf_b", Color(leaf[1]))
	outside.set_shader_parameter("strength", 1.0 if season in ["w", "a"] else 0.0)
	outside.set_shader_parameter("snow", .7 if season == "w" else 0.0)
	if deck:
		# People walk here, so only a thin layer stays between the planks.
		deck.set_meta("dressed", true)
		deck.set_shader_parameter("snow", .3 if season == "w" else 0.0)


func prop(id: String, shown: bool, at := Vector3.ZERO, turn := 0.0, size := 1.0) -> void:
	if !props.has(id):
		if !shown:
			return
		var m := MeshInstance3D.new()
		add_child(m)
		m.mesh = Kit.mesh(id)
		m.material_override = Kit.plain()
		props[id] = m
	props[id].visible = shown
	props[id].position = at
	props[id].rotation.y = turn
	props[id].scale = Vector3.ONE * size


# step and menu decide the scene. s is the case in hand, idx its number.
func update(step: int, menu: String, s: Dictionary, idx: int, still: bool) -> void:
	reduced = still
	var place := "rug"
	var pose := "sit"
	var next := "clinic"
	view = "rest"
	match step:
		0:
			place = "hide"
			pose = "crouch"
			next = "dock"
		1:
			place = "pier"
			pose = "sit"
			next = "dock"
		2, 3, 4, 5:
			place = "table"
			pose = "sit" if step == 2 else "stand"
			view = "exam"
		6:
			place = "meal"
			pose = "look"
			view = "exam"
		7:
			pose = "stretch"
		8, 9:
			place = "nest" if s.get("care", "bed") == "nest" else "bed"
			pose = "curl" if place == "nest" else "sleep"
		14:
			place = "home"
			next = "home"
	if menu == "salon":
		place = corner
		pose = {"tub": "stand", "stand": "stand", "play": "sit"}[corner]
		next = "salon"
	if menu == "album":
		place = "home"
		pose = "sit"
		next = "home"
	elif menu == "peek":
		place = "rug"
		pose = "curl"
	elif menu in ["games", "practice"]:
		place = "rug"
		pose = "look"
		next = "clinic"
	if next == "dock":
		view = "dock"
	elif next == "home":
		view = "home"
	elif next == "salon":
		view = {"tub": "wash", "stand": "style", "play": "play"}[corner]
	if stage != next:
		stage = next
		fresh = true
		for id: String in sets:
			sets[id].visible = id == "room_" + stage or id == "room_view" or id == "room_garden" and stage != "dock"
			if sets[id].visible and !sets[id].mesh:
				sets[id].mesh = Kit.mesh(id)
				sets[id].material_override = paint(id)
	var solo: bool = menu not in ["", "book", "settings", "notes", "skip?"]
	var visit: bool = step in [11, 12, 13] and !solo
	# Ada
	if !ada.bones:
		ada.setup("ada")
		ada.celebrate(s.get("feast", ""))
	weather(preload("res://domain/life.gd").season(s))
	ada.reduced = still
	ada.visible = stage == "clinic" and menu != "peek"
	if view == "exam":
		ada.position = Vector3(-1.38, 0, .12)
		ada.rotation.y = 1.05
		ada.pose = {2: "stand", 3: "listen", 4: "listen", 5: "reach", 6: "stand"}.get(step, "stand")
	else:
		ada.position = Vector3(6.75, 0, -1.25) if visit else Vector3(2.55, 0, .35)
		ada.rotation.y = -.7 if visit else .85
		ada.pose = "stand" if visit or step in [8, 9] else "kneel"
	for i in 2:
		var on := visit and !(i == 1 and idx % 10 == 3) and !(i == 1 and idx % 10 == 9)
		if step == 13:
			on = visit and i == int(s.get("home", 0)) and !(idx % 10 == 9 and i == 1)
		if stage == "home":
			on = i == 0
		folk[i].visible = on
		folk[i].reduced = still
		if on:
			var who := (idx * 2 + (int(s.get("home", 0)) if stage == "home" else i)) % 20
			if folk[i].get_meta("who", -1) != who:
				folk[i].set_meta("who", who)
				folk[i].setup("p%02d" % who)
				folk[i].wave = 2.2
			folk[i].position = FAMILY[i] if stage != "home" else Vector3(-1.05, 0, .35)
			folk[i].rotation.y = .85 if i == 0 else -.85
			folk[i].pose = "kneel" if step == 13 or stage == "home" else "stand"
	# Things on the floor and the table
	prop("t_carrier", stage == "dock" and step == 1, Vector3(1.0, 0, .75), -.45)
	prop("t_rug", stage == "dock" and step == 1 and s.get("choice", "") == "rug" or stage == "home", PLACES[place][0] + Vector3(0, -.01, .02), .15, 1.1)
	prop("t_case", menu == "peek", Vector3(4.3, 0, .35), .25, 1.05)
	prop("g_bowl", false)
	prop("g_mash", false)
	for i in pets.size():
		var pet: Node3D = pets[i]
		if !pet.visible:
			continue
		pet.reduced = still
		pet.scale = Vector3.ONE * pet.size * 1.3
		pet.pose = pose if i == 0 or pose in ["sleep", "curl", "crouch", "sit"] else "sit"
		send(i, place, menu == "peek")
	var size: float = pets[0].scale.x if pets.size() else 1.0
	close = clampf(.58 + size * .34, .8, 1.12)


# Walks, or hops down from the table, to its new place.
func send(i: int, place: String, raised := false) -> void:
	var pet: Node3D = pets[i]
	var to: Vector3 = PLACES[place][0] + (Vector3(0, .24, -.1) if raised else Vector3.ZERO)
	var yaw: float = PLACES[place][1]
	var pair: bool = pets[1].visible
	if pair:
		var gap := .30 if place in ["bed", "nest", "basket"] else .42
		to += Vector3(gap if i else -gap, 0, .06 if i else -.04)
		yaw += -.35 if i else .2
	var key := "%s%s%s" % [place, pair, pet.get_meta("coat", [])]
	if where[i] == key and !fresh:
		return
	var jump: bool = fresh or reduced or where[i] == ""
	where[i] = key
	if walks[i]:
		walks[i].kill()
	pet.speed = 0.0
	if stage == "salon" and !jump:
		# Lifted over by Ada: a small hop onto the spot, so the camera never has to wait.
		pet.rotation.y = yaw
		pet.position = to + Vector3(0, .34, 0)
		var hop := create_tween()
		walks[i] = hop
		hop.tween_property(pet, "position", to, .34).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		return
	if jump:
		pet.position = to
		pet.rotation.y = yaw
		return
	var from: Vector3 = pet.position
	var way := to - from
	var time := clampf(Vector2(way.x, way.z).length() / 1.7, .35, 1.7)
	var goal: String = pet.pose
	pet.pose = "stand"
	pet.speed = way.length() / time
	var t := create_tween()
	walks[i] = t
	t.set_parallel()
	t.tween_property(pet, "rotation:y", pet.rotation.y + angle_difference(pet.rotation.y, atan2(way.x, way.z)), .22)
	t.tween_property(pet, "position:x", to.x, time)
	t.tween_property(pet, "position:z", to.z, time)
	t.tween_property(pet, "position:y", to.y, .34).set_delay(0.0 if to.y < from.y else maxf(0, time - .34)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if to.y < from.y else Tween.EASE_OUT)
	t.chain().tween_callback(func():
		pet.speed = 0.0
		pet.pose = goal
	)
	t.tween_property(pet, "rotation:y", yaw, .3)


# The camera glides between the corners of a room and jumps between rooms.
func aim(camera: Camera3D, dt: float) -> void:
	var v: Array = VIEWS[view]
	var target: Vector3 = v[1]
	var from: Vector3 = target + (v[0] - target) * (close if view in ["exam", "dock"] else 1.0) * near
	var goal := Transform3D(Basis.IDENTITY, from).looking_at(target)
	eye = goal if fresh or reduced else eye.interpolate_with(goal, 1 - exp(-dt * 3.2))
	fresh = false
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.fov = 34
	camera.near = .1
	camera.far = 120
	camera.v_offset = -.42 if view != "exam" else -.36
	camera.global_transform = eye


# Handy points for tools that are put down instead of held.
func drop_at(what: String) -> Vector3:
	match what:
		"mat":
			return Vector3(-.15, .03, .6)
		"carrier":
			return Vector3(1.0, .5, .75)
		"front":
			var f: Array = pets[0].breed.fit
			return pets[0].to_global(Vector3(0, .02, f[3] + f[5] * 1.25))
		"bed":
			return PLACES.bed[0]
		"nest":
			return PLACES.nest[0] + Vector3(0, .1, .3)
	return Vector3.ZERO
