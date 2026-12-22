extends SceneTree
## L1.4: 24 random people as the game draws them, big and as list heads. OUT = png path.
func _initialize() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1920, 1080)
	var bg := ColorRect.new(); bg.color = Color(0.84, 0.78, 0.67); bg.size = Vector2(1920, 1080); root.add_child(bg)
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	for i in 24:
		var p := PersonLook.make(rng, ["male", "female"][i % 2], ["village", "disciple"][int(i % 6 > 3)])
		var n := PersonPortrait.new(); root.add_child(n)
		n.size = Vector2(228, 333); n.position = Vector2(8 + (i % 8) * 239, 8 + int(i / 8.0) * 341)
		n.show_person(p, [22.0, 35.0, 50.0, 28.0, 77.0][i % 5], 80.0, [[0.09, 0.35, 0.9], [0.58, 0.3, 1.1], Looks.ROBES.none][i % 3], i >= 16)
	for f in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("OUT")); quit()
