extends SceneTree
## M1b.2c 1.5 (DESIGN/15 §2, §2.2, §9): starts replace origins; the Wanderer's hut; store and ground access;
## the black seed for every life scaled by root tier with proportional growth; purity bands; no hidden talents;
## save v6 (v5 and older are marked new-game-required); Ink variables and director conditions (start/sect/rank).
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

const STARTS := ["qingxu", "xuanji", "xuesha", "wanderer"]

func _mk(start: String, seed_val := 7, root := {}) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var r: Dictionary = root if not root.is_empty() else Talents.roll_root(rng)
	var cv := Cultivator.create("Test", "male", start, r, "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_starts")

func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	# ---- the STARTS table
	check(Cultivation.STARTS.size() == 4 and STARTS.all(func(s): return Cultivation.STARTS.has(s)), "Cultivation.STARTS holds the four starts")
	var cvmap: Dictionary = (load("res://scripts/core/cultivation.gd") as Script).get_script_constant_map()
	check(not cvmap.has("ORIGINS") and not cvmap.has("SECT_OF"), "ORIGINS and SECT_OF are gone")
	var table_ok := true
	for st_id in STARTS:
		var sd: Dictionary = Cultivation.STARTS[st_id]
		for key in ["name", "blurb", "sect", "rank", "location", "stones", "kit"]:
			if not sd.has(key):
				table_ok = false
		if sd.has("secret") or sd.has("seed") or sd.has("limits"):
			table_ok = false
		if String(sd.blurb) == "" or sd.blurb.to_lower().contains("secret"):
			table_ok = false
	check(table_ok, "every start has name, blurb, sect, rank, location, stones and kit (no secret/seed/limits)")
	check(Cultivation.STARTS.qingxu.name == "Qingxu servant disciple" and Cultivation.STARTS.qingxu.sect == "Qingxu Sect" and Cultivation.STARTS.qingxu.rank == "servant" and int(Cultivation.STARTS.qingxu.stones) == 20 and Cultivation.STARTS.qingxu.kit.is_empty(), "qingxu: Qingxu servant, servant rank, 20 stones, empty kit")
	check(Cultivation.STARTS.xuanji.name == "Xuanji outer disciple" and Cultivation.STARTS.xuanji.sect == "Xuanji Sect" and Cultivation.STARTS.xuanji.rank == "outer" and int(Cultivation.STARTS.xuanji.stones) == 120, "xuanji: Xuanji outer disciple, outer rank, 120 stones")
	check(Cultivation.STARTS.xuesha.name == "Xuesha inner disciple" and Cultivation.STARTS.xuesha.sect == "Xuesha Sect" and Cultivation.STARTS.xuesha.rank == "inner" and int(Cultivation.STARTS.xuesha.stones) == 60 and Cultivation.STARTS.xuesha.kit.get("sutra_blood", false), "xuesha: Xuesha disciple, inner rank, 60 stones and the Blood Devouring Sutra")
	check(Cultivation.STARTS.wanderer.name == "Wanderer" and Cultivation.STARTS.wanderer.sect == "" and Cultivation.STARTS.wanderer.rank == "none" and Cultivation.STARTS.wanderer.location == "qinghe_outskirts" and int(Cultivation.STARTS.wanderer.stones) == 40, "wanderer: Wanderer, no sect, rank none, Qinghe Outskirts, 40 stones")
	check(WorldMap.start_location("qingxu") == "qingxu_sect" and WorldMap.start_location("xuanji") == "xuanji_sect" and WorldMap.start_location("xuesha") == "xuesha_sect" and WorldMap.start_location("wanderer") == "qinghe_outskirts", "start_location is a lookup from STARTS")
	# ---- every start creates a valid life at its place with its sect, rank, stones, kit and a 15–16 year old
	var infos := {
		"qingxu": {"loc": "qingxu_sect", "sect": "Qingxu Sect", "rank": "servant", "stones": 20, "sutra": false},
		"xuanji": {"loc": "xuanji_sect", "sect": "Xuanji Sect", "rank": "outer", "stones": 120, "sutra": false},
		"xuesha": {"loc": "xuesha_sect", "sect": "Xuesha Sect", "rank": "inner", "stones": 60, "sutra": true},
		"wanderer": {"loc": "qinghe_outskirts", "sect": "", "rank": "none", "stones": 40, "sutra": false},
	}
	for st_id in STARTS:
		var want: Dictionary = infos[st_id]
		var l := _mk(st_id, 11)
		var c := l.c
		var cv_ok: bool = c.start == st_id and c.sect == String(want.sect) and c.rank == String(want.rank) and c.spirit_stones == int(want.stones) and c.location == String(want.loc) and bool(c.flags.get("sutra_blood", false)) == bool(want.sutra) and c.realm == 1 and c.layer == 1 and c.alive
		check(cv_ok, "%s: created at %s, sect '%s', rank %s, %d stones, kit ok" % [st_id, c.location, c.sect, c.rank, c.spirit_stones])
		check(c.caves.has(c.location) and String(c.caves[c.location].kind) == "own" and float(c.caves[c.location].qi) >= 1.0 and is_equal_approx(float(c.caves[c.location].until), -1.0), "%s: starts with an own cave of qi 1.0 that never expires" % st_id)
		check(not c.to_dict().has("origin") and c.to_dict().has("start") and c.to_dict().has("sect") and c.to_dict().has("rank") and c.to_dict().has("seed_base"), "%s: save dict has start/sect/rank/seed_base, no origin" % st_id)
		var ages_ok := true
		for k in 12:
			var a := _mk(st_id, 100 + k).c.age_years()
			if a < 15.0 or a >= 17.0:
				ages_ok = false
		check(ages_ok, "%s: the protagonist starts at 15–16 years old" % st_id)
	# ---- the Wanderer's hut on Qinghe Outskirts
	var lw := _mk("wanderer", 21)
	var out: Dictionary = WorldMap.loc("qinghe_outskirts")
	check(String(out.get("region", "")) == "qinghe" and String(out.get("kind", "")) == "camp" and is_equal_approx(float(out.get("qi", 0.0)), 1.0), "qinghe_outskirts is a camp in Qinghe with qi 1.0")
	check(lw.c.location == "qinghe_outskirts" and not lw.cave_here().is_empty() and not lw.open_air() and is_equal_approx(lw.density, 1.0), "the Wanderer starts in the hut: own cave, qi 1.0, density 1.0")
	var nb := {}
	for e in WorldMap.neighbors("qinghe_outskirts"):
		nb[e[0]] = int(e[1])
	check(int(nb.get("qinghe_city", 0)) == 2 and int(nb.get("willow_ferry", 0)) == 4, "Qinghe Outskirts has roads to Qinghe City (2 days) and Willow Ferry (4 days) %s" % str(nb))
	check(not WorldMap.route("qingxu_sect", "qinghe_outskirts").is_empty() and int(WorldMap.route("qinghe_city", "qinghe_outskirts").days) == 2, "the hut is reachable by road (2 days from Qinghe City)")
	var close_pair := ""
	for a in WorldMap.LOCATIONS:
		for b in WorldMap.LOCATIONS:
			if a < b and (WorldMap.LOCATIONS[a].pos as Vector2).distance_to(WorldMap.LOCATIONS[b].pos) < 0.05:
				close_pair = "%s/%s" % [a, b]
	check(close_pair == "", "no two map markers overlap%s" % ("" if close_pair == "" else " (%s)" % close_pair))
	check(lw.cave_here().has("kind") and not lw.cave_here().is_empty(), "the hut is held on day 0")
	lw.pass_time(3600.0, false)
	check(not lw.cave_here().is_empty(), "the hut never expires (still yours after 10 years)")
	lw.c.realm = 2
	lw.c.layer = 0
	lw.c.foundation = 2
	var day0 := lw.c.day
	check(lw.shatter_foundation() and lw.c.realm == 1 and lw.c.layer == 15 and lw.c.foundation == -1 and lw.c.day - day0 >= 359.0, "you can shatter and rebuild your foundation in the Wanderer's hut (own cave)")
	check(lw.market_here() == "" and _mk("wanderer", 22).price("foundation_pill", "qinghe") == 300, "the outskirts have no market of their own: the road goes to Qinghe City (Foundation Pill 300)")
	# ---- store access: sect match + rank != servant
	var lq := _mk("qingxu", 12)
	var lx := _mk("xuanji", 13)
	var lz := _mk("xuesha", 14)
	var lw2 := _mk("wanderer", 15)
	check(not lq.has_sect_store() and not lq.sect_store_here() and not lq.buy("foundation_pill", "sect"), "a Qingxu servant has no sect store (even at Qingxu Sect, even with stones)")
	lq.c.spirit_stones = 1000
	check(not lq.buy("foundation_pill", "sect"), "the servant cannot buy at the sect store with 1000 stones either")
	check(lx.has_sect_store() and lx.sect_store_here(), "a Xuanji outer disciple has the sect store at Xuanji Sect")
	lx.c.spirit_stones = 400
	check(lx.buy("foundation_pill", "sect") and lx.c.spirit_stones == 100 and int(lx.c.items.get("foundation_pill", 0)) == 1, "the Xuanji store sells a Foundation Pill for 300")
	lx.c.location = "qinghe_city"
	check(not lx.sect_store_here(), "the Xuanji store is not open at Qinghe City")
	check(lz.has_sect_store() and lz.sect_store_here(), "a Xuesha inner disciple has the sect store at Xuesha Sect")
	check(not lw2.has_sect_store() and not lw2.sect_store_here() and not lw2.buy("foundation_pill", "sect"), "a Wanderer has no sect store")
	lw2.c.location = "qingxu_sect"
	check(not lw2.sect_store_here(), "a Wanderer standing in Qingxu Sect still has no sect store")
	# karma + demonic wares keyed on c.sect, not on any origin
	lx.c.karma = -50.0
	check(lx.price("healing_pill", "sect") == 0, "a righteous sect refuses the wicked (Xuanji, karma -50)")
	lz.c.karma = -50.0
	check(lz.price("healing_pill", "sect") > 0, "the Xuesha store serves the wicked (keyed on c.sect)")
	# sect training grounds
	check(not lq.ground_open("beast_garden") and not lq.ground_open("blood_pens"), "a Qingxu servant may not use sect training grounds")
	check(lx.ground_open("beast_garden") and not lx.ground_open("blood_pens"), "a Xuanji outer disciple may hunt in the Beast Garden only")
	check(lz.ground_open("blood_pens") and not lz.ground_open("beast_garden"), "a Xuesha inner disciple may hunt in the Blood Pens only")
	check(not lw2.ground_open("beast_garden") and not lw2.ground_open("blood_pens"), "a Wanderer may not use sect training grounds")
	lw2.c.sect = "Xuesha Sect"
	check(lw2.ground_open("blood_pens") and not lw2.ground_open("beast_garden"), "a Wanderer who later joins Xuesha may use the Blood Pens")
	check(String(CombatWorld.GROUNDS.beast_garden.members) == "Xuanji Sect" and String(CombatWorld.GROUNDS.blood_pens.members) == "Xuesha Sect", "2.1: sect grounds name their sect (no origin keys)")
	# ---- the black seed: base by root tier at creation
	var roots_by_tier := {
		"five": {"elements": {"metal": 50, "wood": 50, "water": 50, "fire": 50, "earth": 50}, "fused": []},
		"four": {"elements": {"metal": 50, "wood": 50, "water": 50, "fire": 50}, "fused": []},
		"three": {"elements": {"metal": 50, "wood": 50, "water": 50}, "fused": []},
		"two": {"elements": {"metal": 50, "wood": 50}, "fused": []},
		"one": {"elements": {"metal": 90}, "fused": []},
		"fused_single": {"elements": {"lightning": 88}, "fused": ["earth", "water"]},
	}
	var want_seed := {"five": 1.12, "four": 0.95, "three": 0.7, "two": 0.5, "one": 0.35, "fused_single": 0.35}
	for key in roots_by_tier:
		var ls := _mk("qingxu", 31, roots_by_tier[key])
		check(is_equal_approx(ls.c.seed_base, float(want_seed[key])) and is_equal_approx(ls.c.seed_mult, float(want_seed[key])), "seed base for %s root is ×%.2f at creation (got base %.2f, mult %.2f)" % [key, float(want_seed[key]), ls.c.seed_base, ls.c.seed_mult])
	# ---- M1b.2c 1.8: the faster base gain applies to Qi Condensation only
	var lp1 := _mk("xuanji", 91, roots_by_tier["one"])
	var lp2 := _mk("xuanji", 92, roots_by_tier["one"])
	lp2.c.realm = 2
	var qc_k := float(Cultivation.REALM_GAIN.get(1, 1.0))
	var g_fe0 := Cultivation.gain_per_day(lp2.c)
	check(qc_k > 1.0 and is_equal_approx(Cultivation.gain_per_day(lp1.c), g_fe0 * qc_k), "the faster base gain applies to Qi Condensation only (QC ×%.2f, Foundation ×1.0)" % qc_k)
	# ---- proportional growth: four-element root's seed stays 0.95/0.35 above a single root at QC 15 and after Foundation
	var l4 := _mk("xuanji", 41, roots_by_tier["four"])
	var l1 := _mk("xuanji", 42, roots_by_tier["one"])
	var steps := 0
	while l4.c.layer < Cultivation.QC_LAYERS and steps < 200:
		steps += 1
		l4.c.base = l4.c.needed()
		l4.minor_breakthrough()
	steps = 0
	while l1.c.layer < Cultivation.QC_LAYERS and steps < 200:
		steps += 1
		l1.c.base = l1.c.needed()
		l1.minor_breakthrough()
	var g14 := pow(Cultivation.SEED_GROW_BREAK, 14.0)
	check(l4.c.layer == 15 and l1.c.layer == 15, "both test lives climbed from QC 1 to QC 15 by minor breakthroughs")
	check(is_equal_approx(l4.c.seed_mult, 0.95 * g14) and is_equal_approx(l1.c.seed_mult, 0.35 * g14), "minor breakthroughs grow the seed proportionally (×1.04 each: four-element %.4f, single %.4f at QC 15)" % [l4.c.seed_mult, l1.c.seed_mult])
	check(l4.c.seed_mult > l1.c.seed_mult * 2.5, "at QC 15 the four-element root's seed stays above the single root's (%.3f vs %.3f)" % [l4.c.seed_mult, l1.c.seed_mult])
	l4.c.items["foundation_pill"] = 1
	l1.c.items["foundation_pill"] = 1
	l4.c.base = l4.c.needed()
	l1.c.base = l1.c.needed()
	l4.apply_tribulation({"result": "victory"})
	l1.apply_tribulation({"result": "victory"})
	var g_fe := g14 * Cultivation.SEED_GROW_FOUNDATION
	check(l4.c.realm == 2 and l1.c.realm == 2 and is_equal_approx(l4.c.seed_mult, 0.95 * g_fe) and is_equal_approx(l1.c.seed_mult, 0.35 * g_fe), "a successful Foundation tribulation doubles the seed (×2.0: four-element %.4f, single %.4f)" % [l4.c.seed_mult, l1.c.seed_mult])
	check(l4.c.seed_mult > l1.c.seed_mult * 2.5, "after Foundation the four-element root's seed stays above the single root's (%.3f vs %.3f)" % [l4.c.seed_mult, l1.c.seed_mult])
	Cultivation.grow_seed(l4.c, Cultivation.SEED_GROW_INSIGHT)
	Cultivation.grow_seed(l1.c, Cultivation.SEED_GROW_INSIGHT)
	check(is_equal_approx(l4.c.seed_mult, 0.95 * g_fe * 1.15) and is_equal_approx(l1.c.seed_mult, 0.35 * g_fe * 1.15), "an insight multiplies the seed by ×1.15 for both roots")
	check(is_equal_approx(l4.c.seed_mult / l1.c.seed_mult, 0.95 / 0.35), "the ratio between the two roots is unchanged by growth")
	for k in 6:
		Cultivation.grow_seed(l1.c, Cultivation.SEED_GROW_INSIGHT)
		Cultivation.grow_seed(l4.c, Cultivation.SEED_GROW_INSIGHT)
	check(is_equal_approx(l4.c.seed_mult, 4.0 * 0.95) and is_equal_approx(l1.c.seed_mult, 4.0 * 0.35), "growth caps at 4× the tier's base (four-element %.2f, single %.2f)" % [l4.c.seed_mult, l1.c.seed_mult])
	# M1b.2c 1.8 re-tuned seed (lead decision): even fully grown, a four-element root at 50 purity does not overtake a Heavenly single at 90
	check(Cultivation.gain_per_day(l1.c) > Cultivation.gain_per_day(l4.c), "the re-tuned seed keeps a Heavenly single root faster per day than a four-element root (%.2f vs %.2f)" % [Cultivation.gain_per_day(l1.c), Cultivation.gain_per_day(l4.c)])
	# ---- purity bands over many rolls
	var ok_band := true
	var ok_mut_single := true
	var tier_count := [0, 0, 0, 0, 0, 0]
	var muts := 0
	for i in 20000:
		var r := Talents.roll_root(rng)
		var els: Dictionary = r.elements
		tier_count[els.size()] += 1
		if Talents.mutation(r) == "":
			var band: Array = Talents.PURITY_BAND[els.size()]
			if els.values().any(func(p): return int(p) < int(band[0]) or int(p) > int(band[1])):
				ok_band = false
		else:
			muts += 1
			if els.size() == 1 and int(Talents.best(r)[1]) < 80:
				ok_mut_single = false
	check(ok_band, "20,000 rolls: single 80–100, dual 40–90, triple 20–80, four/five 5–100")
	check(ok_mut_single, "20,000 rolls: a mutated root reduced to one element is at least 80")
	check(tier_count.slice(1).all(func(n): return int(n) > 200), "all five element counts occur (%s)" % str(tier_count.slice(1)))
	check(muts > 150 and muts < 1500, "mutations are rare at creation (%d / 20000)" % muts)
	# ---- talents are never hidden
	var hidden_found := false
	var unlabeled := false
	for i in 400:
		var st := Talents.roll_set(rng)
		for kind in ["physique", "bone", "eye"]:
			var t: Dictionary = st[kind]
			if not t.is_empty():
				if t.has("hidden"):
					hidden_found = true
				if Talents.label(kind, t).contains("???"):
					unlabeled = true
	check(not hidden_found and not unlabeled, "rolled talents are always shown (no hidden flag, no ??? label)")
	var lh := _mk("qingxu", 51)
	check(not lh.c.physique.has("hidden") and not lh.c.bone.has("hidden") and not lh.c.eye.has("hidden"), "a created life's talents carry no hidden flag")
	# ---- creation screen: 4 start cards; Choice mode has no start limits and tops each purity band (90/75/60/45/35)
	Controls.ensure()
	GameSettings.load_once()
	var cr: Control = load("res://scenes/create.tscn").instantiate()
	root.add_child(cr)
	await process_frame
	check(cr.start_btns.size() == 4 and cr.start_btns.has("wanderer") and cr.start == "qingxu", "creation offers the 4 start cards (Qingxu servant by default)")
	var root_before := str(cr.root)
	cr.start_btns.xuesha.pressed.emit()
	check(cr.start == "xuesha" and cr.start_btns.xuesha.button_pressed and not cr.start_btns.qingxu.button_pressed and str(cr.root) == root_before, "pressing a start card selects that start without rerolling the character")
	var purity_want := {1: 90, 2: 75, 3: 60, 4: 45, 5: 35}
	var choice_ok := true
	cr.root_mode = "choice"
	for n in range(1, 6):
		cr.chosen.clear()
		for e in ["water", "fire", "wood", "metal", "earth"].slice(0, n):
			cr.chosen[e] = true
		var cr_root: Dictionary = cr._choice_root()
		if not cr._choice_valid() or (cr_root.elements as Dictionary).size() != n or (cr_root.elements as Dictionary).values().any(func(p): return int(p) != int(purity_want[n])):
			choice_ok = false
	check(choice_ok, "Choice mode: any 1–5 elements, purity 90 / 75 / 60 / 45 / 35 by count (no start limits)")
	cr.chosen.clear()
	for e in ["water", "fire", "wood", "metal", "earth", "lightning"]:
		cr._toggle(e, true)
	check(cr.chosen.size() == 5 and cr._choice_valid(), "Choice mode caps at five elements")
	cr.chosen.clear()
	cr._toggle("lightning", true)
	var cr_mut: Dictionary = cr._choice_root()
	check(cr._choice_valid() and cr_mut.elements.has("lightning") and int(cr_mut.elements.lightning) == 90 and (cr_mut.fused as Array) == ["earth", "water"], "Choice mode offers the fusion mutations (a single lightning root at 90, fused from Earth + Water)")
	cr.queue_free()
	await process_frame
	# ---- save v6: v5 and older are incompatible
	check(SaveSystem.VERSION == 6, "save VERSION is 6")
	var v5 := {"version": 5, "life": {"cultivator": {"name": "Old5", "origin": "mortal", "realm": 1, "layer": 3}, "rng_state": "7"}, "characters": []}
	var mig5 := SaveSystem.migrate(v5)
	check(int(mig5.version) == 6 and mig5.life.has("incompatible") and String(mig5.life.incompatible) == "M1b.2c", "a v5 save migrates to v6 and is marked incompatible (M1b.2c)")
	var v4 := {"version": 4, "life": {"cultivator": {"name": "Old4"}}, "characters": []}
	var mig4 := SaveSystem.migrate(v4)
	check(int(mig4.version) == 6 and mig4.life.has("incompatible"), "the v4 -> v5 new-game rule stays intact (and ends at v6)")
	var v6 := _mk("xuesha", 61).to_dict()
	var back := Life.from_dict(v6, "test_starts")
	check(back.c.start == "xuesha" and back.c.sect == "Xuesha Sect" and back.c.rank == "inner" and is_equal_approx(back.c.seed_base, float(_mk("xuesha", 61).c.seed_base)) and back.c.flags.get("sutra_blood", false) and not back.c.to_dict().has("origin"), "a v6 life round-trips start, sect, rank, seed_base and the kit")
	# ---- Ink variables set from the cultivator (start, sect, rank)
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	var panel := EventPanel.new()
	panel.auto = true
	root.add_child(panel)
	await process_frame
	GameSettings.load_once()
	for st_id in STARTS:
		var li := _mk(st_id, 71)
		panel.life = li
		panel._load_story()
		var vs = panel.story.variables_state
		check(String(vs.get_variable("start")) == st_id and String(vs.get_variable("sect")) == li.c.sect and String(vs.get_variable("rank")) == li.c.rank, "Ink vars for %s: start='%s' sect='%s' rank='%s'" % [st_id, String(vs.get_variable("start")), String(vs.get_variable("sect")), String(vs.get_variable("rank"))])
	check(String(panel.story.variables_state.get_variable("sect")) == "" and String(panel.story.variables_state.get_variable("rank")) == "none", "the Wanderer's Ink sect is empty (no Qingxu default) and rank none")
	# ---- director + event index conditions (start/sect/rank)
	var lx2 := _mk("xuanji", 81)
	var lq2 := _mk("qingxu", 82)
	var lw3 := _mk("wanderer", 83)
	check(Director.cond_ok(lx2, 'sect == "Xuanji Sect" and rank == "outer" and start == "xuanji"'), "director: Xuanji outer disciple condition is true")
	check(Director.cond_ok(lx2, 'not open_air and sect != "" and rank != "servant"'), "director: Xuanji outer disciple receives sect summons (sealed cave)")
	check(not Director.cond_ok(lq2, 'not open_air and sect != "" and rank != "servant"'), "director: Qingxu servant is not summoned")
	check(not Director.cond_ok(lw3, 'not open_air and sect != "" and rank != "servant"'), "director: Wanderer is not summoned")
	check(not Director.cond_ok(lx2, 'start == "wanderer"') and Director.cond_ok(lw3, 'start == "wanderer" and sect == "" and rank == "none"'), "director: start compares the chosen start")
	var idx := Director.index()
	check(String(idx.get("black_seed", {}).get("cond", "")) == "" and String(idx.get("sect_summons", {}).get("cond", "")) == 'not open_air and sect != "" and rank != "servant"' and String(idx.get("elder_test", {}).get("cond", "")) == 'sect == "Xuanji Sect"', "event index carries the retrofitted start/sect/rank conditions")
	var no_origin_cond := true
	for id in idx:
		if String(idx[id].get("cond", "")).contains("origin"):
			no_origin_cond = false
	check(no_origin_cond, "no event condition mentions origin any more")
	# elder_test: any Xuanji member, including a Wanderer who joined, never a servant or a sectless Wanderer
	lw3.c.location = "xuanji_sect"
	check(not Director.candidates(lw3, "enter").map(func(x): return x[0]).has("elder_test"), "a sectless Wanderer in Xuanji is not tested by Elder Mo")
	lw3.c.sect = "Xuanji Sect"
	check(Director.candidates(lw3, "enter").map(func(x): return x[0]).has("elder_test"), "a Wanderer who joined Xuanji is tested by Elder Mo")
	# the black seed event can fire for every start
	for st_id in STARTS:
		var ls2 := _mk(st_id, 91)
		check(Director.candidates(ls2, "rest").map(func(x): return x[0]).has("black_seed"), "the black seed event can fire for %s" % st_id)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_starts.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
