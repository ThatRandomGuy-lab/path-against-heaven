class_name Ui
extends RefCounted
## Shared UI helpers for parchment pages and controls over scenery.

## The painted parchment panel (M1b.1b theme; flat fallback until the art is composed).
static func parchment() -> StyleBox:
	return UiTheme.panel()

## The smallest text the UI draws, in pixels at 1920×1080 with the Normal text size.
const MIN_PX := 26.0

## M1b.2b (your note 1): every font size goes through the Text size setting. M1b.3: never below a readable floor.
static func fs(size: float) -> int:
	GameSettings.load_once()
	var k := GameSettings.text_scale
	return int(round(maxf(size * k, MIN_PX * k / float(GameSettings.TEXT_SIZES.normal))))

## Text label; 28 px and up are headings in the brush font.
static func label(t: String, size := 24, col := Color(0.15, 0.1, 0.08)) -> Label:
	var l := Label.new()
	l.text = t
	# EB Garamond runs small: body text is set ~10% larger than the requested size
	l.add_theme_font_size_override("font_size", fs(size) if size >= 28 else fs(size * 1.1))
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
	b.add_theme_font_size_override("font_size", fs(21))
	b.pressed.connect(cb)
	return b

## V1 (DESIGN/43): the slim look over a full picture: dark, thin gold edge; `gold` = the main action.
static func slim_box(bg: Color, edge: Color, w := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(w)
	s.set_corner_radius_all(5)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 6
	s.set_content_margin_all(8)
	s.content_margin_left = 14
	s.content_margin_right = 14
	return s

static func slim_panel() -> StyleBoxFlat:
	var panel := slim_box(Color(UiTheme.DARK_JADE.darkened(0.28), 0.94), UiTheme.BRASS, 1)
	panel.border_width_bottom = 3
	return panel

static func slim(b: Button, gold := false) -> Button:
	var bg := Color("d6ad62")
	var padding := Vector4(14, 8, 14, 8)
	var pressed := UiTheme.lacquer("pressed", padding)
	b.add_theme_stylebox_override("normal", slim_box(bg, Color("f4dba1")) if gold else UiTheme.lacquer("normal", padding))
	b.add_theme_stylebox_override("hover", slim_box(bg.lightened(0.19), Color("fff0c6")) if gold else UiTheme.lacquer("hover", padding))
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("disabled", UiTheme.lacquer("disabled", padding))
	b.add_theme_constant_override("outline_size", 0 if gold else 3)
	for k in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color(0.16, 0.07, 0.02) if gold else Color(0.97, 0.93, 0.83))
	for k in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color(1.0, 0.95, 0.82))
	b.add_theme_color_override("font_disabled_color", Color(0.72, 0.68, 0.6))
	return b

## Text straight on a picture: pale, with a dark edge.
static func over(l: Label, size := 8) -> Label:
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.05, 0.92))
	l.add_theme_constant_override("outline_size", size)
	return l

## A named slider on one line. `cb` gets the new value.
static func slider(text: String, value: float, lo: float, hi: float, cb: Callable, label_w := 240.0) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var l := label(text, 22)
	l.custom_minimum_size = Vector2(label_w, 0)
	row.add_child(l)
	var s := HSlider.new()
	s.name = "slider"
	s.min_value = lo
	s.max_value = hi
	s.step = 0.01
	s.value = value
	s.focus_mode = Control.FOCUS_NONE
	s.custom_minimum_size = Vector2(200, 44)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(cb)
	row.add_child(s)
	return row

## ---- window controls (menu + pause menu) ----
const DISPLAY_MODES := ["Maximized", "Windowed", "Fullscreen", "Borderless fullscreen"]

static func dropdown(items: Array, selected: int, cb: Callable, width := 300) -> OptionButton:
	var o := OptionButton.new()
	for it in items:
		o.add_item(str(it))
	o.selected = selected
	# M1b.2c 1.7 (Executor review 9): never widen to the longest item (a long save-slot name pushed the creation
	# panel to 748 px and over its neighbour); the closed box trims with "…", the open list shows every item whole.
	o.fit_to_longest_item = false
	o.clip_text = true
	o.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	o.custom_minimum_size = Vector2(width, 54)
	o.add_theme_font_size_override("font_size", fs(22))
	o.get_popup().add_theme_font_size_override("font_size", fs(22))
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

## M1b.1b: the painted icon for an item, quick item, gear piece or material id (null if none).
static func item_icon(id: String) -> Texture2D:
	var alias := {"Coarse Beast Hide": "mat_pelt", "Beast Bone": "mat_tusk", "pill_vitality": "vitality_pill", "Spirit Wolf Pelt": "mat_pelt", "Iron Tusk": "mat_tusk", "Spirit Ape Hide": "mat_hide",
		"Venom Sac": "mat_venom", "Thunder Feather": "mat_feather",
		"Spirit Grass": "herb_grass", "Moondew Flower": "herb_moondew", "Blood Ginseng": "herb_ginseng", "Ghost-Cap Mushroom": "herb_ghostcap", "Frost Lotus": "herb_lotus", "Flame-Heart Fruit": "herb_flame",
		"Thunder Moss": "herb_moss", "Purple Lingzhi": "herb_lingzhi", "Dragon-Beard Vine": "herb_vine", "Nine-Leaf Soul Flower": "herb_soul", "Black Iron": "ore_iron", "Red Copper": "ore_copper",
		"Frost Silver": "ore_silver", "Star Iron": "ore_star", "Talisman Paper": "paper_blank", "Cinnabar": "paper_cinnabar", "King's Core": "core_king"}
	var n: String = alias.get(id, Gear.base(id))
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

## ---- M1b.2b (your note 2): wide and tall screens ----
## The project stretches with aspect "expand". Each screen keeps its 1920×1080 layout centred; any Control marked
## with the meta "fill" (backgrounds, dimming layers) is stretched over the whole window.
const STAGE := Vector2(1920, 1080)

static func fill(c: Control) -> Control:
	c.set_meta("fill", true)
	return c

static func fit_stage(root: Control) -> void:
	var id := root.get_instance_id()   # not the screen itself: it may be gone when the window changes, and that is an error
	var apply := func():
		var r := instance_from_id(id) as Control
		if r == null or not r.is_inside_tree():
			return
		var v := r.get_viewport_rect().size
		var off := Vector2(maxf(0.0, (v.x - STAGE.x) / 2.0), maxf(0.0, (v.y - STAGE.y) / 2.0))
		r.set_anchors_preset(Control.PRESET_TOP_LEFT)
		r.position = off
		r.size = STAGE
		_fill_all(r, v)
	apply.call()
	if not root.has_meta("stage_hooked"):
		root.set_meta("stage_hooked", true)
		root.get_viewport().size_changed.connect(apply)
		root.child_entered_tree.connect(func(_n): apply.call_deferred())

static func _fill_all(n: Node, v: Vector2) -> void:
	for ch in n.get_children():
		if ch is Control and ch.has_meta("fill"):
			ch.set_anchors_preset(Control.PRESET_TOP_LEFT)
			ch.global_position = Vector2.ZERO
			ch.size = v
		_fill_all(ch, v)
