extends SceneTree
## M1b.2c 1.4b: screenshots and layout checks for the shared Settings panel in the cave (place hub) and over the
## battle pause menu. Shots land in user:// (%APPDATA%\Godot\app_userdata\Path Against Heaven\):
##   shot_<SHOT_TAG>_<SHOT_SIZE>_cave_settings.png
##   shot_<SHOT_TAG>_<SHOT_SIZE>_pause_menu.png
##   shot_<SHOT_TAG>_<SHOT_SIZE>_pause_settings.png
## Rendered through a SubViewport of exactly SHOT_SIZE (as render_title.gd) and with the game theme set on each
## scene root, because the window theme does not cross into a SubViewport.
## Run: SHOT_TAG=settings_places SHOT_SIZE=1920x1080 godot --rendering-driver opengl3 -s res://tests/render_settings_places.gd

var fails := 0
var tag := "settings_places"
var sz := "1920x1080"
var adult0 := false
var asked0 := false

func check(c: bool, m: String) -> void:
	if c:
		print("PASS ", m)
	else:
		fails += 1
		print("FAIL ", m)

func _all(n: Node) -> Array:
	var out: Array = []
	for ch in n.get_children():
		out.append(ch)
		out.append_array(_all(ch))
	return out

func _shown(n: Node, root_node: Node) -> bool:
	var cur: Node = n
	while cur != null and cur != root_node:
		if cur is CanvasItem and not (cur as CanvasItem).visible:
			return false
		cur = cur.get_parent()
	return true

func _find_button(n: Node, prefix: String) -> Button:
	for d in _all(n):
		if d is Button and not (d is OptionButton) and String((d as Button).text).begins_with(prefix):
			return d as Button
	return null

func _first_of(n: Node, cls: Variant) -> Node:
	for d in _all(n):
		if is_instance_of(d, cls):
			return d
	return null

## "" if the panel and every visible control inside it lie inside vp.
func _clip_problem(panel: Control, vp: Rect2, only_shown := false, root_node: Node = null) -> String:
	var pr: Rect2 = panel.get_global_rect()
	if not vp.grow(0.5).encloses(pr):
		return "panel %s outside viewport %s" % [str(pr), str(vp)]
	for d in _all(panel):
		if d is Control:
			if only_shown and not _shown(d, root_node):
				continue
			var r: Rect2 = (d as Control).get_global_rect()
			if r.size.x > 0.5 and r.size.y > 0.5 and not pr.grow(1.0).encloses(r):
				return "%s %s outside panel %s" % [d.get_class(), str(r), str(pr)]
	return ""

