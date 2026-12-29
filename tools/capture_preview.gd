extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_preview")

func _capture_preview() -> void:
	root.size = Vector2i(720, 1280)
	var packed_scene := load("res://Scenes/Main.tscn") as PackedScene
	if packed_scene == null:
		push_error("Could not load Scenes/Main.tscn")
		quit(1)
		return

	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	await process_frame

	var output_dir := "res://artifacts"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	var screenshot := root.get_texture().get_image()
	if screenshot.is_empty():
		push_error("Viewport screenshot is empty")
		quit(1)
		return

	var error := screenshot.save_png("res://artifacts/game-preview.png")
	if error != OK:
		push_error("Could not save preview PNG: %s" % error)
		quit(1)
		return

	print("VISUAL_PREVIEW_CREATED: artifacts/game-preview.png (%s x %s)" % [screenshot.get_width(), screenshot.get_height()])
	quit()
