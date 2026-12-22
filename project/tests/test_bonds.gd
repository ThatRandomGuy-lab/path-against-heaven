extends SceneTree
## DESIGN/35 (L4b): memory, grudges, rumours and your name. You insult somebody in one town and are known for it in another;
## stories change on the way; slights fade and blood feuds do not; others fight their own feuds.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(nm := "Lin Mo") -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var c := Cultivator.create(nm, "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.rng.seed = 11
	c.birth_day = c.day - 25.0 * Cultivation.DAYS_PER_YEAR
	c.spirit_stones = 5000
	return l

func months(l: Life, n: int) -> void:
	for i in n:
		l.c.day += 30.0
		Souls.month(l)

func _initialize() -> void:
	var l := mk()
	var here := Souls.living(l)
	var p: Dictionary = here[2]
	p.loc = l.c.location
	here[3].loc = l.c.location
	var o0 := Bonds.opinion(l, p)
	check(Bonds.give(l, p) != "" and Bonds.opinion(l, p) > o0 + 2.0, "a gift is remembered (%.0f to %.0f)" % [o0, Bonds.opinion(l, p)])
	p.inj = 100.0
	l.c.items["healing_pill"] = 1
	check(Bonds.heal(l, p) != "" and p.inj == 0.0 and Bonds.opinion(l, p) > o0 + 25.0, "a healed wound weighs more")
	var q: Dictionary = here[3]
	q.nat = [0, -60, 0, 80, 0]
	var w := Bonds.opinion(l, q)
	Bonds.mock(l, q)
	check(Bonds.opinion(l, q) < w - 20.0 and Bonds.grudge(q, "me", l.c.day) == 2, "the proud do not forget mockery: %s" % Bonds.LEVEL[Bonds.grudge(q, "me", l.c.day)])
	var h: Dictionary = here[4]
	h.nat = [60, 60, 0, -70, 0]
	h.loc = "deep_forest"
	Bonds.remember(l, h, "insult", "me", "test")
	check(Bonds.grudge(h, "me", l.c.day) <= 1, "the humble hold a slight at most")
	check(Bonds.grudge(h, "me", l.c.day + 400.0) == 0, "a slight fades after a year")
	Bonds.remember(l, q, "murder", "me", "You killed a brother.")
	check(Bonds.grudge(q, "me", l.c.day + 30000.0) == 3, "a blood feud does not fade")
	check(Bonds.make_peace(l, q).contains("blood") and Bonds.grudge(q, "me", l.c.day) == 3, "and it cannot be bought off")
	# rumours
	var f0 := Deeds.fame(l, l.c.location)
	check(f0.word != "unknown" or not (f0.best as Dictionary).is_empty(), "where it happened, people know (%s)" % f0.word)
	check(Deeds.fame(l, "wanbao_city").best.is_empty(), "far away nobody knows yet")
	months(l, 24)
	var known := WorldMap.LOCATIONS.keys().filter(func(loc): return not Deeds.fame(l, loc).best.is_empty())
	check(known.size() >= 4, "after two years your name has reached %d places" % known.size())
	var far: String = known.filter(func(x): return x != l.c.location)[0]
	var e: Dictionary = Deeds.fame(l, far).best
	print("   in %s: %s  (%s)" % [far, BondsText.rumour(l, e, far), " > ".join(Deeds.way(e, far))])
	print("   ", BondsText.known_as(l, far))
	check(Deeds.way(e, far).size() >= 2, "and the way it took can be read")
	# distortion and other people's feuds, over a long time
	var a := mk("Bai Yu")
	var seen_kinds := {}
	for i in 25:
		months(a, 12)
		for d in Deeds.all(a):
			seen_kinds[d.kind] = maxi(int(seen_kinds.get(d.kind, 0)), int(d.n))
	print("   in 25 years: %s, %d deeds in all, %d dead" % [str(seen_kinds.keys()), int(a.world.deed_n), int(a.world.souls.dead)])
	var hows := {}
	var kinds := {}
	for d in Deeds.all(a):
		kinds[d.kind] = int(kinds.get(d.kind, 0)) + 1
		for loc in d.known:
			hows[d.known[loc][0]] = int(hows.get(d.known[loc][0], 0)) + 1
	print("   deeds %s, told %s" % [str(kinds), str(hows)])
	check(hows.has("true") and hows.has("big") and hows.size() >= 3, "stories change on the way")
	check(seen_kinds.has("duel") and seen_kinds.has("insult"), "others have their own quarrels")
	var feuds := 0
	var friends := 0
	for s in Souls.living(a):
		for t in (s.get("ties", {}) as Dictionary).values():
			feuds += int(t in ["enemy", "rival"])
			friends += int(t in ["friend", "sworn"])
	check(friends >= 1, "friends %d, rivals and enemies %d" % [friends, feuds])
	check(Souls.living(a).size() >= 18, "the feuds do not empty the world (%d)" % Souls.living(a).size())
	for n in Souls.recap(a, 0.0).filter(func(x): return String(x[2]).contains("reason")).slice(0, 4):
		print("   ", n[2])
	var bad := []
	for loc in WorldMap.LOCATIONS:
		for d in Deeds.heard(a, loc):
			var t := BondsText.rumour(a, d, loc)
			if "%" in t or "somebody" in t:
				bad.append(t)
	check(bad.is_empty(), "every rumour is a whole sentence %s" % str(bad.slice(0, 3)))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
