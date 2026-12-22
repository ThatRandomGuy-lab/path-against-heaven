extends SceneTree
## L1.6: the five village buildings from kit parts, with kit people for scale. OUT = png path.
func _initialize() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1920, 1080)
	var bg := ColorRect.new(); bg.color = Color(0.72, 0.7, 0.52); bg.size = Vector2(1920, 1080); root.add_child(bg)
	var w := Node2D.new(); w.scale = Vector2(0.62, 0.62); w.y_sort_enabled = true; root.add_child(w)
	var spots := {"home": Vector2(520, 700), "shop": Vector2(1420, 700), "gate": Vector2(2560, 720), "tavern": Vector2(860, 1560), "clinic": Vector2(2320, 1560)}
	for k in spots:
		var b := Building.new(); w.add_child(b); b.position = spots[k]; b.build(Building.PLANS[k])
	var rng := RandomNumberGenerator.new(); rng.seed = 21
	for i in 12:
		var p := PersonLook.make(rng, ["male", "female"][i % 2])
		var f := PersonLook.figure(p, [16.0, 24.0, 41.0, 74.0][i % 4], 80.0, [[0.09, 0.35, 0.9], [0.58, 0.3, 1.1], [0.3, 0.25, 1.0], [0.02, 0.5, 0.95]][rng.randi_range(0, 3)])
		var h := Node2D.new(); w.add_child(h); h.position = Vector2(180 + i * 245, 800 if i % 3 else 850) + (Vector2(0, 850) if i % 2 else Vector2.ZERO)
		var r := CutoutRig.new(); h.add_child(r); r.load_rig(f.rig, 0.17, f.body); r.apply_look(f); r.set_facing([-1, 1][i / 2 % 2])
		for k in 12: r.animate({"move": "idle" if i % 4 else "run", "t": 0.1 * i, "no_blend": true, "stance": ""}, 0.05)
	for f in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("OUT")); quit()
