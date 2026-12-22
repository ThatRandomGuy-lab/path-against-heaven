extends SceneTree
## M1b.2c 1.3a: auto-battle dodges hostile telegraphed strikes and ground hazards, dashing when walking
## out would be too slow. Only hostile zones (team != own); manual play and enemy brains are untouched.
## (a) 20-seed tribulation waves: lightning hits drop from the 705-hit baseline to <= 211 (>= 70% fewer).
## (b) Rogue Elder slam: the auto hero leaves the circle before it lands in most seeds.
## (c) Venom Serpent spit: the auto hero barely spends any of the poison puddle's life inside it.
## (d) The same seed run twice gives the identical result (the dodge step uses no RNG).
## (e) Long warning -> walks out; short warning -> dashes out (Space); team-0 strikes are ignored;
##     manual play does not dodge.
## M1b.2c 1.3b: the same danger-zone dodge covers fast lanes (capsule zones): ape boulders (heavy
## projectiles) and boar charge / serpent lunge / hawk dive (lunging beasts), forecast during the wind-up
## and swept along a live hit projectile. (f) 8 seeds x 4 forced attacks per beast: hits vs the measured
## 1.3a baseline; (g) a lunge wind-up creates one lane and the hero steps out before release; (h) manual
## play still takes lanes; (i) enemy brains ignore danger zones; (j) lanes are deterministic.
##   Baseline (1.3a) -> after, 32 attacks each: boulder 5 -> 0, dive 8 -> 0, charge 7 -> 0, lunge 15 -> 9.
##   The 9 lunge hits all land while the hero is locked in its own 0.7 s ultimate (impact at ~0.44 s); when
##   the hero is free no lunge lands. See _test_lanes for the full numbers and reasoning.
var fails := 0
const DT := 1.0 / 60.0
const TRIAL_SEEDS := 20
const BASE_HITS := 705        # measured baseline before this task (20 seeds 101-120, reviewer's run)
const MAX_HITS := 211         # acceptance: at least 70% fewer lightning hits
const SLAM_SEEDS := 10
const PUDDLE_SEEDS := 5
## 1.3b: controlled 1v1 vs a passive dummy casting one beast technique (fixed seeds/geometry/cadence).
const LANE_SEEDS := 8
const LANE_ATTACKS := 4
const LANE_CFG := {
	"boulder": {"beast": "ape", "dist": 330.0, "window": 2.5, "gap": 1.4},
	"dive": {"beast": "hawk", "dist": 360.0, "window": 2.0, "gap": 2.6},
	"charge": {"beast": "boar", "dist": 230.0, "window": 2.2, "gap": 2.6},
	"lunge": {"beast": "serpent", "dist": 210.0, "window": 1.8, "gap": 1.8},
}
## Hits taken by the auto hero on 1.3a (b4a54a6) with the same harness, 8 seeds x 4 attacks = 32 each.
const LANE_BASE := {"boulder": 5, "dive": 8, "charge": 7, "lunge": 15}

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

