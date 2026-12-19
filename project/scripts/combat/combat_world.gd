class_name CombatWorld
extends Node2D
## Top-down combat world (combat v2). Modes: "map" (Baishou hunting ground), "arena" (event duel),
## "stress" (bullet benchmark). step(dt) advances everything deterministically from a seed, so the
## same code runs real-time play, auto-resolve and headless bots.

signal finished(result: String)
signal message(text: String, col: Color)

var rng := RandomNumberGenerator.new()
var mode := "map"
var headless := false
var bounds := Rect2(0, 0, 4200, 2800)
var arena_center := Vector2.ZERO
var arena_radius := 0.0
var entities: Node2D
var bullets: BulletSystem
var fx_layer: Node2D
var camera: Camera2D
var player: Actor
var player_brain: Brain2D
var player_auto := false
var actors: Array[Actor] = []
var brains := {}                 # Actor -> Brain2D
var props: Array = []            # {pos, r, solid}
var loot: Array = []             # {pos, art, t}
var emitters: Array = []
var fx: Array = []
var running := true
var result := ""
var elapsed := 0.0
var boss: Actor
var _hostile_cache := {}
var _frame := 0

const ENEMIES := {
	"wolf":       {"name": "Spirit Wolf", "rig": "wolf", "scale": 0.15, "kind": "beast", "hp": 70.0, "speed": 300.0, "radius": 34.0, "techs": ["bite", "pounce"], "range": 70.0, "dodge": 0.0, "level": 1.0},
	"wolf_alpha": {"name": "Wolf Alpha", "rig": "wolf", "scale": 0.20, "kind": "beast", "hp": 170.0, "speed": 320.0, "radius": 44.0, "techs": ["howl", "pounce", "bite"], "range": 80.0, "dodge": 0.0, "level": 1.2},
	"rogue":      {"name": "Rogue Disciple", "rig": "m_base", "scale": 0.17, "kind": "human", "hp": 170.0, "speed": 290.0, "radius": 28.0, "element": "fire", "form": "sword", "techs": ["fan3"], "range": 360.0, "dodge": 0.35, "level": 1.0, "tint": Color(1.0, 0.72, 0.62)},
	"caster":     {"name": "Tide Adept", "rig": "m_base", "scale": 0.17, "kind": "human", "hp": 150.0, "speed": 270.0, "radius": 28.0, "element": "water", "form": "spell", "techs": ["mines", "ring8"], "range": 480.0, "dodge": 0.45, "level": 1.3, "tint": Color(0.7, 0.85, 1.1)},
	"elder":      {"name": "Rogue Elder (Core Formation)", "rig": "m_base", "scale": 0.25, "kind": "boss", "hp": 1500.0, "speed": 230.0, "radius": 40.0, "element": "blood", "form": "palm", "techs": ["slam", "ring12", "fan7"], "range": 420.0, "dodge": 0.0, "level": 3.0, "tint": Color(0.75, 0.45, 0.8)},
	"rival":      {"name": "Rival Disciple", "rig": "m_base", "scale": 0.17, "kind": "human", "hp": 420.0, "speed": 330.0, "radius": 28.0, "element": "lightning", "form": "finger", "techs": ["fan", "spike"], "range": 420.0, "dodge": 0.6, "level": 1.0, "tint": Color(0.85, 0.85, 1.15), "swords": 1},
}

# ------------------------------------------------------------------ setup
func setup(p_mode: String, opts: Dictionary = {}) -> void:
	mode = p_mode
	headless = opts.get("headless", false)
	rng.seed = int(opts.get("seed", 1))
	entities = Node2D.new()
	entities.y_sort_enabled = true
	entities.z_index = 0
	add_child(entities)
	bullets = BulletSystem.new()
	bullets.world = self
	bullets.z_index = 20
	add_child(bullets)
	if not headless:
		bullets.setup_render()
		fx_layer = FxLayer.new()
		fx_layer.world = self
		fx_layer.z_index = 30
		add_child(fx_layer)
		camera = Camera2D.new()
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 6.0
		add_child(camera)
	match mode:
		"map": _build_map(opts)
		"arena": _build_arena(opts)
		"stress": _build_stress(opts)
	if camera:
		camera.limit_left = int(bounds.position.x)
		camera.limit_top = int(bounds.position.y)
		camera.limit_right = int(bounds.end.x)
		camera.limit_bottom = int(bounds.end.y)
		camera.position = player.position
		camera.reset_smoothing()

