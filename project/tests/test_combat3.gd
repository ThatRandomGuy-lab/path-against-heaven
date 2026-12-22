extends SceneTree
## Combat v2.1 bot: reference-style mechanics.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

## M1b.2c: every technique name under the skill bar fits in two lines at every text size.
func _hud_names() -> void:
	GameSettings.load_once()
	var scale0 := GameSettings.text_scale
	var names: Array = Arts.TECH.values().map(func(t): return String(t.name))
	for form in Arts.FORMS:   # the basic art's box: "Form · Element"
		for el in Arts.ELEMENTS:
			names.append("%s · %s" % [Arts.FORMS[form].name, Arts.ELEMENTS[el].name])
	for sc in [1.4, 1.68, 1.9]:
		GameSettings.text_scale = sc
		var bad := []
		var smaller := []
		for n in names:
			var fit := CombatHud.fit_name(ThemeDB.fallback_font, n)
			var full := CombatHud.scaled(CombatHud.NAME_PX)
			if not fit.fits or (fit.lines as Array).size() > 2 or " ".join(fit.lines) != n or int(fit.px) < ceili(full * CombatHud.NAME_MIN):
				bad.append(n)
			elif int(fit.px) < full:
				smaller.append("%s %d/%d" % [n, int(fit.px), full])
		print("INFO text %d%%: smaller font for %s" % [roundi(sc * 100.0), str(smaller)])
		check(bad.is_empty(), "text %d%%: all %d HUD technique names fit in two lines (%s)" % [roundi(sc * 100.0), names.size(), str(bad)])
	GameSettings.text_scale = scale0

func world(mode: String, sd: int, extra := {}) -> CombatWorld:
	var w := CombatWorld.new()
	root.add_child(w)
	var o := {"headless": true, "seed": sd, "element": "fire", "form": "sword", "companions": 0, "realm": "fe"}
	o.merge(extra, true)
	w.setup(mode, o)
	return w

func steps(w: CombatWorld, secs: float) -> void:
	var t := 0.0
	while t < secs and w.running:
		w.step(1.0 / 60.0)
		t += 1.0 / 60.0

