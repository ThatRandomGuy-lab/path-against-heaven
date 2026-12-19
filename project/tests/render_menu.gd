extends SceneTree
## Screenshot the main menu and the in-battle pause menu.
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_%s.png" % name)
	print("shot ", name)
func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	var m: Node = load("res://scenes/boot.tscn").instantiate()
	root.add_child(m)
	for f in 4: await process_frame
	await _shot("menu")
	m.queue_free()
	root.set_meta("combat_opts", {"mode": "duel_rival", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"})
	var c: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(c)
	for f in 6: await process_frame
	c.pause_menu.open()
	for f in 3: await process_frame
	await _shot("pause")
	quit()
