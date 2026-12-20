extends SceneTree
## M1b.2a probe: root, mutation and talent rarity over many rolls (not part of the suite).
func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for origin in ["mortal", "genius", "demonic"]:
		var n := 100000
		var mut := {}
		var tiers := [0, 0, 0, 0, 0, 0]
		var fsum := 0.0
		for i in n:
			var r := Talents.roll_root(origin, rng)
			var m := Talents.mutation(r)
			if m != "":
				mut[m] = int(mut.get(m, 0)) + 1
			tiers[Talents.tier(r)] += 1
			fsum += Talents.root_factor(r)
		var tot := 0
		for k in mut: tot += int(mut[k])
		print("%s: avg speed %.2f  tiers %s  mutations %.2f%%  %s" % [origin, fsum / n, str(tiers.slice(1)), 100.0 * tot / n, str(mut)])
		var pc := {"physique": {}, "bone": {}, "eye": {}}
		for i in 20000:
			for k in pc:
				var t := Talents.roll(k, origin, rng)
				var tier: String = "none" if t.is_empty() else String(Talents.data(k, t.id).tier)
				pc[k][tier] = int(pc[k].get(tier, 0)) + 1
		print("   talents per 20000: ", pc)
	var r2 := Talents.roll_root("demonic", rng)
	print(Talents.root_name(r2), " | ", Talents.tier_name(r2), " | x", Talents.root_factor(r2))
	quit()
