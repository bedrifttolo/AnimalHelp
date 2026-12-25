extends RefCounted
# Playing with toys by hand. The player throws, drags, dangles or pulls; the animal runs, pounces, bites and tugs back.
# Every movement goes through a speed or a spring, so nothing ever jumps from one place to another.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const AREA = Vector2(3.05, 1.24)
# Behind the friend stand the pit and the tunnel, so the toy stops a little earlier that way.
const BACK = .72
var room: Control
var how := ""
var mode := ""
var fun := 0.0
var home := Vector3.ZERO
var turn := 0.0
var speed := Vector3.ZERO
var last := Vector3.ZERO
var pull := Vector3.ZERO
var time := 0.0
var rest := 0.0
var held := false
var count := 0
var far_out := false


func say(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func begin(kind: String) -> void:
	how = kind
	mode = "hand"
	fun = 0.0
	time = 0.0
	rest = 0.0
	count = 0
	held = false
	far_out = false
	speed = Vector3.ZERO
	pull = Vector3.ZERO
	var place: Array = room.game.room.PLACES.play
	home = place[0]
	turn = place[1]
	room.game.actor.grip = false
	room.toy.scale = Vector3.ONE * fitting() * (1.0 if how not in ["splash", "bat"] else 1.2)
	room.toy.rotation = Vector3.ZERO
	room.toy.global_position = home + Vector3(.75, .5, .35)
	last = room.toy.global_position
	if how == "splash":
		# Water toys belong in the pool: the friend runs over first, and the toy already floats there.
		mode = "enter"
		room.toy.global_position = afloat(Vector3.ZERO)
		room.gym.visit("p_pool", true)


# On the water, inside the rim.
func afloat(off: Vector3) -> Vector3:
	var pool: Array = room.gym.thing("p_pool")
	var flat := Vector2(off.x, off.z).limit_length(.62)
	return pool[3] + Vector3(flat.x, .30, flat.y)


func away() -> void:
	var pet: Node3D = room.game.actor
	if how == "splash":
		room.gym.away()
	pet.grip = false
	pet.speed = 0.0
	pet.position = home
	pet.rotation.y = turn


func guide() -> String:
	if mode in ["win", "home"]:
		return say("For en lek!", "What a game!")
	match how:
		"chase", "roll":
			return say("Sveip for å kaste!", "Flick to throw!") if mode == "hand" else say("Hent!", "Fetch!")
		"tug":
			return say("Hold leken ved munnen", "Hold the toy by the mouth") if mode == "hand" else say("Dra frem og tilbake!", "Pull back and forth!")
		"bat":
			return say("La leken dingle foran potene", "Dangle the toy by the paws")
		"hunt":
			return say("Løp med leken, og stopp så brått", "Run the toy along, then stop short")
		"splash":
			return say("Dra leken rundt i vannet", "Lead the toy through the water") if mode != "enter" else say("Uti med oss!", "In we go!")
	return say("Hold leken ved munnen", "Hold the toy by the mouth")


func grab() -> void:
	held = true


func let_go() -> void:
	held = false
	if mode == "hand" and how in ["chase", "roll"]:
		# A flick gives it speed. Dropped gently it just falls.
		speed = Vector3(clampf(speed.x, -6.2, 6.2), clampf(absf(speed.x) * .45 + 1.0, 1.0, 2.6) * (1.0 if how == "chase" else .25), clampf(speed.z, -2.5, 2.5))
		mode = "fly"
		rest = 0.0
		room.game.actor.grip = false


# The finger on the floor, or in the air just in front of the animal.
func ground(height: float) -> Vector3:
	var cam: Camera3D = room.game.camera
	var from := cam.project_ray_origin(room.finger)
	var way := cam.project_ray_normal(room.finger)
	var p := from + way * ((height - from.y) / minf(way.y, -.02))
	return Vector3(clampf(p.x, home.x - AREA.x, home.x + AREA.x), height, clampf(p.z, home.z - BACK, home.z + AREA.y))


func air() -> Vector3:
	var p: Vector3 = room.under(room.finger)
	return Vector3(clampf(p.x, home.x - AREA.x - .3, home.x + AREA.x + .3), clampf(p.y, .1, 1.9), clampf(p.z, home.z - .1, home.z + .9))


func face(to: Vector3, dt: float, quick := 7.0) -> void:
	var pet: Node3D = room.game.actor
	var way := to - pet.position
	if Vector2(way.x, way.z).length() > .08:
		swing(atan2(way.x, way.z), dt, quick)


# Turns softly, and never faster than a real animal could.
func swing(to: float, dt: float, quick: float) -> void:
	var pet: Node3D = room.game.actor
	var off := angle_difference(pet.rotation.y, to)
	pet.rotation.y += clampf(off * (1 - exp(-dt * quick)), -7.5 * dt, 7.5 * dt)


# Runs there, slows down at the end, and says when it has come.
func run(to: Vector3, pace: float, dt: float, near := .08) -> bool:
	var pet: Node3D = room.game.actor
	var way := Vector3(to.x - pet.position.x, 0, to.z - pet.position.z)
	var left := way.length()
	if left < near:
		pet.speed = 0.0
		return true
	face(to, dt, 9)
	pet.pose = "stand"
	var turn_left := absf(angle_difference(pet.rotation.y, atan2(way.x, way.z)))
	pet.speed = move_toward(pet.speed, minf(pace, left * 5 + .25) * (1.0 - smoothstep(.45, 1.6, turn_left)), dt * 9)
	pet.position += way / left * minf(left, pet.speed * dt)
	pet.position.y = lerpf(pet.position.y, home.y, 1 - exp(-dt * 12))
	return false


func mouth() -> Vector3:
	return room.game.actor.spot("bite")


# The middle of the toy, whatever shape it has, is what the jaws hold.
func middle() -> Vector3:
	return room.toy.global_basis * room.toy.get_aabb().get_center()


# As big as this animal can carry.
func fitting() -> float:
	var pet: Node3D = room.game.actor
	var box: Vector3 = room.toy.get_aabb().size
	var longest := maxf(box.x, maxf(box.y, box.z))
	var slim := (box.x + box.y + box.z - longest) / 2 < longest * .6
	return pet.breed.fit[5] * pet.scale.x * (2.3 if slim else 1.25) / maxf(.01, longest)


func carry(dt: float, quick := 30.0) -> void:
	var toy: Node3D = room.toy
	# Close to the jaws it follows them tightly; from the floor it is lifted, never sucked in.
	var way := mouth() - middle() - toy.global_position
	toy.global_position += (way * (1 - exp(-dt * quick))).limit_length(dt * (3.2 if mode == "catch" else 5.5))
	toy.rotation = Vector3(0, lerp_angle(toy.rotation.y, room.game.actor.rotation.y + PI / 2, 1 - exp(-dt * 10)), 0)


func snap(crumbs := false) -> void:
	var pet: Node3D = room.game.actor
	pet.bite = .42
	room.game.fx.play("squeak")
	if crumbs:
		room.spray("tufts", mouth(), Color("f3ead8"))


func gain(more: float) -> void:
	var before := fun
	fun = minf(1, fun + more)
	room.stuck = 0.0
	if int(before * 4) != int(fun * 4):
		room.game.fx.fly("u_heart", 1, room.spot("ear"), room.spot("ear") - Vector2(randf_range(-60, 60), 100))
	if fun >= 1 and mode != "win":
		mode = "win"
		rest = 0.0
		room.game.fx.play("goal")


func move(dt: float) -> void:
	# A slow frame makes the game a little slower, never a jump.
	dt = minf(dt, .045)
	time += dt
	rest += dt
	var pet: Node3D = room.game.actor
	if how == "splash" and mode in ["enter", "leave"]:
		room.gym.move(dt)
		bob(dt, afloat(room.toy.global_position - room.gym.thing("p_pool")[3]) if mode == "enter" else room.toy.global_position)
		if mode == "enter" and room.gym.waiting:
			mode = "hand"
			time = 0.0
			rest = 0.0
		return
	if how == "splash":
		room.gym.still(dt)
	if mode == "win":
		# One last wild shake, then back to the spot it came from.
		if how in ["splash", "bat"]:
			pet.pose = "shake" if how == "splash" else "bow"
			if how == "splash":
				bob(dt, room.toy.global_position)
			else:
				room.toy.global_position = room.toy.global_position.lerp(Vector3(room.toy.global_position.x, .1, room.toy.global_position.z), 1 - exp(-dt * 6))
		else:
			pet.grip = true
			pet.pose = "thrash"
			carry(dt)
		pet.speed = 0.0
		if rest > 1.3:
			mode = "home"
			rest = 0.0
			pet.grip = false
			pet.joy = 1.0
			if how == "splash":
				mode = "leave"
				room.gym.come_home(func(): mode = "home")
		return
	if mode == "home":
		room.toy.scale = room.toy.scale.lerp(Vector3.ONE * .001, 1 - exp(-dt * 8))
		if run(home, 1.3, dt, .04):
			swing(turn, dt, 8)
			if absf(angle_difference(pet.rotation.y, turn)) < .05:
				room.toy.visible = false
				pet.pose = "sit"
				room.finish()
		return
	match how:
		"chase", "roll":
			fetch(dt)
		"tug":
			tug(dt)
		"bat":
			dangle(dt)
		"hunt":
			hunt(dt)
		"splash":
			splash(dt)
		_:
			gnaw(dt)


# Throw, run, catch, bring it back, three times.
func fetch(dt: float) -> void:
	var pet: Node3D = room.game.actor
	var toy: Node3D = room.toy
	match mode:
		"hand":
			var to := air() if held else home + Vector3(.75, .34 + .04 * sin(time * 2.6), .4)
			var before := toy.global_position
			toy.global_position = toy.global_position.lerp(to, 1 - exp(-dt * (20 if held else 5)))
			if held:
				speed = speed.lerp((toy.global_position - before) / maxf(dt, .001), 1 - exp(-dt * 14))
			face(toy.global_position, dt)
			pet.pose = "wiggle" if held else "bow"
			pet.speed = 0.0
		"fly":
			speed.y -= 7.5 * dt
			var p := toy.global_position + speed * dt
			var low := .12
			if p.y < low:
				p.y = low
				if speed.y < -.6:
					room.game.fx.play("pop")
				speed = Vector3(speed.x * .82, -speed.y * (.52 if how == "chase" else .1), speed.z * .82)
				if absf(speed.y) < .35:
					speed.y = 0
			for axis in ["x", "z"]:
				var over: float = p[axis] - home[axis]
				var wide: float = AREA.x + .25 if axis == "x" else AREA.y if over > 0 else BACK
				if absf(over) > wide:
					# Rolls back in from the edge instead of being moved there.
					if signf(speed[axis]) == signf(over):
						speed[axis] *= -.5
					p[axis] = move_toward(p[axis], home[axis] + wide * signf(over), dt * 1.5)
			if p.y <= low + .01:
				speed.x = move_toward(speed.x, 0, dt * 1.6)
				speed.z = move_toward(speed.z, 0, dt * 1.6)
			toy.global_position = p
			toy.rotation.z -= speed.x * dt * 5
			if rest > .28:
				var way := (p - pet.position) * Vector3(1, 0, 1)
				if run(p - way.normalized() * .34, 3.45, dt, .14) and p.y < .5:
					mode = "catch"
					rest = 0.0
					snap()
			else:
				face(p, dt)
		"catch":
			pet.speed = 0.0
			pet.pose = "bow"
			if rest > .14:
				pet.grip = true
				carry(dt, 24)
			if rest > .45:
				mode = "bring"
				rest = 0.0
		"bring":
			carry(dt)
			if run(home, 2.3, dt, .06):
				face(home + Vector3(sin(turn), 0, cos(turn)), dt, 8)
				if rest > .5 and absf(angle_difference(pet.rotation.y, turn)) < .3:
					pet.grip = false
					pet.joy = .8
					mode = "hand"
					rest = 0.0
					held = false
					speed = Vector3.ZERO
					gain(.34)


# It bites on, and pulls back harder the more the finger pulls.
func tug(dt: float) -> void:
	var pet: Node3D = room.game.actor
	var toy: Node3D = room.toy
	if mode == "hand":
		offer(dt)
		if held and room.finger.distance_to(room.spot("bite")) < 90:
			mode = "on"
			rest = 0.0
			snap()
		return
	var want := Vector3.ZERO
	if held:
		var off: Vector2 = room.finger - room.spot("bite")
		var u := clampf(off.length() / 220.0, 0, 1)
		want = (air() - mouth()).limit_length(.26) * u
		if u > .55:
			gain(dt * .16)
			if !far_out:
				far_out = true
				gain(.07)
				room.game.fx.play("squeak")
		elif u < .32:
			far_out = false
	else:
		want = Vector3(sin(time * 3) * .05, 0, 0)
	if mode == "win":
		return
	pull = pull.lerp(want, 1 - exp(-dt * 7))
	# It braces its legs and gives a little ground, then takes it back.
	var back := Vector3(sin(turn), 0, cos(turn)) * -.10 * absf(sin(time * 2.1)) * float(held)
	pet.position = pet.position.lerp(home + pull * Vector3(.8, 0, .8) + back, 1 - exp(-dt * 6))
	face(mouth() + pull * 3 + Vector3(sin(turn), 0, cos(turn)), dt, 3)
	pet.grip = true
	pet.pose = "tug" if held else "chew"
	pet.speed = 0.0
	toy.global_position = toy.global_position.lerp(mouth() - middle() + pull * .25, 1 - exp(-dt * 26))
	toy.rotation = Vector3(0, lerp_angle(toy.rotation.y, pet.rotation.y + PI / 2, 1 - exp(-dt * 9)), pull.y * 1.5)


func offer(dt: float) -> void:
	var pet: Node3D = room.game.actor
	var to := air() if held else home + Vector3(.75, .5 + .04 * sin(time * 2.6), .4)
	room.toy.global_position = room.toy.global_position.lerp(to, 1 - exp(-dt * (18 if held else 5)))
	face(room.toy.global_position + Vector3(0, 0, .5), dt, 4)
	pet.pose = "beg" if held and room.toy.global_position.y > .9 else "sit"
	pet.speed = 0.0


# Three good bites from the hand, and then down on the floor to gnaw.
func gnaw(dt: float) -> void:
	var pet: Node3D = room.game.actor
	if mode == "hand":
		offer(dt)
		if held and room.finger.distance_to(room.spot("bite")) < 95:
			if rest > .62:
				rest = 0.0
				count += 1
				snap(true)
				gain(.17)
				if count >= 3:
					mode = "gnaw"
		return
	pet.pose = "chew"
	pet.grip = true
	carry(dt)
	if int(rest * 2.4) != int((rest - dt) * 2.4):
		room.game.fx.play("crunch")
		room.spray("tufts", mouth(), Color("f3ead8"))
	gain(dt * .2)


# It hangs in a string from the finger and swings when it is hit.
func dangle(dt: float) -> void:
	var pet: Node3D = room.game.actor
	var toy: Node3D = room.toy
	var hook := (air() if held else home + Vector3(.55, 1.05, .45)) + Vector3(0, -.12, 0)
	speed += ((hook - toy.global_position) * 90 - speed * 9) * dt
	speed = speed.limit_length(6)
	toy.global_position += speed * dt
	toy.rotation = Vector3(speed.z * .15, 0, -speed.x * .15)
	face(toy.global_position + Vector3(0, 0, .3), dt, 5)
	pet.speed = 0.0
	var way := toy.global_position - pet.position
	var reach: bool = Vector2(way.x, way.z).length() < .95 and way.y < 1.15
	pet.gaze = pet.gaze.lerp(Vector2(0, -.25 if way.y > .7 else 0.0), 1 - exp(-dt * 6))
	pet.pose = "box" if reach and held else "beg" if held else "sit"
	if reach and held and rest > .42:
		rest = 0.0
		count += 1
		speed += Vector3((1 if count % 2 else -1) * 2.2, 1.0, .5)
		room.game.fx.play("pop")
		if count % 4 == 0:
			pet.bite = .4
		gain(.085)


# The toy scurries over the floor. When it stops, the hunter leaps.
func hunt(dt: float) -> void:
	var pet: Node3D = room.game.actor
	var toy: Node3D = room.toy
	match mode:
		"hand":
			var to := ground(.10) if held else toy.global_position * Vector3(1, 0, 1) + Vector3(0, .10, 0)
			var way := to - toy.global_position
			var go := way.limit_length(2.4 * dt) if toy.global_position.y < .2 else way * (1 - exp(-dt * 10))
			toy.global_position += go
			var pace := go.length() / maxf(dt, .001)
			if pace > .2:
				toy.rotation.y = lerp_angle(toy.rotation.y, atan2(go.x, go.z), 1 - exp(-dt * 12))
			toy.rotation.z = sin(time * 26) * .10 * minf(1, pace)
			face(toy.global_position, dt, 6)
			pet.speed = 0.0
			pet.pose = "wiggle" if rest > .7 else "crouch"
			if held and pace > .35:
				count += 1
				far_out = true
				if count % 16 == 0:
					room.game.fx.play("leaf")
			elif rest > 1.2 and far_out:
				# Stopped. Now!
				mode = "leap"
				rest = 0.0
				last = pet.position
				pull = toy.global_position
		"leap":
			var u := minf(1, rest / .36)
			var way := (pull - last) * Vector3(1, 0, 1)
			var to := last + way.normalized() * maxf(0, way.length() - .30)
			var at := last.lerp(to, smoothstep(0, 1, u))
			pet.position = Vector3(at.x, home.y + sin(u * PI) * .30, at.z)
			pet.pose = "bow"
			if u >= 1:
				mode = "bite"
				rest = 0.0
				snap()
				pet.joy = 0.0
				room.game.fx.burst(room.game.camera.unproject_position(toy.global_position), Look.GOLD, 8)
		"bite":
			pet.position.y = home.y
			pet.grip = true
			carry(dt, 20)
			pet.pose = "bow" if rest < .3 else "thrash"
			if rest > 1.3:
				gain(.34)
				if mode != "win":
					# It slips away again.
					pet.grip = false
					mode = "hand"
					rest = 0.0
					far_out = false


# Rocks on the small waves.
func bob(dt: float, to: Vector3) -> void:
	var toy: Node3D = room.toy
	var up := Vector3(0, .018 * sin(time * 3.1), 0)
	toy.global_position = toy.global_position.lerp(to + up, 1 - exp(-dt * 9))
	toy.rotation = Vector3(.07 * sin(time * 2.3), toy.rotation.y, .09 * sin(time * 2.9))


# The toy is led through the water, and the friend in the pool goes for it.
func splash(dt: float) -> void:
	var pet: Node3D = room.game.actor
	var toy: Node3D = room.toy
	var pool: Vector3 = room.gym.thing("p_pool")[3]
	var off := toy.global_position - pool
	if held:
		var cam: Camera3D = room.game.camera
		var from := cam.project_ray_origin(room.finger)
		var ray := cam.project_ray_normal(room.finger)
		off = from + ray * ((pool.y + .30 - from.y) / minf(ray.y, -.02)) - pool
	var to := afloat(off)
	# Never into the animal itself: it slips along in front of the chest.
	var gap := to - pet.position
	gap.y = 0
	var room_: float = .40 * pet.scale.x + .14
	if gap.length() < room_:
		to = pet.position + (gap.normalized() if gap.length() > .02 else Vector3(sin(pet.rotation.y), 0, cos(pet.rotation.y))) * room_ + Vector3(0, to.y - pet.position.y, 0)
	var before := toy.global_position
	bob(dt, to)
	var moved := (toy.global_position - before).length()
	if moved > .004:
		toy.rotation.y = lerp_angle(toy.rotation.y, atan2(-(toy.global_position - before).z, (toy.global_position - before).x), 1 - exp(-dt * 6))
	face(toy.global_position, dt, 5)
	pet.speed = 0.0
	if held:
		pet.pose = "bow" if fmod(time, 1.6) > .8 else "box"
		pet.joy = .3
		if rest > .7:
			rest = 0.0
			pet.bite = .4
			room.gym.splash(1.0)
		if !room.cat():
			pet.state.wet = minf(.8, pet.state.wet + dt * .25)
			pet.paint()
		gain(dt * .24)
	else:
		pet.pose = "look"


# The hand shows the movement while the toy waits.
func paint(on: Control) -> void:
	if !room.game.drag_hints or time > 5 or held or mode != "hand" and !(how == "tug" and mode == "on"):
		return
	var cam: Camera3D = room.game.camera
	var from := cam.unproject_position(room.toy.global_position)
	var u := fposmod(time * .55, 1.0)
	var to := from
	match how:
		"chase", "roll":
			to = from + Vector2(-240, -50)
		"hunt", "splash":
			to = from + Vector2(-190, 10)
		"bat":
			to = from + Vector2(sin(time * 3) * 40, 0)
		"tug":
			to = room.spot("bite") if mode == "hand" else from + Vector2(170, 20)
		_:
			to = room.spot("bite")
	var at := from.lerp(to, smoothstep(.1, .7, u))
	on.draw_texture_rect(Look.icon("u_hand"), Rect2(at - Vector2(8, 4), Vector2(62, 62)), false, Color(1, 1, 1, smoothstep(0, .1, u) * (1 - smoothstep(.85, 1, u))))