func _make_player(pos: Vector2, opts: Dictionary) -> void:
	player = Actor.new()
	player.fname = "You"
	player.position = pos
	entities.add_child(player)
	player.setup(self, "m_base", 0.17, 0)
	player.radius = 26.0
	player.max_hp = 420.0; player.hp = 420.0
	player.element = opts.get("element", "fire")
	var art := {"form": opts.get("form", "sword"), "grade": "mortal", "affixes": opts.get("affixes", []), "mastery": 5}
	art["name"] = Arts.manual_name(art.form, art.grade, player.element)
	player.manuals = [art]
	player.loadouts = [
		{"basic": art, "ult": "thunder", "move": "cloud_step", "slots": ["fan", "sword_rain", "qi_barrier", "spike"], "auto": {}},
		{"basic": art, "ult": "sword_storm", "move": "blink", "slots": ["frost_ring", "fan", "heal", "spike"], "auto": {}},
		{"basic": art, "ult": "thunder", "move": "cloud_step", "slots": ["qi_barrier", "heal", "frost_ring", "sword_rain"], "auto": {}},
	]
	player.set_sword_count(3)
	player.rebuild_basic()
	actors.append(player)
	player_brain = Brain2D.new(player, "balanced", rng.randi())
	player_brain.gambits = Brain2D.default_gambits()

func spawn_enemy(type: String, pos: Vector2, pack := -1) -> Actor:
	var d: Dictionary = ENEMIES[type]
	var a := Actor.new()
	a.fname = d.name
	a.position = pos
	entities.add_child(a)
	a.setup(self, d.rig, d.scale, 1)
	a.home = pos
	a.kind = d.kind
	a.radius = d.radius
	a.max_hp = d.hp; a.hp = d.hp
	a.speed = d.speed
	a.level = d.level
	a.power = d.level
	a.enemy_techs = d.techs.duplicate()
	a.set_meta("type", type)
	a.set_meta("pack", pack)
	if d.has("tint"):
		a.rig.tint = d.tint
	if d.has("form"):
		a.element = d.element
		a.loadouts = [{"basic": {"form": d.form, "affixes": [], "mastery": 5}, "auto": {}}]
		a.rebuild_basic()
		a.basic_spec.interval *= 1.6      # enemies attack slower than the player
	if d.get("swords", 0) > 0:
		a.set_sword_count(d.swords)
	actors.append(a)
	var b := Brain2D.new(a, "aggressive" if a.kind == "beast" else "balanced", rng.randi())
	b.pref_range = d.range
	b.dodge_chance = d.dodge
	b.is_enemy = true
	brains[a] = b
	return a

func _build_map(opts: Dictionary) -> void:
	bounds = Rect2(0, 0, 4200, 2800)
	if not headless:
		_make_ground()
	_make_player(Vector2(500, 1500), opts)
	# simple, readable layout: sparse tree ring at the edges, a few clusters, a few rocks + flat stone patches,
	# den + shrine as landmarks; fight zones kept clear
	var clear_zones := [Vector2(500, 1500), Vector2(1600, 1080), Vector2(2450, 1650), Vector2(2900, 1180), Vector2(3600, 800)]
	var x := 120.0
	while x < 4200.0:
		for yy in [rng.randf_range(80, 220), rng.randf_range(2620, 2760)]:
			add_prop(_tree(), Vector2(x + rng.randf_range(-60, 60), yy))
		x += rng.randf_range(300, 420)
	var y := 350.0
	while y < 2500.0:
		for xx in [rng.randf_range(60, 180), rng.randf_range(4020, 4140)]:
			add_prop(_tree(), Vector2(xx, y + rng.randf_range(-60, 60)))
		y += rng.randf_range(320, 440)
	for c in [Vector2(900, 700), Vector2(2200, 600), Vector2(1900, 2250), Vector2(3300, 2150)]:
		for k in rng.randi_range(2, 3):
			add_prop(_tree(), c + Vector2(rng.randf_range(-170, 170), rng.randf_range(-90, 90)))
	var placed := 0
	while placed < 7:
		var p := Vector2(rng.randf_range(400, 3800), rng.randf_range(400, 2400))
		if _near_path(p, 120) or clear_zones.any(func(z): return z.distance_to(p) < 380):
			continue
		add_prop("rock1" if placed % 2 == 0 else "rock2", p)
		placed += 1
	for p in [Vector2(1150, 1250), Vector2(2050, 1150), Vector2(2650, 1850), Vector2(3350, 1350)]:
		add_prop("patch1" if rng.randf() < 0.5 else "patch2", p)
	add_prop("den", Vector2(1650, 880))
	add_prop("shrine", Vector2(3600, 600))
	# packs
	for p in [Vector2(1500, 1000), Vector2(1700, 1150), Vector2(1450, 1200)]:
		spawn_enemy("wolf", p, 0)
	spawn_enemy("wolf_alpha", Vector2(1750, 950), 0)
	spawn_enemy("rogue", Vector2(2400, 1700), 1)
	spawn_enemy("wolf", Vector2(2500, 1600), 1)
	spawn_enemy("caster", Vector2(2900, 1100), 2)
	spawn_enemy("wolf", Vector2(2800, 1250), 2)
	spawn_enemy("wolf", Vector2(3000, 1250), 2)
	boss = spawn_enemy("elder", Vector2(3600, 800), 3)
	brains[boss].leash = 900.0

