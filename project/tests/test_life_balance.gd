extends SceneTree
## M1b.2c 1.8: Qi Condensation pace, per home (DESIGN/15 §3; M1b.3 homes and examinations). Faster base cultivation for QC only
## (Cultivation.REALM_GAIN) and the re-tuned black seed should give every home a median QC life of 20–30 real
## minutes, reaching Foundation at about 20–23. This suite runs 20 rolled lives per home with the balance bot
## (tests/balance_bot.gd); the tier order is checked in test_life_balance_tiers.gd.
const Bot = preload("res://tests/balance_bot.gd")
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	var report := []
	var by_tier := {}
	var ranks := {}
	var hides := {}
	for start in Bot.STARTS:
		var ages := []
		var years := []
		var mins := []
		var all_min := []
		var fe := 0
		for k in Bot.LIVES_PER_START:
			var r := Bot.live(start, 1000 + k * 37)
			all_min.append(r.minutes - r.exam_min)
			ranks[r.rank] = int(ranks.get(r.rank, 0)) + 1
			hides[r.hid] = int(hides.get(r.hid, 0)) + 1
			var tkey: String = r.tier
			if not by_tier.has(tkey):
				by_tier[tkey] = {"age": [], "years": [], "min": [], "fe": 0, "n": 0}
			by_tier[tkey].n += 1
			if r.fe:
				fe += 1
				ages.append(r.age)
				years.append(r.qc_years)
				mins.append(r.minutes - r.exam_min)   # core loop only: the examination is story content
				by_tier[tkey].age.append(r.age)
				by_tier[tkey].years.append(r.qc_years)
				by_tier[tkey].min.append(r.minutes - r.exam_min)
				by_tier[tkey].fe += 1
		all_min.sort()
		var med_age := Bot.median(ages)
		var med_years := Bot.median(years)
		var med_min := Bot.median(mins)
		var line := "%s: Foundation in %d/%d lives, median Foundation age %.1f (in-game QC %.1f years), median play %.1f min (max %.0f)" % [
			start, fe, Bot.LIVES_PER_START, med_age, med_years, med_min, float(all_min[-1]) if not all_min.is_empty() else 0.0]
		report.append(line)
		print("INFO start ", line)
		check(fe >= 18, "%s reaches Foundation in at least 18/20 lives (%d/%d)" % [start, fe, Bot.LIVES_PER_START])
		check(med_min >= 20.0 and med_min <= 30.0, "%s: median Qi Condensation life is 20–30 min (%.1f min)" % [start, med_min])
	print("INFO by root tier, random rolls over all starts (%d lives):" % (Bot.STARTS.size() * Bot.LIVES_PER_START))
	print("INFO examinations: rank at entry %s · root shown %s" % [str(ranks), str(hides)])
	for tkey in ["Heavenly single", "Earth-grade dual", "Human-grade triple", "Pseudo four", "Pseudo five", "Mutated root"]:
		if not by_tier.has(tkey):
			continue
		var b: Dictionary = by_tier[tkey]
		var line := "  %s: %d lives, Foundation %d, median age %.1f (in-game QC %.1f years), median play %.1f min" % [
			tkey, int(b.n), int(b.fe), Bot.median(b.age), Bot.median(b.years), Bot.median(b.min)]
		report.append(line)
		print("INFO ", line)
	report.append("")
	report.append("M1b.2c 1.8 · REALM_GAIN %s · seed base %s · seclusion chunk %.2f y" % [str(Cultivation.REALM_GAIN), str(Cultivation.SEED_BASE), Bot.CHUNK_YEARS])
	var f := FileAccess.open("user://balance_report.txt", FileAccess.WRITE)
	f.store_string("\n".join(report))
	f.close()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
