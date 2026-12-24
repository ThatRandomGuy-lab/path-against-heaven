class_name Brain2D
extends RefCounted
## Top-down AI. Modes: enemy, companion (Focus / Guard Me / Fall Back), swarm, summon, player (auto-battle).
## Order each think: telegraph/hazard escape (auto) → gambits (player) → dodge/ward → items (player) → techniques → spacing/strafe → basic attack.

const PRESETS := {
	"aggressive": {"range_mult": 0.7, "dodge": 0.35, "qi_floor": 0.0},
	"balanced":   {"range_mult": 1.0, "dodge": 0.6,  "qi_floor": 10.0},
	"defensive":  {"range_mult": 1.4, "dodge": 0.85, "qi_floor": 25.0},
	"conserve":   {"range_mult": 1.0, "dodge": 0.6,  "qi_floor": 55.0},
}
const CONDITIONS := ["always", "hp_below", "qi_above", "enemy_close", "enemy_far", "bullets_near"]
const ACTIONS := ["divine", "t0", "t1", "t2", "t3", "mystic", "dodge", "ward", "retreat", "basic", "item0"]
const HEAL_ITEMS := ["pill_vitality"]   # M1b.2c: quick items that restore HP (actor._use_item)

var me: Actor
var mode := "enemy"             # enemy | companion | swarm | summon | player
var preset := "balanced"
var gambits: Array = []
var priority: Array = ["divine", "mystic", "t0", "t1", "t2", "t3"]
var rng := RandomNumberGenerator.new()
var pref_range := 380.0
var dodge_chance := -1.0
var aggro_r := 520.0
var _close_in := 0.0            # M1b.2: spacing override to use a close-range talent skill
var seek := true                 # auto-battle walks on to far packs (M1b.2: your bug 7; was bots only)
var leash := 1600.0
var stress := false
var target: Actor = null
var _strafe := 1.0
var _strafe_t := 0.0
var _react := 0.0
var _scan := 0.0
var _ward_t := 0.0
var _boss_phase := 1

func _init(p_me: Actor, p_mode := "enemy", p_preset := "balanced", seed_val := 7) -> void:
	me = p_me
	mode = p_mode
	preset = p_preset
	rng.seed = seed_val

static func default_gambits() -> Array:
	return [
		{"cond": "hp_below", "value": 35, "action": "item0", "on": true},
		{"cond": "bullets_near", "value": 0, "action": "dodge", "on": true},
	]

func aggro_all() -> void:
	me.aggro = true

func _clear() -> void:
	me.move = Vector2.ZERO
	me.want_basic = false
	me.want_tech = -1
	me.want_divine = false
	me.want_mystic = false
	me.want_move_art = false
	me.ward_held = false
	me.want_item = -1
	me.want_swap = false
	me.want_enemy_tech = ""
	me.want_talent = -1

func think(dt: float) -> void:
	_clear()
	if not me.alive():
		return
	_react = maxf(0.0, _react - dt)
	_scan -= dt
	_ward_t = maxf(0.0, _ward_t - dt)
	_strafe_t -= dt
	if _strafe_t <= 0.0:
		_strafe_t = rng.randf_range(1.0, 2.2)
		_strafe = -_strafe if rng.randf() < 0.7 else _strafe
	# M1b.2c 1.3a: auto-battle (player mode) reads hostile telegraph / hazard zones every frame (no RNG).
	# Inside a zone the escape below takes over; outside it, normal behaviour runs and never paths into one.
	var zones: Array = me.world.danger_zones(me) if mode == "player" else []
	if not zones.is_empty() and _dodge_zones(zones):
		return
	_think()
	if not zones.is_empty():
		_zone_move_guard(zones)

