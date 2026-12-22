extends SceneTree
## M1b.3 part D (DESIGN/19 §5, §11): sect tasks as trips (every sect × trip × twist × choice), hand-ins, deadlines,
## the monthly allowance and the collector at the door, promotions, the outsider path and an old save.
var fails := 0
var p: EventPanel

const SECT_IDS := {"Qingxu Sect": "qingxu", "Xuanji Sect": "xuanji", "Xuesha Sect": "xuesha"}

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

## A disciple of `sect` standing in its hall, on day 0.
func mk(sect := "Qingxu Sect", rank := "outer", seed_val := 7, start := "") -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start if start != "" else SECT_IDS.get(sect, "qinghe_city"), {"elements": {"metal": 50, "water": 50, "wood": 50}, "fused": []}, "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	cv.sect = sect
	cv.rank = rank
	if sect != "":
		cv.location = String(MissionHall.SECTS[sect].hall)
		cv.caves[cv.location] = {"qi": 1.0, "kind": "own", "until": -1.0}
	return Life.start_new(cv, seed_val, "test_tasks")

## Put a trip on your list (as accept() would), and stand at its place.
func give_trip(l: Life, trip: String, twist := 1, place := "", sect := "") -> Dictionary:
	var s := sect if sect != "" else l.c.sect
	var t: Dictionary = MissionHall.TRIPS[trip]
	var loc := place if place != "" else String(t.places[s][0])
	var d := MissionHall.data(l)
	var m := {"id": int(d.next_id), "kind": "trip", "trip": trip, "sect": s, "twist": twist, "dest": loc, "need": 1, "have": 0,
		"days": int(t.days), "deadline": l.c.day + float(t.days), "cp": int(t.cp), "stones": int(t.stones), "title": String(t.title) % MissionHall.place_name(loc)}
	d["next_id"] = int(d.next_id) + 1
	d.active.append(m)
	l.c.location = loc
	return m

func _live() -> Array:
	return p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and not (b as Button).disabled)

func _press(prefix: String) -> bool:
	for b in _live():
		if String(b.text).begins_with(prefix):
			b.pressed.emit()
			return true
	return false

func _text() -> String:
	return p.prose.get_parsed_text()

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	GameSettings.load_once()
	p = EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame
	_board()
	await _walk()
	_hand_ins()
	_allowance()
	_bully()
	_promotions()
	_outsiders()
	_old_save()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_tasks.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)

