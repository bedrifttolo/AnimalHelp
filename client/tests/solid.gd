extends SceneTree
# Nothing may stand inside something else. Every scene of the story is set up, and each loose thing, person and animal is
# tested against the furniture of the room and against each other with real collision shapes.
const Room = preload("res://views/room.gd")
const Animal = preload("res://views/animal.gd")
const Appearance = preload("res://domain/appearance.gd")
# The blanket is meant to lie on and under things.
const SOFT = ["t_rug"]
var room: Node3D
var wrong := 0


func _initialize() -> void:
	start.call_deferred()


func body(shape: Shape3D, at: Transform3D, name: String) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = name
	var c := CollisionShape3D.new()
	c.shape = shape
	b.add_child(c)
	root.add_child(b)
	b.global_transform = at
	return b


# The outline of a mesh, a little smaller, so touching is not the same as going through.
func hull(m: MeshInstance3D) -> Shape3D:
	var box := m.get_aabb()
	var middle := box.get_center()
	var points: PackedVector3Array = []
	for p in m.mesh.create_convex_shape(true, true).points:
		var q := middle + (p - middle) * .9
		q.y = maxf(q.y, box.position.y + minf(.04 / m.global_basis.get_scale().y, box.size.y * .3))
		points.append(q * m.global_basis.get_scale())
	var s := ConvexPolygonShape3D.new()
	s.points = points
	return s


func capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func start() -> void:
	room = Room.new()
	root.add_child(room)
	for i in 2:
		var pet := Animal.new()
		room.add_child(pet)
		Appearance.apply(pet, 0, false, false, 0)
		pet.visible = i == 0
		room.pets.append(pet)
	await process_frame
	var scenes := []
	for step in 15:
		for care in ["bed", "nest"] if step >= 8 and step < 14 else ["bed"]:
			scenes.append([step, "", care])
	scenes.append([15, "games", "bed"])
	scenes.append([15, "album", "bed"])
	for it: Array in scenes:
		room.fresh = true
		room.update(it[0], it[1], {"care": it[2], "choice": "rug", "home": 0, "feast": "christmas"}, 1, true)
		await process_frame
		check("step %d %s %s" % it)
		await physics_frame
		await physics_frame
		var space := root.get_world_3d().direct_space_state
		for b in root.get_children():
			if b is not StaticBody3D or b.name.begins_with("room"):
				continue
			var ask := PhysicsShapeQueryParameters3D.new()
			ask.shape = b.get_child(0).shape
			ask.transform = b.global_transform
			ask.exclude = [b.get_rid()]
			for hit in space.intersect_shape(ask, 8):
				var pair := [String(b.name), String(hit.collider.name)]
				# In the tub, the bed or the carrier is where the animal is supposed to be.
				if "pet" in pair and (it[0] in [5, 7, 8, 9] or it[0] == 1) and pair.any(func(n): return n.begins_with("room")):
					continue
				if pair[1] < pair[0] and !pair[1].begins_with("room"):
					continue
				wrong += 1
				printerr("ERROR: solid • step %d %s %s: %s goes through %s" % [it[0], it[1], it[2], pair[0], pair[1]])
		for b in root.get_children():
			if b is StaticBody3D:
				b.free()
	if !wrong:
		print("PASS solid • %d scenes, nothing goes through anything" % scenes.size())
	quit(1 if wrong else 0)


func check(_name: String) -> void:
	for id: String in room.sets:
		var m: MeshInstance3D = room.sets[id]
		if m.visible and id not in ["room_view", "room_garden"]:
			body(m.mesh.create_trimesh_shape(), m.global_transform, id)
	for id: String in room.props:
		var m: MeshInstance3D = room.props[id]
		if m.visible and id not in SOFT:
			body(hull(m), Transform3D(m.global_basis.orthonormalized(), m.global_position), id)
	for p: Node3D in [room.ada] + room.folk:
		if p.visible:
			var kneel: bool = p.pose == "kneel"
			body(capsule(.17, .9 if kneel else 1.45), Transform3D(Basis.IDENTITY, p.global_position + Vector3(0, .52 if kneel else .8, 0)), "ada" if p == room.ada else "person%d" % room.folk.find(p))
	for p: Node3D in room.pets:
		if p.visible:
			var f: Array = p.breed.fit
			var big: float = p.scale.x
			var r: float = f[2] * big * .9
			body(capsule(r, maxf(r * 2, (f[3] + f[5]) * 1.3 * big)), Transform3D(p.global_basis.orthonormalized() * Basis(Vector3.RIGHT, PI / 2), p.global_position + Vector3(0, r + .06, 0)), "pet")
