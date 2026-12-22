class_name PlaceView
extends Control
## DESIGN/27, 33: one place, put together from the parts of the scene kit (art/scene, recipes in data/places.json), with
## the people of an event in front and you beside them. No place is one whole painting.
## A layer: {p: part, at: [middle, lower edge], s: size (or [x, y]), flip, a: see-through, rot: degrees, add: light,
##   grade: {turn, sat, tint, light}, move: drift | flicker | sway | pulse | rise | fall | twinkle, speed, amount,
##   air: stands or hangs free (no shadow under it), fill: covers the whole frame}

const SIZE := Vector2(680, 994)   # the frame that `at` is measured in
const WIDE := Vector2(1920, 1080) # the same for "wide": true
const PART := "res://art/scene/%s.%s"
const LAYER := preload("res://shaders/place_layer.gdshader")
const LIGHT := preload("res://shaders/place_light.gdshader")
const MOVES := ["", "drift", "flicker", "sway", "pulse", "rise", "fall", "twinkle"]
const SHADER := preload("res://shaders/place.gdshader")
const KIT := Vector2(624, 912)
const AXIS := 322.0               # the middle of a kit head
var base: TextureRect
var bits: Control
var folk: Control
var frame := SIZE                 # SIZE or WIDE
static var moving := true         # small movements: clouds, flames, lanterns. set_moving() for the pictures on screen

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group("place_views")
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
	var k := maxf(size.x / frame.x, size.y / frame.y)
	bits.scale = Vector2(k, k)
	bits.position = (size - frame * k) / 2.0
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
	var path := String(d.get("path", "res://art/events/%s.jpg" % d.get("pic", "")))   # `path`: the towns and lands of the map
	base.texture = load(path) if not d.has("layers") and ResourceLoader.exists(path) else null
	base.flip_h = d.get("flip", false)
	base.material = _grade(d.get("grade", {}))
	frame = WIDE if d.get("wide", false) else SIZE
	for c in bits.get_children():
		bits.remove_child(c)
		c.queue_free()
	for i in (d.get("layers", []) as Array).size():
		_layer(d.layers[i], i)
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

static func part(p: String) -> Texture2D:
	for ext in ["png", "jpg"]:
		if ResourceLoader.exists(PART % [p, ext]):
			return load(PART % [p, ext])
	return null

## One part on its spot. Things that stand on the ground get a soft shadow under them.
func _layer(d: Dictionary, i: int) -> void:
	var tex := part(d.p)
	if tex == null:
		return
	var s: Variant = d.get("s", 1.0)
	var box := tex.get_size() * (Vector2(s[0], s[1]) if s is Array else Vector2(float(s), float(s)))
	if d.get("fill", false):   # over the whole frame, cut off at the sides
		var k := maxf(frame.x / box.x, frame.y / box.y)
		box *= k
	var at: Array = d.get("at", [frame.x / 2.0, (frame.y + box.y) / 2.0 if d.get("fill", false) else frame.y])
	var foot := Vector2(at[0], at[1])
	if String(d.p).begins_with("obj_") and not d.get("air", false):
		var w := box.x * float(d.get("shadow", 1.0))
		_put({"a": 0.6}, part("fx_shadow"), Vector2(w * 1.12, clampf(w * 0.17, 8.0, 90.0)), foot + Vector2(0, clampf(w * 0.055, 3.0, 30.0)), 0)
	_put(d, tex, box, foot, i)

func _put(d: Dictionary, tex: Texture2D, box: Vector2, foot: Vector2, i: int) -> void:
	var r := _pic(bits)
	r.texture = tex
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.size = box
	r.position = foot - Vector2(box.x / 2.0, box.y)
	r.flip_h = d.get("flip", false)
	r.pivot_offset = Vector2(box.x / 2.0, box.y)
	r.rotation_degrees = float(d.get("rot", 0.0))
	var m := ShaderMaterial.new()
	m.shader = LIGHT if d.get("add", false) else LAYER
	var g: Dictionary = d.get("grade", {})
	for k in ["turn", "sat", "light"]:
		if g.has(k):
			m.set_shader_parameter(k, float(g[k]))
	if g.has("tint"):
		m.set_shader_parameter("tint", Vector3(g.tint[0], g.tint[1], g.tint[2]))
	m.set_shader_parameter("alpha", float(d.get("a", 1.0)))
	var mv := maxi(MOVES.find(String(d.get("move", ""))), 0)
	r.set_meta("move", mv)
	m.set_shader_parameter("move", mv if moving else 0)
	m.set_shader_parameter("speed", float(d.get("speed", 1.0)))
	m.set_shader_parameter("amount", float(d.get("amount", 1.0)))
	m.set_shader_parameter("phase", i * 2.4)
	m.set_shader_parameter("area", box)
	m.set_shader_parameter("hangs", bool(d.get("air", false)))
	r.material = m

## The switch for the setting "moving pictures": also for places that are already on the screen.
static func set_moving(on: bool, tree: SceneTree = null) -> void:
	moving = on
	if tree != null:
		tree.call_group("place_views", "_move_again")

func _move_again() -> void:
	for r in bits.get_children():
		if r.has_meta("move"):
			(r.material as ShaderMaterial).set_shader_parameter("move", int(r.get_meta("move")) if moving else 0)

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
