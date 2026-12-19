class_name Brain2D
extends RefCounted
## Top-down AI for enemies and the player's auto-battle.
## Order each think: gambits (player) → bullet dodging → techniques by priority → spacing/strafe → basic attack.

const PRESETS := {
	"aggressive": {"range_mult": 0.7, "dodge": 0.35, "qi_floor": 0.0},
	"balanced":   {"range_mult": 1.0, "dodge": 0.6,  "qi_floor": 10.0},
	"defensive":  {"range_mult": 1.4, "dodge": 0.85, "qi_floor": 25.0},
	"conserve":   {"range_mult": 1.0, "dodge": 0.6,  "qi_floor": 55.0},
}
const CONDITIONS := ["always", "hp_below", "qi_above", "enemy_close", "enemy_far", "bullets_near"]
const ACTIONS := ["ult", "slot1", "slot2", "slot3", "slot4", "swords", "dodge", "retreat", "basic"]

var me: Actor
var preset := "balanced"
var gambits: Array = []
var priority: Array = ["ult", "slot1", "slot2", "slot3", "slot4", "swords"]
var rng := RandomNumberGenerator.new()
var is_enemy := false
var pref_range := 380.0
var dodge_chance := -1.0           # enemies: fixed; player: from preset
var aggro_r := 520.0
var leash := 1600.0
var stress := false
var _strafe := 1.0
var _strafe_t := 0.0
var _react := 0.0
var _scan := 0.0
var _boss_phase := 1

func _init(p_me: Actor, p_preset := "balanced", seed_val := 7) -> void:
	me = p_me
	preset = p_preset
	rng.seed = seed_val

static func default_gambits() -> Array:
	return [
		{"cond": "hp_below", "value": 40, "action": "slot3", "on": true},
		{"cond": "bullets_near", "value": 0, "action": "dodge", "on": true},
	]

func aggro_all() -> void:
	me.aggro = true

func _clear() -> void:
	me.move = Vector2.ZERO
	me.want_basic = false
	me.want_ult = false
	me.want_move_art = false
	me.want_slot = -1
	me.want_swords = false
	me.want_swap = false
	me.want_tech = ""

func think(dt: float) -> void:
	_clear()
	if not me.alive():
		return
	_react = maxf(0.0, _react - dt)
	_scan -= dt
	_strafe_t -= dt
	if _strafe_t <= 0.0:
		_strafe_t = rng.randf_range(1.0, 2.2)
		_strafe = -_strafe if rng.randf() < 0.7 else _strafe
	var w = me.world
	var target = w.nearest_target(me.position, me.team, 1e9 if not is_enemy else 1e9)
	if target == null:
		return
	var dist: float = me.position.distance_to(target.position)
	# aggro / leash for enemies on the map
	if is_enemy:
		if not me.aggro:
			if dist < aggro_r or me.hp < me.max_hp:
				me.aggro = true
				_pack_aggro()
			else:
				return
		if me.position.distance_to(me.home) > leash and dist > aggro_r * 1.5:
			me.move = (me.home - me.position).normalized()
			return
	elif not stress and dist > 1200.0:
		return  # player auto: only fight what's near
	me.aim = target.hit_center() + Vector2(rng.randf_range(-12, 12), rng.randf_range(-12, 12))
	if stress:
		_stress_pattern()
		return
	_boss_logic()
	var p: Dictionary = PRESETS[preset]
	var to: Vector2 = (target.position - me.position).normalized()
	# 1. gambits (player-defined rules)
	for g in gambits:
		if g.on and _cond(g, target, dist) and _act(g.action, to):
			return
	# 2. dodge incoming bullets
	if _scan <= 0.0:
		_scan = 0.12
		var dc: float = dodge_chance if dodge_chance >= 0.0 else p.dodge
		if dc > 0.0 and _react <= 0.0 and me.stamina >= 1.0:
			var threat := _threat_dir()
			if threat != Vector2.ZERO and rng.randf() < dc:
				_react = 0.5
				me.move = threat
				me.want_move_art = true
				return
	# 3. techniques
	if is_enemy:
		for id in me.enemy_techs:
			var d := Arts.tech(id)
			if me.tech_ready(id) and dist <= d.range:
				me.want_tech = id
				break
	else:
		for key in priority:
			var id := _key_to_id(key)
			if id == "":
				continue
			var d := Arts.tech(id)
			if not me.tech_ready(id) or (me.qi - d.get("qi", 0) < p.qi_floor and d.slot != "ult"):
				continue
			if not sensible(id, d, dist, target):
				continue
			_press(key)
			break
	# 4. spacing + strafe
	var want: float = pref_range * (p.range_mult if not is_enemy else 1.0)
	var mv := Vector2.ZERO
	if dist > want + 50.0:
		mv += to
	elif dist < want - 70.0:
		mv -= to
	mv += to.orthogonal() * _strafe * (0.75 if dist < want + 120.0 else 0.25)
	me.move = mv.normalized()
	# 5. basic attack
	var reach: float = float(me.basic_spec.get("speed", 0.0)) * float(me.basic_spec.get("life", 0.0)) + float(me.basic_spec.get("offset", 0.0)) + 40.0
	if not me.basic_spec.is_empty() and dist <= maxf(reach, 120.0):
		me.want_basic = true

