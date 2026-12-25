extends RefCounted
# How people get about on the island: the player's figure, the helpers, visitors and families all walk this way.
# They look ahead and walk in straight lines over open ground, go round houses, furniture and those who stand still, and
# wait a moment for somebody who is passing. If something is in the way after all, they stop, take a step back, remember
# the place and find another way. Whoever gets nowhere says so, and does something else instead of marching on the spot.
const Bodies = preload("res://views/bodies.gd")
# Half the width of a person, and what is kept free beside them.
const WIDE := .27
const ROOM := .31
enum {WALKING, THERE, LOST}


static func walker(body: Node3D) -> Dictionary:
	return {"body": body, "road": [], "best": INF, "delay": 0.0, "tries": 0, "pace": 0.0, "last": Vector2.INF, "real": 1.0, "back": 0.0, "away": Vector2.ZERO, "pause": 0.0, "shun": {}, "clock": 0.0, "goal": Vector2.INF, "pier": false}


static func spot(body: Node3D) -> Vector2:
	return Vector2(body.position.x, body.position.z)


static func halt(w: Dictionary) -> void:
	w.road = []
	w.pace = 0.0
	w.back = 0.0
	w.pause = 0.0
	w.delay = 0.0
	w.best = INF
	w.tries = 0
	w.last = Vector2.INF
	if is_instance_valid(w.body):
		w.body.speed = 0.0


# Those who stand still and have to be walked round: [place, radius].
static func standing(all: Node, me: Node3D) -> Array:
	var list := []
	for b: Array in all.blockers:
		if is_instance_valid(b[0]) and b[0] != me and b[0].visible and (b[2] <= 0 or b[0].speed < .05):
			list.append([Vector2(b[0].position.x, b[0].position.z), minf(b[1], .42)])
	return list


# Nothing solid and nobody standing on the straight line between two places. Where the walk begins somebody may already
# be close, so that only counts if the line goes closer still.
static func clear(all: Node, from: Vector2, to: Vector2, pier: bool, bodies: Array, shun := {}) -> bool:
	var grid: AStarGrid2D = all.grid
	var way := to - from
	var far := way.length()
	if far < .01:
		return true
	var side := way.orthogonal() / far * ROOM
	var steps := ceili(far / .22)
	var in_lanes: bool = all.lanes.has(Vector2i(from.floor())) or all.lanes.has(Vector2i(to.floor()))
	for i in range(1, steps + 1):
		var at := from + way * i / steps
		var cell := Vector2i(at.floor())
		if Bodies.shut(grid, cell, pier) or shun.has(cell) or !in_lanes and all.lanes.has(cell):
			return false
		# The shoulders. Close to the start they may still touch what was beside the walker.
		if i * far / steps > .3 and (Bodies.shut(grid, Vector2i((at + side).floor()), pier) or Bodies.shut(grid, Vector2i((at - side).floor()), pier)):
			return false
	for b: Array in bodies:
		var u := clampf((b[0] - from).dot(way) / (far * far), 0, 1)
		var gap: float = b[0].distance_to(from + way * u)
		if gap < b[1] + WIDE and gap < b[0].distance_to(from) - .05:
			return false
	return true


# Round what stands still and what was bumped into, one tile at a time. Empty when there is no way at all.
static func around(all: Node, w: Dictionary, from: Vector2i, to: Vector2i, bodies: Array) -> Array:
	var grid: AStarGrid2D = all.grid
	if !grid.is_in_boundsv(from) or !grid.is_in_boundsv(to) or grid.is_point_solid(to):
		return []
	var shut: Array[Vector2i] = []
	var road: Array = []
	# First round everybody, then only round what was bumped into, and at last just the plain way. Nobody walks across half
	# the island because somebody stands in the road: then it is better to go there and wait a moment.
	var plain: int = all.route(from, to).size()
	for care in 3:
		var cells: Array = [] if care == 2 else w.shun.keys()
		if care == 0:
			cells += bodies.map(func(b): return Vector2i(b[0].floor()))
		for c: Vector2i in cells:
			if c != from and c != to and grid.is_in_boundsv(c) and !grid.is_point_solid(c):
				grid.set_point_solid(c)
				shut.append(c)
		road = all.route(from, to)
		for c in shut:
			grid.set_point_solid(c, false)
		shut.clear()
		if !road.is_empty() and road.size() <= plain + 9 or cells.is_empty() and care == 1:
			break
	return road.map(func(c): return Vector2(c) + Vector2(.5, .5))


