extends Node
# The vet's corner in the care room: teeth, ears, the check-up, tablets, and whoever has hurt itself. Every one of them is a
# short row of steps for the finger, each with its own tool: rub, or hold still. Nothing is used up before the last step.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Kit = preload("res://views/village_kit.gd")
const Life = preload("res://domain/life.gd")
# Tool: model, rub or hold, how long, sound, nb, en.
const STEPS = {
	"teeth": ["t_toothbrush", "rub", "1.9", "brush", "Børst tennene rolig fram og tilbake", "Brush the teeth gently back and forth"],
	"rinse": ["t_gauze", "rub", ".6", "leaf", "Tørk rundt munnen", "Wipe around the mouth"],
	"light": ["t_earlight", "hold", "1.1", "pop", "Hold lyset ved øret og se inn", "Hold the light by the ear and look inside"],
	"eardrops": ["t_drops", "hold", ".8", "lap", "Drypp i øret", "Put a drop in the ear"],
	"earwipe": ["t_gauze", "rub", ".9", "leaf", "Massér øret og tørk rent", "Massage the ear and wipe it clean"],
	"heart": ["t_stetho", "hold", "2.4", "thump", "Hold stetoskopet på brystet og lytt", "Hold the stethoscope to the chest and listen"],
	"mouth": ["t_mirror", "hold", "1.1", "pop", "Se på tennene", "Look at the teeth"],
	"paws": ["", "rub", ".45", "leaf", "Kjenn på potene med fingeren", "Feel the paws with your finger"],
	"tweezers": ["t_tweezers", "hold", "1.3", "pop", "Hold pinsetten helt i ro, så slipper den", "Hold the tweezers quite still until it lets go"],
	"clean": ["t_gauze", "rub", ".8", "leaf", "Vask rent, helt forsiktig", "Clean it, ever so gently"],
	"cream": ["t_cream", "rub", ".8", "leaf", "Smør på litt salve", "Rub on a little cream"],
	"wrap": ["t_bandage", "rub", "1.0", "brush", "Tull bandasjen rundt", "Wind the bandage around"],
	"thermo": ["t_thermo", "hold", "1.8", "pop", "Hold termometeret ved øret", "Hold the thermometer by the ear"],
	"pill": ["t_pill", "hold", "1.2", "crunch", "Hold medisinen ved munnen", "Hold the medicine by the mouth"],
	"ice": ["t_icepack", "hold", "1.8", "leaf", "Hold kuldeposen der det gjør vondt", "Hold the cold pack where it hurts"],
	"feel": ["", "rub", ".8", "leaf", "Stryk rolig med fingeren", "Stroke it calmly with your finger"],
	"drops": ["t_drops", "hold", "1.0", "lap", "Drypp i øyet", "Put a drop in the eye"],
	"nip": ["g_catnip", "hold", "1.5", "leaf", "Hold kattemynten foran nesa", "Hold the catnip in front of the nose"],
	"towel": ["t_towel", "rub", "1.0", "brush", "Gni til snøen har smeltet", "Rub until the snow has melted"]
}
const PLANS = {"teeth": [["teeth", "bite"], ["rinse", "bite"]], "ears": [["light", "lobe"], ["eardrops", "lobe"], ["earwipe", "lobe"]], "worm": [["pill", "bite"]], "nip": [["nip", "bite"]], "exam": [["heart", "chest"], ["thermo", "lobe"], ["light", "lobe"], ["mouth", "bite"], ["paws", "fpR fpL"]]}
# Where it hurts, as a place on the body.
const SPOTS = {"paw": "fpR", "ear": "lobe", "nose": "bite", "belly": "belly", "head": "brow", "eye": "eyes"}
# What sits there until it is taken away.
const STUCK = {"thorn": "t_thorn", "tick": "t_tick", "sting": "t_sting", "snowball": "t_snow"}
var room: Control
var mark := MeshInstance3D.new()
var degrees := 0.0
var beat := 0.0
# How long the catnip still works in the room, and what the cat does meanwhile.
const HIGH := 11.0
var high := 0.0


func words(nb: String, en: String) -> String:
	return Lang.say(nb, en)


func ready() -> void:
	room.game.room.add_child(mark)
	mark.visible = false
	mark.material_override = Kit.plain()


func hurt() -> Dictionary:
	var v: Dictionary = room.game.s.get("clinic", {})
	return v.get("hurt", {})


static func about(k: String) -> Dictionary:
	for h: Dictionary in Life.Data.CLINIC.hurts:
		if h.id == k:
			return h
	return {}


