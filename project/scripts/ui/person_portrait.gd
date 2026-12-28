class_name PersonPortrait
extends Control
## A portrait built from kit parts (DESIGN/22, L1.4), with a face that lives (DESIGN/33): moods, blinking, small glances.
## close = head only, for lists. Everything lies on `stage` in the pixels of the 624x912 portrait; stage is fitted to the frame.

const SHADER := preload("res://shaders/kit_portrait.gdshader")
const FACE := preload("res://shaders/face_part.gdshader")
const FULL := Rect2(0, 0, 624, 912)
const CLOSE := Rect2(52, 0, 520, 780)   # head and collar: the clothes tell who somebody is
const PART := {"skin": 0, "white": 1, "iris": 2, "lash": 3, "brow": 4, "mouth": 5}
const SHOULDER := 0.2   # how far a shoulder runs on beside the frame, in frame widths
const STANDING := preload("res://shaders/standing.gdshader")
const PALE := Vector3(0.9, 0.93, 1.0)

static var still := false   # GameSettings: no blinking, no glances

var cover := false      # true = fill the whole frame (the hero's frames), false = show the whole picture
var stage: Control
var mood := "calm"
var _view := FULL
var _parts := {}        # part -> [materials]
var _mouths := []       # the closed mouths, one for each face that is mixed in: [TextureRect, how opaque]
var _extra := {}        # part of the kit -> [TextureRect, wanted]
var _gender := "female"
var _now := {}          # the numbers of the face as it is
var _to := {}
var _open := ""         # the open mouth that shows
var _gape := 0.0        # how far it is open
var _blink := 3.0
var _shut := 0.0
var _glance := Vector2.ZERO
var _look_t := 2.0
var _t := 0.0
var _lip := ""
var _turn := 0.0        # the eyes follow the head of somebody who stands in a scene

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage = Control.new()
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.size = FULL.size
	add_child(stage)
	resized.connect(_fit)
	_blink = randf_range(1.0, 5.0)

func show_person(p: Dictionary, age: float, lifespan: float, robe_col: Array = [], close := false) -> void:
	show_layers(PersonLook.portrait(p, age, lifespan, robe_col), close)

## The hero in the robe of sect and rank.
func show_hero(c: Cultivator, close := false) -> void:
	show_look(c.person(), c.age_years(), c.lifespan(), c.sect, c.rank, close)

## Somebody's look in the robe of a sect and rank.
func show_look(p: Dictionary, age: float, lifespan: float, sect := "", rank := "none", close := false) -> void:
	cover = true
	show_layers(Looks.layers(p, age, lifespan, sect, rank), close)

func _fit() -> void:
	var k := size / _view.size
	var s := maxf(k.x, k.y) if cover else minf(k.x, k.y)
	stage.scale = Vector2(s, s)
	stage.position = (size - _view.size * s) / 2.0 - _view.position * s

func _layer(tex: Texture2D, r: Rect2) -> TextureRect:
	var n := TextureRect.new()
	n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode = TextureRect.STRETCH_SCALE
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # large parts stay smooth in a small frame (DESIGN/62)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.texture = tex
	n.position = r.position
	n.size = r.size
	stage.add_child(n)
	return n

## Everything of the head is a little narrower than it is painted.
static func _slim(r: TextureRect) -> void:
	r.pivot_offset.x = PersonLook.HEAD_AXIS - r.position.x
	r.scale.x = PersonLook.SLIM

static func _rect(a: Array) -> Rect2:
	return Rect2(a[0], a[1], a[2], a[3])

func show_layers(layers: Array, close := false) -> void:
	for c in stage.get_children():
		stage.remove_child(c)
		c.queue_free()
	_parts.clear()
	_mouths.clear()
	_extra.clear()
	_open = ""
	_gape = 0.0
	_view = FULL if not close else Rect2(PersonLook.HEAD) if cover else CLOSE
	var last := -1
	var front: Texture2D = null   # the hair over the forehead
	for i in layers.size():
		if layers[i].has("part"):
			last = i
		elif String(layers[i].tex).contains("/hair_") and last >= 0:
			front = load(layers[i].tex)
	for i in layers.size():
		var l: Dictionary = layers[i]
		var r := _layer(load(l.tex), _rect(l.rect) if l.has("rect") else FULL)
		r.set_meta("tex", l.tex)
		if not String(l.tex).contains("/robe_"):
			_slim(r)
		var m := ShaderMaterial.new()
		r.material = m
		r.modulate.a = l.get("a", 1.0)
		var col := Vector3(l.col[0], l.col[1], l.col[2]) if l.col is Array else Vector3(l.col.r, l.col.g, l.col.b)
		if l.has("part"):
			_face_part(r, m, l, col)
			if l.has("jaw"):
				m.set_shader_parameter("jaw", l.jaw)
			if l.part == "skin" and front != null:
				m.set_shader_parameter("shade_tex", front)
				m.set_shader_parameter("shade", 1.0)
			if i == last:
				_kit(l.face[0], col)
		else:
			m.shader = SHADER
			m.set_shader_parameter("mode", {"mul": 0, "hair": 1, "robe": 2}[l.mode])
		m.set_shader_parameter("col", col)
	_now = Mood.numbers(mood)
	_to = _now.duplicate()
	_apply_mood(true)
	_fit()

