class_name Ui
extends RefCounted
## Small UI helpers (placeholder parchment look until the M2 theme pass).

static func parchment() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.93, 0.89, 0.8, 0.97)
	sb.border_color = Color(0.2, 0.15, 0.1)
	sb.set_border_width_all(4)
	sb.set_content_margin_all(22)
	return sb

static func label(t: String, size := 24, col := Color(0.15, 0.1, 0.08)) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

static func button(t: String, cb: Callable, on := false) -> Button:
	var b := Button.new()
	b.text = t
	b.toggle_mode = true
	b.button_pressed = on
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 50)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(cb)
	return b

## ---- window controls (menu + pause menu) ----
const DISPLAY_MODES := ["Maximized", "Windowed", "Fullscreen", "Borderless fullscreen"]

static func dropdown(items: Array, selected: int, cb: Callable, width := 300) -> OptionButton:
	var o := OptionButton.new()
	for it in items:
		o.add_item(str(it))
	o.selected = selected
	o.custom_minimum_size = Vector2(width, 54)
	o.add_theme_font_size_override("font_size", 22)
	o.get_popup().add_theme_font_size_override("font_size", 22)
	o.focus_mode = Control.FOCUS_NONE
	o.item_selected.connect(cb)
	return o

static func current_display_mode() -> int:
	match DisplayServer.window_get_mode():
		DisplayServer.WINDOW_MODE_MAXIMIZED: return 0
		DisplayServer.WINDOW_MODE_FULLSCREEN:
			return 3 if DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS) else 2
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN: return 2
	return 1

static func set_display_mode(i: int) -> void:
	match i:
		0:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		1:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_size(Vector2i(1600, 900))
			var scr := DisplayServer.screen_get_usable_rect()
			DisplayServer.window_set_position(scr.position + (scr.size - Vector2i(1600, 900)) / 2)
		2:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		3:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)

static func minimize() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)

## Row of window controls: Display dropdown + Minimize + Quit
static func window_row(tree: SceneTree, label_col := Color(0.92, 0.92, 0.9)) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = "Display:"
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", label_col)
	row.add_child(l)
	row.add_child(dropdown(DISPLAY_MODES, current_display_mode(), func(i): set_display_mode(i), 280))
	var mn := Button.new()
	mn.text = "Minimize"
	mn.custom_minimum_size = Vector2(160, 54)
	mn.add_theme_font_size_override("font_size", 22)
	mn.focus_mode = Control.FOCUS_NONE
	mn.pressed.connect(minimize)
	row.add_child(mn)
	var q := Button.new()
	q.text = "Quit game"
	q.custom_minimum_size = Vector2(160, 54)
	q.add_theme_font_size_override("font_size", 22)
	q.focus_mode = Control.FOCUS_NONE
	q.pressed.connect(func(): tree.quit())
	row.add_child(q)
	return row