func _sub_shot(sub: SubViewport, n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = sub.get_texture().get_image()
	var file := "shot_%s_%s_%s.png" % [tag, sz, n]
	img.save_png("user://" + file)
	print("shot ", ProjectSettings.globalize_path("user://" + file), " ", img.get_size())

func _panel_checks(sp: SettingsPanel, where: String, with_size: bool) -> void:
	var seq: Array = []
	var p_labels: Array = []
	var p_options: Array = []
	for d in _all(sp):
		if not _shown(d, sp):
			continue
		if d is OptionButton:
			seq.append("DisplayDropdown")
			p_options.append(d)
		elif d is Button:
			seq.append(String((d as Button).text))
		elif d is Label:
			seq.append(String((d as Label).text))
			p_labels.append(d)
	var want := ["Settings", "18+ content: ", "Adult scenes involve adults only", "Dark path: ", "Dark-path choices let you do cruel things", "Event density: ",
		"Calm ×0.6 · Normal ×1 · Eventful ×1.5 events.", "Screen shake: "]
	if with_size:
		want.append("Text size: ")
	want.append_array(["Display:", "DisplayDropdown", "Close"])
	var seq_ok: bool = seq.size() == want.size()
	if seq_ok:
		for i in want.size():
			if not String(seq[i]).begins_with(String(want[i])):
				seq_ok = false
	check(seq_ok, "[%s] Settings items in order%s: %s" % [where, ("" if with_size else " (no Text size row)"), str(seq)])
	var ink_ok := true
	var pale := ""
	for l in p_labels:
		var col: Color = (l as Label).get_theme_color("font_color")
		if col.get_luminance() > 0.35:
			ink_ok = false
			pale = String((l as Label).text)
	check(ink_ok, "[%s] every Settings label is dark ink on parchment%s" % [where, ("" if ink_ok else " (pale: %s)" % pale)])
	var disp_ok: bool = p_options.size() == 1 and (p_options[0] as OptionButton).item_count == 4
	check(disp_ok, "[%s] Display dropdown inside Settings has the 4 window modes" % where)
	var theme_ok := false
	var b0: Button = _find_button(sp, "18+ content:")
	if b0 != null:
		theme_ok = b0.get_theme_stylebox("normal") is StyleBoxTexture
	check(theme_ok, "[%s] Settings buttons wear the painted wood theme" % where)
	var panel: PanelContainer = _first_of(sp, PanelContainer)
	var clip := _clip_problem(panel, sp.get_viewport_rect())
	check(clip == "", "[%s] nothing clipped: panel %s inside viewport %s%s" % [where, str(panel.get_global_rect()), str(sp.get_viewport_rect()), ("" if clip == "" else " — " + clip)])

func _initialize() -> void:
	var t := OS.get_environment("SHOT_TAG")
	if t != "":
		tag = t
	var s := OS.get_environment("SHOT_SIZE")
	if s != "":
		sz = s
	Controls.ensure()
	UiTheme.rebuild(self)
	GameSettings.load_once()
	adult0 = GameSettings.adult
	asked0 = GameSettings.adult_asked
	GameSettings.adult_asked = true   # no first-launch prompt; memory only
	var dims := Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1]))
	var sub := SubViewport.new()
	sub.size = dims
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)

	# ---- the cave's Settings
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var cv := Cultivator.create("Lin Mo", "male", "xuanji", Cultivation.roll_root(rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 4, "shot_tmp_settings")
	life.c.spirit_stones = 640
	var hub: Node = load("res://scenes/residence.tscn").instantiate()
	hub.theme = UiTheme.get_theme()
	sub.add_child(hub)
	for i in 5:
		await process_frame
	check(hub.settings is SettingsPanel and not hub.settings.visible, "[cave] the residence creates the shared SettingsPanel")
	hub._open_settings()
	for i in 3:
		await process_frame
	check(hub.settings.visible, "[cave] 设 Settings opens the shared SettingsPanel")
	_panel_checks(hub.settings, "cave %s" % sz, true)
	await _sub_shot(sub, "cave_settings")
	hub.settings.close()
	hub.queue_free()
	for i in 2:
		await process_frame

	# ---- the pause menu and its Settings (no Text size row in battle)
	root.set_meta("combat_opts", {"mode": "duel_rival", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"})
	var cb: Node = load("res://scenes/combat.tscn").instantiate()
	sub.add_child(cb)
	for i in 8:
		await process_frame
	var pm: PauseMenu = cb.pause_menu
	pm.theme = UiTheme.get_theme()
	pm.settings.theme = UiTheme.get_theme()
	cb.world.set_physics_process(false)
	pm.open()
	for i in 3:
		await process_frame
	check(pm.visible and paused, "[pause %s] pause menu opens and pauses the tree" % sz)
	var p_btns: Array = []
	for d in _all(pm):
		if d is Button and not (d is OptionButton) and _shown(d, pm):
			p_btns.append(String((d as Button).text))
	check(p_btns == ["Resume", "Technique Set & Auto toggles (L)", "Auto-battle settings", "Settings", "Return to menu", "Quit game"],
		"[pause %s] pause menu buttons in order: %s" % [sz, str(p_btns)])
	var p_panel: PanelContainer = pm
	var p_clip := _clip_problem(p_panel, sub.get_visible_rect(), true, pm)
	check(p_clip == "", "[pause %s] pause menu nothing clipped%s" % [sz, ("" if p_clip == "" else " — " + p_clip)])
	var pb: Button = _find_button(pm, "Settings")
	check(pb != null and pb.get_theme_stylebox("normal") is StyleBoxTexture, "[pause %s] pause-menu buttons wear the painted wood theme" % sz)
	await _sub_shot(sub, "pause_menu")
	if pb != null:
		pb.pressed.emit()
	for i in 3:
		await process_frame
	check(pm.settings.visible and pm.visible and paused, "[pause %s] Settings opens over the pause menu and the game stays paused" % sz)
	_panel_checks(pm.settings, "pause %s" % sz, false)
	await _sub_shot(sub, "pause_settings")
	pm.settings.close()
	pm.close()
	await process_frame
	cb.queue_free()
	sub.queue_free()
	for i in 2:
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_tmp_settings.json"))
	GameSettings.adult = adult0
	GameSettings.adult_asked = asked0
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
