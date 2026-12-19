class_name Fighter
extends Node2D
## One combatant. All logic runs in step(dt) so the battle can be played in real time,
## auto-resolved instantly, or driven by headless bots with identical results.
## Controllers (player input or FighterBrain) write the intent fields before each step.

const GROUND_Y := 900.0
const GRAVITY := 2800.0
const ARENA_MIN := 90.0
const ARENA_MAX := 1830.0

var battle                      # Battle (untyped to avoid a cyclic class reference)
var rig: CutoutRig
var fname := "Fighter"
var team := 0
var beast := false
var hurt_size := Vector2(110, 340)

# --- stats ---
var max_hp := 300.0
var hp := 300.0
var max_qi := 100.0
var qi := 100.0
var qi_regen := 6.0
var max_stamina := 3.0
var stamina := 3.0
var stamina_regen := 1.0 / 1.2
var max_ds := 30.0
var ds := 30.0
var ds_regen := 2.0
var speed := 430.0
var power := 1.0                # damage multiplier (realm/arts later)
var combo_dmg := [12.0, 12.0, 22.0]
var attack_range := 170.0
var can_fly := true

# --- physics/state ---
var vel := Vector2.ZERO
var on_ground := true
var facing := -1
var state := "idle"
var state_t := 0.0
var state_dur := 0.0
var clock := 0.0

# --- intents (set by controller each step) ---
var move_x := 0.0
var want_jump := false
var jump_held := false
var want_attack := false
var want_dodge := false
var want_slot := -1
var want_swap := false

# --- kit ---
var loadouts: Array = []
var loadout_idx := 0
var cds := {}
var swap_cd := 0.0
var auto_slots := [false, false, false, false, false, false]
var combo_step := 0
var combo_window := 0.0
var _struck := false
var _cast_id := ""
var _cast_fired := false

# --- statuses ---
var iframes := 0.0
var stun_t := 0.0
var slow_t := 0.0
var buff_t := 0.0
var shield := 0.0
var shield_t := 0.0
var heal_left := 0.0
var flash_t := 0.0
var super_armor := false

# --- flying swords (orbiting bonded treasure) ---
var sword_count := 0
var swords: Array = []          # each: {angle, cooldown, out}

var stats := {"dmg_dealt": 0.0, "dmg_taken": 0.0, "dodges": 0, "casts": 0}

func setup(p_battle, rig_name: String, rig_scale: float, p_team: int, p_face: int) -> void:
	battle = p_battle
	team = p_team
	rig = CutoutRig.new()
	add_child(rig)
	rig.load_rig(rig_name, rig_scale)
	beast = rig.kind == "quad"
	facing = p_face
	rig.set_facing(facing)
	position.y = GROUND_Y
	for i in sword_count:
		swords.append({"angle": TAU * i / maxf(1, sword_count), "cooldown": 0.5 + i * 0.4, "out": 0.0})

func current_loadout() -> Array:
	return loadouts[loadout_idx] if loadouts.size() > 0 else []

func alive() -> bool:
	return state != "dead"

func busy() -> bool:
	return state in ["attack", "dash", "cast", "ultimate", "hit", "stun", "dead"] or (state == "pounce")

func center() -> Vector2:
	return position + Vector2(0, -hurt_size.y * 0.5)

func hurt_rect() -> Rect2:
	return Rect2(position.x - hurt_size.x * 0.5, position.y - hurt_size.y, hurt_size.x, hurt_size.y)

func slot_ready(i: int) -> bool:
	var lo := current_loadout()
	if i < 0 or i >= lo.size():
		return false
	var id: String = lo[i]
	var d := Techniques.get_def(id)
	return cds.get(id, 0.0) <= 0.0 and qi >= d.qi and ds >= d.ds

func _enter(s: String, dur: float = 0.0) -> void:
	state = s
	state_t = 0.0
	state_dur = dur

# ---------------------------------------------------------------- step
func step(dt: float) -> void:
	clock += dt
	state_t += dt
	_tick_resources(dt)
	if state == "dead":
		rig.pose("dead", clock, state_t)
		return
	if stun_t > 0.0 and state != "stun":
		_enter("stun", stun_t)
	# finish timed states
	if state_dur > 0.0 and state_t >= state_dur:
		if state == "attack" and combo_step > 0:
			combo_window = 0.45
		_enter("idle" if on_ground else "jump")
		super_armor = false
	_handle_intents(dt)
	_tick_state(dt)
	_physics(dt)
	_tick_swords(dt)
	_update_view()

