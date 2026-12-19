extends SceneTree
## Visual check (needs a display: xvfb-run + --rendering-driver opengl3).
## Renders a contact sheet of rig poses to user://rig_poses.png.

func _initialize() -> void:
	var poses := [["idle", 0.0, 0.0], ["run", 0.0, 0.0], ["run", 0.14, 0.0], ["attack", 0.0, 0.12],
		["attack", 0.0, 0.3], ["cast", 0.0, 0.4], ["hit", 0.0, 0.05], ["dash", 0.0, 0.1], ["death", 0.0, 1.0]]
	root.size = Vector2i(1800, 700)
	var bg := ColorRect.new(); bg.color = Color(0.16, 0.16, 0.2); bg.size = Vector2(1800, 700)
	root.add_child(bg)
	for i in poses.size():
		var r := CutoutRig.new()
		root.add_child(r)
		r.load_rig("m_base", 0.42)
		r.frozen = true
		r.position = Vector2(110 + i * 195, 400)
		r.pose(poses[i][0], poses[i][1], poses[i][2])
		var l := Label.new(); l.text = poses[i][0]; l.position = Vector2(60 + i * 195, 650)
		root.add_child(l)
	for f in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://rig_poses.png")
	print("saved ", ProjectSettings.globalize_path("user://rig_poses.png"))
	quit()
