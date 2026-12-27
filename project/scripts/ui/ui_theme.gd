class_name UiTheme
extends RefCounted
## M1b.1b painted UI theme (your call: "mix"): big screens get ink-and-parchment panels with a dark lacquered-wood
## frame and gold cloud corners, wood buttons with gold edges, EB Garamond body text and brush-font headings.
## The pieces are composed from generated textures by tools/ui_kit.py into res://art/ui/; anything missing falls
## back to flat styles so the game never breaks.

const INK := Color(0.15, 0.1, 0.08)
const CREAM := Color(0.97, 0.93, 0.84)
const GOLD := Color(0.93, 0.78, 0.45)
const BRASS := Color("bf9a62")
const DARK_JADE := Color("152724")
static var _theme: Theme
static var _body: Font
static var _brush: Font

static func body_font() -> Font:
	if _body == null:
		var fv := FontVariation.new()
		fv.base_font = load("res://fonts/EBGaramond.ttf")
		fv.variation_opentype = {"wght": 600}
		_body = fv
	return _body

static func brush_font() -> Font:
	if _brush == null:
		_brush = load("res://fonts/MaShanZheng-Regular.ttf")
	return _brush

static func tex(name: String) -> Texture2D:
	var p := "res://art/ui/%s.png" % name
	return load(p) if ResourceLoader.exists(p) else null

static func _sbt(name: String, margin: float, content: Vector4, modulate := Color.WHITE) -> StyleBox:
	var t := tex(name)
	if t == null:
		return null
	var sb := StyleBoxTexture.new()
	sb.texture = t
	sb.texture_margin_left = margin
	sb.texture_margin_right = margin
	sb.texture_margin_top = margin
	sb.texture_margin_bottom = margin
	sb.content_margin_left = content.x
	sb.content_margin_top = content.y
	sb.content_margin_right = content.z
	sb.content_margin_bottom = content.w
	sb.modulate_color = modulate
	return sb