# ---------------------------------------------------------------- the board
func _board() -> void:
	var s := mk("Qingxu Sect", "servant")
	var kinds := func(bd: Array) -> Array: return bd.map(func(m): return String(m.get("trip", m.kind)))
	var bd := MissionHall.board(s)
	var k: Array = kinds.call(bd)
	k.sort()
	check(k == ["flag", "herbs", "sutra", "water"], "a servant reads four notices, trips only, no letters %s" % str(k))
	var all := {}
	var bad := []
	for sect in SECT_IDS:
		var o := mk(sect, "outer", 3)
		o.c.layer = 10
		for month in 40:
			o.c.day = 31.0 * month
			var b := MissionHall.board(o)
			var ks: Array = kinds.call(b)
			var uniq := {}
			for x in ks:
				uniq[x] = true
				all[x] = true
			if b.size() != 4 or uniq.size() != 4:
				bad.append("%s month %d %s" % [sect, month, str(ks)])
			for m in b:
				if String(m.kind) == "trip":
					var t: Dictionary = MissionHall.TRIPS[m.trip]
					var road := int(WorldMap.route(String(MissionHall.SECTS[sect].hall), m.dest).days) if m.trip == "letter" else 0
					if not (t.places[sect] as Array).has(m.dest) or int(m.cp) != int(t.cp) + road or int(m.stones) != int(t.stones) + road or int(m.days) != int(t.days) or WorldMap.route(String(MissionHall.SECTS[sect].hall), m.dest).is_empty():
						bad.append("%s %s" % [sect, str(m)])
	var names := all.keys()
	names.sort()
	check(bad.is_empty() and names == ["escort", "flag", "gather", "herbs", "hunt", "letter", "sutra", "water"], "from outer disciple: four of eight kinds, places and pay from the table %s %s" % [str(names), str(bad.slice(0, 3))])
	var a := mk("Qingxu Sect", "servant", 4)
	var first := MissionHall.board(a).duplicate()
	var trip := String(first[0].trip)
	check(MissionHall.accept(a, int(first[0].id)) and MissionHall.board(a).size() == 3, "taking a notice removes it")
	a.c.day += 30.0
	var again: Dictionary = MissionHall.board(a).filter(func(m): return m.trip == trip)[0]
	check(MissionHall.accept_block(a, again) != "" and not MissionHall.accept(a, int(again.id)), "not the same trip twice at once")
	check(MissionHall.accept(a, int(MissionHall.board(a).filter(func(m): return m.trip != trip)[0].id)) and not MissionHall.can_accept(a), "at most two at once")
	var last := 0
	var repeats := 0
	var seen := {}
	for i in 60:
		MissionHall.data(a).active.clear()
		a.c.day += 31.0
		for m in MissionHall.board(a):
			if m.trip == "water":
				MissionHall.accept(a, int(m.id))
		var tw := int(MissionHall.data(a).active[0].twist)
		seen[tw] = true
		if tw == last:
			repeats += 1
		last = tw
	check(repeats == 0 and seen.size() == 3, "the twist is 1..3 and never the same twice running")
	var arr := mk("Qingxu Sect", "outer", 5)
	var m := give_trip(arr, "water", 2)
	var got := Director.arrival(arr)
	check(String(got.event) == "task_water" and String(got.trigger) == "", "arriving at the place plays the task")
	arr.c.location = "qinghe_city"
	check(String(Director.arrival(arr).event) != "task_water" and MissionHall.mark_at(arr, m) == "willow_ferry" and MissionHall.where_text(arr, m) == "go to Willow Ferry" and MissionHall.days_left(arr, m) == 40, "elsewhere it waits, with its place and days left")

# ---------------------------------------------------------------- every sect × trip × twist × choice
func _replay(setup: Callable, id: String, path: Array) -> Array:
	var l: Life = setup.call()
	p.play(l, id, Callable())
	for i in path:
		_live()[i].pressed.emit()
	return [l, _live()]

func _walk() -> void:
	var bad := []
	var plays := 0
	var grades := {}
	var choices := {}
	for sect in SECT_IDS:
		for trip in MissionHall.TRIPS:
			for twist in [1, 2, 3]:
				for v in 4:   # rich/poor, gifted/dull, won/lost
					var setup := func() -> Life:
						var l := mk(sect, "outer", 100 + v)
						l.c.contribution = 50
						l.c.spirit_stones = 100 if v < 2 else 0
						for a in ["comprehension", "divine_sense", "charm", "qi_control", "body"]:
							l.c.attrs[a] = 30.0 if v < 2 else 10.0
						p.auto_win = 1.0 if v % 2 == 0 else 0.0
						give_trip(l, trip, twist)
						return l
					var stack := [[]]
					while not stack.is_empty():
						var path: Array = stack.pop_back()
						var r := _replay(setup, "task_" + trip, path)
						var l: Life = r[0]
						var btns: Array = r[1]
						plays += 1
						var where := "%s %s twist %d v%d %s" % [sect, trip, twist, v, str(path)]
						if btns.size() == 1 and String(btns[0].text) == "Continue":
							var act: Array = MissionHall.data(l).active
							if act.is_empty() and l.c.contribution == 40:
								grades[0] = true
							elif act.size() == 1 and bool(act[0].get("ready", false)) and not act[0].has("busy") and l.c.contribution >= 50:
								grades[int(act[0].grade)] = true
								if not _text().contains("to the hall"):
									bad.append(where + " no line")
							else:
								bad.append(where + " no task_done")
							continue
						if btns.is_empty() or path.size() > 8:
							bad.append(where + " stuck")
							continue
						for i in btns.size():
							choices["%s|%d|%s" % [trip, twist, btns[i].text]] = true
							stack.append(path + [i])
				await process_frame
	check(bad.is_empty() and grades.size() == 3, "every sect × trip × twist × choice plays to task_done (%d plays, %d choices, grades %s) %s" % [plays, choices.size(), str(grades.keys()), str(bad.slice(0, 4))])
	p.auto_win = 1.0

