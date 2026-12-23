extends SceneTree
## DESIGN/42 (P1): founding a sect, running it by decisions, people on tasks, years away with and without a Grand Elder, taking
## and losing a seat, saving, and what stays after your death.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(i: int) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 60 + i
	var c := Cultivator.create("Lin Founder", "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_own"
	l.rng.seed = 60 + i
	c.birth_day = c.day - 140.0 * Cultivation.DAYS_PER_YEAR
	c.realm = 3
	c.core = 4
	c.location = "hermits_peak"
	c.spirit_stones = 9000
	Souls.state(l)
	return l

func years(l: Life, n: int) -> void:
	for m in n * 12:
		l.c.day += 30.0
		Souls.month(l)

func _initialize() -> void:
	var l := mk(1)
	check(OwnSect.found_block(l) == "at least two people must follow you", "nobody founds a sect alone")
	for p in Souls.living(l).filter(func(x): return x.sect == "" and int(x.realm) <= 2).slice(0, 4):
		Bonds.remember(l, p, "rescue", "me", "You saved a life.", 2.5)
	check(OwnSect.followers(l).size() >= 2 and OwnSect.found_block(l) == "", "with %d followers it is possible" % OwnSect.followers(l).size())
	check(OwnSect.name_block(l, "Qingxu") != "" and OwnSect.name_block(l, "A") != "" and OwnSect.name_block(l, "Azure Cloud") == "", "names are checked")
	check(OwnSect.found(l, "Azure Cloud", OwnSect.MOTTOS[0]), "founded")
	var nm := "Azure Cloud Sect"
	check(l.c.sect == nm and l.c.rank == "master" and l.c.spirit_stones == 4000 and Souls.SECTS.has(nm) and Souls.SECTS[nm] == "hermits_peak" and Sects.members(l, nm).size() >= 2 and OwnSect.at_seat(l), "%s with %d people" % [nm, Sects.members(l, nm).size()])
	check(Sects.head_name(l, nm).contains("Lin Founder") and l.c.standing().contains("head of the sect"), l.c.standing())
	years(l, 3)
	var n3 := Sects.members(l, nm).size()
	print("   after 3 years: %d people, %d stones, loyalty %d" % [n3, OwnSect.data(l).stones, OwnSect.data(l).loyal])
	check(n3 >= 5 and n3 <= 16 and OwnSect.lead(l) == nm, "it grows slowly")
	l.c.spirit_stones += 20000
	OwnSect.give(l, 5000)
	check(OwnSect.build(l, "dorm") and OwnSect.build_block(l, "forge") == "the builders are busy", "building begins")
	years(l, 1)
	check(OwnSect.level(l, nm, "dorm") == 1 and OwnSect.room(l, nm) == 24, "dormitories, level 1")
	var qi := float(l.c.caves.hermits_peak.qi)
	OwnSect.build(l, "array")
	years(l, 1)
	check(float(l.c.caves.hermits_peak.qi) > qi + 0.1, "the array makes the Qi denser")
	var them := Sects.members(l, nm)
	them.sort_custom(func(a, b): return Souls.power(a) > Souls.power(b))
	OwnSect.appoint(l, "elder", them[0].id)
	check(OwnSect.officer(l, "elder").id == them[0].id, "a Grand Elder: %s" % them[0].name)
	var st := float(OwnSect.data(l).stones)
	check(OwnSect.teach(l, them[1]) != "" and OwnSect.teach_block(l, them[1]) != "" and OwnSect.judge(l, them[1], true) != "" and OwnSect.promote(l, them[-1]) != "", "teach, praise, raise")
	for p in them.slice(1, 4):
		p.inj = 0.0
		OwnSect.send(l, p, "escort")
	for m in 5:
		l.c.day += 30.0
		Souls.month(l)
	check(float(OwnSect.data(l).stones) > st, "people on tasks bring something home (%d)" % roundi(float(OwnSect.data(l).stones) - st))
	OwnSect.set_choice(l, "gate", "all")
	years(l, 20)
	print("   after 25 years: %d people (room %d), %d stones, loyalty %d, name %d" % [Sects.members(l, nm).size(), OwnSect.room(l, nm), OwnSect.data(l).get("stones", 0), OwnSect.data(l).get("loyal", 0), Sects.state(l)[nm].name])
	check(Sects.members(l, nm).size() >= 10 and Sects.members(l, nm).size() <= 30, "and has found its size")
	var b := Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict(), "", false)), "test_own")
	check(OwnSect.lead(b) == nm and Souls.SECTS.has(nm) and OwnSect.level(b, nm, "dorm") == 1, "saved and loaded")
	var other := mk(5)
	check(not Souls.SECTS.has(nm) and Souls.SECTS.size() == 3 and Souls.living(other).size() > 200, "another life knows nothing of it")
	Souls.state(l)
	# away for a long time, without anybody in office
	var gone := mk(2)
	for p in Souls.living(gone).filter(func(x): return x.sect == "" and int(x.realm) <= 2).slice(0, 4):
		Bonds.remember(gone, p, "rescue", "me", "You saved a life.", 2.5)
	OwnSect.found(gone, "Lost Bell", OwnSect.MOTTOS[1])
	OwnSect.set_choice(gone, "pay", "thin")
	gone.c.location = "wanbao_city"
	years(gone, 25)
	print("   25 years away, thin pay, nobody in office: %d people, loyalty %.0f, %s" % [Sects.members(gone, "Lost Bell Sect").size(), float(Sects.state(gone)["Lost Bell Sect"].get("loyal", 0.0)), "still yours" if OwnSect.lead(gone) != "" else "lost"])
	check(float(Sects.state(gone)["Lost Bell Sect"].get("loyal", 0.0)) < 40.0 or OwnSect.lead(gone) == "", "a sect that nobody cares for falls apart")
	# an old sect
	var o := mk(3)
	o.c.sect = "Qingxu Sect"
	o.c.rank = "core"
	o.c.location = "qingxu_sect"
	Souls.month(o)
	check(OwnSect.may_run(o) and OwnSect.challenge_block(o) == "", "a core disciple may challenge the head: %s" % Sects.head_name(o, "Qingxu Sect"))
	o.world["seat_fight"] = true
	o.world["soul_foe"] = String(Sects.state(o)["Qingxu Sect"].head)
	o.apply_fight({"fight": "event:soul_duel", "result": "victory", "hp_frac": 0.5, "kills": {}})
	check(OwnSect.lead(o) == "Qingxu Sect" and o.c.rank == "master", "and take the seat")
	years(o, 10)
	check(OwnSect.lead(o) == "Qingxu Sect" and Sects.members(o, "Qingxu Sect").size() > 25, "the old sect goes on under you (%d people)" % Sects.members(o, "Qingxu Sect").size())
	# death
	l.c.alive = false
	l.c.cause_of_death = "old age"
	var r := RandomNumberGenerator.new()
	r.seed = 8
	Legacy.as_stranger(l, Cultivator.create("Bai New", "female", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r))
	check(OwnSect.lead(l) == "" and Souls.SECTS.has(nm) and Sects.members(l, nm).size() >= 3 and Sects.state(l)[nm].head != "me", "twenty years after your death the %s stands, led by %s" % [nm, Sects.head_name(l, nm)])
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
