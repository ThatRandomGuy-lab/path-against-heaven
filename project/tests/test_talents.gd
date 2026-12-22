extends SceneTree
## M1b.2a: five-element roots, mutations and purity bands, physiques / bones / eyes, cursed physiques, the nine
## attributes, training, pills, awakening, every awakened skill in a headless fight, and the v6 save rule.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, seed_val := 7, talents := {}) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng, talents)
	return Life.start_new(cv, seed_val, "test_talents")

func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	# ---- roots: the same roll for every start, purity banded by element count, mutations at the base rate
	var ok_band := true
	var ok_single_mut := true
	var counts := [0, 0, 0, 0, 0, 0]
	var muts := 0
	var chaos := 0
	for i in 20000:
		var r := Talents.roll_root(rng)
		var els: Dictionary = r.elements
		counts[els.size()] += 1
		var m := Talents.mutation(r)
		if m == "":
			var band: Array = [[5, 100], [80, 100], [40, 90], [20, 80], [5, 100], [5, 100]][els.size()]
			if els.values().any(func(p): return int(p) < int(band[0]) or int(p) > int(band[1])):
				ok_band = false
		else:
			muts += 1
			if m == "chaos":
				chaos += 1
			if els.size() == 1 and int(Talents.best(r)[1]) < 80:
				ok_single_mut = false
	check(ok_band, "purity banded by element count: single 80–100, dual 40–90, triple 20–80, four/five 5–100 (%s)" % str(counts.slice(1)))
	check(ok_single_mut, "a mutated root that ends up with one element is at least 80 pure")
	check(counts[1] > 300 and counts[1] < 1500 and counts[2] > 1500 and counts[2] < 4000 and counts[3] > 4000 and counts[3] < 8000 and counts[4] > 4000 and counts[4] < 8000 and counts[5] > 2500 and counts[5] < 5500, "element counts follow the 5/15/30/30/20 weights")
	check(muts > 150 and muts < 1500, "mutated roots are rare at creation (%d / 20000, chaos %d)" % [muts, chaos])
	var lightning := {"elements": {"metal": 30, "lightning": 78}, "fused": ["earth", "water"]}
	check(Talents.combat_element(lightning) == "lightning", "a mutation is the element you fight with")
	check(Talents.match_mult(lightning, "earth") > 1.0 and Talents.match_mult(lightning, "earth") < Talents.match_mult(lightning, "lightning"), "a mutation counts as its parents at half the bonus")
	check(is_equal_approx(Talents.match_mult(lightning, "fire"), 0.9), "unrelated elements take −10%")
	check(Talents.match_mult(lightning, "fire", true) > 1.1, "the Chaos Body has no mismatch penalty")
	check(Talents.root_name(lightning).contains("fused from Earth + Water"), "root name shows the fusion")
	check(Talents.root_factor({"elements": {"fire": 90}, "fused": []}) > Talents.root_factor({"elements": {"fire": 90, "wood": 40, "water": 20}, "fused": []}) * 1.8, "a Heavenly root is about twice a Human root")
	# ---- talents: one shared set of odds, no guarantee, nothing hidden
	var rare_or_better := 0
	for i in 300:
		var st := Talents.roll_set(rng)
		if Talents.is_rare_plus("physique", st.physique) or Talents.is_rare_plus("bone", st.bone):
			rare_or_better += 1
	check(not Talents.ODDS.physique.has("genius") and not Talents.ODDS.bone.has("genius") and not Talents.ODDS.eye.has("genius"), "talent odds no longer depend on the start")
	check(rare_or_better < 120, "no start guarantees a rare-or-better talent (%d / 300 rolls)" % rare_or_better)
	var lm := mk("qingxu", 5, {"physique": {"id": "tyrant", "stage": 0, "hidden": true}, "bone": {}, "eye": {}})
	check(not Talents.label("physique", lm.c.physique).contains("???") and Talents.label("physique", lm.c.physique).contains("Tyrant"), "talents are always shown (no hidden flag)")
	check(not lm.c.physique.has("hidden"), "a new life carries no hidden flag")
	check(lm.c.attr("body") >= float(lm.c.attrs.body) + 8.0, "talents still work (Tyrant: Body +8)")
	# ---- attributes
	var lg := mk("xuanji", 9, {"physique": {}, "bone": {}, "eye": {}})
	for k in Attributes.LIST:
		var v := float(lg.c.attrs[k])
		if v < 8.0 or v > 35.0:
			check(false, "birth attribute %s in range (%.0f)" % [k, v])
	check(float(lg.c.attrs.fortune) >= 13.0 and float(lg.c.attrs.fortune) <= 27.0, "Fate mode adds +5 Fortune (8–22 + 5)")
	check(Attributes.grade(36.0) == "Excellent" and Attributes.fortune_word(50.0) == "Heaven-favoured", "grade words")
	var hd0 := lg.heart_demon_mult()
	lg.c.attrs["dao_heart"] = 48.0
	check(is_equal_approx(lg.c.dao_heart, Attributes.dao_factor(48.0)) and lg.heart_demon_mult() < hd0, "Dao Heart sets the old Dao heart factor and weakens the heart demon")
	var p0 := lg.price("healing_pill", "qinghe")
	lg.c.attrs["charm"] = 45.0
	check(lg.price("healing_pill", "qinghe") < p0, "Charm lowers prices")
	# ---- pills and training
	var lt := mk("qingxu", 11, {"physique": {}, "bone": {}, "eye": {}})
	lt.c.items["enlightenment_tea"] = 1
	var cmp0 := lt.c.attr("comprehension")
	lt.use_item("enlightenment_tea")
	check(is_equal_approx(lt.c.attr("comprehension"), cmp0 + 2.0), "Enlightenment Tea: Comprehension +2")
	var b0 := lt.c.attr("body")
	var tr := lt.train("body", 3)
	check(lt.c.attr("body") > b0 + 1.5, "Body Tempering raises Body (%s)" % tr.text)
	lt.c.attrs["body"] = 40.0
	var tr2 := lt.train("body", 1)
	check(lt.c.attrs.body <= 40.0 + 0.01, "training stops at the realm's soft cap (QC 35)")
	# ---- awakening at Foundation
	var la := mk("qingxu", 12, {"physique": {"id": "tyrant", "stage": 0}, "bone": {"id": "dragon_bone", "stage": 0}, "eye": {"id": "heaven_eye", "stage": 0}})
	la.c.realm = 2
	var lines := la.awaken()
	check(int(la.c.physique.stage) == 1 and not la.c.physique.has("hidden"), "Foundation awakens the physique")
	check(Talents.skills(la.c.talent_slots())[0][0] == "tk_roar" and lines.size() >= 3, "awakened skills unlock on V / B / N")
	# ---- curses
	var ly := mk("xuanji", 13, {"physique": {"id": "severed_yin", "stage": 0}, "bone": {}, "eye": {}})
	ly.c.birth_day = ly.c.day - 24.9 * Cultivation.DAYS_PER_YEAR
	ly.pass_time(90.0)
	check(ly.c.alive, "Severed Yin Meridians no longer kill at 25 (your note 7)")
	ly.c.birth_day = ly.c.day - 39.9 * Cultivation.DAYS_PER_YEAR
	ly.pass_time(90.0)
	check(not ly.c.alive and ly.c.cause_of_death.contains("Severed Yin"), "Severed Yin Meridians kill at 40 in Qi Condensation")
	check(Talents.yin_deadline(2) >= 100.0, "Foundation pushes the yin deadline to 100")
	var ly2 := mk("xuanji", 14, {"physique": {"id": "severed_yin", "stage": 0}, "bone": {}, "eye": {}})
	ly2.c.items["sun_flame_fruit"] = 1
	ly2.use_item("sun_flame_fruit")
	check(String(ly2.c.physique.id) == "nine_yin_sovereign", "a Sun-Flame Fruit masters it (Nine Yin Sovereign Body)")
	var lp := mk("xuesha", 15, {"physique": {"id": "calamity_poison", "stage": 0}, "bone": {}, "eye": {}})
	lp.pass_time(Cultivation.DAYS_PER_YEAR * 2.0)
	check(float(lp.c.doom.get("erosion", 0.0)) > 0.03 and float(lp.c.doom.get("erosion", 0.0)) < 0.05 and float(lp.hero_stats().hp) < 0.98, "Calamity Poison erodes max HP at 2% a year")
	var lb := mk("xuesha", 16, {"physique": {"id": "burning_blood", "stage": 0}, "bone": {}, "eye": {}})
	check(lb.c.lifespan() < Cultivation.lifespan(1) * 0.8 and lb.c.lifespan() > Cultivation.lifespan(1) * 0.65, "Burning Blood takes 25% of the lifespan in QC")
	var lh := mk("xuanji", 17, {"physique": {"id": "heaven_envied", "stage": 0}, "bone": {}, "eye": {}})
	check(lh.tribulation_opts().get("jealousy", false), "the Heaven-Envied Body draws a Jealousy wave")
	# ---- every awakened skill in a headless fight
	var used := {}
	var ids: Array = Talents.SKILLS.keys()
	var errors := 0
	var debug := {}
	for i in range(0, ids.size(), 3):
		var l := mk("xuanji", 20 + i, {"physique": {}, "bone": {}, "eye": {}})
		l.c.realm = 2
		l.c.layer = 0
		var o := l.fight_opts("king:cliffs")
		var sk := []
		for j in 3:
			sk.append([String(ids[(i + j) % ids.size()]), 2])
		o.hero_stats["skills"] = sk
		o["headless"] = true
		o["seed"] = 30 + i
		var w := CombatWorld.new()
		root.add_child(w)
		w.setup("map", o)
		w.player_auto = true
		w.player_brain.seek = true
		w.hero.hp = w.hero.max_hp * 0.45   # hurt, so the healing skills have a reason to fire
		w.simulate(40.0)
		for j in 3:
			var id := String(sk[j][0])
			if Arts.tech(id).kind == "passive" or w.hero.cds.has(id):
				used[id] = true
			else:
				debug[id] = "kills %d result %s elapsed %.0f" % [w.hero.stats.kills, w.result, w.elapsed]
		w.queue_free()
	var missing := ids.filter(func(x): return not used.has(x))
	for m in missing: print("   ", m, " ", debug.get(m, ""))
	check(used.size() == ids.size(), "auto-battle used every awakened skill (%d / %d) %s" % [used.size(), ids.size(), str(missing)])
	# ---- M1b.2b: root and talent functions (DESIGN/14 §4)
	var f_lr := mk("xuesha", 50, {"physique": {}, "bone": {}, "eye": {}})
	f_lr.c.root = {"elements": {"wood": 80, "fire": 60, "earth": 40}, "fused": []}
	check(Talents.cycle_combos(f_lr.c.root).has("wood_fire") and Talents.cycle_combos(f_lr.c.root).has("fire_earth"), "generating pairs give cycle combos")
	check(Talents.clashes(f_lr.c.root) == 1, "Wood overcomes Earth: one clash")
	f_lr.c.location = "forest_edge"
	var f_pm_wood := f_lr.place_mult()
	f_lr.c.location = "wanbao_city"
	var f_pm_water := f_lr.place_mult()
	check(f_pm_wood > 1.2 and f_pm_water < 1.0, "a Wood place speeds a Wood root (×%.2f); a Metal place (Metal overcomes Wood) slows it (×%.2f)" % [f_pm_wood, f_pm_water])
	f_lr.c.basic_element = "fire"
	check(f_lr.c.element() == "fire", "switch the basic attack to another element of your root")
	f_lr.c.basic_element = "ice"
	check(f_lr.c.element() == "wood", "elements outside your root are refused")
	var hs2 := f_lr.hero_stats()
	check((hs2.resist as Array).has("wood") and (hs2.weak as Array).has("metal"), "resist your elements; Metal overcomes your main Wood")
	var f_le := mk("xuanji", 51, {"physique": {"id": "emperor", "stage": 1}, "bone": {}, "eye": {}})
	var f_knelt := 0
	for i in 40:
		if not f_le.emperor_surrender("bandits").is_empty():
			f_knelt += 1
	check(f_knelt > 10 and f_le.emperor_surrender("tide").is_empty(), "the Emperor Physique makes human ambushers kneel (%d / 40), never beasts" % f_knelt)
	var f_ld := mk("xuanji", 52, {"physique": {}, "bone": {"id": "dao_bone", "stage": 0}, "eye": {}})
	f_ld.c.base = f_ld.c.needed()
	f_ld.c.layer = 14
	for i in 6:
		f_ld.c.base = f_ld.c.needed()
		var bb0 := f_ld.c.base
		var rres := f_ld.minor_breakthrough()
		if not rres.ok:
			check(f_ld.c.base >= bb0, "Dao Bone: a failed breakthrough loses no base")
			break
	var f_lt := mk("xuanji", 53, {"physique": {"id": "thunder_body", "stage": 0}, "bone": {}, "eye": {}})
	f_lt.c.layer = 15
	f_lt.c.base = f_lt.c.needed()
	f_lt.c.items["foundation_pill"] = 1
	f_lt.apply_tribulation({"result": "victory"})
	check(f_lt.c.realm == 2 and f_lt.c.base >= f_lt.c.needed() * 0.49, "Thunder Body: surviving the tribulation fills half the next bar")
	var f_ls := mk("xuanji", 54, {"physique": {}, "bone": {}, "eye": {"id": "spirit_eye", "stage": 0}})
	f_ls.pass_time(31.0)
	var f_spot: Dictionary = f_ls.world.get("hidden_spot", {})
	check(not f_spot.is_empty(), "the Spirit-Seeing Eye marks a hidden f_spot each month")
	f_ls.c.location = String(f_spot.get("loc", f_ls.c.location))
	check(f_ls.collect_hidden_spot() != "", "walking to the hidden f_spot collects it")
	var f_lq := mk("qingxu", 55, {"physique": {}, "bone": {}, "eye": {}})
	f_lq.c.layer = 10
	f_lq.c.base = f_lq.c.needed()
	check(f_lq.can_major() and f_lq.can_minor(), "QC 10 with a full bar: Foundation or the next layer (your note 10)")
	var f_fc := f_lq.foundation_forecast()
	check(int(f_fc.cap) == 2, "at QC 10–11 the best foundation is Standard")
	f_lq.c.layer = 15
	check(int(f_lq.foundation_forecast().cap) == 4 and float(f_lq.foundation_forecast().score) >= float(f_fc.score) + 29.0, "QC 15: +30 quality and Perfect is possible")
	# ---- M1b.2b: 11-slot gear, artifacts
	var lg2 := mk("xuanji", 60, {"physique": {}, "bone": {}, "eye": {}})
	lg2.c.gear = {"ring_charm": 1, "ring_fortune": 1, "art_bell": 1, "art_seal": 1, "head_spirit": 1}
	check(lg2.equip("ring_charm") and lg2.equip("ring_fortune") and lg2.c.equipped.ring1 != "" and lg2.c.equipped.ring2 != "", "two rings fill both ring slots")
	var ch0 := lg2.c.attr("charm")
	check(ch0 >= float(lg2.c.attrs.charm) + 5.0, "a Peach-Blossom Ring adds Charm")
	check(lg2.equip("art_bell") and not lg2.equip("art_seal", "artifact2"), "the second artifact slot is closed in Qi Condensation")
	lg2.c.realm = 2
	lg2.c.attrs["divine_sense"] = 45.0
	check(lg2.equip("art_seal", "artifact2"), "at Foundation with Divine Sense 40 the second artifact slot opens")
	var sk2: Array = lg2.hero_stats().skills
	check(sk2.size() == 5 and String(sk2[3][0]) == "tk_ar_bell" and String(sk2[4][0]) == "tk_ar_seal", "artifact skills go on Z and C")
	lg2.equip("head_spirit")
	lg2.unequip("ring1")
	check(lg2.c.equipped.ring1 == "", "unequip a slot")
	# ---- saves: v7, v6 and older lives need a new game
	var old4 := {"version": 4, "life": {"cultivator": {"name": "Old"}}, "characters": []}
	var mig4 := SaveSystem.migrate(old4)
	check(int(mig4.version) == 7 and mig4.life.has("incompatible"), "M1b.1 saves migrate to v7 and are marked: new game required")
	var old5 := {"version": 5, "life": {"cultivator": {"name": "Old5", "origin": "genius", "seed_mult": 1.0}}, "characters": []}
	var mig5 := SaveSystem.migrate(old5)
	check(int(mig5.version) == 7 and mig5.life.has("incompatible"), "M1b.2 saves (v5) are marked: new game required")
	var d := mk("xuanji", 40).to_dict()
	var back := Life.from_dict(d, "test_talents")
	check(back.c.start == "xuanji" and back.c.sect == "Xuanji Sect" and back.c.rank == "outer" and is_equal_approx(back.c.seed_base, float(mk("xuanji", 40).c.seed_base)) and back.c.physique == mk("xuanji", 40).c.physique and float(back.c.attrs.body) == float(mk("xuanji", 40).c.attrs.body), "start, sect, rank, seed and talents survive a v6 save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_talents.json"))
	print("RESULT ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