# ---------------------------------------------------------------- hand-ins and deadlines
func _hand_ins() -> void:
	var a := mk()
	var m := give_trip(a, "herbs", 1)
	a.c.location = "qingxu_sect"
	check(MissionHall.hand_in(a, int(m.id)) == "", "nothing to hand in before the work is done")
	a.c.location = String(m.dest)
	check(MissionHall.task_done(a, "task_herbs", 1) == "Bring it back to the hall.", "task_done(1) readies it")
	var st := a.c.spirit_stones
	check(MissionHall.hand_in(a, int(m.id)) == "", "not away from the hall")
	a.c.location = "xuanji_sect"
	check(MissionHall.hand_in(a, int(m.id)) == "", "not at another sect's hall")
	a.c.location = "qingxu_sect"
	check(MissionHall.mark_at(a, m) == "qingxu_sect" and MissionHall.hand_in(a, int(m.id)).begins_with("Task complete") and a.c.contribution == 16 and a.c.spirit_stones == st + 8, "paid at your own hall")
	check(MissionHall.hand_in(a, int(m.id)) == "" and a.c.contribution == 16 and MissionHall.data(a).active.is_empty(), "and only once")
	var b := mk()
	var m2 := give_trip(b, "flag", 1)
	MissionHall.task_done(b, "task_flag", 2)
	b.c.location = "qingxu_sect"
	st = b.c.spirit_stones
	MissionHall.hand_in(b, int(m2.id))
	check(b.c.contribution == 27 and b.c.spirit_stones == st + 14, "grade 2 pays one and a half times (18→27, 9→14)")
	var c := mk()
	c.c.contribution = 15
	var m3 := give_trip(c, "sutra")
	check(MissionHall.task_done(c, "task_sutra", 0).contains("−10") and c.c.contribution == 5 and MissionHall.data(c).active.is_empty(), "grade 0 fails the task: −10 contribution")
	m3 = give_trip(c, "sutra")
	c.c.location = "qingxu_sect"
	c.pass_time(float(m3.days) + 1.0)
	check(c.c.contribution == 0 and MissionHall.data(c).active.is_empty(), "a missed date fails it")
	var d := mk()
	var m4 := give_trip(d, "herbs")
	MissionHall.task_done(d, "task_herbs", 1)
	d.c.location = "qingxu_sect"
	d.pass_time(41.0)
	check(MissionHall.data(d).active.is_empty(), "the date counts for the hand-in too")
	var e := mk()
	e.c.contribution = 15
	var m5 := give_trip(e, "herbs", 1)
	e.c.day = float(m5.deadline) - 0.5
	p.play(e, "task_herbs", Callable())
	_press("Wait until it wakes")
	check(MissionHall.data(e).active.size() == 1 and MissionHall.data(e).active[0].ready and float(m5.deadline) > e.c.day, "a scene that runs past the date still leaves time to walk home")
	# hunts and escorts pay at the hall now
	var h := mk()
	MissionHall.data(h).active.append({"id": 50, "kind": "hunt", "sect": "Qingxu Sect", "ground": "hills", "beast": "boar", "need": 3, "have": 0, "cp": 18, "stones": 15, "days": 30, "title": "Cull", "deadline": 30.0})
	var lines := MissionHall.on_fight(h, {"fight": "hunt:hills", "kills": {"boar": 3}})
	check(h.c.contribution == 0 and str(lines).contains("Return to the hall") and MissionHall.data(h).active[0].ready, "a finished hunt waits for the hand-in")
	check(MissionHall.hand_in(h, 50) != "" and h.c.contribution == 18, "and is paid at the hall")
	h.c.location = "cloudmist_town"
	MissionHall.data(h).active.append({"id": 51, "kind": "escort", "sect": "Qingxu Sect", "dest": "cloudmist_town", "need": 1, "have": 0, "cp": 23, "stones": 21, "days": 30, "title": "Escort", "deadline": h.c.day + 30.0})
	var txt := MissionHall.escort_result(h, true)
	check(h.c.contribution == 18 and txt.contains("Return to the hall") and MissionHall.on_arrive(h).event == "", "so is a won escort (no second ambush)")
	h.c.location = "qingxu_sect"
	check(MissionHall.hand_in(h, 51) != "" and h.c.contribution == 41, "paid at the hall")