func _tick_resources(dt: float) -> void:
	qi = minf(max_qi, qi + qi_regen * dt)
	ds = minf(max_ds, ds + ds_regen * dt)
	stamina = minf(max_stamina, stamina + stamina_regen * dt)
	for id in cds.keys():
		cds[id] = maxf(0.0, cds[id] - dt)
	swap_cd = maxf(0.0, swap_cd - dt)
	combo_window = maxf(0.0, combo_window - dt)
	if combo_window <= 0.0 and state != "attack":
		combo_step = 0
	iframes = maxf(0.0, iframes - dt)
	stun_t = maxf(0.0, stun_t - dt)
	slow_t = maxf(0.0, slow_t - dt)
	buff_t = maxf(0.0, buff_t - dt)
	flash_t = maxf(0.0, flash_t - dt)
	shield_t = maxf(0.0, shield_t - dt)
	if shield_t <= 0.0:
		shield = 0.0
	if heal_left > 0.0:
		var h := minf(heal_left, 50.0 / 3.0 * dt)
		heal_left -= h
		hp = minf(max_hp, hp + h)

func _handle_intents(_dt: float) -> void:
	if want_swap and swap_cd <= 0.0 and loadouts.size() > 1:
		loadout_idx = (loadout_idx + 1) % loadouts.size()
		swap_cd = 3.0
		battle.add_text(center() + Vector2(0, -200), "Loadout %d" % (loadout_idx + 1), Color(0.9, 0.85, 0.5))
	if state in ["stun", "hit", "dead", "ultimate"]:
		return
	# dodge cancels almost everything (but not the ultimate)
	if want_dodge and stamina >= 1.0 and state != "dash":
		stamina -= 1.0
		var dir := signf(move_x) if absf(move_x) > 0.2 else float(-facing)  # no direction held: step back
		vel.x = dir * 1250.0
		iframes = 0.32
		stats.dodges += 1
		_enter("dash", 0.25)
		battle.add_afterimage(self)
		return
	if busy():
		return
	if want_slot >= 0 and slot_ready(want_slot):
		_start_technique(current_loadout()[want_slot])
		return
	if want_attack:
		_start_attack()
		return
	if want_jump and on_ground:
		vel.y = -1150.0
		on_ground = false

func _start_attack() -> void:
	combo_step = (combo_step % 3) + 1 if combo_window > 0.0 else 1
	_struck = false
	var dur := 0.42 if combo_step < 3 else 0.55
	if beast:
		dur = 0.5
	_enter("attack", dur)
	if combo_step == 3:
		vel.x = facing * 260.0  # lunge forward on the finisher

func _start_technique(id: String) -> void:
	var d := Techniques.get_def(id)
	qi -= d.qi
	ds -= d.ds
	cds[id] = d.cd
	_cast_id = id
	_cast_fired = false
	stats.casts += 1
	var dur: float = maxf(0.2, d.cast + 0.25)
	match d.cat:
		"ultimate":
			super_armor = true
			_enter("ultimate", dur)
		"movement":
			_fire(id)
			_cast_fired = true
		_:
			_enter("pounce" if id == "pounce" else "cast", dur)
	battle.add_text(center() + Vector2(0, -230), d.name, Color(0.75, 0.9, 1.0) if team == 0 else Color(1.0, 0.6, 0.5))

func _tick_state(dt: float) -> void:
	match state:
		"attack":
			var k := state_t / state_dur
			if not _struck and k >= 0.45:
				_struck = true
				var dmg: float = combo_dmg[clampi(combo_step - 1, 0, 2)]
				battle.melee(self, attack_range + (40.0 if combo_step == 3 else 0.0), dmg * _mult(), 120.0 if combo_step < 3 else 420.0)
		"cast", "ultimate", "pounce":
			var d := Techniques.get_def(_cast_id)
			if not _cast_fired and state_t >= d.cast:
				_cast_fired = true
				_fire(_cast_id)
	if state == "pounce" and _cast_fired:
		battle.contact(self, 30.0 * _mult(), 380.0)

