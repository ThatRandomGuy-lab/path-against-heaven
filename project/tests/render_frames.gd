extends SceneTree
## Paint-over sources for painted frames: rig v2 poses on an 832x1216 white canvas, fixed scale + foot anchor.
## --clips=atk_sword_0,... --form=sword --out=user://fbf ; frames at 12 fps (loops: N frames over the loop).
const W := 832
const H := 1216
const SCALE := 0.78
const ANCHOR := Vector2(360, 1186)
const CLIPS := {   # name: [frames, loop length or 0]
	"atk_sword_0": [6, 0.0], "atk_sword_1": [6, 0.0], "atk_sword_2": [7, 0.0],
	"idle": [6, 2.6], "run": [8, 0.62], "hurt": [5, 0.0], "dash": [4, 0.0]}

func _initialize() -> void:
	var form := "sword"
	var out := "user://fbf"
	var want := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--clips="): want = Array(a.substr(8).split(","))
		if a.begins_with("--form="): form = a.substr(7)
		if a.begins_with("--out="): out = a.substr(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var vp := SubViewport.new()
	vp.size = Vector2i(W, H)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var bg := ColorRect.new()
	bg.color = Color(1, 1, 1)
	bg.size = Vector2(W, H)
	vp.add_child(bg)
	for clip in CLIPS:
		if not want.is_empty() and not clip in want:
			continue
		var n: int = CLIPS[clip][0]
		var loop_len: float = CLIPS[clip][1]
		for i in n:
			var t: float = (loop_len * i / n) if loop_len > 0.0 else i / 12.0
			var holder := Node2D.new()
			vp.add_child(holder)
			holder.position = ANCHOR
			var rig := CutoutRig.new()
			holder.add_child(rig)
			rig.load_rig("m_v2", SCALE)
			rig.set_facing(1)
			rig.set_weapon({"sword": "combo_sword_none", "saber": "combo_saber_none", "spear": "combo_spear_none"}.get(form, ""), form)
			rig.set_weapon_part("hilt")
			var tt := 0.0
			while tt <= t + 0.0001:
				rig.animate({"move": clip, "t": tt, "stance": form, "facing": 1, "vx": 330.0 if clip == "run" else 0.0}, 1.0 / 60.0)
				tt += 1.0 / 60.0
			await process_frame
			await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png("%s/%s_%02d.png" % [out, clip, i])
			holder.queue_free()
			await process_frame
		print("clip ", clip, " ", n)
	quit()
