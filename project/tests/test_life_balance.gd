extends SceneTree
## M1b.2c 1.5: balance bot rewritten per START (qingxu, xuanji, xuesha, wanderer) with the same sensible player
## policy as before (DESIGN/15 §2, §3). Starts no longer differ in strength; the black seed is scaled by root tier.
## Temporary LOOSE targets only: every start reaches Foundation in most lives and one QC life stays within 130 min.
## The real 20–30 min targets (and the faster base gain) come in task 1.8; nothing is tuned here.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

const LIVES_PER_START := 20
const SEC_FIGHT := 120.0      # real seconds per fight
const SEC_SECLUDE := 22.0     # per seclusion (dialog + time-lapse)
const SEC_BREAK := 8.0
const SEC_TRIB := 240.0
const SEC_MISC := 10.0        # store / items visits
const SEC_LEG := 4.0          # M1b: one road leg on the map
const STARTS := ["qingxu", "xuanji", "xuesha", "wanderer"]

## M1b: walk the roads (the calendar runs; 20% passive cultivation on the way). Returns real seconds spent.
func go(l: Life, dest: String) -> float:
	var rt := WorldMap.route(l.c.location, dest)
	var secs := 0.0
	for i in range(1, rt.get("path", []).size()):
		if not l.travel_leg(rt.path[i]):
			break
		secs += SEC_LEG
	return secs

func tier_key(root: Dictionary) -> String:
	if Talents.mutation(root) != "":
		return "Mutated root"
	return ["", "Heavenly single", "Earth-grade dual", "Human-grade triple", "Pseudo four", "Pseudo five"][Talents.tier(root)]

func live(start: String, seed_val: int, policy := "patient") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Bot", "male", start, Cultivation.roll_root(rng), "fate", "cultivator", "restart", rng)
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
			# disciples buy at their sect store; servants and wanderers walk to the Qinghe City market
			var store := "sect" if l.has_sect_store() else "qinghe"
			if l.c.spirit_stones >= l.price("foundation_pill", store):
				if store == "qinghe":
					secs += go(l, "qinghe_city")
				l.buy("foundation_pill", store)
				secs += SEC_MISC + go(l, WorldMap.start_location(l.c.start))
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
		var far := int(WorldMap.route(WorldMap.start_location(l.c.start), Life.ground_location(hg)).get("days", 0)) > 20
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
			secs += SEC_FIGHT * (1.5 if king else 1.0) + go(l, WorldMap.start_location(l.c.start))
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
				# servants and wanderers walk to Qinghe City now and then to stock up on qi pills
				secs += go(l, "qinghe_city") + SEC_MISC
				while l.c.spirit_stones > l.price("foundation_pill", "qinghe") + 30:
					l.buy("qi_gathering", "qinghe")
					l.use_item("qi_gathering")
				secs += go(l, WorldMap.start_location(l.c.start))
	return {"fe": l.c.realm >= 2, "age": l.c.age_years(), "grade": l.c.foundation, "alive": l.c.alive, "minutes": secs / 60.0,
		"fights": fights, "seclusions": seclusions, "tier": tier_key(cv.root), "seed_base": cv.seed_base}

func median(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var s := a.duplicate()
	s.sort()
	return float(s[s.size() / 2])

func _initialize() -> void:
	var report := []
	var by_tier := {}
	for start in STARTS:
		var ages := []
		var mins := []
		var all_min := []
		var fe := 0
		for k in LIVES_PER_START:
			var r := live(start, 1000 + k * 37)
			all_min.append(r.minutes)
			var tkey: String = r.tier
			if not by_tier.has(tkey):
				by_tier[tkey] = {"age": [], "min": [], "fe": 0, "n": 0}
			by_tier[tkey].n += 1
			if r.fe:
				fe += 1
				ages.append(r.age)
				mins.append(r.minutes)
				by_tier[tkey].age.append(r.age)
				by_tier[tkey].min.append(r.minutes)
				by_tier[tkey].fe += 1
		all_min.sort()
		var med_age := median(ages)
		var med_min := median(mins)
		var line := "%s: Foundation in %d/%d lives, median age %.1f, median play %.0f min (max %.0f)" % [start, fe, LIVES_PER_START, med_age, med_min, float(all_min[-1]) if not all_min.is_empty() else 0.0]
		report.append(line)
		print("INFO start ", line)
		check(fe >= 10, "%s reaches Foundation in most lives (%d/%d)" % [start, fe, LIVES_PER_START])
		check(med_min > 0.0 and med_min <= 130.0, "%s: one Qi Condensation life stays within 130 min for now (median %.0f min)" % [start, med_min])
	print("INFO by root tier (all starts, %d lives):" % (STARTS.size() * LIVES_PER_START))
	for tkey in ["Heavenly single", "Earth-grade dual", "Human-grade triple", "Pseudo four", "Pseudo five", "Mutated root"]:
		if not by_tier.has(tkey):
			continue
		var b: Dictionary = by_tier[tkey]
		var line := "  %s: %d lives, Foundation %d, median age %.1f, median play %.0f min" % [tkey, int(b.n), int(b.fe), median(b.age), median(b.min)]
		report.append(line)
		print("INFO ", line)
	var f := FileAccess.open("user://balance_report.txt", FileAccess.WRITE)
	report.append("")
	f.store_string("\n".join(report))
	f.close()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
