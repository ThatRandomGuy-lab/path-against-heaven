extends SceneTree
## Visual check of painted per-path projectiles (form x element, form-only, element-only).
## Optional user arg: --paths=sword:fire,sword:none,... (default: the pilot set)
func _adv(w, n: int) -> void:
	for k in n:
		w.step(1.0 / 60.0)
	await process_frame
	await process_frame

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	var paths := ["sword:fire", "sword:none", "spell:fire", "fist:water"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--paths="):
			paths = Array(a.substr(8).split(","))
	for pth in paths:
		var fe: PackedStringArray = pth.split(":")
		root.set_meta("combat_opts", {"mode": "duel_rival", "element": fe[1], "form": fe[0], "companions": 0, "situational": "none", "realm": "fe"})
		var scene: Node = load("res://scenes/combat.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		var w = scene.world
		w.set_physics_process(false)
		var foe = w.actors[1]
		foe.speed = 0.0; w.brains[foe].dodge_chance = 0.0; foe.max_hp = 1e6; foe.hp = 1e6
		w.brains[foe].stress = false
		w.hero.position = foe.position + Vector2(-620, 40)
		await _adv(w, 2)
		for k in 4:
			w.fire_basic(w.hero, foe.hit_center() + Vector2(0, (k - 1.5) * 50))
			await _adv(w, 6)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://shot_path_%s_%s.png" % [fe[0], fe[1]])
		print("shot ", pth)
		scene.queue_free()
		await process_frame
	quit()
