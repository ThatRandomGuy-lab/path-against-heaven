extends SceneTree
## DESIGN/41 §5, §2 (L7): the two companions are in the world with a fixed face and nature, do not die by chance, are courted by
## nobody, and their scenes come one after the other; Ye Wuhen never before you are 18. The great days of the regions.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(g: String, age: float) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 41
	var c := Cultivator.create("Hero", g, "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_companions"
	c.birth_day = c.day - age * Cultivation.DAYS_PER_YEAR
	c.location = "wanbao_city"
	c.realm = 2
	Souls.state(l)
	Companions.ensure(l)
	return l

func _initialize() -> void:
	var l := mk("male", 25.0)
	var hua := Companions.get_one(l, "hua")
	var ye := Companions.get_one(l, "ye")
	check(hua.name == "Hua Yeying" and floori(Souls.age(hua, l.c.day)) == 31 and ye.name == "Ye Wuhen" and floori(Souls.age(ye, l.c.day)) == 35, "both are in the world, 31 and 35 years old")
	check(Souls.shown(hua).begins_with("Foundation") and int(hua.realm) == 3, "she hides her core: %s" % Souls.shown(hua))
	check(Love.open(l, hua) and not Love.open(l, ye) and Love.open(mk("female", 25.0), Companions.get_one(mk("female", 25.0), "ye")), "the rules of love are the same for them")
	var y := mk("female", 16.0)
	check(not Love.open(y, Companions.get_one(y, "ye")) and (Companions.next_scene(y).is_empty() or Companions.next_scene(y)[0].begins_with("hua")), "nobody sends an assassin after a child, and nobody courts one")
	check(Companions.next_scene(l)[0] == "hua_1", "the first scene waits in Wanbao")
	var order := []
	var t := 0
	while t < 600 and not (Companions.done(l, "hua") and Companions.done(l, "ye")):
		t += 1
		l.c.day += 30.0
		Souls.month(l)
		if hua.has("died") or ye.has("died"):
			break
		l.c.location = "wanbao_city"
		for p in [hua, ye]:
			p.loc = "wanbao_city"
			if Bonds.opinion(l, p) < 60.0:
				Bonds.remember(l, p, "favour", "me", "x")
		var n := Companions.next_scene(l)
		if not n.is_empty():
			order.append(n[0])
			Companions.played(l, n[0])
	check(order.filter(func(e): return e.begins_with("hua")) == range(1, 11).map(func(i): return "hua_%d" % i) and order.filter(func(e): return e.begins_with("ye")) == range(1, 11).map(func(i): return "ye_%d" % i), "twenty scenes in order after %.1f years" % (t / 12.0))
	check(not hua.has("died") and not ye.has("died"), "they are alive")
	for i in 60 * 12:
		l.c.day += 30.0
		Souls.month(l)
	check(not hua.has("died") and (hua.get("love", {}) as Dictionary).keys().all(func(x): return x == "me") and (ye.get("heart", {}) as Dictionary).keys().all(func(x): return x == "me"), "after sixty years: no death by chance, and nobody else in their hearts")
	var again := Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict(), "", false)), "test_companions")
	check(Companions.done(again, "hua") and Companions.get_one(again, "hua").name == "Hua Yeying", "saved")
	# great days
	for id in GreatDays.LIST:
		var d: Dictionary = GreatDays.LIST[id]
		l.c.location = d.places[0]
		l.c.day = floorf(l.c.day / 360.0) * 360.0 + 360.0 + int(d.month) * 30.0 + 3.0
		check(GreatDays.here(l) == id, "%s is held at %s" % [d.name, d.places[0]])
		l.world["days"] = {id: [GreatDays.year_of(l.c.day)]}
		check(GreatDays.here(l) == "", "once a year")
		l.c.day += 40.0
		check(GreatDays.here(l) == "", "and only in its month")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
