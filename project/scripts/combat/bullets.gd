class_name BulletSystem
extends Node2D
## Batched bullets: struct-of-arrays storage, swap-remove, MultiMesh rendering.
## Every attack is a bullet: projectiles, melee arcs (short life, pierce all), delayed area
## strikes (delay + telegraph), mines (delay + burst). Target: 2,000+ live bullets at 60 fps.

const MAX := 6000
const SHAPES := 14  # Arts.Shape: ORB, CRESCENT, NEEDLE, SWORD, SPEAR, SABER, FIST, PALM, CLAW, SHARD, BOLT, LEAF, ROCK, DROP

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
var _trail_mm := {}                 # "flame"/"spark"/"mist" additive, "mist_mix"/"leaf_mix" normal blend
var _sid := 0
var _sprite_mm := {}                # painted sprite name -> MultiMeshInstance2D (created on first use)
var _sprite_aspect := {}            # name -> width / height
var _sprite_count := {}
## render size per shape = (length, width) × radius, and a minimum length
const SHAPE_SIZE := [[2.6, 2.6, 0.0], [1.6, 3.0, 0.0], [6.0, 2.2, 40.0], [7.0, 1.35, 70.0], [9.0, 1.4, 90.0],
	[5.0, 1.9, 0.0], [3.2, 2.6, 0.0], [3.4, 2.8, 0.0], [3.4, 2.3, 0.0], [4.2, 1.4, 0.0], [6.0, 1.9, 0.0],
	[3.4, 1.7, 0.0], [2.4, 2.1, 0.0], [3.6, 1.8, 0.0]]

## M1b.2c: hostile warning circles are darker and element-coloured so a telegraphed strike reads on pale wash.
const WARN_COL := {
	"lightning": Color(0.35, 0.15, 0.55),
	"poison": Color(0.15, 0.35, 0.12),
	"earth": Color(0.35, 0.22, 0.1),
	"fire": Color(0.5, 0.08, 0.06),
	"blood": Color(0.5, 0.08, 0.06),
	"water": Color(0.08, 0.2, 0.45),
	"ice": Color(0.08, 0.2, 0.45),
	"metal": Color(0.2, 0.2, 0.25),
	"none": Color(0.2, 0.2, 0.25),
}

## Warning colour for a hostile strike of element `el`: the dark palette entry, or the passed colour darkened 60%.
static func warn_color(el: String, c: Color) -> Color:
	if WARN_COL.has(el):
		var w: Color = WARN_COL[el]
		return w
	return c.darkened(0.6)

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

func _mmi(tex: Texture2D, shader_path: String, z: int) -> MultiMeshInstance2D:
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
	mmi.texture = tex
	var mat := ShaderMaterial.new()
	mat.shader = load(shader_path)
	mmi.material = mat
	mmi.z_index = z
	add_child(mmi)
	return mmi

func setup_render() -> void:
	var fxp := "res://art/fx/%s.png"
	_textures = [_tex_orb(), _tex_crescent(), _tex_needle()]
	for n in ["sword", "spear", "saber", "fist", "palm", "claw", "shard", "bolt", "leaf", "rock", "drop"]:
		_textures.append(load(fxp % n))
	# trails first (drawn under the projectiles)
	# the battleground is pale paper: additive glow would wash everything to white, so trails blend normally
	_trail_mm["flame"] = _mmi(load(fxp % "trail_flame"), "res://shaders/trail_mix.gdshader", 0)
	_trail_mm["spark"] = _mmi(load(fxp % "trail_spark"), "res://shaders/trail_mix.gdshader", 0)
	_trail_mm["mist"] = _mmi(load(fxp % "trail_mist"), "res://shaders/trail_mix.gdshader", 0)
	_trail_mm["mist_mix"] = _mmi(load(fxp % "trail_mist"), "res://shaders/trail_mix.gdshader", 0)
	_trail_mm["leaf_mix"] = _mmi(load(fxp % "leaf"), "res://shaders/trail_mix.gdshader", 0)
	for t in 2:
		var row: Array = []
		for sh in SHAPES:
			# player/ally projectiles: additive glow; enemy projectiles: white core + dark outline (readability)
			# both teams: coloured body, white-hot core, dark outline (readable on pale ground)
			row.append(_mmi(_textures[sh], "res://shaders/bullet.gdshader", 2 if t == 1 else 1))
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
	_sid += 1
	m["sid"] = _sid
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
			elif delay[i] <= 0.0 and not world.headless and meta[i].get("telegraph", false):   # a blow from above lands
				Sound.play("lightning" if meta[i].get("bolt", false) else "explosion", -3.0)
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
		if m.has("sprite"):
			m["age"] = float(m.get("age", 0.0)) + dt   # visual only (emerge fade)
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
		if vel[i].length_squared() > 40000.0 and not m.get("telegraph", false):
			var pidx: int = world.prop_at(pos[i] + Vector2(0, 62), radius[i] * 0.4)
			if pidx >= 0:
				world.on_prop_block(i, pidx)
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

