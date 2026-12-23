extends SceneTree
## DESIGN/40 (L6): courting, companions, children, the world's own couples, acting from afar, and three successions in a row
## (child, disciple, stranger) with saving and loading in between.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(i: int, age: float) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 900 + i
	var c := Cultivator.create("Lin Hero", "male" if i % 2 == 0 else "female", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_love"
	l.rng.seed = 900 + i
	c.birth_day = c.day - age * Cultivation.DAYS_PER_YEAR
	c.spirit_stones = 9000
	c.realm = 2
	c.location = "qinghe_city"
	Souls.state(l)
	return l

func fits(l: Life) -> Dictionary:
	for p in Souls.living(l):
		if p.g != l.c.gender and not Love.alone(p) and int(p.nat[4]) > 0 and int(p.realm) <= 2 and Souls.age(p, l.c.day) < 34.0:
			p.loc = l.c.location
			p.inj = 0.0
			return p
	return {}

func _initialize() -> void:
	# before 18 nothing of this exists
	var y := mk(1, 17.0)
	var q := fits(y)
	Bonds.remember(y, q, "rescue", "me", "You saved a life.", 3.0)
	check(not Love.open(y, q) and Love.walk_block(y, q) == "never" and Love.walk(y, q).text == "" and Love.present(y, q) == "" and Love.stage(y, q) == "", "at 17 no door of love is open")
	Love.warm(y, q, "me", 90.0)
	y.world["soul_ev"] = {"ev": "love_word", "id": q.id, "other": "", "n": 1}
	for w in Arcs.LOVE:
		Arcs.act(y, w)
	check(Love.heart(q) == 0.0 and Love.bond(q) == "" and not Arcs.can(y, "adult") and Love.partners(y).is_empty(), "and no text can open one")
	for ev in Arcs.EVENTS:
		if String(ev).begins_with("love_") and not Arcs.candidates(y, ev).is_empty():
			check(false, "a love scene is offered to a youth: " + ev)
	# courting
	var l := mk(0, 24.0)
	var p := fits(l)
	check(Love.walk_block(l, p) == "you do not know each other well enough", "a stranger does not go for a walk")
	Bonds.remember(l, p, "rescue", "me", "You saved a life.", 2.0)
	var evs := []
	var n := 0
	while Love.heart(p) < Love.VOW and n < 60:
		n += 1
		var w := Love.walk(l, p)
		if w.ev != "":
			evs.append(w.ev)
		if n % 5 == 0:
			Love.present(l, p)
		p.loc = l.c.location
		p.inj = 0.0
		l.c.day += 10.0
	print("   %d walks to heart %d: %s" % [n, Love.heart(p), str(evs)])
	check(n >= 6 and n <= 40 and evs.has("love_walk") and evs.has("love_rain"), "love needs time")
	check(Love.answer(l, p) == "yes" and Love.vow_block(l, p) == "first you must be lovers", "then the answer is yes")
	l.world["soul_ev"] = {"ev": "love_word", "id": p.id, "other": "", "n": 1}
	Arcs.act(l, "lover")
	check(Love.bond(p) == "lover" and Love.partners(l).size() == 1, "lovers")
	GameSettings.load_once()
	var a0 := GameSettings.adult
	GameSettings.adult = false
	check(not Arcs.can(l, "adult"), "with 18+ off there are no nights")
	GameSettings.adult = true
	check(Arcs.can(l, "adult"), "with 18+ on, two adults who love each other may")
	GameSettings.adult = a0
	l.c.base = 0.0
	var t := Love.together(l, p)
	check(float(t.bonus) >= 0.05 and float(t.bonus) <= 0.45 and l.c.base > 0.0, "cultivating together: +%d%%" % roundi(float(t.bonus) * 100))
	l.c.day += 200.0
	check(Love.vow_block(l, p) == "", "after half a year the vow is possible")
	Arcs.act(l, "spouse")
	check(Love.bond(p) == "spouse" and Kin.loved(l, "me", p.id), "Dao companions")
	# a child
	p["wish"] = "yes"
	l.world["wants_child"] = true
	var months := 0
	while Children.mine(l).is_empty() and months < 400:
		months += 1
		p.loc = l.c.location
		p.inj = 0.0
		p.love.me.k = "spouse"
		l.c.day += 30.0
		Souls.month(l)
		if p.has("died"):
			break
	check(not Children.mine(l).is_empty(), "after %.1f years a child is born" % (months / 12.0))
	if Children.mine(l).is_empty():
		_done()
		return
	var k: Dictionary = Children.mine(l)[0]
	check(Children.next_scene(l)[0] == "child_birth" and Kin.word(l, k.id, "me") in ["son", "daughter"], "the first scene is the birth")
	l.world["soul_ev"] = {"ev": "child_birth", "id": k.id, "other": "", "n": 0}
	Arcs.act(l, "name2")
	l.world.erase("newborn")
	check(k.name.begins_with("Lin ") and Kin.tree(l)[k.id].name == k.name, "you give the name: %s" % k.name)
	var scenes := []
	for m in 15 * 12 + 6:
		l.c.day += 30.0
		Souls.month(l)
		if not l.c.alive:
			break
		l.world.erase("newborn")
		var nx := Children.next_scene(l)
		if not nx.is_empty() and nx[1].id == k.id:
			scenes.append(nx[0])
			l.world["soul_ev"] = {"ev": nx[0], "id": k.id, "other": "", "n": 0}
			Arcs.act(l, "kid_love")
			Arcs.act(l, "kid_righteous")
	check(scenes == ["child_word", "child_question", "child_sword", "child_secret", "child_road"], "five scenes of growing up %s" % str(scenes))
	check(Kin.can_love(l, "me", k.id) != "" and Souls.get_soul(l, k.id).is_empty() and not k.has("heart"), "a child is no soul, and has no heart for such things")
	# death, and on as the child
	Craft.learn(l, "pill_qi", "x")
	l.c.gear["weapon_spirit"] = 1
	var friend := Souls.living(l).filter(func(x): return x.id != p.id)[0] as Dictionary
	Bonds.remember(l, friend, "rescue", "me", "You saved a life.", 2.0)
	var foe := Souls.living(l).filter(func(x): return x.id != p.id and x.id != friend.id)[3] as Dictionary
	Bonds.remember(l, foe, "harm", "me", "You broke an arm.", 4.0)
	var first := l.c.name
	l.c.spirit_stones = 1000
	l.c.alive = false
	l.c.cause_of_death = "old age"
	var hs := Legacy.heirs(l)
	check(not hs.is_empty() and hs.any(func(h): return h.id == k.id), "the child can carry on: %s" % Legacy.words(l, hs[0]))
	check(Legacy.go_on(l, "child", k.id), "go on")
	check(l.c.name == k.name and l.c.alive and l.c.age_years() >= 15.0 and l.c.spirit_stones >= 500 and l.c.gear.has("weapon_spirit") and Craft.data(l.c).known.has("pill_qi"), "%s, %d years, with half of the stones, the sword and the recipes" % [l.c.name, floori(l.c.age_years())])
	check(Bonds.opinion(l, friend) > 8.0 and Bonds.grudge(foe, "me", l.c.day) >= 1 and String(foe.grudge.me.why).contains(first), "friends and enemies of %s know you: \"%s\"" % [first, foe.grudge.get("me", {}).get("why", "")])
	check(Kin.word(l, "h1", "me") == ("father" if l.world.heroes[0].g == "male" else "mother") and Kin.can_love(l, "me", p.id) in ["family", "nobody", "too young"], "the family tree goes on; the parent's companion stays family")
	check(not l.c.name in Souls.living(l).map(func(x): return x.name), "the heir exists only once")
	l = Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_love")
	check(l.c.name == k.name and Kin.me(l) == k.id and Legacy.heroes(l).size() == 1, "saved and loaded")
	# on as a disciple
	for m in 60:
		l.c.day += 30.0
		Souls.month(l)
	var pupil := Souls.living(l).filter(func(x): return int(x.realm) == 1)[2] as Dictionary
	Bonds.ready(pupil)
	pupil.ties["me"] = "disciple"
	l.c.alive = false
	l.c.cause_of_death = "a duel"
	check(Legacy.heirs(l).any(func(h): return h.how == "pupil") and Legacy.go_on(l, "pupil", pupil.id) and l.c.name == pupil.name and l.c.sect == pupil.sect, "a disciple carries on: %s" % l.c.label())
	l = Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_love")
	for m in 60:
		l.c.day += 30.0
		Souls.month(l)
	# and a stranger
	l.c.alive = false
	var day := l.c.day
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var s := Cultivator.create("Bai Stranger", "female", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	Legacy.as_stranger(l, s)
	check(l.c.name == "Bai Stranger" and l.c.day >= day + 7000.0 and l.c.age_years() < 17.5 and l.c.manuals.size() >= 1 and Legacy.heroes(l).size() == 3, "twenty years later a stranger finds the grave of %s" % Legacy.heroes(l)[2].name)
	check(Souls.living(l).all(func(x): return not (x.get("grudge", {}) as Dictionary).has("me") and not (x.get("love", {}) as Dictionary).has("me")), "nobody hates or loves a stranger")
	l = Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_love")
	for m in 24:
		l.pass_time(30.0)
	check(l.c.alive and Souls.living(l).size() > 200, "and the world goes on")
	# from afar
	var far := Souls.living(l).filter(func(x): return x.loc != l.c.location)[1] as Dictionary
	far.met = l.c.day
	l.c.spirit_stones = 9000
	var o0 := Bonds.opinion(l, far)
	check(Afar.letter(l, far) != "" and Afar.letter_block(l, far) != "" and Afar.send(l, far) != "", "a letter and a gift")
	Afar.sponsor(l, far, true)
	l.world.souls.start = l.c.day - int(l.world.souls.m) * 30.0   # this test has jumped over some months
	for m in 6:
		l.c.day += 30.0
		Souls.month(l)
	check(Bonds.opinion(l, far) > o0 + 5.0 and l.news.any(func(x): return String(x).begins_with("A letter from")), "an answer comes")
	var weak := Souls.living(l).filter(func(x): return int(x.realm) == 1 and x.id != far.id)[4] as Dictionary
	check(Afar.put_price(l, weak), "a price on a head")
	for m in 26:
		l.c.day += 30.0
		Souls.month(l)
	check(not Afar.has_price(l, weak), "somebody has tried, or the time is over (%s)" % ("dead" if weak.has("died") else "alive"))
	_done()

func _done() -> void:
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