func _think() -> void:
	var w = me.world
	# M1b.2: feared foes run from the hero; confused ones wander and forget their target
	if me.fear_t > 0.0 and w.player and w.player != me:
		me.move = (me.position - w.player.position).normalized()
		return
	if me.confuse_t > 0.0:
		me.move = Vector2.RIGHT.rotated(rng.randf() * TAU) if rng.randf() < 0.2 else me.move
		return
	target = _pick_target()
	# companions with nothing to fight follow the controlled character
	if target == null:
		if mode in ["companion", "summon"] and w.player and w.player != me:
			var d0: float = me.position.distance_to(w.player.position)
			if d0 > 160.0:
				me.move = (w.player.position - me.position).normalized()
		return
	var dist: float = me.position.distance_to(target.position)
	if mode == "enemy":
		if not me.aggro:
			if dist < aggro_r or me.hp < me.max_hp:
				me.aggro = true
				_pack_aggro()
				# M1b.2 Fiend Eye: weaker foes sometimes flee from your gaze
				var hp_ = w.player
				if hp_ and float(hp_.talent.get("awe", 0.0)) > 0.0 and me.realm_tier < hp_.realm_tier and me.kind != "boss" and rng.randf() < 0.25:
					me.fear_t = 3.0
				# True Dragon Bone: a quarter of the lesser beasts flee instead of fighting
				if hp_ and String(hp_.talent.get("bone", "")) == "dragon_bone" and me.kind in ["beast", "swarm"] and me.realm_tier < hp_.realm_tier + 0.3 and rng.randf() < 0.25:
					me.fear_t = 6.0
			else:
				return
		if me.position.distance_to(me.home) > leash and dist > aggro_r * 1.5:
			me.move = (me.home - me.position).normalized()
			return
	elif mode == "player" and not stress and dist > 1200.0:
		if seek:   # walk on to the next pack instead of idling, steering around trees and rocks
			me.move = (target.position - me.position).normalized()
			var nudge: Vector2 = w.avoid_props(me.position, me.move, me.radius)
			if nudge != Vector2.ZERO:
				me.move = (me.move + nudge * 1.4).normalized()
		return
	me.aim = target.hit_center() + Vector2(rng.randf_range(-12, 12), rng.randf_range(-12, 12))
	if stress:
		_stress_pattern()
		return
	if mode == "swarm":
		_swarm(target, dist)
		return
	_boss_logic()
	var p: Dictionary = PRESETS[preset]
	var to: Vector2 = (target.position - me.position).normalized()
	# 1. gambits (player rules)
	for g in gambits:
		if g.on and _cond(g, dist) and _act(g.action, to):
			return
	# 2. dodge or ward incoming bullets
	if _ward_t > 0.0:
		me.ward_held = true
		return
	if _scan <= 0.0:
		_scan = 0.12
		var dc: float = dodge_chance if dodge_chance >= 0.0 else p.dodge
		if dc > 0.0 and _react <= 0.0:
			var threat := _threat_dir()
			if threat != Vector2.ZERO and rng.randf() < dc:
				_react = 0.5
				if me.stamina >= 1.0:
					me.move = threat
					me.want_move_art = true
					return
				elif mode != "enemy" and me.qi > 20.0:
					_ward_t = 0.35
					me.ward_held = true
					return
	# 3. items (auto-battle): pill when low — M1b.2c: first slot holding a usable healing item, not slot 0
	if mode == "player" and me.hp < me.max_hp * 0.3:
		var heal_slot := _heal_slot()
		if heal_slot >= 0:
			me.want_item = heal_slot
	# 4. techniques
	if me.want_enemy_tech != "":
		pass
	elif mode == "enemy" or me.enemy_techs.size() > 0:
		for id in me.enemy_techs:
			var d := Arts.tech(id)
			if me.tech_ready(id) and dist <= d.range:
				me.want_enemy_tech = id
				break
	else:
		for key in priority:
			var id := me.slot_tech(key)
			if id == "":
				continue
			var d := Arts.tech(id)
			if not me.tech_ready(id) or (me.qi - d.get("qi", 0) < p.qi_floor and d.slot != "divine"):
				continue
			if not sensible(id, d, dist, target):
				if String(d.slot) == "skill" and id != "heal" and dist > float(d.get("range", 0.0)) and float(d.get("range", 0.0)) > 0.0 and sensible(id, d, float(d.range) * 0.8, target):
					_close_in = float(d.range) * 0.8   # the art is ready but does not reach: step in
				continue
			_press(key)
			break
		# M1b.2: awakened talent skills (V / B / N) when they make sense
		if mode == "player" and me.want_tech < 0 and not me.want_divine and not me.want_mystic:
			for i in me.talent_skills.size():
				var tid := String(me.talent_skills[i][0])
				if tid == "" or not me.tech_ready(tid):
					continue
				var td := Arts.tech(tid)
				if _talent_sensible(td, dist):
					me.want_talent = i
					break
				if String(td.get("kind", "")) in ["shock", "aura", "ring", "zone", "strike"]:
					_close_in = float(td.get("range", 260.0)) * 0.7   # step in to use a close-range talent
	# 5. spacing + strafe (companion commands change spacing)
	var want: float = pref_range * (p.range_mult if mode != "enemy" else 1.0)
	if _close_in > 0.0:
		want = minf(want, _close_in)
		_close_in = 0.0
	if mode == "companion" and me.command == "fallback":
		want *= 1.6
	var mv := Vector2.ZERO
	if dist > want + 50.0:
		mv += to
	elif dist < want - 70.0:
		mv -= to
	mv += to.orthogonal() * _strafe * (0.75 if dist < want + 120.0 else 0.25)
	if mode == "companion" and me.command == "guard" and w.player and w.player != me:
		var gd: float = me.position.distance_to(w.player.position)
		if gd > 220.0:
			mv = (w.player.position - me.position).normalized() + mv * 0.3
	me.move = mv.normalized()
	var nudge: Vector2 = me.world.avoid_props(me.position, me.move, me.radius)
	if nudge != Vector2.ZERO:
		me.move = (me.move + nudge * 1.2).normalized()
	# 6. basic attack
	var reach: float = float(me.basic_spec.get("speed", 0.0)) * float(me.basic_spec.get("life", 0.0)) + float(me.basic_spec.get("offset", 0.0)) + 40.0
	if not me.basic_spec.is_empty() and dist <= maxf(reach, 120.0):
		me.want_basic = true

