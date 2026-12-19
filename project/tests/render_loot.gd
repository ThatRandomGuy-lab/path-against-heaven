extends SceneTree
## Visual check of the painted loot icons lying on the battlefield.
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
	foe.speed = 0.0
	w.brains[foe].stress = false
	var c: Vector2 = w.hero.position + Vector2(380, -40)
	var kinds := [["manual", "manual_mortal", "mortal"], ["manual", "manual_spirit", "spirit"], ["manual", "manual_earth", "earth"],
		["manual", "manual_heaven", "heaven"], ["manual", "manual_jiuchong", "jiuchong"], ["stones", "spirit_stone", "spirit"],
		["core", "beast_core", "earth"], ["item", "vitality_pill", "spirit"], ["herb", "spirit_herb", "spirit"], ["item", "talisman", "spirit"]]
	for i in kinds.size():
		var k: Array = kinds[i]
		w.loot.append({"kind": "show", "icon": k[1], "grade": k[2], "pos": c + Vector2((i % 5) * 110, (i / 5) * 120), "t": i * 0.3})
	for k in 20:
		w.step(1.0 / 60.0)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_loot.png")
	print("shot loot")
	quit()
