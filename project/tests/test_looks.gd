extends SceneTree
## M1b.3 F1: figures and portraits by gender and age (the adult look starts at 18), robe colours, human foes.
var fails := 0
var passes := 0
func check(ok: bool, m: String) -> void:
	if ok: passes += 1; print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	for g in ["male", "female"]:
		var young := Looks.portrait(g, 17.99)
		var old := Looks.portrait(g, 18.0)
		check(young.contains("youth") and old.contains("adult") and Looks.portrait(g, 15.0) == young and Looks.portrait(g, 300.0) == old, "%s portrait changes at exactly 18" % g)
		check(ResourceLoader.exists(young) and ResourceLoader.exists(old), "%s portraits exist" % g)
	check(Looks.rig("female", 17.99) == "f_youth" and Looks.rig("female", 18.0) == "f_adult" and Looks.rig("male", 16.0) == "m_c1", "the female figure changes at exactly 18")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := Cultivator.create("Test", "female", "qinghe_city", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, 5, "test_looks")
	check(c.age_years() < 18.0 and l.hero_stats().look.rig == "f_youth_village" and String(l.hero_stats().look.portrait).contains("youth"), "a new life (%.1f years) fights and shows as a youth" % c.age_years())
	c.birth_day = c.day - 18.01 * Cultivation.DAYS_PER_YEAR
	check(l.hero_stats().look.rig == "f_adult_village" and String(l.hero_stats().look.portrait).contains("adult"), "after the 18th birthday: the adult look")
	var seen := {}
	for sect in ["Qingxu Sect", "Xuanji Sect", "Xuesha Sect"]:
		for rank in ["servant", "outer", "inner"]:
			seen[str(Looks.robe(sect, rank))] = true
	check(seen.size() == 9 and not seen.has(str(Looks.robe("", "none"))), "nine sect robes, all different, none like a wanderer's")
	check(Looks.robe("Qingxu Sect", "guest") == Looks.robe("", "none"), "a guest elder keeps their own robe")
	for t in CombatWorld.ENEMIES:
		var human := String(CombatWorld.ENEMIES[t].rig).begins_with("m_")
		check(Looks.foe(t, "", 0).is_empty() != human, "%s: %s" % [t, "has a human look" if human else "is a beast, no robe"])
	for t in Looks.FOES:
		for n in 3:
			var f := Looks.foe(t, "", n)
			check(FileAccess.file_exists("res://art/rigs/%s/rig.json" % f.rig) and f.rig != "f_youth", "%s figure %d exists and is an adult" % [t, n])
	check(Looks.foe("rogue", "Xuesha Raider", 0).robe == [0.985, 0.9, 0.95] and Looks.foe("rogue", "Senior Brother Zhao", 2).rig == "m_c1", "named foes wear what their name says")
	var teal := Color.from_hsv(0.48, 0.7, 0.5)
	var skin := Color.from_hsv(0.05, 0.4, 0.9)
	check(absf(Looks.recolour(teal, Looks.robe("Xuesha Sect", "inner")).h - 0.99) < 0.02 and Looks.recolour(skin, Looks.robe("Xuesha Sect", "inner")) == skin, "the robe takes the colour, skin does not")
	for p in ["old_liu", "su_wan", "fang_ji", "zhou_hao", "qin_wuya", "shen_lan", "xiao_chengfeng", "bai_ruxue", "ku_rong", "granny_mei", "xue_lang", "chi_yao"]:
		check(ResourceLoader.exists(Looks.DIR + p + ".jpg"), "portrait: " + p)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_looks.json"))
	print("%d passed" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
