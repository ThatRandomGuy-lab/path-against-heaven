extends SceneTree
## M1b.2b: the demonic path (DESIGN/13 §4): spoils, devour, capture, plunder + graft, blood sacrifice,
## the Soul Lamp escape, karma / impurity / infamy and their consequences, bounty hunters, the bone digger.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_demonic")

func foe(realm := 1, layer := 8) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	return {"type": "rogue", "name": "Rogue Disciple", "realm": realm, "layer": layer, "realm_name": Cultivation.realm_label(realm, layer),
		"npc": {"root": {"elements": {"fire": 90}, "fused": []}, "physique": {"id": "tyrant", "stage": 0}, "bone": {}, "eye": {}, "ds": 20.0}}

func _initialize() -> void:
	# a real ambush fight leaves a defeated cultivator for the Spoils panel
	var lf := mk("xuesha", 3)
	lf.c.layer = 9
	var o := lf.fight_opts("event:rogue_toll")
	o["headless"] = true
	o["seed"] = 5
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("encounter", o)
	w.player_auto = true
	w.simulate(120.0)
	var lr := w.life_result()
	w.queue_free()
	if lr.result == "victory":
		lf.apply_fight(lr)
		check(lf.world.has("spoils") and (lf.world.spoils as Array).size() >= 1 and (lf.world.spoils[0] as Dictionary).has("npc"), "a won ambush leaves a defeated cultivator in the Spoils")
	else:
		check(false, "the test ambush was won (%s)" % lr.result)
	# devour
	var ld := mk("xuesha", 4)
	check(Demonic.knows(ld.c, "sutra_blood"), "the Xuesha start knows the Blood Devouring Sutra")
	ld.c.layer = 5
	var b0 := ld.c.base
	var msg := Demonic.devour(ld, foe(1, 8))
	check(ld.c.base > b0 and ld.c.impurity >= 19.0 and ld.c.karma < 0.0 and ld.c.infamy > 0.0, "devouring a stronger cultivator: base, impurity +20, karma and infamy (%s)" % msg.left(60))
	var lg := mk("xuanji", 5)
	check(Demonic.devour(lg, foe()) == "", "without the sutra you cannot devour")
	# capture needs a Binding Talisman
	var lc := mk("qingxu", 6)
	lc.c.combat_items["tal_bind"] = 1
	check(Demonic.capture(lc, foe()) != "" and Demonic.captives(lc.c).size() == 1 and int(lc.c.combat_items.tal_bind) == 0, "a Binding Talisman takes a captive")
	check(Demonic.capture(lc, foe()) == "", "no talisman, no captive")
	# plunder + graft
	var lp := mk("xuanji", 7)
	lp.c.flags["canon_graft"] = true
	lp.c.attrs["body"] = 60.0
	lp.c.attrs["vitality"] = 60.0
	var tries := 0
	var grafted := false
	while tries < 10 and not grafted:
		tries += 1
		Demonic.plunder(lp, foe(), "physique")
		grafted = String(lp.c.physique.get("id", "")) == "tyrant"
	check(grafted and lp.c.physique.get("catch_up", false) and int(lp.c.physique.stage) == 0, "a successful graft gives you their physique, Dormant, waking month by month")
	lp.c.realm = 2
	lp.pass_time(31.0)
	check(int(lp.c.physique.stage) >= 1, "the grafted physique catches up to your realm")
	check(lp.c.karma <= -20.0 and lp.c.heaven_attention >= 5.0, "plunder costs karma and Heaven's attention")
	# blood sacrifice at the Xuesha altar
	var ls := mk("xuesha", 8)
	ls.c.location = "xuesha_sect"
	ls.c.flags["captives"] = [{"kind": "mortal", "name": "a mortal", "realm": 0, "layer": 0}]
	var sb := ls.c.base
	check(Demonic.can_sacrifice(ls) and Demonic.sacrifice(ls, 0) != "" and ls.c.base > sb and Demonic.captives(ls.c).is_empty(), "a blood sacrifice turns a captive into base")
	ls.c.location = "qinghe_city"
	ls.c.flags["captives"] = [{"kind": "mortal", "name": "a mortal", "realm": 0, "layer": 0}]
	check(not Demonic.can_sacrifice(ls), "only at a blood altar")
	# the Soul Lamp escape
	var le := mk("xuesha", 9)
	le.c.flags["lamp_art"] = true
	le.c.items["soul_lamp"] = 1
	le.c.attrs["soul"] = 55.0
	le.c.flags["captives"] = [{"kind": "cultivator", "name": "Rogue Disciple", "realm": 1, "layer": 6, "npc": foe().npc}]
	le.die("a sword through the heart")
	check(le.c.alive and int(le.c.items.soul_lamp) == 0 and Demonic.captives(le.c).is_empty() and String(le.c.physique.get("id", "")) == "tyrant", "the Soul-Transfer Lamp moves you into the captive's body")
	le.die("another sword")
	check(not le.c.alive, "without a lamp you die for real")
	# karma, impurity, infamy consequences
	var lk := mk("xuanji", 10)
	var p0 := lk.price("healing_pill", "sect")
	lk.c.karma = -50.0
	check(p0 > 0 and lk.price("healing_pill", "sect") == 0, "a righteous sect will not sell to the wicked (karma −50)")
	var lx := mk("xuesha", 10)
	lx.c.karma = -50.0
	check(lx.price("healing_pill", "sect") > 0, "the Xuesha store still serves the wicked (rule keyed on your sect)")
	var hd0 := mk("xuanji", 10).heart_demon_mult()
	check(lk.heart_demon_mult() > hd0, "bad karma feeds the heart demon")
	lk.c.impurity = 60.0
	check(Cultivation.minor_chance(lk.c) < Cultivation.minor_chance(mk("xuanji", 10).c), "impurity lowers breakthrough chances")
	var li := mk("xuesha", 11)
	Demonic.add_infamy(li, 35.0)
	check(Director.cond_ok(li, "infamy >= 30") and li.news.any(func(n): return String(n).contains("bounty")), "infamy 30 posts a bounty (the hunters' event can fire)")
	li.pass_time(30.0 * 6.0)
	check(li.c.infamy < 35.0, "infamy fades month by month")
	# the bone digger only hunts rare talents
	var lb := mk("xuanji", 12)
	lb.c.bone = {"id": "dragon_bone", "stage": 0}
	check(Director.cond_ok(lb, "rare_talent()"), "a rare bone attracts bone diggers")
	lb.c.bone = {}
	lb.c.physique = {}
	check(not Director.cond_ok(lb, "rare_talent()"), "nothing rare, no bone digger")
	# --- body forging (DESIGN/13 §13.3) ---
	var flg := mk("xuanji", 21)
	flg.c.physique = {}
	flg.c.bone = {}
	flg.c.location = "qingxu_sect"
	check(Forging.stage(flg.c) == 0 and Forging.blocker(flg).contains("beast-blood bath"), "forging starts at stage 0 and asks for the right bath")
	flg.c.location = "hunters_camp"
	check(Forging.blocker(flg).contains("Coarse Beast Hide"), "forging needs beast materials")
	flg.c.materials["Coarse Beast Hide"] = 3
	flg.c.items["tempering_herbs"] = 1
	for k in ["body", "dao_heart", "vitality"]:
		flg.c.attrs[k] = 40.0
	var g_hp0: float = flg.hero_stats().hp
	var g_b0 := flg.c.attr("body")
	check(Forging.blocker(flg) == "" and Forging.chance(flg.c, Forging.next_stage(flg.c)) >= 0.9, "with materials, herbs and a strong body the Skin stage is likely")
	var g_msg := Forging.attempt(flg)
	check(Forging.stage(flg.c) == 1 and flg.c.attr("body") > g_b0 and not flg.c.materials.has("Coarse Beast Hide") and int(flg.c.items.get("tempering_herbs", 0)) == 0, "a passed stage adds Body and spends the materials (%s)" % g_msg)
	check(flg.hero_stats().hp > g_hp0, "forging raises combat HP")
	# failure: weak body, spent materials, injury
	var flw := mk("qingxu", 22)
	flw.c.physique = {}
	flw.c.location = "hunters_camp"
	flw.c.materials["Coarse Beast Hide"] = 3
	flw.c.items["tempering_herbs"] = 1
	for k in ["body", "dao_heart", "vitality"]:
		flw.c.attrs[k] = 5.0
	Forging.attempt(flw)
	check(Forging.stage(flw.c) == 0 and flw.c.injury_days >= 20.0 and not flw.c.materials.has("Coarse Beast Hide"), "a failed stage spends the materials and injures")
	# Vajra Body: half cost, never injured
	var flv := mk("xuanji", 23)
	flv.c.physique = {"id": "vajra", "stage": 0}
	flv.c.location = "hunters_camp"
	var g_cost := Forging.cost(flv.c, Forging.STAGES[0])
	check(int(g_cost["Coarse Beast Hide"]) == 2 and int(g_cost["Tempering Bath Herbs"]) == 1, "the Vajra Body forges at half cost")
	flv.c.materials["Coarse Beast Hide"] = 2
	flv.c.items["tempering_herbs"] = 1
	for k in ["body", "dao_heart", "vitality"]:
		flv.c.attrs[k] = 5.0
	flv.c.injury_days = 0.0
	Forging.attempt(flv)
	check(Forging.stage(flv.c) == 0 and flv.c.injury_days == 0.0, "a Vajra Body is never injured by a failed stage")
	# realm gate and the Golden Skeleton
	_common_materials()
	flg.c.flags["forge_stage"] = 3
	flg.c.location = "thundercloud_cliffs"
	flg.c.materials["Iron Tusk"] = 4
	flg.c.materials["Spirit Ape Hide"] = 4
	flg.c.items["tempering_herbs"] = 3
	check(Forging.blocker(flg).contains("Foundation"), "the Bone stage needs Foundation Establishment")
	flg.c.realm = 2
	flg.c.layer = 1
	for k in ["body", "dao_heart", "vitality"]:
		flg.c.attrs[k] = 60.0
	Forging.attempt(flg)
	check(Forging.stage(flg.c) == 4 and String(flg.c.bone.get("id", "")) == "golden_skeleton", "the Bone stage grows a Golden Skeleton when you had no bone")
	# Golden Blood masters Burning Blood
	flg.c.flags["forge_stage"] = 5
	flg.c.physique = {"id": "burning_blood", "stage": 1}
	flg.c.location = "qingxu_sect"
	flg.c.materials["Thunder Feather"] = 4
	flg.c.materials["Venom Sac"] = 2
	flg.c.items["tempering_herbs"] = 4
	Forging.attempt(flg)
	check(Forging.stage(flg.c) == 6 and String(flg.c.physique.id) == "golden_crow_blood", "Golden Blood masters the Burning Blood curse")
	var g_fb := Forging.combat_bonus(flg.c)
	check(float(g_fb.dr) >= 0.05 and float(g_fb.regen) >= 0.002, "forged stages add damage reduction and regeneration")
	check(not Talents.choices("bone").has("golden_skeleton") and Talents.FUNCTIONS.has("divine_body"), "forged talents are never rolled or chosen, and have function text")
	# M1b.2c 1.8: Blood places suit Sutra cultivators (the Xuesha start's home)
	var lbp := mk("xuanji", 31)
	lbp.c.physique = {}
	lbp.c.location = "xuesha_sect"
	lbp.c.flags.erase("sutra_blood")
	var bp0 := lbp.place_mult()
	lbp.c.flags["sutra_blood"] = true
	check(is_equal_approx(bp0, 1.0) and is_equal_approx(lbp.place_mult(), 1.12), "Blood places give a Sutra cultivator ×1.12 (without the Sutra ×1.0): %.2f → %.2f" % [bp0, lbp.place_mult()])
	print("RESULT ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

## M1b.3: forging stages 1–3 use common hide and bone, which a new player can get near every sect: every beast of
## every hunting ground leaves them, and every market sells them.
func _common_materials() -> void:
	for i in 3:
		for m in Forging.STAGES[i].mats:
			check(CombatWorld.COMMON_MATS.has(m), "forging stage %d uses only common materials (%s)" % [i + 1, m])
	var types := {}
	for g in CombatWorld.GROUNDS:
		for p in CombatWorld.GROUNDS[g].pop:
			types[String(p[0])] = g
		if String(CombatWorld.GROUNDS[g].king) != "":
			types[String(CombatWorld.GROUNDS[g].king)] = g
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("encounter", {"headless": true, "seed": 3, "encounter": "rogue_toll", "enemies": []})
	var silent := []
	for t in types:
		if String(CombatWorld.ENEMIES[t].get("kind", "beast")) == "human":
			continue
		var before := w.loot.size()
		for k in 24:
			w.on_death(w.spawn_enemy(t, Vector2(1300, 870), 0))
		var got := {}
		for l in w.loot.slice(before):
			got[String(l.get("name", ""))] = true
		if not (got.has("Coarse Beast Hide") and got.has("Beast Bone")):
			silent.append(t)
	check(silent.is_empty(), "every beast of every hunting ground leaves hide and bone (missing: %s)" % str(silent))
	w.queue_free()
	var buyer := mk("qingxu", 41)
	buyer.c.spirit_stones = 1000
	for mk_id in WorldMap.MARKETS:
		for m in CombatWorld.COMMON_MATS:
			var had := int(buyer.c.materials.get(m, 0))
			var price := buyer.material_price(m, mk_id)
			check(price > 0 and price <= 12 and buyer.buy_material(m, mk_id) and int(buyer.c.materials[m]) == had + 1, "%s sells %s for %d" % [mk_id, m, price])
			check(int(Cultivation.MATERIAL_PRICES[m]) * float(WorldMap.MARKETS[mk_id].get("sell", 1.0)) < price, "no profit from buying and selling %s at %s" % [m, mk_id])
	# near each sect: a hunting ground its disciple may use, a market, and a beast-blood bath
	for pair in [["qingxu", "qingxu_sect"], ["xuanji", "xuanji_sect"], ["xuesha", "xuesha_sect"]]:
		var l := mk(pair[0], 42)
		var hunt := 999
		var market := 999
		for id in WorldMap.LOCATIONS:
			var rt := WorldMap.route(pair[1], id)
			if rt.is_empty():
				continue
			var g := WorldMap.ground_at(id)
			if g != "" and l.ground_open(g):
				hunt = mini(hunt, int(rt.days))
			if WorldMap.MARKETS.has(String(WorldMap.LOCATIONS[id].services.get("market", ""))):
				market = mini(market, int(rt.days))
		check(hunt <= 4 and market <= 14, "%s: a hunting ground (%d days) and a market (%d days) are near" % [pair[1], hunt, market])
