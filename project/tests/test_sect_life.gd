extends SceneTree
## M1b.2c 2.8 (your answers 2026-12-22): one sect-life event per start plus the Wanbao auction 拍卖会; no adult
## content; 3–4 choices each with a stat or talent option and Heavenly Eye hints.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_sect_life")

func set_attr(l: Life, a: String, v: float) -> void:
	l.c.attrs[a] = v
	l.c._mods_key = ""

func can_fire(l: Life, id: String) -> bool:
	return Director.candidates(l, "enter").any(func(x): return String(x[0]) == id)

func _labels(p: EventPanel) -> Array:
	return p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion()).map(func(b): return String(b.text))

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
	var dark0 := GameSettings.dark
	var p := EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame

	var ids := ["qingxu_credit", "xuanji_garden", "xuesha_tithe", "wanderer_grave", "wanbao_auction"]
	var idx := Director.index()
	check(ids.all(func(i): return idx.has(i)), "the five new events are in the index")
	check(ids.all(func(i): return not bool(idx[i].get("adult", false))), "none of them is adult")

	# ---- Qingxu servant
	var q := mk("qingxu", 1)
	q.c.location = "qingxu_sect"
	check(can_fire(q, "qingxu_credit"), "Qingxu servant: the stolen-credit event can fire")
	var w := mk("wanderer", 2)
	w.c.location = "qingxu_sect"
	check(not can_fire(w, "qingxu_credit"), "but not for a Wanderer visiting")
	set_attr(q, "comprehension", 21.0)
	Director.record(q, "qingxu_credit")   # as when the director picks it
	p.play(q, "qingxu_credit", func(): pass)
	check(_labels(p).size() >= 3, "3–4 choices")
	var cp0 := q.c.contribution
	check(_press(p, "Bring the steward"), "Comprehension 20: the tallies")
	_press(p, "Continue")
	check(q.c.contribution == cp0 + 15, "pay back the stolen contribution (+15)")
	check(not can_fire(q, "qingxu_credit"), "and it happens once")

	# ---- Xuanji outer
	var x := mk("xuanji", 3)
	x.c.location = "xuanji_sect"
	check(can_fire(x, "xuanji_garden"), "Xuanji disciple: the Beast Garden runaway can fire")
	set_attr(x, "charm", 23.0)
	var s0 := x.c.spirit_stones
	p.play(x, "xuanji_garden", func(): pass)
	check(_press(p, "Calm it"), "Charm 22 calms the ape")
	_press(p, "Continue")
	check(x.c.contribution == 15 and x.c.spirit_stones == s0 + 20, "+15 contribution and 20 stones")

	# ---- Xuesha inner: the tithe; captives only on the dark path
	var b := mk("xuesha", 4)
	b.c.location = "xuesha_sect"
	check(can_fire(b, "xuesha_tithe"), "Xuesha disciple: the blood tithe can fire")
	b.c.flags["captives"] = [World.captive_offer(b)]
	GameSettings.dark = false
	p.play(b, "xuesha_tithe", func(): pass)
	check(not _labels(p).any(func(s): return String(s).contains("captives")), "without the dark path there is no captive option")
	_press(p, "Fill the basin")
	_press(p, "Continue")
	check(b.c.contribution == 20 and b.c.injury_days > 0.0, "your own blood: +20 contribution, injured")
	GameSettings.dark = true
	p.play(b, "xuesha_tithe", func(): pass)
	check(_press(p, "Hand over one of your captives"), "on the dark path a captive may be handed over")
	_press(p, "Continue")
	check((b.c.flags.captives as Array).is_empty() and b.c.contribution == 50, "the captive is gone; +30 contribution")
	GameSettings.dark = dark0

	# ---- Wanderer: the grave
	var g := mk("wanderer", 5)
	g.c.location = "qinghe_outskirts"
	check(can_fire(g, "wanderer_grave"), "Wanderer: the grave behind the hut can fire")
	var m0 := g.c.manuals.size()
	p.play(g, "wanderer_grave", func(): pass)
	_press(p, "Rebury him")
	_press(p, "Continue")
	check(g.c.manuals.size() == m0 + 1, "reburying Old Gu: he teaches you a manual in a dream")
	var g2 := mk("qingxu", 6)
	g2.c.location = "qinghe_outskirts"
	check(not can_fire(g2, "wanderer_grave"), "it is the Wanderer's hut only")

	# ---- the Wanbao auction
	var a := mk("wanderer", 7)
	a.c.location = "wanbao_city"
	check(can_fire(a, "wanbao_auction"), "the auction can fire in Wanbao")
	a.c.spirit_stones = 300
	p.play(a, "wanbao_auction", func(): pass)
	_press(p, "Bid on the Foundation Pill")
	_press(p, "Continue")
	check(a.c.spirit_stones == 40 and int(a.c.items.get("foundation_pill", 0)) == 1, "a Foundation Pill for 260 (the market asks 300)")
	var e := mk("wanderer", 8)
	e.c.location = "wanbao_city"
	e.c.eye = {"id": "truth_eye", "stage": 0, "hidden": false}
	e.c._mods_key = ""
	e.c.spirit_stones = 200
	p.play(e, "wanbao_auction", func(): pass)
	_press(p, "Bid on the sealed box")
	_press(p, "Continue")
	check(int(e.c.items.get("soul_jade", 0)) == 2, "the Truth-Seeing Eye picks the sealed box: two Soul-Nourishing Jades")
	# ---- M1b.2c 2.10d: the three sect-life fights, won and lost
	for won in [true, false]:
		p.auto_win = 1.0 if won else 0.0
		var how := "won" if won else "lost"
		var fq := mk("qingxu", 31)
		fq.c.location = "qingxu_sect"
		p.play(fq, "qingxu_credit", func(): pass)
		_press(p, "Call him out")
		_press(p, "Continue")
		check(fq.c.contribution == (15 if won else 0) and (won or fq.c.injury_days > 0.0), "calling Zhao out, " + how)
		var fx := mk("xuanji", 32)
		fx.c.location = "xuanji_sect"
		var fxs := fx.c.spirit_stones
		p.play(fx, "xuanji_garden", func(): pass)
		_press(p, "Wrestle it down")
		_press(p, "Continue")
		check(fx.c.contribution == (12 if won else 0) and fx.c.spirit_stones == fxs + (20 if won else 0), "wrestling the garden ape, " + how)
		var fg := mk("wanderer", 33)
		fg.c.location = "qinghe_outskirts"
		var fgm := fg.c.manuals.size()
		p.play(fg, "wanderer_grave", func(): pass)
		_press(p, "Take the bundle")
		_press(p, "Continue")
		check(fg.c.manuals.size() == fgm + (1 if won else 0) and (won or fg.c.injury_days > 0.0), "taking Old Gu's bundle, " + how)
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_sect_life.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
