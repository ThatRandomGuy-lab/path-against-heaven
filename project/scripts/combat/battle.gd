class_name Battle
extends Node2D
## Side-view arena. step(dt) advances the whole fight deterministically (seeded RNG), so the
## same code runs real-time play, instant auto-resolve and headless bot tests.

signal finished(result: String)

var rng := RandomNumberGenerator.new()
var player: Fighter
var player_brain: FighterBrain
var fighters: Array[Fighter] = []
var brains := {}                 # Fighter -> FighterBrain (enemies)
var projectiles: Array = []      # dicts, see Fighter._fire
var fx: Array = []               # floating texts, afterimages, flashes
var player_auto := false
var running := true
var result := ""
var elapsed := 0.0
var headless := false            # no input / no visuals (auto-resolve, bots)
var _next_id := 1
var fx_layer: Node2D

func setup(mode: String, seed_val: int = 1, p_headless := false) -> void:
	headless = p_headless
	rng.seed = seed_val
	seed(seed_val)
	if not headless:
		var bg := Sprite2D.new()
		bg.texture = load("res://art/bg/arena_qingxu_gate.jpg")
		bg.centered = false
		bg.z_index = -100
		add_child(bg)
		var ground := Polygon2D.new()
		ground.polygon = PackedVector2Array([Vector2(0, 900), Vector2(1920, 900), Vector2(1920, 1080), Vector2(0, 1080)])
		ground.color = Color(0.08, 0.07, 0.06, 0.85)
		ground.z_index = -90
		add_child(ground)
	player = _make("Player", "m_base", 0.32, 0, 1, 420.0)
	player.loadouts = Techniques.PLAYER_LOADOUTS.duplicate(true)
	player.sword_count = 3
	player.swords.clear()
	for i in 3:
		player.swords.append({"angle": TAU * i / 3.0, "cooldown": 0.6 + i * 0.5, "out": 0.0})
	player_brain = FighterBrain.new(player, "balanced", seed_val + 11)
	player_brain.gambits = FighterBrain.default_gambits()
	if mode in ["rival", "both"]:
		var r := _make("Rival Disciple", "m_base", 0.32, 1, -1, 1400.0)
		r.max_hp = 520.0; r.hp = 520.0
		r.loadouts = [["fan", "cloud_step", "spike", "swords", "fire_palm", "qi_shield"]]
		r.swords = [{"angle": 0.0, "cooldown": 1.0, "out": 0.0}]
		r.power = 1.0
		r.rig.tint = Color(1.0, 0.7, 0.62)   # rival tint (prototype recolour)
		var b := FighterBrain.new(r, "balanced", seed_val + 23)
		b.priority = [0, 4, 2, 1, 3, 5]
		brains[r] = b
	if mode in ["wolf", "both"]:
		var w := _make("Spirit Wolf", "wolf", 0.30, 1, -1, 1650.0 if mode == "both" else 1400.0)
		w.max_hp = 760.0; w.hp = 760.0
		w.max_qi = 0.0; w.qi = 0.0; w.qi_regen = 0.0
		w.hurt_size = Vector2(300, 190)
		w.speed = 520.0
		w.attack_range = 190.0
		w.combo_dmg = [24.0, 24.0, 24.0]
		w.can_fly = false
		w.loadouts = [["pounce", "howl"]]
		var bw := FighterBrain.new(w, "aggressive", seed_val + 37)
		bw.priority = [1, 0]
		brains[w] = bw
	if mode == "both":
		# two-on-one: each foe is weaker so the duel stays winnable
		for e in enemies():
			e.max_hp *= 0.6
			e.hp = e.max_hp
			e.power *= 0.75
	if not headless:
		fx_layer = FxLayer.new()
		fx_layer.battle = self
		fx_layer.z_index = 50
		add_child(fx_layer)

func _make(n: String, rig_name: String, sc: float, team: int, face: int, x: float) -> Fighter:
	var f := Fighter.new()
	f.fname = n
	add_child(f)
	f.setup(self, rig_name, sc, team, face)
	f.position.x = x
	f.z_index = 10 + fighters.size() * 20
	fighters.append(f)
	return f

func enemies() -> Array[Fighter]:
	var out: Array[Fighter] = []
	for f in fighters:
		if f.team != 0:
			out.append(f)
	return out

func nearest_enemy(me: Fighter) -> Fighter:
	var best: Fighter = null
	var bd := INF
	for f in fighters:
		if f.team != me.team and f.alive():
			var d := absf(f.position.x - me.position.x)
			if d < bd:
				bd = d
				best = f
	return best

# ---------------------------------------------------------------- loop
func _physics_process(delta: float) -> void:
	if running and not headless:
		_read_player_input()
		step(delta)

