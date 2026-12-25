extends Node
# Keeps everyone on the island apart. Each animal and person is a circle that walls, furniture and the others push away,
# so nobody walks through anybody, and a big dog does not stand with its nose inside a house.
const WALL = .96
const SLIM = .34
const BIN = 1.25 # Wider than the largest pair of radii including clearance.
var game: Node
var place: Dictionary = {}
# Those who are where they are on purpose, like in a basket, are left alone.
# Each one: who, radius, weight, what is open to them (see shut), and how far from a wall they keep.
var movers: Array = []


func _ready() -> void:
	process_priority = 20


static func girth(pet: Dictionary) -> float:
	var f: Array = pet.node.breed.fit
	return clampf((f[3] + f[5]) * .62 * pet.node.scale.x, .24, .56)


func gather() -> void:
	movers.clear()
	for pet: Dictionary in game.residents.pets:
		if pet.abed or !pet.visit.is_empty() or game.residents.pals.planted(pet) or !pet.goal.is_empty() and pet.goal.get("on", false) and pet.path.is_empty() or pet.node.position.y > .1:
			movers.append([pet.node, girth(pet), 0.0])
		elif pet.course and game.residents.jumping(pet):
			# The bar is a wall for everybody but the one who is about to jump it.
			movers.append([pet.node, girth(pet), 1.0, Vector2i(game.residents.course.jump.floor()), SLIM])
		elif !pet.path.is_empty():
			# On the move it is long and narrow along the wall. Its nose comes no nearer when it stops.
			movers.append([pet.node, girth(pet), 1.0, false, SLIM])
		elif !pet.pal.is_empty():
			# Waiting for a friend to play with: the friend may come close.
			movers.append([pet.node, girth(pet) * .72, 1.0])
		else:
			movers.append([pet.node, girth(pet), 1.0])
	for l: Dictionary in game.residents.litters:
		for node: Node3D in l.pups + l.guests:
			movers.append([node, .2, 0.0])
	var work: Node = game.work
	if work.me:
		movers.append([work.me, .27, .7])
	for i: int in work.team:
		movers.append([work.team[i].body, .27, .7])
	# Visitors stand in line and builders stand by the door: the others go round them. On their way they step aside too,
	# and they are the only ones with business on the pier.
	for g: Dictionary in work.guests.values() + work.kin:
		if g.at == "walk":
			movers.append([g.body, .27, .5, true])
		elif g.at == "home":
			movers.append([g.body, .27, 0.0])
	for key: String in work.builders:
		movers.append([work.builders[key], .27, 0.0])


func _process(dt: float) -> void:
	if !game or !game.residents.visible:
		return
	apart(dt)


# The pier is wall for the animals and open (true) for those who come and go by boat. One cell can be open to one animal.
static func shut(grid: AStarGrid2D, c: Vector2i, open: Variant = false) -> bool:
	if open is Vector2i:
		if c == open:
			return false
	elif open and c.y >= 8 and c.x >= -1 and c.x <= 0:
		# The pier. The beach further east goes just as far out, and that is ordinary ground.
		return c.y > 11
	return !grid.is_in_boundsv(c) or grid.is_point_solid(c)


# Project the proposed step onto free ground, including the rounded corners.
# Restrict the radius to half a tile so the widest dog can still use a narrow path.
func clear_walls(grid: AStarGrid2D, at: Vector2, to: Vector2, radius: float, open: Variant = false) -> Vector2:
	var pier: bool = open is bool and open
	var cell := Vector2i(to.floor())
	if !grid.is_in_boundsv(cell) and !pier:
		return at
	if shut(grid, cell, open):
		cell = Vector2i(at.floor())
		to = at
		if !grid.is_in_boundsv(cell) and !pier:
			return at
		if shut(grid, cell, open):
			# A layout change can put an obstacle under a moving actor.
			var best := INF
			for r in range(1, 8):
				for x in range(-r, r + 1):
					for z in range(-r, r + 1):
						var free := cell + Vector2i(x, z)
						if shut(grid, free, open):
							continue
						var a := Vector2(free)
						var spot := at.clamp(a + Vector2.ONE * radius, a + Vector2.ONE * (1 - radius))
						if spot.distance_squared_to(at) < best:
							best = spot.distance_squared_to(at)
							to = spot
				if best < INF:
					return to
			return at
	for x in range(-1, 2):
		for z in range(-1, 2):
			var c := cell + Vector2i(x, z)
			if !(x or z) or !shut(grid, c, open):
				continue
			var near := to.clamp(Vector2(c), Vector2(c) + Vector2.ONE)
			var diff := to - near
			var far := diff.length_squared()
			if far < radius * radius:
				var direction := diff.normalized() if far > 0 else -Vector2(x, z).normalized()
				to = near + direction * radius
	return to


func apart(dt: float) -> void:
	gather()
	game.residents.blockers = movers
	place.clear()
	for i in movers.size():
		var p: Vector3 = movers[i][0].position
		var cell := Vector2i(floori(p.x / BIN), floori(p.z / BIN))
		if !place.has(cell):
			place[cell] = []
		place[cell].append(i)
	var most := dt * 2.0
	var grid: AStarGrid2D = game.residents.grid
	var truck: Node3D = game.work.van if game.work.van and game.work.van.visible else null
	for i in movers.size():
		var it: Array = movers[i]
		if it[2] <= 0:
			continue
		var node: Node3D = it[0]
		var at := Vector2(node.position.x, node.position.z)
		var cell := Vector2i(floori(at.x / BIN), floori(at.y / BIN))
		var push := Vector2.ZERO
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var c := cell + Vector2i(dx, dz)
				for j: int in place.get(c, []):
					if j == i:
						continue
					var o: Array = movers[j]
					var way := at - Vector2(o[0].position.x, o[0].position.z)
					var room: float = it[1] + o[1] + .12
					var far := way.length_squared()
					if far < room * room:
						far = sqrt(far)
						# When two actors spawn together, give them opposite directions and keep the full overlap.
						var away := way / far if far > .001 else Vector2.from_angle((i + j) * 2.4) * signf(i - j)
						push += (away + away.orthogonal() * .4) * (room - far) * it[2] / (it[2] + o[2])
		if truck and absf(at.x - truck.position.x + 1.2) < 2.6 and absf(at.y - truck.position.z) < 1.3:
			push.y += (1.3 if at.y >= truck.position.z else -1.3) - (at.y - truck.position.z)
		var to := at + push.limit_length(minf(.36, most * (1 + minf(2, push.length() * 5))))
		to = clear_walls(grid, at, to, minf(it[4] if it.size() > 4 else .49, it[1] * WALL), it[3] if it.size() > 3 else false)
		if to != at:
			node.position.x = to.x
			node.position.z = to.y