func _build_arena(opts: Dictionary) -> void:
	bounds = Rect2(0, 0, 2400, 1500)
	arena_center = Vector2(1200, 760)
	arena_radius = 640.0
	if not headless:
		_make_ground()
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		var kind := _tree() if i % 3 != 0 else ("rock1" if i % 2 == 0 else "rock2")
		add_prop(kind, arena_center + Vector2(cos(a) * 900, sin(a) * 640))
	_make_player(arena_center + Vector2(-400, 0), opts)
	var r := spawn_enemy("rival", arena_center + Vector2(400, 0), 0)
	r.loadouts = [{"basic": {"form": "finger", "affixes": ["proj1"], "mastery": 5}, "ult": "", "move": "cloud_step", "slots": [], "auto": {}}]
	r.rebuild_basic()
	r.basic_spec.interval *= 1.4
	brains[r].aggro_all()

func _build_stress(opts: Dictionary) -> void:
	bounds = Rect2(0, 0, 2400, 1500)
	arena_center = Vector2(1200, 750)
	arena_radius = 700.0
	if not headless:
		_make_ground()
	_make_player(arena_center + Vector2(0, 450), opts)
	player.max_hp = 1e9; player.hp = 1e9
	boss = spawn_enemy("elder", arena_center, 0)
	boss.max_hp = 1e9; boss.hp = 1e9
	brains[boss].stress = true
	brains[boss].aggro_all()

func _tree() -> String:
	return ["tree_broad", "tree_gnarl1", "tree_gnarl2", "tree_pine"][rng.randi_range(0, 3)]

func _near_path(p: Vector2, d: float) -> bool:
	for i in PATH.size() - 1:
		if Geometry2D.get_closest_point_to_segment(p, PATH[i], PATH[i + 1]).distance_to(p) < d:
			return true
	return false

const PATH := [Vector2(300, 1550), Vector2(900, 1450), Vector2(1500, 1350), Vector2(2100, 1500), Vector2(2700, 1450), Vector2(3200, 1100), Vector2(3550, 850)]

func _make_ground() -> void:
	var rect := ColorRect.new()
	rect.size = bounds.size
	rect.position = bounds.position
	rect.z_index = -50
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/ground.gdshader")
	mat.set_shader_parameter("moss", load("res://art/ground/baishou_moss.jpg"))
	mat.set_shader_parameter("dirt_tex", load("res://art/ground/baishou_dirt.jpg"))
	mat.set_shader_parameter("map_size", bounds.size)
	for k in [["noise_big", 0.004], ["noise_small", 0.03]]:
		var nt := NoiseTexture2D.new()
		nt.seamless = true
		nt.width = 256; nt.height = 256
		var n := FastNoiseLite.new()
		n.seed = rng.randi()
		n.frequency = k[1] * 8.0
		nt.noise = n
		mat.set_shader_parameter(k[0], nt)
	# path mask painted at 1/8 resolution
	var w := int(bounds.size.x / 8)
	var h := int(bounds.size.y / 8)
	var im := Image.create(w, h, false, Image.FORMAT_L8)
	var pts: Array = PATH if mode == "map" else []
	if mode != "map":
		# arena: a dirt circle in the middle
		for y in h:
			for x in w:
				var d := (Vector2(x, y) * 8 - arena_center).length() / arena_radius
				im.set_pixel(x, y, Color(clampf(1.2 - d, 0, 1), 0, 0))
	for i in pts.size() - 1:
		var a: Vector2 = pts[i] / 8.0
		var b: Vector2 = pts[i + 1] / 8.0
		var steps := int(a.distance_to(b))
		for s in steps:
			var c := a.lerp(b, float(s) / steps)
			for oy in range(-14, 15):
				for ox in range(-14, 15):
					var q := Vector2i(int(c.x) + ox, int(c.y) + oy)
					if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h:
						var v := clampf(1.0 - Vector2(ox, oy).length() / 14.0, 0, 1)
						if v > im.get_pixel(q.x, q.y).r:
							im.set_pixel(q.x, q.y, Color(v, 0, 0))
	mat.set_shader_parameter("path_mask", ImageTexture.create_from_image(im))
	rect.material = mat
	add_child(rect)

