extends SceneTree
var gate: CanvasLayer
var profile := "legal-ui-test"


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	DirAccess.remove_absolute("user://" + profile + ".legal")
	gate = preload("res://views/legal.gd").new()
	root.add_child(gate)
	gate.begin.call_deferred(profile, true)
	await process_frame
	await process_frame
	assert(!gate.agreed())
	assert(gate.accept.disabled and !gate.terms.button_pressed and !gate.privacy.button_pressed)
	gate.save()
	assert(!gate.agreed(), "no acceptance from opening or dismissing")
	gate.terms.button_pressed = true
	assert(gate.accept.disabled, "privacy acknowledgement is separate")
	gate.privacy.button_pressed = true
	assert(!gate.accept.disabled)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../art/previews/legal.png"))
	gate.save()
	await process_frame
	assert(gate.agreed(), "explicit acceptance is versioned and persisted")
	DirAccess.remove_absolute("user://" + profile + ".legal")
	print("PASS legal: unchecked by default, separate privacy acknowledgement, explicit versioned acceptance")
	quit()
