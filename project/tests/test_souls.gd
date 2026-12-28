extends SceneTree
## DESIGN/34 (L4a): the world lives on its own. 100 years without a player, twice, to see that it is the same story; nobody
## under age appears; no sect empties; people rise, fail, grow old and die; the recap is short and sorted.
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
	return l

func run(l: Life, years: int) -> Dictionary:
	var ms := 0
	var least := 999
	var young := 0
	for i in years * 12:
		l.c.day += 30.0
		var t := Time.get_ticks_usec()
		Souls.month(l)
		ms += Time.get_ticks_usec() - t
		if i % 12 == 5:
			for s in Souls.SECTS:
				least = mini(least, Souls.living(l).filter(func(p): return p.sect == s).size())
			for p in Souls.living(l):
				young += int(Souls.age(p, l.c.day) < 18.0)
	return {"ms": ms / 1000.0 / (years * 12), "least": least, "young": young}

func _initialize() -> void:
	for i in 2:   # two worlds, to see that the first one is no accident
		var w := mk("World %d" % i)
		var o := run(w, 100)
		var rs := [0, 0, 0, 0, 0]
		var gs := {}
		for p in Souls.living(w):
			rs[int(p.realm)] += 1
			gs[p.goal.id] = int(gs.get(p.goal.id, 0)) + 1
		print("   world %d: %s alive, %d dead, smallest sect %d, %s" % [i, str(rs), int(w.world.souls.dead), o.least, str(gs)])
	var l := mk()
	var s := Souls.state(l)
	check(Souls.living(l).size() >= 220 and Souls.living(l).size() <= 260, "%d cultivators live at the start" % Souls.living(l).size())
	var names := Souls.living(l).map(func(p): return p.name)
	check(names.size() == names.reduce(func(a, x): a[x] = 1; return a, {}).size(), "no two have the same name")
	var out := run(l, 100)
	var live := Souls.living(l)
	var realms := [0, 0, 0, 0, 0]
	for p in live:
		realms[int(p.realm)] += 1
	var news: Array = s.news
	print("after 100 years: %d alive %s, %d dead, %.2f ms a month, smallest sect %d" % [live.size(), str(realms), int(s.dead), out.ms, out.least])
	check(live.size() >= 215 and live.size() <= 330, "the world neither empties nor overflows (%d)" % live.size())
	check(out.least >= 20, "no sect dies out (%d)" % out.least)
	check(int(s.dead) >= 60, "people die (%d)" % int(s.dead))
	check(realms[1] >= 50 and realms[2] >= 20 and realms[3] >= 4, "people of every realm: %s" % str(realms))
	check(realms[4] <= 12, "Nascent Soul stays rare (%d)" % realms[4])
	check(out.young == 0, "nobody under 18 among them")
	# target 25 ms; the same code took 23 to 33 ms on one PC in December 2026. 40 is the limit of test_crowd too.
	check(out.ms < 40.0, "a month costs %.2f ms (limit 40, target 25%s)" % [out.ms, ": MISSED" if out.ms >= 25.0 else ""])
	check(live.all(func(p): return Souls.age(p, l.c.day) < Souls.lifespan(p) + 0.2), "nobody is older than the lifespan")
	var goals := {}
	for p in live:
		goals[p.goal.id] = true
	for p in Souls.living(l):
		for w in Souls.wishes(l, p, l.c.day):
			if String(w[2]) == "":
				goals["?"] = true
	check(goals.size() >= 3 and not goals.has("?"), "they want different things (%s)" % ", ".join(goals.keys()))
	# the same life tells the same story, also after saving
	var a := mk()
	var b := mk()
	run(a, 12)
	run(b, 5)
	b = Life.from_dict(JSON.parse_string(JSON.stringify(b.to_dict(), "", false)), "test_souls")
	for i in 7 * 12:
		b.c.day += 30.0
		Souls.month(b)
	var sa: Array = Souls.living(a).map(func(p): return "%s %d.%d %s" % [p.name, int(p.realm), int(p.layer), p.loc])
	var sb: Array = Souls.living(b).map(func(p): return "%s %d.%d %s" % [p.name, int(p.realm), int(p.layer), p.loc])
	check(str(sa) == str(sb), "the same story after saving and loading")
	check(str(sa) != str(Souls.living(mk("Bai Yu")).map(func(p): return p.name)), "another life has other people")
	# recap
	var rc := Souls.recap(a, a.c.day - 3600.0)
	check(rc.size() >= 5 and range(1, rc.size()).all(func(i): return float(rc[i - 1][1]) >= float(rc[i][1])), "ten years give %d things worth telling, the weightiest first" % rc.size())
	for n in rc.slice(0, 8):
		print("   ", n[1], "  ", n[2])
	check(not rc.any(func(n): return "%" in String(n[2])), "no open places in the texts")
	# talk
	var bad := []
	for p in Souls.living(a):
		for ln in Souls.meet(a, p) + SoulsText.life(p, a.c.day):
			if "%" in String(ln) or String(ln).strip_edges() == "":
				bad.append(ln)
		if not Mood.KEYS.has(SoulsText.face(a, p)):
			bad.append(p.name)
	check(bad.is_empty(), "everybody can be spoken to %s" % str(bad))
	var longest: Dictionary = Souls.living(a).reduce(func(x, y): return x if x.bio.size() >= y.bio.size() else y)
	print("   ", longest.name, ": ", " ".join(SoulsText.life(longest, a.c.day)))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
