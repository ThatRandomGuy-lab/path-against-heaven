extends SceneTree
## Every building plan as a cut-out picture with transparent background, for tools/places/pictures.py.
## VARIANT = nosign (no boards and banners) | roof (no boards, black tiles: the difference shows where the roof is).
## OUT = folder. Writes <plan>.png and anchors.json {plan: [x, y]} (the ground point in the picture).
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var out := OS.get_environment("OUT")
	DirAccess.make_dir_recursive_absolute(out)
	var v := SubViewport.new()
	v.size = Vector2i(1800, 1500)
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var anchors := {}
	var kind := OS.get_environment("VARIANT")
	for k in Building.PLANS:
		var b := Building.new()
		b.position = Vector2(900, 1420)
		v.add_child(b)
		var plan: Dictionary = (Building.PLANS[k] as Dictionary).duplicate(true)
		if String(plan.get("roof", "")) == "xu":   # its roof parts carry mended boards, which the painter turns into signs
			plan["roof"] = "tile"
			plan["tiles"] = Color(0.92, 1.28, 0.86)
		if kind != "":
			plan["signs"] = []
		if kind == "roof":
			plan["tiles"] = Color(0.1, 0.1, 0.1)
		b.build(plan)
		b.scale = Vector2.ONE
		for f in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var im := v.get_texture().get_image()
		var r := im.get_used_rect()
		if kind != "":   # the same frame as the full picture
			im.save_png("%s/%s.png" % [out, k])
			v.remove_child(b)
			b.free()
			continue
		if OS.get_environment("FULL") != "":
			im.save_png("%s/%s_full.png" % [out, k])
		im.get_region(r).save_png("%s/%s.png" % [out, k])
		anchors[k] = [900 - r.position.x, 1420 - r.position.y]
		v.remove_child(b)
		b.free()
	if kind != "":
		quit()
		return
	var f := FileAccess.open(out + "/anchors.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(anchors))
	f.close()
	print("RESULT: OK (%d plans)" % anchors.size())
	quit()