# The whole walk through these places. Straight where it can be, round things where it must. Empty: no way there.
static func plan(all: Node, w: Dictionary, stops: Array) -> bool:
	var here := spot(w.body)
	var bodies := standing(all, w.body)
	var road := []
	# On and off the pier in the middle of it. Ashore to the right, out again on the other side.
	if w.pier and here.y >= 7.9 and stops[0].y < 7.9:
		stops = [Vector2(.48, 7.3)] + stops
	elif w.pier and here.y < 7.3 and stops[0].y >= 7.9:
		stops = [Vector2(-.5, 7.3)] + stops
	var from := here
	for i in stops.size():
		var to: Vector2 = stops[i]
		var last := i == stops.size() - 1
		if !last and Bodies.shut(all.grid, Vector2i(to.floor()), w.pier):
			continue
		if clear(all, from, to, w.pier, bodies, w.shun):
			road.append(to)
			from = to
			continue
		var cells := around(all, w, Vector2i(from.floor()), Vector2i(to.floor()), bodies)
		if cells.is_empty():
			if !last:
				continue
			# On the pier there are no tiles to plan on, only one way.
			if w.pier and (from.y >= 8 or to.y >= 8):
				road.append(to)
				break
			return false
		if cells.size() > 1:
			cells.pop_back()
		cells.append(to)
		# Skip the corners nobody needs.
		var at := from
		while !cells.is_empty():
			var next := 0
			for k in range(mini(cells.size() - 1, 9), 0, -1):
				if clear(all, at, cells[k], w.pier, bodies, w.shun):
					next = k
					break
			at = cells[next]
			road.append(at)
			cells = cells.slice(next + 1)
		from = to
	w.road = road
	w.goal = stops[-1]
	w.best = INF
	w.delay = 0.0
	w.last = Vector2.INF
	return !road.is_empty()


static func go(all: Node, w: Dictionary, dt: float, top: float, near := .12) -> int:
	var body: Node3D = w.body
	var here := spot(body)
	w.clock += dt
	if w.last != Vector2.INF and dt > 0:
		w.real = lerpf(w.real, w.last.distance_to(here) / dt, minf(1, dt * 9))
	w.last = here
	for c: Vector2i in w.shun.keys():
		if w.shun[c] < w.clock:
			w.shun.erase(c)
	if w.pause > 0:
		w.pause -= dt
		body.speed = 0.0
		w.pace = 0.0
		return WALKING
	if w.back > 0:
		# A step back, with the eyes still on what was in the way.
		w.back -= dt
		var to: Vector2 = here + w.away * dt * .85
		if !Bodies.shut(all.grid, Vector2i((to + w.away * WIDE).floor()), w.pier):
			body.position.x = to.x
			body.position.z = to.y
			body.speed = .85
		else:
			body.speed = 0.0
			w.back = 0.0
		if w.back <= 0:
			body.speed = 0.0
			w.pause = .18
			if !plan(all, w, [w.goal]):
				return LOST
		return WALKING
	while w.road.size() > 1 and (here.distance_to(w.road[0]) < .22 or here.distance_to(w.road[1]) <= w.road[0].distance_to(w.road[1]) - .05 and here.distance_to(w.road[0]) < .6):
		w.road.remove_at(0)
		w.best = INF
	if w.road.is_empty():
		body.speed = 0.0
		return THERE
	var way: Vector2 = w.road[0] - here
	var far := way.length()
	if w.road.size() == 1 and far < near:
		w.road = []
		w.tries = 0
		w.pace = 0.0
		body.speed = 0.0
		return THERE
	if far < w.best - .05:
		w.best = far
		w.delay = 0.0
	else:
		w.delay += dt
	if w.delay > .42:
		w.delay = 0.0
		w.best = INF
		w.tries += 1
		return bump(all, w, here, way / maxf(far, .001))
	# Slows down in front of the place, and in a sharp turn.
	var turn := absf(angle_difference(body.rotation.y, atan2(way.x, way.y)))
	var wanted := minf(top, .35 + far * 2.2) if w.road.size() == 1 else top
	w.pace = move_toward(w.pace, wanted * (1.0 - .6 * smoothstep(.7, 2.2, turn)), dt * 5.0)
	var step := way / maxf(far, .001) * minf(far, dt * w.pace)
	body.position.x += step.x
	body.position.z += step.y
	# The legs follow the ground that is really covered. Nobody marches on the spot.
	body.speed = w.pace if w.real > w.pace * .6 and w.delay < .15 else minf(w.pace, w.real * 1.2) if w.real > .12 else 0.0
	body.rotation.y = lerp_angle(body.rotation.y, atan2(way.x, way.y), 1 - exp(-dt * 9))
	return WALKING


# Something is in the way. Somebody who is on the move is let past; everything else is walked round.
static func bump(all: Node, w: Dictionary, here: Vector2, way: Vector2) -> int:
	w.body.speed = 0.0
	w.pace = 0.0
	if w.tries > 6:
		w.tries = 0
		return LOST
	for b: Array in all.blockers:
		if !is_instance_valid(b[0]) or b[0] == w.body or !b[0].visible:
			continue
		var to := Vector2(b[0].position.x, b[0].position.z) - here
		if to.length() < b[1] + WIDE + .45 and to.dot(way) > 0 and b[2] > 0 and b[0].speed > .1 and w.tries % 3 == 1:
			w.pause = .7
			return WALKING
	var ahead := Vector2i((here + way * .62).floor())
	if ahead != Vector2i(here.floor()) and ahead != Vector2i(Vector2(w.goal).floor()):
		w.shun[ahead] = w.clock + 6.0
	# Away from it, a little to the side that has room.
	var side := way.orthogonal()
	if Bodies.shut(all.grid, Vector2i((here - way * .5 + side * .5).floor()), w.pier):
		side = -side
	w.away = (-way + side * .5).normalized()
	w.back = .34
	return WALKING
