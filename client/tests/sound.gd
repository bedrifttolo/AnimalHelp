extends SceneTree
# Every effect exists and is loud enough, music and background play, change with the feast and can be switched off.
func _initialize() -> void:
	start.call_deferred()


func peak(bus: String) -> float:
	var most := -200.0
	for i in 40:
		await process_frame
		most = maxf(most, AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index(bus), 0))
	return most


func start() -> void:
	var s := preload("res://views/sound.gd").new()
	root.add_child(s)
	var bad := []
	for n: String in s.NAMES:
		var w: AudioStreamWAV = load("res://art/sound/%s.wav" % n)
		if w == null or w.get_length() < .05 or w.get_length() > 6:
			bad.append(n)
	if DisplayServer.get_name() != "headless":
		s.scene("", false, false)
		await create_timer(2.4).timeout
		var tune: float = await peak("Music")
		s.scene("christmas", true, false)
		await create_timer(2.8).timeout
		if !s.music.playing or tune < -45 or !s.wanted.music == "music_christmas":
			bad.append("music %s" % tune)
		s.play("coin")
		if await peak("Sfx") < -40:
			bad.append("coin")
		s.music.seek(66.0)
		await create_timer(.8).timeout
		if !s.music.playing or await peak("Music") < -45:
			bad.append("loop")
		s.switches(false, true)
		if !AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) or AudioServer.is_bus_mute(AudioServer.get_bus_index("Sfx")):
			bad.append("switch")
	s.hush()
	print("PASS sound" if bad.is_empty() else "ERROR: sound %s" % str(bad))
	quit(int(!bad.is_empty()))
