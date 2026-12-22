extends SceneTree
## M1b.2c (DESIGN/15 §4) title screen: checks and screenshots.
## Shots land in user:// (%APPDATA%\Godot\app_userdata\Path Against Heaven\):
##   shot_<SHOT_TAG>_<SHOT_SIZE>_title.png             the title at the saved text size (default Normal)
##   shot_<SHOT_TAG>_<SHOT_SIZE>_settings.png          the Settings panel over the title
##   shot_<SHOT_TAG>_<SHOT_SIZE>_settings_190.png      Settings at the largest text size (Large)
## The shots are rendered through a SubViewport of exactly SHOT_SIZE, because Windows can clamp a window to the
## desktop work area; the canvas coordinates are then exactly SHOT_SIZE, as on a real screen of that size.
## Run: SHOT_TAG=title SHOT_SIZE=1920x1080 godot --rendering-driver opengl3 -s res://tests/render_title.gd
## Checks: no Display dropdown on the title, subtitle from BUILD_NAME, the cave's Settings items in order, dark ink,
## nothing clipped, toggles, Close/Esc, the text-size reload (real scene reload in the root window), and the
## unchanged first-launch 18+ prompt. The player's settings.cfg is backed up and restored byte-for-byte.

var fails := 0
var tag := "title"
var sz := "1920x1080"
var cfg_path := "user://settings.cfg"
var had_cfg := false
var cfg_orig: PackedByteArray
var adult0 := false
var asked0 := false
var shake0 := true
var dens0 := "normal"
var scale0 := 1.2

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

## Visible on screen (the node and every ancestor up to root_node, which is assumed visible).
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

func _name_of(boot: Node) -> String:
	return String(boot.get_script().get_script_constant_map().get("BUILD_NAME", ""))

## "" if the parchment panel and all its contents lie inside the viewport, else a description of the first overflow.
func _clip_problem(panel: Control, vp: Rect2) -> String:
	var pr: Rect2 = panel.get_global_rect()
	if not vp.grow(0.5).encloses(pr):
		return "panel %s outside viewport %s" % [str(pr), str(vp)]
	for d in _all(panel):
		if d is Control:
			var r: Rect2 = (d as Control).get_global_rect()
			if r.size.x > 0.5 and r.size.y > 0.5 and not pr.grow(1.0).encloses(r):
				return "%s %s outside panel %s" % [d.get_class(), str(r), str(pr)]
	return ""

## "" if every visible title control (full-window backgrounds excluded) lies inside the viewport.
func _title_clip_problem(boot: Node, vp: Rect2) -> String:
	for d in _all(boot):
		if d is Control and _shown(d, boot) and not (d as Control).has_meta("fill"):
			var r: Rect2 = (d as Control).get_global_rect()
			if r.size.x > 0.5 and r.size.y > 0.5 and not vp.grow(1.0).encloses(r):
				return "%s %s outside viewport %s" % [d.get_class(), str(r), str(vp)]
	return ""

func _title_checks(boot: Node) -> void:
	var labels: Array = []
	var buttons: Array = []
	var visible_dropdowns := 0
	for d in _all(boot):
		if not _shown(d, boot):
			continue
		if d is OptionButton:
			visible_dropdowns += 1
		elif d is Button:
			buttons.append(String((d as Button).text))
		elif d is Label:
			labels.append(String((d as Label).text))
	var bname := _name_of(boot)
	check(bname == "M1b.2c" and labels.has("%s · greybox build" % bname), "subtitle reads \"%s · greybox build\" from the single BUILD_NAME constant" % bname)
	check(labels.has("逆天之路  Path Against Heaven"), "title heading present")
	var order_ok: bool = buttons.size() == 5 and buttons[0] == "New life" and buttons[1] == "Continue" and buttons[2] == "Combat sandbox ▾" and buttons[3] == "Settings" and buttons[4] == "Quit game"
	check(order_ok, "title buttons in order: New life, Continue, Combat sandbox, Settings, Quit game %s" % str(buttons))
	check(visible_dropdowns == 0 and not labels.has("Display:"), "no Display dropdown and no 'Display:' label on the title")