static func _flat(bg: Color, border: Color, radius := 6, bw := 2, pad := 10.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb

## The parchment panel used by every big screen (hub, dialogs, events, character screen, stores, menus).
static func panel() -> StyleBox:
	var sb := _sbt("panel_parchment", 64.0, Vector4(40, 36, 40, 36))
	if sb:
		return sb
	var f := _flat(Color(0.93, 0.89, 0.8, 1.0), Color(0.2, 0.15, 0.1), 2, 4, 22.0)
	return f

## Shared painted frame for combat readouts and navigation buttons.
static func lacquer(state: String, padding: Vector4, shade := Color.WHITE) -> StyleBox:
	var box := _sbt("button_" + state, 14.0, padding, shade)
	if box:
		return box
	box = _flat(DARK_JADE, BRASS, 4, 1)
	box.content_margin_left = padding.x
	box.content_margin_top = padding.y
	box.content_margin_right = padding.z
	box.content_margin_bottom = padding.w
	return box

static func get_theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = body_font()
	t.default_font_size = Ui.fs(22)
	# buttons: lacquered wood with a gold edge
	var bn := _sbt("button_normal", 14.0, Vector4(16, 8, 16, 8))
	var states := {
		"normal": bn if bn else _flat(Color(0.28, 0.17, 0.12), Color(0.75, 0.6, 0.35)),
		"hover": _sbt("button_hover", 14.0, Vector4(16, 8, 16, 8)) if bn else _flat(Color(0.38, 0.24, 0.16), GOLD),
		"pressed": _sbt("button_pressed", 14.0, Vector4(16, 8, 16, 8)) if bn else _flat(Color(0.55, 0.14, 0.1), GOLD),
		"disabled": _sbt("button_disabled", 14.0, Vector4(16, 8, 16, 8)) if bn else _flat(Color(0.45, 0.42, 0.38, 0.7), Color(0.5, 0.48, 0.45)),
	}
	for s in states:
		t.set_stylebox(s, "Button", states[s])
	t.set_stylebox("hover_pressed", "Button", states.pressed)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", Color(1, 0.95, 0.75))
	t.set_color("font_pressed_color", "Button", Color(1, 0.88, 0.55))
	t.set_color("font_hover_pressed_color", "Button", Color(1, 0.88, 0.55))
	t.set_color("font_disabled_color", "Button", Color(0.9, 0.88, 0.84, 0.92))
	t.set_color("font_outline_color", "Button", Color(0.08, 0.05, 0.03, 0.85))
	t.set_constant("outline_size", "Button", 4)
	# option buttons (dropdowns) look like buttons
	for s in states:
		t.set_stylebox(s, "OptionButton", states[s])
	t.set_color("font_color", "OptionButton", CREAM)
	t.set_color("font_outline_color", "OptionButton", Color(0.08, 0.05, 0.03, 0.85))
	t.set_constant("outline_size", "OptionButton", 4)
	# panels
	t.set_stylebox("panel", "PanelContainer", panel())
	t.set_stylebox("panel", "PopupMenu", _flat(Color(0.18, 0.12, 0.09, 0.98), GOLD, 6, 2, 8.0))
	t.set_color("font_color", "PopupMenu", CREAM)
	t.set_color("font_hover_color", "PopupMenu", Color(1, 0.9, 0.6))
	t.set_stylebox("hover", "PopupMenu", _flat(Color(0.45, 0.25, 0.12), GOLD, 4, 1, 4.0))
	# labels and rich text default to ink on parchment
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_font("normal_font", "RichTextLabel", body_font())
	# bars
	t.set_stylebox("background", "ProgressBar", _flat(Color(0.12, 0.08, 0.06, 0.85), Color(0.55, 0.42, 0.25), 8, 2, 0.0))
	t.set_stylebox("fill", "ProgressBar", _flat(Color(0.55, 0.16, 0.1), Color(0.85, 0.65, 0.35), 8, 1, 0.0))
	# scrollbars: slim ink
	var grab := _flat(Color(0.35, 0.25, 0.18, 0.9), Color(0.55, 0.42, 0.25), 6, 1, 0.0)
	var grab_h := _flat(Color(0.5, 0.33, 0.2, 0.95), GOLD, 6, 1, 0.0)
	var track := _flat(Color(0.2, 0.15, 0.1, 0.25), Color(0, 0, 0, 0), 6, 0, 0.0)
	for sb_name in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("grabber", sb_name, grab)
		t.set_stylebox("grabber_highlight", sb_name, grab_h)
		t.set_stylebox("grabber_pressed", sb_name, grab_h)
		t.set_stylebox("scroll", sb_name, track)
	# sliders and number boxes
	# M1b.2 (your bug 6): a thick dark track with a gold rim, a red filled part and a lacquer-seal grabber,
	# so the slider stays readable on parchment
	var s_track := _flat(Color(0.18, 0.12, 0.09), GOLD.darkened(0.15), 7, 2, 0.0)
	s_track.content_margin_top = 7
	s_track.content_margin_bottom = 7
	t.set_stylebox("slider", "HSlider", s_track)
	var filled := _flat(Color(0.62, 0.16, 0.1), GOLD, 7, 2, 0.0)
	filled.content_margin_top = 7
	filled.content_margin_bottom = 7
	t.set_stylebox("grabber_area", "HSlider", filled)
	var filled_h := filled.duplicate() as StyleBoxFlat
	filled_h.bg_color = Color(0.78, 0.24, 0.12)
	t.set_stylebox("grabber_area_highlight", "HSlider", filled_h)
	var gt := tex("slider_grabber")
	if gt:
		t.set_icon("grabber", "HSlider", gt)
		t.set_icon("grabber_disabled", "HSlider", gt)
		t.set_icon("grabber_highlight", "HSlider", tex("slider_grabber_hi") if tex("slider_grabber_hi") else gt)
	t.set_stylebox("normal", "LineEdit", _flat(Color(0.98, 0.95, 0.88), Color(0.45, 0.32, 0.2), 4, 2, 6.0))
	t.set_color("font_color", "LineEdit", INK)
	t.set_stylebox("panel", "TooltipPanel", _flat(Color(0.12, 0.09, 0.07, 0.95), GOLD, 6, 1, 8.0))
	t.set_color("font_color", "TooltipLabel", CREAM)
	_theme = t
	return t

## Every screen calls this (via Controls.ensure) so the whole UI wears the theme.
## Rebuild the theme (after the Text size setting changes).
static func rebuild(tree: SceneTree) -> void:
	_theme = null
	apply(tree)

static func apply(tree: SceneTree) -> void:
	if tree and tree.root and tree.root.theme != get_theme():
		tree.root.theme = get_theme()

## A red seal badge (realm, foundation grade): the generated seal texture with brush text, or a flat red box.
static func seal(text: String, size := Vector2(170, 64), font_size := 26) -> Control:
	# DESIGN/17: long realm labels ("Foundation Establishment, Middle Stage · Superior") break onto two lines
	# instead of shrinking past reading size; the seal grows taller to hold them.
	var full := Ui.fs(font_size)
	if brush_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(full * 0.8)).x > size.x - minf(34.0, size.x * 0.2):
		for sep in [", ", " · "]:
			var at := text.find(sep)
			if at > 0:
				text = text.substr(0, at) + ("," if sep == ", " else "") + "\n" + text.substr(at + sep.length())
				break
	var holder := Control.new()
	holder.custom_minimum_size = size
	var t := tex("seal")
	if t:
		var tr := TextureRect.new()
		tr.texture = t
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.size = size
		holder.add_child(tr)
	else:
		var cr := ColorRect.new()
		cr.color = Color(0.62, 0.1, 0.07)
		cr.size = size
		holder.add_child(cr)
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", brush_font())
	# shrink the brush text until it fits inside the seal (bigger Text size settings)
	var fsz := Ui.fs(font_size)
	var widest := func(n: int) -> float:
		var w := 0.0
		for ln in text.split("\n"):
			w = maxf(w, brush_font().get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x)
		return w
	while fsz > 12 and float(widest.call(fsz)) > size.x - minf(34.0, size.x * 0.2):
		fsz -= 1
	var lines := text.count("\n") + 1
	if lines > 1:
		size.y = maxf(size.y, lines * fsz * 1.2 + 16.0)
		holder.custom_minimum_size = size
		for ch in holder.get_children():
			(ch as Control).size = size
	l.add_theme_font_size_override("font_size", fsz)
	l.add_theme_color_override("font_color", Color(1, 0.95, 0.88))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = size
	holder.add_child(l)
	return holder
