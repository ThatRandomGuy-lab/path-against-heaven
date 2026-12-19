extends SceneTree
## Visual check (xvfb-run + --rendering-driver opengl3). Plays the real combat screen with
## auto-battle on and saves screenshots: user://shot_<name>.png
## SHOTS env: comma list of map_pack, map_boss, arena, stress, panels.

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_%s.png" % name)
	print("shot ", name)

func _run(mode: String, setup: Callable, waits: Array, names: Array) -> void:
	root.set_meta("combat_opts", {"mode": mode, "element": "fire", "form": "sword"})
	var scene: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	setup.call(scene.world)
	var t0 := Time.get_ticks_msec()
	for i in waits.size():
		while (Time.get_ticks_msec() - t0) / 1000.0 < waits[i]:
			await process_frame
		await _shot(names[i])
	scene.queue_free()
	await process_frame

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	var which := (OS.get_environment("SHOTS") if OS.has_environment("SHOTS") else "map_pack,map_boss,arena,stress,panels").split(",")
	if "map_pack" in which:
		await _run("map", func(w): w.player.position = Vector2(1150, 1150); w.player_auto = true, [2.5, 5.0], ["map_pack1", "map_pack2"])
	if "map_boss" in which:
		await _run("map", func(w): w.player.position = w.boss.position + Vector2(-450, 250); w.player_auto = true; w.boss.hp = w.boss.max_hp * 0.45, [3.0, 6.0], ["map_boss1", "map_boss2"])
	if "arena" in which:
		await _run("arena", func(w): w.player_auto = true, [3.0], ["arena"])
	if "stress" in which:
		await _run("stress", func(w): pass, [6.0], ["stress"])
	if "panels" in which:
		root.set_meta("combat_opts", {"mode": "map", "element": "lightning", "form": "finger"})
		var scene: Node = load("res://scenes/combat.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		var rng := RandomNumberGenerator.new()
		rng.seed = 4
		var art := {"form": "palm", "grade": "heaven", "affixes": Affixes.roll("heaven", rng), "mastery": 5}
		art["name"] = Arts.manual_name("palm", "heaven", "lightning")
		scene.world.player.manuals.append(art)
		scene.world.player.loadout().auto["slot1"] = true
		scene.loadout_panel.open(scene.world)
		for f in 3: await process_frame
		await _shot("loadout")
		scene.loadout_panel.close()
		scene.ai_panel.open(scene.world)
		for f in 3: await process_frame
		await _shot("ai_panel")
	quit()
