extends "res://views/person.gd"
# The player's own character. It is made like everybody else, only from a look the player has chosen.
const Kit = preload("res://views/village_kit.gd")


func dress(look: Dictionary) -> void:
	who = "me"
	wear(look)
