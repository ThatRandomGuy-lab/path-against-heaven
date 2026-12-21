extends SceneTree
## M1b.2c 1.2 render check: hostile warning circles are darker, element-coloured, with an opaque rim and a
## fill that grows as the strike nears; player strikes keep today's pale look.
## Saved to user://shot_<SHOT_TAG>_<SHOT_SIZE>_<name>.png, rendered through a SubViewport of exactly
## SHOT_SIZE so Windows' desktop clamp cannot change the canvas:
##   trib_early, trib   Foundation tribulation wave 3 lightning, early and mid telegraph
##   slam               the elder's blood slam mid-telegraph
##   spit, puddle       serpent spit telegraph, then the live poison puddle
##   player             the hero's own thunder strike (pale, unchanged)
## Run: SHOT_TAG=warn SHOT_SIZE=1920x1080 godot --rendering-driver opengl3 -s res://tests/render_warnings.gd

var tag := "warn"
var sz := "1920x1080"

func _shot(sub: SubViewport, n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = sub.get_texture().get_image()
	var file := "shot_%s_%s_%s.png" % [tag, sz, n]
	img.save_png("user://" + file)
	print("shot ", ProjectSettings.globalize_path("user://" + file), " ", img.get_size())

func _open(opts: Dictionary) -> Dictionary:
	var dims := Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1]))
	var sub := SubViewport.new()
	sub.size = dims
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)
	root.set_meta("combat_opts", opts)
	var scene: Node = load("res://scenes/combat.tscn").instantiate()
	sub.add_child(scene)
	await process_frame
	var w: CombatWorld = scene.world
	w.set_physics_process(false)
	# a frame may have been simulated before physics processing stopped: drop anything it spawned
	w.bullets.count = 0
	w.hazards.clear()
	w.fx.clear()
	w.emitters.clear()
	for i in 2:
		await process_frame
	return {"sub": sub, "scene": scene, "world": w}

func _adv(w: CombatWorld, secs: float) -> void:
	var n := int(round(secs * 60.0))
	for i in n:
		w.step(1.0 / 60.0)
	await process_frame

## Keep the controlled character under the middle of the frame (no mouse lead, no camera smoothing lag).
func _snap_cam(w: CombatWorld) -> void:
	if w.camera:
		w.camera.position = w.player.position + Vector2(0, -60)
		w.camera.reset_smoothing()

## Hold an enemy still so only the warning circle being checked is in the shot.
func _freeze(a: Actor) -> void:
	a.speed = 0.0
	a.basic_cd = 1e9
	for id in a.enemy_techs:
		a.cds[id] = 1e9
	a._enter("idle")   # cancel a cast the brain may have started on the first simulated frame

func _initialize() -> void:
	var t := OS.get_environment("SHOT_TAG")
	if t != "":
		tag = t
	var s := OS.get_environment("SHOT_SIZE")
	if s != "":
		sz = s
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true
	var base := {"element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"}

	# 1) tribulation: wave 3 (3 bolts around the hero), early and mid telegraph
	var o1 := base.duplicate()
	o1["mode"] = "tribulation"
	var d1: Dictionary = await _open(o1)
	var w1: CombatWorld = d1.world
	w1.trib_phase = 2
	w1.trib_t = 0.0
	w1.trib_next = 0.0
	await _adv(w1, 0.14)
	_snap_cam(w1)
	await _shot(d1.sub, "trib_early")
	await _adv(w1, 0.44)
	_snap_cam(w1)
	await _shot(d1.sub, "trib")
	d1.sub.queue_free()
	await process_frame

	# 2) elder slam (blood -> dark red) mid-telegraph
	var o2 := base.duplicate()
	o2["mode"] = "duel_elder"
	var d2: Dictionary = await _open(o2)
	var w2: CombatWorld = d2.world
	_freeze(w2.boss)
	w2.hero.position = w2.boss.position + Vector2(-190, 30)
	w2.cast_tech(w2.boss, "slam", w2.hero.position)
	await _adv(w2, 0.60)
	_snap_cam(w2)
	await _shot(d2.sub, "slam")
	d2.sub.queue_free()
	await process_frame

	# 3) serpent spit: poison warning mid-telegraph, then the live puddle; then the hero's own thunder for contrast
	var o3 := base.duplicate()
	o3["mode"] = "encounter"
	o3["encounter"] = "herb_guardian"
	o3["region"] = "baishou"
	o3["enemies"] = [["serpent", 1]]
	var d3: Dictionary = await _open(o3)
	var w3: CombatWorld = d3.world
	var sn: Actor = null
	for a in w3.actors:
		if a != w3.hero:
			sn = a
			break
	if sn != null:
		_freeze(sn)
		w3.cast_tech(sn, "spit", w3.hero.position + Vector2(150, 10))
	await _adv(w3, 0.35)
	_snap_cam(w3)
	await _shot(d3.sub, "spit")
	await _adv(w3, 0.95)
	_snap_cam(w3)
	await _shot(d3.sub, "puddle")
	w3.cast_tech(w3.hero, "thunder", w3.hero.position + Vector2(-230, -30))
	await _adv(w3, 0.30)
	_snap_cam(w3)
	await _shot(d3.sub, "player")
	d3.sub.queue_free()
	await process_frame
	quit()