func _initialize() -> void:
	# 1. nothing fires by itself
	var w := world("duel_rival", 9)
	steps(w, 4.0)
	check(w.hero.stats.casts == 0 and w.hero.swords.all(func(s): return s.out <= 0.0), "idle hero: no techniques or flying swords fire by themselves")
	w.hero.loadout().auto["t0"] = true
	w.hero.position = w.actors[1].position + Vector2(-300, 0)
	steps(w, 2.0)
	check(w.hero.stats.casts > 0, "Auto ON for the RMB slot: it fires when ready")
	w.queue_free()
	# 2. ward: perfect timing neutralizes, late ward absorbs
	w = world("duel_rival", 10)
	var h := w.hero
	h.ward_held = true
	steps(w, 0.05)
	var hp0 := h.hp
	w.bullets.spawn(h.hit_center() + Vector2(60, 0), Vector2(-900, 0), 14, 30, 1, 0, Color.RED, 1.0, 1, {"fx": {}, "owner": null, "knock": 0.0})
	steps(w, 0.1)
	check(h.stats.neutralized == 1 and h.hp == hp0, "ward raised just before the hit: Neutralize (no damage)")
	steps(w, 0.5)
	hp0 = h.hp
	w.bullets.spawn(h.hit_center() + Vector2(60, 0), Vector2(-900, 0), 14, 30, 1, 0, Color.RED, 1.0, 1, {"fx": {}, "owner": null, "knock": 0.0})
	steps(w, 0.1)
	check(h.hp < hp0 and hp0 - h.hp <= 30 * 0.31, "late ward absorbs 70%% (took %.1f of 30)" % (hp0 - h.hp))
	h.ward_held = false
	# 3. quick items
	var c0: int = h.items[0].count
	h.hp = 100.0
	h.want_item = 0
	steps(w, 0.05)
	h.want_item = -1
	steps(w, 3.0)
	check(h.items[0].count == c0 - 1 and h.hp > 150.0, "Vitality Pill heals over time and is consumed (hp %d)" % h.hp)
	# 4. divine art charge
	h.divine_charge = 0.0
	h.add_charge(100.0)
	h.aim = w.actors[1].hit_center()
	h.want_divine = true
	steps(w, 0.05)
	h.want_divine = false
	check(h.divine_charge == 0.0 and h.stats.casts > 0, "full divine charge: R casts the divine art and empties the meter")
	w.queue_free()
	# 5. flee chance and outcome
	w = world("map", 11)
	for a in w.actors:
		if a.get_meta("pack", -1) == 0: a.aggro = true
	var ch := w.flee_chance(w.hero)
	print("flee chance vs wolf pack: %.2f" % ch)
	check(ch > 0.05 and ch < 0.95, "flee chance is computed from speed and realm")
	w.hero.realm_tier = 1.0
	check(w.flee_chance(w.hero) < ch, "being below the enemy realm lowers the flee chance")
	w.queue_free()
	# 6. hero falls: with companions = rescued/captured, alone = defeat
	w = world("duel_elder", 12, {"companions": 2})
	w.hero.hp = 1.0
	w.hero.take_hit(50.0, w.hero.position + Vector2(50, 0), 0.0, {}, null)
	check(w.result in ["rescued", "captured"], "hero falls with companions alive -> companions try to flee with you (%s)" % w.result)
	w.queue_free()
	w = world("duel_elder", 13)
	w.hero.hp = 1.0
	w.hero.take_hit(50.0, w.hero.position + Vector2(50, 0), 0.0, {}, null)
	check(w.result == "defeat", "hero falls alone -> defeat")
	w.queue_free()
	# 7. calligraphy combo glyphs
	w = world("duel_rival", 14)
	w.actors[1].max_hp = 1e6; w.actors[1].hp = 1e6
	w.actors[1].speed = 0.0
	w.brains[w.actors[1]].dodge_chance = 0.0
	w.hero.position = w.actors[1].position + Vector2(-200, 0)
	w.hero.want_basic = true
	w.hero.aim = w.actors[1].hit_center()
	for f in 300:
		w.hero.aim = w.actors[1].hit_center()
		w.step(1.0 / 60.0)
	check(w.combo_glyphs >= 1, "5th/9th consecutive basic hits stamp calligraphy glyphs (%d)" % w.combo_glyphs)
	w.queue_free()
	# 8. domain + summon
	w = world("duel_rival", 15)
	var foe: Actor = w.actors[1]
	w.hero.position = foe.position + Vector2(-200, 0)
	w.cast_tech(w.hero, "ink_domain", foe.position)
	steps(w, 0.2)
	check(w.domains.size() == 1 and foe.slow_t > 0.0 and w.hero.domain_buff, "ink domain buffs you and slows enemies inside")
	w.cast_tech(w.hero, "summon_beast", foe.position)
	var summons := w.actors.filter(func(a): return a.kind == "summon")
	check(summons.size() == 1 and summons[0].team == 0, "spirit wolf summon fights on your side")
	steps(w, 13.0)
	check(summons[0].alive() == false, "summon expires after its duration")
	w.queue_free()
	# 9. companions + commands
	w = world("duel_rival", 16, {"companions": 3})
	check(w.party.size() == 4, "up to 3 companions join the fight")
	w.command_companions("guard")
	check(w.party[1].command == "guard", "F2 Guard Me reaches companions")
	w.take_over()
	check(w.player == w.party[1], "G Take Over switches control to a companion")
	w.queue_free()
	# 10. duels across builds (auto-battle, with 0 companions)
	for build in [["fire", "sword"], ["lightning", "finger"], ["water", "spell"], ["earth", "palm"]]:
		var wins := 0
		var tsum := 0.0
		for s in 4:
			var wd := world("duel_rival", 200 + s, {"element": build[0], "form": build[1]})
			wd.player_auto = true
			var r := wd.simulate(150.0)
			if r == "victory": wins += 1
			tsum += wd.elapsed
			wd.queue_free()
		print("duel %s+%s: win %d/4 avg %.1fs" % [build[0], build[1], wins, tsum / 4.0])
	# 11. Wolf King: party fight, swarm summons, phase 2
	for sd in [5, 6]:
		var wk := world("map", sd, {"companions": 2})
		for i in wk.party.size():
			wk.party[i].position = wk.boss.position + Vector2(-500 + i * 60, 260)
		wk.player_auto = true
		var peak_swarm := 0
		var phase2 := false
		var t := 0.0
		while t < 240.0 and wk.running:
			wk.step(1.0 / 60.0)
			t += 1.0 / 60.0
			peak_swarm = maxi(peak_swarm, wk.actors.filter(func(a): return a.kind == "swarm" and a.alive()).size())
			if "moon_spiral" in wk.boss.enemy_techs: phase2 = true
			if not wk.boss.alive(): break
		print("wolf king seed %d: %s at %.0fs, boss hp %d, hero hp %d, peak swarm %d, phase2 %s, radial ultimates %d" % [sd,
			"boss down" if not wk.boss.alive() else wk.result, t, wk.boss.hp, wk.hero.hp, peak_swarm, phase2, wk.boss_ultimates])
		check(wk.boss_ultimates <= 1, "boss uses its all-around ultimate at most once (seed %d)" % sd)
		check(peak_swarm >= 10, "Wolf King summons a swarm (seed %d)" % sd)
		wk.queue_free()
	# 11b. elder: aimed attacks, one radial ultimate below 30%
	var we := world("duel_elder", 21, {"companions": 1})
	we.player_auto = true
	we.simulate(200.0)
	print("elder duel: %s at %.0fs, radial ultimates %d" % [we.result, we.elapsed, we.boss_ultimates])
	check(we.boss_ultimates <= 1, "elder uses Blood Lotus Bloom at most once")
	we.queue_free()
	# 11c. allies: nobody joins by default; a friend nearby joins when things get serious
	var wa := world("map", 22)
	check(wa.party.size() == 1, "no companions unless invited")
	wa.queue_free()
	var wf := world("duel_rival", 23, {"situational": "friend"})
	check(wf.party.size() == 1, "friend not there at the start")
	wf.hero.hp = wf.hero.max_hp * 0.4
	steps(wf, 0.1)
	check(wf.party.size() == 2 and wf.party[1].fname.begins_with("Han Ze"), "situational help: a friend nearby joins when you are in trouble")
	wf.queue_free()
	# 11d. M0e: bodies vanish, props block projectiles and movement, projectile art follows form × element
	var wd := world("map", 24)
	var wolf: Actor = null
	for a in wd.actors:
		if a.get_meta("type", "") == "wolf": wolf = a; break
	wolf.take_hit(1e6, wolf.position + Vector2(50, 0), 0.0, {}, null)
	steps(wd, 1.5)
	check(not wolf.visible, "defeated enemies dissolve and leave the field")
	var pine := -1
	for k in wd.props.size():
		if wd.props[k].name == "ink_pine": pine = k; break
	var pp: Vector2 = wd.props[pine].pos
	var before := wd.bullets.count
	wd.bullets.spawn(pp + Vector2(-300, -62), Vector2(900, 0), 12, 10, 0, Arts.Shape.SWORD, Color.WHITE, 2.0, 1, {"fx": {}, "owner": wd.hero, "knock": 0.0})
	steps(wd, 0.5)
	check(wd.bullets.count == before, "a tree trunk blocks a projectile")
	var q := wd.clamp_to_walkable(pp + Vector2(5, 3), 26.0)
	check(q.distance_to(pp) >= wd.props[pine].r + 25.0, "characters cannot stand inside a tree")
	wd.queue_free()
	for combo in [["sword", "fire", Arts.Shape.SWORD], ["spear", "metal", Arts.Shape.SPEAR], ["palm", "blood", Arts.Shape.PALM],
			["spell", "water", Arts.Shape.DROP], ["spell", "lightning", Arts.Shape.BOLT], ["spell", "ice", Arts.Shape.SHARD]]:
		var spec := Arts.basic_spec(combo[0], combo[1], {"affixes": [], "mastery": 5}, 1.0)
		check(spec.shape == combo[2], "%s + %s shoots its own shape" % [combo[1], combo[0]])
	# form-only path (no element): pure qi, no elemental on-hit effects, still fights
	var pure := Arts.basic_spec("sword", "none", {"affixes": [], "mastery": 5}, 1.0)
	check(pure.fx.is_empty() and pure.dmg > 0.0, "sword-only (pure qi) path has a working basic attack")
	check(Arts.manual_name("sword", "mortal", "none").contains("Pure Qi"), "pure qi manuals are named")
	var wt := world("duel_rival", 25)
	wt.hero.aim = wt.actors[1].hit_center()
	wt.fire_basic(wt.hero, wt.hero.aim)
	check(wt.bullets.meta[wt.bullets.count - 1].get("trail", "") == "fire", "fire + sword projectiles carry a flame trail")
	wt.queue_free()
	# 11b. M0g animation: every form chain + technique has a move; chains cycle and reset; feedback is real-time only
	var all_moves := true
	for f in ["sword", "saber", "spear", "fist", "palm", "finger", "spell"]:
		for i in 3:
			all_moves = all_moves and RigAnim.has_move("atk_%s_%d" % [f, i])
	check(all_moves, "every form has its 3-hit animation chain")
	var techs_ok := true
	for id in Arts.TECH:
		if Arts.TECH[id].get("slot", "") != "enemy" or id in RigAnim.TECH_MOVE:
			techs_ok = techs_ok and RigAnim.has_move(RigAnim.tech_move(id))
	check(techs_ok, "every human technique maps to an animation")
	var sampled := true
	var buf := {}
	for mv in RigAnim.MOVES:
		for tt in [0.0, 0.1, 0.33, 0.9]:
			RigAnim.sample(mv, tt, tt, "sword", buf)
			for j in RigAnim.JOINTS:
				sampled = sampled and buf.has(j) and is_finite(float(buf[j]))
	check(sampled, "every move samples to finite joint values")
	var wc := world("duel_rival", 21)
	var hc: Actor = wc.hero
	var seq := []
	for k in 4:
		hc.basic_cd = 0.0
		hc._fire_basic()
		seq.append(hc.chain_idx)
		steps(wc, 0.45)
	steps(wc, 1.0)
	hc.basic_cd = 0.0
	hc._fire_basic()
	check(seq == [0, 1, 2, 0] and hc.chain_idx == 0, "basic attacks cycle a 3-hit chain and reset after a pause (%s)" % str(seq))
	wc.hit_feedback(wc.actors[1], hc, 80.0)
	check(wc.hitstop_t == 0.0 and wc.shake_t == 0.0, "hit-stop and screen shake never run in headless simulations")
	wc.queue_free()
	# 12. determinism
	var a1 := world("duel_rival", 42); a1.player_auto = true; var r1 := a1.simulate(150.0); var t1 := a1.elapsed; a1.queue_free()
	var a2 := world("duel_rival", 42); a2.player_auto = true; var r2 := a2.simulate(150.0); var t2 := a2.elapsed; a2.queue_free()
	check(r1 == r2 and is_equal_approx(t1, t2), "deterministic with the same seed")
	_hud_names()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
