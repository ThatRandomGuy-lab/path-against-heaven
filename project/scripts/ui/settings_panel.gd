class_name SettingsPanel
extends Control
## M1b.2c (DESIGN/15 §4): the reusable Settings panel, opened over the title, in the place hub and over the
## pause menu. Same items, in the same order, as the cave's Settings: 18+ content (with its note), dark path (with
## its note), event density (with its note), screen shake, text size (hidden when `allow_text_size` is false), display mode (window mode
## lives only here, not on the title) and Close.
## A centred parchment panel (Ui.parchment) with dark ink text, a full-window dim behind it, Close/Esc to hide.
## Emits `closed` when hidden.

signal closed

const DENSITIES := ["calm", "normal", "eventful"]
const NOTE_COL := Color(0.24, 0.18, 0.13)
const PANEL_W := 1480.0
const CONTENT_W := 1400.0   # PANEL_W minus the parchment's 40 px side margins

## Set before adding the panel to the tree. False hides the Text size row (the battle pause menu: changing text
## size reloads the scene, which would restart the fight).
var allow_text_size := true

var _adult_b: Button
var _dark_b: Button
var _density_b: Button
var _shake_b: Button
var _size_b: Button
var _move_b: Button
var _text_b: Button
var _mute_b: Button
var _sliders := {}   # "music" / "ambience" / "effects" -> HSlider
var _disp: OptionButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.parchment())
	panel.custom_minimum_size = Vector2(PANEL_W, 0)
	centre.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	box.custom_minimum_size = Vector2(CONTENT_W, 0)
	panel.add_child(box)
	box.add_child(Ui.label("Settings", 34))
	_adult_b = _btn(box, "", func():
		GameSettings.adult = not GameSettings.adult
		GameSettings.adult_asked = true
		GameSettings.save()
		_sync())
	box.add_child(_note("Adult scenes involve adults only, with consent, and you can always decline. With 18+ off they are skipped."))
	_dark_b = _btn(box, "", func():
		GameSettings.dark = not GameSettings.dark
		GameSettings.save()
		_sync())
	box.add_child(_note("Dark-path choices let you do cruel things, such as raiding a village or buying a captive. They are violence with consequences, never sexual. With this off they are hidden."))
	var two := HBoxContainer.new()   # two in a row, to leave room for the sound
	two.add_theme_constant_override("separation", 12)
	box.add_child(two)
	_density_b = _btn(two, "", func():
		GameSettings.event_density = DENSITIES[(DENSITIES.find(GameSettings.event_density) + 1) % DENSITIES.size()]
		GameSettings.save()
		_sync())
	box.add_child(_note("Calm ×0.6 · Normal ×1 · Eventful ×1.5 events."))
	_shake_b = _btn(two, "", func():
		GameSettings.screen_shake = not GameSettings.screen_shake
		GameSettings.save()
		_sync())
	var pair := HBoxContainer.new()   # DESIGN/33
	pair.add_theme_constant_override("separation", 12)
	box.add_child(pair)
	_move_b = _btn(pair, "", func():
		GameSettings.moving = not GameSettings.moving
		GameSettings.apply(get_tree())
		GameSettings.save()
		_sync())
	_text_b = _btn(pair, "", func():
		GameSettings.whole_text = not GameSettings.whole_text
		GameSettings.save()
		_sync())
	for names in [[["Music", "music"], ["Surroundings", "ambience"]], [["Effects", "effects"]]]:   # L8
		var srow := HBoxContainer.new()
		srow.add_theme_constant_override("separation", 24)
		box.add_child(srow)
		for n in names:
			_volume(srow, n[0], n[1])
		if names.size() == 1:
			_mute_b = _btn(srow, "", func():
				GameSettings.muted = not GameSettings.muted
				Sound.levels()
				GameSettings.save()
				_sync())
	var drow := HBoxContainer.new()
	drow.add_theme_constant_override("separation", 12)
	box.add_child(drow)
	# M1b.2c: pick the nearest step by tolerance; find(snappedf(1.2, 0.1)) misses on float rounding and skipped 140%
	if allow_text_size:
		_size_b = _btn(drow, "", func():
			var names: Array = GameSettings.TEXT_SIZES.keys()
			var next: String = names[(names.find(GameSettings.text_size_name()) + 1) % names.size()]
			GameSettings.text_scale = float(GameSettings.TEXT_SIZES[next])
			GameSettings.save()
			UiTheme.rebuild(get_tree())
			get_tree().reload_current_scene())
	drow.add_child(Ui.label("Display:", 22))
	_disp = Ui.dropdown(Ui.DISPLAY_MODES, Ui.current_display_mode(), func(i): Ui.set_display_mode(i), 360)
	drow.add_child(_disp)
	_btn(box, "Close", close)
	GameSettings.load_once()
	_sync()

## Show the panel (refreshes every control and the display dropdown first).
func open() -> void:
	GameSettings.load_once()
	_sync()
	visible = true

## Hide the panel.
func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()

## Esc closes the panel (Close does too).
func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

## Refresh every control from GameSettings (toggles update in place, like the pause menu).
func _sync() -> void:
	_adult_b.text = "18+ content: %s" % ("On" if GameSettings.adult else "Off")
	_dark_b.text = "Dark path: %s" % ("On" if GameSettings.dark else "Off")
	_density_b.text = "Event density: %s" % GameSettings.event_density.capitalize()
	_shake_b.text = "Screen shake: %s" % ("On" if GameSettings.screen_shake else "Off")
	_move_b.text = "Moving pictures: %s" % ("On" if GameSettings.moving else "Off")
	_text_b.text = "Event text: %s" % ("All at once" if GameSettings.whole_text else "Step by step")
	_mute_b.text = "Sound: %s" % ("Off" if GameSettings.muted else "On")
	for key in _sliders:
		(_sliders[key] as HSlider).set_value_no_signal(float(GameSettings.volume[key]))
	if _size_b != null:
		_size_b.text = "Text size: %s" % GameSettings.text_size_name().capitalize()
	_disp.selected = Ui.current_display_mode()

## A volume: heard at once, saved when the hand lets go.
func _volume(parent: Node, text: String, key: String) -> void:
	var row := Ui.slider(text, float(GameSettings.volume[key]), 0.0, 1.0, func(v: float):
		GameSettings.volume[key] = v
		Sound.levels(), 270.0)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	var s: HSlider = row.get_node("slider")
	s.drag_ended.connect(func(_changed):
		GameSettings.save()
		Sound.play("button"))
	_sliders[key] = s

func _btn(parent: Node, t: String, cb: Callable) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 58)
	b.add_theme_font_size_override("font_size", Ui.fs(22))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	return b

func _note(t: String) -> Label:
	var l := Ui.label(t, 18, NOTE_COL)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(CONTENT_W, 0)
	return l
