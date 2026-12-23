extends SceneTree
## DESIGN/40 §1, §8 (L6): the rules that nothing can switch off. Written and tested before any romance exists in the game.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func soul(l: Life, id: String, g: String, age: float) -> void:
	Souls.state(l).list[id] = {"id": id, "name": id, "g": g, "born": l.c.day - age * Cultivation.DAYS_PER_YEAR, "span": 1.0, "nat": [0, 0, 0, 0, 0], "realm": 1, "layer": 3, "met": -1.0, "bonds": {}, "bio": [],
		"goal": {"id": "train", "why": "", "to": "", "left": 0}, "prog": 0.0, "inj": 0.0, "stones": 0, "loc": "willow_ferry", "home": "willow_ferry", "sect": "", "rank": "none", "root": 3, "fails": 0, "look": {}}

func mk(age: float) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var c := Cultivator.create("Hero", "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_kin"
	c.birth_day = c.day - age * Cultivation.DAYS_PER_YEAR
	l.world["souls"] = {"start": c.day, "m": 0, "next": 1, "list": {}, "news": [], "dead": 0}
	return l

func _initialize() -> void:
	var l := mk(25.0)
	soul(l, "c1", "female", 24.0)
	soul(l, "c2", "male", 30.0)
	soul(l, "c3", "female", 60.0)
	check(Kin.can_love(l, "me", "c1") == "" and Kin.can_love(l, "c1", "me") == "", "two adults who are not related may")
	check(Kin.can_love(l, "me", "c2") == "not for them" and Kin.can_love(l, "me", "me") != "", "man and woman, and never with yourself")
	# age, on the day
	for a in [15.0, 16.5, 17.99]:
		var y := mk(a)
		soul(y, "c1", "female", 24.0)
		check(Kin.can_love(y, "me", "c1") == "too young" and Kin.can_love(y, "c1", "me") == "too young", "you at %.2f: too young" % a)
	soul(l, "c4", "female", 17.9)
	check(Kin.can_love(l, "me", "c4") == "too young" and Kin.can_love(l, "c2", "c4") == "too young", "somebody else at 17.9: too young")
	l.c.day += 40.0
	check(Kin.can_love(l, "me", "c4") == "", "on the day of the 18th birthday the rule opens")
	# the written people and the townsfolk
	for id in ["p:bai_ruxue", "p:chi_yao", "p:shen_lan", "han_lie", "luo_xuanyin", "innkeeper", "", "c", "h", "cX", "zz9"]:
		check(Kin.can_love(l, "me", id) != "", "never: '%s'" % id)
	for id in People.LIST:
		if Kin.can_love(l, "me", id) == "" or Kin.can_love(l, "me", "p:" + id) == "":
			check(false, "one of the twelve: " + id)
	# family
	Kin.add(l, "k5", "me", "c1", "Daughter", "female", l.c.day - 20.0 * 360.0)
	soul(l, "k5", "female", 20.0)
	Kin.add(l, "k6", "me", "c3", "Son", "male", l.c.day - 22.0 * 360.0)
	soul(l, "k6", "male", 22.0)
	check(Kin.can_love(l, "me", "k5") == "family", "parent and child")
	check(Kin.can_love(l, "k5", "k6") == "family", "half brother and half sister")
	check(Kin.word(l, "k5", "me") == "daughter" and Kin.word(l, "k6", "k5") == "half-brother" and Kin.word(l, "me", "k5") == "father", "the words for them")
	soul(l, "c7", "male", 40.0)
	soul(l, "c8", "female", 21.0)
	Kin.add(l, "c8", "c7", "", "Hers", "female", l.c.day - 21.0 * 360.0)
	check(Kin.can_love(l, "me", "c8") == "", "the daughter of a stranger may")
	Kin.note_marriage(l, "c7", "c3")
	check(Kin.can_love(l, "k6", "c8") == "family", "step-brother and step-sister")
	check(Kin.can_love(l, "c7", "c3") == "", "husband and wife are not family in this sense")
	soul(l, "c9", "male", 50.0)
	Kin.note_raised(l, "k5", "c9")
	check(Kin.can_love(l, "k5", "c9") == "family", "somebody who raised you")
	Kin.taught_young(l, "me", "c4")
	check(Kin.can_love(l, "me", "c4") == "raised or taught as a child" and Kin.can_love(l, "c4", "me") != "", "a disciple taken before 18")
	# a parent's lover, in the next generation
	Kin.note_couple(l, "me", "c1")
	Kin.note_couple(l, "me", "c4")
	soul(l, "c4", "female", 25.0)
	Kin.next_hero(l, "k6")
	l.c.gender = "male"
	check(Kin.can_love(l, "me", "c4") == "family" and Kin.can_love(l, "me", "c1") == "family", "the heir and the lovers of the dead father")
	check(Kin.can_love(l, "me", "k5") == "family", "the heir and the half sister")
	check(Kin.can_love(l, "me", "c8") == "family", "the heir and the step-sister")
	# a couple becomes family later: the old feeling ends, and nothing can start it again
	var z := mk(30.0)
	soul(z, "c1", "female", 45.0)
	soul(z, "c2", "male", 25.0)
	soul(z, "c3", "female", 24.0)
	Kin.add(z, "c3", "", "c1", "Hers", "female", 0.0)
	var z2 := Souls.get_soul(z, "c2")
	z2.name = "c2x"
	z2["heart"] = {"c3": 60.0}
	Kin.note_couple(z, "c2", "c1")
	Love._clear(z)
	check(Kin.can_love(z, "c2", "c3") == "family" and (z2.heart as Dictionary).is_empty(), "who loves the mother is family of the daughter")
	var z3 := mk(30.0)
	soul(z3, "c1", "female", 45.0)
	soul(z3, "c2", "male", 25.0)
	soul(z3, "c3", "female", 24.0)
	Kin.add(z3, "c3", "", "c1", "Hers", "female", 0.0)
	Kin.note_couple(z3, "c2", "c3")
	check(Kin.can_love(z3, "c2", "c1") == "family", "and who has loved the daughter, of the mother")
	# three generations at random: compare with a slow and simple count of the family
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var w := mk(40.0)
	var ids := []
	for i in 40:
		var id := "c%d" % (i + 1)
		soul(w, id, "male" if i % 2 == 0 else "female", 60.0)
		ids.append(id)
	var gen := ids.duplicate()
	var n := 41
	for g in 3:
		var next := []
		for i in 45:
			var f: String = gen[r.randi() % gen.size()]
			var m: String = gen[r.randi() % gen.size()]
			if Kin.person(w, f).g != "male" or Kin.person(w, m).g != "female" or not Kin.allowed(w, f, m):
				continue
			Kin.note_marriage(w, f, m)
			var id := "k%d" % n
			n += 1
			var sex := "male" if r.randf() < 0.5 else "female"
			soul(w, id, sex, 40.0 - g * 5.0)
			Kin.add(w, id, f, m, id, sex, 0.0)
			next.append(id)
			ids.append(id)
		gen = next
		if gen.is_empty():
			break
	var yes := 0
	var bad := 0
	var fam := {}
	for a in ids:
		fam[a] = _slow(w, a)
	for i in 100000:
		var a: String = ids[r.randi() % ids.size()]
		var b: String = ids[r.randi() % ids.size()]
		if Kin.can_love(w, a, b) == "":
			yes += 1
			if (fam[a] as Dictionary).has(b) or (fam[b] as Dictionary).has(a) or Kin.person(w, a).g == Kin.person(w, b).g:
				bad += 1
	print("   %d people in four generations; 100000 pairs, %d allowed" % [ids.size(), yes])
	check(yes > 1000 and bad == 0, "no way around the rules (%d wrong)" % bad)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

## Parents, children, siblings, grandparents, uncles, aunts and cousins, counted step by step in another way.
func _slow(l: Life, id: String) -> Dictionary:
	var t := Kin.tree(l)
	var up := func(xs: Array) -> Array:
		var o := []
		for x in xs:
			if t.has(x):
				for y in [t[x].f, t[x].m] + t[x].step:
					if String(y) != "":
						o.append(y)
		return o
	var down := func(xs: Array) -> Array:
		return t.keys().filter(func(k): return t[k].f in xs or t[k].m in xs or (t[k].step as Array).any(func(s): return s in xs))
	var p: Array = up.call([id])
	var gp: Array = up.call(p)
	var out := {}
	for set in [p, gp, down.call([id]), down.call(down.call([id])), down.call(p), down.call(gp), down.call(down.call(p)), down.call(down.call(gp))]:
		for x in set:
			if x != id:
				out[x] = true
	return out
