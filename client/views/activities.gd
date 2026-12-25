extends RefCounted
const Lang = preload("res://domain/lang.gd")
var game := 0
var score := 0
var target := 0
var hint := ""
var done := false
var start := 0


func text(n: String, e: String) -> String:
	return Lang.say(n, e)


func begin(index: int) -> void:
	game = index
	score = 0
	done = false
	hint = ""
	start = Time.get_ticks_msec()
	target = randi_range(0, 2)


func phase() -> int:
	return int((Time.get_ticks_msec() - start) / 1750.0) % 2


func play(choice: int) -> void:
	if done:
		return
	var answer := target
	if game == 1:
		answer = phase()
	if game == 2:
		answer = 0 if phase() == 1 else 1
	if choice == answer or choice == 3:
		score += 1
		target = (target + 1 + randi_range(0, 1)) % 3
		done = score == 3
		start = Time.get_ticks_msec()
		hint = text("Fint!", "Nice!")
	else:
		hint = text("Ta en liten pause og prøv igjen.", "Take a breath and try again.")


func prompt() -> String:
	if done:
		return text("Tre av tre! Takk for leken.", "Three out of three! Thanks for playing.")
	match game:
		0:
			return text("Snuselek", "Scent hunt")
		1:
			return text("Fjærleken", "The feather game")
		2:
			return text("Fototime", "Photo time")
		_:
			return text("Løypa", "The trail")