func _panel_checks(sp: SettingsPanel, where: String) -> void:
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
	var want := ["Settings", "18+ content: ", "Adult scenes involve adults only", "Dark path: ", "Dark-path choices let you do cruel things", "Event density: ", "Calm ×0.6 · Normal ×1 · Eventful ×1.5 events.",
		"Screen shake: ", "Text size: ", "Display:", "DisplayDropdown", "Close"]
	var seq_ok: bool = seq.size() == want.size()
	if seq_ok:
		for i in want.size():
			if not String(seq[i]).begins_with(String(want[i])):
				seq_ok = false
	check(seq_ok, "[%s] Settings has the cave's items in the cave's order: %s" % [where, str(seq)])
	var ink_ok := true
	var pale := ""
	for l in p_labels:
		var col: Color = (l as Label).get_theme_color("font_color")
		if col.get_luminance() > 0.35:
			ink_ok = false
			pale = String((l as Label).text)
	check(ink_ok, "[%s] every Settings label is dark ink on parchment%s" % [where, ("" if ink_ok else " (pale: %s)" % pale)])
	var disp_ok: bool = p_options.size() == 1 and (p_options[0] as OptionButton).item_count == 4 and (p_options[0] as OptionButton).get_item_text(0) == "Maximized" and (p_options[0] as OptionButton).get_item_text(3) == "Borderless fullscreen"
	check(disp_ok, "[%s] Display dropdown inside Settings has the 4 window modes" % where)
	var panel: PanelContainer = _first_of(sp, PanelContainer)
	var clip := _clip_problem(panel, sp.get_viewport_rect())
	check(clip == "", "[%s] nothing clipped: panel %s inside viewport %s%s" % [where, str(panel.get_global_rect()), str(sp.get_viewport_rect()), ("" if clip == "" else " — " + clip)])

func _sub_shot(sub: SubViewport, n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = sub.get_texture().get_image()
	var file := "shot_%s_%s_%s.png" % [tag, sz, n]
	img.save_png("user://" + file)
	print("shot ", ProjectSettings.globalize_path("user://" + file), " ", img.get_size())

## Behaviour pass in the real root window: button opens, toggles, Close/Esc, the text-size reload, the 18+ prompt.
func _root_pass() -> void:
	GameSettings.adult_asked = true   # no first-launch prompt over the behaviour checks (memory only)
	change_scene_to_file("res://scenes/boot.tscn")
	for i in 4:
		await process_frame
	var boot: Node = current_scene
	check(boot != null and boot.has_method("_open_settings"), "title scene loads in the root window (behaviour pass; window %s, canvas %s)" % [str(root.size), str(root.get_visible_rect().size)])
	if boot == null:
		return
	_title_checks(boot)
	var sp: SettingsPanel = boot.settings
	check(sp != null and not sp.visible, "the Settings panel exists and starts closed")
	var set_b: Button = _find_button(boot, "Settings")
	check(set_b != null, "Settings button found")
	if set_b == null or sp == null:
		return
	set_b.pressed.emit()
	for i in 3:
		await process_frame
	check(sp.visible, "Settings button opens the Settings panel over the title")
	_panel_checks(sp, "root")
	var adult_b: Button = _find_button(sp, "18+ content:")
	var before_adult: bool = GameSettings.adult
	adult_b.pressed.emit()
	await process_frame
	check(GameSettings.adult == not before_adult and adult_b.text == "18+ content: %s" % ("On" if GameSettings.adult else "Off"), "18+ toggle flips the setting and its label")
	check(GameSettings.adult_asked, "18+ toggle marks the first-launch question as asked")
	adult_b.pressed.emit()
	await process_frame
	check(GameSettings.adult == before_adult, "18+ toggle flips back")
	var dens_b: Button = _find_button(sp, "Event density:")
	var d0: String = GameSettings.event_density
	dens_b.pressed.emit()
	await process_frame
	var d1: String = GameSettings.event_density
	check(d1 != d0 and dens_b.text == "Event density: %s" % d1.capitalize(), "Event density cycles (%s -> %s) and updates its label" % [d0, d1])
	dens_b.pressed.emit()
	await process_frame
	dens_b.pressed.emit()
	await process_frame
	check(GameSettings.event_density == d0 and dens_b.text == "Event density: %s" % d0.capitalize(), "Event density cycles back to %s" % d0)
	var shake_b: Button = _find_button(sp, "Screen shake:")
	var s0: bool = GameSettings.screen_shake
	shake_b.pressed.emit()
	await process_frame
	check(GameSettings.screen_shake == not s0 and shake_b.text == "Screen shake: %s" % ("On" if GameSettings.screen_shake else "Off"), "Screen shake toggles and updates its label")
	shake_b.pressed.emit()
	await process_frame
	# Close button and Esc
	var close_b: Button = _find_button(sp, "Close")
	close_b.pressed.emit()
	await process_frame
	check(not sp.visible, "Close button closes Settings")
	set_b.pressed.emit()
	for i in 2:
		await process_frame
	check(sp.visible, "Settings reopens from the title button")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	for i in 3:
		await process_frame
	var esc_up := InputEventKey.new()
	esc_up.keycode = KEY_ESCAPE
	esc_up.pressed = false
	Input.parse_input_event(esc_up)
	await process_frame
	check(not sp.visible, "Esc closes Settings")
	# text size: rebuilds the theme and reloads the title at the new size, no errors
	set_b.pressed.emit()
	for i in 2:
		await process_frame
	var old_id: int = boot.get_instance_id()
	var size_b: Button = _find_button(sp, "Text size:")
	var sc0: float = GameSettings.text_scale
	size_b.pressed.emit()
	for i in 6:
		await process_frame
	var boot2: Node = current_scene
	var sc1: float = GameSettings.text_scale
	check(boot2 != null and is_instance_valid(boot2) and boot2.get_instance_id() != old_id, "Text size reloads the title scene")
	check(not is_equal_approx(sc1, sc0), "Text size cycles (%d%% -> %d%%)" % [roundi(sc0 * 100.0), roundi(sc1 * 100.0)])
	if boot2 != null and is_instance_valid(boot2):
		var bname2 := _name_of(boot2)
		var sub2: Label = null
		for d in _all(boot2):
			if d is Label and String((d as Label).text) == "%s · greybox build" % bname2:
				sub2 = d as Label
		check(sub2 != null and sub2.get_theme_font_size("font_size") == Ui.fs(24), "reloaded title subtitle uses the new text size (font %d px)" % Ui.fs(24))
		var sp2: SettingsPanel = boot2.settings
		check(sp2 != null and not sp2.visible, "reloaded title has its own closed Settings panel")
		if sp2 != null:
			sp2.open()
			for i in 3:
				await process_frame
			_panel_checks(sp2, "root %d%%" % roundi(sc1 * 100.0))
			sp2.close()
			for i in 2:
				await process_frame
	# the first-launch 18+ prompt still appears when the first-launch question was never asked (memory only, nothing saved)
	GameSettings.adult_asked = false
	change_scene_to_file("res://scenes/boot.tscn")
	for i in 4:
		await process_frame
	var boot3: Node = current_scene
	var prompt_ok := false
	var prompt_btns: Array = []
	if boot3 != null:
		for d in _all(boot3):
			if not _shown(d, boot3):
				continue
			if d is Label and String((d as Label).text).begins_with("Adult content (18+)"):
				prompt_ok = true
			elif d is Button and not (d is OptionButton):
				prompt_btns.append(String((d as Button).text))
	check(prompt_ok and prompt_btns.has("I am 18 or older: enable 18+ content") and prompt_btns.has("Keep 18+ content off"), "first-launch 18+ prompt still appears with both choices unchanged")
	GameSettings.adult_asked = true

## Layout pass in a SubViewport of exactly SHOT_SIZE (canvas coords == pixels): screenshots + clip checks.
func _viewport_pass(label: String, scale: float, base: bool) -> void:
	GameSettings.adult_asked = true
	GameSettings.text_scale = scale
	UiTheme.rebuild(self)
	var dims := Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1]))
	var sub := SubViewport.new()
	sub.size = dims
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)
	var boot: Node = load("res://scenes/boot.tscn").instantiate()
	# The game theme lives on the root window and does not cross into a SubViewport; set it on the scene root so
	# the shots show the painted wood buttons instead of Godot's default grey ones.
	if boot is Control:
		(boot as Control).theme = UiTheme.get_theme()
	sub.add_child(boot)
	for i in 4:
		await process_frame
	var vp: Rect2 = sub.get_visible_rect()
	check(vp.size == Vector2(dims) and boot.size == Ui.STAGE, "[%s] canvas is exactly %dx%d and the title stage is %s" % [label, dims.x, dims.y, str(boot.size)])
	var tclip := _title_clip_problem(boot, vp)
	check(tclip == "", "[%s] title content inside the canvas%s" % [label, ("" if tclip == "" else " — " + tclip)])
	if base:
		await _sub_shot(sub, "title")
	var sp: SettingsPanel = boot.settings
	var set_b: Button = _find_button(boot, "Settings")
	if set_b != null:
		set_b.pressed.emit()
	for i in 3:
		await process_frame
	check(sp.visible, "[%s] Settings opens over the title" % label)
	_panel_checks(sp, label)
	await _sub_shot(sub, "settings" if base else "settings_%d" % roundi(scale * 100.0))
	sub.queue_free()
	for i in 2:
		await process_frame

