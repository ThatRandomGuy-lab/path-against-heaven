extends SceneTree
## M1b.1b screenshots: title, creation, place hub, store, event, character screen, map, combat HUD.
func _shot(n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_m1b1b_%s.png" % n)
	print("shot ", n)

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true
	var boot: Node = load("res://scenes/boot.tscn").instantiate()
	root.add_child(boot)
	await _shot("title")
	boot.queue_free()
	var cr: Node = load("res://scenes/create.tscn").instantiate()
	root.add_child(cr)
	await _shot("create")
	cr.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var cv := Cultivator.create("Lin Mo", "male", "genius", Cultivation.roll_root("genius", rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 4, "shot_tmp")
	life.c.layer = 9
	life.c.base = life.c.needed() * 0.6
	life.c.gear = {"weapon_spirit": 1, "robe_mortal": 1, "acc_jade": 1}
	life.c.equipped = {"weapon": "weapon_spirit", "robe": "robe_mortal", "accessory": "acc_jade", "flying": ""}
	life.c.spirit_stones = 640
	var hub: Node = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await _shot("hub_xuanji")
	hub._open_store("sect")
	await _shot("store")
	hub._close_dialog()
	hub._open_character("Equipment")
	await _shot("character")
	hub.char_panel.visible = false
	hub._play_event("elder_test")
	await _shot("event")
	hub.queue_free()
	await process_frame
	var mp: Node = load("res://scenes/world_map.tscn").instantiate()
	root.add_child(mp)
	await process_frame
	mp._show_place("rockfall_ravine")
	await _shot("map")
	mp.queue_free()
	root.set_meta("combat_opts", life.fight_opts("hunt:beast_garden"))
	var cb: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(cb)
	await process_frame
	var w = cb.world
	w.set_physics_process(false)
	w.player_auto = true
	for i in 240:
		w.step(1.0 / 60.0)
		await process_frame
	await _shot("combat")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp.json"))
	quit()
