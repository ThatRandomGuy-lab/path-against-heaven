class_name Actor
extends Node2D
## Top-down combatant (player, NPC cultivator, beast, boss). Logic runs in step(dt) only.
## Position = feet on the ground plane. Figures face left/right only (ToI style).
## Controllers (keyboard+mouse or Brain2D) write the intent fields before each step.

var world                       # CombatWorld
var rig: CutoutRig
var fname := "Actor"
var team := 0
var kind := "human"             # human | beast | boss
var radius := 30.0              # body hit radius
var body_h := 150.0             # visual height (hit centre at ~45%)
var level := 1.0                # realm tier multiplier for enemy bullets

# --- stats ---
var max_hp := 300.0
var hp := 300.0
var max_qi := 100.0
var qi := 100.0
var qi_regen := 7.0
var max_stamina := 3.0
var stamina := 3.0
var stamina_regen := 0.9
var max_ds := 30.0
var ds := 30.0
var ds_regen := 2.0
var speed := 330.0
var power := 1.0

# --- build: element × form + loadouts ---
var element := "fire"
var loadouts: Array = []        # [{basic: art, ult, move, slots:[4], auto:{}}]
var loadout_idx := 0
var manuals: Array = []         # collected arts (free collection)
var enemy_techs: Array = []     # enemy kit (ids)
var basic_spec := {}
var cds := {}
var basic_cd := 0.0
var swap_cd := 0.0
var basic_hits := 0

# --- intents ---
var move := Vector2.ZERO
var aim := Vector2.ZERO          # world point
var want_basic := false
var want_ult := false
var want_move_art := false
var want_slot := -1
var want_swords := false
var want_swap := false
var want_tech := ""              # enemies: technique id

# --- state ---
var state := "idle"
var state_t := 0.0
var state_dur := 0.0
var clock := 0.0
var facing := -1
var vel := Vector2.ZERO          # knockback / dash velocity
var _cast_id := ""
var _cast_aim := Vector2.ZERO
var _cast_done := false
var aggro := false
var home := Vector2.ZERO

# --- statuses ---
var iframes := 0.0
var stun_t := 0.0
var slow_t := 0.0
var burn_t := 0.0
var burn_dps := 0.0
var poison_t := 0.0
var chill := 0
var freeze_t := 0.0
var armor_break_t := 0.0
var stun_build := 0.0
var shield := 0.0
var shield_t := 0.0
var heal_left := 0.0
var buff_t := 0.0
var flash_t := 0.0
var super_armor := false
var _dot_tick := 0.0

# --- flying swords ---
var swords: Array = []
var sword_ready := true

var stats := {"dealt": 0.0, "taken": 0.0, "dodges": 0, "casts": 0, "kills": 0}

func setup(p_world, rig_name: String, rig_scale: float, p_team: int) -> void:
	world = p_world
	team = p_team
	rig = CutoutRig.new()
	add_child(rig)
	rig.load_rig(rig_name, rig_scale)
	body_h = rig.foot_offset * 1.9
	home = position

func set_sword_count(n: int) -> void:
	swords.clear()
	for i in n:
		swords.append({"angle": TAU * i / maxf(1, n), "out": 0.0})

func loadout() -> Dictionary:
	return loadouts[loadout_idx] if loadouts.size() > 0 else {}

func alive() -> bool:
	return state != "dead"

func disabled() -> bool:
	return stun_t > 0.0 or freeze_t > 0.0

func hit_center() -> Vector2:
	return position + Vector2(0, -body_h * 0.42)

func busy() -> bool:
	return state in ["cast", "ult", "dash", "hit", "stun", "dead"]

func rebuild_basic() -> void:
	var lo := loadout()
	var art: Dictionary = lo.get("basic", {"form": "spell", "affixes": [], "mastery": 5})
	basic_spec = Arts.basic_spec(art.get("form", "spell"), element, art, power)

func auto_on(key: String) -> bool:
	return bool(loadout().get("auto", {}).get(key, false))