func step(dt: float) -> void:
	if not running:
		return
	elapsed += dt
	if player_auto or headless:
		player_brain.think(dt)
	elif not headless:
		_apply_autocast()
	for f in brains:
		brains[f].think(dt)
	for f in fighters:
		f.step(dt)
	_step_projectiles(dt)
	_step_fx(dt)
	_check_end()

func simulate(seconds: float, dt := 1.0 / 30.0) -> String:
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
	for e in enemies():
		if e.alive():
			return
	_finish("victory")

func _finish(r: String) -> void:
	if not running:
		return
	running = false
	result = r
	finished.emit(r)

# ---------------------------------------------------------------- player control
func _read_player_input() -> void:
	if Input.is_action_just_pressed("auto_toggle"):
		player_auto = not player_auto
		add_text(player.center() + Vector2(0, -260), "Auto-battle ON" if player_auto else "Manual control", Color(0.9, 0.9, 0.6))
	if player_auto:
		return
	player.move_x = Input.get_axis("move_left", "move_right")
	player.want_jump = Input.is_action_just_pressed("jump")
	player.jump_held = Input.is_action_pressed("jump")
	player.want_attack = Input.is_action_pressed("attack")
	player.want_dodge = Input.is_action_just_pressed("dodge")
	player.want_swap = Input.is_action_just_pressed("swap")
	player.want_slot = -1
	for i in 6:
		if Input.is_action_just_pressed("slot%d" % (i + 1)):
			player.want_slot = i

func _apply_autocast() -> void:
	# Tale-of-Immortal style: arts marked "auto" fire whenever ready and sensible
	if player.want_slot >= 0 or player.busy():
		return
	var target := nearest_enemy(player)
	if target == null:
		return
	var dist := absf(target.position.x - player.position.x)
	for i in 6:
		if player.auto_slots[i] and player.slot_ready(i):
			var id: String = player.current_loadout()[i]
			if player_brain._technique_sensible(id, Techniques.get_def(id), dist, target):
				player.want_slot = i
				return

func auto_resolve() -> String:
	# Instant result: simulate the rest of the fight with both sides on AI (same rules, no visuals).
	player_auto = true
	var was_headless := headless
	headless = true
	var r := simulate(180.0)
	headless = was_headless
	for f in fighters:
		f._update_view()
	return r

# ---------------------------------------------------------------- hits
func melee(att: Fighter, reach: float, dmg: float, knock: float) -> void:
	var box := Rect2(att.position.x + (0.0 if att.facing == 1 else -reach), att.position.y - 320.0, reach, 320.0)
	for f in fighters:
		if f.team != att.team and f.alive() and box.intersects(f.hurt_rect()):
			_hit(att, f, dmg, knock)

func contact(att: Fighter, dmg: float, knock: float) -> void:
	if att.get_meta("contact_done", -1.0) == att.clock - att.state_t:
		return
	for f in fighters:
		if f.team != att.team and f.alive() and att.hurt_rect().grow(20).intersects(f.hurt_rect()):
			att.set_meta("contact_done", att.clock - att.state_t)
			_hit(att, f, dmg, knock)
			return

func _hit(att, f: Fighter, dmg: float, knock: float, stun := 0.0, slow := 0.0) -> void:
	var from_x: float = att.position.x if att is Fighter else att.pos.x
	var dealt := f.take_hit(dmg, from_x, knock, stun, slow)
	if dealt > 0.0:
		if att is Fighter:
			att.stats.dmg_dealt += dealt
		elif att.has("owner") and is_instance_valid(att.owner):
			att.owner.stats.dmg_dealt += dealt
		add_text(f.center() + Vector2(rng.randf_range(-30, 30), -120), str(roundi(dealt)),
			Color(1, 0.9, 0.4) if f.team != 0 else Color(1, 0.4, 0.35))
		if not headless:
			fx.append({"type": "spark", "pos": f.center(), "t": 0.0, "life": 0.18})

func spawn(p: Dictionary) -> void:
	p["id"] = _next_id
	_next_id += 1
	p["t"] = 0.0
	p["hit"] = {}
	projectiles.append(p)

func _step_projectiles(dt: float) -> void:
	var keep: Array = []
	for p in projectiles:
		var delay: float = p.get("delay", 0.0)
		if delay > 0.0:
			p.delay = delay - dt
			keep.append(p)
			continue
		p.t += dt
		if p.has("follow") and is_instance_valid(p.follow):
			p.pos = p.follow.center()
		if p.has("homing") and p.homing != null and is_instance_valid(p.homing) and p.homing.alive():
			var want: Vector2 = (p.homing.center() - p.pos).normalized() * 900.0
			p.vel = p.vel.lerp(want, clampf(dt * 4.0, 0, 1))
		p.pos += p.vel * dt
		var done := false
		for f in fighters:
			if f.team == p.team or not f.alive() or p.hit.has(f):
				continue
			var r: Rect2 = f.hurt_rect().grow(p.r)
			if r.has_point(p.pos):
				p.hit[f] = true
				_hit(p, f, p.dmg, p.get("knock", 0.0), p.get("stun", 0.0), p.get("slow", 0.0))
				if not p.get("aoe", false):
					done = true
					break
		if p.kind in ["sword"] and p.pos.y >= Fighter.GROUND_Y:
			done = true
		if not done and p.t < p.life:
			keep.append(p)
	projectiles = keep