func add_prop(name: String, pos: Vector2) -> void:
	var meta: Dictionary = _prop_meta().get(name, {})
	props.append({"pos": pos, "r": meta.get("radius", 30.0), "solid": meta.get("solid", true), "name": name})
	if headless:
		return
	var s := Sprite2D.new()
	s.texture = load("res://art/props/baishou/%s.png" % name)
	s.centered = false
	s.offset = -Vector2(meta.size[0] / 2.0, meta.size[1])
	s.position = pos
	if name.begins_with("tree") or name.begins_with("rock"):
		s.scale = Vector2.ONE * rng.randf_range(0.85, 1.1)
		s.flip_h = rng.randf() < 0.5
	if meta.get("decal", false):
		s.offset = -Vector2(meta.size[0] / 2.0, meta.size[1] / 2.0)
		s.z_index = -20
		add_child(s)
	else:
		entities.add_child(s)

var _pm := {}
func _prop_meta() -> Dictionary:
	if _pm.is_empty():
		_pm = JSON.parse_string(FileAccess.get_file_as_string("res://art/props/baishou/props.json"))
	return _pm

# ------------------------------------------------------------------ loop
func _physics_process(delta: float) -> void:
	if running and not headless:
		_read_input()
		step(delta)

func step(dt: float) -> void:
	if not running:
		return
	elapsed += dt
	_frame += 1
	_hostile_cache.clear()
	if player_auto:
		player_brain.think(dt)
	else:
		_autocast()
	for a in brains:
		brains[a].think(dt)
	for a in actors:
		a.step(dt)
	_step_emitters(dt)
	bullets.step(dt)
	_step_loot(dt)
	_step_fx(dt)
	if camera:
		var lead := (get_global_mouse_position() - player.position).limit_length(300.0) * 0.25 if not player_auto else Vector2.ZERO
		camera.position = player.position + lead + Vector2(0, -60)
	_check_end()

func simulate(seconds: float, dt := 1.0 / 60.0) -> String:
	var t := 0.0
	while running and t < seconds:
		step(dt)
		t += dt
	if running:
		_finish("timeout")
	return result

func _check_end() -> void:
	if not player.alive():
		_finish("defeat")
		return
	if mode == "stress":
		return
	for a in actors:
		if a.team != 0 and a.alive():
			return
	_finish("victory")

func _finish(r: String) -> void:
	if running:
		running = false
		result = r
		finished.emit(r)

# ------------------------------------------------------------------ player input (manual)
func _read_input() -> void:
	if Input.is_action_just_pressed("auto_toggle"):
		player_auto = not player_auto
		add_text(player.hit_center() + Vector2(0, -120), "Auto-battle ON" if player_auto else "Manual", Color(1, 0.9, 0.5), 24)
	if player_auto:
		return
	var p := player
	p.move = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	p.aim = get_global_mouse_position()
	p.want_basic = Input.is_action_pressed("basic")
	p.want_ult = Input.is_action_just_pressed("ultimate")
	p.want_move_art = Input.is_action_just_pressed("move_art")
	p.want_swords = Input.is_action_just_pressed("swords")
	p.want_swap = Input.is_action_just_pressed("swap")
	p.want_slot = -1
	for i in 4:
		if Input.is_action_just_pressed("slot%d" % (i + 1)):
			p.want_slot = i

func _autocast() -> void:
	# per-skill Auto toggles (all OFF by default); fires when ready and a target is in range
	var p := player
	if p.busy() or p.want_slot >= 0 or p.want_ult:
		return
	var t = nearest_target(p.position, 0, 900.0)
	if t == null:
		return
	var keys := ["ult"] + ["slot1", "slot2", "slot3", "slot4"]
	for k in keys:
		if not p.auto_on(k):
			continue
		var id: String = p.loadout().ult if k == "ult" else p.slot_id(int(k.substr(4)) - 1)
		var d := Arts.tech(id)
		if not p.tech_ready(id) or not player_brain.sensible(id, d, p.position.distance_to(t.position), t):
			continue
		p.aim = t.hit_center()
		if k == "ult":
			p.want_ult = true
		else:
			p.want_slot = int(k.substr(4)) - 1
		return

func auto_resolve() -> String:
	player_auto = true
	var was := headless
	headless = true
	var r := simulate(300.0)
	headless = was
	return r

# ------------------------------------------------------------------ queries
func hostile_actors(team: int) -> Array:
	if _hostile_cache.has(team):
		return _hostile_cache[team]
	var out: Array = []
	for a in actors:
		if a.team != team and a.alive():
			out.append(a)
	_hostile_cache[team] = out
	return out

func targets_for(bullet_team: int) -> Array:
	return hostile_actors(bullet_team)

func nearest_target(from: Vector2, team: int, maxd := INF):
	var best = null
	var bd := maxd * maxd
	for a in hostile_actors(team):
		var d := from.distance_squared_to(a.position)
		if d < bd:
			bd = d
			best = a
	return best