# What somebody with this trouble needs, tool by tool.
func plan(what: String) -> Array:
	if what != "help":
		return PLANS[what]
	var of := about(hurt().k)
	var there: String = SPOTS[of.spot]
	return of.steps.map(func(q): return [q[0], {"thermo": "lobe", "pill": "bite"}.get(q[0], "chest" if q[0] == "feel" and of.spot == "belly" else there)])


func begin(what: String) -> void:
	var g: Node = room.game
	var action: String = "treat:%d" % int(hurt().no) if what == "help" else "%s:%d" % [what, room.pet]
	var list := plan(what)
	room.start(what, "vet", tool_of(list[0][0]), action, list[0][1].split(" "))
	room.job.steps = list
	room.job.hurt = hurt().k if what == "help" else ""
	mark.visible = false
	degrees = 0.0
	if list.any(func(q): return q[0] == "wrap"):
		# Cut to fit this leg now, so nothing waits when it is wound.
		g.actor.bandage(true, 0.0)
		g.actor.bandage(false)
	if room.job.hurt != "":
		var model: String = STUCK.get(room.job.hurt, "")
		if model != "":
			mark.mesh = Kit.mesh(model)
			mark.scale = Vector3.ONE * (.62 if model == "t_thorn" else .8) * clampf(g.actor.scale.x, .6, 1.2)
			mark.visible = true
		if about(room.job.hurt).spot == "paw":
			g.actor.pose = "paw"
	room.hint = room.guide()


# The electric one is used by whoever has bought it.
func tool_of(step: String) -> String:
	return "t_sonic" if step == "teeth" and owns("sonic") else STEPS[step][0]


func owns(k: String) -> bool:
	return room.game.s.get("clinic", {}).get("gear", {}).has(k)


func step() -> Array:
	return STEPS[room.job.steps[room.job.phase][0]]


func name_of_step() -> String:
	return room.job.steps[room.job.phase][0]


func rubs() -> bool:
	return step()[1] == "rub"


func tough() -> float:
	return float(step()[2]) * (.5 if name_of_step() == "teeth" and owns("sonic") else 1.0)


func guide() -> String:
	return Lang.at(step(), 4)


# Tools are held a little from the side, so the hand never hides what it does. How far out depends on the size of the animal.
func slant(cam: Camera3D) -> Vector3:
	return (cam.global_basis.x * .62 + cam.global_basis.y * .38 + cam.global_basis.z * .62).normalized()


func gap() -> float:
	return {"heart": .13, "ice": .08, "thermo": .07, "light": .05, "eardrops": .05, "mouth": .05}.get(name_of_step(), .03)


# The next tool, or true when there are no more.
func next() -> bool:
	var was := name_of_step()
	var g: Node = room.game
	match was:
		"tweezers", "towel":
			mark.visible = false
			g.fx.play("pop")
		"wrap":
			g.actor.bandage(true)
	if room.job.phase + 1 >= room.job.steps.size():
		return true
	room.job.phase += 1
	room.job.wait = .45 if was != "thermo" else 1.1
	room.job.spots = Array(room.job.steps[room.job.phase][1].split(" "))
	room.job.filled = room.job.spots.map(func(_x): return 0.0)
	room.take_up(tool_of(name_of_step()))
	room.tool.visible = tool_of(name_of_step()) != ""
	room.hint = room.guide()
	return false


# What is seen and heard while the hand works. u is how far this step has come.
func show(u: float, at: Vector3) -> void:
	var g: Node = room.game
	match name_of_step():
		"teeth":
			room.spray("bubbles", at, Color(1, 1, 1, .95))
			g.actor.bite = maxf(g.actor.bite, .2)
		"clean", "earwipe", "rinse":
			room.spray("water", at, Color(.75, .92, .98, .7))
		"towel":
			mark.scale = Vector3.ONE * .8 * (1 - u * .85)
			room.spray("water", at, Color(.85, .95, 1, .8))
		"wrap":
			g.actor.bandage(true, u)
		_:
			g.actor.greet = .4


