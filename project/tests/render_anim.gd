extends SceneTree
## M0g: render animation clips of rig v2 frame by frame (30 fps) for GIF previews.
## Optional user args: --clips=sword,fist,tech_swords,...  (default: all), --rig=<art/rigs folder> (default m_v2)
## Frames go to user://anim/<clip>_NNN.png; tools/anim_gif.py turns them into GIFs.

const FPS := 30.0
const GAME_SCALE := 0.17

## Ground line with marks that scroll at the run speed: a planted foot must stay on its mark.
class Ground extends Node2D:
	var scroll := 0.0
	func _draw() -> void:
		draw_line(Vector2(0, 0), Vector2(1280, 0), Color(0.45, 0.4, 0.32), 2.0)
		var step := 60.0
		var x := -fposmod(scroll, step)
		while x < 1280.0:
			draw_line(Vector2(x, 0), Vector2(x - 8, 12), Color(0.45, 0.4, 0.32), 2.0)
			x += step
const FORMS := {"sword": 0.42, "saber": 0.60, "spear": 0.55, "fist": 0.20, "palm": 0.60, "finger": 0.28, "spell": 0.50}
const WEAPONS := {"sword": "combo_sword_none", "saber": "combo_saber_none", "spear": "combo_spear_none"}
const TECHS := ["tech_swords", "tech_rain", "tech_seal", "tech_support", "tech_summon", "tech_divine", "tech_domain", "tech_slam"]
const STATES := ["idle", "run", "hurt", "death", "dash", "blink", "ward", "stun", "item_talisman", "item_pill"]

var rig: CutoutRig
var ground: Ground = null
var frame := 0
var rig_name := "m_v2"

func _initialize() -> void:
	root.size = Vector2i(620, 640)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(Color(0.87, 0.84, 0.75))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://anim"))
	var want := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--clips="):
			want = Array(a.substr(8).split(","))
		elif a.begins_with("--rig="):
			rig_name = a.substr(6)
	var clips := []
	for f in FORMS:
		clips.append(f)
	clips.append_array(TECHS)
	clips.append_array(STATES)
	for c in clips:
		if want.is_empty() or c in want:
			await _clip(c)
	quit()

func _new_rig(form: String) -> void:
	if rig:
		rig.queue_free()
	rig = CutoutRig.new()
	root.add_child(rig)
	rig.load_rig(rig_name, GAME_SCALE)   # the game's scale sets the run stride; the holder zooms in
	# load_rig puts the feet at the node origin; stand the figure in the window
	var holder := Node2D.new()
	root.add_child(holder)
	rig.reparent(holder)
	holder.position = Vector2(380, 820)
	holder.scale = Vector2.ONE * (0.42 / GAME_SCALE)
	if ground == null:
		ground = Ground.new()
		root.add_child(ground)
		ground.position = Vector2(0, 820)
		root.move_child(ground, 0)
	rig.set_facing(1)   # face right in previews
	rig.set_weapon(WEAPONS.get(form, ""), form)

func _shot(clip: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://anim/%s_%03d.png" % [clip, frame])
	frame += 1

func _play(clip: String, ctx: Dictionary, dur: float) -> void:
	var t := 0.0
	while t < dur:
		var c := ctx.duplicate()
		c["t"] = t if not ctx.has("t0") else float(ctx.t0) + t
		c["prog"] = clampf(t / dur, 0.0, 1.0)
		if ctx.has("overlay"):
			c["overlay_t"] = t
		c["facing"] = 1
		rig.animate(c, 1.0 / FPS)
		ground.scroll += float(c.get("vx", 0.0)) / FPS * (0.42 / GAME_SCALE)
		ground.queue_redraw()
		await process_frame
		await _shot(clip)
		t += 1.0 / FPS

func _clip(clip: String) -> void:
	frame = 0
	var form := clip if FORMS.has(clip) else ""
	_new_rig(form)
	await process_frame
	await _play(clip, {"move": "idle", "stance": form, "t0": 0.0}, 0.3)
	if FORMS.has(clip):
		var iv: float = FORMS[clip]
		for i in 3:
			await _play(clip, {"move": "atk_%s_%d" % [clip, i], "stance": form}, maxf(iv, 0.32) if i < 2 else float(RigAnim.MOVES["atk_%s_2" % clip]["len"]))
		await _play(clip, {"move": "idle", "stance": form, "t0": 1.0}, 0.5)
	elif clip.begins_with("tech_"):
		await _play(clip, {"move": clip, "stance": "", "t0": 0.0}, 0.9)
		await _play(clip, {"move": "idle", "stance": "", "t0": 1.0}, 0.5)
	elif clip.begins_with("item_"):
		await _play(clip, {"move": "idle", "stance": "", "t0": 0.3, "overlay": clip}, float(RigAnim.MOVES[clip]["len"]) + 0.1)
		await _play(clip, {"move": "idle", "stance": "", "t0": 1.0}, 0.3)
	else:
		var dur := {"idle": 2.6, "run": 1.24, "hurt": 0.5, "death": 1.0, "dash": 0.35, "blink": 0.3, "ward": 1.0, "stun": 1.4}
		var ctx := {"move": clip, "stance": "", "vx": 330.0 if clip == "run" else 0.0}
		if clip in ["idle", "run", "ward", "stun"]:
			ctx["t0"] = 0.0
		await _play(clip, ctx, float(dur.get(clip, 1.0)))
		if clip in ["hurt", "dash", "blink"]:
			await _play(clip, {"move": "idle", "stance": "", "t0": 1.0}, 0.4)
	print("clip ", clip, " frames ", frame)