# ------------------------------------------------------------------ M1b.2c 1.3a: auto-dodge telegraphs and lanes
## Walking out has to beat the landing time by this buffer; otherwise auto-battle dashes (Space).
const DODGE_BUFFER := 0.12
## Fixed direction samples for picking an escape (no RNG, so the result stays deterministic).
const DODGE_DIRS := 16
## M1b.2c 1.3b: lanes: prefer sidestepping across the lane over running along it.
const DODGE_LANE_PEN := 45.0

## Auto-battle escape: when the actor overlaps a hostile zone (telegraph strike, ground hazard, or a fast
## lane: lunge/charge/dive/boulder wind-up or a live projectile's path), takes over its movement for this
## frame: picks the shortest exit that clears every overlapping zone (16 fixed directions, preferring the
## way toward the target, open ground, the arena centre and a sidestep across a lane), walks when the walk
## fits before the strike lands, and dashes when it does not. Returns true when it moved the actor.
func _dodge_zones(zones: Array) -> bool:
	var p: Vector2 = me.position
	var inside: Array = []
	var land_t := INF
	var live_now := false
	for z in zones:
		if _zone_contains(z, p):
			inside.append(z)
			var zl: float = float(z.land)
			if zl <= 0.0:
				live_now = true
			else:
				land_t = minf(land_t, zl)
	if inside.is_empty():
		return false
	var tgt: Actor = target if target != null and is_instance_valid(target) and target.alive() else _pick_target()
	var toward := Vector2.ZERO
	if tgt != null:
		toward = (tgt.position - p).normalized()
	elif me.world.arena_radius > 0.0:
		var cd: Vector2 = me.world.arena_center - p
		if cd.length() > 1.0:
			toward = cd.normalized()   # no enemy in sight (tribulation waves): drift back toward the middle
	var pull := 28.0                  # tie-break only: the shortest exit always wins when it is clearly shorter
	var best_dir := Vector2.ZERO
	var best_s := INF
	var best_score := INF
	for k in DODGE_DIRS:
		var dir := Vector2.RIGHT.rotated(TAU * float(k) / float(DODGE_DIRS))
		var s := 0.0
		var ok := true
		for z in inside:
			var ex := _zone_exit(p, dir, z)
			if ex < 0.0:
				ok = false
				break
			s = maxf(s, ex)
		if not ok:
			continue
		s += 1.0   # a hair past the boundary
		var pen := _exit_penalty(p + dir * s, zones)
		if pen >= 1e6:
			continue   # that exit lands inside another zone
		var lane_pen := 0.0
		for z in inside:
			if z.has("lane"):
				var axis: Vector2 = (z.b - z.a).normalized()
				lane_pen = maxf(lane_pen, absf(dir.dot(axis)))
		var score := s + pen - pull * dir.dot(toward) + DODGE_LANE_PEN * lane_pen
		if score < best_score:
			best_score = score
			best_dir = dir
			best_s = s
	if best_dir == Vector2.ZERO:
		# every sampled exit is blocked (penned in by zones): walk straight away from the first zone
		var z0: Dictionary = inside[0]
		best_dir = (p - _zone_point(z0, p)).normalized()
		if best_dir == Vector2.ZERO and z0.has("lane"):
			best_dir = (z0.b - z0.a).normalized().orthogonal()   # standing on the lane's centre line
		if best_dir == Vector2.ZERO:
			best_dir = Vector2.RIGHT
		best_s = 0.0
	me.move = best_dir
	var spd := _walk_speed()
	var walk_t := (best_s / spd) if spd > 0.0 else INF
	if (live_now or spd <= 0.0 or walk_t >= land_t - DODGE_BUFFER) and _can_dash():
		me.want_move_art = true   # Space: dash out (also cancels a cast; the actor ignores it in ult/dash)
	return true