func _mult() -> float:
	return power * (1.3 if buff_t > 0.0 else 1.0)

## Technique effects. Projectiles/areas are plain dicts owned by the battle.
func _fire(id: String) -> void:
	var f := float(facing)  # world direction of "forward": -1 = left, 1 = right
	var c := center()
	var target = battle.nearest_enemy(self)
	match id:
		"fan":
			for i in 5:
				var a := deg_to_rad(-20 + i * 10)
				var v := Vector2(f, 0).rotated(a * f) * 1300.0
				battle.spawn({"kind": "blade", "pos": c, "vel": v, "r": 26, "dmg": 10 * _mult(), "team": team, "owner": self, "life": 0.6, "knock": 60})
		"rain":
			var x0 := position.x + f * 120
			for i in 8:
				var x := x0 + f * i * 55 + randf_range(-15, 15)
				battle.spawn({"kind": "sword", "pos": Vector2(x, GROUND_Y - 700), "vel": Vector2(0, 1900), "r": 30, "dmg": 12 * _mult(),
					"team": team, "owner": self, "life": 0.8, "delay": 0.25 + i * 0.05, "knock": 40, "telegraph": true})
		"thunder":
			var tx: float = target.position.x if target else position.x + f * 400
			for i in 3:
				battle.spawn({"kind": "bolt", "pos": Vector2(tx + (i - 1) * 130, GROUND_Y), "vel": Vector2.ZERO, "r": 110,
					"dmg": 45 * _mult(), "team": team, "owner": self, "life": 0.25, "delay": 0.6 + i * 0.12, "knock": 300, "aoe": true, "telegraph": true})
		"fire_palm":
			battle.spawn({"kind": "flame", "pos": c + Vector2(f * 120, 0), "vel": Vector2(f * 300, 0), "r": 120, "dmg": 40 * _mult(),
				"team": team, "owner": self, "life": 0.3, "knock": 600, "aoe": true})
		"ice_ring":
			battle.spawn({"kind": "ring", "pos": c, "vel": Vector2.ZERO, "r": 240, "dmg": 18 * _mult(), "team": team, "owner": self,
				"life": 0.35, "slow": 2.0, "knock": 150, "aoe": true, "follow": self})
		"cloud_step":
			vel.x = f * 1700.0
			iframes = 0.4
			_enter("dash", 0.3)
			battle.add_afterimage(self)
		"spike":
			battle.spawn({"kind": "spike", "pos": c, "vel": Vector2(f * 700, -80), "r": 24, "dmg": 15 * _mult(), "team": team, "owner": self,
				"life": 2.0, "stun": 1.0, "homing": target, "knock": 0})
		"swords":
			for s in swords:
				if s.out <= 0.0 and target:
					_launch_sword(s, target)
		"qi_shield":
			shield = 60.0
			shield_t = 6.0
		"heal":
			heal_left = 50.0
		"pounce":
			vel = Vector2(f * 900.0, -520.0)
			on_ground = false
		"howl":
			buff_t = 6.0
			battle.add_text(center() + Vector2(0, -260), "Enraged!", Color(1, 0.4, 0.3))

func _launch_sword(s: Dictionary, target) -> void:
	s.out = 1.2
	s.cooldown = 1.8
	var origin := center() + Vector2(cos(s.angle), sin(s.angle) * 0.5) * 120.0
	var dir: Vector2 = (target.center() - origin).normalized()
	battle.spawn({"kind": "fsword", "pos": origin, "vel": dir * 1600.0, "r": 22, "dmg": 14 * _mult(), "team": team, "owner": self, "life": 0.7, "knock": 80})

func _tick_swords(dt: float) -> void:
	for s in swords:
		s.angle += dt * 2.2
		s.out = maxf(0.0, s.out - dt)
		s.cooldown = maxf(0.0, s.cooldown - dt)
		if s.cooldown <= 0.0 and s.out <= 0.0:
			var target = battle.nearest_enemy(self)
			if target and absf(target.position.x - position.x) < 750.0:
				_launch_sword(s, target)  # passive auto-attack, ToI style

