extends SceneTree
## M1a balance bot: simulate whole Qi Condensation lives per origin with a sensible player policy and check
## the pacing targets (DESIGN/10 §4): Foundation age genius ~24–28, demonic ~30–40, mortal ~60–90 (and
## usually before 120), and about 1–2 hours of real play per QC life.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

const SEC_FIGHT := 120.0      # real seconds per fight
const SEC_SECLUDE := 22.0     # per seclusion (dialog + time-lapse)
const SEC_BREAK := 8.0
const SEC_TRIB := 240.0
const SEC_MISC := 10.0        # store / items visits

func live(origin: String, seed_val: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Bot", "male", origin, Cultivation.roll_root(origin, rng), "fate", "cultivator", "restart", rng)
	var l := Life.new()
	l.c = cv
	l.rng.seed = seed_val
	l.slot = "bot_tmp"
	var secs := 0.0
	var fights := 0
	var seclusions := 0
	var turn := 0
	while l.c.alive and l.c.realm < 2 and turn < 3000:
		turn += 1
		if l.can_major():
			if int(l.c.items.get("foundation_pill", 0)) > 0:
				secs += SEC_TRIB
				var won := rng.randf() < 0.75
				l.apply_fight({"fight": "tribulation", "result": "victory" if won else "defeat"})
				continue
			var store := "sect" if l.has_sect_store() else "market"
			if l.c.spirit_stones >= l.price("foundation_pill", store):
				l.buy("foundation_pill", store)
				secs += SEC_MISC
				continue
		elif l.can_minor():
			if int(l.c.items.get("layer_pill", 0)) > 0:
				l.use_item("layer_pill")
			l.minor_breakthrough()
			secs += SEC_BREAK
			continue
		if l.c.injury_days > 60.0 and int(l.c.items.get("healing_pill", 0)) > 0:
			l.use_item("healing_pill")
		# alternate: a fight, then a seclusion long enough to absorb it (no fatigue farming)
		if turn % 2 == 0 and l.c.injury_days <= 0.0:
			var spar := rng.randf() < 0.35
			var won := rng.randf() < (0.7 if spar else 0.88)
			var kills := {"rival": 1} if spar else {"wolf": 6, "wolf_alpha": 1, "rogue": 1, "caster": 1}
			l.apply_fight({"fight": "spar" if spar else "hunt", "result": "victory" if won else "defeat", "kills": kills if won else {},
				"spirit_stones": (50 if spar else 40) if won else 0, "cores": 0 if spar else 2, "manuals": l.c.manuals,
				"combat_items": l.c.combat_items, "hp_frac": 0.6 if won else 0.0})
			fights += 1
			secs += SEC_FIGHT
		else:
			# a typical player: a few months of seclusion between fights (fights are the fun part)
			var years := 1.5 if Cultivation.root_factor(l.c.root) < 0.5 else 0.34
			l.seclude_step(years * Cultivation.DAYS_PER_YEAR)
			seclusions += 1
			secs += SEC_SECLUDE
			# a careful player tops up qi pills once the Foundation Pill money is safe
			if l.c.spirit_stones > l.price("foundation_pill", "sect" if l.has_sect_store() else "market") + 80:
				l.buy("qi_gathering", "sect" if l.has_sect_store() else "market")
				l.use_item("qi_gathering")
	return {"fe": l.c.realm >= 2, "age": l.c.age_years(), "alive": l.c.alive, "minutes": secs / 60.0, "fights": fights, "seclusions": seclusions}

func _initialize() -> void:
	var report := []
	var res := {}
	for origin in ["genius", "demonic", "mortal"]:
		var ages := []
		var mins := []
		var fe := 0
		for k in 20:
			var r := live(origin, 1000 + k * 37)
			if r.fe:
				fe += 1
				ages.append(r.age)
				mins.append(r.minutes)
		ages.sort()
		mins.sort()
		var med_age: float = ages[ages.size() / 2] if ages.size() > 0 else 999.0
		var med_min: float = mins[mins.size() / 2] if mins.size() > 0 else 0.0
		res[origin] = [fe, med_age, med_min]
		var line := "%s: Foundation in %d/20 lives, median age %.1f, median play %.0f min" % [origin, fe, med_age, med_min]
		report.append(line)
		print("INFO ", line)
	check(res.genius[0] >= 18 and res.genius[1] >= 22.0 and res.genius[1] <= 30.0, "genius reaches Foundation around 24–28 (%.1f)" % res.genius[1])
	check(res.demonic[0] >= 16 and res.demonic[1] >= 27.0 and res.demonic[1] <= 42.0, "demonic reaches Foundation around 30–40 (%.1f)" % res.demonic[1])
	check(res.mortal[0] >= 12 and res.mortal[1] >= 55.0 and res.mortal[1] <= 95.0, "mortal reaches Foundation around 60–90 in most lives (%d/20, %.1f)" % [res.mortal[0], res.mortal[1]])
	for o in res:
		check(res[o][2] >= 45.0 and res[o][2] <= 130.0, "%s: one Qi Condensation life ≈ 1–2 hours of play (%.0f min)" % [o, res[o][2]])
	var f := FileAccess.open("user://balance_report.txt", FileAccess.WRITE)
	f.store_string("\n".join(report))
	f.close()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
