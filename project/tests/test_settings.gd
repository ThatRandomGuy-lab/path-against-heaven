extends SceneTree
## M1b.2c 1.4b: the shared SettingsPanel in the cave and over the pause menu; the cave's text size cycles
## 100% -> 120% -> 140% -> 100% and keeps the current life across each reload. The player's settings.cfg is
## backed up and restored byte-for-byte.

var fails := 0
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

func _find_shown_button(n: Node, prefix: String, root_node: Node) -> Button:
	for d in _all(n):
		if d is Button and not (d is OptionButton) and _shown(d, root_node) and String((d as Button).text).begins_with(prefix):
			return d as Button
	return null

func _has_shown_label(n: Node, text: String, root_node: Node) -> bool:
	for d in _all(n):
		if d is Label and _shown(d, root_node) and String((d as Label).text) == text:
			return true
	return false

func _esc() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_ESCAPE
	e.physical_keycode = KEY_ESCAPE
	e.pressed = true
	Input.parse_input_event(e)
	for i in 3:
		await process_frame
	var u := InputEventKey.new()
	u.keycode = KEY_ESCAPE
	u.physical_keycode = KEY_ESCAPE
	u.pressed = false
	Input.parse_input_event(u)
	await process_frame

func _initialize() -> void:
	had_cfg = FileAccess.file_exists(cfg_path)
	cfg_orig = FileAccess.get_file_as_bytes(cfg_path) if had_cfg else PackedByteArray()
	GameSettings.load_once()
	adult0 = GameSettings.adult
	asked0 = GameSettings.adult_asked
	shake0 = GameSettings.screen_shake
	dens0 = GameSettings.event_density
	scale0 = GameSettings.text_scale
	Controls.ensure()
	GameSettings.adult_asked = true   # no first-launch prompt; memory only

	# ---- the cave: shared SettingsPanel and the 100 -> 120 -> 140 -> 100 cycle
	var rng := RandomNumberGenerator.new()
	rng.seed = 14
	var cv := Cultivator.create("Settings Tester", "female", "mortal", Cultivation.roll_root("mortal", rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 14, "test_settings")
	var day0 := life.c.day
	var loc0 := life.c.location
	life.c.spirit_stones = 321
	GameSettings.text_scale = 1.0
	change_scene_to_file("res://scenes/residence.tscn")
	for i in 6:
		await process_frame
	var cave: Node = current_scene
	var cave_ok: bool = cave != null and String(cave.scene_file_path).ends_with("residence.tscn")
	check(cave_ok, "the cave residence loads for the Settings test")
	if cave_ok:
		check(cave.settings is SettingsPanel and not cave.settings.visible, "the cave creates the shared SettingsPanel (closed at start)")
		cave._open_settings()
		for i in 2:
			await process_frame
		check(cave.settings.visible and not cave.dialog.visible, "the cave's Settings tile opens the shared panel, not the old inline dialog")
		var prev_id: int = cave.get_instance_id()
		var prev_scale := 1.0
		var want_scales := [1.2, 1.4, 1.0]
		for step in want_scales.size():
			var hub: Node = current_scene
			var size_b: Button = _find_button(hub.settings, "Text size:")
			check(size_b != null and size_b.text == "Text size: %d%%" % roundi(prev_scale * 100.0),
				"cave Settings shows Text size: %d%% before the step" % roundi(prev_scale * 100.0))
			if size_b == null:
				break
			size_b.pressed.emit()
			for i in 8:
				await process_frame
			var next_scale: float = float(want_scales[step])
			var new_hub: Node = current_scene
			var reloaded: bool = new_hub != null and is_instance_valid(new_hub) and new_hub.get_instance_id() != prev_id
			check(reloaded and is_equal_approx(GameSettings.text_scale, next_scale),
				"cave Text size cycles %d%% -> %d%% and reloads the cave" % [roundi(prev_scale * 100.0), roundi(next_scale * 100.0)])
			check(Life.current == life and life.c.day == day0 and life.c.location == loc0 and life.c.spirit_stones == 321,
				"cave text-size reload keeps the current life (day %.0f, %s, stones %d)" % [life.c.day, life.c.location, life.c.spirit_stones])
			if not reloaded:
				break
			check(new_hub.settings is SettingsPanel and not new_hub.settings.visible, "the reloaded cave has a fresh closed SettingsPanel")
			prev_id = new_hub.get_instance_id()
			prev_scale = next_scale
		# open once at 100% to confirm the label after the cycle
		var hub100: Node = current_scene
		hub100._open_settings()
		for i in 2:
			await process_frame
		var size_b100: Button = _find_button(hub100.settings, "Text size:")
		check(size_b100 != null and size_b100.text == "Text size: 100%", "cave text-size cycle ends at 100%")
		hub100.settings.close()
		for i in 2:
			await process_frame
		hub100.queue_free()
		for i in 2:
			await process_frame
	current_scene = null

	# ---- the pause menu: shared SettingsPanel, no Text size row in battle, Esc order
	var pm := PauseMenu.new()
	root.add_child(pm)
	for i in 2:
		await process_frame
	check(pm.settings is SettingsPanel and not pm.settings.visible, "the pause menu creates the shared SettingsPanel (closed at start)")
	check(_find_button(pm.settings, "Text size:") == null, "pause-menu Settings hides the Text size row (no mid-battle scene reload)")
	var p_btns: Array = []
	for d in _all(pm):
		if d is Button and not (d is OptionButton) and _shown(d, pm):
			p_btns.append(String((d as Button).text))
	check(p_btns == ["Resume", "Loadout & Auto toggles (L)", "Auto-battle settings", "Settings", "Return to menu", "Quit game"],
		"pause menu buttons in order: %s" % str(p_btns))
	check(_find_shown_button(pm, "Screen shake:", pm) == null and _find_shown_button(pm, "18+ content:", pm) == null and _find_shown_button(pm, "Quit game", pm) != null,
		"pause menu has no inline settings copies and keeps Quit game")
	pm.open()
	for i in 2:
		await process_frame
	check(pm.visible and paused, "pause menu opens and pauses the tree")
	var set_b: Button = _find_button(pm, "Settings")
	if set_b != null:
		set_b.pressed.emit()
	for i in 2:
		await process_frame
	check(pm.settings.visible and pm.visible and paused, "pause-menu Settings opens over it and the game stays paused")
	check(_find_button(pm.settings, "18+ content:") != null and _find_button(pm.settings, "Event density:") != null
		and _find_button(pm.settings, "Screen shake:") != null and _find_button(pm.settings, "Close") != null
		and _has_shown_label(pm.settings, "Display:", pm.settings), "pause-menu Settings has 18+, density, shake, Display and Close")
	await _esc()
	check(not pm.settings.visible and pm.visible and paused, "first Esc closes Settings and leaves the pause menu open")
	await _esc()
	check(not pm.visible and not paused, "second Esc closes the pause menu and unpauses the tree")
	pm.queue_free()
	for i in 2:
		await process_frame

	# ---- put the player's settings back exactly
	if had_cfg:
		var f := FileAccess.open(cfg_path, FileAccess.WRITE)
		if f != null:
			f.store_buffer(cfg_orig)
			f.close()
	elif FileAccess.file_exists(cfg_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
	GameSettings.adult = adult0
	GameSettings.adult_asked = asked0
	GameSettings.screen_shake = shake0
	GameSettings.event_density = dens0
	GameSettings.text_scale = scale0
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_settings.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