# ---------------------------------------------------------------- the allowance
func _allowance() -> void:
	var want := {"servant": [5, {}], "outer": [15, {"qi_gathering": 1}], "inner": [40, {"qi_gathering": 2, "tempering_herbs": 1}],
		"core": [100, {"enlightenment_tea": 1}], "guest": [100, {"enlightenment_tea": 1}]}
	var bad := []
	for rank in want:
		var l := mk("Qingxu Sect", rank)
		Allowance.start(l)
		l.world.flags["beat_bully"] = true
		l.c.day += 29.0
		if Allowance.waiting(l) != 0 or Allowance.collect(l).text != "":
			bad.append(rank + " early")
		l.c.day += 1.0
		var st := l.c.spirit_stones
		var before: Dictionary = l.c.items.duplicate()
		Allowance.collect(l)
		if l.c.spirit_stones - st != int(want[rank][0]) or Allowance.waiting(l) != 0:
			bad.append(rank + " stones")
		for id in ["qi_gathering", "tempering_herbs", "enlightenment_tea"]:
			if int(l.c.items.get(id, 0)) - int(before.get(id, 0)) != int((want[rank][1] as Dictionary).get(id, 0)):
				bad.append(rank + " " + id)
	check(bad.is_empty(), "each rank's monthly allowance, from the 30th day %s" % str(bad))
	var a := mk("Qingxu Sect", "inner")
	Allowance.start(a)
	a.c.day += 200.0
	var st := a.c.spirit_stones
	check(Allowance.waiting(a) == 3, "at most three months wait")
	a.c.location = "qinghe_city"
	check(Allowance.collect(a).text == "" and a.c.spirit_stones == st, "collected at your hall only")
	a.c.location = "qingxu_sect"
	Allowance.collect(a)
	check(a.c.spirit_stones == st + 120 and Allowance.waiting(a) == 0, "three months paid, the rest lost")
	a.c.day += 10.0
	check(Allowance.waiting(a) == 1, "the part month keeps counting (day 180 → 210)")
	var s := mk("Qingxu Sect", "outer")
	s.c.root = {"elements": {"metal": 90}, "fused": []}
	check(Allowance.amount(s, 2).stones == 46 and Allowance.amount(s, 2).items.qi_gathering == 2, "a single root shown to the sect adds 50%% to the stones")
	s.c.shown_root = 2
	check(Allowance.amount(s, 2).stones == 30, "not while it is hidden")
	var j := mk("", "none", 9, "qinghe_city")
	check(Allowance.waiting(j) == 0, "no sect, no allowance")
	j.c.day = 500.0
	j.c.location = "qingxu_sect"
	SectExam.exam_result(j, 1)
	check(Allowance.waiting(j) == 0 and is_equal_approx(float(j.c.flags.allowance_from), 500.0), "counted from the day you join")

