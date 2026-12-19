extends SceneTree
## Affix rolls by grade, application to shot specs, mastery gating, element × form specs.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for g in Affixes.GRADES:
		var ok := true
		for k in 200:
			var a := Affixes.roll(g, rng)
			var r: Array = Affixes.GRADE_ROLLS[g]
			if a.size() < r[0] or a.size() > r[1]: ok = false
			if a.size() != Array(a).filter(func(x): return true).size(): ok = false
		check(ok, "%s rolls %s affixes" % [g, str(Affixes.GRADE_ROLLS[g])])
	var base := Arts.basic_spec("sword", "fire", {"affixes": [], "mastery": 5}, 1.0)
	check(base.count == 1 and base.fx.has("burn"), "fire sword: 1 crescent with burn")
	var s2 := Arts.basic_spec("sword", "fire", {"affixes": ["proj2", "pierce", "haste"], "mastery": 5}, 1.0)
	check(s2.count == 3 and s2.pierce == 2 and is_equal_approx(s2.interval, base.interval * 0.85), "affixes: +2 proj, +1 pierce, -15% interval")
	var s3 := Arts.basic_spec("sword", "fire", {"affixes": ["proj2", "pierce", "haste"], "mastery": 2}, 1.0)
	check(s3.count == 3 and s3.pierce == 1, "mastery 2 (Adept) activates only the first affix")
	var s4 := Arts.basic_spec("spell", "lightning", {"affixes": ["chain"], "mastery": 5}, 1.0)
	check(int(s4.fx.chain) == 3, "lightning spell chains 2 + affix 1 = 3")
	var s5 := Arts.basic_spec("palm", "water", {"affixes": [], "mastery": 5}, 1.0)
	check(s5.count == 5 and s5.fx.has("slow"), "water palm: 5-shot cone that slows")
	var s6 := Arts.basic_spec("spear", "metal", {"affixes": ["pierce"], "mastery": 5}, 1.0)
	check(s6.pierce == -1, "spear keeps infinite pierce")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