func clamp_to_walkable(p: Vector2, r: float) -> Vector2:
	p.x = clampf(p.x, bounds.position.x + r, bounds.end.x - r)
	p.y = clampf(p.y, bounds.position.y + r + 40.0, bounds.end.y - r)
	if arena_radius > 0.0:
		var d := p - arena_center
		var e := Vector2(d.x, d.y * 1.45)          # elliptical arena (3/4 view)
		if e.length() > arena_radius - r:
			e = e.normalized() * (arena_radius - r)
			p = arena_center + Vector2(e.x, e.y / 1.45)
	for pr in props:
		if not pr.solid:
			continue
		var d2: Vector2 = p - pr.pos
		var min_d: float = pr.r + r
		if d2.length_squared() < min_d * min_d and d2.length_squared() > 0.01:
			p = pr.pos + d2.normalized() * min_d
	return p

# ------------------------------------------------------------------ attacks
func _col(team: int, c: Color) -> Color:
	return c if team == 0 else c.lerp(Color(1, 1, 1), 0.15)

func fire_basic(a: Actor, aim: Vector2) -> void:
	var s: Dictionary = a.basic_spec
	var origin := a.hit_center()
	var dir := (aim - origin).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(a.facing, 0)
	var n: int = int(s.count)
	var spread := deg_to_rad(float(s.spread))
	var knock: float = s.knock
	if int(s.get("combo_knock", 0)) > 0 and a.basic_hits % int(s.combo_knock) == 0:
		knock *= 4.0
	for i in n:
		var ang := 0.0 if n == 1 else -spread / 2.0 + spread * i / (n - 1)
		var d := dir.rotated(ang)
		var m := {"fx": s.fx, "owner": a, "knock": knock, "angle": d.angle()}
		bullets.spawn(origin + d * (float(s.offset) + 10.0), d * float(s.speed), float(s.radius), float(s.dmg) * _buff(a),
			a.team, int(s.shape), _col(a.team, s.col), float(s.life), int(s.pierce), m)

func _buff(a: Actor) -> float:
	return 1.3 if a.buff_t > 0.0 else 1.0

func shoot(a: Actor, from: Vector2, dir: Vector2, speed: float, r: float, dmg: float, shp: int, c: Color, lf: float,
		prc := 1, fx := {}, knock := 50.0, dl := 0.0, trn := 0.0) -> void:
	bullets.spawn(from, dir * speed, r, dmg * _buff(a), a.team, shp, _col(a.team, c), lf, prc,
		{"fx": fx, "owner": a, "knock": knock, "angle": dir.angle()}, dl, trn)

func strike(a: Actor, at: Vector2, r: float, dmg: float, c: Color, dl: float, fx := {}, knock := 120.0) -> void:
	# delayed area strike with a ground telegraph
	bullets.spawn(at, Vector2.ZERO, r, dmg * _buff(a), a.team, Arts.Shape.ORB, _col(a.team, c), dl + 0.14, -1,
		{"fx": fx, "owner": a, "knock": knock, "telegraph": true, "delay0": dl, "bolt": true}, dl)

func pattern_ring(at: Vector2, n: int, speed: float, team: int, c: Color, dmg: float, r := 14.0, owner = null, offset := 0.0) -> void:
	for i in n:
		var d := Vector2.RIGHT.rotated(offset + TAU * i / n)
		bullets.spawn(at, d * speed, r, dmg, team, Arts.Shape.ORB, _col(team, c), 4.0, 1, {"fx": {}, "owner": owner, "knock": 40.0})

func _fan(a: Actor, dir: Vector2, n: int, spread_deg: float, speed: float, r: float, dmg: float, shp: int, c: Color, lf: float, fx := {}, prc := 1) -> void:
	var spread := deg_to_rad(spread_deg)
	for i in n:
		var ang := 0.0 if n == 1 else -spread / 2.0 + spread * i / (n - 1)
		shoot(a, a.hit_center(), dir.rotated(ang), speed, r, dmg, shp, c, lf, prc, fx)