# ---------------------------------------------------------------- the collector at the door
func _bully() -> void:
	var a := mk("Qingxu Sect", "servant", 11)
	Allowance.start(a)
	a.c.day += 30.0
	check(Allowance.collect(a).bully, "the first collection as a servant brings him")
	var n := 0
	for i in 600:
		a.c.day += 30.0
		if Allowance.collect(a).bully:
			n += 1
	check(n > 55 and n < 130, "after that about 15%% of the time (%d / 600)" % n)
	a.world.flags["beat_bully"] = true
	var back := false
	for i in 100:
		a.c.day += 30.0
		back = back or Allowance.collect(a).bully
	check(not back, "never again once beaten")
	var inner := mk("Qingxu Sect", "inner", 12)
	Allowance.start(inner)
	inner.c.day += 30.0
	check(not Allowance.collect(inner).bully, "he leaves inner disciples alone")
	for case in [["Pay him", 1.0, 10.0, -3, false], ["“Protection", 1.0, 10.0, 0, true], ["“Protection", 0.0, 10.0, -5, false], ["Turn round", 1.0, 30.0, 0, true]]:
		var l := mk("Qingxu Sect", "outer", 13)
		l.c.spirit_stones = 20
		l.c.attrs["charm"] = case[2]
		p.auto_win = case[1]
		p.play(l, "allowance_bully", Callable())
		check(_press(String(case[0]).replace("“", "\"")) and l.c.spirit_stones == 20 + int(case[3]) and bool(l.world.flags.get("beat_bully", false)) == case[4], "bully: %s (win %d) → %d stones, beaten %s" % [case[0], int(case[1]), 20 + int(case[3]), str(case[4])])
	p.auto_win = 1.0

# ---------------------------------------------------------------- promotions
func _promotions() -> void:
	var a := mk("Qingxu Sect", "outer", 21)
	a.c.contribution = 299
	a.c.layer = 9
	check(not MissionHall.can_take_exam(a) and MissionHall.exam_needs(a).contains("299 / 300"), "inner: 300 contribution")
	a.c.contribution = 300
	a.c.layer = 8
	check(not MissionHall.can_take_exam(a) and MissionHall.exam_needs(a).contains("9th Layer"), "inner: 9th Layer")
	a.c.layer = 9
	check("inner gate" in MissionHall.saving_text(a) and "/ 300" in MissionHall.saving_text(a), "the Exchange says what you are saving for")
	check(MissionHall.can_take_exam(a) and MissionHall.next_promotion(a).event == "inner_exam", "then the inner gate opens")
	p.auto_win = 0.0
	p.play(a, "inner_exam", Callable())
	_press("\"My friend")
	var sat := float(a.c.flags.promo_tried.inner_exam)
	check(a.c.rank == "outer" and MissionHall.wait_days(a) > 0 and not MissionHall.can_take_exam(a), "lost: still outer, and must wait")
	a.c.day = sat + 29.0
	check(MissionHall.wait_days(a) == 1, "one day left")
	a.c.day += 1.0
	p.auto_win = 1.0
	p.play(a, "inner_exam", Callable())
	_press("\"The one the sect needs")
	check(a.c.rank == "inner" and a.c.contribution == 300 and _text().contains("inner disciple") and _text().contains("40 spirit stones"), "passed: inner disciple, contribution not spent, the allowance read out")
	a.c.contribution = 600
	check(not MissionHall.can_take_exam(a) and MissionHall.exam_needs(a).contains("Foundation"), "core: Foundation Establishment")
	a.c.realm = 2
	a.c.layer = 0
	a.c.contribution = 599
	check(not MissionHall.can_take_exam(a), "core: 600 contribution")
	a.c.contribution = 600
	p.play(a, "core_ceremony", Callable())
	_press("Say nothing")
	check(a.c.rank == "core" and a.c.standing() == "Qingxu Sect · core disciple" and _text().contains("100 spirit stones") and a.has_sect_store() and a.c.contribution == 600, "a core disciple")
	check(MissionHall.saving_text(a) == "", "a core disciple saves for nothing")
	check(MissionHall.next_promotion(a).is_empty() and MissionHall.rank_up(a) == "" and a.c.rank == "core", "and no further")
	var g := mk("Qingxu Sect", "guest", 22)
	check(MissionHall.next_promotion(g).is_empty() and MissionHall.rank_up(g) == "" and g.c.rank == "guest", "a guest elder has no ladder; rank never falls")
	for rank in ["inner", "core", "guest"]:
		var l := mk("Qingxu Sect", rank, 23)
		MissionHall.promote(l)
		check(l.c.rank == rank, "the outer examination does not lower a %s" % rank)
	var s := mk("Xuanji Sect", "servant", 24)
	s.c.contribution = 100
	s.c.layer = 5
	p.auto_win = 0.0
	check(MissionHall.can_take_exam(s), "servant: 100 contribution and 5th Layer")
	p.play(s, "outer_exam", Callable())
	_press("Step onto")
	sat = float(s.c.flags.promo_tried.outer_exam)
	check(MissionHall.wait_days(s) > 0 and s.c.rank == "servant", "a lost outer examination waits 30 days too")
	s.c.day = sat + 30.0
	p.auto_win = 1.0
	p.play(s, "outer_exam", Callable())
	_press("Not yet")
	check(MissionHall.wait_days(s) == 0, "walking away without fighting costs nothing")
	p.play(s, "outer_exam", Callable())
	_press("Step onto")
	while _live().size() > 0 and String(_live()[0].text) != "Continue":
		_live()[0].pressed.emit()
	check(s.c.rank == "outer", "then passed")