func _sprite_mmi(name: String, z: int) -> MultiMeshInstance2D:
	var key := "%s@%d" % [name, z]
	if not _sprite_mm.has(key):
		var tex: Texture2D = load("res://art/fx/gen/%s.png" % name)
		_sprite_aspect[name] = float(tex.get_width()) / float(tex.get_height())
		_sprite_mm[key] = _mmi(tex, "res://shaders/sprite_fx.gdshader", z)
		_sprite_mm[key].texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # the painted techniques are far larger than on screen (DESIGN/62)
	return _sprite_mm[key]

func _put_sprite(name: String, z: int, xf: Transform2D, c: Color) -> void:
	var mmi := _sprite_mmi(name, z)
	var key := "%s@%d" % [name, z]
	var n: int = _sprite_count.get(key, 0)
	if n >= MAX:
		return
	xf.y = -xf.y   # a QuadMesh has its top at +y, the screen at -y: without this every painting flies upside down
	mmi.multimesh.set_instance_transform_2d(n, xf)
	mmi.multimesh.set_instance_color(n, c)
	_sprite_count[key] = n + 1

func _update_render() -> void:
	_sprite_count.clear()
	var counts := []
	for t in 2:
		var row := []
		row.resize(SHAPES)
		row.fill(0)
		counts.append(row)
	var tc := {"flame": 0, "spark": 0, "mist": 0, "mist_mix": 0, "leaf_mix": 0}
	var now := Time.get_ticks_msec() / 1000.0
	for i in count:
		var held := delay[i] > 0.0
		var m: Dictionary = meta[i]
		if held and not m.get("show", false):
			continue
		if not held and m.get("telegraph", false):
			continue   # area strikes are drawn as impact rings by the FX layer
		var t := 0 if team[i] == 0 else 1
		var sh := int(shape[i])
		var r := radius[i]
		var sz: Array = SHAPE_SIZE[sh]
		var size := Vector2(maxf(r * sz[0], sz[2]), r * sz[1])
		var v := vel[i]
		var ang: float = v.angle() if v.length_squared() > 1.0 else m.get("angle", 0.0)
		var c := col[i]
		if t == 0:
			c.a = 0.92
		if held:
			c.a *= 0.55   # summoned weapons hang in the air before they fly
		var spr: String = m.get("sprite", "")
		if spr != "":
			# painted projectile: weapon/spell sprite, with the element streak painted behind it
			_sprite_mmi(spr, 2 if t == 1 else 1)
			var asp: float = _sprite_aspect[spr]
			var ln: float = maxf(r * float(m.get("len", 6.0)), 40.0)
			var dirv := Vector2.RIGHT.rotated(ang)
			var aura: String = m.get("aura", "")
			if aura != "" and not held:
				_sprite_mmi(aura, 0)
				var aasp: float = _sprite_aspect[aura]
				var al := ln * 1.5
				_put_sprite(aura, 0, Transform2D(ang, Vector2(al, al / aasp * (-1.0 if dirv.x < 0.0 else 1.0)), 0.0, pos[i] - dirv * al * 0.3), Color(1, 1, 1, 0.85))
			# the tip (sprite's right end) sits at the hit point, the rest trails behind it
			var ctr: Vector2 = pos[i] - dirv * maxf(ln * 0.5 - r, 0.0)
			# keep the painting's "up" up when flying leftward (hands, tassels), never upside-down;
			# thin needles get a minimum thickness so they stay visible
			var flip_y := -1.0 if dirv.x < 0.0 else 1.0
			# fade in over the first stretch of flight: the painted weapon emerges from the caster
			var age: float = float(m.get("age", 0.0))
			c.a *= clampf(age / 0.07, 0.15, 1.0)
			var th := maxf(ln / asp, r)
			_put_sprite(spr, 2 if t == 1 else 1, Transform2D(ang, Vector2(ln, th * flip_y), 0.0, ctr), Color(1, 1, 1, c.a))
			continue
		var mmi: MultiMeshInstance2D = _mm[t][sh]
		var n: int = counts[t][sh]
		mmi.multimesh.set_instance_transform_2d(n, Transform2D(ang, size, 0.0, pos[i]))
		mmi.multimesh.set_instance_color(n, c)
		counts[t][sh] = n + 1
		# element trail: puffs streaming behind the projectile (flaming swords, sparking bolts…)
		var tr: String = m.get("trail", "")
		if tr == "" or held or v.length_squared() < 10000.0 or not Arts.TRAILS.has(tr):
			continue
		var spec: Array = Arts.TRAILS[tr]
		var key: String = spec[0] if spec[1] else spec[0] + "_mix"
		if not _trail_mm.has(key):
			key = "mist_mix"
		var tmm: MultiMeshInstance2D = _trail_mm[key]
		var back := -v.normalized()
		var sid: int = m.get("sid", i)
		var base_col: Color = spec[2]
		var puffs := 4 if tr == "fire" else 3
		if tc[key] + puffs + 1 >= MAX or tc["flame"] + 1 >= MAX:
			continue
		for k in puffs:
			var kk := float(k + 1)
			var jit := Vector2(sin(sid * 12.9 + now * 23.0 + kk * 3.1), cos(sid * 7.3 + now * 19.0 + kk * 1.7)) * r * 0.35
			var pp := pos[i] + back * (size.x * 0.3 + kk * r * 1.1) + jit
			var ps := r * (1.7 - kk * 0.3) * (1.0 + 0.15 * sin(now * 30.0 + sid + kk))
			var cc := base_col
			cc.a = (0.6 - kk * 0.13)
			var nn: int = tc[key]
			tmm.multimesh.set_instance_transform_2d(nn, Transform2D(ang + PI if tr == "fire" else ang + kk, Vector2(ps * (1.6 if tr == "fire" else 1.0), ps), 0.0, pp))
			tmm.multimesh.set_instance_color(nn, cc)
			tc[key] = nn + 1
		if tr == "fire":
			# flame aura wrapping the projectile itself
			var nn2: int = tc["flame"]
			_trail_mm["flame"].multimesh.set_instance_transform_2d(nn2, Transform2D(ang + PI, Vector2(size.x * 0.75, maxf(size.y * 1.15, r * 1.3)), 0.0, pos[i] + back * size.x * 0.12))
			_trail_mm["flame"].multimesh.set_instance_color(nn2, Color(1.0, 0.45, 0.1, 0.42))
			tc["flame"] = nn2 + 1
	for t in 2:
		for sh in SHAPES:
			_mm[t][sh].multimesh.visible_instance_count = counts[t][sh]
	for k in tc:
		_trail_mm[k].multimesh.visible_instance_count = tc[k]
	for key in _sprite_mm:
		_sprite_mm[key].multimesh.visible_instance_count = _sprite_count.get(key, 0)