func cast_tech(a: Actor, id: String, aim: Vector2) -> void:
	var o := a.hit_center()
	var dir := (aim - o).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(a.facing, 0)
	var ec: Color = Arts.ELEMENTS[a.element].col
	var efx: Dictionary = a.basic_spec.get("fx", {})
	var L := a.level
	match id:
		# ---- player ----
		"thunder":
			var pts := [aim] + [aim + Vector2(120, 0), aim + Vector2(-120, 0), aim + Vector2(0, 85), aim + Vector2(0, -85)]
			for i in pts.size():
				strike(a, pts[i], 95.0, 42.0 * a.power, Color(0.8, 0.85, 1.0), 0.35 + i * 0.09, {"stun": 0.4, "chain": 1}, 220.0)
		"sword_storm":
			emitters.append({"owner": a, "type": "storm", "t": 0.0, "dur": 1.8, "rate": 0.045, "acc": 0.0, "aim": aim})
		"fan":
			_fan(a, dir, 7, 60.0, 900.0, 22.0, 11.0 * a.power, Arts.Shape.CRESCENT, ec, 0.6, efx)
		"sword_rain":
			for i in 10:
				var p := aim + Vector2(rng.randf_range(-150, 150), rng.randf_range(-100, 100))
				strike(a, p, 40.0, 16.0 * a.power, ec, 0.25 + i * 0.05, efx, 80.0)
		"frost_ring":
			for i in 16:
				shoot(a, o, Vector2.RIGHT.rotated(TAU * i / 16.0), 420.0, 18.0, 8.0 * a.power, Arts.Shape.ORB, Color(0.7, 0.95, 1.0), 0.6, 1, {"chill": 2, "slow": 1.5})
		"spike":
			shoot(a, o, dir, 650.0, 20.0, 15.0 * a.power, Arts.Shape.ORB, Color(0.85, 0.6, 1.0), 2.0, 1, {"stun": 1.0, "homing": 1.0}, 0.0)
		"qi_barrier":
			a.shield = 90.0
			a.shield_t = 6.0
		"heal":
			a.heal_left = 70.0
		# ---- beasts ----
		"bite":
			shoot(a, o + dir * 40.0, dir, 200.0, 55.0, 12.0 * L, Arts.Shape.CRESCENT, Color(1, 0.9, 0.85), 0.12, -1, {}, 120.0)
		"pounce":
			a.vel = dir * 1150.0
			a.iframes = 0.0
			shoot(a, o, dir, 1150.0, 48.0, 16.0 * L, Arts.Shape.ORB, Color(1, 1, 1, 0.0), 0.3, 1, {}, 200.0)
		"howl":
			a.buff_t = 6.0
			pattern_ring(o, 6, 260.0, a.team, Color(0.8, 0.9, 1.0), 6.0 * L, 16.0, a)
			for b in actors:
				if b.team == a.team and b.alive() and b.position.distance_to(a.position) < 600.0:
					b.buff_t = 6.0
					if brains.has(b): brains[b].aggro_all()
		# ---- cultivators ----
		"fan3":
			_fan(a, dir, 3, 30.0, 520.0, 20.0, 10.0 * L, Arts.Shape.CRESCENT, ec, 1.3, efx)
		"ring8":
			pattern_ring(o, 8, 300.0, a.team, ec, 9.0 * L, 16.0, a, rng.randf() * TAU)
		"mines":
			for i in 4:
				var p := aim + Vector2.RIGHT.rotated(TAU * i / 4.0 + 0.4) * 170.0
				bullets.spawn(p, Vector2.ZERO, 26.0, 0.0, a.team, Arts.Shape.ORB, ec, 1.2, 1,
					{"owner": a, "telegraph": true, "delay0": 1.0, "burst": {"n": 6, "speed": 260.0, "col": ec, "dmg": 8.0 * L}}, 1.0)
		# ---- boss ----
		"fan7":
			_fan(a, dir, 7, 70.0, 380.0, 16.0, 12.0, Arts.Shape.ORB, ec, 3.5, {"lifesteal": 0.0})
		"ring12":
			pattern_ring(o, 12, 300.0, a.team, ec, 12.0, 16.0, a, rng.randf() * TAU)
		"ring16":
			pattern_ring(o, 16, 340.0, a.team, Color(1, 0.3, 0.45), 11.0, 15.0, a, a.clock * 0.7)
		"spiral":
			emitters.append({"owner": a, "type": "spiral", "t": 0.0, "dur": 3.2, "rate": 0.08, "acc": 0.0,
				"angle": rng.randf() * TAU, "arms": 3 if a.hp < a.max_hp * 0.5 else 2})
		"slam":
			strike(a, aim, 150.0, 35.0, Color(0.9, 0.2, 0.35), 0.85, {}, 300.0)

func launch_sword(a: Actor, s: Dictionary, aim: Vector2) -> void:
	s.out = 1.2
	var origin := a.hit_center() + Vector2(cos(s.angle), sin(s.angle) * 0.45) * 70.0
	var dir := (aim - origin).normalized()
	shoot(a, origin, dir, 1500.0, 16.0, 16.0 * a.power, Arts.Shape.NEEDLE, Color(0.75, 0.95, 1.0), 0.7, 2, a.basic_spec.get("fx", {}), 80.0)