## A Life at Qi Condensation 15 with neutral attributes and no talents, only used for tribulation_opts().
func trib_life(sdv: int) -> Life:
	var lr := RandomNumberGenerator.new()
	lr.seed = sdv
	var root := Cultivation.roll_root(lr)
	var cv := Cultivator.create("Auto", "male", "xuanji", root, "choice", "cultivator", "choose", lr,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	cv.layer = 15
	var l := Life.new()
	l.c = cv
	l.rng.seed = sdv
	l.slot = "auto_dodge_tmp"
	return l

## One tribulation run: auto hero, huge HP so nothing dies, stops as soon as the lightning waves are over.
## Returns {hits, elapsed, taken, formula, x, y, phase}.
func run_trib(sdv: int) -> Dictionary:
	var o := trib_life(sdv).tribulation_opts()
	o["headless"] = true
	o["seed"] = sdv
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("tribulation", o)
	w.player_auto = true
	w.hero.max_hp = 1e9
	w.hero.hp = 1e12        # bolt damage is 5% of max_hp per hit; the large hp pool keeps the hero alive
	var t := 0.0
	while w.running and t < 90.0 and w.trib_phase < w._trib_waves():
		w.step(DT)
		t += DT
	var taken: float = float(w.hero.stats.taken)
	var per_hit: float = 0.05 * w.hero.max_hp * float(o.get("trib_dmg", 1.0))
	var out := {"hits": w.strike_hits, "elapsed": t, "taken": taken, "formula": roundi(taken / per_hit),
		"x": w.hero.position.x, "y": w.hero.position.y, "phase": w.trib_phase}
	w.queue_free()
	return out

func _test_tribulation() -> void:
	var total := 0
	var total_formula := 0
	var per := []
	for k in TRIAL_SEEDS:
		var r := run_trib(101 + k)
		total += int(r.hits)
		total_formula += int(r.formula)
		per.append(int(r.hits))
	print("tribulation 20 seeds: lightning hits %d (stats.taken formula %d; baseline %d), per seed %s" % [total, total_formula, BASE_HITS, str(per)])
	check(total == total_formula, "strike_hits counter agrees with stats.taken (hits %d, formula %d)" % [total, total_formula])
	check(total <= MAX_HITS, "tribulation (20 seeds 101-120): auto-battle takes %d lightning hits <= %d (baseline %d, %.1f%% fewer)" % [total, MAX_HITS, BASE_HITS, 100.0 * (1.0 - float(total) / float(BASE_HITS))])

## Controlled Rogue Elder slam: the boss brain is removed (passive dummy with huge HP) and the test casts
## its real "slam" technique at the hero every 3 s for 5 casts. Returns {slams, left, hits}.
func run_slam(sdv: int) -> Dictionary:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("duel_elder", {"headless": true, "seed": sdv, "element": "fire", "form": "sword", "companions": 0, "realm": "fe"})
	w.player_auto = true
	w.hero.max_hp = 1e12
	w.hero.hp = 1e12
	w.boss.max_hp = 1e12
	w.boss.hp = 1e12
	w.brains.erase(w.boss)
	var cast_times := [1.0, 4.0, 7.0, 10.0, 13.0]
	var ci := 0
	var slams := 0
	var left_before := 0
	var hits := 0
	var cur_sid := -1
	var cur_hits0 := 0
	var cur_landed := false
	var cur_closed := true
	var t := 0.0
	while t < 15.5:
		if ci < cast_times.size() and t >= cast_times[ci]:
			cur_hits0 = w.strike_hits
			w.cast_tech(w.boss, "slam", w.hero.position)
			cur_sid = -1
			for i in range(w.bullets.count - 1, -1, -1):
				if int(w.bullets.team[i]) != 0 and w.bullets.meta[i].get("telegraph", false):
					cur_sid = int(w.bullets.meta[i].get("sid", 0))
					break
			cur_landed = false
			cur_closed = cur_sid < 0
			slams += 1
			ci += 1
		w.step(DT)
		t += DT
		if not cur_closed:
			var alive := false
			for i in w.bullets.count:
				if int(w.bullets.meta[i].get("sid", 0)) == cur_sid:
					alive = true
					if not cur_landed and float(w.bullets.delay[i]) <= 0.0:
						cur_landed = true
						if w.hero.hit_center().distance_to(w.bullets.pos[i]) > float(w.bullets.radius[i]) + w.hero.radius:
							left_before += 1
					break
			if not alive:
				cur_closed = true
				if w.strike_hits > cur_hits0:
					hits += w.strike_hits - cur_hits0
	var out := {"slams": slams, "left": left_before, "hits": hits, "phase": w.elapsed}
	w.queue_free()
	return out

func _test_slam() -> void:
	var clean_seeds := 0
	var tot_slams := 0
	var tot_left := 0
	var tot_hits := 0
	var per := []
	for k in SLAM_SEEDS:
		var r := run_slam(201 + k)
		tot_slams += int(r.slams)
		tot_left += int(r.left)
		tot_hits += int(r.hits)
		if int(r.slams) > 0 and int(r.hits) == 0 and int(r.left) == int(r.slams):
			clean_seeds += 1
		per.append("%d/%d" % [int(r.left), int(r.slams)])
	print("elder slam: %d/%d seeds clean, slams %d, left before landing %d, hits %d; per seed (left/slams) %s" % [clean_seeds, SLAM_SEEDS, tot_slams, tot_left, tot_hits, str(per)])
	check(clean_seeds >= 8, "elder slam: auto hero leaves the circle before it lands in %d/%d seeds (>= 8)" % [clean_seeds, SLAM_SEEDS])
	check(tot_hits <= 2, "elder slam: total slam hits %d across %d casts (<= 2)" % [tot_hits, tot_slams])

## Controlled Venom Serpent spit: the serpent brain is removed (passive, huge HP) and the test casts its
## real "spit" three times. Counts the time hero spends inside the landed puddle (r) and its keep-out zone.
func run_puddle(sdv: int) -> Dictionary:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("encounter", {"headless": true, "seed": sdv, "element": "fire", "form": "sword", "companions": 0, "realm": "fe",
		"encounter": "hunters", "enemies": [["serpent", 1]], "band": [10, 10], "region": "qinghe"})
	w.player_auto = true
	w.hero.max_hp = 1e12
	w.hero.hp = 1e12
	var sn: Actor = null
	for a in w.actors:
		if String(a.get_meta("type", "")) == "serpent":
			sn = a
	if sn == null:
		w.queue_free()
		return {"active": 1.0, "inside": 1.0, "eff_inside": 1.0, "spits": 0, "x": 0.0}
	w.brains.erase(sn)
	sn.max_hp = 1e12
	sn.hp = 1e12
	sn.position = w.arena_center + Vector2(60, 0)
	w.hero.position = w.arena_center + Vector2(-240, 0)
	var cast_times := [1.0, 7.0, 13.0]
	var ci := 0
	var spits := 0
	var active := 0.0
	var inside := 0.0
	var eff_inside := 0.0
	var t := 0.0
	while t < 19.5:
		if ci < cast_times.size() and t >= cast_times[ci]:
			w.cast_tech(sn, "spit", w.hero.position)
			spits += 1
			ci += 1
		w.step(DT)
		t += DT
		for hz in w.hazards:
			if int(hz.team) != 1 or float(hz.delay) > 0.0:
				continue
			active += DT
			var d: float = w.hero.position.distance_to(hz.pos)
			if d < float(hz.r):
				inside += DT
			if d < float(hz.r) + w.hero.radius + 12.0:
				eff_inside += DT
	var out := {"active": active, "inside": inside, "eff_inside": eff_inside, "spits": spits, "x": w.hero.position.x}
	w.queue_free()
	return out

func _test_puddle() -> void:
	var tot_active := 0.0
	var tot_inside := 0.0
	var tot_eff := 0.0
	var all_spits := 0
	var per := []
	for k in PUDDLE_SEEDS:
		var r := run_puddle(401 + k)
		tot_active += float(r.active)
		tot_inside += float(r.inside)
		tot_eff += float(r.eff_inside)
		all_spits += int(r.spits)
		per.append("%.2f/%.1f" % [float(r.inside), float(r.active)])
	var frac := (tot_inside / tot_active) if tot_active > 0.0 else 1.0
	var eff_frac := (tot_eff / tot_active) if tot_active > 0.0 else 1.0
	print("serpent spit: %d spits over %d seeds, puddle active %.1f s, inside r %.2f s (%.1f%%), inside keep-out %.2f s (%.1f%%); per seed (inside/active) %s" % [all_spits, PUDDLE_SEEDS, tot_active, tot_inside, frac * 100.0, tot_eff, eff_frac * 100.0, str(per)])
	check(all_spits == PUDDLE_SEEDS * 3 and tot_active > 10.0, "poison puddles landed and lasted their life (%.1f s active over %d spits)" % [tot_active, all_spits])
	check(frac <= 0.05, "auto hero spends %.1f%% of the puddle's life inside it (<= 5%%)" % (frac * 100.0))

func _test_determinism() -> void:
	var a := run_trib(105)
	var b := run_trib(105)
	check(a.hits == b.hits and is_equal_approx(float(a.elapsed), float(b.elapsed)) and is_equal_approx(float(a.x), float(b.x)) and is_equal_approx(float(a.y), float(b.y)),
		"tribulation seed 105 twice: identical result (hits %d/%d, x %.2f/%.2f, y %.2f/%.2f)" % [int(a.hits), int(b.hits), float(a.x), float(b.x), float(a.y), float(b.y)])
	var s1 := run_slam(205)
	var s2 := run_slam(205)
	check(s1.left == s2.left and s1.hits == s2.hits, "slam seed 205 twice: identical result (left %d/%d, hits %d/%d)" % [int(s1.left), int(s2.left), int(s1.hits), int(s2.hits)])

## (e) A plain lightning strike centred on the auto hero in a tribulation arena (no enemy target, so the
## hero only moves to dodge): long warning -> walks; short warning -> dashes; team-0 strike -> ignored;
## manual play -> does not dodge.
func strike_world(sdv: int, auto: bool) -> CombatWorld:
	var o := {"headless": true, "seed": sdv, "element": "fire", "form": "sword", "companions": 0, "realm": "fe"}
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("tribulation", o)
	w.player_auto = auto
	w.trib_next = 999.0     # no heaven bolts: only the test's strikes
	w.hero.max_hp = 1e9
	w.hero.hp = 1e12
	return w

func _test_walk_dash_manual() -> void:
	# long warning (0.8 s): walks out, no dash, no hit
	var wa := strike_world(301, true)
	var p0: Vector2 = wa.hero.position
	wa.strike(wa.heaven, wa.hero.position, 90.0, 1.0, Color(0.8, 0.85, 1.0), 0.8, {}, 0.0, true, "", "lightning")
	for f in 78:
		wa.step(DT)
	check(wa.strike_hits == 0, "long warning (0.8 s): auto hero walks out of the telegraph (hits %d)" % wa.strike_hits)
	check(int(wa.hero.stats.dodges) == 0 and wa.hero.stamina > 2.99, "long warning: walking was fast enough, no dash spent (dodges %d, stamina %.2f)" % [int(wa.hero.stats.dodges), wa.hero.stamina])
	check(wa.hero.position.distance_to(p0) > 50.0, "long warning: hero moved out (%.0f px)" % wa.hero.position.distance_to(p0))
	wa.queue_free()
	# short warning (0.22 s): walk would be too slow -> dash (Space), no hit
	var wb := strike_world(302, true)
	var q0: Vector2 = wb.hero.position
	wb.strike(wb.heaven, wb.hero.position, 90.0, 1.0, Color(0.8, 0.85, 1.0), 0.22, {}, 0.0, true, "", "lightning")
	for f in 30:
		wb.step(DT)
	check(wb.strike_hits == 0, "short warning (0.22 s): auto hero dashes out of the telegraph (hits %d)" % wb.strike_hits)
	check(int(wb.hero.stats.dodges) >= 1 and wb.hero.stamina < 2.5, "short warning: hero used its dash (dodges %d, stamina %.2f)" % [int(wb.hero.stats.dodges), wb.hero.stamina])
	check(wb.hero.position.distance_to(q0) > 128.0, "short warning: dash cleared the circle in time (%.0f px in 0.5 s)" % wb.hero.position.distance_to(q0))
	wb.queue_free()
	# player strikes (team 0) are never dodged: the hero stands still
	var wc := strike_world(303, true)
	var r0: Vector2 = wc.hero.position
	wc.strike(wc.hero, wc.hero.position, 90.0, 1.0, Color(0.8, 0.85, 1.0), 0.8, {}, 0.0, true, "", "lightning")
	for f in 60:
		wc.step(DT)
	check(wc.hero.position.distance_to(r0) < 1.0 and int(wc.hero.stats.dodges) == 0, "player's own strike (team 0) is ignored by the auto dodge (moved %.1f px)" % wc.hero.position.distance_to(r0))
	wc.queue_free()
	# manual play: the brain does not run, the hero stays put and is hit
	var wd := strike_world(304, false)
	var s0: Vector2 = wd.hero.position
	wd.strike(wd.heaven, wd.hero.position, 90.0, 1.0, Color(0.8, 0.85, 1.0), 0.5, {}, 0.0, true, "", "lightning")
	for f in 60:
		wd.step(DT)
	check(wd.hero.position.distance_to(s0) < 1.0 and int(wd.hero.stats.dodges) == 0 and wd.strike_hits == 1, "manual play is unchanged: hero does not dodge and takes the hit (hits %d)" % wd.strike_hits)
	wd.queue_free()

## (f-j) M1b.2c 1.3b helpers: the single enemy of `beast` type in an encounter, or null.
func lane_foe(w: CombatWorld, beast: String) -> Actor:
	for a in w.actors:
		if String(a.get_meta("type", "")) == beast:
			return a
	return null

## Controlled 1v1 vs a passive dummy: its brain is removed, it is boss-kind (no stun, no knockback) and its
## HP is huge, so it only does what the test forces: cast `tech` at the auto hero (real wind-up + hit
## bullet). Each attack teleports the pair to the same geometry and a fresh line-up, so only the dodge
## differs. Counts direct hits on the hero (tech_hits) and how many land while the hero is in its own
## ultimate (uncancellable, so no dodge or walk can start). Returns {attacks, hits, ult_hits, x, y}.
func run_lane_seed(sdv: int, tech: String) -> Dictionary:
	var cfg: Dictionary = LANE_CFG[tech]
	var beast := String(cfg.beast)
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("encounter", {"headless": true, "seed": sdv, "element": "fire", "form": "sword", "companions": 0, "realm": "fe",
		"encounter": "hunters", "enemies": [[beast, 1]], "band": [10, 10], "region": "qinghe"})
	w.player_auto = true
	w.hero.max_hp = 1e12
	w.hero.hp = 1e12
	var e := lane_foe(w, beast)
	if e == null:
		w.queue_free()
		return {"attacks": 0, "hits": 0, "ult_hits": 0, "x": 0.0, "y": 0.0}
	w.brains.erase(e)
	e.max_hp = 1e12
	e.hp = 1e12
	e.kind = "boss"
	var c: Vector2 = w.arena_center
	var attacks := 0
	var hits := 0
	var ult_hits := 0
	var retries := 0
	while attacks < LANE_ATTACKS and retries < LANE_ATTACKS * 4:
		for f in int(round(float(cfg.gap) / DT)):
			w.step(DT)
		var guard := 0
		while (e.state in ["cast", "hit", "stun", "dash", "ult", "dead"] or e.disabled() or not w.hero.alive()) and guard < 900:
			w.step(DT)
			guard += 1
		if not w.hero.alive() or not w.running:
			break
		e.position = c + Vector2(100, 0)
		e.vel = Vector2.ZERO
		e.home = e.position
		w.hero.position = e.position + Vector2(-float(cfg.dist), 0)
		w.hero.vel = Vector2.ZERO
		e.cds.clear()
		e.aim = w.hero.hit_center()
		e.want_enemy_tech = tech
		var h0: int = int(w.tech_hits.get(tech, 0))
		w.step(DT)
		e.want_enemy_tech = ""
		if e.state != "cast":
			retries += 1
			continue
		var wt := 0.0
		while wt < float(cfg.window):
			var st: String = w.hero.state
			w.step(DT)
			wt += DT
			var hn: int = int(w.tech_hits.get(tech, 0))
			if hn > h0:
				hits += hn - h0
				if st == "ult":
					ult_hits += hn - h0
				h0 = hn
		attacks += 1
	var out := {"attacks": attacks, "hits": hits, "ult_hits": ult_hits, "x": w.hero.position.x, "y": w.hero.position.y}
	w.queue_free()
	return out

func _test_lanes() -> void:
	for tech in ["boulder", "dive", "charge", "lunge"]:
		var f_hits := 0
		var f_ult := 0
		var f_att := 0
		var f_per := []
		for k in LANE_SEEDS:
			var f_r := run_lane_seed(500 + k * 7, tech)
			f_hits += int(f_r.hits)
			f_ult += int(f_r.ult_hits)
			f_att += int(f_r.attacks)
			f_per.append(int(f_r.hits))
		var f_base: int = int(LANE_BASE[tech])
		print("fast lane %s: %d hits / %d attacks (1.3a baseline %d, %d in ult); per seed %s" % [tech, f_hits, f_att, f_base, f_ult, str(f_per)])
		if tech != "lunge":
			var f_pct: float = 100.0 * (1.0 - float(f_hits) / float(f_base))
			check(f_att == LANE_SEEDS * LANE_ATTACKS and f_hits * 10 <= f_base * 3,
				"fast lane %s: auto takes %d hits (baseline %d, %.0f%% fewer; target >= 70%%)" % [tech, f_hits, f_base, f_pct])
		else:
			# Exception: a lunge hits ~0.44 s after its wind-up starts (0.3 s cast + 0.14 s travel at 210 px),
			# shorter than the hero's own 0.7 s ultimate lock (thunder: 0.5 s cast + 0.2 s); a hero already
			# locked in its ultimate cannot move or dash, so those hits cannot be dodged. Every other lunge is dodged.
			# M1b.2c (your answer): auto now holds its ultimate while a lunge could land during the 0.7 s lock
			check(f_att == LANE_SEEDS * LANE_ATTACKS and f_hits == 0,
				"fast lane lunge: %d hits (baseline %d; %d during the hero's ultimate): auto holds its ultimate while a lunge is due" % [f_hits, f_base, f_ult])

## One lunge wind-up (seed 601): the query returns a lane capsule with the lunge's hit width, the hero
## starts inside it and has moved out across the lane before the serpent releases (while it is still
## winding up), and the lunge then misses.
func _test_lane_zone() -> void:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("encounter", {"headless": true, "seed": 601, "element": "fire", "form": "sword", "companions": 0, "realm": "fe",
		"encounter": "hunters", "enemies": [["serpent", 1]], "band": [10, 10], "region": "qinghe"})
	w.player_auto = true
	w.hero.max_hp = 1e12
	w.hero.hp = 1e12
	var e := lane_foe(w, "serpent")
	w.brains.erase(e)
	e.max_hp = 1e12
	e.hp = 1e12
	e.kind = "boss"
	e.position = w.arena_center + Vector2(100, 0)
	e.vel = Vector2.ZERO
	w.hero.position = e.position + Vector2(-210, 0)
	w.hero.vel = Vector2.ZERO
	e.cds.clear()
	e.aim = w.hero.hit_center()
	e.want_enemy_tech = "lunge"
	w.step(DT)
	e.want_enemy_tech = ""
	check(e.state == "cast", "lane zone: serpent starts its lunge wind-up (state %s)" % e.state)
	var f_lanes := 0
	var f_lane: Dictionary = {}
	for z in w.danger_zones(w.hero):
		if z.has("lane"):
			f_lanes += 1
			f_lane = z
	check(f_lanes == 1 and f_lane.has("lane") and is_equal_approx(float(f_lane.r), 42.0 + w.hero.radius + 12.0),
		"lane zone: lunge wind-up query returns one lane capsule with r %.0f = 42 hit radius + hero radius + 12 margin" % float(f_lane.get("r", 0.0)))
	if f_lanes != 1:
		w.queue_free()
		return
	var f_inside: bool = w.player_brain._zone_contains(f_lane, w.hero.position)
	var f_land: float = float(f_lane.land)
	check(f_inside and f_land > 0.3, "lane zone: hero starts on the lane (inside %s), land %.2f s > 0.3 s wind-up" % [str(f_inside), f_land])
	var f_d0: float = w.player_brain._zone_point(f_lane, w.hero.position).distance_to(w.hero.position)
	for f in 16:
		w.step(DT)
	var f_d1: float = w.player_brain._zone_point(f_lane, w.hero.position).distance_to(w.hero.position)
	check(f_d1 > f_d0 + 30.0 and not w.player_brain._zone_contains(f_lane, w.hero.position),
		"lane zone: auto has stepped out across the lane before release (lane offset %.1f -> %.1f px, cast still winding up: %s)" % [f_d0, f_d1, str(e.state == "cast")])
	for f in 60:
		w.step(DT)
	check(int(w.tech_hits.get("lunge", 0)) == 0, "lane zone: the released lunge misses the hero (hits %d)" % int(w.tech_hits.get("lunge", 0)))
	w.queue_free()

## Manual play: the player brain does not run, so the hero stands still and takes a lunge or a boulder.
func _test_lane_manual() -> void:
	for f_tech in ["lunge", "boulder"]:
		var f_cfg: Dictionary = LANE_CFG[f_tech]
		var f_w := CombatWorld.new()
		root.add_child(f_w)
		f_w.setup("encounter", {"headless": true, "seed": 611, "element": "fire", "form": "sword", "companions": 0, "realm": "fe",
			"encounter": "hunters", "enemies": [[String(f_cfg.beast), 1]], "band": [10, 10], "region": "qinghe"})
		f_w.player_auto = false
		f_w.hero.max_hp = 1e12
		f_w.hero.hp = 1e12
		var f_e := lane_foe(f_w, String(f_cfg.beast))
		f_w.brains.erase(f_e)
		f_e.max_hp = 1e12
		f_e.hp = 1e12
		f_e.kind = "boss"
		f_e.position = f_w.arena_center + Vector2(100, 0)
		f_e.vel = Vector2.ZERO
		f_w.hero.position = f_e.position + Vector2(-float(f_cfg.dist), 0)
		f_w.hero.vel = Vector2.ZERO
		var f_p0: Vector2 = f_w.hero.position
		f_e.cds.clear()
		f_e.aim = f_w.hero.hit_center()
		f_e.want_enemy_tech = f_tech
		f_w.step(DT)
		f_e.want_enemy_tech = ""
		var f_hits := 0
		var f_at_hit := -1.0
		for f in int(round(float(f_cfg.window) / DT)):
			var f_pre: Vector2 = f_w.hero.position
			f_w.step(DT)
			if int(f_w.tech_hits.get(f_tech, 0)) > f_hits:
				f_hits = int(f_w.tech_hits.get(f_tech, 0))
				f_at_hit = f_pre.distance_to(f_p0)
		check(f_hits == 1 and f_at_hit >= 0.0 and f_at_hit < 1.0 and int(f_w.hero.stats.dodges) == 0,
			"manual play is unchanged for %s: hero does not dodge, stays put and takes the hit (hits %d, moved %.2f px, dodges %d)" % [f_tech, f_hits, maxf(0.0, f_at_hit), int(f_w.hero.stats.dodges)])
		f_w.queue_free()

## Enemy brains are unchanged: a boar with its real enemy brain behaves identically whether or not a
## hostile (team 0) telegraphed disc zone sits on top of it — enemies never read the auto dodge zones.
func _test_enemy_brains() -> void:
	var f_res := []
	for f_zone in [false, true]:
		var f_w := CombatWorld.new()
		root.add_child(f_w)
		f_w.setup("encounter", {"headless": true, "seed": 621, "element": "fire", "form": "sword", "companions": 0, "realm": "fe",
			"encounter": "hunters", "enemies": [["boar", 1]], "band": [10, 10], "region": "qinghe"})
		f_w.player_auto = false
		f_w.hero.max_hp = 1e12
		f_w.hero.hp = 1e12
		var f_boar := lane_foe(f_w, "boar")
		f_boar.max_hp = 1e12
		f_boar.hp = 1e12
		f_boar.position = f_w.arena_center + Vector2(220, 0)
		f_boar.home = f_boar.position
		f_w.hero.position = f_w.arena_center + Vector2(-220, 0)
		f_w.brains[f_boar].aggro_all()
		if f_zone:
			f_w.strike(f_w.hero, f_boar.position, 300.0, 0.0, Color(0.8, 0.9, 1.0), 1.0, {}, 0.0, false, "", "lightning")
		for f in 48:
			f_w.step(DT)
		f_res.append({"pos": f_boar.position, "state": f_boar.state, "casts": int(f_boar.stats.casts)})
		f_w.queue_free()
	var f_a: Dictionary = f_res[0]
	var f_b: Dictionary = f_res[1]
	check(int(f_a.casts) >= 1 and f_a.pos == f_b.pos and f_a.state == f_b.state and f_a.casts == f_b.casts,
		"enemy brains are unchanged: a boar with or without a hostile disc zone on it moves and casts identically (casts %d/%d, pos %s/%s)" % [int(f_a.casts), int(f_b.casts), str(f_a.pos), str(f_b.pos)])

func _test_lane_determinism() -> void:
	for tech in ["boulder", "lunge"]:
		var a := run_lane_seed(503, tech)
		var b := run_lane_seed(503, tech)
		check(a.attacks == b.attacks and a.hits == b.hits and a.ult_hits == b.ult_hits and is_equal_approx(float(a.x), float(b.x)) and is_equal_approx(float(a.y), float(b.y)),
			"fast lane %s seed 503 twice: identical result (hits %d/%d, x %.2f/%.2f, y %.2f/%.2f)" % [tech, int(a.hits), int(b.hits), float(a.x), float(b.x), float(a.y), float(b.y)])

## The hold must not starve the ultimate: in a real 60 s fight against two serpents (normal brains, hero with
## huge HP and a full charge), auto still uses its ultimate, and never starts it while a lunge is due.
func _test_ult_not_starved() -> void:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("encounter", {"headless": true, "seed": 77, "element": "fire", "form": "sword", "companions": 0, "realm": "fe",
		"encounter": "hunters", "enemies": [["serpent", 2]], "band": [10, 10], "region": "qinghe"})
	w.player_auto = true
	w.hero.max_hp = 1e12
	w.hero.hp = 1e12
	for e in w.hostile_actors(0):
		e.max_hp = 1e12
		e.hp = 1e12
	var ults := 0
	var bad := 0
	var prev := ""
	for f in int(60.0 / DT):
		w.hero.divine_charge = 100.0
		w.step(DT)
		var st: String = w.hero.state
		if st == "ult" and prev != "ult":
			ults += 1
			for e in w.hostile_actors(0):
				if e.state == "cast" and String(e._cast_id) == "lunge" and e.position.distance_to(w.hero.position) <= 380.0:
					bad += 1
		prev = st
	w.queue_free()
	check(ults >= 3, "the hold does not starve the ultimate: auto used it %d times in 60 s against two serpents" % ults)
	check(bad == 0, "auto never started its ultimate during a nearby lunge wind-up (%d)" % bad)

func _initialize() -> void:
	_test_tribulation()
	_test_slam()
	_test_puddle()
	_test_determinism()
	_test_walk_dash_manual()
	_test_lane_zone()
	_test_lanes()
	_test_lane_manual()
	_test_enemy_brains()
	_test_lane_determinism()
	_test_ult_not_starved()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
