extends SceneTree
## M0g: painted-frame demo captured in game (30 fps) for a GIF.
func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://demo"))
	root.set_meta("combat_opts", {"mode": "duel_rival", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"})
	var scene: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var w = scene.world
	w.set_physics_process(false)
	var foe = w.actors[1]
	foe.speed = 0.0; w.brains[foe].dodge_chance = 0.0; foe.max_hp = 1e6; foe.hp = 1e6
	w.brains.erase(foe)
	var h = w.hero
	h.position = foe.position + Vector2(-700, 40)
	w.camera.zoom = Vector2(1.7, 1.7)
	var f := 0
	var plan := []   # [frame_from, action]
	for i in 380:
		h.aim = foe.hit_center()
		h.move = Vector2.ZERO
		if i in [36, 62, 88]:
			h.basic_cd = 0.0
			h._fire_basic()
		if i >= 140 and i < 190:
			h.move = Vector2(1, 0)
		if i == 200:
			h.want_move_art = true
		if i == 201:
			h.want_move_art = false
		if i == 250:
			h.take_hit(80.0, h.position + Vector2(120, -40), 160.0, {}, foe)
		if i >= 300 and i < 320:
			h.move = Vector2(-1, 0)   # turn around and run back
		if i == 340:
			h._start_cast("fan", "cast")
		w.step(1.0 / 60.0)
		w.camera.position = h.position + Vector2(140, -80)
		await process_frame
		if i % 2 == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://demo/d_%03d.png" % f)
			f += 1
	print("frames ", f)
	quit()
