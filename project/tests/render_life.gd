extends SceneTree
## M1a: screenshots of the creation screen, the residence, a seclusion time-lapse and the store.
func _shot(n: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_life_%s.png" % n)
	print("shot ", n)

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	var cr: Node = load("res://scenes/create.tscn").instantiate()
	root.add_child(cr)
	await _shot("create")
	cr._set_home("cloudmist_town")
	await _shot("create_xuanji")
	cr.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var cv := Cultivator.create("Lin Mo", "male", "qingxu", Cultivation.roll_root(rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 3, "shot_tmp")
	life.seclude_step(720.0)
	var rs: Node = load("res://scenes/residence.tscn").instantiate()
	root.add_child(rs)
	await _shot("residence")
	rs._open_seclusion()
	await _shot("seclusion_pick")
	rs._start_lapse(3600.0)
	for k in 40:
		await process_frame
	await _shot("seclusion_lapse")
	await rs._lapse_skip()
	await _shot("seclusion_end")
	rs._close_dialog()
	rs._open_store()
	await _shot("store")
	rs._open_train()
	await _shot("train")
	rs._open_ground("hills")
	await _shot("ground")
	life.c.materials = {"Iron Tusk": 3, "Venom Sac": 2}
	rs._open_store()
	await _shot("store_sell")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp.json"))
	quit()
