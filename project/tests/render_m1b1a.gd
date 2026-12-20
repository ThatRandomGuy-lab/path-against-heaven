extends SceneTree
## M1b.1a screenshots: character screen tabs, breakthrough forecast, tavern, gear market, combat Auto button.
func _shot(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_m1b1a_%s.png" % n)
	print("shot ", n)

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	GameSettings.load_once()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var cv := Cultivator.create("Lin Mo", "male", "genius", Cultivation.roll_root("genius", rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 4, "shot_tmp")
	life.c.realm = 1
	life.c.layer = 15
	life.c.base = life.c.needed() * 1.3
	life.c.items = {"foundation_pill": 1, "tempering_pill": 1, "incense": 1, "qi_gathering": 2}
	life.c.gear = {"weapon_spirit": 1, "robe_mortal": 1, "acc_jade": 1, "fly_wind": 1}
	life.c.equipped = {"weapon": "weapon_spirit", "robe": "robe_mortal", "accessory": "acc_jade", "flying": "fly_wind"}
	life.c.spirit_stones = 1200
	life.c.add_log("Won a cave abode on Hermit's Peak from a hermit at chess.", true)
	var hub: Node = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	hub._open_breakthrough()
	await _shot("breakthrough")
	hub._close_dialog()
	for t in ["Overview", "Equipment", "Items"]:
		hub._open_character(t)
		await _shot("char_" + t.to_lower())
		hub.char_panel.visible = false
	hub.queue_free()
	life.c.location = "wanbao_city"
	hub = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	hub._open_store("wanbao")
	await _shot("store_gear")
	hub._open_tavern()
	await _shot("tavern")
	hub.queue_free()
	life.c.location = "qinghe_city"
	root.set_meta("combat_opts", life.fight_opts("hunt:hills"))
	var cb: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(cb)
	await process_frame
	cb.world.set_physics_process(false)
	for i in 30:
		cb.world.step(1.0 / 60.0)
		await process_frame
	await _shot("combat_auto")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp.json"))
	quit()