func _pack_aggro() -> void:
	var pk = me.get_meta("pack", -1)
	for a in me.world.actors:
		if a.team == me.team and a.get_meta("pack", -2) == pk:
			a.aggro = true

func _boss_logic() -> void:
	if me.kind != "boss":
		return
	if _boss_phase == 1 and me.hp < me.max_hp * 0.5:
		_boss_phase = 2
		me.enemy_techs = ["spiral", "ring16", "slam", "fan7"]
		me.cds.clear()
		me.world.add_text(me.hit_center() + Vector2(0, -150), "Blood Lotus Domain!", Color(1, 0.3, 0.4), 34)
		me.super_armor = true

func _stress_pattern() -> void:
	# benchmark: keep spirals and rings going non-stop
	for id in ["spiral", "ring16", "ring12"]:
		me.cds[id] = 0.0
	if me.world.emitters.size() < 4:
		me.world.cast_tech(me, "spiral", me.aim)
	if int(me.clock * 10.0) % 3 == 0:
		me.world.cast_tech(me, "ring16", me.aim)

func _threat_dir() -> Vector2:
	var b: BulletSystem = me.world.bullets
	var c := me.hit_center()
	var best := INF
	var dir := Vector2.ZERO
	var n := b.count
	for i in n:
		if b.team[i] == me.team or b.delay[i] > 0.35:
			continue
		var to_me: Vector2 = c - b.pos[i]
		var d2 := to_me.length_squared()
		if d2 > 260.0 * 260.0:
			continue
		var v: Vector2 = b.vel[i]
		if v.length_squared() < 1.0:
			# area strike: dodge only if we stand inside it
			if d2 < pow(b.radius[i] + me.radius, 2) and d2 < best:
				best = d2
				dir = to_me.normalized()
			continue
		if v.dot(to_me) <= 0.0:
			continue
		var perp: float = absf(v.normalized().cross(to_me))
		if perp < b.radius[i] + me.radius + 12.0 and d2 < best:
			best = d2
			var side := v.normalized().orthogonal()
			dir = side if side.dot(to_me) > 0.0 else -side
	return dir

func _cond(g: Dictionary, _target, dist: float) -> bool:
	match g.cond:
		"always": return true
		"hp_below": return me.hp / me.max_hp * 100.0 < float(g.value)
		"qi_above": return me.qi / me.max_qi * 100.0 > float(g.value)
		"enemy_close": return dist < float(g.value) + 60.0
		"enemy_far": return dist > float(g.value) + 300.0
		"bullets_near": return _react <= 0.0 and me.stamina >= 1.0 and _threat_dir() != Vector2.ZERO
	return false

func _act(action: String, to: Vector2) -> bool:
	match action:
		"dodge":
			if me.stamina >= 1.0 and _react <= 0.0:
				_react = 0.5
				var t := _threat_dir()
				me.move = t if t != Vector2.ZERO else -to
				me.want_move_art = true
				return true
			return false
		"retreat":
			me.move = -to
			return true
		"basic":
			me.want_basic = true
			return false
	var id := _key_to_id(action)
	if id != "" and me.tech_ready(id):
		_press(action)
		return true
	return false

func _key_to_id(key: String) -> String:
	if key == "ult":
		return me.loadout().get("ult", "")
	if key == "swords":
		return "swords" if me.swords.size() > 0 else ""
	if key.begins_with("slot"):
		return me.slot_id(int(key.substr(4)) - 1)
	return ""

func _press(key: String) -> void:
	if key == "ult": me.want_ult = true
	elif key == "swords": me.want_swords = true
	elif key.begins_with("slot"): me.want_slot = int(key.substr(4)) - 1

func sensible(id: String, d: Dictionary, dist: float, target) -> bool:
	match id:
		"qi_barrier": return me.shield <= 0.0 and dist < 700.0
		"heal": return me.hp < me.max_hp * 0.6
		"spike": return target.stun_t <= 0.0 and dist <= d.range
		"frost_ring": return dist < 330.0
	return float(d.get("range", 0.0)) == 0.0 or dist <= float(d.range)
