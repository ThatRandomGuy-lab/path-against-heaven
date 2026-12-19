class_name BulletSystem
extends Node2D
## Batched bullets: struct-of-arrays storage, swap-remove, MultiMesh rendering.
## Every attack is a bullet: projectiles, melee arcs (short life, pierce all), delayed area
## strikes (delay + telegraph), mines (delay + burst). Target: 2,000+ live bullets at 60 fps.

const MAX := 6000
const SHAPES := 4   # Arts.Shape: ORB, CRESCENT, NEEDLE, SWORD

var world   # CombatWorld (untyped: avoids a cyclic class reference)
var count := 0
var pos := PackedVector2Array()
var vel := PackedVector2Array()
var life := PackedFloat32Array()
var radius := PackedFloat32Array()
var dmg := PackedFloat32Array()
var delay := PackedFloat32Array()
var turn := PackedFloat32Array()
var pierce := PackedInt32Array()
var team := PackedByteArray()
var shape := PackedByteArray()
var col := PackedColorArray()
var meta: Array = []                 # Dictionary per bullet: fx, owner, hit{}, burst, target...

var _mm: Array = []                  # [team][shape] -> MultiMeshInstance2D
var _textures: Array = []

func _init() -> void:
	for arr in [pos, vel]:
		arr.resize(MAX)
	for arr in [life, radius, dmg, delay, turn]:
		arr.resize(MAX)
	pierce.resize(MAX)
	team.resize(MAX)
	shape.resize(MAX)
	col.resize(MAX)
	meta.resize(MAX)

func setup_render() -> void:
	_textures = [_tex_orb(), _tex_crescent(), _tex_needle(), _tex_sword()]
	for t in 2:
		var row: Array = []
		for s in SHAPES:
			var mmi := MultiMeshInstance2D.new()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_2D
			mm.use_colors = true
			var q := QuadMesh.new()
			q.size = Vector2(1, 1)
			mm.mesh = q
			mm.instance_count = MAX
			mm.visible_instance_count = 0
			mmi.multimesh = mm
			mmi.texture = _textures[s]
			var mat := ShaderMaterial.new()
			# player bullets: additive and lighter; enemy bullets: white core + dark outline (readability)
			mat.shader = load("res://shaders/bullet_add.gdshader" if t == 0 else "res://shaders/bullet.gdshader")
			mmi.material = mat
			mmi.z_index = 2 if t == 1 else 1
			add_child(mmi)
			row.append(mmi)
		_mm.append(row)

func spawn(p: Vector2, v: Vector2, r: float, d: float, tm: int, shp: int, c: Color, lf: float,
		prc := 1, m := {}, dl := 0.0, trn := 0.0) -> int:
	if count >= MAX:
		return -1
	var i := count
	pos[i] = p; vel[i] = v; radius[i] = r; dmg[i] = d; team[i] = tm; shape[i] = shp
	col[i] = c; life[i] = lf; pierce[i] = prc; delay[i] = dl; turn[i] = trn
	if not m.has("hit"):
		m["hit"] = {}
	meta[i] = m
	count += 1
	return i

func _remove(i: int) -> void:
	var last := count - 1
	if i != last:
		pos[i] = pos[last]; vel[i] = vel[last]; life[i] = life[last]; radius[i] = radius[last]
		dmg[i] = dmg[last]; delay[i] = delay[last]; turn[i] = turn[last]; pierce[i] = pierce[last]
		team[i] = team[last]; shape[i] = shape[last]; col[i] = col[last]; meta[i] = meta[last]
	meta[last] = null
	count -= 1

var _pending_clear := -1

func clear_team(tm: int) -> void:
	_pending_clear = tm   # applied after the step loop (never mid-iteration)

func _apply_clear(tm: int) -> void:
	var i := count - 1
	while i >= 0:
		if team[i] == tm:
			_remove(i)
		i -= 1

func step(dt: float) -> void:
	var bounds: Rect2 = world.bounds.grow(300)
	var i := count - 1
	while i >= 0:
		if delay[i] > 0.0:
			delay[i] -= dt
			if delay[i] <= 0.0 and meta[i].has("burst"):
				var b: Dictionary = meta[i].burst
				world.pattern_ring(pos[i], b.n, b.speed, team[i], b.col, b.dmg, b.get("radius", 14.0), meta[i].get("owner"), b.get("offset", 0.0))
				_remove(i)
			i -= 1
			continue
		if meta[i] == null:
			i -= 1
			continue
		life[i] -= dt
		if life[i] <= 0.0:
			_remove(i)
			i -= 1
			continue
		if turn[i] != 0.0:
			vel[i] = vel[i].rotated(turn[i] * dt)
		var m: Dictionary = meta[i]
		if m.has("fx") and m.fx.has("homing"):
			var tgt = world.nearest_target(pos[i], team[i], 700.0)
			if tgt:
				var spd := vel[i].length()
				vel[i] = vel[i].lerp((tgt.hit_center() - pos[i]).normalized() * spd, clampf(dt * 3.5, 0, 1))
		pos[i] += vel[i] * dt
		if not bounds.has_point(pos[i]):
			_remove(i)
			i -= 1
			continue
		# collisions
		var removed := false
		var targets: Array = world.targets_for(team[i])
		var p := pos[i]
		var r := radius[i]
		for a in targets:
			if m.hit.has(a):
				continue
			var hr: float = r + a.radius
			if p.distance_squared_to(a.hit_center()) <= hr * hr:
				m.hit[a] = true
				world.bullet_hit(i, a)
				if pierce[i] > 0:
					pierce[i] -= 1
					if pierce[i] == 0:
						_remove(i)
						removed = true
						break
		i -= 1
	if _pending_clear >= 0:
		_apply_clear(_pending_clear)
		_pending_clear = -1
	if not world.headless:
		queue_redraw()
		_update_render()

