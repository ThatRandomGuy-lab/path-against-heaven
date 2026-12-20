extends Control
## M0d menu: dropdowns for every option (no click-cycling), window controls, then Start.

var opts := {"mode": "map", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"}
var out: Label
const ELEMS := ["fire", "water", "lightning", "metal", "wood", "earth", "ice", "wind", "blood", "none"]
const FORMS := ["sword", "saber", "spear", "fist", "palm", "finger", "spell"]
const MODES := [["map", "Hunt: Baishou Forest (Silvermane Wolf King)"], ["duel_rival", "Duel: Rival Disciple"],
	["duel_elder", "Life-and-Death Duel: Rogue Core Formation Elder"], ["stress", "Developer: bullet stress test"]]

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	var title := Label.new()
	title.text = "Path Against Heaven\nM1a — cultivation life loop (greybox)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 52)
	box.add_child(title)
	# M1a: the cultivation life loop
	var life_row := HBoxContainer.new()
	life_row.alignment = BoxContainer.ALIGNMENT_CENTER
	life_row.add_theme_constant_override("separation", 24)
	box.add_child(life_row)
	for spec in [["New life", func(): get_tree().change_scene_to_file("res://scenes/create.tscn")],
			["Continue", _continue]]:
		var lb := Button.new()
		lb.text = spec[0]
		lb.custom_minimum_size = Vector2(300, 72)
		lb.add_theme_font_size_override("font_size", 30)
		lb.pressed.connect(spec[1])
		life_row.add_child(lb)
		if spec[0] == "Continue":
			lb.disabled = Life.list_lives().filter(func(x): return x.alive).is_empty()
	var sand := Label.new()
	sand.text = "— or a single battle (combat sandbox) —"
	sand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sand.add_theme_font_size_override("font_size", 22)
	sand.modulate = Color(1, 1, 1, 0.6)
	box.add_child(sand)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(grid)
	_row(grid, "Battle", MODES.map(func(m): return m[1]), 0, func(i): opts.mode = MODES[i][0])
	_row(grid, "Element (spiritual root)", ELEMS.map(func(e): return "None (pure qi, form only)" if e == "none" else Arts.ELEMENTS[e].name), 0, func(i): opts.element = ELEMS[i])
	_row(grid, "Form (martial art)", FORMS.map(func(f): return Arts.FORMS[f].name), 0, func(i): opts.form = FORMS[i])
	_row(grid, "Companions travelling with you", ["None (alone)", "1 companion", "2 companions", "3 companions"], 0, func(i): opts.companions = i)
	_row(grid, "Situational help", ["None", "A friend happens to be nearby"], 0, func(i): opts.situational = "none" if i == 0 else "friend")
	_row(grid, "Your realm", ["Foundation Establishment 1", "Qi Condensation 12 (Mystical Ability locked)"], 0, func(i): opts.realm = "fe" if i == 0 else "qc")
	var start := Button.new()
	start.text = "Start battle"
	start.custom_minimum_size = Vector2(420, 72)
	start.add_theme_font_size_override("font_size", 30)
	start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start.pressed.connect(_start)
	box.add_child(start)
	var bench := Button.new()
	bench.text = "World-sim benchmark"
	bench.custom_minimum_size = Vector2(420, 52)
	bench.add_theme_font_size_override("font_size", 22)
	bench.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bench.pressed.connect(_bench)
	box.add_child(bench)
	box.add_child(Ui.window_row(get_tree()))
	out = Label.new()
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.add_theme_font_size_override("font_size", 24)
	box.add_child(out)
	var help := Label.new()
	help.text = "WASD move · mouse aim · LMB basic art · RMB/Q/E techniques · R divine art · F mystical ability · Space movement · Shift ward\n1-5 quick items · Tab swap loadout · T auto-battle · X (hold) run · F1/F2/F3 companion commands · G take over · L loadout · Esc pause menu"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 19)
	help.modulate = Color(1, 1, 1, 0.65)
	box.add_child(help)

func _row(grid: GridContainer, label: String, items: Array, sel: int, cb: Callable) -> void:
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.custom_minimum_size = Vector2(380, 0)
	grid.add_child(l)
	grid.add_child(Ui.dropdown(items, sel, cb, 560))

func _continue() -> void:
	var lives := Life.list_lives().filter(func(x): return x.alive)
	if lives.is_empty():
		return
	Life.load_life(lives[0].slot)
	get_tree().change_scene_to_file("res://scenes/residence.tscn")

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
