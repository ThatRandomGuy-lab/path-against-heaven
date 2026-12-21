extends SceneTree
## M1b.2c 1.3a: auto-battle dodges hostile telegraphed strikes and ground hazards, dashing when walking
## out would be too slow. Only hostile zones (team != own); manual play and enemy brains are untouched.
## (a) 20-seed tribulation waves: lightning hits drop from the 705-hit baseline to <= 211 (>= 70% fewer).
## (b) Rogue Elder slam: the auto hero leaves the circle before it lands in most seeds.
## (c) Venom Serpent spit: the auto hero barely spends any of the poison puddle's life inside it.
## (d) The same seed run twice gives the identical result (the dodge step uses no RNG).
## (e) Long warning -> walks out; short warning -> dashes out (Space); team-0 strikes are ignored;
##     manual play does not dodge.
var fails := 0
const DT := 1.0 / 60.0
const TRIAL_SEEDS := 20
const BASE_HITS := 705        # measured baseline before this task (20 seeds 101-120, reviewer's run)
const MAX_HITS := 211         # acceptance: at least 70% fewer lightning hits
const SLAM_SEEDS := 10
const PUDDLE_SEEDS := 5

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

## A Life at Qi Condensation 15 with neutral attributes and no talents, only used for tribulation_opts().
func trib_life(sdv: int) -> Life:
	var lr := RandomNumberGenerator.new()
	lr.seed = sdv
	var root := Cultivation.roll_root("genius", lr)
	var cv := Cultivator.create("Auto", "male", "genius", root, "choice", "cultivator", "choose", lr,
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
	check(wa.hero.position.distance_to(p0) > 60.0, "long warning: hero moved out (%.0f px)" % wa.hero.position.distance_to(p0))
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

func _initialize() -> void:
	_test_tribulation()
	_test_slam()
	_test_puddle()
	_test_determinism()
	_test_walk_dash_manual()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