func _draw() -> void:
	# ground telegraphs for delayed strikes (few at a time, so plain draw calls are fine)
	for i in count:
		if delay[i] > 0.0 and meta[i].get("telegraph", false):
			var c := col[i]
			var k: float = clampf(1.0 - delay[i] / maxf(0.01, meta[i].get("delay0", 1.0)), 0.0, 1.0)
			var w: Color = meta[i].get("warn_col", Color(0, 0, 0, 0))
			if w.a > 0.0:
				# M1b.2c: hostile strike: dark element-coloured disc, opaque rim, fill grows as the strike nears
				draw_circle(pos[i], radius[i], Color(w, lerpf(0.15, 0.45, k)))
				draw_arc(pos[i], radius[i], 0, TAU, 40, Color(w.darkened(0.25), 1.0), 3.0)
				draw_arc(pos[i], radius[i] * k, 0, TAU, 40, Color(w.lightened(0.2), 0.7), 2.0)
			else:
				draw_circle(pos[i], radius[i], Color(c, 0.12 + 0.18 * k))
				draw_arc(pos[i], radius[i], 0, TAU, 40, Color(c, 0.7), 3.0)
				draw_arc(pos[i], radius[i] * k, 0, TAU, 40, Color(c, 0.5), 2.0)

# ------------------------------------------------------------------ procedural textures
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
