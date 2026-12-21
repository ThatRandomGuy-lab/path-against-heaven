extends SceneTree
## M1b.2c 2.2: screenshots of the secret realms: the world map (the three 秘 markers), the Ancient Shrine
## selected with its route, and the hub at the Fallen Immortal's Cave Abode (Enter button), then sealed.
## Run: SHOT_TAG=realms SHOT_SIZE=1920x1080 godot --rendering-driver opengl3 -s res://tests/render_realms.gd
var fails := 0
var tag := "realms"
var sz := "1920x1080"
var sub: SubViewport

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _all(n: Node) -> Array:
	var out: Array = []
	for ch in n.get_children():
		out.append(ch)
		out.append_array(_all(ch))
	return out

func _shot(n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = sub.get_texture().get_image()
	var file := "shot_%s_%s_%s.png" % [tag, sz, n]
	img.save_png("user://" + file)
	print("shot ", ProjectSettings.globalize_path("user://" + file))

func _initialize() -> void:
	if OS.get_environment("SHOT_TAG") != "": tag = OS.get_environment("SHOT_TAG")
	if OS.get_environment("SHOT_SIZE") != "": sz = OS.get_environment("SHOT_SIZE")
	Controls.ensure()
	UiTheme.rebuild(self)
	GameSettings.load_once()
	GameSettings.adult_asked = true
	sub = SubViewport.new()
	sub.size = Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1]))
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var cv := Cultivator.create("Lin Mo", "male", "qingxu", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 21, "shot_tmp_realms")
	var mp: Control = load("res://scenes/world_map.tscn").instantiate()
	mp.theme = UiTheme.get_theme()
	sub.add_child(mp)
	for i in 4:
		await process_frame
	mp._show_place("ancient_shrine")
	for i in 2:
		await process_frame
	var side := ""
	for d in _all(mp.side):
		if d is Label:
			side += String((d as Label).text) + "\n"
	check(side.contains("Ancient Shrine Secret Realm") and side.contains("Route: 3 days"), "the map shows the Ancient Shrine Secret Realm, 3 days from the sect")
	await _shot("map_shrine")
	mp.queue_free()
	life.c.location = "fallen_abode"
	var hub: Control = load("res://scenes/residence.tscn").instantiate()
	hub.theme = UiTheme.get_theme()
	sub.add_child(hub)
	for i in 5:
		await process_frame
	var btn: Button = null
	for d in _all(hub):
		if d is Button and String((d as Button).text).begins_with("Enter Fallen Immortal"):
			btn = d
	check(btn != null and not btn.disabled, "the hub at the cave abode has an Enter button")
	await _shot("hub_abode")
	hub.queue_free()
	SecretRealm.clear(life, "fallen_abode")
	var hub2: Control = load("res://scenes/residence.tscn").instantiate()
	hub2.theme = UiTheme.get_theme()
	sub.add_child(hub2)
	for i in 5:
		await process_frame
	var b2: Button = null
	for d in _all(hub2):
		if d is Button and String((d as Button).text).contains("sealed, opens in"):
			b2 = d
	check(b2 != null and b2.disabled, "after the clear the Enter button is disabled and says when it opens")
	await _shot("hub_abode_sealed")
	hub2.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp_realms.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