## M1b.2c 1.3b: zone shapes. A disc zone has {pos, r}; a lane zone is a capsule around segment a-b with
## radius r ({lane: true}). Point, nearest-point and exit tests work for both.
func _zone_point(z: Dictionary, p: Vector2) -> Vector2:
	if not z.has("lane"):
		return z.pos
	var a: Vector2 = z.a
	var ab: Vector2 = (z.b as Vector2) - a
	var l2: float = ab.length_squared()
	if l2 < 0.0001:
		return a
	return a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0)

func _zone_contains(z: Dictionary, p: Vector2) -> bool:
	var r: float = float(z.r)
	if z.has("lane"):
		return p.distance_squared_to(_zone_point(z, p)) < r * r
	return p.distance_squared_to(z.pos) < r * r

## Distance along `dir` from `p` (inside the zone) to its far edge (>= 0); -1 if the ray never enters it.
func _zone_exit(p: Vector2, dir: Vector2, z: Dictionary) -> float:
	if not z.has("lane"):
		return _ray_exit(p, dir, z.pos, float(z.r))
	var iv: Vector2 = _ray_capsule(p, dir, z.a, z.b, float(z.r))
	if iv.x > iv.y:
		return -1.0
	return maxf(0.0, iv.y)

## Distance along `dir` from `p` to the far edge of the disc (c, r); -1 if the ray never enters it.
## Used while `p` is inside the disc, where it is always >= 0.
func _ray_exit(p: Vector2, dir: Vector2, c: Vector2, r: float) -> float:
	var w: Vector2 = p - c
	var u: float = w.dot(dir)
	var disc: float = u * u - (w.length_squared() - r * r)
	if disc < 0.0:
		return -1.0
	return maxf(0.0, -u + sqrt(disc))