func _initialize() -> void:
	var t := OS.get_environment("SHOT_TAG")
	if t != "":
		tag = t
	var s := OS.get_environment("SHOT_SIZE")
	if s != "":
		sz = s
	had_cfg = FileAccess.file_exists(cfg_path)
	cfg_orig = FileAccess.get_file_as_bytes(cfg_path) if had_cfg else PackedByteArray()
	GameSettings.load_once()
	adult0 = GameSettings.adult
	asked0 = GameSettings.adult_asked
	shake0 = GameSettings.screen_shake
	dens0 = GameSettings.event_density
	scale0 = GameSettings.text_scale
	Controls.ensure()
	await _root_pass()
	await _viewport_pass("viewport %s" % sz, scale0, true)
	if not is_equal_approx(scale0, 1.9):
		await _viewport_pass("viewport %s largest" % sz, 1.9, false)
	# put the player's settings back exactly (the toggle and text-size presses call GameSettings.save())
	if had_cfg:
		var f := FileAccess.open(cfg_path, FileAccess.WRITE)
		if f != null:
			f.store_buffer(cfg_orig)
			f.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
	GameSettings.adult = adult0
	GameSettings.adult_asked = asked0
	GameSettings.screen_shake = shake0
	GameSettings.event_density = dens0
	GameSettings.text_scale = scale0
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
