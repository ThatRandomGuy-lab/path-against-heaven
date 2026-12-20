class_name PauseMenu
extends PanelContainer
## Esc in battle: Resume · Loadout · AI settings · Display mode · Minimize · Return to menu · Quit.

signal open_loadout
signal open_ai
signal to_menu

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	add_theme_stylebox_override("panel", Ui.parchment())
	position = Vector2(560, 150)
	custom_minimum_size = Vector2(800, 760)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	var t := Ui.label("Paused", 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	for spec in [["Resume", close], ["Loadout & Auto toggles (L)", func(): close(); open_loadout.emit()],
			["Auto-battle settings", func(): close(); open_ai.emit()], ["Return to menu", func(): close(); to_menu.emit()]]:
		var b := Ui.button(spec[0], spec[1])
		b.toggle_mode = false
		b.custom_minimum_size = Vector2(0, 60)
		box.add_child(b)
	GameSettings.load_once()
	var sh := Ui.button("Screen shake: %s" % ("On" if GameSettings.screen_shake else "Off"), func(): pass)
	sh.toggle_mode = false
	sh.custom_minimum_size = Vector2(0, 60)
	sh.pressed.connect(func():
		GameSettings.screen_shake = not GameSettings.screen_shake
		GameSettings.save()
		sh.text = "Screen shake: %s" % ("On" if GameSettings.screen_shake else "Off"))
	box.add_child(sh)
	# M1b.1b: the same settings as in your cave, from anywhere
	var ad := Ui.button("18+ content: %s" % ("On" if GameSettings.adult else "Off"), func(): pass)
	ad.toggle_mode = false
	ad.custom_minimum_size = Vector2(0, 60)
	ad.pressed.connect(func():
		GameSettings.adult = not GameSettings.adult
		GameSettings.adult_asked = true
		GameSettings.save()
		ad.text = "18+ content: %s" % ("On" if GameSettings.adult else "Off"))
	box.add_child(ad)
	var dens := ["calm", "normal", "eventful"]
	var dn := Ui.button("Event density: %s" % GameSettings.event_density.capitalize(), func(): pass)
	dn.toggle_mode = false
	dn.custom_minimum_size = Vector2(0, 60)
	dn.pressed.connect(func():
		GameSettings.event_density = dens[(dens.find(GameSettings.event_density) + 1) % 3]
		GameSettings.save()
		dn.text = "Event density: %s" % GameSettings.event_density.capitalize())
	box.add_child(dn)
	box.add_child(Ui.window_row(get_tree(), Color(0.15, 0.1, 0.08)))

func open() -> void:
	visible = true
	get_tree().paused = true

func close() -> void:
	visible = false
	get_tree().paused = false