## Ray vs capsule (segment a-b thickened by r): Vector2(t_enter, t_exit) along `dir`; t_enter > t_exit = miss.
func _ray_capsule(p: Vector2, dir: Vector2, a: Vector2, b: Vector2, r: float) -> Vector2:
	var ab: Vector2 = b - a
	var l: float = ab.length()
	if l < 0.001:
		return _ray_circle(p, dir, a, r)
	var lo := INF
	var hi := -INF
	var u: Vector2 = ab / l
	var w: Vector2 = p - a
	var sp: float = w.dot(u)
	var su: float = dir.dot(u)
	var perp := Vector2(-u.y, u.x)
	var qp: float = w.dot(perp)
	var qu: float = dir.dot(perp)
	# side slab: |qp + t*qu| <= r and 0 <= sp + t*su <= l
	var slo := -INF
	var shi := INF
	var ok := true
	if absf(qu) < 0.000001:
		if absf(qp) > r:
			ok = false
	else:
		var ta: float = (-r - qp) / qu
		var tb: float = (r - qp) / qu
		slo = maxf(slo, minf(ta, tb))
		shi = minf(shi, maxf(ta, tb))
	if ok:
		if absf(su) < 0.000001:
			if sp < 0.0 or sp > l:
				ok = false
		else:
			var tc: float = (0.0 - sp) / su
			var td: float = (l - sp) / su
			slo = maxf(slo, minf(tc, td))
			shi = minf(shi, maxf(tc, td))
	if ok and slo <= shi:
		lo = minf(lo, slo)
		hi = maxf(hi, shi)
	# end caps: cap a where s(t) <= 0, cap b where s(t) >= l
	var ca: Vector2 = _ray_circle(p, dir, a, r)
	if ca.x <= ca.y:
		var ra: Vector2 = _clip_le(ca.x, ca.y, sp, su)
		if ra.x <= ra.y:
			lo = minf(lo, ra.x)
			hi = maxf(hi, ra.y)
	var cb: Vector2 = _ray_circle(p, dir, b, r)
	if cb.x <= cb.y:
		var rb: Vector2 = _clip_le(cb.x, cb.y, l - sp, -su)
		if rb.x <= rb.y:
			lo = minf(lo, rb.x)
			hi = maxf(hi, rb.y)
	if lo > hi:
		return Vector2(1.0, -1.0)
	return Vector2(lo, hi)

## Ray vs circle on the infinite line: Vector2(t_enter, t_exit); t_enter > t_exit = miss.
func _ray_circle(p: Vector2, dir: Vector2, c: Vector2, r: float) -> Vector2:
	var w: Vector2 = p - c
	var b: float = w.dot(dir)
	var disc: float = b * b - (w.length_squared() - r * r)
	if disc < 0.0:
		return Vector2(1.0, -1.0)
	var sq: float = sqrt(disc)
	return Vector2(-b - sq, -b + sq)

## Intersect [lo, hi] with c0 + t*c1 <= 0; an empty interval comes back with x > y.
func _clip_le(lo: float, hi: float, c0: float, c1: float) -> Vector2:
	if absf(c1) < 0.000001:
		if c0 <= 0.0:
			return Vector2(lo, hi)
		return Vector2(1.0, -1.0)
	var t: float = -c0 / c1
	if c1 > 0.0:
		hi = minf(hi, t)
	else:
		lo = maxf(lo, t)
	return Vector2(lo, hi)

## Cost of exiting at `q`: huge if another zone sits there, smaller near the arena edge, the map border
## or a solid prop, so escapes prefer open ground.
func _exit_penalty(q: Vector2, zones: Array) -> float:
	var w = me.world
	for z in zones:
		if _zone_contains(z, q):
			return 1e6
	var pen := 0.0
	if w.prop_at(q, me.radius + 4.0) >= 0:
		pen += 400.0
	if w.arena_radius > 0.0:
		var e: Vector2 = q - w.arena_center
		if Vector2(e.x, e.y * 1.45).length() > w.arena_radius - me.radius - 20.0:
			pen += 200.0
	var b: Rect2 = w.bounds
	var m := me.radius + 20.0
	if q.x < b.position.x + m or q.x > b.end.x - m or q.y < b.position.y + m + 40.0 or q.y > b.end.y - m:
		pen += 200.0
	return pen

