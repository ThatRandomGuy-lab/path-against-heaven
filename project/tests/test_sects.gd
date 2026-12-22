extends SceneTree
## DESIGN/37 (L4d): sects live from their treasury, heads change, factions quarrel, contests are fought with and without you,
## geniuses appear for the strong, and after 100 years nobody owns the world.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(i: int) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 100 + i
	var c := Cultivator.create("Hero %d" % i, "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_sects"
	l.rng.seed = 100 + i
	c.birth_day = c.day - 20.0 * Cultivation.DAYS_PER_YEAR
	c.sect = "Qingxu Sect"
	c.rank = "outer"
	c.realm = 1
	c.layer = 9
	c.location = "qingxu_sect"
	Souls.state(l)
	return l

func _initialize() -> void:
	var heads := 0
	var moods := {}
	var share := 0.0
	var wins := {}
	for i in 3:
		var l := mk(i)
		var seen := {}
		for m in 100 * 12:
			l.c.day += 30.0
			Souls.month(l)
			if m % 12 == 0:
				for x in Sects.BASE:
					moods[Sects.mood(l, x)] = int(moods.get(Sects.mood(l, x), 0)) + 1
				seen[Sects.state(l)["Qingxu Sect"].head] = true
				var d := Contest.data(l)
				if not d.is_empty() and d.done and d.has("winner"):
					wins[d.kind] = int(wins.get(d.kind, 0)) + 1
		heads += seen.size()
		var top := ""
		for x in Sects.BASE:
			if top == "" or Sects.strength(l, x) > Sects.strength(l, top):
				top = x
		share = maxf(share, Sects.strength(l, top) / Sects.BASE.keys().reduce(func(a, x): return a + Sects.strength(l, x), 0.0))
		print("   200 years, world %d: %s · %d people · heads of Qingxu: %d" % [i, ", ".join(Sects.BASE.keys().map(func(x): return "%s %d people, %d stones, name %d, strength %d" % [x.get_slice(" ", 0), Sects.members(l, x).size(), Sects.state(l)[x].stones, Sects.state(l)[x].name, Sects.strength(l, x)])), Souls.living(l).size(), seen.size()])
		check(Sects.BASE.keys().all(func(x): return Sects.members(l, x).size() >= 20), "world %d: no sect is empty" % i)
	check(heads >= 4, "the seat of the Sect Master changes hands (%d heads in 300 years)" % heads)
	check(moods.size() == 3, "there are rich, steady and poor years (%s)" % str(moods))
	check(share < 0.6, "no sect holds more than %d%% of all power" % roundi(share * 100.0))
	check(wins.has("grand") and wins.has("genius"), "contests are held (%s)" % str(wins))
	# you in the ring
	var l := mk(9)
	l.c.realm = 2
	while Contest.data(l).is_empty() or Contest.data(l).done:
		l.c.day += 30.0
		Souls.month(l)
	var d := Contest.data(l)
	check(d.kind == "grand" and Contest.blocked(l) == "", "the Grand Competition of your sect is open")
	Contest.enter(l)
	var rounds := 0
	while not d.done and rounds < 9:
		rounds += 1
		check(String(d.foe) != "", "round %d: %s stands before you" % [rounds, Bonds.name_of(l, d.foe)])
		l.world["soul_foe"] = d.foe
		var st := l.c.spirit_stones
		l.apply_fight({"fight": "event:soul_spar", "result": "victory", "kills": {"rogue": 1}, "hp_frac": 0.8})
	check(d.done and d.winner == "me" and int(l.c.items.get("foundation_pill", 0)) + int(l.c.items.get("tempering_pill", 0)) >= 1, "you have won in %d rounds, and there is a prize" % rounds)
	check(Deeds.fame(l, "qingxu_sect").word != "unknown", "and people speak of it: %s" % Deeds.fame(l, "qingxu_sect").word)
	# the strong get a rival
	var g := mk(12)
	g.c.realm = 3
	var star := 0
	for m in 10 * 12:
		g.c.day += 30.0
		Souls.month(g)
		star = maxi(star, Souls.living(g).filter(func(p): return p.get("star", false)).size())
	check(star >= 1, "Heaven sends the strong a rival of the same age")
	var rk := Sects.geniuses(g)
	check(rk.size() >= 8 and rk.any(func(x): return x.me) and range(1, 8).all(func(i): return rk[i - 1].power >= rk[i].power), "the ranking of the geniuses: you are number %d" % rk.filter(func(x): return x.me)[0].place)
	check(Souls.living(g).filter(func(p): return p.get("star", false)).all(func(p): return Souls.age(p, g.c.day) >= 18.0), "every genius is an adult")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
