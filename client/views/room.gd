extends Node3D
# Rooms seen from inside at full size: the pier in rain, Daria's clinic with a rest corner, and a new home.
# The same animals, people and light as on the island. Each step says where everyone is and what they do.
const Fittings = preload("res://views/fittings.gd")
const Homes = preload("res://domain/homes.gd")
const Kit = preload("res://views/village_kit.gd")
const Person = preload("res://views/person.gd")
const Appearance = preload("res://domain/appearance.gd")
# Where animals can be: position and which way they face.
const PLACES = {
	"hide": [Vector3(.72, 0, -.55), -.75], "pier": [Vector3(-.15, .059, .55), .25],
	"table": [Vector3(.05, .84, .02), .55], "meal": [Vector3(-.28, .84, .02), 1.15],
	"rug": [Vector3(4.3, .03, .45), .3], "bed": [Vector3(4.72, .63, -1.48), .5], "nest": [Vector3(2.72, .26, -1.18), .15],
	"tub": [Vector3(-2.72, .33, -.22), .55], "stand": [Vector3(0, .85, -.08), .6], "play": [Vector3(2.9, .04, .35), .35],
	"home": [Vector3(.1, .03, .45), .3], "basket": [Vector3(-1.75, .21, -.85), .4]
}
# Camera: where it stands, what it looks at.
const VIEWS = {
	"dock": [Vector3(.3, 1.4, 4.7), Vector3(.1, .62, 0)],
	"exam": [Vector3(.48, 2.06, 4.35), Vector3(-.08, 1.28, 0)],
	"vet": [Vector3(.30, 2.02, 4.25), Vector3(-.34, 1.26, 0)],
	"rest": [Vector3(4.2, 1.8, 5.2), Vector3(4.2, .78, -.3)],
	"corner": [Vector3(4.2, 2.5, 5.5), Vector3(4.2, .78, -.2)],
	"home": [Vector3(.2, 1.7, 5.2), Vector3(.05, .8, 0)],
	"wash": [Vector3(-2.35, 1.95, 4.1), Vector3(-2.55, 1.02, -.3)],
	"style": [Vector3(.35, 1.85, 3.7), Vector3(.05, 1.22, -.1)],
	"play": [Vector3(2.9, 1.7, 4.9), Vector3(2.9, .72, -.2)],
	"fetch": [Vector3(2.9, 2.95, 6.35), Vector3(2.9, .52, .05)],
	"romp": [Vector3(2.9, 2.35, 6.0), Vector3(2.9, .82, -.7)],
	"game": [Vector3(4.25, 4.1, 4.6), Vector3(4.25, .16, .28)]
}
# Windows the sun comes in through: left, right, sill, top. And the painted wall behind them.
const LIGHT = {
	"room_play": [Vector4(.45, 5.35, 1, 3.04), Vector4(7.7, 10.9, 1, 3.04)], "room_clinic": [Vector4(-3.35, -.35, 1.12, 2.75), Vector4(3.3, 5.9, 1.05, 2.7)], "room_salon": [Vector4(-4.2, -1.7, 1.08, 2.8), Vector4()],
	"room_home": [Vector4(-.9, 2.3, 1.05, 2.7), Vector4()]
}
# The carrier: on the pier, by the table in the clinic, and ready to go home.
const CARRIER = [Vector3(1.08, 0, .36), Vector3(1.95, 0, .45), Vector3(6.1, 0, .55)]
const TOYS = [Vector3(3.45, .11, .1), Vector3(4.1, .03, -.3), Vector3(4.95, .03, .1)]
const FAMILY = [Vector3(2.75, 0, -.15), Vector3(5.95, 0, -.15)]
# The family of the page that is open, when it is known.
var fam: Dictionary = {}
var own_home := false
var stage := ""
var fittings: Array[MeshInstance3D] = []
var furnished := ""
var sets: Dictionary = {}
var ada := Person.new()
var folk: Array[Node3D] = []
var props: Dictionary = {}
var pets: Array = []
var where: Array = ["", ""]
var walks: Array = [null, null]
var view := "exam"
var lift := -.42
var eye := Transform3D.IDENTITY
var fresh := true
var reduced := false
var close := 1.0
var near := 1.0
# The playroom is wider than the picture: how far the camera has followed along, and whether there is a toy in the hand.
var look := Vector3.ZERO
var toying := false
# 1 while somebody is at it: the camera goes close.
var hug := 0.0
# At the vet it goes close to this place on the animal.
var sore_spot := Vector3.ZERO
# Where in the care room the animal is: tub, stand or play.
var playroom := false
var corner := "play"
var outside: ShaderMaterial
var deck: ShaderMaterial
var shown_season := ""
# The one blanket the friend keeps from the first minute: on the deck, in the carrier, in the bed and at home.
var rug_at := {"place": "", "on": true}


