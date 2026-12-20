extends SceneTree
## M1b screenshots: world map, place hubs, an event, the journal, an ambush fight.
func _shot(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_m1b_%s.png" % n)
	print("shot ", n)

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var cv := Cultivator.create("Lin Mo", "male", "mortal", Cultivation.roll_root("mortal", rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 4, "shot_tmp")
	life.add_rumour("Hunters say the beasts of Baishou Forest are restless.")
	# the map with a route preview
	var mp: Node = load("res://scenes/world_map.tscn").instantiate()
	root.add_child(mp)
	await process_frame
	mp._show_place("wanbao_city")
	await _shot("map_route")
	mp._show_place("forest_edge")
	await _shot("map_ground")
	mp.queue_free()
	# hubs
	var hub: Node = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await _shot("hub_qingxu")
	hub.queue_free()
	life.c.location = "wanbao_city"
	hub = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await _shot("hub_wanbao")
	hub._open_store("wanbao")
	await _shot("store_wanbao")
	hub._close_dialog()
	hub._open_journal()
	await _shot("journal")
	hub._close_dialog()
	hub.events.auto = true
	hub._play_event("pickpocket")
	await _shot("event_pickpocket")
	hub.queue_free()
	life.c.location = "willow_ferry"
	hub = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	hub._play_event("ferry_toll")
	await _shot("event_ferry")
	hub.queue_free()
	# an ambush fight in Yunmu
	life.c.location = "cloudmist_town"
	root.set_meta("combat_opts", life.fight_opts("event:bandits"))
	var cb: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(cb)
	await process_frame
	var w = cb.world
	w.set_physics_process(false)
	w.player_auto = true
	for i in 150:
		w.step(1.0 / 60.0)
		await process_frame
	await _shot("ambush")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp.json"))
	quit()