## How fast the actor can walk right now; 0.0 when it cannot walk at all (cast, ult, stunned, dashing...).
func _walk_speed() -> float:
	if me.disabled() or me.root_t > 0.0 or me.state in ["cast", "ult", "hit", "stun", "dash", "dead"]:
		return 0.0
	var spd: float = me.speed
	if me.slow_t > 0.0:
		spd *= 0.5
	spd *= 1.0 - minf(me.chill, 4) * 0.1
	if me.state == "attack":
		spd *= 0.65
	return spd

## Whether the actor can start a dash right now (same conditions actor._intents() checks; a cast is allowed).
func _can_dash() -> bool:
	return me.stamina >= 1.0 and not me.disabled() and me.state not in ["dash", "ult", "hit", "stun", "dead"]

## Normal movement (when not standing in a zone) must never walk into one that is or will still be
## dangerous when the actor gets there. Slides around it along the tangent that keeps heading forward,
## or stands still if both sides are blocked; normal behaviour resumes when the zone is gone.
func _zone_move_guard(zones: Array) -> void:
	var mv: Vector2 = me.move
	if mv.length() < 0.05:
		return
	var spd := _walk_speed()
	if spd <= 0.0:
		return
	var p: Vector2 = me.position
	var dir: Vector2 = mv.normalized()
	var block := _blocking_zone(p, dir, spd, zones)
	if block.is_empty():
		return
	var n: Vector2 = p - _zone_point(block, p)
	if n.length_squared() < 1.0:
		n = dir
	if block.has("lane") and absf(n.normalized().dot((block.b - block.a).normalized())) > 0.99:
		n = (block.b - block.a).normalized().orthogonal()   # on the lane's centre line: slide out sideways
	n = n.normalized()
	var t := n.orthogonal()
	if t.dot(dir) < 0.0:
		t = -t
	for side in [1.0, -1.0]:
		var detour: Vector2 = (t * float(side) + n * 0.2).normalized()
		if _blocking_zone(p, detour, spd, zones).is_empty():
			me.move = detour
			return
	me.move = Vector2.ZERO

## First zone the straight path from `p` along `dir` (looking spd * 0.6 s ahead) would enter while it is
## or will be dangerous; {} when the path is clear.
func _blocking_zone(p: Vector2, dir: Vector2, spd: float, zones: Array) -> Dictionary:
	var look: float = maxf(spd * 0.6, 70.0)
	for z in zones:
		var s_enter := 0.0
		var s_exit := 0.0
		if z.has("lane"):
			if _zone_contains(z, p):
				return z   # already inside (the escape step normally handles that first)
			var iv: Vector2 = _ray_capsule(p, dir, z.a, z.b, float(z.r))
			if iv.x > iv.y or iv.y <= 0.0:
				continue   # misses, or the lane lies behind us
			s_enter = iv.x
			s_exit = iv.y
		else:
			var zr: float = float(z.r)
			var w: Vector2 = p - z.pos
			var c: float = w.length_squared() - zr * zr
			if c <= 0.0:
				return z   # already inside (the escape step normally handles that first)
			var b: float = w.dot(dir)
			if b >= 0.0:
				continue   # the disc lies behind us
			var disc: float = b * b - c
			if disc <= 0.0:
				continue
			var sq: float = sqrt(disc)
			s_enter = -b - sq
			s_exit = -b + sq
		if s_exit <= 0.0 or s_enter >= look:
			continue
		var land: float = float(z.land)
		var live: float = float(z.live)
		var t_enter: float = maxf(0.0, s_enter) / spd
		var t_exit: float = minf(look, s_exit) / spd
		if t_exit > maxf(0.0, land - DODGE_BUFFER) and t_enter < land + live:
			return z
	return {}

