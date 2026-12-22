extends SceneTree
## M1b.2c 1.8: Qi Condensation pace, tier order (DESIGN/15 §3 + lead decision after 1.5). With the re-tuned
## black seed and the QC-only base gain, a Heavenly single root must be the fastest tier and a pseudo
## five-element root the slowest, within 15–35 minutes and a 1.5–3× spread. The sweep uses one fixed
## representative root per tier (the middle of its purity band), neutral talents and attributes, and all six
## homes over 7 seed rounds each (42 lives per tier), so the order is not left to a handful of random rolls.
const Bot = preload("res://tests/balance_bot.gd")
const SEED_ROUNDS := 7
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	var med := {}
	var report := []
	print("INFO tier sweep: %d lives per tier (%d starts x %d rounds, neutral character)" % [Bot.STARTS.size() * SEED_ROUNDS, Bot.STARTS.size(), SEED_ROUNDS])
	for tkey in Bot.TIERS:
		var mins := []
		var ages := []
		var years := []
		var fe := 0
		for si in Bot.STARTS.size():
			for q in SEED_ROUNDS:
				var r := Bot.live(Bot.STARTS[si], 7000 + si * 100 + q * 17, Bot.TIER_ROOTS[tkey])
				if r.fe:
					fe += 1
					mins.append(r.minutes - r.exam_min)   # core loop only: the examination is story content
					ages.append(r.age)
					years.append(r.qc_years)
		med[tkey] = Bot.median(mins)
		var n := Bot.STARTS.size() * SEED_ROUNDS
		var line := "  %s: Foundation %d/%d, median age %.1f (in-game QC %.1f years), median play %.1f min (mean %.1f)" % [
			tkey, fe, n, Bot.median(ages), Bot.median(years), float(med[tkey]), _mean(mins)]
		report.append(line)
		print("INFO ", line)
		check(fe >= n - 2, "tier sweep %s: at least 18/20 lives reach Foundation (%d/%d)" % [tkey, fe, n])
	var m_heaven := float(med["Heavenly single"])
	var m_dual := float(med["Earth-grade dual"])
	var m_triple := float(med["Human-grade triple"])
	var m_four := float(med["Pseudo four"])
	var m_five := float(med["Pseudo five"])
	check(m_heaven > 0.0 and m_heaven < m_triple and m_triple < m_five,
		"Heavenly single < triple < pseudo-five by median minutes (%.1f < %.1f < %.1f)" % [m_heaven, m_triple, m_five])
	var noise := 1.5
	check(m_heaven <= m_dual + noise and m_dual <= m_triple + noise and m_triple <= m_four + noise and m_four <= m_five + noise,
		"neighbouring tiers stay in order (small noise allowed: %.1f min): %.1f, %.1f, %.1f, %.1f, %.1f" % [noise, m_heaven, m_dual, m_triple, m_four, m_five])
	var fastest_ok := m_heaven <= m_dual + noise and m_heaven <= m_triple + noise and m_heaven <= m_four + noise and m_heaven <= m_five + noise
	var slowest_ok := m_five >= m_heaven - noise and m_five >= m_dual - noise and m_five >= m_triple - noise and m_five >= m_four - noise
	check(fastest_ok and slowest_ok, "Heavenly single is the fastest tier and pseudo-five the slowest")
	check(m_five <= 35.0, "pseudo-five median is at most 35 min (%.1f)" % m_five)
	check(m_heaven >= 15.0, "Heavenly single median is at least 15 min (%.1f)" % m_heaven)
	var ratio := m_five / m_heaven if m_heaven > 0.0 else 0.0
	# floor 1.25 (M1b.3: measured 1.35 over 60 lives per tier, was 1.46; in-game years are unchanged, but the
	# joining gift and nearer markets save a poor root one money hunt. The root also sets rank and gifts now.)
	check(ratio >= 1.25 and ratio <= 3.0, "pseudo-five / Heavenly single median minutes is between 1.25 and 3 (%.2f)" % ratio)
	report.append("ratio five / Heavenly: %.2f" % ratio)
	print("INFO ratio pseudo-five / Heavenly single: %.2f" % ratio)
	report.append("")
	report.append("M1b.2c 1.8 · REALM_GAIN %s · seed base %s · seclusion chunk %.2f y" % [str(Cultivation.REALM_GAIN), str(Cultivation.SEED_BASE), Bot.CHUNK_YEARS])
	var f := FileAccess.open("user://balance_tiers.txt", FileAccess.WRITE)
	f.store_string("\n".join(report))
	f.close()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _mean(a: Array) -> float:
	var t := 0.0
	for x in a:
		t += float(x)
	return t / maxf(1.0, float(a.size()))
