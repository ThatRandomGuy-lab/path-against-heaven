extends SceneTree
## DESIGN/39 (L5): the three games, quality, halos, named pieces, recipes, herbs, craftsmen, goods and prices, needs, and a
## first look at what a craft earns.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(i: int) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 500 + i
	var c := Cultivator.create("Hero %d" % i, "female", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_craft"
	l.rng.seed = 500 + i
	c.birth_day = c.day - 24.0 * Cultivation.DAYS_PER_YEAR
	c.flags["recruit_done"] = true
	c.spirit_stones = 5000
	c.location = "qinghe_city"
	Souls.state(l)
	return l

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	# data
	var bad := []
	for id in Craft.RECIPES:
		var r: Dictionary = Craft.RECIPES[id]
		for m in r.mats:
			if not Craft.MATS.has(m) and not Cultivation.MATERIAL_PRICES.has(m):
				bad.append("%s: %s" % [id, m])
			if Ui.item_icon(m) == null:
				bad.append("no icon: " + m)
		if Ui.item_icon(id) == null or Craft.out_name(id) == "":
			bad.append("no icon or name: " + id)
		for w in (r.from as Dictionary).get("store", {}):
			if not WorldMap.LOCATIONS.has(w):
				bad.append(w)
	for loc in Nature.FIELDS:
		for m in Nature.FIELDS[loc]:
			if not WorldMap.LOCATIONS.has(loc) or not Craft.MATS.has(m):
				bad.append("%s %s" % [loc, m])
	check(bad.is_empty(), "%d recipes with materials, icons and places %s" % [Craft.RECIPES.size(), str(bad)])
	# the games: steady hands do well, clumsy ones badly, hard recipes are harder
	for x in Craft.CRAFTS:
		var good := 0.0
		var poor := 0.0
		var hard := 0.0
		for i in 8:
			good += CraftGame.bot(x, 0.0, i, 0.9) / 8.0
			poor += CraftGame.bot(x, 0.0, i, 0.1) / 8.0
			hard += CraftGame.bot(x, 2.0, i, 0.6) / 8.0
		var easy := 0.0
		for i in 8:
			easy += CraftGame.bot(x, -3.0, i, 0.6) / 8.0
		print("   %s: steady %.2f, clumsy %.2f, easy %.2f, hard %.2f" % [x, good, poor, easy, hard])
		check(good > 0.78 and poor < good - 0.2 and easy >= hard, "%s: skill of the hand counts" % x)
	# lesson, first pills
	var l := mk(1)
	check(Craft.lesson_block(l, "alchemy") == "" and not Craft.knows_craft(l.c, "alchemy"), "a master in Qinghe teaches the first lesson")
	check(Craft.lesson(l, "alchemy") != "" and Craft.known(l.c, "alchemy").size() == 2 and l.c.spirit_stones == 4940, "60 stones: two recipes")
	check(Craft.blocked(l, "pill_vitality") == "materials are missing", "without herbs there is no pill")
	l.c.materials["Spirit Grass"] = 300
	l.c.materials["Moondew Flower"] = 100
	var qs := [0, 0, 0, 0, 0]
	for i in 60:
		var o := Craft.make(l, "pill_vitality", -1.0)
		qs[int(o.q)] += 1
	print("   60 times by hand: ", qs, " · ", Craft.grade_name("alchemy", Craft.level(l.c, "alchemy")))
	check(qs[2] + qs[3] > 45 and qs[4] < 12, "easy work for trained hands: good and fine, seldom excellent")
	var l0 := mk(7)
	Craft.lesson(l0, "alchemy")
	Craft.learn(l0, "healing_pill", "test")
	l0.c.materials.merge({"Blood Ginseng": 200, "Moondew Flower": 100, "Frost Lotus": 100}, true)
	var q0 := [0, 0, 0, 0, 0]
	for i in 12:
		q0[int(Craft.make(l0, "healing_pill", -1.0).q)] += 1
	print("   a beginner and a recipe two grades above: ", q0)
	check(q0[0] >= 1 and q0[0] + q0[1] >= 5 and q0[4] == 0, "a hard recipe costs a beginner many herbs")
	check(Craft.level(l.c, "alchemy") >= 4, "the skill grows")
	var have := int(l.c.combat_items.pill_vitality)
	for i in 6:
		Craft.make(l, "pill_vitality", 1.0)
	check(Craft.fine(l.c, "pill_vitality") > 0 and int(l.c.combat_items.pill_vitality) >= have + 20, "good play brings pills with a halo")
	l.c.items["qi_gathering"] = 2
	Craft.data(l.c).fine["qi_gathering"] = 1
	l.c.base = 0.0
	l.use_item("qi_gathering")
	var b1 := l.c.base
	l.c.base = 0.0
	l.use_item("qi_gathering")
	check(b1 > l.c.base * 1.3 and Craft.fine(l.c, "qi_gathering") == 0, "a halo works half as strong again (%d against %d)" % [b1, l.c.base])
	# forging and names
	Craft.lesson(l, "forging")
	l.c.materials.merge({"Black Iron": 400, "Coarse Beast Hide": 400, "Red Copper": 100, "Iron Tusk": 100}, true)
	var uid := ""
	for i in 30:
		var o2 := Craft.make(l, "weapon_mortal", 1.0)
		if int(o2.q) == 4:
			uid = o2.uid
			break
	check(uid != "" and Gear.item(uid).q == 4 and float(Gear.item(uid).stats.power) > float(Gear.ITEMS.weapon_mortal.stats.power) * 1.4, "an excellent blade: %s" % Gear.item_name(uid))
	Craft.give_name(l, uid, "Autumn Oath")
	check(Gear.item_name(uid) == "Autumn Oath" and l.equip(uid) and is_equal_approx(float(Gear.totals(l.c.equipped).power), 0.075), "it has a name, can be worn and gives its bonus")
	Craft.after_fight(l)
	check(Craft.story_of(l, uid).contains("1 fight"), Craft.story_of(l, uid))
	var again := Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_craft")
	check(Gear.item_name(uid) == "Autumn Oath" and Craft.level(again.c, "alchemy") == Craft.level(l.c, "alchemy") and Craft.known(again.c).size() == Craft.known(l.c).size(), "all of it is saved")
	check(l.gear_value(uid, "qinghe") > l.gear_value("weapon_mortal", "qinghe") * 2, "and it is worth more")
	# recipes
	var sc := Craft.scrolls(l)
	check(sc.size() >= 5 and Craft.buy_scroll(l, "healing_pill") and Craft.data(l.c).known.has("healing_pill"), "%d recipe scrolls are for sale in Qinghe City" % sc.size())
	Craft.learn(l, "core_pill", "test")
	Craft.data(l.c).xp["alchemy"] = 0.0
	check(Craft.blocked(l, "core_pill").begins_with("too hard"), "the Core-Condensing Pill is too hard for a beginner")
	var l2 := mk(2)
	Craft.lesson(l2, "alchemy")
	check(Craft.from_realm(l2, "fallen_abode").size() == 1 and Craft.data(l2.c).known.has("core_pill") and Craft.from_realm(l2, "fallen_abode").is_empty(), "the abode gives its recipe once")
	# nature
	l2.c.location = "forest_edge"
	var f0 := Nature.fullness(l2, "forest_edge")
	var got := {}
	for i in 12:
		var g := Nature.search(l2)
		for m in g.found:
			got[m] = int(got.get(m, 0)) + int(g.found[m])
	var f1 := Nature.fullness(l2, "forest_edge")
	check(got.size() >= 2 and f1 < f0 - 0.3, "24 days of searching: %s; the place is now %s" % [str(got), Nature.words(l2, "forest_edge")])
	for i in 14:
		l2.pass_time(30.0)
	check(Nature.fullness(l2, "forest_edge") > f1 + 0.25, "after a year it has grown again (%s)" % Nature.words(l2, "forest_edge"))
	for i in 10:
		Nature.hunted(l2, "baishou")
	check(Nature.herd(l2, "baishou") < 0.4 and Nature.herd_words(l2, "baishou") != "", "a ground can be hunted empty: %s" % Nature.herd_words(l2, "baishou"))
	# craftsmen
	var by := {}
	for p in Souls.living(l2):
		by[Craft.craft_of(p)] = int(by.get(Craft.craft_of(p), 0)) + 1
	print("   crafts of the people: ", by)
	check(int(by.get("alchemy", 0)) >= 15 and int(by.get("forging", 0)) >= 12 and int(by.get("talisman", 0)) >= 10, "about a third of the people have a craft")
	var t: Dictionary = {}
	for p in Souls.living(l2):
		if Craft.craft_of(p) == "alchemy" and Craft.can_teach(l2, p) != "":
			t = p
			break
	var rid := Craft.can_teach(l2, t)
	check(not t.is_empty() and Craft.ask(l2, t, rid).contains(t.name) and Craft.data(l2.c).known.has(rid), "%s teaches: %s" % [t.get("name", ""), Craft.out_name(rid)])
	var tried := 0
	var caught := 0
	for p in Souls.living(l2):
		var r2 := Craft.can_teach(l2, p)
		if r2 != "" and tried < 12:
			tried += 1
			Craft.steal(l2, p, r2)
			if Bonds.opinion(l2, p) < -5.0:
				caught += 1
	check(tried > 3 and caught > 0 and caught < tried, "stealing works sometimes (%d of %d were noticed)" % [caught, tried])
	# needs
	var w: Dictionary = Souls.living(l2)[5]
	w.inj = 90.0
	w.stones = 200
	l2.c.items["healing_pill"] = 1
	var st := l2.c.spirit_stones
	check(Craft.need_of(l2, w).id == "healing_pill" and Craft.sell_to(l2, w) != "" and float(w.inj) == 0.0 and l2.c.spirit_stones == st + 54 and Bonds.opinion(l2, w) > 0.0, "a wounded person buys a pill and remembers it")
	# goods over the years
	var seen := {}
	for i in 30 * 12:
		l2.c.day += 30.0
		Souls.month(l2)
		for k in ["pills", "arms", "charms"]:
			var x := Goods.shift(l2, "qinghe", k)
			if x != 0.0:
				seen[("few " if x > 0.0 else "many ") + k] = int(seen.get(("few " if x > 0.0 else "many ") + k, 0)) + 1
				if not seen.has("why " + k):
					seen["why " + k] = Goods.why(l2, "qinghe", k)
	print("   30 years of goods in Qinghe: ", seen)
	check(seen.size() >= 3, "prices move because of the craftsmen")
	check(["pills", "arms", "charms"].all(func(k): return int(seen.get("few " + k, 0)) + int(seen.get("many " + k, 0)) < 300), "but not all the time")
	# what a craft earns: an alchemist of the third grade, bought herbs, sold pills, half a year
	var e := mk(4)
	e.c.contribution = 0
	Craft.lesson(e, "alchemy")
	Craft.data(e.c).xp["alchemy"] = 200.0
	Craft.learn(e, "healing_pill", "test")
	Craft.learn(e, "qi_gathering", "test")
	var s0 := e.c.spirit_stones
	var d0 := e.c.day
	while e.c.day < d0 + 180.0:
		var id: String = "healing_pill" if Goods.offer(e, "healing_pill") > 17 else "qi_gathering"
		if id == "qi_gathering" and Goods.offer(e, id) < 10:   # the shelves are full: wait
			e.pass_time(3.0)
			continue
		for m in Craft.RECIPES[id].mats:
			e.c.materials[m] = int(e.c.materials.get(m, 0)) + int(Craft.RECIPES[id].mats[m])
			e.c.spirit_stones -= roundi(float(Craft.MATS[m][0]))   # gathered or bought from gatherers
		e.c.spirit_stones += Craft.fee(e, id)
		Craft.make(e, id, 0.7)
		for k in 3:
			Goods.sell(e, id)
	print("   an alchemist of the third grade earns %.0f spirit stones a month" % ((e.c.spirit_stones - s0) / (e.c.day - d0) * 30.0))
	var month := (e.c.spirit_stones - s0) / (e.c.day - d0) * 30.0
	check(month > 5.0 and month < 160.0, "a craft feeds you, and does not make you rich at once")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