func add_text(pos: Vector2, text: String, col: Color) -> void:
	if headless:
		return
	fx.append({"type": "text", "pos": pos, "text": text, "col": col, "t": 0.0, "life": 0.9})

func add_afterimage(f: Fighter) -> void:
	if headless:
		return
	fx.append({"type": "after", "pos": f.position, "t": 0.0, "life": 0.3, "facing": f.facing, "w": f.hurt_size})

func _step_fx(dt: float) -> void:
	if headless:
		fx.clear()
		return
	var keep: Array = []
	for e in fx:
		e.t += dt
		if e.type == "text":
			e.pos.y -= 70.0 * dt
		if e.t < e.life:
			keep.append(e)
	fx = keep
	if fx_layer:
		fx_layer.queue_redraw()


class FxLayer extends Node2D:
	## Draws projectiles, telegraphs and effects (no textures needed for the prototype).
	var battle

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		for p in battle.projectiles:
			var friendly: bool = p.team == 0
			var col := Color(0.6, 0.9, 1.0) if friendly else Color(1.0, 0.45, 0.35)
			if p.get("delay", 0.0) > 0.0:
				if p.get("telegraph", false):
					var gx: float = p.pos.x
					draw_rect(Rect2(gx - p.r, Fighter.GROUND_Y - 6, p.r * 2, 10), Color(col, 0.45))
					if p.kind == "bolt":
						draw_arc(Vector2(gx, Fighter.GROUND_Y - 10), p.r, PI, TAU, 32, Color(col, 0.6), 3.0)
				continue
			match p.kind:
				"blade":
					var d: Vector2 = p.vel.normalized()
					draw_arc(p.pos - d * 10, 34.0, d.angle() - 1.1, d.angle() + 1.1, 12, Color(col, 0.95), 6.0)
				"sword", "fsword":
					var d2: Vector2 = p.vel.normalized()
					draw_line(p.pos - d2 * 55, p.pos + d2 * 15, Color(col, 0.95), 6.0)
					draw_line(p.pos - d2 * 75, p.pos - d2 * 55, Color(0.9, 0.8, 0.4), 4.0)
				"bolt":
					var x: float = p.pos.x
					var y := 0.0
					var pts := PackedVector2Array()
					var r2 := RandomNumberGenerator.new()
					r2.seed = p.id
					while y < Fighter.GROUND_Y:
						pts.append(Vector2(x + r2.randf_range(-30, 30), y))
						y += 90.0
					pts.append(Vector2(x, Fighter.GROUND_Y))
					draw_polyline(pts, Color(0.85, 0.9, 1.0), 9.0)
					draw_polyline(pts, Color(1, 1, 1), 3.0)
					draw_circle(Vector2(x, Fighter.GROUND_Y - 20), p.r * (1.0 - p.t / p.life), Color(0.7, 0.85, 1.0, 0.35))
				"flame":
					draw_circle(p.pos, p.r * (0.6 + p.t / p.life * 0.5), Color(1.0, 0.55, 0.15, 0.55 * (1.0 - p.t / p.life)))
					draw_circle(p.pos, p.r * 0.5, Color(1.0, 0.85, 0.4, 0.6 * (1.0 - p.t / p.life)))
				"ring":
					draw_arc(p.pos, p.r * (0.3 + 0.7 * p.t / p.life), 0, TAU, 48, Color(0.7, 0.95, 1.0, 0.8), 10.0)
				"spike":
					draw_circle(p.pos, 18.0, Color(0.85, 0.6, 1.0, 0.9))
					draw_circle(p.pos, 9.0, Color(1, 1, 1, 0.9))
		for e in battle.fx:
			var a: float = 1.0 - e.t / e.life
			match e.type:
				"text":
					draw_string(font, e.pos - Vector2(220, 0), e.text, HORIZONTAL_ALIGNMENT_CENTER, 440, 30, Color(e.col, a))
				"spark":
					draw_circle(e.pos, 30.0 + 60.0 * (1.0 - a), Color(1, 0.95, 0.7, 0.6 * a))
				"after":
					draw_rect(Rect2(e.pos.x - e.w.x * 0.5, e.pos.y - e.w.y, e.w.x, e.w.y), Color(0.6, 0.85, 1.0, 0.25 * a))
