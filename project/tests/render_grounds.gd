extends SceneTree
## M1a.1: one screenshot per hunting ground (life-mode hunt, auto-battle for a few seconds near the first pack).
func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for g in CombatWorld.GROUNDS:
		var cv := Cultivator.create("Lin Mo", "male", "genius", Cultivation.roll_root("genius", rng), "fate", "cultivator", "choose", rng)
		var band: Array = CombatWorld.GROUNDS[g].band
		var lay := int(band[1])
		cv.realm = 1 if lay <= 15 else 2
		cv.layer = lay if lay <= 15 else lay - 16
		var life := Life.start_new(cv, 5, "shot_tmp")
		var o := life.fight_opts("king:" + g)
		o["seed"] = 3
		root.set_meta("combat_opts", o)
		var scene: Node = load("res://scenes/combat.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		var w = scene.world
		w.set_physics_process(false)
		w.player_auto = true
		w.player_brain.seek = true
		w.hero.max_hp = 1e6; w.hero.hp = 1e6
		w.hero.position = Vector2(1250, 1200)
		for i in 200:
			w.step(1.0 / 60.0)
			if w.camera:
				w.camera.position = w.hero.position
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://shot_ground_%s.png" % g)
		# the king in its lair
		w.hero.position = Vector2(3250, 950)
		for i in 160:
			w.step(1.0 / 60.0)
			if w.camera:
				w.camera.position = w.hero.position
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://shot_king_%s.png" % g)
		print("shot ", g)
		scene.queue_free()
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp.json"))
	quit()
