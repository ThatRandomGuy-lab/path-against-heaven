extends SceneTree
## M1a: cultivation life loop (creation, seclusion, breakthroughs, fights, tribulation, death, saves).
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, difficulty := "cultivator", seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var root := Cultivation.roll_root(rng)
	var cv := Cultivator.create("Test", "male", start, root, "fate", difficulty, "choose", rng, {"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	cv.attrs["fortune"] = 15.0   # exact loot numbers below (Fortune adds a little loot)
	return Life.start_new(cv, seed_val, "test_life")

func _initialize() -> void:
	# creation: roots no longer depend on the start (M1b.2c)
	var lm := mk("qingxu")
	var lg := mk("xuanji")
	var ld := mk("xuesha")
	var lw := mk("wanderer")
	var roots_ok := true
	for l in [lm.c, lg.c, ld.c, lw.c]:
		var els: Dictionary = l.root.elements
		if els.size() < 1 or els.size() > 5 or els.values().any(func(p): return int(p) < 1 or int(p) > 100):
			roots_ok = false
	check(roots_ok, "every start gets a valid root of 1–5 elements, purity 1–100")
	check(not lm.c.flags.get("sutra_blood", false) and ld.c.flags.get("sutra_blood", false), "the Xuesha start knows the Blood Devouring Sutra; the others do not")
	check(lg.c.age_years() >= 15.0 and lg.c.age_years() < 17.0 and lg.c.realm == 1 and lg.c.layer == 1, "a life starts at 15–16, Qi Condensation 1")
	var rf := RandomNumberGenerator.new()
	rf.seed = 2
	var fate_cv := Cultivator.create("F", "male", "xuanji", Cultivation.roll_root(rf), "fate", "cultivator", "choose", rf, {"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	check(is_equal_approx(fate_cv.fortune, 20.0), "Fate mode grants +5 hidden Fortune")
	# M1b.2c 1.8: the re-tuned black seed; a Heavenly single root stays faster per day than a four-element root
	ld.c.root = {"elements": {"fire": 60, "wood": 50, "water": 40, "earth": 30}, "fused": []}
	ld.c.seed_base = Cultivation.seed_base_for(ld.c.root)
	ld.c.seed_mult = ld.c.seed_base
	lg.c.root = {"elements": {"fire": 90}, "fused": []}
	lg.c.seed_base = Cultivation.seed_base_for(lg.c.root)
	lg.c.seed_mult = lg.c.seed_base
	check(is_equal_approx(ld.c.seed_base, 0.95) and is_equal_approx(lg.c.seed_base, 0.35), "seed base by root tier (four elements 0.95, single 0.35)")
	check(Cultivation.gain_per_day(lg.c) > Cultivation.gain_per_day(ld.c), "the re-tuned seed keeps a Heavenly single root faster per day than a four-element root (%.2f vs %.2f)" % [Cultivation.gain_per_day(lg.c), Cultivation.gain_per_day(ld.c)])
	check(is_equal_approx(lm.c.lifespan(), 120.0), "Qi Condensation lifespan 120 (classic)")
	# seclusion
	var age0 := lg.c.age_years()
	var r := lg.seclude_step(360.0)
	check(lg.c.age_years() > age0 and float(r.gained) > 0.0, "seclusion spends years and grows cultivation")
	check(String(r.stop) in ["ready", "", "event"], "a full bar stops the seclusion for a breakthrough (stop=%s)" % r.stop)
	# breakthroughs
	lg.c.base = lg.c.needed()
	var layer0 := lg.c.layer
	var ok := 0
	for k in 30:
		lg.c.base = lg.c.needed()
		lg.c.injury_days = 0.0
		var res := lg.minor_breakthrough()
		if res.ok: ok += 1
	check(lg.c.layer > layer0 and ok > 0, "minor breakthroughs advance layers (now %s)" % lg.c.label())
	check(lg.c.layer <= Cultivation.QC_LAYERS, "Qi Condensation stops at layer 15")
	# fights: synthetic hunt result
	var b0 := ld.c.base
	var st0 := ld.c.spirit_stones
	var lines := ld.apply_fight({"fight": "hunt", "result": "victory", "kills": {"wolf": 6, "wolf_alpha": 1, "rogue": 1, "caster": 1},
		"spirit_stones": 40, "cores": 2, "herbs": 0, "manuals": ld.c.manuals, "combat_items": ld.c.combat_items, "hp_frac": 0.8})
	check(ld.c.base > b0 and ld.c.spirit_stones == st0 + 80 and lines.size() > 0, "a won fight gives battle insight and loot")
	var b1 := ld.c.base
	ld.apply_fight({"fight": "hunt", "result": "victory", "kills": {"wolf": 6, "wolf_alpha": 1, "rogue": 1, "caster": 1}, "spirit_stones": 0, "cores": 0,
		"manuals": ld.c.manuals, "combat_items": ld.c.combat_items, "hp_frac": 0.8})
	check(ld.c.base - b1 < b1 - b0, "fighting again within a month gives less insight (fatigue)")
	ld.apply_fight({"fight": "spar", "result": "defeat", "kills": {}, "spirit_stones": 0, "cores": 0, "manuals": ld.c.manuals, "combat_items": ld.c.combat_items, "hp_frac": 0.0})
	check(ld.c.injury_days > 0.0, "a lost fight injures you")
	var fo := lm.fight_opts("hunt")
	check(fo.life and fo.hero_stats.power < 1.0 and fo.enemy_scale < 1.0 and fo.no_boss, "fight options scale to a Qi Condensation cultivator")
	# store / items
	lm.c.spirit_stones = 600
	check(not lm.has_sect_store() and not lm.buy("foundation_pill", "sect"), "a Qingxu servant has no sect store")
	check(lm.buy("foundation_pill", "market") and int(lm.c.items.foundation_pill) == 1 and lm.c.spirit_stones == 300, "the town market sells a Foundation Pill (300)")
	lg.c.spirit_stones = 400
	check(lg.has_sect_store() and lg.buy("foundation_pill", "sect") and lg.c.spirit_stones == 100, "a sect disciple buys it at the sect store (300)")
	check(lg.price("layer_pill", "market") == 0 and lg.buy("layer_pill", "sect") == (lg.c.spirit_stones >= 0), "the Layer-Crossing Pill is sect-only")
	var bp := lm.c.base
	lm.pass_time(30.0)
	check(lm.c.base > bp, "living at the cave cultivates passively")
	var bq := lm.c.base
	lm.use_item("qi_gathering")
	check(lm.c.base > bq, "a Qi Gathering Pill adds base")
	# tribulation
	lm.c.layer = 15
	lm.c.base = lm.c.needed()
	check(lm.can_major() and not lm.can_minor(), "QC 15 with a full bar asks for the tribulation")
	var to := lm.tribulation_opts()
	check(to.mode == "tribulation" and to.trib_dmg == 1.0, "tribulation options")
	var tl := lm.apply_fight({"fight": "tribulation", "result": "victory"})
	check(lm.c.realm == 2 and lm.c.layer == 0 and is_equal_approx(lm.c.lifespan(), 250.0 * Cultivation.FOUNDATION_LIFE[lm.c.foundation] * (1.0 + 0.004 * Attributes.d(lm.c.attr("vitality")))) and lm.c.heaven_attention > 0.0, "surviving the tribulation: Foundation, lifespan 250 (× foundation, Vitality), Heaven notices")
	var lh := mk("xuanji", "heaven", 11)
	lh.c.layer = 15
	lh.c.base = lh.c.needed()
	lh.apply_fight({"fight": "tribulation", "result": "defeat"})
	check(not lh.c.alive, "Heaven-Defier: falling in the tribulation is death")
	var lc := mk("xuanji", "cultivator", 12)
	lc.c.layer = 15
	lc.c.base = lc.c.needed()
	var a0 := lc.c.age_years()
	lc.apply_fight({"fight": "tribulation", "result": "defeat"})
	check(lc.c.alive and lc.c.age_years() - a0 >= 3.0 and lc.c.injury_days > 0.0, "Cultivator: a failed tribulation costs years and injures")
	# old age
	var lo := mk("qingxu", "cultivator", 13)
	for k in 400:
		if not lo.c.alive: break
		var rr := lo.seclude_step(360.0)
		if String(rr.stop) == "ready": lo.minor_breakthrough()
	check(not lo.c.alive and lo.c.cause_of_death.begins_with("old age"), "the lifespan runs out: death by old age")
	var lsoft := mk("qingxu", "mortal", 14)
	lsoft.c.birth_day = lsoft.c.day - 121.0 * 360.0
	lsoft.pass_time(1.0)
	check(lsoft.c.alive and lsoft.c.declining(), "Mortal difficulty: soft lifespan (decline before death)")
	# saves
	lsoft.autosave()
	var lg2 := Life.load_life("test_life")
	check(lg2 != null and lg2.c.name == "Test" and lg2.c.realm == lsoft.c.realm and is_equal_approx(lg2.c.day, lsoft.c.day), "a life saves and loads")
	var d := Life.date_text(400.0)
	check(d.begins_with("Liufang Year 2"), "calendar text (%s)" % d)
	# tribulation arena runs headless: 3 lightning waves, then the shadow self, then a result
	var to2 := mk("xuanji", "cultivator", 21).tribulation_opts()
	to2["headless"] = true
	to2["seed"] = 5
	var tw := CombatWorld.new()
	root.add_child(tw)
	tw.setup("tribulation", to2)
	tw.player_auto = true
	tw.hero.hp = 1e6   # this check is about the sequence, not the bot dodging (bolt damage scales with max HP)
	# M1b.2c 1.3a: auto-battle now dodges the bolts, so assert the waves spawned them (unique telegraphed bullets)
	var wave_sids := {}
	var shadow_seen := false
	var t := 0.0
	while tw.running and t < 150.0:
		tw.step(1.0 / 60.0)
		t += 1.0 / 60.0
		if tw.trib_phase < tw._trib_waves():
			for i in tw.bullets.count:
				if int(tw.bullets.team[i]) != 0 and tw.bullets.meta[i].get("telegraph", false):
					wave_sids[int(tw.bullets.meta[i].get("sid", 0))] = true
		if tw.trib_phase >= 3 and tw.boss != null:
			shadow_seen = true
	check(wave_sids.size() >= 20, "tribulation lightning waves spawn telegraphed bolts (%d)" % wave_sids.size())
	check(shadow_seen and tw.boss.fname.begins_with("Heart Demon"), "the heart demon (shadow self) appears after three waves")
	check(not tw.running and tw.result in ["victory", "defeat"], "the tribulation ends in victory or defeat (%s after %.0f s)" % [tw.result, t])
	var lr: Dictionary = tw.life_result()
	check(lr.fight == "tribulation", "the tribulation result reports back to the residence")
	tw.queue_free()
	# a life fight in a real combat mode scales enemies and reports kills
	var fo2 := mk("qingxu", "cultivator", 22).fight_opts("hunt")
	fo2["headless"] = true
	fo2["seed"] = 6
	var hw := CombatWorld.new()
	root.add_child(hw)
	hw.setup("map", fo2)
	check(hw.boss == null, "the hub's wolf hunt leaves the Wolf King out")
	check(is_equal_approx(hw.hero.power, float(fo2.hero_stats.power)) and hw.hero.realm_name == "Qi Condensation, 1st Layer", "the hero fights at the cultivator's realm")
	hw.player_auto = true
	hw.simulate(120.0)
	var hr: Dictionary = hw.life_result()
	check(hr.kills.size() > 0, "kills are counted by type (%s)" % str(hr.kills))
	hw.queue_free()
	# ---- M1a.2: breakthrough pity, no chance penalty while injured
	var lp := mk("xuanji", "cultivator", 41)
	lp.c.layer = 6
	var ch0 := Cultivation.minor_chance(lp.c)
	lp.c.injury_days = 60.0
	check(is_equal_approx(Cultivation.minor_chance(lp.c), ch0), "an injury no longer lowers the breakthrough chance")
	lp.c.flags["bt_fails"] = 2
	check(is_equal_approx(Cultivation.minor_chance(lp.c), minf(0.95, ch0 + 0.40)), "each failed attempt adds +20%% (%.0f%% → %.0f%%)" % [ch0 * 100, Cultivation.minor_chance(lp.c) * 100])
	lp.c.base = lp.c.needed()
	var tries := 0
	while lp.c.layer == 6 and tries < 10:
		lp.c.base = lp.c.needed()
		lp.minor_breakthrough()
		tries += 1
	check(lp.c.layer == 7 and not lp.c.flags.has("bt_fails"), "the bonus resets after a success")
	# ---- M1a.1: hunting grounds, beasts, kings, materials
	var lq := mk("xuanji", "cultivator", 31)
	var foh := lq.fight_opts("hunt:hills")
	check(foh.ground == "hills" and foh.no_boss and foh.fight == "hunt:hills", "hunts take a hunting ground")
	var humans := 0
	var types := {}
	for g in CombatWorld.GROUNDS:
		if String(CombatWorld.GROUNDS[g].king) == "":
			continue   # sect training grounds have no king
		var o := lq.fight_opts("king:" + g)
		o["headless"] = true
		o["seed"] = 4
		var gw := CombatWorld.new()
		root.add_child(gw)
		gw.setup("map", o)
		for a in gw.actors:
			if a.team != 0:
				types[a.get_meta("type")] = true
				if a.kind == "human":
					humans += 1
		check(gw.boss != null and gw.boss.get_meta("type") == CombatWorld.GROUNDS[g].king, "%s: its king waits in the lair" % CombatWorld.GROUNDS[g].name)
		gw.queue_free()
	check(humans == 0, "hunting grounds hold beasts only (cultivators come with events)")
	check(types.has("boar") and types.has("ape") and types.has("serpent") and types.has("hawk"), "all four new beasts roam the grounds (%s)" % str(types.keys()))
	lq.c.layer = 3
	check(lq.danger_factor("hills") > lq.danger_factor("baishou") and lq.danger_factor("baishou") >= 1.0, "higher grounds teach more, lower ones less")
	check(lq.home_ground() == "beast_garden", "a Qi Condensation 3 Xuanji disciple hunts in the sect's Beast Garden (near home)")
	var lmq := mk("qingxu", "cultivator", 32)
	lmq.c.layer = 3
	check(lmq.home_ground() == "baishou", "a Qi Condensation 3 Qingxu servant hunts at Baishou Forest Edge")
	lq.c.layer = 10
	check(lq.home_ground() == "ravine", "at layer 10 it is Rockfall Ravine")
	check(lq.king_alive("hills"), "the Boar King lives until slain")
	var st1 := lq.c.spirit_stones
	lq.apply_fight({"fight": "king:hills", "result": "victory", "kills": {"boar_king": 1, "boar": 4}, "spirit_stones": 200, "cores": 1,
		"materials": {"Iron Tusk": 5}, "manuals": lq.c.manuals, "combat_items": lq.c.combat_items, "hp_frac": 0.4})
	check(not lq.king_alive("hills") and lq.king_back_in("hills") > 300.0, "a slain king is gone for about a year")
	check(int(lq.c.materials.get("Iron Tusk", 0)) == 5, "beast materials go to the pouch")
	var got := lq.sell_material("Iron Tusk")
	check(got == 5 * int(Cultivation.MATERIAL_PRICES["Iron Tusk"]) and not lq.c.materials.has("Iron Tusk") and lq.c.spirit_stones == st1 + 220 + got, "materials sell at the market")
	lq.pass_time(370.0)
	check(lq.king_alive("hills"), "a new king claims the ground after a year")
	# beast behaviours
	var bo := lq.fight_opts("hunt:ravine")
	bo["headless"] = true
	bo["seed"] = 9
	var bw := CombatWorld.new()
	root.add_child(bw)
	bw.setup("map", bo)
	var boar := bw.spawn_enemy("boar", Vector2(900, 1500), 7)
	var hp0 := boar.hp
	boar.take_hit(100.0, boar.position + Vector2(-50, 0), 0.0, {}, bw.hero)
	check(hp0 - boar.hp < 90.0, "the iron-hide boar shrugs off a quarter of the damage (%.0f of 100)" % (hp0 - boar.hp))
	var ape := bw.spawn_enemy("ape", Vector2(900, 1300), 7)
	ape.take_hit(ape.max_hp * 0.75, ape.position + Vector2(-50, 0), 0.0, {}, bw.hero)
	check(ape.enraged and ape.speed > float(CombatWorld.ENEMIES.ape.speed), "the spirit ape enrages below 30% HP")
	var hawk := bw.spawn_enemy("hawk", Vector2(900, 1100), 7)
	check(hawk.fly_h > 0.0 and hawk.hit_center().y < hawk.position.y - hawk.fly_h, "the thunder hawk flies above its shadow")
	var sn := bw.spawn_enemy("serpent", Vector2(900, 1700), 7)
	bw.cast_tech(sn, "spit", bw.hero.position)
	check(bw.hazards.size() == 1, "venom spit leaves a poison puddle")
	for i in 60:
		bw.step(1.0 / 60.0)
	bw.hazards[0].delay = 0.0
	var hhp := bw.hero.hp
	bw.hero.position = bw.hazards[0].pos
	for i in 90:
		bw.hero.position = bw.hazards[0].pos
		bw._step_hazards(1.0 / 60.0)
	check(bw.hero.hp < hhp, "standing in the puddle poisons you")
	bw.queue_free()
	# screens compile and build
	for sc in ["res://scenes/create.tscn", "res://scenes/residence.tscn", "res://scenes/boot.tscn"]:
		var ps: PackedScene = load(sc)
		check(ps != null and ps.can_instantiate(), "%s loads" % sc.get_file())
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_life.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