func _step_emitters(dt: float) -> void:
	var keep: Array = []
	for e in emitters:
		var a: Actor = e.owner
		if not is_instance_valid(a) or not a.alive():
			continue
		e.t += dt
		e.acc += dt
		while e.acc >= e.rate:
			e.acc -= e.rate
			match e.type:
				"spiral":
					e.angle += 0.32
					for k in e.arms:
						var d := Vector2.RIGHT.rotated(e.angle + TAU * k / e.arms)
						shoot(a, a.hit_center(), d, 280.0, 14.0, 10.0, Arts.Shape.ORB, Color(0.95, 0.15, 0.3), 5.0, 1, {}, 40.0)
				"storm":
					var start := a.hit_center() + Vector2(rng.randf_range(-160, 160), rng.randf_range(-140, 40))
					var tgt: Vector2 = e.aim + Vector2(rng.randf_range(-90, 90), rng.randf_range(-60, 60))
					var t = nearest_target(e.aim, a.team, 250.0)
					if t: tgt = t.hit_center()
					shoot(a, start, (tgt - start).normalized(), 1300.0, 14.0, 9.0 * a.power, Arts.Shape.NEEDLE, Color(0.8, 0.95, 1.0), 0.8, 1, {"homing": 1.0}, 30.0)
		if e.t < e.dur:
			keep.append(e)
	emitters = keep

## Bullet i of the bullet system hit actor t: damage, element/affix effects, chains, splits.
func bullet_hit(i: int, t: Actor) -> void:
	var m: Dictionary = bullets.meta[i]
	var fx: Dictionary = m.get("fx", {})
	var src = m.get("owner")
	var p: Vector2 = bullets.pos[i]
	var v: Vector2 = bullets.vel[i]
	var from := p - (v.normalized() * 40.0 if v.length_squared() > 1.0 else (t.position - p).normalized() * 40.0)
	var dealt := t.take_hit(bullets.dmg[i], from, m.get("knock", 50.0), fx, src)
	if dealt <= 0.0:
		return
	if src and is_instance_valid(src) and src is Actor:
		src.stats.dealt += dealt
		if fx.has("lifesteal") and fx.lifesteal > 0.0: src.hp = minf(src.max_hp, src.hp + dealt * fx.lifesteal)
		if fx.has("heal_on_hit"): src.hp = minf(src.max_hp, src.hp + fx.heal_on_hit)
		if fx.has("qi_refund"): src.qi = minf(src.max_qi, src.qi + fx.qi_refund)
	if not headless:
		self.fx.append({"type": "spark", "pos": p, "t": 0.0, "life": 0.15, "col": bullets.col[i]})
	if m.get("child", false):
		return
	var team: int = bullets.team[i]
	if fx.has("explode"):
		bullets.spawn(p, Vector2.ZERO, fx.explode, bullets.dmg[i] * 0.6, team, Arts.Shape.ORB, bullets.col[i], 0.12, -1,
			{"fx": {"burn": fx.get("burn", 0.0)}, "owner": src, "child": true, "hit": {t: true}})
	if int(fx.get("chain", 0)) > 0:
		var hit := {t: true}
		var cur := t
		for c in int(fx.chain):
			var nxt = _nearest_other(cur.position, team, hit, 320.0)
			if nxt == null:
				break
			hit[nxt] = true
			var cfx := fx.duplicate()
			cfx.erase("chain")
			nxt.take_hit(bullets.dmg[i] * 0.6, cur.position, 30.0, cfx, src)
			if not headless:
				self.fx.append({"type": "arc", "a": cur.hit_center(), "b": nxt.hit_center(), "t": 0.0, "life": 0.15})
			cur = nxt
	if int(fx.get("split", 0)) > 0:
		for k in int(fx.split):
			var d := Vector2.RIGHT.rotated(TAU * k / fx.split + v.angle())
			bullets.spawn(p + d * 30.0, d * 600.0, bullets.radius[i] * 0.6, bullets.dmg[i] * 0.4, team, bullets.shape[i], bullets.col[i], 0.35, 1,
				{"fx": {}, "owner": src, "child": true, "hit": {t: true}, "knock": 20.0})
	if int(fx.get("bounce", 0)) > 0:
		var nb = _nearest_other(t.position, team, {t: true}, 450.0)
		if nb:
			var d2: Vector2 = (nb.hit_center() - t.hit_center()).normalized()
			var cfx2 := fx.duplicate()
			cfx2.bounce = int(fx.bounce) - 1
			bullets.spawn(t.hit_center() + d2 * (t.radius + 10.0), d2 * maxf(600.0, v.length()), bullets.radius[i], bullets.dmg[i] * 0.8, team,
				bullets.shape[i], bullets.col[i], 0.6, 1, {"fx": cfx2, "owner": src, "hit": {t: true}, "knock": 30.0})

func _nearest_other(from: Vector2, team: int, exclude: Dictionary, maxd: float):
	var best = null
	var bd := maxd * maxd
	for a in hostile_actors(team):
		if exclude.has(a):
			continue
		var d := from.distance_squared_to(a.position)
		if d < bd:
			bd = d
			best = a
	return best

