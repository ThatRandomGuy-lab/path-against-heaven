class_name Ui
extends RefCounted
## Small UI helpers (placeholder parchment look until the M2 theme pass).

## The painted parchment panel (M1b.1b theme; flat fallback until the art is composed).
static func parchment() -> StyleBox:
	return UiTheme.panel()

## Text label; 28 px and up are headings in the brush font.
static func label(t: String, size := 24, col := Color(0.15, 0.1, 0.08)) -> Label:
	var l := Label.new()
	l.text = t
	# EB Garamond runs small: body text is set ~10% larger than the requested size
	l.add_theme_font_size_override("font_size", size if size >= 28 else int(round(size * 1.1)))
	l.add_theme_color_override("font_color", col)
	if size >= 28:
		l.add_theme_font_override("font", UiTheme.brush_font())
	return l

static func button(t: String, cb: Callable, on := false) -> Button:
	var b := Button.new()
	b.text = t
	b.toggle_mode = true
	b.button_pressed = on
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 50)
	b.add_theme_font_size_override("font_size", 21)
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

## M1b.1b: the painted icon for an item, quick item, gear piece or material id (null if none).
static func item_icon(id: String) -> Texture2D:
	var alias := {"pill_vitality": "vitality_pill", "Spirit Wolf Pelt": "mat_pelt", "Iron Tusk": "mat_tusk", "Spirit Ape Hide": "mat_hide",
		"Venom Sac": "mat_venom", "Thunder Feather": "mat_feather"}
	var n: String = alias.get(id, id)
	var p := "res://art/items/%s.png" % n
	return load(p) if ResourceLoader.exists(p) else null

## Put an item's icon on a button (scaled to the button's height).
static func with_icon(b: Button, id: String) -> Button:
	var t := item_icon(id)
	if t:
		b.icon = t
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 44)
	return b