func held(before: float, u: float, dt: float) -> void:
	var g: Node = room.game
	match name_of_step():
		"heart":
			# Two soft beats, a little faster for a small one, and the ring beats along.
			beat += dt * (2.3 if g.feline(room.pet) else 1.7)
			if int(beat) != int(beat - dt * 2.0):
				g.fx.play("thump")
				g.fx.fly("u_heart", 0, room.at_ring(0), room.at_ring(0) + Vector2(randf_range(-46, 46), -96))
		"thermo":
			degrees = lerpf(30.0, warmth(), smoothstep(0, .85, u))
			if before < .88 and u >= .88:
				g.fx.play("beep")
		"pill":
			if int(before * 3) != int(u * 3):
				g.actor.bite = .5
				g.fx.play("crunch")
				room.tool.scale = Vector3.ONE * 1.1 * (1 - .3 * float(int(u * 3)))
		"drops", "eardrops":
			if int(before * 3) != int(u * 3):
				room.spray("water", room.tool.global_position, Color(.55, .82, .97, .95))
		"ice":
			room.spray("bubbles", room.tool.global_position, Color(.85, .95, 1, .7))
		"tweezers":
			# It gives a little before it lets go.
			mark.set_meta("pull", u)


# What the thermometer says: healthy is 38 to 39, with a fever well above until the medicine works.
func warmth() -> float:
	var h: float = 38.2 + float((room.pet * 7) % 8) / 10.0
	if room.job.hurt == "fever":
		return 40.4 if room.job.phase == 0 else 39.1
	return h


# The thing in the paw follows the paw, also while it breathes.
func _process(_dt: float) -> void:
	if !mark.visible:
		return
	if !room.visible or room.job.is_empty() or room.job.kind != "vet":
		mark.visible = false
		return
	var a: Node3D = room.game.actor
	var cam: Camera3D = room.game.camera
	var there: String = SPOTS[about(room.job.hurt).spot]
	var at: Vector3 = a.spot(there)
	var toward := (cam.global_position - at).normalized()
	mark.global_position = at + toward * (.02 + .05 * float(mark.get_meta("pull", 0.0))) - Vector3(0, .012, 0)
	mark.global_basis = Basis.looking_at(-toward.lerp(Vector3.UP, .35).normalized(), Vector3.UP).rotated(toward.cross(Vector3.UP).normalized(), -PI / 2).scaled(mark.scale)


# It has smelled the catnip. Most cats rub their cheek in it, throw themselves on the back and see stars; some do not care.
func sniffed(keen: bool) -> void:
	var g: Node = room.game
	high = HIGH if keen else 2.6
	room.showing = high
	room.eating = ""
	g.actor.greet = 0.0
	g.actor.joy = 0.0
	if keen:
		g.fx.play("purr")
	else:
		g.actor.pose = "sniff"


func purring(dt: float) -> void:
	var g: Node = room.game
	var a: Node3D = g.actor
	var before := high
	high = maxf(0, high - dt)
	if before > 2.6 or before > HIGH - .1:
		var t := HIGH - high
		a.dizzy = move_toward(a.dizzy, 1.0 if high > 1.6 else 0.0, dt * 1.1)
		a.pose = "rub" if t < 2.0 else "roll" if t < 5.4 else "thrash" if t < 6.1 else "wiggle" if t < 7.0 else "roll" if t < 9.6 else "sploot"
		if int(t * 2.2) != int((t - dt) * 2.2):
			var at: Vector2 = room.spot("back") + Vector2(randf_range(-90, 90), randf_range(-60, 10))
			g.fx.fly("u_star" if int(t * 2.2) % 2 else "u_heart", 0, at, at - Vector2(randf_range(-40, 40), 120))
		if int(t / 3.4) != int((t - dt) / 3.4):
			g.fx.play("purr")
	elif a.dizzy <= 0 and high < 1.6 and before >= 1.6:
		a.pose = "sit"
		a.no = 1.5
	if high <= 0:
		a.dizzy = 0.0


# A few words when it is done.
func said(done: Dictionary) -> String:
	match done.what:
		"teeth":
			return words("Blanke tenner!", "Sparkling teeth!")
		"ears":
			return words("Rene ører!", "Clean ears!")
		"worm":
			return words("Bra svelget!", "Well swallowed!")
		"exam":
			return words("Frisk og fin! %s", "Fit and well! %s") % heat(warmth_of(room.pet))
	if done.what == "nip":
		return words("Kattemynte! Alt er plutselig veldig gøy.", "Catnip! Suddenly everything is very funny.") if int(room.animal().life.get("keen", 1)) else g_shrug()
	return words("Godt gjort! Nå blir det bra.", "Well done! It will be fine now.")


func g_shrug() -> String:
	return room.game.problem("SHRUG")


func warmth_of(id: int) -> float:
	return 38.2 + float((id * 7) % 8) / 10.0


func heat(v: float) -> String:
	var text := "%.1f °C" % v
	return text if Lang.code == "en" else text.replace(".", ",")
