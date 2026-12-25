extends RefCounted
# One way to jump, the same on the course, on the island and in the playroom. The body falls the way things fall, so a high
# jump takes longer than a low one and nothing slides through the air. animal.gd turns the numbers into legs, back and head:
#   ready   crouches with the weight on the hind legs, lifts the front and pushes off while the hind paws stay where they are
#   air     nose up on the way up, all paws tucked over the top, front paws reaching for the ground on the way down
#   land    front paws first, then the hind legs swing in under the body
const G := 9.0
const READY := .24
const LAND := .20
const PRESS := .17
const SINK := .085
enum { CROUCH, AIR, TOUCH, SETTLE, DONE }


# high: how far over the lowest of the two ends. It always clears the highest one. pause: wiggles first, like a cat that aims.
static func plan(node: Node3D, to: Vector3, high: float, pause := 0.0) -> Dictionary:
	var from := node.position
	var way := Vector2(to.x - from.x, to.z - from.z)
	var far := way.length()
	var top := maxf(maxf(from.y, to.y) + .15, minf(from.y, to.y) + high)
	var up := sqrt(2 * (top - from.y) / G)
	var down := sqrt(2 * (top - to.y) / G)
	var pace: float = node.speed
	var ready := .13 if pace > 1 else READY
	# A little of the way is covered while the paws are on the ground, both when it pushes off and when it lands.
	var push := minf(far * .22, pace * ready) if pace > 1 else minf(far * .10, .10)
	var rest := minf(far * .10, .11)
	var over := (far - push - rest) / (up + down)
	return {
		"from": from, "to": to, "way": way / far if far > .001 else Vector2.ZERO, "far": far, "top": top, "up": up, "down": down, "pace": pace if pace > 1 else 0.0,
		"ready": ready, "push": push, "rest": rest, "over": over, "dash": smoothstep(.1, 1.2, over), "pause": pause, "t": -pause, "touched": false
	}


static func lean(over: float, vy: float) -> float:
	return clampf(atan2(vy, maxf(over, 1.3)) * .56, -.52, .52) * smoothstep(.1, 1.2, over)


# One step on. Says TOUCH once, when the front paws reach the ground, and DONE when the body has come to rest.
static func go(node: Node3D, j: Dictionary, dt: float) -> int:
	j.t += dt
	var t: float = j.t
	var big := maxf(.05, node.scale.x)
	node.speed = 0.0
	if t < 0:
		node.pose = "wiggle"
		return CROUCH
	node.pose = "stand"
	node.dash = j.dash
	var air: float = j.up + j.down
	var gone := 0.0
	var y: float = j.from.y
	var said := CROUCH
	if t < j.ready:
		var u: float = t / j.ready
		var off := smoothstep(.5, 1, u)
		node.speed = j.pace
		node.squat = Vector2(.62, .50) * smoothstep(0, .5, u) * (1 - smoothstep(.6, 1, u)) - Vector2(.10, 0) * off
		node.rise = 1.0
		node.lean = lean(j.over, G * j.up) * off
		node.aloft = Vector2(0, off)
		gone = j.push * (u if j.pace > 0 else u * u * u)
		node.plant = Vector2(-gone if j.pace == 0 else 0.0, 0) / big
	elif t < j.ready + air:
		said = AIR
		var a: float = t - j.ready - j.up
		y = j.top - .5 * G * a * a
		node.rise = clampf(-a / (j.up if a < 0 else j.down), -1, 1)
		node.lean = lean(j.over, -G * a)
		node.squat = Vector2.ZERO
		node.aloft = Vector2(smoothstep(1, .84, node.rise), 1 - smoothstep(-.70, -1, node.rise))
		node.plant = Vector2(-j.push if j.pace == 0 else 0.0, j.rest) / big
		gone = j.push + j.over * (t - j.ready)
	else:
		var u := minf(1, (t - j.ready - air) / LAND)
		said = SETTLE if j.touched else TOUCH
		if !j.touched:
			j.touched = true
			node.land(clampf(G * j.down / 3.2, .35, 1.15))
		var left: float = j.rest * pow(1 - u, 2.2)
		y = j.to.y
		node.rise = -1.0
		node.lean = lean(j.over, -G * j.down) * (1 - smoothstep(0, .75, u))
		node.aloft = Vector2(1 - smoothstep(.1, .8, u), 0)
		node.plant = Vector2(0, left) / big
		gone = j.far - left
		if u >= 1:
			said = DONE if said == SETTLE else TOUCH
	node.position = Vector3(j.from.x + j.way.x * gone, y, j.from.z + j.way.y * gone)
	return said


# Up and down on something soft: pressed into it, up with loose legs, and down again. t runs from when the paws touch.
static func bounce(node: Node3D, base: float, high: float, t: float) -> int:
	node.speed = 0.0
	node.pose = "stand"
	node.dash = 0.0
	node.lean = 0.0
	node.plant = Vector2.ZERO
	if t < PRESS:
		var sunk := sin(PI * t / PRESS)
		node.position.y = base - SINK * sunk
		node.squat = Vector2(.55, .55) * sunk
		node.aloft = Vector2.ZERO
		return SETTLE
	var up := sqrt(2 * high / G)
	var r := 1 - (t - PRESS) / up
	node.squat = Vector2.ZERO
	node.rise = clampf(r, -1, 1)
	node.aloft = Vector2.ONE * minf(smoothstep(1, .8, r), 1 - smoothstep(-.75, -1, r))
	node.position.y = base + high * maxf(0, 1 - r * r)
	return DONE if r <= -1 else AIR


static func length(high: float) -> float:
	return PRESS + 2 * sqrt(2 * high / G)
