extends SceneTree
## Render single rig poses large on white (paint-over sources). --poses=name:move:t[:form],...
func _initialize() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(Color(1, 1, 1))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://pose"))
	var specs := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--poses="):
			specs = Array(a.substr(8).split(","))
	for sp in specs:
		var f: PackedStringArray = sp.split(":")
		var form := f[3] if f.size() > 3 else ""
		var holder := Node2D.new()
		root.add_child(holder)
		var rig := CutoutRig.new()
		holder.add_child(rig)
		rig.load_rig("m_v2", 0.62)
		holder.position = Vector2(960, 1040)
		rig.set_facing(1)
		var weapons := {"sword": "combo_sword_none", "saber": "combo_saber_none", "spear": "combo_spear_none"}
		rig.set_weapon(weapons.get(form, ""), form)
		# settle springs and cross-fades by stepping up to the requested time
		var t := 0.0
		var target := float(f[2])
		while t <= target:
			rig.animate({"move": f[1], "t": t, "prog": clampf(t, 0.0, 1.0), "stance": form, "facing": 1, "vx": 330.0 if f[1] == "run" else 0.0}, 1.0 / 60.0)
			t += 1.0 / 60.0
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://pose/%s.png" % f[0])
		print("pose ", f[0])
		holder.queue_free()
		await process_frame
	quit()
