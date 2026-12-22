extends SceneTree
## DESIGN/28 e: small wishes of the thirty people of Qinghe City. Run: godot --headless -s res://tests/test_wishes.gd

var passes := 0
var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		passes += 1
	else:
		fails += 1
		print("FAIL ", what)

func _initialize() -> void:
	_run.call_deferred()

func new_life(sd: int, day := 300.0) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var c := Cultivator.create("Lin Mo", "male", "qinghe_city", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, sd, "test_wishes")
	c.location = "qinghe_city"
	c.day += day
	c.spirit_stones = 100
	c.infamy = 0.0
	return l

## The first month in which somebody has a wish of this kind; the life stands in it.
func _find(l: Life, kind: String, role := "") -> Dictionary:
	for i in 400:
		for w in Wishes.offers(l):
			if w.kind == kind and (role == "" or w.role == role):
				return w
		l.c.day += 30.0
	return {}

func _labels(p: EventPanel) -> Array:
	return p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion()).map(func(b): return b.text)

func _press(p: EventPanel, text: String) -> void:
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and String(b.text).contains(text):
			b.pressed.emit()
			return
	check(false, "no choice '%s' in %s" % [text, str(_labels(p))])

func _run() -> void:
	GameSettings.load_once()
	_texts()
	_months()
	_bring()
	_letter()
	_friends()
	var p := EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame
	_thief(p)
	_quarrel(p)
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_wishes.json"))
	print("PASS %d checks" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _texts() -> void:
	for role in Wishes.BRING:
		check(role in Town.CITY, role + " lives in the city")
		for b in Wishes.BRING[role]:
			var worth: int = int(Cultivation.MATERIAL_PRICES.get(b[0], 99)) * int(b[1])
			check(worth < Wishes.REWARD[1], "%s: %s ×%d is worth less than the biggest reward" % [role, b[0], b[1]])
	for q in Wishes.QUARREL:
		check(q[0] in Town.CITY and q[1] in Town.CITY and q[0] != q[1], str(q))
	for role in Wishes.THIEF.keys() + Wishes.SHOPS:
		check(role in Town.CITY, role + " is one of the thirty")
	for t in Town.TRAITS:
		check(Wishes.HELLO.has(t) and Wishes.THANKS.has(t), t + " has a greeting and thanks")
	for x in Wishes.LETTERS:
		check(WorldMap.LOCATIONS.has(x[0]) and x[0] != Wishes.PLACE, "a letter goes to another place")
	for id in Wishes.THINGS:
		check(Arts.ITEMS.any(func(i): return i.id == id and Wishes._thing(id).ends_with(i.name)), id + " has the name it has in a fight")

func _months() -> void:
	var l := new_life(1)
	var n := {}
	var kinds := {}
	var roles := {}
	for i in 240:
		var o := Wishes.offers(l)
		n[o.size()] = int(n.get(o.size(), 0)) + 1
		for w in o:
			kinds[w.kind] = int(kinds.get(w.kind, 0)) + 1
			roles[w.role] = true
			check(int(w.pay) >= 3 and int(w.pay) <= 15 and Wishes.words(w) != "" and Wishes.task(w) != "" and w.role != "citylord", "a wish has words, a task and a fair reward")
		var once := {}
		for w in o:
			once[w.role] = true
		check(once.size() == o.size(), "nobody has two wishes")
		check(str(o) == str(Wishes.offers(l)), "looking twice changes nothing")
		l.c.day += 30.0
	check(n.keys().all(func(k): return k in [2, 3]) and n.size() == 2, "two or three people a month: %s" % str(n))
	check(kinds.size() == 4 and kinds.values().all(func(k): return k > 60), "four kinds of wishes, none of them rare: %s" % str(kinds))
	check(roles.size() == 29, "sooner or later everybody (but the city lord) has one: %d" % roles.size())
	var a := new_life(2)
	var before := a.rng.state
	Wishes.offers(a)
	Wishes.marks(a)
	check(a.rng.state == before, "the life's own dice are never touched")
	a.c.location = "willow_ferry"
	check(Wishes.offers(a).is_empty() and Wishes.marks(a).is_empty(), "only in Qinghe City")

func _bring() -> void:
	var l := new_life(3)
	var w := _find(l, "bring")
	var b: Array = Wishes.BRING[w.role][int(w.k)]
	l.c.materials.erase(b[0])
	check(Wishes.marks(l).get(w.role) == "wish", "the People list shows a mark")
	check(Wishes.take(l, w.role) == "" and Wishes.mine(l).role == w.role and Wishes.marks(l).get(w.role) == "mine", "promised")
	for o in Wishes.offers(l):
		check(o.role != w.role and Wishes.take(l, o.role) == "" and Wishes.mine(l).role == w.role, "one promise at a time")
	check(not Wishes.ready(l) and Wishes.finish(l) == "" and Wishes.journal(l).size() == 1, "with empty hands there is nothing to finish")
	l.c.materials[b[0]] = int(b[1]) + 2
	l.c.infamy = 20.0
	var shop := Prices.sale(l, b[0], int(b[1]), "qinghe", float(Cultivation.MATERIAL_PRICES[b[0]]))
	check(Wishes.ready(l) and Wishes.finish(l) != "", "brought")
	var got := l.c.spirit_stones - 100
	check(got >= 3 and got <= 15 and got > int(Cultivation.MATERIAL_PRICES[b[0]]) * int(b[1]), "they pay %d, more than the usual price (the shop gives %d now)" % [got, shop])
	check(int(l.c.materials[b[0]]) == 2 and l.c.infamy == 15.0, "the goods are gone, your name is a little better")
	check(Wishes.mine(l).is_empty() and not Wishes.marks(l).has(w.role), "and the mark is gone")
	check(Wishes.friend(l, Wishes.person(l, w.role)) == 1, "they remember")
	var saved := Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_wishes")
	check(Wishes.friend(saved, Wishes.person(saved, w.role)) == 1 and str(Wishes.marks(saved)) == str(Wishes.marks(l)), "a save remembers it too")
	var late := new_life(3)
	w = _find(late, "bring")
	Wishes.take(late, w.role)
	late.c.day += 91.0
	check(Wishes.mine(late).is_empty(), "after ninety days they have stopped waiting")

func _letter() -> void:
	for sd in [4, 5, 6]:
		var l := new_life(sd)
		var w := _find(l, "letter")
		Wishes.take(l, w.role)
		check(not Wishes.ready(l) and String(Director.arrival(l).letter) == "", "the letter is not for this place")
		l = Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_wishes")
		l.c.location = Wishes.LETTERS[int(w.k)][0]
		check(String(Director.arrival(l).letter).contains(Wishes.LETTERS[int(w.k)][2]) and String(Director.arrival(l).letter) == "", "it is read once")
		l.c.location = "qinghe_city"
		check(Wishes.ready(l) and Wishes.finish(l) != "" and Wishes.friend(l, Wishes.person(l, w.role)) == 1, "back in the city they thank you")

func _friends() -> void:
	var l := new_life(7)
	l.world["raid"] = {}
	var folk := Town.folk(l, "qinghe_city")
	var base := l.price("healing_pill", "qinghe")
	var sold := l.gear_value("weapon_spirit", "qinghe")
	for i in 5:
		Wishes.data(l).friends["%s|0" % Wishes.SHOPS[i]] = 1
		check(absf(Wishes.discount(l, "qinghe") - (1.0 - minf(0.02 * (i + 1), 0.06))) < 0.001, "%d friends among the traders" % (i + 1))
	check(l.price("healing_pill", "qinghe") < base and l.gear_value("weapon_spirit", "qinghe") == sold, "a little cheaper to buy, the same to sell")
	check(Wishes.discount(l, "willow") == 1.0 and Wishes.discount(l, "wanbao") == 1.0, "only in this city")
	for id in WorldMap.MARKETS.qinghe.gear:
		check(l.gear_price(id, "qinghe") > l.gear_value(id, "qinghe"), id + ": no profit from walking in a circle")
	var smith := folk.filter(func(p): return p.role == "smith")[0] as Dictionary
	Town.talk(l, smith)
	check(Town.talk(l, smith)[0] == Wishes.HELLO[smith.trait], "a friend's greeting")
	l.c.infamy = 80.0
	check(Town.talk(l, smith)[0] == Wishes.HELLO[smith.trait], "even when the whole city looks away")
	l.c.infamy = 0.0
	var tips := {}
	for i in 60:
		tips[Wishes.tip(l, smith).substr(0, 9)] = true
		l.c.day += 1.0
	check(tips.size() >= 3, "tips change from day to day")
	var gen := int(smith.gen)
	smith.gen = gen + 1
	check(Wishes.friend(l, smith) == 0, "the next smith has to get to know you first")

func _thief(p: EventPanel) -> void:
	var right := {1: "four legs", 2: "night watchman", 3: "hungry"}
	var seen := {}
	for sd in 12:
		var l := new_life(sd + 20)
		var w := _find(l, "thief")
		l.c.attrs.divine_sense = 5.0
		var st := l.c.spirit_stones
		var day := l.c.day
		check(Wishes.take(l, w.role) == "wish_thief", "a night's watch begins at once")
		p.play(l, "wish_thief", func(): pass)
		var good: bool = sd % 2 == 0
		_press(p, right[int(w.twist)] if good else right[int(w.twist) % 3 + 1])
		seen[int(w.twist)] = true
		check(l.c.day == day + 1.0 and Wishes.mine(l).is_empty(), "one night")
		var won := l.c.spirit_stones > st or l.c.combat_items.values().any(func(n): return int(n) > 0)
		check((Wishes.friend(l, Wishes.person(l, w.role)) == 1) == good and (not good or won), "the clue tells who it is (%d)" % int(w.twist))
	check(seen.size() >= 2, "different thieves")
	var s := new_life(40)
	var v := _find(s, "thief")
	s.c.attrs.divine_sense = 30.0
	Wishes.take(s, v.role)
	p.play(s, "wish_thief", func(): pass)
	_press(p, "Close your eyes")
	check(Wishes.friend(s, Wishes.person(s, v.role)) == 1, "Divine Sense finds everybody")

func _quarrel(p: EventPanel) -> void:
	for how in ["Sit them down", "Put five", "giver", "other"]:
		var l := new_life(50 + how.length())
		var w := _find(l, "quarrel")
		l.c.attrs.charm = 30.0
		l.c.spirit_stones = 100
		check(Wishes.take(l, w.role) == "wish_quarrel", "they take you along at once")
		var giver := Wishes.word(l, "giver")
		var other := Wishes.word(l, "other")
		check(giver != other and Wishes.person(l, w.other).name == other, "two different people")
		p.play(l, "wish_quarrel", func(): pass)
		var who := Wishes.person(l, w.role)
		_press(p, {"giver": "Say that %s is right" % giver, "other": "Say that %s is right" % other}.get(how, how))
		check(Wishes.mine(l).is_empty() and (Wishes.friend(l, who) == 1) == (how in ["Sit them down", "Put five"]), how + ": who makes peace is remembered")
		if how == "giver":
			check(l.c.spirit_stones == 103, "who only takes a side gets the least")
		if how == "other":
			check(l.c.spirit_stones == 100, "and nothing for the other side")
	var laughed := 0
	for sd in 30:
		var l := new_life(sd + 100)
		var w := _find(l, "quarrel")
		l.c.attrs.charm = 5.0
		Wishes.take(l, w.role)
		p.play(l, "wish_quarrel", func(): pass)
		_press(p, "two donkeys")
		laughed += Wishes.friend(l, Wishes.person(l, w.role))
	check(laughed > 7 and laughed < 23, "the donkeys work about half the time (%d of 30)" % laughed)
