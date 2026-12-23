extends Node
# Procedural clips on the joints exported from Blender. Every pose is relative to the rest pose.
# Feet use a stance sweep that matches ground speed, so planted paws stay planted.
const LEG = .2
const SWEEP = .075
var pet: Node3D
var feline := false
var reduced := false
var pose := "stand"
var speed := 0.0
var clock := 0.0
var stride := 0.0
var greet := 0.0
var joints: Dictionary = {}
var rest: Dictionary = {}
var now: Dictionary = {}
var seed_offset := randf() * 20.0
# joint: [pitch, yaw, height]. "front" and "rear" address both legs.
const POSES = {
	"stand": {},
	"sit": {"Breath": [-.5, 0, -.045], "rear": [-1.25, 0, -.13], "front": [.02, 0, .0], "Head": [.42, 0, 0]},
	"lie": {"Breath": [0, 0, -.135], "front": [-1.42, 0, -.17], "rear": [-1.42, 0, -.17]},
	"sleep":
	{"Breath": [0, 0, -.14], "front": [-1.42, 0, -.17], "rear": [-1.42, 0, -.17], "Head": [.34, .5, -.1]},
	"curl":
	{"Breath": [.04, .22, -.145], "front": [-1.3, .4, -.17], "rear": [-1.5, -.5, -.17], "Head": [.4, .95, -.11]},
	"sniff": {"Breath": [.13, 0, -.02], "Head": [.62, 0, -.07]},
	"eat": {"Breath": [.16, 0, -.02], "Head": [.7, 0, -.08]},
	"stretch": {"Breath": [.42, 0, -.045], "front": [-1.0, 0, -.1], "Head": [-.5, 0, 0]},
	"look": {"Head": [-.1, .62, .01]},
	"groom": {"Breath": [-.42, 0, -.045], "rear": [-1.25, 0, -.13], "Head": [.72, .5, -.03]},
	"crouch": {"Breath": [.05, 0, -.075], "front": [-.55, 0, -.03], "rear": [-.55, 0, -.03]}
}


func setup(target: Node3D, cat: bool) -> void:
	pet = target
	feline = cat
	var player: AnimationPlayer = pet.find_child("AnimationPlayer", true, false)
	if player:
		player.stop()
		player.process_mode = Node.PROCESS_MODE_DISABLED
	for key in ["Breath", "Head", "Tail", "HipLFront", "HipRFront", "HipLRear", "HipRRear"]:
		joints[key] = pet.find_child(key, true, false)
		rest[key] = joints[key].position
		now[key] = [0.0, 0.0, 0.0]
	var eyes := pet.find_children("Blink*", "Node3D", true, false)
	joints["eyes"] = eyes


func _process(dt: float) -> void:
	if !pet:
		return
	clock += dt
	greet = maxf(0, greet - dt)
	var t := clock + seed_offset
	var blend := 1.0 if reduced else 1.0 - exp(-dt * 5.5)
	var spec: Dictionary = POSES[pose]
	for key: String in now:
		var part := "front" if key.ends_with("Front") else "rear" if key.ends_with("Rear") else key
		var goal: Array = spec.get(part, [0, 0, 0])
		for i in 3:
			now[key][i] = lerpf(now[key][i], float(goal[i]), blend)
	var calm := 0.0 if reduced else 1.0
	var asleep := pose in ["sleep", "curl"]
	var size := absf(pet.scale.z)
	stride = fmod(stride + dt * speed / (4.0 * SWEEP * maxf(size, .1)), 1.0) if speed > 0 else 0.0
	for key: String in now:
		var v: Array = now[key]
		var p: Vector3 = rest[key]
		var r := Vector3(v[0], v[1], 0)
		p.y += v[2]
		match key:
			"Breath":
				p.y += .005 * sin(t * (1.3 if asleep else 2.4)) * calm
				if pose in ["sit", "groom"]:
					p.z -= .02
				if speed > 0:
					p.y += .006 * absf(sin(stride * TAU)) * calm
			"Head":
				r.y += .09 * sin(t * .53) * calm * (0.0 if asleep else 1.0)
				r.z = .07 * sin(t * .37) * calm * (0.0 if asleep else 1.0)
				if pose == "sniff":
					r.y += .28 * sin(t * 1.9) * calm
				if pose in ["eat", "groom"]:
					r.x += .07 * sin(t * 7.5) * calm
				if greet > 0:
					r.x -= .2 * minf(1, greet)
			"Tail":
				var wag := .1 if asleep else .26 if feline else .5
				var rate := .5 if asleep else 1.0 if feline else 4.0
				if greet > 0:
					wag = .35 if feline else .85
					rate = 1.8 if feline else 9.0
				# The tip trails the body turn; a resting tail sinks.
				r.y = wag * sin(t * rate) * calm
				r.x = -.24 + .1 * sin(t * .9) * calm
				if pose in ["lie", "sleep", "curl"]:
					r.x = -1.4
			_:
				if speed > 0:
					var left: bool = key.begins_with("HipL")
					var fore: bool = key.ends_with("Front")
					var u := fmod(stride + (0.0 if left == fore else .5), 1.0)
					var z := SWEEP * (1.0 - 4.0 * u) if u < .5 else -SWEEP * cos((u - .5) * TAU)
					var angle := -asin(z / LEG)
					r.x += angle
					p.y -= LEG * (1.0 - cos(angle))
					if u >= .5:
						p.y += .034 * sin((u - .5) * TAU)
		var node: Node3D = joints[key]
		node.position = p
		node.rotation = r
	# Slow blinks for cats, closed lids during sleep.
	var beat := fmod(t, 5.3 if feline else 4.1)
	var span := .7 if feline else .17
	var lid := .09 if asleep else 1.0
	if !asleep and beat < span and calm > 0:
		lid = 1.0 - .91 * sin(beat / span * PI)
	for eye: Node3D in joints.eyes:
		eye.scale.y = lerpf(eye.scale.y, lid, .22) if asleep else lid
