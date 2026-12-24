class_name LookPage
extends HBoxContainer
## Creation page "Look" (DESIGN/25). Left: the portrait and the fighter. Right: four groups (hair, face, clothes, body),
## each with a small lock, and Random for everything that is not locked. It edits `look` in place through
## PersonLook.put(), which offers only painted parts and only what is open at this age.

signal changed

## group -> what of a look belongs to it
const GROUPS := {"Hair": ["hair"], "Face": ["face", "skin", "eyes"], "Clothes": ["robe"], "Body": ["body"]}
const PRESETS := ["slim", "normal", "strong", "heavy"]
const THUMB := Vector2(106, 120)
const IN_ROW := 8
const WIDTH := 990.0
const STAND_IN := "Faces of your age are still being painted. Until then the portrait on the left stands in for you."

var rng: RandomNumberGenerator
var look := {}
var age := 16.0
var group := "Hair"
var portrait: PersonPortrait
var figure: PersonFigure
var tabs := {}
var locks := {}
var random_btn: Button
var body_box: VBoxContainer     # the open group's controls
var _thumbs := []               # [button, picture, part, id]
var _swatches := []             # [button, part, "rrggbb"]
var _sliders := {}              # part -> HSlider
var _caption: Label

func _init() -> void:
	add_theme_constant_override("separation", 24)
	portrait = PersonPortrait.new()
	var pf := PersonPortrait.framed(portrait, Vector2(396, 580))
	pf.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(pf)
	figure = PersonFigure.new()
	figure.custom_minimum_size = Vector2(290, 586)
	figure.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	figure.tooltip_text = "Click to turn"
	add_child(figure)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(right)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	right.add_child(row)
	for g: String in GROUPS:
		var pair := HBoxContainer.new()
		pair.add_theme_constant_override("separation", 2)
		pair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(pair)
		var b := Ui.button(g, func(): show_group(g))
		b.custom_minimum_size = Vector2(0, 60)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pair.add_child(b)
		tabs[g] = b
		var l := Lock.new()
		l.tooltip_text = "Locked: Random keeps this group"
		pair.add_child(l)
		locks[g] = l
	body_box = VBoxContainer.new()
	body_box.add_theme_constant_override("separation", 10)
	body_box.custom_minimum_size = Vector2(WIDTH, 420)
	right.add_child(body_box)
	random_btn = Ui.button("Random look", randomise)
	random_btn.toggle_mode = false
	random_btn.custom_minimum_size = Vector2(0, 64)
	random_btn.add_theme_font_size_override("font_size", Ui.fs(24))
	right.add_child(random_btn)

## Start editing a look (a whole new one after the gender changed).
func open(p: Dictionary, p_age: float) -> void:
	look = p
	age = p_age
	show_group(group)

func randomise() -> void:
	var fresh := PersonLook.make_hero(rng, look.gender, age)
	for g in GROUPS:
		if not (locks[g] as Button).button_pressed:
			for k in GROUPS[g]:
				look[k] = fresh[k]
	_sync()

func pick(part: String, value: Variant) -> void:
	PersonLook.put(look, age, part, value)
	_sync()

## Slim, normal, strong, heavy: all sliders of this age at once.
func preset(id: String) -> void:
	for s in BodyShape.sliders(look.gender, age):
		PersonLook.put(look, age, s, BodyShape.PRESETS[id].get(s, 0.0))
	_sync()

func show_group(g: String) -> void:
	group = g
	for ch in body_box.get_children():
		body_box.remove_child(ch)
		ch.queue_free()
	_thumbs = []
	_swatches = []
	_sliders = {}
	_caption = null
	match g:
		"Hair":
			_pictures("hair")
			_colours("Colour", "hair_colour", PersonLook.HAIR_COLS.map(func(r): return r[0]))
			if PersonLook.choices("face", look.gender, age).is_empty():
				_note(STAND_IN)
		"Face":
			if PersonLook.choices("face", look.gender, age).is_empty():
				_note(STAND_IN)
			else:
				_pictures("face")
			_slider("Skin", "skin", 0.0, 1.0)
			_colours("Eyes", "eye_colour", PersonLook.EYE_COLS.map(func(r): return r[0]))
		"Clothes":
			_note("Your own clothes. You wear them until a sect gives you its robe.")
			_pictures("robe")
			_colours("Cloth", "cloth_colour", PersonLook.CLOTHS)
		"Body":
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			body_box.add_child(row)
			for id: String in PRESETS:
				var b := Ui.button(id.capitalize(), func(): preset(id))
				b.toggle_mode = false
				b.custom_minimum_size = Vector2(0, 56)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(b)
			var lim := 1.0 if Looks.adult(age) else BodyShape.YOUTH_LIMIT
			for s: String in BodyShape.sliders(look.gender, age):
				_slider(BodyShape.NAMES[s], s, -lim, lim)
	_sync()