func _ready() -> void:
	for id in ["room_play", "room_clinic", "room_home", "room_salon", "room_dock", "room_view", "room_garden"]:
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
			outside = Kit.still()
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


# One new thing in the room for every stage of its building.
func furnish(built: Dictionary, gear := {}) -> void:
	var here := Fittings.of(stage, built, gear)
	var key := "%s %s" % [stage, here.map(func(f): return f[2])]
	if key == furnished:
		return
	furnished = key
	for m: Node in fittings:
		m.queue_free()
	fittings.clear()
	for f: Array in here:
		var m := MeshInstance3D.new()
		add_child(m)
		m.mesh = Kit.mesh(f[2])
		m.material_override = Kit.plain()
		m.position = f[3]
		m.rotation.y = f[4]
		m.scale = Vector3.ONE * f[5]
		fittings.append(m)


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
		2, 3, 4:
			place = "table"
			pose = "sit" if step == 2 else "stand"
			view = "exam"
		5:
			# Mud does not go by itself: into the tub.
			place = "tub"
			pose = "stand"
			next = "salon"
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
		# Health is Daria's: the table in her own room, with her beside it.
		place = "table" if corner == "vet" else corner
		pose = "sit" if corner == "play" else "stand"
		next = "clinic" if corner == "vet" else "salon"
		view = "vet" if corner == "vet" else view
	if menu == "album":
		place = "home"
		pose = "sit"
		next = "home"
	elif menu == "adopthere":
		place = "rug"
		pose = "paw"
	elif menu == "peek":
		place = "rug"
		pose = "curl"
	elif menu in ["games", "practice"]:
		place = "rug"
		pose = "look"
		next = "clinic"
		view = "game"
	if view == "rest" and step in [8, 9]:
		view = "corner"
	if next == "dock":
		view = "dock"
	elif next == "home":
		view = "home"
	elif next == "salon":
		view = {"tub": "wash", "stand": "style", "play": "play"}[corner if menu == "salon" else "tub"]
	if menu in ["games", "practice"] or menu == "salon" and playroom and corner == "play":
		next = "play"
		if menu == "salon":
			view = "romp"
	if stage != next:
		stage = next
		fresh = true
		for id: String in sets:
			sets[id].visible = id == "room_" + stage or id == "room_view" or id == "room_garden" and stage != "dock"
			if sets[id].visible and !sets[id].mesh:
				sets[id].mesh = Kit.mesh(id)
				sets[id].material_override = paint(id)
	if stage in ["play", "clinic", "salon"]:
		var tier := Fittings.stage(stage, s.get("built", {}), "tub" if corner == "tub" or step == 5 else corner)
		var mat: ShaderMaterial = sets["room_" + stage].material_override
		mat.set_shader_parameter("wall", -2.8 if stage == "play" else -2.2)
		# The playroom keeps its warm wooden floor: bright marble would tire the eyes and be too slippery to run on.
		mat.set_shader_parameter("tier", float(mini(tier, 4) if stage == "play" else tier))
		mat.set_shader_parameter("base", .88 if stage == "salon" else .62 if stage == "play" else .52)
		mat.set_shader_parameter("sun", (.55 + .035 * mini(10, int(s.get("house", 1)) - 1)) * (.62 if stage == "play" else 1.0))
	furnish(s.get("built", {}), s.get("clinic", {}).get("gear", {}))
	var solo: bool = menu not in ["", "book", "settings", "notes", "skip?"]
	var visit: bool = step in [11, 12, 13] and !solo
	# Daria
	if !ada.bones:
		ada.setup("ada")
		ada.celebrate(s.get("feast", ""))
	weather(preload("res://domain/life.gd").season(s))
	ada.reduced = still
	ada.gaze = 0
	ada.visible = stage == "clinic" and !visit and menu not in ["peek", "games", "practice"] or stage == "salon" and menu == ""
	if stage == "salon":
		ada.position = Vector3(-1.42, 0, .02)
		ada.rotation.y = -1.25
		ada.pose = "reach"
	elif view in ["exam", "vet"]:
		ada.position = Vector3(-1.38, 0, .12)
		ada.rotation.y = .91
		ada.gaze = .29
		ada.pose = {2: "stand", 3: "listen", 4: "listen", 5: "reach", 6: "stand"}.get(step, "stand") if view == "exam" else "listen"
	else:
		ada.position = Vector3(6.75, 0, -1.25) if visit or view == "game" else Vector3(2.55, 0, .35)
		ada.rotation.y = -.7 if visit or view == "game" else .85
		ada.pose = "stand" if visit or view == "game" or step in [8, 9] else "kneel"
	for i in 2:
		var on := visit and !(i == 1 and idx % 10 == 3) and !(i == 1 and idx % 10 == 9)
		if step == 13:
			on = visit and i == int(s.get("home", 0)) and !(idx % 10 == 9 and i == 1)
		if stage == "home":
			on = i == 0 and !own_home
		folk[i].visible = on
		folk[i].reduced = still
		if on:
			var n := int(s.get("home", 0)) if stage == "home" else i
			var who := Homes.stranger(idx * 2 + n)
			if stage == "home" and !fam.is_empty():
				who = Homes.figure(fam)
			elif s.has("suitors") and n < s.suitors.size():
				who = Homes.figure(s.suitors[n].p)
			if folk[i].get_meta("who", "") != who:
				folk[i].set_meta("who", who)
				folk[i].setup(who)
				folk[i].wave = 2.2
			folk[i].position = FAMILY[i] if stage != "home" else Vector3(-1.05, 0, .35)
			folk[i].rotation.y = .85 if i == 0 else -.85
			folk[i].pose = "kneel" if step == 13 or stage == "home" else "stand"
	# Things on the floor and the table
	var story: bool = menu == ""
	prop("t_carrier", stage == "dock" and step == 1 or stage == "clinic" and story and (step in [2, 3, 4, 6] or step == 13), CARRIER[0] if stage == "dock" else CARRIER[2] if step == 13 else CARRIER[1], -1.42 if stage == "dock" else .35)
	var lies := ""
	if stage == "home":
		lies = "home"
	elif story and stage == "dock" and step == 1:
		lies = "pier" if s.get("choice", "") == "rug" else ""
	elif story and stage == "clinic":
		lies = "rug" if step == 7 else ("nest" if s.get("care", "bed") == "nest" else "bed") if step in [8, 9, 10, 11, 12] else "carrier"
	rug_at = {"place": lies, "on": true}
	blanket(true)
	# The play corner: the toys the player has put there, and while it is being built a sign and some planks.
	var corner_: bool = stage == "clinic" and story and step in [9, 10, 11, 12, 13]
	prop("t_ball", corner_, TOYS[0], .3, .9)
	prop("g_rope", corner_, TOYS[1], .5, .5)
	prop("g_mouse", corner_, TOYS[2], -.4, .42)
	prop("site", corner_ and step == 9, Vector3(6.0, 0, .5), -.4, .3)
	prop("t_case", menu == "peek", Vector3(4.3, 0, .35), .25, 1.05)
	prop("g_bowl", false)
	prop("g_mash", false)
	for i in pets.size():
		var pet: Node3D = pets[i]
		if !pet.visible:
			continue
		pet.reduced = still
		# Fit large breeds on the furniture, keeping the same proportions between rooms.
		var limit := 1.04 if pets[1].visible else 1.18
		pet.scale = Vector3.ONE * minf(limit, pet.size * 1.3)
		pet.pose = pose if i == 0 or pose in ["sleep", "curl", "crouch", "sit"] else "sit"
		send(i, place, menu == "peek")
	var size: float = pets[0].scale.x if pets.size() else 1.0
	close = clampf(.58 + size * .34, .8, 1.12)


