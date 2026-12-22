class_name ComingOfAge
extends Control
## The page that opens once at home after the 18th birthday (DESIGN/25): the last body sliders. Life.coming_of_age()
## decides when; open() refuses anybody younger. Clothed, plain words, no scene.

signal closed

var life: Life
var c: Cultivator
var portrait: PersonPortrait
var figure: PersonFigure
var rows: VBoxContainer
var text: Label
var done: Button
var keep: Button
var _before := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.parchment())
	panel.position = Vector2(60, 90)
	panel.custom_minimum_size = Vector2(1800, 900)
	panel.size = panel.custom_minimum_size
	add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 30)
	panel.add_child(hb)
	portrait = PersonPortrait.new()
	var pf := PersonPortrait.framed(portrait, Vector2(480, 700))
	pf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(pf)
	figure = PersonFigure.new()
	figure.custom_minimum_size = Vector2(330, 760)
	figure.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(figure)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(v)
	v.add_child(Ui.label("You come of age", 38))
	text = Ui.label("", 21)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(760, 0)
	v.add_child(text)
	rows = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	v.add_child(rows)
	done = _button("Done", func(): _close(), v)
	keep = _button("Keep as it is", func():
		c.look.body = _before
		_close(), v)

func _button(text: String, cb: Callable, parent: Node) -> Button:
	var b := Ui.button(text, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 66)
	b.add_theme_font_size_override("font_size", Ui.fs(24))
	parent.add_child(b)
	return b

func open(l: Life) -> void:
	life = l
	c = l.c
	if not Looks.adult(c.age_years()):
		return
	_before = c.person().body.duplicate()
	for ch in rows.get_children():
		rows.remove_child(ch)
		ch.queue_free()
	for s: String in BodyShape.sliders(c.gender, c.age_years()):
		if s in BodyShape.YOUTH_SLIDERS:
			continue
		var row := Ui.slider(BodyShape.NAMES[s], float(PersonLook.read(c.person(), c.age_years(), s)), -1.0, 1.0, func(v: float):
			c.set_look(s, v)
			done.disabled = false
			figure.show_hero(c), 200.0)
		row.name = s
		rows.add_child(row)
	done.disabled = true
	var late := c.age_years() >= 20.0   # away or in seclusion on the birthday
	text.text = ("You grew up while you were away." if late else "You are an adult now, and you have finished growing.") + " Set the last of your build here if you like. " + ("The years" if late else "From now on the years") + " change your face slowly. This page opens only once."
	portrait.show_hero(c)
	figure.show_hero(c)
	visible = true

func _close() -> void:
	c.flags["came_of_age"] = true
	c.add_log("Came of age.", true)
	life.autosave()
	visible = false
	closed.emit()