func _pick_target() -> Actor:
	var w = me.world
	match mode:
		"companion":
			var anchor: Actor = w.player if w.player and w.player != me else me
			if me.command == "focus":
				var t = w.focus_target()
				if t: return t
			if me.command == "guard":
				return w.nearest_target(anchor.position, me.team, 650.0)
			return w.nearest_target(me.position, me.team, 1100.0)
		"summon":
			return w.nearest_target(me.position, me.team, 1200.0)
		"player":
			return w.nearest_target(me.position, me.team, 1e9)
	return w.nearest_target(me.position, me.team, 1e9)

func _swarm(t: Actor, dist: float) -> void:
	me.aggro = true
	var to := (t.position - me.position).normalized()
	# light separation from a few neighbours (cheap, staggered)
	var sep := Vector2.ZERO
	if int(me.clock * 60.0) % 3 == 0:
		var n := 0
		for a in me.world.actors:
			if a == me or a.kind != "swarm" or not a.alive():
				continue
			var d: Vector2 = me.position - a.position
			if d.length_squared() < 70.0 * 70.0 and d.length_squared() > 0.01:
				sep += d.normalized()
				n += 1
				if n >= 4:
					break
	me.move = (to + sep * 0.6).normalized()
	var nudge2: Vector2 = me.world.avoid_props(me.position, me.move, me.radius)
	if nudge2 != Vector2.ZERO:
		me.move = (me.move + nudge2 * 1.2).normalized()
	for id in me.enemy_techs:
		if me.tech_ready(id) and dist <= Arts.tech(id).range:
			me.want_enemy_tech = id
			break

func _pack_aggro() -> void:
	var pk = me.get_meta("pack", -1)
	for a in me.world.actors:
		if a.team == me.team and a.get_meta("pack", -2) == pk:
			a.aggro = true

func _boss_logic() -> void:
	if me.kind != "boss":
		return
	var t: String = me.get_meta("type", "")
	if _boss_phase == 1 and me.hp < me.max_hp * 0.5:
		_boss_phase = 2
		if t == "elder":
			me.enemy_techs = ["slam", "ring16", "ring12", "fan7"]
			me.world.add_text(me.hit_center() + Vector2(0, -150), "The elder's blood boils!", Color(1, 0.3, 0.4), 34)
		elif t == "wolf_king":
			me.enemy_techs = ["summon_cubs", "stomp", "howl_wave", "sweep"]
			me.world.add_text(me.hit_center() + Vector2(0, -220), "The Wolf King rages!", Color(0.8, 0.9, 1.0), 36)
		me.cds.clear()
	# one all-around ultimate per fight, below 30% HP (design rule 06c §11.1)
	if me.hp < me.max_hp * 0.3 and not me.get_meta("ult_used", false):
		var ult := "spiral" if t == "elder" else ("moon_spiral" if t == "wolf_king" else "")
		if ult != "" and not me.busy():
			me.set_meta("ult_used", true)
			me.want_enemy_tech = ult
			me.world.add_text(me.hit_center() + Vector2(0, -190), Arts.tech(ult).name + "!", Color(1, 0.85, 0.5), 40)

func _stress_pattern() -> void:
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
	for i in b.count:
		if b.team[i] == me.team or b.delay[i] > 0.35:
			continue
		if mode == "player":
			# M1b.2c 1.3b: fast lanes (charge/lunge/dive/boulder) go through the danger-zone dodge, not this gambit
			var bm = b.meta[i]
			if bm != null and CombatWorld.LANE_TECH.has(String(bm.get("tech", ""))):
				continue
		var to_me: Vector2 = c - b.pos[i]
		var d2 := to_me.length_squared()
		if d2 > 260.0 * 260.0:
			continue
		var v: Vector2 = b.vel[i]
		if v.length_squared() < 1.0:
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