# ---------------------------------------------------------------- outsiders
func _outsiders() -> void:
	var a := mk("", "none", 31, "qinghe_city")
	a.c.location = "qingxu_sect"
	check(MissionHall.gate_sect(a) == "" and MissionHall.board(a).is_empty(), "at 20 or younger the gate has no tasks")
	a.c.birth_day = -25.0 * 360.0
	check(MissionHall.gate_sect(a) == "Qingxu Sect", "past 20 and without a sect: tasks at the gate")
	a.c.realm = 2
	check(MissionHall.gate_sect(a) == "", "not after Foundation")
	a.c.realm = 1
	var bd := MissionHall.board(a)
	check(bd.size() == 4 and bd.all(func(m): return m.kind == "trip" and int(m.cp) == 0), "four trips, stones only")
	var t: Dictionary = MissionHall.TRIPS
	check(bd.all(func(m): return m.trip == "letter" or int(m.stones) == roundi(int(t[m.trip].stones) / 2.0)), "half pay")
	check(MissionHall.board(a) == bd, "the same notices for a month")
	for i in 3:
		a.c.location = "qingxu_sect"
		a.c.day += 31.0
		var m: Dictionary = MissionHall.board(a)[0]
		check(MissionHall.accept(a, int(m.id)), "outsider takes a task %d" % (i + 1))
		var act: Dictionary = MissionHall.data(a).active[0]
		a.c.location = String(act.dest)
		p.play(a, "task_" + String(act.trip), Callable())
		while _live().size() > 0 and String(_live()[0].text) != "Continue":
			_live()[0].pressed.emit()
		check(MissionHall.data(a).active[0].ready and _text().contains("the Qingxu Sect hall"), "the scene readies it and names the hall")
		a.c.location = "qingxu_sect"
		check(not MissionHall.late_open(a), "no robe before the third hand-in")
		check(MissionHall.hand_in(a, int(act.id)) != "" and a.c.contribution == 0, "paid at the gate, no contribution")
	check(MissionHall.done_for(a, "Qingxu Sect") == 3 and MissionHall.late_open(a), "after three, the steward has a robe")
	a.c.location = "xuanji_sect"
	check(not MissionHall.late_open(a) and MissionHall.late_enter(a) == "", "only at that sect")
	a.c.location = "qingxu_sect"
	p.play(a, "late_join", Callable())
	_press("\"I only came")
	check(a.c.sect == "" and MissionHall.late_open(a), "refused: the offer stays")
	var items: Dictionary = a.c.items.duplicate()
	var st := a.c.spirit_stones
	p.play(a, "late_join", Callable())
	_press("Put on the robe")
	check(a.c.sect == "Qingxu Sect" and a.c.rank == "outer" and a.c.items == items and a.c.spirit_stones == st and a.c.caves.has("qingxu_sect") and Allowance.waiting(a) == 0 and a.c.flags.has("allowance_from") and _text().contains("outer disciple"), "late join: outer disciple, a room, no joining gift")
	var x := mk("", "none", 32, "puppet_village")
	x.c.location = "xuesha_sect"
	x.c.birth_day = -30.0 * 360.0
	MissionHall.data(x)["done_for"] = {"Xuesha Sect": 3}
	MissionHall.late_enter(x)
	check(x.c.sect == "Xuesha Sect" and x.c.flags.sutra_blood, "Xuesha teaches its sutra to late joiners too")