func _update_render() -> void:
	var counts := [[0, 0, 0, 0], [0, 0, 0, 0]]
	for i in count:
		var held := delay[i] > 0.0
		if held and not meta[i].get("show", false):
			continue
		if not held and meta[i].get("telegraph", false):
			continue   # area strikes are drawn as impact rings by the FX layer
		var t := 0 if team[i] == 0 else 1
		var s := int(shape[i])
		var mmi: MultiMeshInstance2D = _mm[t][s]
		var n: int = counts[t][s]
		var r := radius[i]
		var size := Vector2(r * 2.6, r * 2.6)
		if s == Arts.Shape.NEEDLE:
			size = Vector2(maxf(r * 6.0, 40.0), r * 2.2)
		elif s == Arts.Shape.SWORD:
			size = Vector2(maxf(r * 7.0, 70.0), maxf(r * 1.6, 16.0))
		elif s == Arts.Shape.CRESCENT:
			size = Vector2(r * 1.6, r * 3.0)
		var ang: float = vel[i].angle() if vel[i].length_squared() > 1.0 else meta[i].get("angle", 0.0)
		mmi.multimesh.set_instance_transform_2d(n, Transform2D(ang, size, 0.0, pos[i]))
		var c := col[i]
		if t == 0:
			c.a = 0.7
		if held:
			c.a *= 0.55   # summoned weapons hang in the air before they fly
		mmi.multimesh.set_instance_color(n, c)
		counts[t][s] = n + 1
	for t in 2:
		for s in SHAPES:
			_mm[t][s].multimesh.visible_instance_count = counts[t][s]

func _draw() -> void:
	# ground telegraphs for delayed strikes (few at a time, so plain draw calls are fine)
	for i in count:
		if delay[i] > 0.0 and meta[i].get("telegraph", false):
			var c := col[i]
			var k: float = clampf(1.0 - delay[i] / maxf(0.01, meta[i].get("delay0", 1.0)), 0.0, 1.0)
			draw_circle(pos[i], radius[i], Color(c, 0.12 + 0.18 * k))
			draw_arc(pos[i], radius[i], 0, TAU, 40, Color(c, 0.7), 3.0)
			draw_arc(pos[i], radius[i] * k, 0, TAU, 40, Color(c, 0.5), 2.0)

# ------------------------------------------------------------------ procedural textures
func _tex_sword() -> ImageTexture:
	# a jian pointing +x: tapered blade, crossguard, short hilt. R = bright core, G = dark outline.
	var im := Image.create(128, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 128:
			var fy := absf(y - 11.5)
			var a := 0.0
			var core := 0.0
			var rim := 0.0
			if x >= 30 and x < 126:                     # blade
				var half := lerpf(4.2, 0.6, pow((x - 30) / 96.0, 1.6))
				if fy <= half + 1.0:
					a = 1.0
					core = clampf(1.0 - fy / maxf(half, 0.6), 0, 1)
					rim = 1.0 if fy > half else 0.0
			elif x >= 24 and x < 30:                    # crossguard
				if fy <= 9.0: a = 1.0; rim = 0.5
			elif x >= 4 and x < 24:                     # hilt
				if fy <= 2.5: a = 1.0; rim = 0.7
			im.set_pixel(x, y, Color(core, rim, 0, a))
	return ImageTexture.create_from_image(im)

func _tex_orb() -> ImageTexture:
	var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 32.0
			var core := clampf((0.42 - d) / 0.2, 0, 1)
			var ring := clampf(1.0 - absf(d - 0.66) / 0.07, 0, 1)
			var a := 1.0 if d < 0.66 else clampf(1.0 - (d - 0.66) / 0.3, 0, 1) * 0.6
			im.set_pixel(x, y, Color(core, ring, 0, a))
	return ImageTexture.create_from_image(im)

func _tex_crescent() -> ImageTexture:
	var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var p := Vector2(x - 20.0, y - 31.5)        # arc bulging toward +x
			var d := absf(p.length() - 26.0) / 7.0
			var fade := clampf(p.x / 26.0 + 0.4, 0, 1)
			var a := clampf(1.0 - d, 0, 1) * fade
			var core := clampf(1.0 - d * 2.2, 0, 1) * fade
			im.set_pixel(x, y, Color(core, clampf(d - 0.6, 0, 0.4) * fade, 0, a))
	return ImageTexture.create_from_image(im)

func _tex_needle() -> ImageTexture:
	var im := Image.create(64, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 64:
			var p := Vector2((x - 31.5) / 32.0, (y - 7.5) / 8.0)
			var e := p.x * p.x + p.y * p.y
			var a := clampf((1.0 - e) * 1.5, 0, 1) * clampf((x + 4) / 64.0 * 1.4, 0, 1)
			var core := clampf(1.0 - absf(p.y) * 2.2, 0, 1) * a
			im.set_pixel(x, y, Color(core, 0, 0, a))
	return ImageTexture.create_from_image(im)
