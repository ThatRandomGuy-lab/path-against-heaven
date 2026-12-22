class_name PauseMenu
extends PanelContainer
## Esc in battle: Resume · Loadout · Auto-battle settings · Settings · Return to menu · Quit.

signal open_loadout
signal open_ai
signal to_menu

var settings: SettingsPanel
var _settings_layer: CanvasLayer
var _settings_closed_frame := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	add_theme_stylebox_override("panel", Ui.parchment())
	position = Vector2(560, 150)
	custom_minimum_size = Vector2(800, 620)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	var t := Ui.label("Paused", 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	for spec in [["Resume", close], ["Technique Set & Auto toggles (L)", func(): close(); open_loadout.emit()],
			["Auto-battle settings", func(): close(); open_ai.emit()], ["Settings", _open_settings],
			["Return to menu", func(): close(); to_menu.emit()], ["Quit game", func(): get_tree().quit()]]:
		var b := Ui.button(spec[0], spec[1])
		b.toggle_mode = false
		b.custom_minimum_size = Vector2(0, 60)
		box.add_child(b)
	# M1b.2c 1.4b: the shared Settings panel over the pause menu, in a CanvasLayer of its own so its full-screen
	# dim covers the whole viewport (this menu is a PanelContainer). Text size is hidden in battle because
	# changing it reloads the scene, which would restart the fight.
	_settings_layer = CanvasLayer.new()
	_settings_layer.layer = 2
	add_child(_settings_layer)
	settings = SettingsPanel.new()
	settings.allow_text_size = false
	_settings_layer.add_child(settings)
	settings.closed.connect(func(): _settings_closed_frame = Engine.get_process_frames())

func _open_settings() -> void:
	if settings != null:
		settings.open()

func open() -> void:
	visible = true
	get_tree().paused = true

func close() -> void:
	if settings != null and settings.visible:
		settings.close()
	visible = false
	get_tree().paused = false

## Esc closes Settings first (when it is open), then the pause menu on the next Esc.
func _unhandled_input(e: InputEvent) -> void:
	if not visible or _settings_closed_frame == Engine.get_process_frames():
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		if settings != null and settings.visible:
			return
		close()
		get_viewport().set_input_as_handled()
