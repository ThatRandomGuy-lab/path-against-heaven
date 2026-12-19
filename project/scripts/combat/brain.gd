class_name FighterBrain
extends RefCounted
## AI controller: drives a Fighter's intents. Used by enemies and by the player's auto-battle.
## Layers, checked in order each think():
##   1. gambit rules (player-editable "IF condition THEN action"),
##   2. dodge reactions to incoming threats,
##   3. technique use by priority list,
##   4. preset movement + basic attacks.

const PRESETS := {
	# keep_dist: preferred spacing; dodge: chance to react to a threat; qi_floor: keep this much qi in reserve
	"aggressive": {"keep_dist": 140.0, "dodge": 0.30, "qi_floor": 0.0,  "attack_rate": 1.0},
	"balanced":   {"keep_dist": 200.0, "dodge": 0.55, "qi_floor": 10.0, "attack_rate": 0.8},
	"defensive":  {"keep_dist": 420.0, "dodge": 0.85, "qi_floor": 25.0, "attack_rate": 0.5},
	"conserve":   {"keep_dist": 220.0, "dodge": 0.55, "qi_floor": 60.0, "attack_rate": 0.9},
}

const CONDITIONS := ["always", "hp_below", "qi_above", "enemy_close", "enemy_casting", "enemy_far"]
const ACTIONS := ["slot1", "slot2", "slot3", "slot4", "slot5", "slot6", "dodge", "retreat", "attack"]

var me: Fighter
var preset := "balanced"
var gambits: Array = []          # [{cond, value, action, on}]
var priority: Array = [2, 0, 1, 4, 5, 3]   # slot order to try (ultimate first by default)
var rng := RandomNumberGenerator.new()
var _react_cd := 0.0
var _seen_threats := {}
var _think_t := 0.0

func _init(p_me: Fighter, p_preset := "balanced", seed_val := 7) -> void:
	me = p_me
	preset = p_preset
	rng.seed = seed_val

static func default_gambits() -> Array:
	return [
		{"cond": "hp_below", "value": 35, "action": "slot3", "on": true},     # emergency ultimate/heal slot
		{"cond": "enemy_casting", "value": 0, "action": "dodge", "on": true},
		{"cond": "enemy_close", "value": 120, "action": "attack", "on": true},
	]

func clear_intents() -> void:
	me.move_x = 0.0
	me.want_jump = false
	me.jump_held = false
	me.want_attack = false
	me.want_dodge = false
	me.want_slot = -1
	me.want_swap = false

func think(dt: float) -> void:
	clear_intents()
	if not me.alive():
		return
	_react_cd = maxf(0.0, _react_cd - dt)
	_think_t -= dt
	var target: Fighter = me.battle.nearest_enemy(me)
	if target == null:
		return
	var p: Dictionary = PRESETS[preset]
	var dx := target.position.x - me.position.x
	var dist := absf(dx)
	var dir := signf(dx)
	# 1. gambits
	for g in gambits:
		if g.on and _cond(g, target, dist) and _act(g.action, dir, target, dist):
			return
	# 2. reactions: dodge incoming projectiles / enemy melee wind-ups (once per threat)
	if _react_cd <= 0.0 and me.stamina >= 1.0:
		var threat := _threat(target, dist)
		if threat != "":
			_react_cd = 0.25
			if not _seen_threats.has(threat):
				_seen_threats[threat] = true
				if rng.randf() < p.dodge:
					me.want_dodge = true
					me.move_x = -dir  # dodge away
					return
	# 3. techniques by priority (respecting the qi floor and range)
	for slot in priority:
		if not me.slot_ready(slot):
			continue
		var id: String = me.current_loadout()[slot]
		var d := Techniques.get_def(id)
		if me.qi - d.qi < p.qi_floor and d.cat != "ultimate":
			continue
		if not _technique_sensible(id, d, dist, target):
			continue
		me.want_slot = slot
		return
	# 4. movement + basic attack
	var want: float = p.keep_dist
	if dist > want + 40.0:
		me.move_x = dir
	elif dist < want - 80.0 and preset == "defensive":
		me.move_x = -dir
	if dist <= me.attack_range + 20.0 and rng.randf() < p.attack_rate:
		me.want_attack = true
	elif dist <= me.attack_range + 20.0:
		me.move_x = 0.0

func _cond(g: Dictionary, target: Fighter, dist: float) -> bool:
	match g.cond:
		"always": return true
		"hp_below": return me.hp / me.max_hp * 100.0 < float(g.value)
		"qi_above": return me.qi / me.max_qi * 100.0 > float(g.value)
		"enemy_close": return dist < float(g.value) + 60.0
		"enemy_far": return dist > float(g.value) + 300.0
		"enemy_casting": return target.state in ["cast", "ultimate", "pounce"] and target.state_t < 0.2
	return false

func _act(action: String, dir: float, _target: Fighter, dist: float) -> bool:
	if action.begins_with("slot"):
		var i := int(action.substr(4)) - 1
		if me.slot_ready(i):
			var d := Techniques.get_def(me.current_loadout()[i])
			if d.range == 0 or dist <= d.range:
				me.want_slot = i
				return true
		return false
	match action:
		"dodge":
			if me.stamina >= 1.0 and _react_cd <= 0.0:
				_react_cd = 0.6
				me.want_dodge = true
				me.move_x = -dir
				return true
		"retreat":
			me.move_x = -dir
			return true
		"attack":
			if dist <= me.attack_range + 20.0:
				me.want_attack = true
				return true
	return false

func _threat(target: Fighter, dist: float) -> String:
	# enemy melee wind-up in range
	if target.state == "attack" and target.state_t < 0.18 and dist < target.attack_range + 60.0:
		return "melee_%d_%d" % [target.get_instance_id(), int(target.clock * 10)]
	if target.state == "pounce" and target.state_t < 0.15:
		return "pounce_%d" % int(target.clock * 10)
	# incoming projectile
	for pr in me.battle.projectiles:
		if pr.team == me.team or pr.get("delay", 0.0) > 0.35:
			continue
		var to_me: Vector2 = me.center() - pr.pos
		if to_me.length() < 380.0 and (pr.vel.dot(to_me) > 0.0 or pr.get("aoe", false)):
			return "proj_%d" % pr.id
	return ""

func _technique_sensible(id: String, d: Dictionary, dist: float, target: Fighter) -> bool:
	match id:
		"qi_shield":
			return me.shield <= 0.0 and dist < 600.0
		"heal":
			return me.hp < me.max_hp * 0.6
		"cloud_step":
			return dist > 450.0 and me.state == "idle"   # close the gap
		"howl":
			return me.buff_t <= 0.0 and dist < 700.0
		"spike":
			return target.stun_t <= 0.0 and dist <= d.range
		"swords":
			return dist <= d.range
	return d.range == 0 or dist <= d.range