func tech_ready(id: String) -> bool:
	var d := Arts.tech(id)
	if d.is_empty():
		return false
	return cds.get(id, 0.0) <= 0.0 and qi >= d.get("qi", 0) and ds >= d.get("ds", 0)

func slot_id(i: int) -> String:
	var s: Array = loadout().get("slots", [])
	return s[i] if i >= 0 and i < s.size() else ""

# ------------------------------------------------------------------ step
func step(dt: float) -> void:
	clock += dt
	state_t += dt
	_tick(dt)
	if state == "dead":
		rig.pose("dead", clock, state_t)
		return
	if disabled():
		if state != "stun":
			_enter("stun")
	elif state == "stun":
		_enter("idle")
	if state_dur > 0.0 and state_t >= state_dur:
		_enter("idle")
		super_armor = false
	if not disabled():
		_intents()
		_casting()
	_move(dt)
	_tick_swords(dt)
	_view()

func _enter(s: String, dur := 0.0) -> void:
	state = s
	state_t = 0.0
	state_dur = dur

func _tick(dt: float) -> void:
	qi = minf(max_qi, qi + qi_regen * dt)
	ds = minf(max_ds, ds + ds_regen * dt)
	stamina = minf(max_stamina, stamina + stamina_regen * dt)
	for k in cds.keys():
		cds[k] = maxf(0.0, cds[k] - dt)
	basic_cd = maxf(0.0, basic_cd - dt)
	swap_cd = maxf(0.0, swap_cd - dt)
	for v in ["iframes", "stun_t", "slow_t", "burn_t", "poison_t", "freeze_t", "armor_break_t", "shield_t", "buff_t", "flash_t"]:
		set(v, maxf(0.0, get(v) - dt))
	if shield_t <= 0.0:
		shield = 0.0
	stun_build = maxf(0.0, stun_build - dt * 0.1)
	if heal_left > 0.0:
		var h := minf(heal_left, 20.0 * dt)
		heal_left -= h
		hp = minf(max_hp, hp + h)
	_dot_tick += dt
	if _dot_tick >= 0.5:
		_dot_tick -= 0.5
		var dot := 0.0
		if burn_t > 0.0: dot += burn_dps * 0.5
		if poison_t > 0.0: dot += 3.0 * 0.5
		if dot > 0.0 and alive():
			hp -= dot
			stats.taken += dot
			world.add_text(hit_center() + Vector2(0, -40), str(roundi(dot)), Color(1, 0.6, 0.2) if burn_t > 0.0 else Color(0.5, 1, 0.4), 18)
			if hp <= 0.0:
				_die()

func _intents() -> void:
	if want_swap and swap_cd <= 0.0 and loadouts.size() > 1:
		loadout_idx = (loadout_idx + 1) % loadouts.size()
		swap_cd = 3.0
		rebuild_basic()
		world.add_text(hit_center() + Vector2(0, -90), "Loadout %d" % (loadout_idx + 1), Color(0.95, 0.85, 0.5), 24)
	if state in ["hit", "dead"]:
		return
	# movement art cancels casts (not the ultimate)
	if want_move_art and stamina >= 1.0 and state not in ["dash", "ult"]:
		_movement_art()
		return
	if want_swords:
		_launch_swords()
	if busy():
		return
	if want_ult and loadout().has("ult") and tech_ready(loadout().ult):
		_start_cast(loadout().ult, "ult")
		return
	if want_slot >= 0 and tech_ready(slot_id(want_slot)):
		_start_cast(slot_id(want_slot), "cast")
		return
	if want_tech != "" and tech_ready(want_tech):
		_start_cast(want_tech, "cast")
		return
	if want_basic and basic_cd <= 0.0 and not basic_spec.is_empty():
		_fire_basic()

