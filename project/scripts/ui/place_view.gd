class_name PlaceView
extends Control
## DESIGN/27: one place of an event, mixed from a picture, pieces and light (data/places.json), with the people of the
## event in front and you beside them.

const SIZE := Vector2(680, 994)   # of the pictures; pieces are placed in it
const SHADER := preload("res://shaders/place.gdshader")
const KIT := Vector2(624, 912)
const AXIS := 322.0               # the middle of a kit head
var base: TextureRect
var bits: Control
var folk: Control

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	base = _pic(self)
	base.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bits = _box()
	folk = _box()
	resized.connect(_fit)

func _box() -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c

func _pic(parent: Node) -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

## The pieces keep their place on the picture, which covers the frame.
func _fit() -> void:
	var k := maxf(size.x / SIZE.x, size.y / SIZE.y)
	bits.scale = Vector2(k, k)
	bits.position = (size - SIZE * k) / 2.0
	_stand()

static func _grade(d: Dictionary) -> ShaderMaterial:
	if d.is_empty():
		return null
	var m := ShaderMaterial.new()
	m.shader = SHADER
	for k in ["turn", "sat", "light"]:
		if d.has(k):
			m.set_shader_parameter(k, float(d[k]))
	if d.has("tint"):
		m.set_shader_parameter("tint", Vector3(d.tint[0], d.tint[1], d.tint[2]))
	return m

func show_place(d: Dictionary) -> void:
	var path := String(d.get("path", "res://art/events/%s.jpg" % d.get("pic", "")))
	base.texture = load(path) if ResourceLoader.exists(path) else null
	base.flip_h = d.get("flip", false)
	base.material = _grade(d.get("grade", {}))
	for c in bits.get_children():
		bits.remove_child(c)
		c.queue_free()
	for p in d.get("pieces", []):
		var r := _pic(bits)
		r.texture = load("res://art/pieces/%s.png" % p.p)
		r.size = r.texture.get_size() * float(p.get("s", 1.0))
		r.position = Vector2(p.at[0] - r.size.x / 2.0, p.at[1] - r.size.y)
		r.flip_h = p.get("flip", false)
		r.material = _grade(p.get("grade", {}))
	var t: Array = d.get("light", [1.0, 1.0, 1.0])
	folk.modulate = Color(t[0], t[1], t[2])
	_fit()

## `people`: layers of everybody who is there; `me`: yours. With nobody there you are not in the picture either.
func show_people(people: Array, me: Array) -> void:
	for c in folk.get_children():
		folk.remove_child(c)
		c.queue_free()
	if people.is_empty() or me.is_empty():
		return
	for ls in people.slice(0, 2) + [me]:
		var p := PersonPortrait.new()
		folk.add_child(p)
		p.show_layers(ls)
		p.widen()
	_stand()

## Middle of the head (share of the width) and size of each, back to front; you stand on the right, in front.
const STAND := {2: [[0.27, 0.6], [0.72, 0.56]], 3: [[0.18, 0.5], [0.5, 0.5], [0.77, 0.54]]}

func _stand() -> void:
	var n := folk.get_child_count()
	if not STAND.has(n):
		return
	for i in n:
		var row: Array = STAND[n][i]
		var k := float(row[1]) * size.x / 540.0
		var p: Control = folk.get_child(i)
		p.size = KIT * k
		p.position = Vector2(size.x * float(row[0]) - AXIS * k, size.y - KIT.y * k)
