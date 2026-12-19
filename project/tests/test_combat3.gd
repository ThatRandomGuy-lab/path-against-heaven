extends SceneTree
## Combat v2.1 bot: reference-style mechanics.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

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
	# 12. determinism
	var a1 := world("duel_rival", 42); a1.player_auto = true; var r1 := a1.simulate(150.0); var t1 := a1.elapsed; a1.queue_free()
	var a2 := world("duel_rival", 42); a2.player_auto = true; var r2 := a2.simulate(150.0); var t2 := a2.elapsed; a2.queue_free()
	check(r1 == r2 and is_equal_approx(t1, t2), "deterministic with the same seed")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
