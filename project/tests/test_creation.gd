extends SceneTree
## M1b.2c 1.6 (DESIGN/15 §2.3, Executor review row 5): the Choice creation rules in scripts/core/creation.gd
## and the create screen hook. Budget 12: root cost by element count (5:0, 4:1, 3:3, 2:5, 1:7), fusion = its
## parents' tier + 2 (one fusion at most), Heaven-born and Chaos Fate-only, chosen purity 90/75/60/45/35;
## talent costs by tier (cursed physique gives back 3); pools drop implant-only and forged/mastered talents;
## leftover points = 3 attribute points each (Fortune included, cap 25, unplaceable remainder reported);
## the create screen disables Begin over budget and passes placed attributes to the new life; Fate untouched.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	var tc_rng := RandomNumberGenerator.new()
	tc_rng.seed = 5
	# ---- cost tables and pools: every purchasable id has a cost; no implant_only / forged / mastered
	check(Creation.BUDGET == 12, "Choice budget is 12 points")
	check(Creation.ROOT_COST == {1: 7, 2: 5, 3: 3, 4: 1, 5: 0} and Creation.PURITY == {1: 90, 2: 75, 3: 60, 4: 45, 5: 35}, "root cost 7/5/3/1/0 and chosen purity 90/75/60/45/35 by element count")
	check(Creation.TALENT_COST.physique == {"minor": 2, "rare": 4, "legendary": 6, "cursed": -3} and Creation.TALENT_COST.bone == {"minor": 1, "rare": 2, "legendary": 4} and Creation.TALENT_COST.eye == {"minor": 2, "rare": 3, "legendary": 5}, "cost tables: physique 2/4/6 and cursed -3, bone 1/2/4, eye 2/3/5")
	var tc_bad_pool := ""
	var tc_bad_cost := ""
	var tc_counts := {}
	for tc_kind in Creation.KINDS:
		var tc_p: Dictionary = Creation.pool(tc_kind)
		tc_counts[tc_kind] = tc_p.size()
		for tc_id in tc_p:
			var tc_d: Dictionary = Talents.data(String(tc_kind), String(tc_id))
			var tc_tier := String(tc_d.get("tier", ""))
			if bool(tc_d.get("implant_only", false)) or tc_tier in ["forged", "mastered"]:
				tc_bad_pool += "%s/%s " % [tc_kind, tc_id]
			if not (Creation.TALENT_COST[tc_kind] as Dictionary).has(tc_tier) or int(tc_p[tc_id]) != int(Creation.TALENT_COST[tc_kind][tc_tier]):
				tc_bad_cost += "pool:%s/%s " % [tc_kind, tc_id]
		for tc_id in Talents.KINDS[tc_kind]:
			var tc_d2: Dictionary = Talents.KINDS[tc_kind][tc_id]
			var tc_tier2 := String(tc_d2.get("tier", ""))
			var tc_excluded: bool = bool(tc_d2.get("implant_only", false)) or tc_tier2 in ["forged", "mastered"]
			if tc_excluded:
				if tc_p.has(tc_id) or Creation.talent_cost(String(tc_kind), String(tc_id)) != Creation.NOT_PURCHASABLE or Creation.is_purchasable(String(tc_kind), String(tc_id)):
					tc_bad_cost += "excluded:%s/%s " % [tc_kind, tc_id]
			elif not tc_p.has(tc_id) or Creation.talent_cost(String(tc_kind), String(tc_id)) != int(Creation.TALENT_COST[tc_kind][tc_tier2]) or not Creation.is_purchasable(String(tc_kind), String(tc_id)):
				tc_bad_cost += "missing:%s/%s " % [tc_kind, tc_id]
	check(tc_bad_pool == "", "pools hold no implant_only / forged / mastered talent%s" % ((" [" + tc_bad_pool + "]") if tc_bad_pool != "" else ""))
	check(tc_bad_cost == "", "every purchasable physique / bone / eye id has its tier cost, and only those%s" % ((" [" + tc_bad_cost + "]") if tc_bad_cost != "" else ""))
	check(int(tc_counts.get("physique", 0)) == 18 and int(tc_counts.get("bone", 0)) == 10 and int(tc_counts.get("eye", 0)) == 7, "pool sizes: physique 18, bone 10, eye 7 (got %d / %d / %d)" % [int(tc_counts.get("physique", 0)), int(tc_counts.get("bone", 0)), int(tc_counts.get("eye", 0))])
	var tc_cost_cases := [
		["physique", "", 0], ["physique", "war_body", 2], ["physique", "tyrant", 4], ["physique", "emperor", 6],
		["physique", "severed_yin", -3], ["bone", "", 0], ["bone", "kirin", 1], ["bone", "dragon_bone", 2],
		["bone", "supreme_bone", 4], ["eye", "", 0], ["eye", "spirit_eye", 2], ["eye", "truth_eye", 3],
		["eye", "double_pupil", 5],
	]
	var tc_cost_bad := []
	for tc_case in tc_cost_cases:
		var tc_got: int = Creation.talent_cost(String(tc_case[0]), String(tc_case[1]))
		if tc_got != int(tc_case[2]):
			tc_cost_bad.append("%s/%s got %d want %d" % [tc_case[0], tc_case[1], tc_got, tc_case[2]])
	check(tc_cost_bad.is_empty(), "tier costs: none 0; minor/rare/legendary/cursed as in DESIGN/15 §2.3 %s" % str(tc_cost_bad))
	check(Creation.talent_cost("physique", {"id": "tyrant", "stage": 0}) == 4 and Creation.talent_cost("eye", null) == 0, "talent_cost accepts a slot dict or null")
	check(Creation.talent_cost("eye", "annihilation_eye") == Creation.NOT_PURCHASABLE and Creation.talent_cost("physique", "golden_blood") == Creation.NOT_PURCHASABLE and Creation.talent_cost("physique", "nine_yin_sovereign") == Creation.NOT_PURCHASABLE and Creation.talent_cost("bone", "golden_skeleton") == Creation.NOT_PURCHASABLE, "implant-only, forged and mastered talents are not purchasable")
	check(not Creation.pool("eye").has("annihilation_eye") and not Creation.pool("physique").has("golden_crow_blood") and not Creation.pool("bone").has("golden_skeleton") and not Creation.pool("physique").has("divine_body"), "pools drop annihilation_eye, golden_crow_blood, golden_skeleton and divine_body")
	# ---- plain roots: cost and chosen purity for every element count
	var tc_rc_bad := []
	for tc_cnt in range(1, 6):
		var tc_r: Dictionary = Creation.choice_root(Talents.FIVE.slice(0, tc_cnt))
		var tc_want_cost: int = [7, 5, 3, 1, 0][tc_cnt - 1]
		var tc_want_pur: int = [90, 75, 60, 45, 35][tc_cnt - 1]
		var tc_els: Dictionary = tc_r.elements
		if tc_els.size() != tc_cnt or tc_els.values().any(func(p): return int(p) != tc_want_pur):
			tc_rc_bad.append("purity n=%d %s" % [tc_cnt, str(tc_els)])
		if (tc_r.fused as Array).size() != 0:
			tc_rc_bad.append("plain root has fused n=%d" % tc_cnt)
		if Creation.root_cost(tc_r) != tc_want_cost or Creation.root_cost({"root": tc_r}) != tc_want_cost or Creation.root_cost({"elements": tc_els, "fused": []}) != tc_want_cost:
			tc_rc_bad.append("cost n=%d got %d want %d" % [tc_cnt, Creation.root_cost(tc_r), tc_want_cost])
		if Creation.build_cost({"root": tc_r}) != tc_want_cost:
			tc_rc_bad.append("build_cost n=%d got %d" % [tc_cnt, Creation.build_cost({"root": tc_r})])
		var tc_v: Dictionary = Creation.validate({"root": tc_r})
		if not bool(tc_v.ok) or int(tc_v.spent) != tc_want_cost or int(tc_v.left) != Creation.BUDGET - tc_want_cost:
			tc_rc_bad.append("validate n=%d %s" % [tc_cnt, str(tc_v.errors)])
	check(tc_rc_bad.is_empty(), "plain root cost by element count 7/5/3/1/0 and chosen purity 90/75/60/45/35 %s" % str(tc_rc_bad))
	# ---- every fusion recipe: parents' tier cost + 2; one fusion at most
	var tc_fusion_want := {"illusion": 5, "lightning": 7, "ice": 7, "wind": 7, "poison": 7, "magma": 7, "gravity": 7}
	var tc_f_bad := []
	for tc_f in Talents.FUSIONS:
		var tc_fid := String(tc_f[0])
		var tc_parents: Array = tc_f[1]
		var tc_fr: Dictionary = Creation.choice_root([], tc_fid)
		var tc_fels: Dictionary = tc_fr.elements
		if tc_fels.size() != 1 or not tc_fels.has(tc_fid) or int(tc_fels[tc_fid]) != 90:
			tc_f_bad.append("%s elements %s" % [tc_fid, str(tc_fels)])
		if (tc_fr.fused as Array).size() != tc_parents.size() or not tc_parents.all(func(p): return (tc_fr.fused as Array).has(p)):
			tc_f_bad.append("%s fused %s" % [tc_fid, str(tc_fr.fused)])
		var tc_want_f: int = int(Creation.ROOT_COST[tc_parents.size()]) + Creation.FUSION_EXTRA
		if Creation.root_cost(tc_fr) != tc_want_f or tc_want_f != int(tc_fusion_want.get(tc_fid, -1)):
			tc_f_bad.append("%s cost %d want %d" % [tc_fid, Creation.root_cost(tc_fr), tc_want_f])
		if not bool(Creation.validate({"root": tc_fr}).ok):
			tc_f_bad.append("%s validate %s" % [tc_fid, str(Creation.validate({"root": tc_fr}).errors)])
	check(tc_f_bad.is_empty(), "every fusion recipe costs its parents' tier + 2 (Lightning 7, Illusion 5, the other five 7) at purity 90 %s" % str(tc_f_bad))
	check(tc_fusion_want.size() == Talents.FUSIONS.size(), "the fusion expectation table covers every recipe (%d)" % Talents.FUSIONS.size())
	var tc_extra: Dictionary = Creation.choice_root(["fire"], "lightning")
	check((tc_extra.elements as Dictionary).size() == 2 and (tc_extra.elements as Dictionary).values().all(func(p): return int(p) == 75) and Creation.root_cost(tc_extra) == 5, "Lightning + Fire: 3 parent elements → triple 3 + 2 = 5 at dual purity 75 (got %d)" % Creation.root_cost(tc_extra))
	var tc_spec_form: Dictionary = {"elements": ["fire", "wood"], "fusion": ""}
	check(Creation.root_cost({"root": tc_spec_form}) == 5 and Creation.root_cost(tc_spec_form) == 5, "root_cost accepts a root dict, a spec, and the compact {elements: [ids], fusion: id} form")
	# ---- Heaven-born and Chaos are Fate-only; invalid roots are rejected
	var tc_fate_bad := []
	for tc_hb in ["dark", "light", "space", "time"]:
		var tc_hr: Dictionary = {"elements": {tc_hb: 90}, "fused": []}
		var tc_hv: Dictionary = Creation.validate({"root": tc_hr})
		if Creation.root_cost(tc_hr) != Creation.NOT_PURCHASABLE or bool(tc_hv.ok) or not str(tc_hv.errors).contains("Fate-only"):
			tc_fate_bad.append("%s cost %d %s" % [tc_hb, Creation.root_cost(tc_hr), str(tc_hv.errors)])
		if Creation.root_cost(Creation.choice_root([], String(tc_hb))) != Creation.NOT_PURCHASABLE:
			tc_fate_bad.append("choice_root(%s)" % tc_hb)
	var tc_chaos: Dictionary = {"elements": {"chaos": 70}, "fused": Talents.FIVE}
	if Creation.root_cost(tc_chaos) != Creation.NOT_PURCHASABLE or bool(Creation.validate({"root": tc_chaos}).ok) or not str(Creation.validate({"root": tc_chaos}).errors).contains("Fate-only"):
		tc_fate_bad.append("chaos")
	check(tc_fate_bad.is_empty(), "Heaven-born (Dark, Light, Space, Time) and Chaos roots are Fate-only, not purchasable %s" % str(tc_fate_bad))
	var tc_inv_bad := []
	var tc_inv_cases := [
		[{"elements": {}, "fused": []}, "Pick at least one"],
		[{"elements": {"lightning": 90}, "fused": []}, "fused from"],
		[{"elements": {"lightning": 90}, "fused": ["fire", "water"]}, "fused from"],
		[{"elements": {"lightning": 75, "earth": 75}, "fused": ["earth", "water"]}, "cannot also be in the root"],
		[{"elements": {"lightning": 75, "ice": 75}, "fused": ["earth", "water"]}, "Only one fusion"],
		[{"elements": {"sparkle": 90}, "fused": []}, "Unknown root element"],
	]
	for tc_ic in tc_inv_cases:
		var tc_ir: Dictionary = tc_ic[0]
		var tc_iv: Dictionary = Creation.validate({"root": tc_ir})
		if Creation.root_cost(tc_ir) != Creation.NOT_PURCHASABLE or bool(tc_iv.ok) or not str(tc_iv.errors).contains(String(tc_ic[1])):
			tc_inv_bad.append("%s → %s" % [str(tc_ir.elements), str(tc_iv.errors)])
	check(tc_inv_bad.is_empty(), "invalid roots are rejected (empty, missing/wrong fusion parents, a fusion with its parent present, two fusions, unknown element) %s" % str(tc_inv_bad))
	# ---- example builds (DESIGN/15 §2.3)
	var tc_heavenly: Dictionary = Creation.choice_root(["metal"])
	var tc_dual: Dictionary = Creation.choice_root(["metal", "water"])
	var tc_five: Dictionary = Creation.choice_root(Talents.FIVE)
	var tc_ex1: Dictionary = Creation.validate({"root": tc_heavenly, "physique": "war_body", "bone": "jade_marrow", "eye": "spirit_eye", "attrs": Attributes.neutral()})
	check(bool(tc_ex1.ok) and int(tc_ex1.spent) == 12 and int(tc_ex1.left) == 0 and int(tc_ex1.attr_points) == 0, "Heavenly (7) + minor physique (2) + minor bone (1) + minor eye (2) = 12: valid, 0 left %s" % str(tc_ex1.errors))
	check(Creation.build_cost({"root": tc_heavenly, "physique": "war_body", "bone": "jade_marrow", "eye": "spirit_eye"}) == 12, "build_cost agrees (12)")
	var tc_ex1b: Dictionary = Creation.validate({"root": tc_heavenly, "physique": {"id": "war_body", "stage": 0}, "bone": {"id": "jade_marrow", "stage": 0}, "eye": "spirit_eye"})
	check(bool(tc_ex1b.ok) and int(tc_ex1b.spent) == 12, "talent slots as {id, stage} dicts are accepted like ids")
	var tc_ex2: Dictionary = Creation.validate({"root": tc_dual, "physique": "tyrant", "bone": "", "eye": "truth_eye", "attrs": Attributes.neutral()})
	check(bool(tc_ex2.ok) and int(tc_ex2.spent) == 12 and int(tc_ex2.left) == 0, "dual (5) + rare physique (4) + rare eye (3) = 12: valid %s" % str(tc_ex2.errors))
	var tc_ex3: Dictionary = Creation.validate({"root": tc_heavenly, "physique": "emperor", "attrs": Attributes.neutral()})
	check(not bool(tc_ex3.ok) and int(tc_ex3.spent) == 13 and int(tc_ex3.left) == -1 and int(tc_ex3.attr_points) == 0 and str(tc_ex3.errors).contains("Over budget"), "Heavenly (7) + legendary physique (6) = 13: rejected, over budget by 1 %s" % str(tc_ex3.errors))
	check(Creation.build_cost({"root": tc_heavenly, "physique": "emperor"}) == 13, "build_cost of the rejected build is 13")
	var tc_ex4: Dictionary = Creation.validate({"root": tc_heavenly, "eye": "annihilation_eye"})
	check(not bool(tc_ex4.ok) and str(tc_ex4.errors).contains("not available in Choice"), "annihilation_eye (implant-only) is refused in Choice %s" % str(tc_ex4.errors))
	var tc_ex5: Dictionary = Creation.validate({"root": tc_heavenly, "physique": "golden_blood"})
	check(not bool(tc_ex5.ok) and str(tc_ex5.errors).contains("not available in Choice"), "a forged physique is refused in Choice %s" % str(tc_ex5.errors))
	# ---- a cursed physique gives back 3; leftover points become attribute points (x3)
	check(Creation.talent_cost("physique", "burning_blood") == -3, "cursed physique costs -3 (gives back 3)")
	var tc_cursed: Dictionary = Creation.validate({"root": tc_five, "physique": "severed_yin", "attrs": Attributes.neutral()})
	check(bool(tc_cursed.ok) and int(tc_cursed.spent) == -3 and int(tc_cursed.left) == 15 and int(tc_cursed.attr_points) == 45 and int(tc_cursed.unplaceable) == 0, "five-element root (0) + cursed physique (-3): spent -3, 15 left = 45 attribute points %s" % str(tc_cursed.errors))
	check(bool(Creation.validate({"root": tc_five, "physique": "severed_yin"}).ok), "validate works without attrs (cursed-only build is valid)")
	check(Creation.attr_points(0) == 0 and Creation.attr_points(1) == 3 and Creation.attr_points(15) == 45 and Creation.attr_points(-2) == 0, "attr_points: 1 unspent point = 3 attribute points; none when over budget")
	var tc_base: Dictionary = Attributes.neutral()
	var tc_placed: Dictionary = Creation.apply_attrs(tc_base, {"body": 10, "fortune": 10, "charm": 5})
	check(bool(tc_placed.ok) and float(tc_placed.attrs.body) == 25.0 and float(tc_placed.attrs.fortune) == 25.0 and float(tc_placed.attrs.charm) == 20.0 and float(tc_placed.attrs.soul) == 15.0, "apply_attrs adds placed points to the 9 attributes (Fortune included, up to 25)")
	check(float(tc_base.body) == 15.0 and not tc_base.has("placement"), "apply_attrs does not change the base attributes")
	var tc_over_cap: Dictionary = Creation.apply_attrs(tc_base, {"body": 11})
	check(not bool(tc_over_cap.ok) and float(tc_over_cap.attrs.body) == 15.0 and str(tc_over_cap.errors).contains("cap is 25"), "an attribute above 25 at birth is an error and is not applied %s" % str(tc_over_cap.errors))
	var tc_high: Dictionary = Creation.apply_attrs({"fortune": 22.0}, {"fortune": 3})
	var tc_high2: Dictionary = Creation.apply_attrs({"fortune": 22.0}, {"fortune": 4})
	check(bool(tc_high.ok) and float(tc_high.attrs.fortune) == 25.0 and not bool(tc_high2.ok) and float(tc_high2.attrs.fortune) == 22.0, "22 + 3 = 25 is allowed, 22 + 4 = 26 is refused (Fortune too)")
	var tc_bad_place: Dictionary = Creation.apply_attrs(tc_base, {"luck": 3, "body": -1, "soul": 1.5})
	check(not bool(tc_bad_place.ok) and tc_bad_place.errors.size() == 3 and float(tc_bad_place.attrs.body) == 15.0 and float(tc_bad_place.attrs.soul) == 15.0, "apply_attrs refuses unknown attributes, negative and fractional points %s" % str(tc_bad_place.errors))
	var tc_left_spec := {"root": tc_dual, "physique": "war_body", "bone": "jade_marrow", "attrs": tc_base, "placement": {"body": 6, "fortune": 3}}
	var tc_lv: Dictionary = Creation.validate(tc_left_spec)
	check(bool(tc_lv.ok) and int(tc_lv.spent) == 8 and int(tc_lv.left) == 4 and int(tc_lv.attr_points) == 12 and int(tc_lv.placed) == 9 and int(tc_lv.attr_left) == 3 and float(tc_lv.attrs.body) == 21.0 and float(tc_lv.attrs.fortune) == 18.0 and float(tc_lv.attrs.soul) == 15.0, "leftover 4 points = 12 attribute points; 9 placed → body 21, Fortune 18, 3 left %s" % str(tc_lv.errors))
	var tc_too_many: Dictionary = Creation.validate({"root": tc_dual, "physique": "war_body", "bone": "jade_marrow", "attrs": tc_base, "placement": {"body": 10, "fortune": 3}})
	check(not bool(tc_too_many.ok) and str(tc_too_many.errors).contains("Too many attribute points placed"), "placing more attribute points than the leftover pool allows is refused %s" % str(tc_too_many.errors))
	# ---- cap 25 and the unplaceable remainder
	var tc_all22 := {}
	for tc_k in Attributes.LIST:
		tc_all22[tc_k] = 22.0
	var tc_curse_full: Dictionary = Creation.validate({"root": tc_five, "physique": "severed_yin", "attrs": tc_all22})
	check(bool(tc_curse_full.ok) and int(tc_curse_full.attr_points) == 45 and int(tc_curse_full.unplaceable) == 18 and int(tc_curse_full.attr_left) == 45, "cursed-only build at base 22s: 45 points, only 27 fit under the cap → 18 unplaceable %s" % str(tc_curse_full.errors))
	var tc_curse_placed := {}
	for tc_k2 in Attributes.LIST:
		tc_curse_placed[tc_k2] = 3
	var tc_curse_done: Dictionary = Creation.validate({"root": tc_five, "physique": "severed_yin", "attrs": tc_all22, "placement": tc_curse_placed})
	var tc_cap_ok := bool(tc_curse_done.ok)
	for tc_k3 in Attributes.LIST:
		if float(tc_curse_done.attrs[tc_k3]) != 25.0:
			tc_cap_ok = false
	check(tc_cap_ok and int(tc_curse_done.placed) == 27 and int(tc_curse_done.attr_left) == 18 and int(tc_curse_done.unplaceable) == 18, "place +3 on all 9 attributes (base 22 → 25): 27 placed, the remaining 18 cannot be placed")
	var tc_curse_fit: Dictionary = Creation.validate({"root": tc_five, "physique": "severed_yin", "attrs": tc_base, "placement": {"body": 10, "soul": 10, "charm": 10, "fortune": 10, "comprehension": 5}})
	check(bool(tc_curse_fit.ok) and int(tc_curse_fit.placed) == 45 and int(tc_curse_fit.attr_left) == 0 and int(tc_curse_fit.unplaceable) == 0 and float(tc_curse_fit.attrs.fortune) == 25.0 and float(tc_curse_fit.attrs.body) == 25.0, "a cursed-only build can place all 45 points when the rolled attributes leave room (Fortune 25 included)")
	var tc_cap_err: Dictionary = Creation.validate({"root": tc_five, "physique": "severed_yin", "attrs": tc_all22, "placement": {"body": 4}})
	check(not bool(tc_cap_err.ok) and str(tc_cap_err.errors).contains("cap is 25"), "placement past 25 is refused by validate too %s" % str(tc_cap_err.errors))
	# ---- Fate mode untouched; Choice receives the placed attributes
	var tc_fate_cv := Cultivator.create("Fate", "male", "xuanji", tc_dual, "fate", "cultivator", "choose", tc_rng, {"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	check(is_equal_approx(tc_fate_cv.fortune, 20.0) and tc_fate_cv.root_mode == "fate" and tc_fate_cv.start == "xuanji", "Fate mode still adds +5 Fortune and creates the life")
	var tc_choice_attrs := {"comprehension": 15.0, "body": 21.0, "divine_sense": 15.0, "dao_heart": 15.0, "fortune": 18.0, "charm": 15.0, "soul": 15.0, "qi_control": 15.0, "vitality": 15.0}
	var tc_choice_cv := Cultivator.create("Choice", "female", "qingxu", tc_dual, "choice", "cultivator", "choose", tc_rng, {"physique": {"id": "tyrant", "stage": 0}, "bone": {}, "eye": {}, "attrs": tc_choice_attrs})
	check(is_equal_approx(tc_choice_cv.fortune, 18.0) and float(tc_choice_cv.attrs.body) == 21.0 and String(tc_choice_cv.physique.id) == "tyrant" and tc_choice_cv.root_mode == "choice", "Choice mode keeps the placed attributes as given (no +5 Fortune) and the picked talent")
	# ---- the current creation screen: budget check, Begin disabled over budget, placement reaches the new life
	Controls.ensure()
	GameSettings.load_once()
	var tc_cr: Control = load("res://scenes/create.tscn").instantiate()
	root.add_child(tc_cr)
	await process_frame
	check(tc_cr.REROLLS == {"root": 3, "physique": 2, "bone": 2, "eye": 1} and tc_cr.rerolls == {"root": 3, "physique": 2, "bone": 2, "eye": 1} and tc_cr.begin_btn != null and not tc_cr.begin_btn.disabled, "creation screen: Fate mode starts with its rerolls (3/2/2/1) and Begin enabled")
	var tc_fate_made: Cultivator = tc_cr._make_cultivator()
	check(tc_fate_made.root_mode == "fate" and is_equal_approx(float(tc_fate_made.attrs.fortune), float(tc_cr.attrs.fortune) + 5.0) and is_equal_approx(float(tc_fate_made.attrs.body), float(tc_cr.attrs.body)), "Fate mode: the new life gets the rolled attributes +5 Fortune")
	tc_cr.root_mode = "choice"
	tc_cr.chosen.clear()
	tc_cr._toggle("metal", true)
	tc_cr.choice_talent = {"physique": "war_body", "bone": "jade_marrow", "eye": "spirit_eye"}
	tc_cr._refresh()
	check(tc_cr._choice_valid() and not tc_cr.begin_btn.disabled and tc_cr.info.text.contains("12 spent of 12") and tc_cr.info.text.contains("0 left"), "Choice: Heavenly + three minor talents = 12 points → Begin enabled, 0 left")
	tc_cr.choice_talent.physique = "emperor"
	tc_cr._refresh()
	check(not tc_cr._choice_valid() and tc_cr.begin_btn.disabled and tc_cr.info.text.contains("Over budget: 16 / 12") and tc_cr.begin_btn.tooltip_text.contains("Over budget"), "Choice: Heavenly + legendary physique + minor bone + minor eye = 16 → Begin disabled with the over-budget reason")
	tc_cr.choice_talent = {"physique": "war_body", "bone": "jade_marrow", "eye": ""}
	tc_cr.placement = {"body": 3, "fortune": 3}
	tc_cr._refresh()
	check(tc_cr._choice_valid() and not tc_cr.begin_btn.disabled and tc_cr.info.text.contains("2 left = 6 attribute points"), "Choice: 10 spent, 2 left = 6 attribute points; placed 3 body + 3 Fortune → valid")
	var tc_choice_made: Cultivator = tc_cr._make_cultivator()
	check(tc_choice_made.root_mode == "choice" and is_equal_approx(float(tc_choice_made.attrs.body), float(tc_cr.attrs.body) + 3.0) and is_equal_approx(float(tc_choice_made.attrs.fortune), float(tc_cr.attrs.fortune) + 3.0) and String(tc_choice_made.physique.id) == "war_body" and String(tc_choice_made.bone.id) == "jade_marrow" and (tc_choice_made.eye as Dictionary).is_empty(), "Choice: the placed attributes reach the new life (body +3, Fortune +3, no +5) with the picked talents")
	check(tc_choice_made.start == "qingxu" and tc_choice_made.realm == 1 and tc_choice_made.age_years() >= 15.0 and tc_choice_made.age_years() < 17.0, "the Choice life still starts at Qingxu, Qi Condensation 1, 15–16 years old")
	tc_cr.placement = {"body": 7}
	tc_cr._refresh()
	check(tc_cr.begin_btn.disabled and not tc_cr._choice_valid() and tc_cr.info.text.contains("Cannot begin"), "Choice: placing 7 attribute points with only 6 available disables Begin with a reason")
	tc_cr.placement = {}
	tc_cr.choice_talent = {"physique": "", "bone": "", "eye": ""}
	tc_cr.chosen.clear()
	tc_cr._toggle("fire", true)
	tc_cr._toggle("earth", true)
	tc_cr._toggle("water", true)
	tc_cr._toggle("lightning", true)
	check(tc_cr.begin_btn.disabled and not tc_cr._choice_valid(), "Choice: Lightning together with its parent Earth is refused")
	tc_cr.choice_talent = {"physique": "emperor", "bone": "", "eye": ""}
	tc_cr.chosen.clear()
	tc_cr._toggle("fire", true)
	tc_cr._refresh()
	check(tc_cr.begin_btn.disabled and tc_cr.info.text.contains("Over budget: 13 / 12"), "Choice: the controls enforce the 12-point budget (fire 7 + Emperor 6 = 13)")
	# ---- 1.7: the five step pages (DESIGN/15 §2.4)
	tc_cr.root_mode = "fate"
	tc_cr.placement = {}
	tc_cr.choice_talent = {"physique": "", "bone": "", "eye": ""}
	tc_cr.attrs = Attributes.neutral()
	tc_cr.attrs["vitality"] = 24.0
	tc_cr._go(0)
	check(tc_cr.page == 0 and tc_cr.pages[0].visible and not tc_cr.pages[1].visible and tc_cr.back_btn.text == "Menu" and tc_cr.next_btn.visible and not tc_cr.begin_btn.visible and not tc_cr.sidebar.visible, "1.7: page 1 (Name) first: Menu + Next visible, Begin hidden, no sidebar")
	check(tc_cr.step_btns.size() == 5 and tc_cr.pages.size() == 5, "1.7: five pages and a five-step bar")
	tc_cr._next()
	check(tc_cr.page == 1 and tc_cr.back_btn.text == "Back" and tc_cr.card_text("xuesha").contains(String(Cultivation.STARTS.xuesha.blurb)), "1.7: Next goes to the start cards (each card shows its blurb)")
	tc_cr._go(4)
	check(tc_cr.page == 4 and tc_cr.begin_btn.visible and not tc_cr.next_btn.visible and tc_cr.sidebar.visible and tc_cr.summary.text.contains("Difficulty"), "1.7: Fate can jump to page 5: Begin replaces Next, the summary is shown")
	tc_cr._back()
	check(tc_cr.page == 3, "1.7: Back returns one page")
	tc_cr.root_mode = "choice"
	tc_cr.chosen.clear()
	tc_cr._go(2)
	check(tc_cr.page == 2 and tc_cr.next_btn.disabled and tc_cr.next_btn.tooltip_text.contains("Pick 1–5") and tc_cr.status.text.contains("Pick 1–5"), "1.7: Choice with no element: Next disabled with the reason")
	tc_cr._next()
	tc_cr._go(4)
	check(tc_cr.page == 2 and (tc_cr.step_btns[3] as Button).disabled and (tc_cr.step_btns[4] as Button).disabled and not (tc_cr.step_btns[0] as Button).disabled, "1.7: an invalid page blocks Next and the later steps, earlier steps stay open")
	tc_cr._toggle("metal", true)
	check(not tc_cr.next_btn.disabled and tc_cr.root_hint.text.contains("costs 7"), "1.7: picking Metal (Heavenly, 7 points) unlocks Next")
	tc_cr._toggle("water", true)
	tc_cr._next()
	check(tc_cr.page == 3 and int(Creation.validate(tc_cr._choice_spec()).left) == 7, "1.7: Metal + Water (5 points) → page 4 with 7 points left")
	var tc_o: OptionButton = tc_cr.talent_pick.physique
	check(tc_o.visible and not tc_o.fit_to_longest_item and tc_o.get_item_text(0).begins_with("0 ·") and tc_o.get_item_text(1).split(" · ")[0].is_valid_int(), "1.7: the talent shop lists the cost first and never widens to its longest item")
	var tc_emp: int = (tc_cr.talent_ids.physique as Array).find("emperor")
	tc_o.item_selected.emit(tc_emp)
	check(tc_cr.choice_talent.physique == "emperor" and tc_cr.tablets.physique.talent.get("id", "") == "emperor" and int(Creation.validate(tc_cr._choice_spec()).left) == 1, "1.7: buying the Emperor physique (6) shows it on the tablet and leaves 1 point")
	tc_cr._place("body", 1)
	tc_cr._place("body", 1)
	tc_cr._place("body", 1)
	tc_cr._place("body", 1)
	check(int(tc_cr.placement.get("body", 0)) == 3 and (tc_cr.attr_rows.body.plus as Button).disabled, "1.7: 1 point left = 3 attribute points; a fourth + is refused and + is disabled")
	tc_cr._place("body", -1)
	check(int(tc_cr.placement.get("body", 0)) == 2 and not (tc_cr.attr_rows.body.plus as Button).disabled, "1.7: − gives a point back")
	tc_cr.placement = {}
	tc_cr._place("vitality", 1)
	tc_cr._place("vitality", 1)
	check(int(tc_cr.placement.get("vitality", 0)) == 1 and (tc_cr.attr_rows.vitality.plus as Button).disabled, "1.7: + stops at 25 at birth (Vitality 24 takes only one point)")
	tc_o.item_selected.emit((tc_cr.talent_ids.physique as Array).find("severed_yin"))
	check(int(Creation.validate(tc_cr._choice_spec()).left) == 10 and not tc_cr.next_btn.disabled, "1.7: a cursed physique gives 3 back (7 + 3 = 10 left)")
	tc_cr.placement = {}
	tc_o.item_selected.emit(tc_emp)
	(tc_cr.talent_pick.eye as OptionButton).item_selected.emit((tc_cr.talent_ids.eye as Array).find("double_pupil"))
	check(tc_cr.next_btn.disabled and tc_cr.status.text.contains("Over budget") and (tc_cr.step_btns[4] as Button).disabled, "1.7: over budget on page 4 blocks Next with the reason")
	(tc_cr.talent_pick.eye as OptionButton).item_selected.emit(0)
	tc_cr._next()
	check(tc_cr.page == 4 and tc_cr.slot_btns.size() == 3 and tc_cr.diff_btns.size() == 3 and not tc_cr.begin_btn.disabled, "1.7: page 5 has 3 difficulties and 3 save slots; Begin enabled")
	tc_cr.slot_btns.life3.pressed.emit()
	tc_cr.diff_btns.heaven.pressed.emit()
	check(tc_cr.slot == "life3" and tc_cr.slot_btns.life3.button_pressed and tc_cr.difficulty == "heaven" and tc_cr.death_btns.choose.disabled and tc_cr.summary.text.contains("Heaven-Defier") and tc_cr.summary.text.contains("slot 3"), "1.7: picking slot 3 and Heaven-Defier updates the summary; death mode is locked")
	tc_cr.gender_btns.female.pressed.emit()
	check(tc_cr.gender == "female" and tc_cr.name_edit.text == "Lin Xue" and tc_cr.summary.text.contains("Lin Xue"), "1.7: picking Female renames the default Lin Mo to Lin Xue")
	var tc_made17: Cultivator = tc_cr._make_cultivator()
	check(tc_made17.difficulty == "heaven" and tc_made17.gender == "female" and String(tc_made17.physique.id) == "emperor" and tc_made17.root_mode == "choice", "1.7: the paged choices reach the new life")
	tc_cr.free()
	await process_frame
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
