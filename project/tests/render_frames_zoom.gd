extends SceneTree
## M0g: painted frames + live blade, zoomed, no projectiles (animation only).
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
	foe.visible = false
	foe.position += Vector2(3000, 0)
	var h = w.hero
	h.facing = 1
	h.aim = h.position + Vector2(600, -h.body_h * 0.42)
	w.camera.zoom = Vector2(2.4, 2.4)
	w.camera.position = h.position + Vector2(0, -60)
	w.camera.reset_smoothing()
	var i := 0
	for chain in 3:
		h.chain_idx = (chain + 2) % 3
		h.atk_t0 = -10.0 if chain == 0 else h.clock - 0.3
		h.chain_idx = chain - 1 if chain > 0 else 2
		h.atk_t0 = h.clock - (0.3 if chain > 0 else 10.0)
		# mimic _fire_basic's animation bookkeeping without spawning a projectile
		h.chain_idx = chain
		h.atk_t0 = h.clock
		h.atk_move = "atk_sword_%d" % chain
		h._enter("attack", 0.3)
		for k in 6:
			h.step(1.0 / 12.0)
			w.camera.position = h.position + Vector2(0, -60)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://zoom_%02d.png" % i)
			# same instant with the cut-out rig body shown instead of the painted frame
			h.frame_spr.visible = false
			h.rig.set_body_visible(true)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://zoomrig_%02d.png" % i)
			print("frame ", i, " t=", h.clock - h.atk_t0, " tex=", h.frame_spr.texture.resource_path.get_file())
			i += 1
	quit()