func on_death(a: Actor) -> void:
	if a.team == 0:
		return
	# pack aggro + loot (free collection: manuals with rolled affixes)
	var type: String = a.get_meta("type", "")
	var chance: float = {"wolf": 0.3, "wolf_alpha": 1.0, "rogue": 1.0, "caster": 1.0, "elder": 1.0, "rival": 1.0}.get(type, 0.3)
	if rng.randf() < chance:
		var grade: String = {"wolf": "mortal", "wolf_alpha": "spirit", "rogue": "spirit", "caster": "earth", "elder": "heaven", "rival": "earth"}.get(type, "mortal")
		var forms := ["sword", "saber", "spear", "fist", "palm", "finger"]
		var art := {"form": forms[rng.randi_range(0, forms.size() - 1)], "grade": grade, "affixes": Affixes.roll(grade, rng), "mastery": 5}
		art["name"] = Arts.manual_name(art.form, grade, player.element)
		loot.append({"pos": a.position + Vector2(rng.randf_range(-30, 30), rng.randf_range(-20, 20)), "art": art, "t": 0.0})
	if type == "elder" or type == "rival":
		bullets.clear_team(1)
		emitters.clear()

func _step_loot(dt: float) -> void:
	var keep: Array = []
	for l in loot:
		l.t += dt
		if l.pos.distance_to(player.position) < 60.0 and player.alive():
			player.manuals.append(l.art)
			var txt := "Obtained: %s\n%s" % [l.art.name, Affixes.describe(l.art.affixes, l.art.mastery)]
			message.emit(txt, Affixes.GRADE_COL[l.art.grade])
			add_text(player.hit_center() + Vector2(0, -120), l.art.name, Affixes.GRADE_COL[l.art.grade], 22)
		else:
			keep.append(l)
	loot = keep

# ------------------------------------------------------------------ fx
func add_text(pos: Vector2, text: String, col: Color, size := 22) -> void:
	if headless:
		return
	fx.append({"type": "text", "pos": pos, "text": text, "col": col, "t": 0.0, "life": 0.8, "size": size})

func add_afterimage(a: Actor) -> void:
	if headless:
		return
	fx.append({"type": "after", "pos": a.position, "t": 0.0, "life": 0.25, "h": a.body_h, "r": a.radius})

func _step_fx(dt: float) -> void:
	if headless:
		fx.clear()
		return
	var keep: Array = []
	for e in fx:
		e.t += dt
		if e.type == "text":
			e.pos.y -= 60.0 * dt
		if e.t < e.life:
			keep.append(e)
	fx = keep
	fx_layer.queue_redraw()


class FxLayer extends Node2D:
	var world

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		var w = world
		# loot
		for l in w.loot:
			var c: Color = Affixes.GRADE_COL[l.art.grade]
			var bob := sin(l.t * 3.0) * 6.0
			draw_circle(l.pos + Vector2(0, -20 + bob), 22.0, Color(c, 0.25))
			draw_rect(Rect2(l.pos + Vector2(-12, -34 + bob), Vector2(24, 28)), Color(0.9, 0.85, 0.7))
			draw_rect(Rect2(l.pos + Vector2(-12, -34 + bob), Vector2(24, 28)), c, false, 3.0)
		# lightning flash on bolt strikes (bullets with "bolt" meta that are active)
		var b: BulletSystem = w.bullets
		for i in b.count:
			if b.delay[i] <= 0.0 and b.meta[i].get("bolt", false):
				var x: float = b.pos[i].x
				var top: float = b.pos[i].y - 520.0
				var pts := PackedVector2Array()
				var r2 := RandomNumberGenerator.new()
				r2.seed = int(b.pos[i].x * 7.0 + b.pos[i].y)
				var y := top
				while y < b.pos[i].y:
					pts.append(Vector2(x + r2.randf_range(-22, 22), y))
					y += 70.0
				pts.append(b.pos[i])
				draw_polyline(pts, Color(b.col[i], 0.9), 8.0)
				draw_polyline(pts, Color(1, 1, 1), 3.0)
				draw_circle(b.pos[i], b.radius[i], Color(b.col[i], 0.35))
		for e in w.fx:
			var a: float = 1.0 - e.t / e.life
			match e.type:
				"text":
					draw_string(font, e.pos - Vector2(200, 0), e.text, HORIZONTAL_ALIGNMENT_CENTER, 400, e.size, Color(e.col, a))
				"spark":
					draw_circle(e.pos, 10.0 + 26.0 * (1.0 - a), Color(e.col, 0.5 * a))
				"arc":
					draw_line(e.a, e.b, Color(0.8, 0.8, 1.0, a), 4.0)
				"after":
					draw_set_transform(e.pos, 0, Vector2(1, 1))
					draw_rect(Rect2(-e.r, -e.h, e.r * 2, e.h), Color(0.6, 0.85, 1.0, 0.22 * a))
					draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