## M1b.2c: first quick-item slot with a healing item still in stock and not on cooldown (neither a pill's
## heal-over-time nor the item cooldown running). -1 when none is usable.
func _heal_slot() -> int:
	if me.heal_left > 0.0 or me.item_cd > 0.0:
		return -1
	for i in me.items.size():
		var it: Dictionary = me.items[i]
		if int(it.get("count", 0)) > 0 and String(it.get("id", "")) in HEAL_ITEMS:
			return i
	return -1

func _cond(g: Dictionary, dist: float) -> bool:
	match g.cond:
		"always": return true
		"hp_below": return me.hp / me.max_hp * 100.0 < float(g.value)
		"qi_above": return me.qi / me.max_qi * 100.0 > float(g.value)
		"enemy_close": return dist < float(g.value) + 60.0
		"enemy_far": return dist > float(g.value) + 300.0
		"bullets_near": return _react <= 0.0 and _threat_dir() != Vector2.ZERO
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
		"ward":
			if me.qi > 10.0:
				_ward_t = 0.35
				me.ward_held = true
				return true
			return false
		"retreat":
			me.move = -to
			return true
		"basic":
			me.want_basic = true
			return false
		"item0":
			var heal_slot := _heal_slot()
			if heal_slot >= 0:
				me.want_item = heal_slot
			return false   # keep acting this frame
	var id := me.slot_tech(action)
	if id != "" and me.tech_ready(id):
		_press(action)
		return true
	return false

## M1b.2c (your answer: hold the ultimate): the hero's ultimate locks it for ~0.7 s, longer than a serpent
## lunge needs from wind-up to impact (~0.44 s). In auto-battle, do not start it while a hostile with a fast
## lane attack (lunge / charge / dive / boulder) is within that attack's reach and could start it during the
## lock (its cooldown ends within ULT_HOLD_WINDOW). Manual play is never held.
const ULT_HOLD_TECHS := ["lunge", "charge", "dive", "boulder"]
const ULT_HOLD_WINDOW := 0.9
const ULT_HOLD_MARGIN := 120.0
func _ult_threat() -> bool:
	for e in me.world.hostile_actors(me.team):
		if not e.alive() or e.disabled():
			continue
		for id in e.enemy_techs:
			if not ULT_HOLD_TECHS.has(id):
				continue
			var d := Arts.tech(id)
			var reach: float = float(d.get("range", 300.0)) + ULT_HOLD_MARGIN
			if e.position.distance_to(me.position) <= reach and float(e.cds.get(id, 0.0)) <= ULT_HOLD_WINDOW:
				return true
			if e.state == "cast" and String(e._cast_id) == id and e.position.distance_to(me.position) <= reach:
				return true   # already winding up
	return false

func _press(key: String) -> void:
	match key:
		"divine":
			if mode == "player" and _ult_threat():
				return   # hold the ultimate: a lunge could land while it locks you
			me.want_divine = true
		"mystic": me.want_mystic = true
		"t0": me.want_tech = 0
		"t1": me.want_tech = 1
		"t2": me.want_tech = 2
		"t3": me.want_tech = 3

func _talent_sensible(d: Dictionary, dist: float) -> bool:
	match String(d.get("kind", "")):
		"passive": return false
		"heal": return me.hp < me.max_hp * 0.55
		"buff": return dist < 700.0
		"shock", "aura", "ring", "zone": return dist < float(d.get("range", 300.0)) + 40.0
		"aura_heal": return me.hp < me.max_hp * 0.8
	return dist <= float(d.get("range", 600.0))

func sensible(id: String, d: Dictionary, dist: float, t) -> bool:
	match id:
		"qi_barrier": return me.shield <= 0.0 and dist < 700.0
		"heal": return me.hp < me.max_hp * 0.6
		"spike": return t.stun_t <= 0.0 and dist <= d.range
		"frost_ring": return dist < 330.0
		"ink_domain": return dist < 450.0
		"summon_beast": return dist < 900.0
	return float(d.get("range", 0.0)) == 0.0 or dist <= float(d.range)
