class_name PersonPortrait
extends Control
## A portrait built from kit parts (DESIGN/22, L1.4). close = head only, for lists.

const SHADER := preload("res://shaders/kit_portrait.gdshader")
const CLOSE := Rect2(100, 0, 440, 640)   # of the 624x912 frame

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

var cover := false   # true = fill the whole frame (the hero's frames), false = show the whole picture

func show_person(p: Dictionary, age: float, lifespan: float, robe_col: Array = [], close := false) -> void:
	show_layers(PersonLook.portrait(p, age, lifespan, robe_col), close)

## The hero in the robe of sect and rank.
func show_hero(c: Cultivator, close := false) -> void:
	show_look(c.person(), c.age_years(), c.lifespan(), c.sect, c.rank, close)

## Somebody's look in the robe of a sect and rank. While no youth face is painted in the kit, a youth gets the painted
## youth portrait of before (never an adult face).
func show_look(p: Dictionary, age: float, lifespan: float, sect := "", rank := "none", close := false) -> void:
	cover = true
	var ls := Looks.layers(p, age, lifespan, sect, rank)
	show_layers(ls, close)
	if ls.is_empty():
		var r := _layer()
		Looks.set_portrait(r, Looks.portrait(p.gender, age), Looks.robe(sect, rank), close)

func _layer() -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return r

func show_layers(layers: Array, close := false) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	for l in layers:
		var r := _layer()
		var tex: Texture2D = load(l.tex)
		if close:
			var a := AtlasTexture.new()
			a.atlas = tex
			a.region = Rect2(PersonLook.HEAD) if cover else CLOSE
			tex = a
		r.texture = tex
		r.set_meta("tex", l.tex)
		var m := ShaderMaterial.new()
		m.shader = SHADER
		m.set_shader_parameter("mode", {"mul": 0, "hair": 1, "robe": 2}[l.mode])
		m.set_shader_parameter("col", Vector3(l.col[0], l.col[1], l.col[2]) if l.col is Array else Vector3(l.col.r, l.col.g, l.col.b))
		r.material = m
		r.modulate.a = l.get("a", 1.0)

const SHOULDER := 0.2   # how far a shoulder runs on beside the frame, in frame widths

## For somebody who stands free in a scene: the robe goes on past both sides of the frame, as a round shoulder.
func widen() -> void:
	clip_contents = false
	for r in get_children():
		if not String(r.get_meta("tex", "")).contains("/robe_"):
			continue
		for s in [-1.0, 1.0]:
			var w := _layer()
			w.texture = r.texture
			w.stretch_mode = TextureRect.STRETCH_SCALE
			w.material = r.material.duplicate()
			w.material.set_shader_parameter("side", s)
			w.anchor_left = 1.0 if s > 0.0 else -SHOULDER
			w.anchor_right = 1.0 + SHOULDER if s > 0.0 else 0.0
			w.offset_left = 0.0
			w.offset_right = 0.0
			move_child(w, r.get_index() + 1)

## A dark frame with a pale ground around a portrait, as wide and high as asked. The kit has no painted background.
static func framed(pic: PersonPortrait, sz: Vector2, border := 3) -> PanelContainer:
	var f := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.72, 0.76, 0.7)
	sb.border_color = Color(0.3, 0.16, 0.1)
	sb.set_border_width_all(border)
	sb.set_content_margin_all(border)
	f.add_theme_stylebox_override("panel", sb)
	pic.custom_minimum_size = sz
	f.add_child(pic)
	return f
