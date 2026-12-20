extends SceneTree
## M1b.2a screenshots: creation ceremony (fate + a mutated genius), character Overview / Talents, hub with Train,
## training and seclusion dialogs, combat with awakened talents (V/B/N bar, aura, inspection).
func _shot(n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_%s_%s.png" % [OS.get_environment("SHOT_TAG") if OS.get_environment("SHOT_TAG") != "" else "m1b2a", n])
	print("shot ", n)

func _initialize() -> void:
	var sz := OS.get_environment("SHOT_SIZE")
	root.size = Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1])) if sz != "" else Vector2i(1920, 1080)
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true
	var cr: Node = load("res://scenes/create.tscn").instantiate()
	root.add_child(cr)
	await process_frame
	cr._set_origin("genius")
	cr.root = {"elements": {"lightning": 93}, "fused": ["earth", "water"]}
	cr.talents = {"physique": {"id": "emperor", "stage": 0, "hidden": false}, "bone": {"id": "sword_bone", "stage": 0, "hidden": false}, "eye": {"id": "double_pupil", "stage": 0, "hidden": false}}
	cr._refresh(true)
	for i in 50:
		await process_frame
	await _shot("create_genius_mid")
	for i in 200:
		await process_frame
	await _shot("create_genius")
	cr._set_origin("demonic")
	for i in 240:
		await process_frame
	await _shot("create_demonic")
	cr.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var cv := Cultivator.create("Lin Mo", "male", "genius", {"elements": {"lightning": 93}, "fused": ["earth", "water"]}, "fate", "cultivator", "choose", rng,
		{"physique": {"id": "tyrant", "stage": 1, "hidden": false}, "bone": {"id": "dragon_bone", "stage": 1, "hidden": false}, "eye": {"id": "heaven_eye", "stage": 1, "hidden": false}})
	var life := Life.start_new(cv, 4, "shot_tmp")
	life.c.realm = 2
	life.c.layer = 1
	life.c.foundation = 3
	life.c.base = life.c.needed() * 0.4
	life.c.spirit_stones = 640
	life.c.items = {"tempering_herbs": 3, "enlightenment_tea": 1}
	var hub: Node = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await _shot("hub")
	hub._open_training()
	await _shot("training")
	hub._close_dialog()
	hub._open_seclusion()
	await _shot("seclusion")
	hub._close_dialog()
	hub._open_character("Overview")
	await _shot("char_overview")
	hub.char_panel._show("Talents")
	await _shot("char_talents")
	hub.char_panel._show("Combat")
	await _shot("char_combat")
	hub.queue_free()
	await process_frame
	var o := life.fight_opts("event:bandits")
	root.set_meta("combat_opts", o)
	var cb: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(cb)
	await process_frame
	var w = cb.world
	w.set_physics_process(false)
	w.player_auto = true
	for i in 200:
		w.step(1.0 / 60.0)
		await process_frame
	var foes = w.hostile_actors(0).filter(func(a): return a.alive())
	if foes.size() > 0:
		w.hover_target = foes[0]
	await _shot("combat")
	quit()