func _face_part(r: TextureRect, m: ShaderMaterial, l: Dictionary, _col: Vector3) -> void:
	var d := PersonLook.face_data(l.face[0], l.face[1])
	_gender = l.face[0]
	_lip = d.get("lip", "")
	m.shader = FACE
	m.set_shader_parameter("part", PART[l.part])
	m.set_shader_parameter("rect", Vector4(l.rect[0], l.rect[1], l.rect[2], l.rect[3]))
	if l.part in ["white", "iris", "lash"]:
		var both := [PackedVector4Array(), PackedVector4Array()]
		for e in 2:
			var eye: Dictionary = d.eyes[e]
			for i in 16:
				both[e].append(Vector4(lerpf(eye.x[0], eye.x[1], i / 15.0), eye.top[i], eye.bot[i], 0.0))
		m.set_shader_parameter("lids_l", both[0])
		m.set_shader_parameter("lids_r", both[1])
	if not _parts.has(l.part):
		_parts[l.part] = []
	_parts[l.part].append(m)
	if l.part == "mouth":
		m.set_meta("smile", float(d.get("smile", 0.0)))
		_mouths.append([r, r.modulate.a])

## The parts no painted face has (open mouths, tears ...): made when a mood first needs them, right over the face.
var _kit_at := 0
func _kit(_g: String, _skin: Vector3) -> void:
	_kit_at = stage.get_child_count()

func _kit_part(n: String) -> TextureRect:
	if not _extra.has(n):
		var rects: Dictionary = PersonLook.face_data(_gender, "_x")
		var r := _layer(load(PersonLook.ART % [_gender, "x/" + n]), _rect(rects[n]))
		_slim(r)
		stage.move_child(r, _kit_at)
		_kit_at += 1
		r.modulate.a = 0.0
		if n.begins_with("mouth_"):
			var m := ShaderMaterial.new()
			m.shader = FACE
			m.set_shader_parameter("part", 6)
			m.set_shader_parameter("rect", Vector4(rects[n][0], rects[n][1], rects[n][2], rects[n][3]))
			if n.ends_with("_lip"):
				var c := Color.html(_lip)
				m.set_shader_parameter("col", Vector3(c.r, c.g, c.b))
			r.material = m
		_extra[n] = [r, 0.0]
	return _extra[n][0]

## Let the face show a mood. `quick` = at once, without the change being seen.
func feel(m: String, quick := false) -> void:
	if not Mood.KEYS.has(m):
		m = "calm"
	if m == mood and not quick:
		return
	mood = m
	_apply_mood(quick)

## Several moods one after another, `beat` seconds each (somebody who tells you things); the last one stays.
func feel_all(list: Array, beat := 2.4) -> void:
	if list.is_empty():
		return
	feel(list[0], true)
	if list.size() == 1 or still:
		return
	var tw := create_tween()
	for m in list.slice(1):
		tw.tween_interval(beat)
		tw.tween_callback(feel.bind(m))

func _apply_mood(quick: bool) -> void:
	if _parts.is_empty():
		return
	_to = Mood.numbers(mood)
	for n in _extra:
		_extra[n][1] = 0.0
	var ex := Mood.extras(mood)
	for n in ex:
		_kit_part(n)
		_extra[n][1] = float(ex[n])
	var o := Mood.open_mouth(mood)
	if o != "":
		_kit_part("mouth_" + o)
		_extra["mouth_" + o][1] = 1.0
		if _lip != "":
			_kit_part("mouth_%s_lip" % o)
			_extra["mouth_%s_lip" % o][1] = 1.0
	if quick:
		_now = _to.duplicate()
		_step(1000.0)
	else:
		if _shut <= 0.0 and not still:
			_shut = 0.16   # people blink when their feeling changes
	set_process(true)

func _process(dt: float) -> void:
	if not is_visible_in_tree() or _parts.is_empty():
		return
	_step(minf(dt, 0.1))

