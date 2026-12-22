extends SceneTree
## DESIGN/28 b: prices that move in the Qinghe towns. Run: godot --headless -s res://tests/test_prices.gd

var passes := 0
var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		passes += 1
	else:
		fails += 1
		print("FAIL ", what)

## How a reason stands beside a price: in brackets, never broken across lines.
func nb(t: String) -> String:
	return " (%s)" % t.replace(" ", "\u00a0")

func _initialize() -> void:
	_run.call_deferred()

func new_life(sd: int, nm := "Lin Mo") -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var c := Cultivator.create(nm, "male", "qinghe_city", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, sd, "test_prices")
	c.location = "qinghe_city"
	return l

func _run() -> void:
	GameSettings.load_once()
	_quiet()
	_causes()
	_sales()
	_years()
	_no_free_money()
	_news()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_prices.json"))
	print("PASS %d checks" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

## A day without anything going on.
func quiet(l: Life) -> Life:
	l.world.tide = {}
	l.world["raid"] = {}
	l.c.day = floorf(l.c.day / 360.0) * 360.0 + 300.0   # early winter: no harvest, no high water
	return l

func _quiet() -> void:
	var l := quiet(new_life(1))
	check(Prices.causes(l).is_empty() and Prices.board(l).is_empty(), "a quiet day: nothing moves, the board is empty")
	for s in Prices.STORES:
		for id in WorldMap.MARKETS[s].stock + WorldMap.MARKETS[s].gear:
			check(Prices.mult(l, id, s) == 1.0 and Prices.tag(l, id, s) == "", "%s at %s costs what it always costs" % [id, s])
	check(l.price("foundation_pill", "qinghe") == roundi(300 * l.charm_mult()), "a Foundation Pill is 300")

func _causes() -> void:
	var l := quiet(new_life(2))
	var heal := l.price("healing_pill", "qinghe")
	var pelt := l.material_value("Spirit Wolf Pelt", 5, "qinghe")
	var blade := l.gear_price("weapon_mortal", "qinghe")
	var far := l.price("healing_pill", "cloudmist")
	l.world["raid"] = {"stage": "active", "end": l.c.day + 50.0}
	check(l.price("healing_pill", "qinghe") == roundi(60 * 1.4 * l.charm_mult()) and heal < l.price("healing_pill", "qinghe"), "a raid: healing pills +40%")
	check(l.material_value("Spirit Wolf Pelt", 5, "qinghe") < pelt, "a raid: pelts bring less")
	check(Prices.tag(l, "healing_pill", "qinghe") == nb("▲ the raids") and Prices.tag(l, "Spirit Wolf Pelt", "qinghe", true) == nb("▼ the raids"), "an arrow and a reason")
	check(l.price("healing_pill", "cloudmist") == far and Prices.tag(l, "healing_pill", "cloudmist") == "", "other regions keep their prices")
	check(l.price("foundation_pill", "qinghe") == roundi(300 * l.charm_mult()) and l.gear_price("weapon_mortal", "qinghe") == blade, "a raid does not touch Foundation Pills and blades")
	l.world.raid = {"stage": "", "end": l.c.day - 30.0}
	check(is_equal_approx(Prices.mult(l, "healing_pill", "qinghe"), 1.2) and String(Prices.board(l)[0][0]).contains("Falling back"), "30 days after a raid: half of it is left")
	l.world.raid.end = l.c.day - 60.0
	check(Prices.causes(l).is_empty(), "60 days after a raid: back to normal")
	l.world.tide = {"stage": "active", "end": l.c.day + 50.0}
	check(l.gear_price("weapon_mortal", "qinghe") == roundi(60 * 1.35 * l.charm_mult()), "a tide: weapons +35%")
	check(l.gear_price("robe_mortal", "qinghe") == roundi(50 * 1.2 * l.charm_mult()), "a tide: armour +20%")
	check(is_equal_approx(Prices.mult(l, "Iron Tusk", "qinghe"), 0.7), "a tide: beast materials −30%")
	check(l.gear_value("weapon_mortal", "qinghe") > roundi(24 * l.charm_mult(true)), "a tide: a spare blade sells better too")
	l.world.raid = {"stage": "active", "end": l.c.day + 50.0}
	check(is_equal_approx(Prices.mult(l, "Spirit Wolf Pelt", "qinghe"), 0.6), "never further than 40%")
	for k in Prices.RULES:
		check(Prices.WHY.has(k) and Prices.TALK.has(k), k + " has a reason and a trader's words")
		for r in Prices.RULES[k]:
			for id in r[1]:
				var here: Array = WorldMap.MARKETS.qinghe.stock + WorldMap.MARKETS.qinghe.gear.map(func(g): return Gear.ITEMS[g].slot) + Cultivation.MATERIAL_PRICES.keys() + ["material", "tal_meteor"]
				check(id in here and absf(r[2]) <= Prices.LIMIT, "%s: %s is something the city trades" % [k, id])

func _sales() -> void:
	var l := quiet(new_life(3))
	var each := 8.0 * l.charm_mult(true)
	check(l.material_value("Iron Tusk", 5, "qinghe") == roundi(5 * each), "five pieces at the full price")
	check(l.material_value("Iron Tusk", 7, "qinghe") == roundi(each * (5 + 0.96 + 0.92)), "4% less for each piece above five")
	l.c.materials["Iron Tusk"] = 40
	var st := l.c.spirit_stones
	var a := l.sell_material("Iron Tusk", 20, "qinghe")
	check(l.c.spirit_stones == st + a and int(l.c.materials["Iron Tusk"]) == 20, "twenty sold")
	check(is_equal_approx(Prices.cut(Prices.sold(l, "Iron Tusk", "qinghe")), 0.4) and Prices.tag(l, "Iron Tusk", "qinghe", true) == nb("▼ you sold a lot"), "then the store has enough: −40%, and says why")
	check(Prices.tag(l, "Venom Sac", "qinghe", true) == "" and l.material_value("Iron Tusk", 5, "willow") == roundi(5 * each * 0.9), "only this material, only in this store")
	check(String(Prices.board(l)[-1][1][0]).begins_with("Iron Tusk ▼ 40%"), "the board shows it")
	var l2 := Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_prices")
	check(l2.material_value("Iron Tusk", 5, "qinghe") == l.material_value("Iron Tusk", 5, "qinghe"), "a save remembers what you sold")
	l.c.day += 30.0
	check(is_equal_approx(Prices.sold(l, "Iron Tusk", "qinghe"), 10.0), "after 30 days half of it is forgotten")
	l.c.day += 30.0
	check(l.material_value("Iron Tusk", 5, "qinghe") == roundi(5 * each), "after 60 days the price is back")
	var b := quiet(new_life(3))
	b.c.materials["Iron Tusk"] = 20
	var parts := 0
	for i in 4:
		parts += b.sell_material("Iron Tusk", 5, "qinghe")
	check(absi(parts - a) <= 2, "selling in small lots brings the same (%d, %d)" % [parts, a])

func _years() -> void:
	var good := 0
	var bad := 0
	var floods := 0
	for i in 40:
		var l := new_life(i, "Lin %d" % i)
		var s := l.rng.state
		for y in 100:
			var h := Prices.harvest(l, y)
			good += int(h == "harvest_good")
			bad += int(h == "harvest_bad")
			var f := Prices.flood_day(l, y)
			floods += int(f >= 0.0)
			check(f < 0.0 or (f >= 30.0 and f + Prices.FLOOD_DAYS <= 90.0), "high water stays in spring")
		check(l.rng.state == s, "no dice of the life are used")
		var row := 0
		var longest := 0
		for y in 100:
			row = row + 1 if y > 0 and Prices.harvest(l, y) == Prices.harvest(l, y - 1) else 0
			longest = maxi(longest, row)
		check(longest < 14, "harvests change from year to year (%d the same in a row)" % (longest + 1))
	check(absi(good - 1200) < 150 and absi(bad - 1000) < 150 and absi(floods - 1200) < 150, "of 4,000 years: %d good harvests, %d poor ones, %d floods" % [good, bad, floods])

## Buying and selling the same thing on one day never pays, wherever you go and however charming you are.
func _no_free_money() -> void:
	var l := new_life(5)
	var worst := 99.0
	for charm in [5.0, 15.0, 60.0, 200.0]:
		l.c.attrs.charm = charm
		for d in range(0, 360 * 12, 11):
			l.c.day = float(d)
			l.world["raid"] = {"stage": "active"} if d % 5 == 0 else ({"stage": "", "end": d - 20.0} if d % 5 == 1 else {})
			l.world.tide = {"stage": "active"} if d % 7 == 0 else {}
			var buy := {}
			var sell := {}
			for s in WorldMap.MARKETS:
				for m in CombatWorld.COMMON_MATS:
					buy[m] = minf(buy.get(m, 9999), l.material_price(m, s))
				for m in CombatWorld.COMMON_MATS:
					sell[m] = maxf(sell.get(m, 0), l.material_value(m, 1, s))
				for g in WorldMap.MARKETS[s].gear:
					buy[g] = minf(buy.get(g, 9999), l.gear_price(g, s))
				if s != "peddler":
					for g in WorldMap.MARKETS.qinghe.gear:
						sell[g] = maxf(sell.get(g, 0), l.gear_value(g, s))
			for k in sell:
				worst = minf(worst, float(buy[k]) - float(sell[k]))
	check(worst > 0.0, "the cheapest shop always asks more than the best buyer pays (smallest gap %d)" % worst)

func _news() -> void:
	var l := quiet(new_life(6))
	check(Prices.tips(l).is_empty(), "nothing coming, nothing to hear")
	l.world.tide = {"stage": "rumour", "start": l.c.day + 40.0}
	var tip: Array = Prices.tips(l)
	check(tip.size() == 1 and l.tavern_rumours()[0] == tip[0], "the tavern tells you first what will cost more")
	check(not tip[0] in l.tavern_rumours(3), "and only once")
	l.c.location = "wanbao_city"
	l.world.rumours.clear()
	check(not tip[0] in l.tavern_rumours(3), "Wanbao does not care")
	l.c.location = "qinghe_city"
	l.world.tide = {}
	var heard := {}
	for y in 60:
		for d in range(0, 360, 10):
			l.c.day = y * 360.0 + d
			var now := Prices.causes(l)
			for t in Prices.tips(l):
				heard["high" if String(t).contains("snow") else ("good" if String(t).contains("shoulder") else "poor")] = true
			if now.has("flood") and d >= 30:
				var before := l.c.day
				l.c.day = before - 30.0
				check(Prices.causes(l).has("flood") or not Prices.tips(l).is_empty(), "a flood was in the talk a month before")
				l.c.day = before
	check(heard.size() == 3, "in 60 years you can hear of high water, good and poor harvests")
	l = quiet(l)
	check(Prices.talk(l, "smith") == "", "on a quiet day traders talk about their work")
	l.world.tide = {"stage": "active"}
	check(Prices.talk(l, "smith") == Prices.TALK.tide and Prices.talk(l, "scholar") == "", "traders talk about prices, scholars do not")
	for r in Prices.TRADERS:
		check(Town.ROLES.has(r), r + " is somebody's work")