# Shows or hides the blanket where it lies. While it is in the hand it is nowhere else.
func blanket(on: bool, moved := "") -> void:
	if moved != "":
		rug_at.place = moved
	var at := Vector3.ZERO
	var turn := .15
	var big := 1.1
	match rug_at.place:
		"":
			on = false
		"carrier":
			at = props.t_carrier.position + Vector3(0, .094, 0) if props.has("t_carrier") else Vector3.ZERO
			turn = props.t_carrier.rotation.y if props.has("t_carrier") else 0.0
			on = on and props.has("t_carrier") and props.t_carrier.visible
			big = .62
		"bed", "nest":
			at = PLACES[rug_at.place][0] + Vector3(0, -.058, .02)
			turn = PLACES[rug_at.place][1] * .5
			big = .85
		_:
			at = PLACES[rug_at.place][0] + Vector3(0, -.058 if rug_at.place == "pier" else -.02, .02)
	prop("t_rug", on, at, turn, big)


# Walk through the open end, then turn to settle. Larger guests sniff the blanket
# from the threshold. The litter never has to squeeze through in single file.
func walk_in() -> void:
	var crate: Node3D = props.t_carrier
	for i in pets.size():
		var pet: Node3D = pets[i]
		if !pet.visible:
			continue
		if walks[i]:
			walks[i].kill()
		where[i] = "carrier"
		var pair: bool = pets[1].visible
		var outside: bool = pair or pet.scale.x > .98
		var reach: float = (pet.breed.fit[3] + pet.breed.fit[5]) * pet.scale.x
		var side := (.31 if i else -.31) if pair else 0.0
		var facing := crate.rotation.y + PI
		var to := crate.to_global(Vector3(side, 0 if outside else .145, .44 + reach if outside else .025))
		var t := create_tween()
		walks[i] = t
		pet.pose = "stand"
		pet.speed = 0
		t.tween_property(pet, "rotation:y", pet.rotation.y + angle_difference(pet.rotation.y, facing), .34).set_trans(Tween.TRANS_SINE)
		t.tween_callback(func(): pet.speed = pet.position.distance_to(to) / 1.05)
		t.tween_property(pet, "position", to, 1.05)
		t.tween_callback(func():
			pet.speed = 0.0
			pet.pose = "sniff" if outside else "sit"
		)
		if !outside:
			t.tween_property(pet, "rotation:y", .08, .52).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.98).timeout


