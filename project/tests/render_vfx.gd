extends SceneTree
## Visual check of projectile art + showpieces with manual stepping (deterministic frames).
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_%s.png" % name)
	print("shot ", name)

func _adv(w, n: int) -> void:
	for k in n:
		w.step(1.0 / 60.0)
	await process_frame
	await process_frame

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	for spec in [["fire", "sword", "vfx_firesword"], ["lightning", "spell", "vfx_lightning"], ["water", "palm", "vfx_waterpalm"]]:
		root.set_meta("combat_opts", {"mode": "duel_rival", "element": spec[0], "form": spec[1], "companions": 0, "situational": "none", "realm": "fe"})
		var scene: Node = load("res://scenes/combat.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		var w = scene.world
		w.set_physics_process(false)
		var foe = w.actors[1]
		foe.speed = 0.0; w.brains[foe].dodge_chance = 0.0; foe.max_hp = 1e6; foe.hp = 1e6
		w.brains[foe].stress = false
		w.hero.position = foe.position + Vector2(-520, 60)
		await _adv(w, 2)
		w.hero.aim = foe.hit_center()
		for k in 3:
			w.fire_basic(w.hero, foe.hit_center())
			await _adv(w, 7)
		w.cast_tech(w.hero, "fan", foe.hit_center())
		await _adv(w, 6)
		await _shot(spec[2])
		scene.queue_free()
		await process_frame
	# showpieces
	root.set_meta("combat_opts", {"mode": "duel_rival", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"})
	var sc: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(sc)
	await process_frame
	var w2 = sc.world
	w2.set_physics_process(false)
	var f2 = w2.actors[1]
	f2.speed = 0.0; f2.max_hp = 1e6; f2.hp = 1e6; w2.brains[f2].dodge_chance = 0.0
	w2.hero.position = f2.position + Vector2(-560, 80)
	w2.cast_tech(w2.hero, "sword_storm", f2.hit_center())
	w2.hero.aim = f2.position + Vector2(-60, 160)
	w2.hero.items[4].count = 2
	w2.hero._use_item(4)
	await _adv(w2, 30)
	await _shot("vfx_storm_meteor")
	await _adv(w2, 20)
	w2.cast_tech(w2.hero, "thunder", f2.position + Vector2(0, -10))
	w2.cast_tech(w2.hero, "sword_rain", f2.position + Vector2(-250, 120))
	await _adv(w2, 26)
	await _shot("vfx_thunder_rain")
	quit()