func _step(dt: float) -> void:
	_t += dt
	var k := 1.0 - exp(-dt * 9.0)
	var moving := false
	for n in _to:
		if absf(_now[n] - _to[n]) > 0.002:
			_now[n] = lerpf(_now[n], _to[n], k)
			moving = true
	for n in _extra:
		var r: TextureRect = _extra[n][0]
		if absf(r.modulate.a - _extra[n][1]) > 0.004:
			r.modulate.a = lerpf(r.modulate.a, _extra[n][1], 1.0 - exp(-dt * (16.0 if n.begins_with("mouth_") else 5.0)))
			r.visible = r.modulate.a > 0.01
			moving = true
	var gape := 0.0
	for n in _extra:
		if n.begins_with("mouth_") and not n.ends_with("_lip"):
			gape = maxf(gape, _extra[n][0].modulate.a)
	for m in _mouths:
		(m[0] as TextureRect).modulate.a = float(m[1]) * clampf(1.0 - gape * 1.6, 0.0, 1.0)
	var shut := 0.0
	if not still:
		_blink -= dt
		if _blink <= 0.0:
			_shut = 0.16
			_blink = randf_range(2.2, 6.0)
			if randf() < 0.15:
				_blink = 0.35
		if _shut > 0.0:
			_shut -= dt
			shut = sin(clampf(_shut / 0.16, 0.0, 1.0) * PI)
			moving = true
		_look_t -= dt
		if _look_t <= 0.0:
			_look_t = randf_range(1.2, 4.0)
			_glance = Vector2(randf_range(-2.5, 2.5), randf_range(-1.0, 1.0)) if randf() < 0.6 else Vector2.ZERO
			moving = true
	if moving or dt > 100.0:
		_paint(shut, gape)

func _paint(shut: float, gape: float) -> void:
	var lid := maxf(float(_now.lid), 0.0) + (1.0 - maxf(float(_now.lid), 0.0)) * shut if shut > 0.0 else float(_now.lid)
	var pale := Vector3.ONE.lerp(PALE, float(_now.pale))
	for p in _parts:
		for m: ShaderMaterial in _parts[p]:
			m.set_shader_parameter("pale", pale)
			match p:
				"white", "iris", "lash":
					m.set_shader_parameter("lid", Vector2(lid, lid))
					m.set_shader_parameter("low", Vector2(_now.low, _now.low))
					if p == "iris":
						m.set_shader_parameter("gaze", Vector2(_now.gx + _turn, _now.gy) + _glance)
						m.set_shader_parameter("iris_size", _now.iris)
						m.set_shader_parameter("glow", _now.glow)
				"brow":
					m.set_shader_parameter("brow_l", Vector4(_now.la, _now.li, _now.ld, _now.lb))
					m.set_shader_parameter("brow_r", Vector4(_now.ra, -_now.ri, _now.rd, _now.rb))
				"mouth":
					var own: float = m.get_meta("smile") * float(_now.over)   # a face that smiles by nature must stop smiling first
					m.set_shader_parameter("mouth", Vector4(_now.ul - own, _now.ur - own, _now.wide, 0.0))
	for n in _extra:
		if n.begins_with("mouth_"):
			var a: float = (_extra[n][0] as TextureRect).modulate.a
			((_extra[n][0] as TextureRect).material as ShaderMaterial).set_shader_parameter("mouth", Vector4(0.0, 0.0, -0.4 * (1.0 - a), 0.0))

## The files of the layers that are shown, back to front (for tests).
func files() -> Array:
	return stage.get_children().filter(func(r): return r.has_meta("tex")).map(func(r): return String(r.get_meta("tex")))

## Somebody in a scene, turned to one side (1 right, -1 left) and lit from there; `glow` = colour of the place's light.
func stand(side: float, glow: Color) -> void:
	var g := stage.get_parent() as CanvasGroup
	if g == null:
		g = CanvasGroup.new()
		g.fit_margin = 48.0
		g.clear_margin = 48.0
		var m := ShaderMaterial.new()
		m.shader = STANDING
		g.material = m
		remove_child(stage)
		add_child(g)
		g.add_child(stage)
	_turn = 3.0 * side
	var mat := g.material as ShaderMaterial
	mat.set_shader_parameter("side", side)
	mat.set_shader_parameter("glow", Vector3(glow.r, glow.g, glow.b))
	mat.set_shader_parameter("origin", stage.position)
	mat.set_shader_parameter("size", stage.scale.x)
	if not _parts.is_empty():
		_paint(0.0, 0.0)

## For somebody who stands free in a scene: the robe goes on past both sides of the frame, as a round shoulder.
func widen() -> void:
	clip_contents = false
	for r in stage.get_children():
		if not String(r.get_meta("tex", "")).contains("/robe_"):
			continue
		for s in [-1.0, 1.0]:
			var w := _layer(r.texture, Rect2(624.0 if s > 0.0 else -624.0 * SHOULDER, 0.0, 624.0 * SHOULDER, 912.0))
			w.material = r.material.duplicate()
			w.material.set_shader_parameter("side", s)
			stage.move_child(w, r.get_index() + 1)
			if r.get_index() < _kit_at:
				_kit_at += 1

## A dark frame with the portrait inside.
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