# Walks, or hops down from the table, to its new place.
func send(i: int, place: String, raised := false) -> void:
	var pet: Node3D = pets[i]
	var to: Vector3 = PLACES[place][0] + (Vector3(0, .24, -.1) if raised else Vector3.ZERO)
	if place == "tub":
		# The smallest stand on a stool under the foam, so the head is over the rim.
		to.y += clampf(.54 - pet.breed.fit[4] * pet.scale.y, 0, .26)
	var yaw: float = PLACES[place][1]
	if place == "pier" and rug_at.place != "pier":
		to.y = 0
	var pair: bool = pets[1].visible
	if pair and stage == "play":
		if i == 1:
			to = Vector3(6.25, .03, .1) if place == "rug" else Vector3(6.65, .03, .25)
			yaw = -1.25
	elif pair:
		var gap := .30 if place in ["bed", "nest", "basket"] else .42
		if place == "pier":
			to += Vector3(0, 0, .31 if i else -.31)
		else:
			to += Vector3(gap if i else -gap, 0, .06 if i else -.04)
		yaw += -.35 if i else .2
	var key := "%s%s%s%.2f" % [place, pair, pet.get_meta("coat", []), to.y]
	if where[i] == key and !fresh:
		return
	var jump: bool = fresh or reduced or where[i] == ""
	where[i] = key
	if walks[i]:
		walks[i].kill()
	pet.speed = 0.0
	if stage == "salon" and !jump:
		# Lifted over by Daria: a small hop onto the spot, so the camera never has to wait.
		pet.rotation.y = yaw
		pet.position = to + Vector3(0, .055, 0)
		var hop := create_tween()
		walks[i] = hop
		hop.tween_property(pet, "position", to, .34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		return
	if jump:
		pet.position = to
		pet.rotation.y = yaw
		return
	if pet.position.y > .5 and Vector2(to.x - pet.position.x, to.z - pet.position.z).length() > 2:
		# Lifted down from the table by Daria, and then the last steps by itself. Never through the furniture.
		pet.position = Vector3(to.x - .25, 0, to.z + .9)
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
	t.tween_property(pet, "rotation:y", pet.rotation.y + angle_difference(pet.rotation.y, atan2(way.x, way.z)) + angle_difference(atan2(way.x, way.z), yaw), .32).set_trans(Tween.TRANS_SINE)


# How far back the camera stands so that the whole animal shows, from the paws on the table to the tips of its ears, with
# room for the line that says what to do. Close to the small ones, a step back for the biggest.
func whole(v: Array) -> float:
	var f: Array = pets[0].breed.fit
	var top: float = PLACES.stand[0].y + (f[4] + f[5] * 1.55) * pets[0].scale.y
	var half: float = v[0].distance_to(v[1]) * tan(deg_to_rad(17))
	return clampf((top - v[1].y - (-.40 if view == "vet" else -.42)) / (half * .78), .82, 1.42)


# How close the vet's hands may be seen: near, but never so near that the eyes of a big one end up behind the sign at the top.
func snug(v: Array, target: Vector3) -> float:
	var f: Array = pets[0].breed.fit
	var top: float = PLACES.stand[0].y + (f[4] + f[5] * 1.45) * pets[0].scale.y * 1.06
	return clampf((top - target.y) / (v[0].distance_to(v[1]) * tan(deg_to_rad(17)) * .74), whole(v) * .56, whole(v))


# The camera glides between the corners of a room and jumps between rooms.
func aim(camera: Camera3D, dt: float) -> void:
	if view in ["fetch", "romp"]:
		view = "fetch" if toying else "romp"
	var v: Array = VIEWS[view]
	var along := look if view in ["fetch", "romp"] else Vector3.ZERO
	var target: Vector3 = v[1].lerp(sore_spot, smoothstep(0, 1, hug)) if view == "vet" else v[1] + along
	var from: Vector3 = target + (v[0] - v[1] if view == "vet" else v[0] + along - target) * (lerpf(whole(v), snug(v, target), smoothstep(0, 1, hug)) if view in ["style", "vet"] else close if view in ["exam", "dock"] else lerpf(1.0, .66, hug) if view == "romp" else lerpf(1.0, .80, hug) if view == "fetch" else 1.0) * near
	var goal := Transform3D(Basis.IDENTITY, from).looking_at(target)
	eye = goal if fresh or reduced else eye.interpolate_with(goal, 1 - exp(-dt * 3.2))
	fresh = false
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.fov = 40 if view in ["fetch", "romp"] else 34
	camera.near = .1
	camera.far = 120
	# The floor where things are put down stays above the panel.
	lift = lerpf(lift, {"fetch": lerpf(-.92, -.30, hug), "romp": lerpf(-.66, -.14, hug), "exam": -.36, "vet": lerpf(-.40, -.06, hug), "dock": -.60, "corner": -.62}.get(view, -.42), 1 - exp(-dt * 3.2) if dt > 0 and !reduced else 1.0)
	camera.v_offset = lift
	camera.global_transform = eye


# Handy points for tools that are put down instead of held.
func drop_at(what: String) -> Vector3:
	match what:
		"mat":
			return Vector3(-.15, .03, .6)
		"carrier":
			return CARRIER[0] + Vector3(0, .14, 0)
		"toy0", "toy1", "toy2":
			return TOYS[int(what[3])]
		"front":
			var f: Array = pets[0].breed.fit
			return pets[0].to_global(Vector3(0, .02, f[3] + f[5] * 1.25))
		"bed":
			return PLACES.bed[0]
		"nest":
			return PLACES.nest[0] + Vector3(0, .1, .3)
	return Vector3.ZERO
