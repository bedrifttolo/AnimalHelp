extends Node
# Everything that is heard. Effects and music have a channel each, so one can be turned off without the other.
# Music changes with the feasts, the background with the season and the place. Animals answer in their own voice.
const VOICES = {"bark": ["bark1", "bark2", "bark3"], "yap": ["yap1", "yap2"], "meow": ["meow1", "meow2"], "mew": ["mew1"]}
const NAMES = ["thump", "beep", "pop", "coin", "leaf", "done", "goal", "level", "whistle", "caw", "chop", "lap", "crunch", "snip", "squeak", "splash", "brush", "hammer", "saw", "dig", "pour", "fall", "gift", "nope", "whine", "purr", "bark1", "bark2", "bark3", "yap1", "yap2", "meow1", "meow2", "mew1"]
const LOUD = {"thump": -1.0, "beep": -7.0, "pop": -7.0, "leaf": -6.0, "brush": -1.0, "crunch": -2.0, "lap": -5.0, "bark": -6.0, "yap": -7.0, "meow": -5.0, "mew": -4.0, "purr": -2.0, "whine": -7.0, "hammer": -2.0, "saw": -4.0, "dig": -4.0, "pour": -5.0, "fall": -3.0, "coin": -4.0, "snip": 3.0, "nope": -5.0, "squeak": -6.0}
# Animal voices, melodies and the whistle keep their pitch.
const STEADY = ["done", "goal", "level", "gift", "whistle", "nope"]
var on := DisplayServer.get_name() != "headless"
var players: Dictionary = {}
var last: Dictionary = {}
var music := AudioStreamPlayer.new()
var air := AudioStreamPlayer.new()
var wanted := {"music": "", "air": ""}
var fades: Dictionary = {}


func _ready() -> void:
	for bus in ["Sfx", "Music"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	music.bus = "Music"
	air.bus = "Sfx"
	add_child(music)
	add_child(air)
	if !on:
		return
	# Avoid blocking the first frame on decoding the entire effects library.
	for name: String in NAMES:
		ResourceLoader.load_threaded_request("res://art/sound/%s.wav" % name)


func switches(no_sound: bool, no_music: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Sfx"), no_sound)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), no_music)


func play(name: String) -> void:
	if !on:
		return
	var which: String = VOICES[name].pick_random() if VOICES.has(name) else name
	if which not in NAMES:
		return
	if !players.has(which):
		var stream := AudioStreamPlayer.new()
		stream.stream = ResourceLoader.load_threaded_get("res://art/sound/%s.wav" % which)
		stream.max_polyphony = 3
		stream.bus = "Sfx"
		add_child(stream)
		players[which] = stream
	# The same sound twice in one blink is only noise.
	var now := Time.get_ticks_msec()
	if now - int(last.get(name, -999)) < 55:
		return
	last[name] = now
	var p: AudioStreamPlayer = players[which]
	p.volume_db = float(LOUD.get(name, -3.0)) + randf_range(-1.0, .5)
	p.pitch_scale = 1.0 if name in STEADY else randf_range(.96, 1.05)
	p.play()


# Asked for again and again; only a change does something.
func scene(feast: String, winter: bool, inside: bool) -> void:
	follow("music", music, "music_christmas" if feast == "christmas" else "music", -13.0 if !inside else -16.0)
	follow("air", air, "indoor" if inside else "frost" if winter else "shore", -9.0)


func follow(kind: String, p: AudioStreamPlayer, name: String, loud: float) -> void:
	if !on:
		return
	if wanted[kind] == name:
		if !fades.has(kind) or !fades[kind].is_running():
			p.volume_db = move_toward(p.volume_db, loud, .5)
		return
	wanted[kind] = name
	if fades.has(kind):
		fades[kind].kill()
	var t := create_tween()
	fades[kind] = t
	if p.playing:
		t.tween_property(p, "volume_db", -50.0, .9)
	t.tween_callback(func():
		var s: AudioStreamWAV = load("res://art/sound/%s.wav" % name)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
		p.stream = s
		p.volume_db = -40.0
		p.play()
	)
	t.tween_property(p, "volume_db", loud, 1.6)


func hush() -> void:
	for t: Tween in fades.values():
		t.kill()
	music.stop()
	air.stop()
	for p: AudioStreamPlayer in players.values():
		p.stop()
