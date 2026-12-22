extends SceneTree
## M1b.2c 2.3: the sect Mission Hall 任务堂, contribution points 贡献点, servant chores and promotion, and the
## Contribution Exchange (your answers 2026-12-22: pay = contribution + some stones; a missed deadline −10;
## an exchange of sect-only goods; promotion at 100 contribution + Qi Condensation 5 + the examination).
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_missions")

func fight(l: Life, id: String, won: bool, kills := {}) -> Array:
	return l.apply_fight({"fight": id, "result": "victory" if won else "defeat", "kills": kills, "spirit_stones": 0, "cores": 0, "hp_frac": 0.8})

func _press(p: EventPanel, prefix: String) -> bool:
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and not (b as Button).disabled and String(b.text).begins_with(prefix):
			b.pressed.emit()
			return true
	return false

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	GameSettings.load_once()
	var p := EventPanel.new()
	p.auto = true
	p.auto_win = 1.0
	root.add_child(p)
	await process_frame

	# ---- who has a hall
	var q := mk("qingxu", 1)
	var w := mk("wanderer", 2)
	var x := mk("xuanji", 3)
	check(MissionHall.hall_here(q) and MissionHall.hall_here(x) and not MissionHall.hall_here(w), "your sect's Mission Hall is at your sect; a Wanderer has none")
	x.c.location = "qingxu_sect"
	check(not MissionHall.hall_here(x), "another sect's hall does not serve you")
	x.c.location = "xuanji_sect"

	# ---- servant tasks (M1b.3 D: trips replace the chores) and promotion
	check(MissionHall.is_servant(q) and MissionHall.board(q).size() == 4 and MissionHall.board(q).all(func(m): return String(m.kind) == "trip"), "a servant disciple reads trip notices only")
	q.c.contribution = 8
	check(not MissionHall.can_take_exam(q) and MissionHall.exam_needs(q).contains("8 / 100 contribution") and MissionHall.exam_needs(q).contains("Qi Condensation, 5th Layer"), "the examination needs 100 contribution and Qi Condensation 5")
	q.c.contribution = 100
	check(not MissionHall.can_take_exam(q), "100 contribution alone is not enough below Qi Condensation 5")
	q.c.layer = 5
	check(MissionHall.can_take_exam(q) and not q.has_sect_store(), "with both the examination opens (the sect store is still closed)")
	p.play(q, "outer_exam", func(): pass)
	_press(p, "Step onto the training ground")
	var locked := 0
	for b in p.choices_box.get_children():
		if b is Button and (b as Button).disabled and String(b.text).contains("Dao Heart 20"):
			locked += 1
	check(locked == 1, "the examination's question is gated by Dao Heart 20 (locked at 15)")
	_press(p, "Say that you do not want")
	_press(p, "Continue")
	check(q.c.rank == "outer" and q.has_sect_store() and not MissionHall.board(q).is_empty(), "passing makes you an outer disciple: the sect store and the mission board open")
	var q2 := mk("qingxu", 4)
	q2.c.contribution = 100
	q2.c.layer = 6
	p.auto_win = 0.0
	p.play(q2, "outer_exam", func(): pass)
	_press(p, "Step onto the training ground")
	_press(p, "Continue")
	check(q2.c.rank == "servant" and q2.c.injury_days > 0.0 and q2.c.contribution == 100, "losing the test fight: still a servant, injured, contribution kept")
	p.auto_win = 1.0

	# ---- the board
	var bd := MissionHall.board(x)
	var kinds := {}
	for m in bd:
		kinds[String(m.kind)] = true
	check(bd.size() == 4 and bd.all(func(m): return int(m.cp) > 0 and int(m.stones) > 0 and int(m.days) > 0), "the board offers 4 notices, each paying contribution and some stones")
	var ids_before := bd.map(func(m): return int(m.id))
	x.pass_time(31.0)
	var bd2 := MissionHall.board(x)
	check(bd2.size() == 4 and not bd2.any(func(m): return ids_before.has(int(m.id))), "the board refreshes after a month")
	var g_bad := 0
	var gx := mk("xuanji", 21)
	for k in 12:
		gx.pass_time(31.0)
		for m in MissionHall.board(gx):
			if String(m.kind) == "gather" and String(m.mat) == "Thunder Feather":
				g_bad += 1
			if String(m.kind) == "hunt" and String(m.ground) == "cliffs":
				g_bad += 1
	check(g_bad == 0, "at Qi Condensation 1 the board never asks for Thunder Cliffs hawks or their feathers")
	bd2 = MissionHall.board(x).duplicate()
	check(MissionHall.accept(x, int(bd2[0].id)) and MissionHall.accept(x, int(bd2[1].id)) and not MissionHall.accept(x, int(bd2[0].id)) and not MissionHall.can_accept(x), "you may hold two missions at once")
	MissionHall.data(x).active.clear()

	# ---- kinds of missions, completed by hand
	var mid := 900
	var add := func(l: Life, m: Dictionary) -> Dictionary:
		mid += 1
		m["id"] = mid
		m["have"] = 0
		m["deadline"] = l.c.day + 30.0
		MissionHall.data(l).active.append(m)
		return m
	add.call(x, {"kind": "hunt", "ground": "beast_garden", "beast": "boar", "need": 3, "cp": 18, "stones": 15, "days": 30, "title": "Cull 3 iron-hide boars"})
	var cp0 := x.c.contribution
	var st0 := x.c.spirit_stones
	var l1 := fight(x, "hunt:beast_garden", true, {"boar": 2, "hawk": 1})
	check(l1.any(func(s): return String(s).contains("2 of 3")) and x.c.contribution == cp0, "a hunt counts only its beast on its ground (2 of 3 boars)")
	fight(x, "hunt:ravine", true, {"boar": 5})
	check(x.c.contribution == cp0, "kills on another ground do not count")
	var l2 := fight(x, "hunt:beast_garden", true, {"boar": 1})
	check(x.c.contribution == cp0 and l2.any(func(s): return String(s).contains("Return to the hall")) and MissionHall.ready_to_hand_in(x, MissionHall.data(x).active[0]), "the third boar finishes the hunt: hand it in at the hall")
	check(MissionHall.hand_in(x, int(MissionHall.data(x).active[0].id)).begins_with("Task complete") and x.c.contribution == cp0 + 18 and x.c.spirit_stones >= st0 + 15 and MissionHall.data(x).active.is_empty(), "handed in: +18 contribution and stones")
	add.call(x, {"kind": "gather", "mat": "Spirit Ape Hide", "need": 3, "cp": 15, "stones": 9, "days": 45, "title": "Bring 3 × Spirit Ape Hide"})
	x.c.materials["Spirit Ape Hide"] = 2
	var gm: Dictionary = MissionHall.data(x).active[0]
	check(not MissionHall.ready_to_hand_in(x, gm) and MissionHall.hand_in(x, int(gm.id)) == "", "gathering cannot be handed in short")
	x.c.materials["Spirit Ape Hide"] = 4
	var cp1 := x.c.contribution
	check(MissionHall.hand_in(x, int(gm.id)).begins_with("Task complete") and int(x.c.materials["Spirit Ape Hide"]) == 1 and x.c.contribution == cp1 + 15, "handing in uses up the hides and pays")
	add.call(x, {"kind": "deliver", "dest": "cloudmist_town", "need": 1, "cp": 11, "stones": 11, "days": 16, "title": "Deliver a sealed letter to Cloudmist Town"})
	x.travel_leg("cloudmist_town")
	var arr := MissionHall.on_arrive(x)
	check((arr.lines as Array).size() == 1 and String(arr.event) == "" and MissionHall.data(x).active.is_empty(), "a letter taken before part D is still paid on arrival")
	add.call(x, {"kind": "escort", "dest": "cloudmist_town", "need": 1, "cp": 23, "stones": 21, "days": 16, "title": "Escort a sect caravan to Cloudmist Town"})
	check(String(MissionHall.on_arrive(x).event) == "mission_escort", "an escort ends in the caravan's last-stretch fight")
	var cp2 := x.c.contribution
	p.play(x, "mission_escort", func(): pass)
	_press(p, "Stand in front of the carts")
	var esc_txt := p.prose.get_parsed_text()
	_press(p, "Continue")
	check(x.c.contribution == cp2 and esc_txt.contains("Return to the hall") and MissionHall.data(x).active[0].ready, "winning the escort fight readies the task")
	x.c.location = "xuanji_sect"
	check(MissionHall.hand_in(x, int(MissionHall.data(x).active[0].id)) != "" and x.c.contribution == cp2 + 23, "and the hall pays it")
	x.c.location = "cloudmist_town"
	add.call(x, {"kind": "escort", "dest": "cloudmist_town", "need": 1, "cp": 23, "stones": 21, "days": 16, "title": "Escort a sect caravan to Cloudmist Town"})
	var cp3 := x.c.contribution
	p.auto_win = 0.0
	p.play(x, "mission_escort", func(): pass)
	_press(p, "Stand in front of the carts")
	_press(p, "Continue")
	p.auto_win = 1.0
	check(x.c.contribution == cp3 - 10 and MissionHall.data(x).active.is_empty(), "losing the caravan fails the mission (−10)")

	# ---- deadlines
	x.c.contribution = 4
	var late: Dictionary = add.call(x, {"kind": "deliver", "dest": "wanbao_city", "need": 1, "cp": 30, "stones": 30, "days": 5, "title": "Deliver a sealed letter to Wanbao City"})
	late["deadline"] = x.c.day + 5.0
	x.pass_time(6.0)
	var news := x.take_news()
	check(MissionHall.data(x).active.is_empty() and x.c.contribution == 0 and news.any(func(s): return String(s).contains("ran out of time")), "a missed deadline fails the mission: −10 contribution, never below 0, with a notice")

	# ---- the Contribution Exchange
	x.c.location = "xuanji_sect"
	x.c.contribution = 600
	var tea0 := int(x.c.items.get("foundation_pill", 0))
	check(MissionHall.buy(x, "foundation_pill") != "" and int(x.c.items.foundation_pill) == tea0 + 1 and x.c.contribution == 480, "a Foundation Pill for 120 contribution")
	var nm0 := x.c.manuals.size()
	check(MissionHall.buy(x, "manual").contains("Finger Art") and x.c.manuals.size() == nm0 + 1 and String(x.c.manuals[-1].grade) == "spirit", "the Xuanji inheritance manual is a spirit-grade Finger Art")
	check(MissionHall.buy(x, "manual") == "" and MissionHall.exchange_block(x, MissionHall.exchange(x).filter(func(e): return e.id == "manual")[0]) == "already taken", "the manual can be taken once")
	var cave_q := float(x.c.caves.get("xuanji_sect", {}).get("qi", 0.0))
	check(cave_q > 0.0 and MissionHall.buy(x, "quarters") != "" and is_equal_approx(float(x.c.caves.xuanji_sect.qi), 1.2), "better quarters raise your sect cave to qi 1.2 (was %.1f)" % cave_q)
	check(not MissionHall.exchange(x).any(func(e): return e.id == "marrow_pill") and MissionHall.exchange(mk("xuesha", 9)).any(func(e): return e.id == "marrow_pill"), "the Marrow-Setting Pill is on the Xuesha exchange only")
	x.c.contribution = 10
	check(MissionHall.buy(x, "soul_jade") == "" and x.c.contribution == 10, "you cannot buy past your contribution")

	# ---- saves keep contribution and missions
	x.c.contribution = 77
	add.call(x, {"kind": "deliver", "dest": "wanbao_city", "need": 1, "cp": 30, "stones": 30, "days": 40, "title": "Deliver a sealed letter to Wanbao City"})
	var back := Life.from_dict(x.to_dict(), "test_missions")
	check(back.c.contribution == 77 and (MissionHall.data(back).active as Array).size() == 1, "contribution and missions survive a save")
	# ---- M1b.2c 2.10d: every Exchange good, giving up a caravan, a Wanderer's promotion
	var v := mk("xuesha", 62)
	v.c.contribution = 500
	var bought := []
	for id in ["enlightenment_tea", "soul_jade", "pure_heart_pill", "marrow_pill"]:
		if MissionHall.buy(v, id) != "" and int(v.c.items.get(id, 0)) >= 1:
			bought.append(id)
	check(bought.size() == 4 and v.c.contribution == 500 - 60 - 60 - 70 - 40, "tea, soul jade, Pure Heart and Marrow-Setting Pills can all be bought (%s)" % str(bought))
	var g := mk("xuanji", 63)
	g.c.location = "cloudmist_town"
	g.c.contribution = 30
	MissionHall.data(g).active.append({"id": 1, "kind": "escort", "dest": "cloudmist_town", "need": 1, "have": 0, "cp": 23, "stones": 21, "days": 16, "title": "Escort", "deadline": g.c.day + 30.0})
	p.play(g, "mission_escort", func(): pass)
	_press(p, "Give up the carts")
	_press(p, "Continue")
	check(g.c.contribution == 20 and MissionHall.data(g).active.is_empty(), "giving up the carts fails the escort (−10)")
	var wn := 0
	for loc in ["xuanji_sect", "xuesha_sect"]:
		var n := mk("wanderer", 64 + wn)
		n.c.location = loc
		SectExam._enter(n, loc, "servant")
		n.c.contribution = 100
		n.c.layer = 5
		var ready := MissionHall.hall_here(n) and MissionHall.can_take_exam(n)
		var sect := n.c.sect
		p.auto_win = 0.0
		p.play(n, "outer_exam", func(): pass)
		_press(p, "Step onto the training ground")
		_press(p, "Continue")
		var lost := n.c.rank == "servant"
		n.c.day += MissionHall.PROMOTE_WAIT   # M1b.3 D: the next try is 30 days off
		p.auto_win = 1.0
		p.play(n, "outer_exam", func(): pass)
		_press(p, "Step onto the training ground")
		_press(p, "Say that you do not want")
		_press(p, "Continue")
		check(ready and lost and n.c.rank == "outer" and n.c.sect == sect, "a Wanderer who joined the %s as a servant loses, then passes the promotion exam" % sect)
		wn += 1
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_missions.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
