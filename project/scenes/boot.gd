extends Control
## M0d menu: dropdowns for every option (no click-cycling), then Start. M1b.2c: Settings opens the shared
## Settings panel (window mode lives only there), plus Quit; the build name comes from BUILD_NAME.

const BUILD_NAME := "Playtest build 8"
var opts := {"mode": "map", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"}
var out: Label
var settings: SettingsPanel
var help_label: Label
const ELEMS := ["fire", "water", "lightning", "metal", "wood", "earth", "ice", "wind", "blood", "none"]
const FORMS := ["sword", "saber", "spear", "fist", "palm", "finger", "spell"]
const MODES := [["map", "Hunt: Baishou Forest (Silvermane Wolf King)"], ["duel_rival", "Duel: Rival Disciple"],
	["duel_elder", "Life-and-Death Duel: Rogue Elder (Core Formation)"], ["stress", "Developer: bullet stress test"]]

func _ready() -> void:
	Controls.ensure()
	Sound.music("title")
	Sound.ambience("")
	var bg: ColorRect = Ui.fill(ColorRect.new())
	bg.color = Color(0.1, 0.1, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var art: Control = Ui.fill(PlaceView.named("title"))   # DESIGN/33
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(art)
	var shade: ColorRect = Ui.fill(ColorRect.new())
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	var title := Label.new()
	title.text = "逆天之路  Path Against Heaven"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UiTheme.brush_font())
	title.add_theme_font_size_override("font_size", Ui.fs(70))
	title.add_theme_color_override("font_color", Color(1, 0.93, 0.78))
	title.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.9))
	title.add_theme_constant_override("outline_size", 14)
	box.add_child(title)
	var sub := Label.new()
	sub.text = BUILD_NAME
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", Ui.fs(24))
	sub.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	sub.add_theme_constant_override("outline_size", 6)
	box.add_child(sub)
	# M1a: the cultivation life loop
	var life_row := HBoxContainer.new()
	life_row.alignment = BoxContainer.ALIGNMENT_CENTER
	life_row.add_theme_constant_override("separation", 24)
	box.add_child(life_row)
	for spec in [["New life", func(): get_tree().change_scene_to_file("res://scenes/prologue.tscn")],
			["Continue", _continue]]:
		var lb := Button.new()
		lb.text = spec[0]
		lb.custom_minimum_size = Vector2(300, 72)
		lb.add_theme_font_size_override("font_size", Ui.fs(30))
		lb.pressed.connect(spec[1])
		life_row.add_child(lb)
		if spec[0] == "Continue":
			lb.disabled = Life.list_lives().filter(func(x): return x.alive and not x.incompatible).is_empty()
	# L2: a life saved by an older version cannot continue (new game required; the old save is kept)
	var old := Life.list_lives().filter(func(x): return x.alive and x.incompatible)
	var note: Label = null
	if not old.is_empty():
		note = Ui.label("%s: from another version of the game, cannot be continued. Start a new life to play; the old save is kept, not deleted." % ", ".join(old.map(func(x): return x.name)), 20, Color(0.95, 0.85, 0.6))
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(1300, 0)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(note)
	var sand := Button.new()
	sand.text = "Combat sandbox ▾"
	sand.custom_minimum_size = Vector2(300, 48)
	sand.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(sand)
	var sand_panel := PanelContainer.new()
	sand_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sand_panel.visible = false
	box.add_child(sand_panel)
	var sand_box := VBoxContainer.new()
	sand_box.add_theme_constant_override("separation", 10)
	sand_panel.add_child(sand_box)
	sand.pressed.connect(func():
		sand_panel.visible = not sand_panel.visible
		sub.visible = not sand_panel.visible   # M1b.3: the open sandbox needs the room
		if note:
			note.visible = not sand_panel.visible
		title.visible = not sand_panel.visible
		sand.text = "Combat sandbox ▴" if sand_panel.visible else "Combat sandbox ▾")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sand_box.add_child(grid)
	_row(grid, "Battle", MODES.map(func(m): return m[1]), 0, func(i): opts.mode = MODES[i][0])
	_row(grid, "Element (spiritual root)", ELEMS.map(func(e): return "None (pure Qi, form only)" if e == "none" else Arts.ELEMENTS[e].name), 0, func(i): opts.element = ELEMS[i])
	_row(grid, "Form (martial art)", FORMS.map(func(f): return Arts.FORMS[f].name), 0, func(i): opts.form = FORMS[i])
	_row(grid, "Companions travelling with you", ["None (alone)", "1 companion", "2 companions", "3 companions"], 0, func(i): opts.companions = i)
	_row(grid, "Situational help", ["None", "A friend happens to be nearby"], 0, func(i): opts.situational = "none" if i == 0 else "friend")
	_row(grid, "Your realm", [Cultivation.realm_label(2, 0), Cultivation.realm_label(1, 12) + " (Mystical Ability locked)"], 0, func(i): opts.realm = "fe" if i == 0 else "qc")
	var start := Button.new()
	start.text = "Start battle"
	start.custom_minimum_size = Vector2(420, 72)
	start.add_theme_font_size_override("font_size", Ui.fs(30))
	start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start.pressed.connect(_start)
	sand_box.add_child(start)
	var bench := Button.new()
	bench.text = "World-sim benchmark"
	bench.custom_minimum_size = Vector2(420, 52)
	bench.add_theme_font_size_override("font_size", Ui.fs(22))
	bench.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bench.pressed.connect(_bench)
	sand_box.add_child(bench)
	# M1b.2c (DESIGN/15 §4): Settings + Quit row; the Display dropdown is gone from the title (it lives in Settings)
	var sys_row := HBoxContainer.new()
	sys_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sys_row.add_theme_constant_override("separation", 12)
	box.add_child(sys_row)
	var set_b := Button.new()
	set_b.text = "Settings"
	set_b.custom_minimum_size = Vector2(200, 54)
	set_b.add_theme_font_size_override("font_size", Ui.fs(22))
	set_b.focus_mode = Control.FOCUS_NONE
	set_b.pressed.connect(_open_settings)
	sys_row.add_child(set_b)
	var quit_b := Button.new()
	quit_b.text = "Quit game"
	quit_b.custom_minimum_size = Vector2(160, 54)
	quit_b.add_theme_font_size_override("font_size", Ui.fs(22))
	quit_b.focus_mode = Control.FOCUS_NONE
	quit_b.pressed.connect(func(): get_tree().quit())
	sys_row.add_child(quit_b)
	if Sound.credits() != "":   # L8: who made the music
		var thanks := Button.new()
		thanks.text = "Credits"
		thanks.custom_minimum_size = Vector2(160, 54)
		thanks.add_theme_font_size_override("font_size", Ui.fs(22))
		thanks.focus_mode = Control.FOCUS_NONE
		thanks.pressed.connect(_credits)
		sys_row.add_child(thanks)
	out = Label.new()
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.add_theme_font_size_override("font_size", Ui.fs(24))
	box.add_child(out)
	var help := Label.new()
	help_label = help
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.custom_minimum_size = Vector2(1500, 0)
	help.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	help.text = "WASD move · mouse aim · LMB Basic Art · RMB/Q/E/R techniques · F Divine Art · G Mystical Ability · Space movement art · Shift Ward\nV/B/N awakened abilities · Z/C artifacts · 1–5 pouch items · Tab swap technique set · T auto-battle · X (hold) flee\nF1/F2/F3 companion commands · F4 take over · L technique set · Esc pause menu"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", Ui.fs(19))
	help.add_theme_color_override("font_color", Color(0.95, 0.92, 0.85))
	help.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	help.add_theme_constant_override("outline_size", 5)
	sand_box.add_child(help)   # the keys stand where the test fights are; in a life the pause menu and Settings name them
	GameSettings.load_once()
	Ui.fit_stage(self)
	settings = SettingsPanel.new()
	add_child(settings)
	if not GameSettings.adult_asked:
		_adult_prompt()