func _physics(dt: float) -> void:
	var spd := speed * (0.5 if slow_t > 0.0 else 1.0)
	var can_move := state in ["idle", "run", "jump", "fly"]
	if can_move:
		vel.x = move_x * spd
		var foe = battle.nearest_enemy(self)
		if foe and absf(foe.position.x - position.x) < 900.0:
			facing = -1 if foe.position.x < position.x else 1   # back-pedal facing the threat
		elif absf(move_x) > 0.1:
			facing = -1 if move_x < 0 else 1
	elif state in ["attack", "cast", "ultimate", "hit", "stun"]:
		vel.x = move_toward(vel.x, 0.0, 2600.0 * dt)
	# flight: hold jump in the air (costs qi) once Foundation-realm flight exists
	var flying := can_fly and not on_ground and jump_held and qi > 2.0 and vel.y > -200.0 and can_move
	if flying:
		vel.y = move_toward(vel.y, 0.0, 3000.0 * dt) - 40.0 * dt
		qi -= 8.0 * dt
	elif not on_ground:
		vel.y += GRAVITY * dt
	position += vel * dt
	position.x = clampf(position.x, ARENA_MIN, ARENA_MAX)
	if position.y >= GROUND_Y:
		position.y = GROUND_Y
		if not on_ground:
			on_ground = true
			if state in ["jump", "fly", "pounce"]:
				_enter("idle")
		vel.y = 0.0
	else:
		on_ground = false
	if can_move:
		if not on_ground:
			state = "fly" if flying else "jump"
		elif absf(vel.x) > 20.0:
			state = "run"
		else:
			state = "idle"
	# face the nearest enemy while fighting in place
	if state in ["idle", "attack", "cast", "ultimate"]:
		var t = battle.nearest_enemy(self)
		if t and state == "idle":
			facing = -1 if t.position.x < position.x else 1

func _update_view() -> void:
	rig.set_facing(facing)
	var k := state_t / state_dur if state_dur > 0.0 else 0.0
	var view := state
	if beast and state == "dash":
		view = "run"
	rig.pose(view, clock, state_t, k)
	rig.flash(flash_t / 0.12 if flash_t > 0.0 else 0.0)
	rig.modulate.a = 0.55 if iframes > 0.0 else 1.0
	queue_redraw()

# ---------------------------------------------------------------- damage
## Returns damage actually dealt (0 if dodged).
func take_hit(dmg: float, from_x: float, knock: float, p_stun := 0.0, p_slow := 0.0) -> float:
	if not alive():
		return 0.0
	if iframes > 0.0:
		battle.add_text(center() + Vector2(0, -150), "Evade", Color(0.7, 1, 0.8))
		return 0.0
	if shield > 0.0:
		var absorbed := minf(shield, dmg)
		shield -= absorbed
		dmg -= absorbed
	hp -= dmg
	stats.dmg_taken += dmg
	flash_t = 0.12
	var dir := 1.0 if position.x >= from_x else -1.0
	if not super_armor:
		vel.x = dir * knock
		if knock >= 250.0 and on_ground:
			vel.y = -350.0
			on_ground = false
		if p_stun > 0.0:
			stun_t = maxf(stun_t, p_stun)
			_enter("stun", p_stun)
		elif dmg > 0.0:
			_enter("hit", 0.22)
	if p_slow > 0.0:
		slow_t = maxf(slow_t, p_slow)
	if hp <= 0.0:
		hp = 0.0
		_enter("dead")
		super_armor = false
	return dmg

func _draw() -> void:
	# orbiting flying swords + shield bubble (drawn in fighter space)
	var c := Vector2(0, -hurt_size.y * 0.5)
	for s in swords:
		if s.out > 0.0:
			continue
		var p := c + Vector2(cos(s.angle), sin(s.angle) * 0.5) * 120.0
		var d := Vector2(cos(s.angle + PI / 2), sin(s.angle + PI / 2) * 0.5).normalized()
		draw_line(p - d * 30, p + d * 30, Color(0.7, 0.95, 1.0, 0.95), 5.0)
		draw_circle(p - d * 30, 5.0, Color(0.9, 0.8, 0.4))
	if shield > 0.0:
		draw_arc(c, 190.0, 0, TAU, 48, Color(0.5, 0.85, 1.0, 0.25 + 0.4 * shield / 60.0), 6.0)
