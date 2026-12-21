extends SceneTree
## M1b.2c 1.5: screenshots of the minimal creation start cards and the Wanderer's hut hub, at SHOT_SIZE (default
## 1920x1080), rendered through a SubViewport with the game theme set on each scene root (as render_title.gd does).
## Shots land in user:// (%APPDATA%\Godot\app_userdata\Path Against Heaven\):
##   shot_<SHOT_TAG>_<SHOT_SIZE>_create_starts.png       the creation screen with the 4 start cards
##   shot_<SHOT_TAG>_<SHOT_SIZE>_create_wanderer.png     the Wanderer card selected
##   shot_<SHOT_TAG>_<SHOT_SIZE>_wanderer_hub.png        the Wanderer's place hub (the rented hut)
##   shot_<SHOT_TAG>_<SHOT_SIZE>_wanderer_map.png        the world map with the hut selected
##   shot_<SHOT_TAG>_<SHOT_SIZE>_wanderer_map_route.png  the map routing from the hut to Qinghe City
## Run: SHOT_TAG=starts SHOT_SIZE=1920x1080 godot --rendering-driver opengl3 -s res://tests/render_starts.gd

var fails := 0
var tag := "starts"
var sz := "1920x1080"

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _all(n: Node) -> Array:
	var out: Array = []
	for ch in n.get_children():
		out.append(ch)
		out.append_array(_all(ch))
	return out

func _sub_shot(sub: SubViewport, n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = sub.get_texture().get_image()
	var file := "shot_%s_%s_%s.png" % [tag, sz, n]
	img.save_png("user://" + file)
	print("shot ", ProjectSettings.globalize_path("user://" + file), " ", img.get_size())

func _initialize() -> void:
	var t := OS.get_environment("SHOT_TAG")
	if t != "": tag = t
	var s := OS.get_environment("SHOT_SIZE")
	if s != "": sz = s
	Controls.ensure()
	UiTheme.rebuild(self)
	GameSettings.load_once()
	GameSettings.adult_asked = true   # memory only
	var dims := Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1]))
	var sub := SubViewport.new()
	sub.size = dims
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)

	# ---- creation screen: 4 start cards
	var cr: Control = load("res://scenes/create.tscn").instantiate()
	cr.theme = UiTheme.get_theme()
	sub.add_child(cr)
	for i in 6:
		await process_frame
	check(cr.start_btns.size() == 4, "creation shows 4 start cards")
	var card_ok := true
	for st_id in ["qingxu", "xuanji", "xuesha", "wanderer"]:
		var b: Button = cr.start_btns.get(st_id)
		var sd: Dictionary = Cultivation.STARTS[st_id]
		if b == null or not cr.card_text(st_id).begins_with(String(sd.name)) or not cr.card_text(st_id).contains(String(sd.blurb)):
			card_ok = false
	check(card_ok, "each card shows the start's name and blurb")
	check(cr.start_btns.qingxu.button_pressed and cr.start == "qingxu", "Qingxu servant is selected by default")
	cr._go(1)   # 1.7: the start cards are page 2
	for i in 3:
		await process_frame
	var mid: Control = cr.page_scroll
	var pr: Rect2 = mid.get_global_rect()
	var clip := ""
	for d in _all(mid):
		if d is Control and (d as Control).is_visible_in_tree():
			var r: Rect2 = (d as Control).get_global_rect()
			if r.size.x > 0.5 and r.size.y > 0.5 and not pr.grow(1.0).encloses(r):
				clip = "%s %s outside %s" % [d.get_class(), str(r), str(pr)]
	check(clip == "", "nothing in the start panel is clipped%s" % ("" if clip == "" else " — " + clip))
	await _sub_shot(sub, "create_starts")
	cr.start_btns.wanderer.pressed.emit()
	await process_frame
	check(cr.start == "wanderer" and cr.start_btns.wanderer.button_pressed and not cr.start_btns.qingxu.button_pressed, "pressing the Wanderer card updates the choice")
	await _sub_shot(sub, "create_wanderer")
	cr.queue_free()
	for i in 2:
		await process_frame

	# ---- a Wanderer life and its hub (the rented hut)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var cv := Cultivator.create("Lin Mo", "male", "wanderer", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 12, "shot_tmp_starts")
	check(cv.location == "qinghe_outskirts" and not life.cave_here().is_empty(), "the Wanderer starts in the hut at Qinghe Outskirts")
	var hub: Control = load("res://scenes/residence.tscn").instantiate()
	hub.theme = UiTheme.get_theme()
	sub.add_child(hub)
	for i in 5:
		await process_frame
	var hub_txt := ""
	for d in _all(hub):
		if d is Label and (d as Label).is_visible_in_tree():
			hub_txt += String((d as Label).text) + "\n"
	check(hub_txt.contains("Wanderer · male") and hub_txt.contains("The black seed") and hub_txt.contains("your hut"), "the hub shows the start name, the black seed for everyone, and the hut as your cave")
	await _sub_shot(sub, "wanderer_hub")
	hub.queue_free()
	for i in 2:
		await process_frame

	# ---- the world map with the Wanderer's hut selected
	var mp: Control = load("res://scenes/world_map.tscn").instantiate()
	mp.theme = UiTheme.get_theme()
	sub.add_child(mp)
	for i in 4:
		await process_frame
	mp._show_place("qinghe_outskirts")
	for i in 2:
		await process_frame
	var side_txt := ""
	for d in _all(mp.side):
		if d is Label:
			side_txt += String((d as Label).text) + "\n"
	check(side_txt.contains("Qinghe Outskirts") and side_txt.contains("your hut here: 1.0"), "the map shows Qinghe Outskirts as your hut (qi 1.0)")
	await _sub_shot(sub, "wanderer_map")
	mp._show_place("qinghe_city")
	for i in 2:
		await process_frame
	side_txt = ""
	for d in _all(mp.side):
		if d is Label:
			side_txt += String((d as Label).text) + "\n"
	check(side_txt.contains("Route: 2 days") and side_txt.contains("Qinghe Outskirts"), "the map routes from the hut to Qinghe City in 2 days")
	await _sub_shot(sub, "wanderer_map_route")
	mp.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp_starts.json"))
	GameSettings.adult_asked = true
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
