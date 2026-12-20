extends SceneTree
## M0g: painted frames in game (hero, sword form) with the live blade overlay.
func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	root.set_meta("combat_opts", {"mode": "duel_rival", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"})
	var scene: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var w = scene.world
	w.set_physics_process(false)
	var foe = w.actors[1]
	foe.speed = 0.0; w.brains[foe].dodge_chance = 0.0; foe.max_hp = 1e6; foe.hp = 1e6
	w.brains[foe].stress = false
	w.hero.position = foe.position + Vector2(-520, 40)
	var shots := [[0, "idle"], [4, "slash1"], [12, "slash1b"], [30, "slash2"], [60, "thrust"]]
	var f := 0
	var basic_at := [2, 28, 56]
	for i in 80:
		w.hero.aim = foe.hit_center()
		if i in basic_at:
			w.hero.basic_cd = 0.0
			w.hero._fire_basic()
		w.step(1.0 / 60.0)
		await process_frame
		for s in shots:
			if s[0] == i:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://shot_fr_%s.png" % s[1])
	quit()
