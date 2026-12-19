extends Control
## M0c menu: element × form, companions, realm, then a mode. Plus the world-sim benchmark.

var opts := {"element": "fire", "form": "sword", "companions": 2, "realm": "fe"}
var out: Label
var btns := {}
const ELEMS := ["fire", "water", "lightning", "metal", "wood", "earth", "ice", "wind", "blood"]
const FORMS := ["sword", "saber", "spear", "fist", "palm", "finger", "spell"]

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var title := Label.new()
	title.text = "Path Against Heaven\nM0c — combat prototype (reference style)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 52)
	box.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for k in ["element", "form", "companions", "realm"]:
		var key: String = k
		var b := _btn("", func(): _cycle(key), 360)
		btns[key] = b
		row.add_child(b)
	box.add_child(row)
	_labels()
	for spec in [["Explore: Baishou Forest hunt (Wolf King boss)", "map"], ["Duel: Rival Disciple", "duel_rival"],
			["Life-and-Death Duel: Rogue Core Formation Elder", "duel_elder"], ["Bullet stress test", "stress"]]:
		var m: String = spec[1]
		box.add_child(_btn(spec[0], func(): _start(m)))
	box.add_child(_btn("World-sim benchmark", _bench))
	box.add_child(_btn("Quit", func(): get_tree().quit()))
	out = Label.new()
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.add_theme_font_size_override("font_size", 26)
	box.add_child(out)
	var help := Label.new()
	help.text = "WASD move · mouse aim · LMB basic art · RMB/Q/E techniques · R divine art · F mystical ability · Space movement · Shift ward\n1-5 quick items · Tab swap loadout · T auto-battle · X (hold) run · F1/F2/F3 companion commands · G take over · L loadout · Esc AI settings"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 19)
	help.modulate = Color(1, 1, 1, 0.65)
	box.add_child(help)

func _btn(t: String, cb: Callable, w := 700) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(w, 64)
	b.add_theme_font_size_override("font_size", 26)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(cb)
	return b

func _cycle(k: String) -> void:
	match k:
		"element": opts.element = ELEMS[(ELEMS.find(opts.element) + 1) % ELEMS.size()]
		"form": opts.form = FORMS[(FORMS.find(opts.form) + 1) % FORMS.size()]
		"companions": opts.companions = (opts.companions + 1) % 4
		"realm": opts.realm = "qc" if opts.realm == "fe" else "fe"
	_labels()

func _labels() -> void:
	btns.element.text = "Element: %s ▸" % Arts.ELEMENTS[opts.element].name
	btns.form.text = "Form: %s ▸" % Arts.FORMS[opts.form].name
	btns.companions.text = "Companions: %d ▸" % opts.companions
	btns.realm.text = "Realm: %s ▸" % ("Foundation 1" if opts.realm == "fe" else "Qi Condensation 12")

func _start(mode: String) -> void:
	var o := opts.duplicate()
	o["mode"] = mode
	get_tree().root.set_meta("combat_opts", o)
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