func _open_settings() -> void:
	settings.open()

func _credits() -> void:
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.75)
	add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.parchment())
	p.position = Vector2(260, 90)
	p.custom_minimum_size = Vector2(1400, 900)
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	p.add_child(v)
	v.add_child(Ui.label("Music and sound", 38))
	var t := RichTextLabel.new()   # scrolls by itself
	t.text = Sound.credits()
	t.size_flags_vertical = Control.SIZE_EXPAND_FILL
	t.add_theme_font_size_override("normal_font_size", Ui.fs(20))
	v.add_child(t)
	var b := Ui.button("Close", func():
		dim.queue_free()
		p.queue_free())
	b.toggle_mode = false
	v.add_child(b)

## M1b: asked once on first launch (Phase 7 §8). Adult content stays off unless the player opts in.
func _adult_prompt() -> void:
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.parchment())
	p.position = Vector2(260, 190)
	p.custom_minimum_size = Vector2(1400, 600)
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	p.add_child(v)
	v.add_child(Ui.label("Adult content (18+)", 38))
	var t := Ui.label("Path Against Heaven is made for adults. Some optional events contain sexual content between adult characters (every character in them is 18 or older, every scene is consensual, and you can always decline).\n\nAre you 18 or older, and do you want these scenes enabled? You can change this any time in Settings.", 22)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(1340, 0)
	v.add_child(t)
	for spec in [["I am 18 or older: enable 18+ content", true], ["Keep 18+ content off", false]]:
		var on: bool = spec[1]
		var b := Ui.button(spec[0], func():
			GameSettings.adult = on
			GameSettings.adult_asked = true
			GameSettings.save()
			dim.queue_free()
			p.queue_free())
		b.toggle_mode = false
		b.custom_minimum_size = Vector2(0, 64)
		v.add_child(b)

func _row(grid: GridContainer, label: String, items: Array, sel: int, cb: Callable) -> void:
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", Ui.fs(24))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.custom_minimum_size = Vector2(620, 0)
	grid.add_child(l)
	grid.add_child(Ui.dropdown(items, sel, cb, 760))

func _continue() -> void:
	var lives := Life.list_lives().filter(func(x): return x.alive and not x.incompatible)
	if lives.is_empty():
		return
	var l := Life.load_life(lives[0].slot)
	# a journey saved on the road continues on the map
	get_tree().change_scene_to_file("res://scenes/world_map.tscn" if l and l.world.has("travel") else "res://scenes/residence.tscn")

func _start() -> void:
	get_tree().root.set_meta("combat_opts", opts.duplicate())
	get_tree().change_scene_to_file("res://scenes/combat.tscn")

func _bench() -> void:
	out.text = "Running…"
	await get_tree().process_frame
	var sim := WorldSim.new()
	sim.setup(300, 3000)
	var times: Array[float] = []
	for m in 120:
		var s := Time.get_ticks_usec()
		sim.tick_month()
		times.append((Time.get_ticks_usec() - s) / 1000.0)
	times.sort()
	out.text = "World-sim monthly tick p95: %.1f ms" % times[int(times.size() * 0.95)]