# ---------------------------------------------------------------- an old save
func _old_save() -> void:
	var l := mk("Qingxu Sect", "servant", 41)
	l.c.day = 400.0
	l.c.contribution = 64
	var old := {"board": [{"id": 9, "kind": "deliver", "dest": "wanbao_city", "need": 1, "have": 0, "cp": 9, "stones": 9, "days": 20, "title": "Old notice"}],
		"board_day": 399.0, "next_id": 20, "bought": {"quarters": true}, "active": [
			{"id": 11, "kind": "deliver", "dest": "willow_ferry", "need": 1, "have": 0, "cp": 11, "stones": 11, "days": 16, "title": "Deliver a sealed letter to Willow Ferry", "deadline": 420.0},
			{"id": 12, "kind": "hunt", "ground": "hills", "beast": "boar", "need": 3, "have": 1, "cp": 18, "stones": 15, "days": 30, "title": "Cull", "deadline": 430.0},
			{"id": 13, "kind": "gather", "mat": "Iron Tusk", "need": 2, "have": 0, "cp": 10, "stones": 6, "days": 45, "title": "Bring", "deadline": 440.0},
			{"id": 14, "kind": "escort", "dest": "qinghe_city", "need": 1, "have": 0, "cp": 22, "stones": 19, "days": 14, "title": "Escort", "deadline": 420.0}]}
	l.world["missions"] = old
	l.c.flags.erase("allowance_from")
	SaveSystem.save("test_tasks", {"life": l.to_dict(), "world": {}, "characters": []})
	var b := Life.load_life("test_tasks")
	check(b.c.contribution == 64 and b.c.rank == "servant" and is_equal_approx(float(b.c.flags.allowance_from), 400.0) and Allowance.waiting(b) == 0, "an old servant keeps contribution; the allowance counts from the load")
	var bd := MissionHall.board(b)
	check(MissionHall.data(b).active.size() == 4 and bd.size() == 4 and not bd.any(func(m): return String(m.title) == "Old notice"), "old missions stay, old notices are redrawn")
	check(MissionHall.data(b).bought.quarters and not MissionHall.journal(b).is_empty(), "bought goods stay bought, the journal reads")
	b.c.location = "willow_ferry"
	var arr := MissionHall.on_arrive(b)
	check((arr.lines as Array).size() == 1 and b.c.contribution == 75, "an old letter is paid on arrival, as promised")
	MissionHall.on_fight(b, {"fight": "hunt:hills", "kills": {"boar": 2}})
	b.c.materials["Iron Tusk"] = 2
	b.c.location = "qinghe_city"
	check(String(MissionHall.on_arrive(b).event) == "mission_escort", "an old escort still ends in its fight")
	p.play(b, "mission_escort", Callable())
	_press("Stand in front")
	b.c.location = "qingxu_sect"
	for id in [12, 13, 14]:
		check(MissionHall.hand_in(b, id) != "", "old mission %d is handed in" % id)
	check(b.c.contribution == 75 + 18 + 10 + 22 and MissionHall.data(b).active.is_empty(), "and pays what it promised")
