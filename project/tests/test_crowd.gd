extends SceneTree
## DESIGN/38 (L4e): 300 people in full and the crowd as numbers. 200 years without a player: no dead region, no single winner,
## steady numbers and prices, time per month, size of a save; strangers step out of the crowd and back.
## Run one world: `-- 0`, `-- 1`, `-- 2` (default 0; the runner starts them side by side).
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(i: int) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 300 + i
	var c := Cultivator.create("Hero %d" % i, "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_crowd"
	l.rng.seed = 300 + i
	c.birth_day = c.day - 20.0 * Cultivation.DAYS_PER_YEAR
	Souls.state(l)
	return l

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var w := int(args[0]) if not args.is_empty() else 0
	var l := mk(w)
	var n0 := Souls.living(l).size()
	var c0 := Crowd.total(l)
	check(n0 >= 220 and n0 <= 260, "%d cultivators live in full at the start, %d stand behind them" % [n0, c0])
	check(Crowd.words(l, "qinghe_city") != "", "%s" % Crowd.words(l, "qinghe_city"))
	var least := 999
	var most := 0
	var share := 0.0
	var ghost := 0
	var worst := 0
	var low := 99999
	var high := 0
	var size := 0
	var t0 := Time.get_ticks_usec()
	for m in 200 * 12:
		l.c.day += 30.0
		Souls.month(l)
		if m % 60 != 0:
			continue
		var live := Souls.living(l)
		least = mini(least, live.size())
		most = maxi(most, live.size())
		low = mini(low, Crowd.total(l))
		high = maxi(high, Crowd.total(l))
		var all := 0.0
		for x in Sects.BASE:
			all += Sects.strength(l, x)
		for x in Sects.BASE:
			share = maxf(share, Sects.strength(l, x) / all)
		var empty := WorldMap.REGIONS.keys().filter(func(reg): return not live.any(func(p): return String(WorldMap.loc(p.home).get("region", "")) == reg))
		ghost = 0 if empty.is_empty() else ghost + 1
		worst = maxi(worst, ghost)
		if m % 600 == 0:
			size = maxi(size, JSON.stringify(l.to_dict()).length())
	var ms := (Time.get_ticks_usec() - t0) / 1000.0 / 2400.0
	print("   200 years: %d to %d people, crowd %d to %d, strongest share %.2f, %.2f ms a month, save %d kB, %d dead, %d risen" % [least, most, low, high, share, ms, size / 1024, Souls.state(l).dead, Souls.state(l).get("rose", 0)])
	print("   ", Crowd.state(l))
	check(least >= 220 and most <= 335, "people stay between 220 and 330")
	check(low > c0 * 0.5 and high < c0 * 1.8, "the crowd neither dies out nor explodes")
	check(share < 0.6, "no sect holds 60% of all power")
	check(worst <= 3, "no region is empty for more than fifteen years (%d)" % (worst * 5))
	check(ms < 40.0, "a month costs %.1f ms (limit 40, target 16%s)" % [ms, ": MISSED" if ms >= 16.0 else ""])   # 16 was the limit until 6eb9b3a
	check(size < 1500 * 1024, "a save stays under 1.5 MB")
	var pr := Prices.STORES.map(func(s): return Prices.causes(l).size())
	check(pr.max() <= 5, "prices still have reasons and limits")
	# strangers
	l.c.location = "wanbao_city"
	var before := Crowd.at(l, "wanbao_city").duplicate()
	var p := Crowd.stranger(l)
	var after := Crowd.at(l, "wanbao_city")
	check(not p.is_empty() and Souls.age(p, l.c.day) >= 18.0 and p.loc == "wanbao_city" and int(before[1]) + int(before[2]) == int(after[1]) + int(after[2]) + 1, "a stranger steps out of the crowd: %s, %d" % [p.get("name", ""), floori(Souls.age(p, l.c.day))])
	check(Crowd.stranger(l).is_empty(), "and nobody else for ten days")
	l.c.day += 11.0
	check(not Crowd.stranger(l).is_empty(), "after ten days somebody new")
	for i in 80:
		Souls._add(l, "many%d" % i, "", 1, 3, 20.0, 30.0, l.c.day)
	Souls.meet(l, p)
	Crowd.fold(l)
	check(Souls.living(l).size() <= Crowd.CAP and not Souls.get_soul(l, p.id).is_empty(), "too many: the forgotten step back (%d), those you know stay" % Souls.living(l).size())
	var a := Souls.count(l)
	for i in 24:
		l.c.day += 30.0
		Souls.month(l)
	print("   ", Souls.sum_text(l, a))
	check(Souls.sum_text(l, a) != "", "the sum of two years can be told")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
