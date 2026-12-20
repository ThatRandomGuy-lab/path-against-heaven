extends SceneTree
## M1a.1: animation clips of the new beast rigs (boar quad, spirit ape brute, venom serpent chain, thunder hawk bird)
## for GIF previews. Frames go to user://anim/<beast>_<state>_NNN.png (tools/anim_grid.py makes a grid).

const FPS := 30.0
const BEASTS := {
	"boar": {"scale": 0.17, "states": [["idle", 1.2], ["run", 1.0], ["cast:charge", 0.8], ["cast:tusk", 0.5], ["hit", 0.4], ["dead", 1.0]]},
	"ape": {"scale": 0.19, "states": [["idle", 1.2], ["run", 1.0], ["cast:boulder", 0.9], ["cast:ape_slam", 0.9], ["cast:swipe", 0.5], ["hit", 0.4], ["dead", 1.0]]},
	"serpent": {"scale": 0.22, "states": [["idle", 1.4], ["run", 1.2], ["cast:spit", 0.6], ["cast:lunge", 0.5], ["hit", 0.4], ["dead", 1.0]]},
	"hawk": {"scale": 0.16, "states": [["idle", 1.2], ["run", 1.0], ["cast:dive", 0.8], ["cast:thunder_call", 0.8], ["hit", 0.4], ["dead", 1.2]]},
}
var frame := 0

func _initialize() -> void:
	root.size = Vector2i(1000, 1000)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(Color(0.87, 0.84, 0.75))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://anim"))
	for b in BEASTS:
		for st in BEASTS[b].states:
			await _clip(b, st[0], st[1])
	quit()

func _clip(beast: String, state: String, dur: float) -> void:
	var holder := Node2D.new()
	root.add_child(holder)
	holder.position = Vector2(500, 760)
	holder.scale = Vector2.ONE * 2.2
	var rig := CutoutRig.new()
	holder.add_child(rig)
	rig.load_rig(beast, float(BEASTS[beast].scale))
	rig.set_facing(1)
	if beast == "hawk":
		rig.hover = 70.0 / float(BEASTS[beast].scale)
	var shadow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(Vector2(cos(TAU * i / 20.0) * 60.0, sin(TAU * i / 20.0) * 14.0))
	shadow.polygon = pts
	shadow.color = Color(0, 0, 0, 0.18)
	holder.add_child(shadow)
	holder.move_child(shadow, 0)
	frame = 0
	var clip := "%s_%s" % [beast, state.replace("cast:", "")]
	var t := 0.0
	while t < dur:
		rig.pose(state, t + 0.5, t, clampf(t / dur, 0.0, 1.0))
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://anim/%s_%03d.png" % [clip, frame])
		frame += 1
		t += 1.0 / FPS
	print("clip ", clip, " frames ", frame)
	holder.queue_free()
	await process_frame