func _movement_art() -> void:
	var id: String = loadout().get("move", "cloud_step")
	stamina -= 1.0
	stats.dodges += 1
	var dir := move.normalized() if move.length() > 0.1 else (aim - position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(facing, 0)
	if id == "blink" and qi >= 6:
		qi -= 6
		world.add_afterimage(self)
		position = world.clamp_to_walkable(position + dir * 300.0, radius)
		iframes = 0.25
		_enter("dash", 0.12)
	else:
		vel = dir * 1300.0
		iframes = 0.32
		_enter("dash", 0.24)
		world.add_afterimage(self)

func _start_cast(id: String, st: String) -> void:
	var d := Arts.tech(id)
	qi -= d.get("qi", 0)
	ds -= d.get("ds", 0)
	cds[id] = d.cd
	_cast_id = id
	_cast_aim = aim
	_cast_done = false
	stats.casts += 1
	if st == "ult":
		super_armor = true
	_enter(st, d.cast + 0.2)
	if team != 0 or st == "ult":
		world.add_text(hit_center() + Vector2(0, -110), d.name, Color(0.75, 0.9, 1.0) if team == 0 else Color(1, 0.55, 0.45), 22)
	if d.cast <= 0.0:
		_cast_done = true
		world.cast_tech(self, id, _cast_aim)

func _casting() -> void:
	if state in ["cast", "ult"] and not _cast_done:
		var d := Arts.tech(_cast_id)
		if state_t >= d.cast:
			_cast_done = true
			world.cast_tech(self, _cast_id, _cast_aim)

func _fire_basic() -> void:
	basic_cd = basic_spec.interval
	basic_hits += 1
	if basic_spec.get("hp_cost", 0.0) > 0.0:
		hp = maxf(1.0, hp - basic_spec.hp_cost)
	world.fire_basic(self, aim)
	if state in ["idle", "run"]:
		_enter("attack", minf(0.3, basic_spec.interval))

func _launch_swords() -> void:
	if swords.is_empty() or not tech_ready("swords"):
		return
	var d := Arts.tech("swords")
	ds -= d.ds
	cds["swords"] = d.cd
	for s in swords:
		if s.out <= 0.0:
			world.launch_sword(self, s, aim)

func _tick_swords(dt: float) -> void:
	for s in swords:
		s.angle += dt * 2.4
		s.out = maxf(0.0, s.out - dt)
	# auto only when the player switched it on (off by default)
	if team == 0 and auto_on("swords") and tech_ready("swords"):
		var t = world.nearest_target(position, team, 650.0)
		if t:
			var keep := aim
			aim = t.hit_center()
			_launch_swords()
			aim = keep

func _move(dt: float) -> void:
	var spd := speed * (0.5 if slow_t > 0.0 else 1.0) * (1.0 - minf(chill, 4) * 0.1)
	var can := state in ["idle", "run", "attack"] and not disabled()
	var mv := Vector2.ZERO
	if can and move.length() > 0.05:
		mv = move.limit_length(1.0) * spd * (0.65 if state == "attack" else 1.0)
	vel = vel.move_toward(Vector2.ZERO, 5200.0 * dt) if state != "dash" else vel
	if state == "dash" and state_t >= state_dur * 0.8:
		vel *= 0.5
	position = world.clamp_to_walkable(position + (mv + vel) * dt, radius)
	if state in ["idle", "run"]:
		state = "run" if mv.length() > 10.0 else "idle"
	# facing: toward aim while attacking/casting, otherwise along movement
	if state in ["attack", "cast", "ult"] or (team != 0 and aggro):
		if absf(aim.x - position.x) > 8.0:
			facing = -1 if aim.x < position.x else 1
	elif absf(mv.x) > 5.0:
		facing = -1 if mv.x < 0 else 1

func _view() -> void:
	rig.set_facing(facing)
	var k := state_t / state_dur if state_dur > 0.0 else 0.0
	var v := state
	match state:
		"ult": v = "ultimate"
		"stun": v = "stun"
	if kind == "beast" and state == "cast" and _cast_id == "pounce":
		v = "pounce"
	rig.pose(v, clock, state_t, k)
	rig.flash(flash_t / 0.12 if flash_t > 0.0 else 0.0)
	var a := 0.5 if iframes > 0.0 else 1.0
	rig.modulate.a = a
	if freeze_t > 0.0:
		rig.modulate = Color(0.6, 0.85, 1.3, a)
	queue_redraw()

# ------------------------------------------------------------------ damage
func take_hit(amount: float, from: Vector2, knock: float, fx: Dictionary, src) -> float:
	if not alive():
		return 0.0
	if iframes > 0.0:
		if team == 0:
			world.add_text(hit_center() + Vector2(0, -70), "Evade", Color(0.7, 1, 0.8), 20)
		return 0.0
	var crit := false
	if fx.get("crit", 0.0) > 0.0 and world.rng.randf() < fx.crit:
		amount *= 1.8
		crit = true
	if armor_break_t > 0.0:
		amount *= 1.2
	if fx.get("vs_disabled", 0.0) > 0.0 and disabled():
		amount *= 1.0 + fx.vs_disabled
	if shield > 0.0:
		var ab := minf(shield, amount)
		shield -= ab
		amount -= ab
	hp -= amount
	stats.taken += amount
	flash_t = 0.12
	# element / affix effects
	if fx.has("burn"):
		burn_dps = fx.burn if burn_t <= 0.0 else maxf(burn_dps, fx.burn)
		burn_t = 3.0
	if fx.has("slow"): slow_t = maxf(slow_t, fx.slow)
	if fx.has("poison"): poison_t = maxf(poison_t, fx.poison)
	if fx.has("armor_break"): armor_break_t = fx.armor_break
	if fx.has("chill"):
		chill += int(fx.chill)
		if chill >= 5:
			chill = 0
			freeze_t = 1.2
	if fx.has("stun_build"):
		stun_build += fx.stun_build
		if stun_build >= 1.0:
			stun_build = 0.0
			stun_t = 0.8
	if fx.has("stun"): stun_t = maxf(stun_t, fx.stun)
	if not super_armor and knock > 0.0 and kind != "boss":
		vel += (position - from).normalized() * knock * (2.0 if kind == "beast" else 3.0)
		if amount >= max_hp * 0.08 and state in ["idle", "run", "attack"]:
			_enter("hit", 0.18)
	world.add_text(hit_center() + Vector2(world.rng.randf_range(-20, 20), -60), ("%d!" if crit else "%d") % roundi(amount),
		Color(1, 0.35, 0.3) if team == 0 else (Color(1, 0.95, 0.3) if crit else Color(1, 1, 1)), 30 if crit else 22)
	if hp <= 0.0:
		_die()
		if src and src is Actor:
			src.stats.kills += 1
	return amount

func _die() -> void:
	hp = 0.0
	_enter("dead")
	super_armor = false
	world.on_death(self)

func _draw() -> void:
	# ground shadow (drawn under the rig)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, radius * 1.4, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if not alive():
		return
	var top := -body_h - 18.0
	# overhead HP bar for enemies
	if team != 0 and hp < max_hp and kind != "boss":
		draw_rect(Rect2(-40, top, 80, 8), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-39, top + 1, 78 * hp / max_hp, 6), Color(0.85, 0.2, 0.2))
	# status pips
	var px := -40.0
	for s in [[burn_t, Color(1, 0.5, 0.1)], [slow_t, Color(0.3, 0.6, 1)], [poison_t, Color(0.4, 1, 0.3)], [freeze_t, Color(0.7, 0.95, 1)], [stun_t, Color(1, 1, 0.4)]]:
		if s[0] > 0.0:
			draw_circle(Vector2(px, top - 10), 5, s[1])
			px += 12
	# flying swords orbit (ready ones only)
	var c := Vector2(0, -body_h * 0.5)
	for s in swords:
		if s.out > 0.0:
			continue
		var p := c + Vector2(cos(s.angle), sin(s.angle) * 0.45) * 70.0
		var d := Vector2(cos(s.angle + PI / 2), sin(s.angle + PI / 2) * 0.45).normalized()
		draw_line(p - d * 18, p + d * 18, Color(0.75, 0.95, 1.0, 0.95), 3.0)
		draw_circle(p - d * 18, 3.0, Color(0.95, 0.8, 0.4))
	if shield > 0.0:
		draw_arc(c, 90.0, 0, TAU, 40, Color(0.5, 0.85, 1, 0.3 + 0.4 * minf(1.0, shield / 80.0)), 4.0)
