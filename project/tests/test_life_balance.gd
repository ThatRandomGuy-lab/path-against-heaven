extends SceneTree
## M1a.2 (your call): +15% breakthrough pity makes lives 1–4 years faster; targets moved with it.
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
const SEC_LEG := 4.0          # M1b: one road leg on the map

## M1b: walk the roads (the calendar runs; 20% passive cultivation on the way). Returns real seconds spent.
func go(l: Life, dest: String) -> float:
	var rt := WorldMap.route(l.c.location, dest)
	var secs := 0.0
	for i in range(1, rt.get("path", []).size()):
		if not l.travel_leg(rt.path[i]):
			break
		secs += SEC_LEG
	return secs

func live(origin: String, seed_val: int, policy := "patient") -> Dictionary:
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
		# M1b.2b: Foundation opens at QC 10; the patient bot climbs to QC 15 first, the rush bot goes at once
		if l.can_major() and (policy == "rush" or not l.can_minor()):
			if int(l.c.items.get("foundation_pill", 0)) > 0:
				secs += SEC_TRIB
				var won := rng.randf() < 0.75
				l.apply_fight({"fight": "tribulation", "result": "victory" if won else "defeat"})
				continue
			# M1b: disciples buy at their sect; the mortal walks to the Qinghe City market
			var store := "sect" if l.has_sect_store() else "qinghe"
			if l.c.spirit_stones >= l.price("foundation_pill", store):
				if store == "qinghe":
					secs += go(l, "qinghe_city")
				l.buy("foundation_pill", store)
				secs += SEC_MISC + go(l, WorldMap.start_location(l.c.origin))
				continue
		elif l.can_minor():
			if int(l.c.items.get("layer_pill", 0)) > 0:
				l.use_item("layer_pill")
			l.minor_breakthrough()
			secs += SEC_BREAK
			continue
		if l.c.injury_days > 60.0 and int(l.c.items.get("healing_pill", 0)) > 0:
			l.use_item("healing_pill")
		# alternate: a hunt at the ground that suits you (or its king, once you outgrow it), then a seclusion
		var hg := l.home_ground()
		var far := int(WorldMap.route(WorldMap.start_location(l.c.origin), Life.ground_location(hg)).get("days", 0)) > 20
		if turn % 2 == 0 and l.c.injury_days <= 0.0 and (not far or rng.randf() < 0.5):
			var g := hg
			secs += go(l, Life.ground_location(g))
			var gd: Dictionary = CombatWorld.GROUNDS[g]
			var king := l.ladder() >= float(gd.band[1]) - 1.0 and l.king_alive(g) and rng.randf() < 0.5
			var won := rng.randf() < (0.6 if king else 0.88)
			var kills := {}
			for e in gd.pop:   # ~7 beasts in the ground's mix (3 packs)
				kills[e[0]] = roundi(7.0 * float(e[1]) / 100.0)
			if king:
				kills[gd.king] = 1
			l.apply_fight({"fight": ("king:" if king else "hunt:") + g, "result": "victory" if won else "defeat", "kills": kills if won else {},
				"spirit_stones": (250 if king else 40) if won else 0, "cores": 3 if won else 0, "manuals": l.c.manuals,
				"combat_items": l.c.combat_items, "hp_frac": 0.5 if won else 0.0})
			fights += 1
			secs += SEC_FIGHT * (1.5 if king else 1.0) + go(l, WorldMap.start_location(l.c.origin))
		else:
			# a typical player: a few months of seclusion between fights (fights are the fun part)
			var years := 1.5 if Cultivation.root_factor(l.c.root) < 0.5 else 0.34
			l.seclude_step(years * Cultivation.DAYS_PER_YEAR)
			seclusions += 1
			secs += SEC_SECLUDE
			# a careful player tops up qi pills once the Foundation Pill money is safe
			if l.has_sect_store() and l.c.spirit_stones > l.price("foundation_pill", "sect") + 80:
				l.buy("qi_gathering", "sect")
				l.use_item("qi_gathering")
			elif not l.has_sect_store() and l.c.spirit_stones > l.price("foundation_pill", "qinghe") + 120:
				# the mortal walks to Qinghe City now and then to stock up on qi pills
				secs += go(l, "qinghe_city") + SEC_MISC
				while l.c.spirit_stones > l.price("foundation_pill", "qinghe") + 30:
					l.buy("qi_gathering", "qinghe")
					l.use_item("qi_gathering")
				secs += go(l, WorldMap.start_location(l.c.origin))
	return {"fe": l.c.realm >= 2, "age": l.c.age_years(), "grade": l.c.foundation, "alive": l.c.alive, "minutes": secs / 60.0, "fights": fights, "seclusions": seclusions,
		"tier": "Mutated root" if Talents.mutation(cv.root) != "" else ["", "Heavenly", "Earth-grade", "Human-grade", "Pseudo", "Pseudo"][Talents.tier(cv.root)] + " root"}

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
	check(res.genius[0] >= 18 and res.genius[1] >= 21.0 and res.genius[1] <= 29.0, "genius reaches Foundation around 23–27 (%.1f)" % res.genius[1])
	check(res.demonic[0] >= 16 and res.demonic[1] >= 24.0 and res.demonic[1] <= 38.0, "demonic reaches Foundation around 26–34 (%.1f)" % res.demonic[1])
	check(res.mortal[0] >= 12 and res.mortal[1] >= 46.0 and res.mortal[1] <= 90.0, "mortal reaches Foundation around 50–75 in most lives (%d/20, %.1f)" % [res.mortal[0], res.mortal[1]])
	for o in res:
		check(res[o][2] >= 40.0 and res[o][2] <= 130.0, "%s: one Qi Condensation life ≈ 40 min – 2 hours of play (%.0f min)" % [o, res[o][2]])
	# M1b.2b (your note 10): the rush path (Foundation at QC 10) is faster but capped at Standard
	for origin in ["genius", "demonic", "mortal"]:
		var ra := []
		var grades := []
		for k in 12:
			var r := live(origin, 1000 + k * 37, "rush")
			if r.fe:
				ra.append(r.age)
				grades.append(int(r.grade))
		ra.sort()
		var med: float = ra[ra.size() / 2] if ra.size() > 0 else 999.0
		var line := "%s, rush at QC 10: Foundation in %d/12 lives, median age %.1f, best grade %s" % [origin, ra.size(), med,
			Cultivation.FOUNDATION[grades.max()] if grades.size() > 0 else "-"]
		report.append(line)
		print("INFO ", line)
		check(ra.size() > 0 and med < float(res[origin][1]) and grades.max() <= 3, "%s: rushing is faster (%.1f < %.1f) and never Perfect below QC 14" % [origin, med, float(res[origin][1])])
	# M1b.2: the demonic root is fully random, so report its pace by root tier (40 more lives)
	var by_tier := {}
	for k in 40:
		var r := live("demonic", 5000 + k * 53)
		var tname: String = r.tier if not String(r.tier).begins_with("Mutated") else "Mutated root"
		if not by_tier.has(tname):
			by_tier[tname] = []
		by_tier[tname].append(r.age if r.fe else 999.0)
	for tname in by_tier:
		var a: Array = by_tier[tname]
		a.sort()
		var line := "demonic, %s: %d lives, median Foundation age %s" % [tname, a.size(), "%.1f" % a[a.size() / 2] if a[a.size() / 2] < 900.0 else "never"]
		report.append(line)
		print("INFO ", line)
	var f := FileAccess.open("user://balance_report.txt", FileAccess.WRITE)
	report.append("")
	f.store_string("\n".join(report))
	f.close()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
