extends SceneTree
## Visual check (xvfb-run + --rendering-driver opengl3): plays real combat screens and saves
## user://shot_<name>.png. SHOTS env picks: map_pack, map_king, duel_rival, duel_elder, panels.

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_%s.png" % name)
	print("shot ", name)

func _run(opts: Dictionary, setup: Callable, waits: Array, names: Array, mid := Callable()) -> void:
	root.set_meta("combat_opts", opts)
	var scene: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	setup.call(scene.world)
	var t0 := Time.get_ticks_msec()
	for i in waits.size():
		while (Time.get_ticks_msec() - t0) / 1000.0 < waits[i]:
			await process_frame
		if mid.is_valid():
			mid.call(scene.world, i)
		await _shot(names[i])
	scene.queue_free()
	await process_frame

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	var which := (OS.get_environment("SHOTS") if OS.has_environment("SHOTS") else "map_pack,map_king,duel_rival,duel_elder,panels").split(",")
	var base := {"element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"}
	if "map_pack" in which:
		var o := base.duplicate(); o["mode"] = "map"
		await _run(o, func(w): 
			for i in w.party.size(): w.party[i].position = Vector2(1150 - i * 70, 1150 + i * 60)
			w.player_auto = true, [3.0], ["map_pack"])
	if "map_king" in which:
		var o2 := base.duplicate(); o2["mode"] = "map"; o2["companions"] = 2
		await _run(o2, func(w):
			for i in w.party.size(): w.party[i].position = w.boss.position + Vector2(-520 + i * 70, 280)
			w.player_auto = true
			w.boss.hp = w.boss.max_hp * 0.29
			w.hero.divine_charge = 100.0, [2.5, 5.5], ["map_king1", "map_king2"])
	if "duel_rival" in which:
		var o3 := base.duplicate(); o3["mode"] = "duel_rival"; o3["companions"] = 0
		await _run(o3, func(w):
			w.player_auto = true
			w.hero.position = w.actors[1].position + Vector2(-260, 30), [1.6, 3.2], ["duel_rival1", "duel_rival2"],
			func(w, i):
				if i == 0: w.cast_tech(w.hero, "sword_wall", w.actors[1].hit_center())
				if i == 1: w.cast_tech(w.hero, "spear_halo", w.actors[1].hit_center()))
	if "duel_elder" in which:
		var o4 := base.duplicate(); o4["mode"] = "duel_elder"; o4["companions"] = 1
		await _run(o4, func(w):
			w.player_auto = true
			w.cast_tech(w.hero, "ink_domain", w.hero.position)
			w.boss.hp = w.boss.max_hp * 0.45, [3.0], ["duel_elder"])
	if "panels" in which:
		var o5 := base.duplicate(); o5["mode"] = "map"
		root.set_meta("combat_opts", o5)
		var scene: Node = load("res://scenes/combat.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		scene.loadout_panel.open(scene.world)
		for f in 3: await process_frame
		await _shot("loadout")
		scene.loadout_panel.close()
		scene.ai_panel.open(scene.world)
		for f in 3: await process_frame
		await _shot("ai_panel")
	quit()
