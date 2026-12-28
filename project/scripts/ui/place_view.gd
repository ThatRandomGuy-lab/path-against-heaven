class_name PlaceView
extends Control
## DESIGN/27, 33: one place, put together from the parts of the scene kit (art/scene, recipes in data/places.json), with
## the people of an event in front and you beside them. No place is one whole painting.
## A layer: {p: part, at: [middle, lower edge], s: size (or [x, y]), flip, a: see-through, rot: degrees, add: light,
##   grade: {turn, sat, tint, light}, move: drift | flicker | sway | pulse | rise | fall | twinkle, speed, amount,
##   air: hangs free or stands on something else (no shadow under it)}

const SIZE := Vector2(680, 994)   # the frame that `at` is measured in
const WIDE := Vector2(1920, 1080) # the same for "wide": true
const PART := "res://art/scene/%s.%s"
const LAYER := preload("res://shaders/place_layer.gdshader")
const LIGHT := preload("res://shaders/place_light.gdshader")
const MOVES := ["", "drift", "flicker", "sway", "pulse", "rise", "fall", "twinkle"]
const KIT := Vector2(624, 912)
const AXIS := 322.0               # the middle of a kit head
var base: TextureRect
var bits: Control
var folk: Control
var frame := SIZE                 # SIZE or WIDE
var focus := 0.5                  # which height stays in sight where the frame is flatter than the place (0 top, 1 foot)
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

static func _pic(parent: Node) -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

## Shade the top and foot of a playable scene where the navigation sits.
static func edge_shade() -> TextureRect:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.20, 0.73, 1.0])
	var ink := Color("111f25")
	gradient.colors = PackedColorArray([Color(ink, 0.6), Color(ink, 0), Color(ink, 0), Color(ink, 0.86)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 4
	texture.height = 256
	texture.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return shade

## The pieces keep their place on the picture, which covers the frame.
func _fit() -> void:
	var k := maxf(size.x / frame.x, size.y / frame.y)
	bits.scale = Vector2(k, k)
	bits.position = (size - frame * k) * Vector2(0.5, focus)
	_stand()

## A recipe, or {path: the picture of a town or land on the map}.
func show_place(d: Dictionary) -> void:
	var path := String(d.get("path", ""))
	base.texture = load(path) if path != "" and ResourceLoader.exists(path) else null
	frame = WIDE if d.get("wide", false) else SIZE
	for c in bits.get_children():
		bits.remove_child(c)
		c.queue_free()
	var layers: Array = d.get("layers", [])
	for i in layers.size():
		lay(bits, layers[i], i)
	var t: Array = d.get("light", [1.0, 1.0, 1.0])
	folk.modulate = Color(t[0], t[1], t[2])
	_fit()

## A place by its name (data/places.json) as a picture for a menu or a dialog. `h_focus`: see `focus`.
static func named(nm: String, box := Vector2.ZERO, h_focus := 0.5) -> PlaceView:
	var v := PlaceView.new()
	v.focus = h_focus
	v.custom_minimum_size = box
	v.show_place(Cast.data().places.get(nm, {}))
	return v

static func part(p: String) -> Texture2D:
	for ext in ["png", "jpg"]:
		if ResourceLoader.exists(PART % [p, ext]):
			return load(PART % [p, ext])
	return null

## One part on its spot. Things that stand on the ground get a soft shadow under them. (`parent` is not always a PlaceView:
## the town pictures put parts between their houses.)
static func lay(parent: Node, d: Dictionary, i := 0) -> void:
	var tex := part(d.p)
	if tex == null:
		return
	var s: Variant = d.get("s", 1.0)
	var box := tex.get_size() * (Vector2(s[0], s[1]) if s is Array else Vector2(float(s), float(s)))
	var foot := Vector2(d.at[0], d.at[1])
	if String(d.p).begins_with("obj_") and not d.get("air", false):
		var w := box.x
		_put(parent, {"a": 0.6}, part("fx_shadow"), Vector2(w * 1.12, clampf(w * 0.17, 8.0, 90.0)), foot + Vector2(0, clampf(w * 0.055, 3.0, 30.0)), 0)
	_put(parent, d, tex, box, foot, i)

static func _put(parent: Node, d: Dictionary, tex: Texture2D, box: Vector2, foot: Vector2, i: int) -> void:
	var r := _pic(parent)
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
	if MOVES[mv] in ["rise", "fall"]:   # rolls on for ever
		r.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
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
	move_all(bits)

static func move_all(box: Node) -> void:
	for r in box.get_children():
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
const STAND := {2: [[0.25, 0.63], [0.765, 0.54]], 3: [[0.17, 0.5], [0.49, 0.5], [0.8, 0.52]]}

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
		(p as PersonPortrait).stand(-1.0 if i == n - 1 else 1.0, folk.modulate)   # everybody looks at you, you at them
