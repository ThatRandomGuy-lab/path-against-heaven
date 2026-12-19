extends SceneTree
## Visual check of set-piece effects: blade screen, sunburst spears, glyph, summon, thunder.
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_%s.png" % name)
	print("shot ", name)

func _initialize() -> void:
	root.size = Vector2i(1920, 1080)
	Controls.ensure()
	root.set_meta("combat_opts", {"mode": "duel_rival", "element": "fire", "form": "sword", "companions": 0, "realm": "fe"})
	var scene: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var w = scene.world
	var foe = w.actors[1]
	foe.speed = 0.0
	w.brains[foe].dodge_chance = 0.0
	foe.max_hp = 1e6; foe.hp = 1e6
	w.hero.position = foe.position + Vector2(-480, 40)
	for f in 20: await process_frame
	w.cast_tech(w.hero, "sword_wall", foe.hit_center())
	w.cast_tech(w.hero, "summon_beast", foe.hit_center())
	for f in 18: await process_frame
	await _shot("vfx_wall")
	for f in 60: await process_frame
	w.cast_tech(w.hero, "spear_halo", foe.hit_center())
	w.add_glyph(foe.hit_center() + Vector2(0, -20), "五", Color(0.08, 0.07, 0.06))
	for f in 12: await process_frame
	await _shot("vfx_halo")
	for f in 30: await process_frame
	w.cast_tech(w.hero, "thunder", foe.hit_center())
	for f in 34: await process_frame
	await _shot("vfx_thunder")
	quit()
