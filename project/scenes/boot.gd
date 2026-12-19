extends Control
## M0b menu: pick element × form, then a mode. Plus the world-sim benchmark.

var element := "fire"
var form := "sword"
var out: Label
var el_btn: Button
var form_btn: Button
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
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	var title := Label.new()
	title.text = "Path Against Heaven\nM0b — top-down combat prototype"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	box.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	el_btn = _btn("", func(): element = ELEMS[(ELEMS.find(element) + 1) % ELEMS.size()]; _labels())
	form_btn = _btn("", func(): form = FORMS[(FORMS.find(form) + 1) % FORMS.size()]; _labels())
	row.add_child(el_btn)
	row.add_child(form_btn)
	box.add_child(row)
	_labels()
	for spec in [["Explore: Baishou Forest hunting ground", "map"], ["Event duel: Rival Disciple (arena)", "arena"], ["Bullet stress test", "stress"]]:
		var m: String = spec[1]
		box.add_child(_btn(spec[0], func(): _start(m)))
	box.add_child(_btn("World-sim benchmark", _bench))
	box.add_child(_btn("Quit", func(): get_tree().quit()))
	out = Label.new()
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.add_theme_font_size_override("font_size", 28)
	box.add_child(out)
	var help := Label.new()
	help.text = "WASD move · mouse aim · LMB basic art · RMB ultimate · Space movement art · 1-4 techniques · R flying swords · Q swap loadout · L loadout & auto toggles · Tab auto-battle · Esc AI settings"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 20)
	help.modulate = Color(1, 1, 1, 0.6)
	box.add_child(help)

func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(620, 70)
	b.add_theme_font_size_override("font_size", 30)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(cb)
	return b

func _labels() -> void:
	el_btn.text = "Element: %s ▸" % Arts.ELEMENTS[element].name
	form_btn.text = "Form: %s ▸" % Arts.FORMS[form].name

func _start(mode: String) -> void:
	get_tree().root.set_meta("combat_opts", {"mode": mode, "element": element, "form": form})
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