func _note(t: String) -> void:
	var l := Ui.label(t, 19, Color(0.3, 0.24, 0.18))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(WIDTH, 0)
	body_box.add_child(l)

func _slider(text: String, part: String, lo: float, hi: float) -> void:
	var row := Ui.slider(text, 0.0, lo, hi, func(v: float): pick(part, v))
	body_box.add_child(row)
	_sliders[part] = row.get_node("slider")

## Every painted part of a slot as a small picture of your own head with it.
func _pictures(slot: String) -> void:
	_caption = Ui.label("", 21)
	body_box.add_child(_caption)
	var grid := GridContainer.new()
	grid.columns = IN_ROW
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body_box.add_child(grid)
	for p in PersonLook.choices(slot, look.gender, age):
		var b := _tile(THUMB + Vector2(10, 10), func(): pick(slot, p.id))
		b.tooltip_text = p.name
		var pic := PersonPortrait.new()
		pic.cover = true
		pic.position = Vector2(5, 5)
		pic.size = THUMB
		b.add_child(pic)
		grid.add_child(b)
		_thumbs.append([b, pic, slot, p.id])

func _colours(text: String, part: String, cols: Array) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body_box.add_child(row)
	var l := Ui.label(text, 22)
	l.custom_minimum_size = Vector2(150, 0)
	row.add_child(l)
	for c: Color in cols:
		var b := _tile(Vector2(62, 58), func(): pick(part, c.to_html(false)))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(b)
		_swatches.append([b, part, c.to_html(false)])

func _tile(sz: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = sz
	b.pressed.connect(cb)
	return b

func _paint_tile(b: Button, col: Color, on: bool) -> void:
	b.set_pressed_no_signal(on)
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.border_color = Color(0.72, 0.12, 0.07) if on else (Color(0.85, 0.66, 0.3) if st.begins_with("hover") else Color(0.3, 0.16, 0.1))
		sb.set_border_width_all(5 if on else 2)
		sb.set_corner_radius_all(4)
		b.add_theme_stylebox_override(st, sb)

## Everything on the page follows the look.
func _sync() -> void:
	for g in tabs:
		(tabs[g] as Button).set_pressed_no_signal(g == group)
	for t in _thumbs:
		var q := look.duplicate(true)
		if t[2] == "hair":
			q.hair.id = t[3]
		elif t[2] == "robe":
			q.robe.id = t[3]
		else:
			q.face = t[3]
		var ls := Looks.layers(q, age, 100.0, "", "none")
		(t[1] as PersonPortrait).show_layers(ls if not ls.is_empty() else PersonLook.hair_only(q), t[2] != "robe")
		var on: bool = PersonLook.read(look, age, t[2]) == t[3]
		_paint_tile(t[0], Color(0.72, 0.76, 0.7), on)
		if on:
			_caption.text = PersonLook.find(t[2], look.gender, t[3]).name
	for w in _swatches:
		_paint_tile(w[0], Color.html(w[2]), PersonLook.read(look, age, w[1]) == w[2])
	for s in _sliders:
		(_sliders[s] as HSlider).set_value_no_signal(PersonLook.read(look, age, s))
	portrait.show_look(look, age, 100.0)
	figure.show_look(look, age, 100.0)
	changed.emit()

## A small padlock: open, or closed while the group is kept.
class Lock extends Button:
	func _init() -> void:
		toggle_mode = true
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(50, 60)
		toggled.connect(func(_on): queue_redraw())
	func _draw() -> void:
		var c := size * 0.5 + Vector2(0, 6)
		var col := Color(1, 0.85, 0.45) if button_pressed else Color(0.85, 0.78, 0.66, 0.75)
		draw_rect(Rect2(c + Vector2(-12, -5), Vector2(24, 18)), col)
		var top := c + Vector2(0, -8 if button_pressed else -11)
		draw_arc(top, 8.0, PI, TAU, 16, col, 3.5, true)
		draw_line(top + Vector2(-8, 0), c + Vector2(-8, -4), col, 3.5)
		if button_pressed:
			draw_line(top + Vector2(8, 0), c + Vector2(8, -4), col, 3.5)
		draw_circle(c + Vector2(0, 4), 3.0, Color(0.2, 0.05, 0.03))
