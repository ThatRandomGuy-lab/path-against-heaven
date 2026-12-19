extends SceneTree
## Visual check (xvfb-run + --rendering-driver opengl3): plays a real battle screen with the
## touch layout forced on and the player on auto, saving screenshots to user://battle_*.png.

func _initialize() -> void:
	root.set_meta("battle_mode", OS.get_environment("BATTLE_MODE") if OS.has_environment("BATTLE_MODE") else "both")
	TouchPad.force(true)
	root.size = Vector2i(1920, 1080)
	var scene: Node = load("res://scenes/battle_screen.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.battle.player_auto = true
	var shots := [1.2, 3.0, 5.5]
	var t0 := Time.get_ticks_msec()
	var i := 0
	while i < shots.size():
		await process_frame
		if (Time.get_ticks_msec() - t0) / 1000.0 >= shots[i]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://battle_%d.png" % i)
			print("shot ", i, " at ", shots[i], "s  result=", scene.battle.result)
			i += 1
	# AI settings panel screenshot
	scene._open_ai()
	for f in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://battle_ai_panel.png")
	print("panel shot")
	quit()
