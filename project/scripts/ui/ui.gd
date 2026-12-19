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
