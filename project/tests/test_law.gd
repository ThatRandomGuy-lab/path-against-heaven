extends SceneTree
## DESIGN/28 d: the law of Qinghe City and the city's work. Run: godot --headless -s res://tests/test_law.gd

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

func new_life(sd: int, infamy := 0.0) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var c := Cultivator.create("Lin Mo", "male", "qinghe_city", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, sd, "test_law")
	c.location = "qinghe_city"
	c.day += 300.0
	c.spirit_stones = 1000
	c.infamy = infamy
	return l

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
	_steps()
	var p := EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame
	_gate(p)
	_jobs(p)
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_law.json"))
	print("PASS %d checks" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _steps() -> void:
	for row in [[0.0, 0, ""], [29.0, 0, ""], [30.0, 1, ""], [59.0, 1, ""], [60.0, 2, "city_fine"], [99.0, 2, "city_fine"], [100.0, 3, "city_arrest"], [240.0, 3, "city_arrest"]]:
		var l := new_life(1, row[0])
		check(CityLaw.level(l) == row[1] and CityLaw.at_gate(l) == row[2], "infamy %d: step %d, the gate says '%s'" % row)
		check(String(Director.arrival(l).event) == row[2], "arriving with infamy %d starts it" % row[0])
		check(CityLaw.standing(l) != "", "the hall can tell you")
		l.c.location = "willow_ferry"
		check(CityLaw.at_gate(l) == "", "other places have their own worries")
	var good := new_life(2)
	var bad := new_life(2, 45.0)
	check(bad.price("healing_pill", "qinghe") == roundi(66 * bad.charm_mult()) and good.price("healing_pill", "qinghe") == roundi(60 * good.charm_mult()), "a bad name pays a tenth more for a pill")
	check(bad.gear_price("weapon_mortal", "qinghe") == roundi(66 * bad.charm_mult()), "and for a sword")
	check(Prices.tag(bad, "healing_pill", "qinghe").contains("your") and Prices.tag(good, "healing_pill", "qinghe") == "", "and the price says why")
	check(Prices.tag(bad, "weapon_spirit", "qinghe", true) == "", "selling never blames your name")
	for s in ["willow", "cloudmist", "wanbao"]:
		check(CityLaw.markup(bad, s) == 1.0, s + " does not care")
	check(bad.gear_value("weapon_spirit", "qinghe") == good.gear_value("weapon_spirit", "qinghe"), "what you sell brings the same")
	for q in Town.folk(bad, "qinghe_city"):
		var said := Town.talk(bad, q)
		check((said == [CityLaw.COLD[q.trait]]) != CityLaw.WARM.has(q.role), "%s (%s) %s" % [q.name, q.role, "talks as always" if CityLaw.WARM.has(q.role) else "says little"])
	for r in CityLaw.WARM:
		check(Town.ROLES.has(r), r + " is somebody")
	for t in Town.TRAITS:
		check(CityLaw.COLD.has(t), "a cold answer for " + t)

func _gate(p: EventPanel) -> void:
	var l := new_life(3, 70.0)
	p.play(l, "city_fine", func(): pass)
	_press(p, "Pay the fine: 70")
	check(l.c.spirit_stones == 930 and l.c.infamy == 70.0, "a stone for each point; the name stays")
	check(CityLaw.at_gate(l) == "", "then the gate is open")
	l.c.day += 59.0
	check(CityLaw.at_gate(l) == "", "for two months")
	l.c.day += 2.0
	check(CityLaw.at_gate(l) == "city_fine", "and then they ask again")
	var poor := new_life(4, 70.0)
	poor.c.spirit_stones = 12
	p.play(poor, "city_fine", func(): pass)
	check(p.choices_box.get_children().any(func(b): return b is Button and not b.is_queued_for_deletion() and b.disabled and b.text.contains("Pay the fine")), "whoever has too little cannot pay in full")
	_press(p, "Turn out your purse")
	check(poor.c.spirit_stones == 0 and CityLaw.at_gate(poor) == "", "they take what there is, never more")
	var got := {}
	for sd in 40:
		var h := new_life(sd + 10, 80.0)
		p.play(h, "city_fine", func(): pass)
		_press(p, "by the harbour")
		got[1000 - h.c.spirit_stones] = int(got.get(1000 - h.c.spirit_stones, 0)) + 1
		check(CityLaw.at_gate(h) == "", "either way you are in")
	check(got.size() == 2 and got.has(0) and got.has(120), "by the harbour: nothing, or half as much again (%s)" % str(got))
	# ---- the arrest
	var a := new_life(5, 120.0)
	p.play(a, "city_arrest", func(): pass)
	_press(p, "Press 240 spirit stones")
	check(a.c.spirit_stones == 760 and a.c.infamy == 120.0 and CityLaw.at_gate(a) == "", "double the fine buys two months")
	var b := new_life(6, 120.0)
	b.c.spirit_stones = 100
	p.play(b, "city_arrest", func(): pass)
	check(_labels(p).any(func(t): return String(t).contains("You need 240") or String(t).contains("Buy your way in")), "too poor to buy the captain")
	b.c.gear["weapon_earth"] = 1
	var day := b.c.day
	_press(p, "Hold out your hands")
	check(b.c.spirit_stones == 50 and b.c.infamy > 75.0 and b.c.infamy <= 80.0 and b.c.day == day + 60.0 and int(b.c.gear.weapon_earth) == 1, "the cells: 60 days, half the stones, infamy −40, never your gear")
	var charm := new_life(7, 120.0)
	charm.c.attrs.charm = 40.0
	p.play(charm, "city_arrest", func(): pass)
	_press(p, "Laugh")
	check(charm.c.spirit_stones == 1000 and CityLaw.at_gate(charm) == "", "Charm 25 talks you in")
	for won in [true, false]:
		p.auto_win = 1.0 if won else 0.0
		var f := new_life(8, 120.0)
		p.play(f, "city_arrest", func(): pass)
		_press(p, "Fight")
		if won:
			check(f.c.infamy == 135.0 and f.c.spirit_stones == 1000 and CityLaw.at_gate(f) == "", "winning: in, but the name is worse")
		else:
			check(f.c.spirit_stones == 500 and f.c.infamy < 81.0, "losing: the cells")
	var away := 0
	for sd in 40:
		p.auto_win = 1.0
		var r := new_life(sd + 60, 110.0)
		p.play(r, "city_arrest", func(): pass)
		_press(p, "Run")
		away += int(r.c.location == "willow_ferry")
		check(r.c.location == "qinghe_city" or CityLaw.at_gate(r) == "", "running ends at Willow Ferry")
		if r.c.location == "willow_ferry":
			r.c.location = "qinghe_city"
			check(CityLaw.at_gate(r) == "city_arrest", "and next time they are still there")
	check(away > 10 and away < 30, "about half get away (%d of 40)" % away)
	var saved := Life.from_dict(JSON.parse_string(JSON.stringify(a.to_dict())), "test_law")
	check(CityLaw.at_gate(saved) == "" and CityLaw.standing(saved) == CityLaw.standing(a), "a save remembers that you paid")

func _jobs(p: EventPanel) -> void:
	for id in CityLaw.JOBS:
		var j: Dictionary = CityLaw.JOBS[id]
		check(float(j.infamy) >= 5.0 and float(j.infamy) <= 15.0 and Director.index().has(j.event), id + " mends 5 to 15 and has its event")
		var l := new_life(9, 50.0)
		check(CityLaw.job_start(l, id) == j.event and CityLaw.job_start(l, id) == "" and CityLaw.job_wait(l, id) == 30, id + ": once a month")
		l.c.day += 30.0
		check(CityLaw.job_wait(l, id) == 0, id + ": then again")
		check(CityLaw.job_text(l, id).contains("infamy −%d" % roundi(j.infamy)), id + " says what it mends")
		check(not CityLaw.job_text(new_life(9), id).contains("infamy"), id + " says nothing of it to an honest person")
	p.auto_win = 1.0
	var w := new_life(11, 50.0)
	var day := w.c.day
	p.play(w, "city_wall", func(): pass)
	_press(p, "Work like everybody else")
	check(w.c.day == day + 20.0 and w.c.infamy <= 35.0 and w.c.infamy > 33.0 and w.c.spirit_stones == 1000, "the river wall: twenty days, −15, no pay (%.1f)" % w.c.infamy)
	var r := new_life(12, 50.0)
	p.play(r, "city_road", func(): pass)
	_press(p, "Step over the rope")
	check(r.c.infamy == 40.0 and r.c.spirit_stones == 1030, "robbers beaten: 30 stones, −10")
	p.auto_win = 0.0
	var r2 := new_life(12, 50.0)
	p.play(r2, "city_road", func(): pass)
	_press(p, "Step over the rope")
	check(r2.c.infamy > 49.0 and r2.c.spirit_stones == 1000, "robbers not beaten: nothing")
	var seen := {}
	for sd in 30:
		var n := new_life(sd + 200, 50.0)
		p.play(n, "city_watch", func(): pass)
		var ls := _labels(p)
		if ls.any(func(t): return String(t).contains("let him run")):
			seen["rope"] = true
			_press(p, "Look at the moon" if sd % 2 == 0 else "let him run")
			check(n.c.spirit_stones == (1015 if sd % 2 == 0 else 1010) and (n.c.infamy > 50.0) == (sd % 2 == 0), "a bribe pays more and mends nothing")
		else:
			seen["quiet"] = true
			check(n.c.spirit_stones == 1010 and n.c.infamy <= 45.0, "ten quiet nights: 10 stones, −5")
	check(seen.size() == 2, "some nights are quiet, some are not")
