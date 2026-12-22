extends SceneTree
## M1b.2c 2.5: the Xuesha raids 血煞宗劫掠 (your answers 2026-12-22): every 3–5 years for 3 months (first 1.5–3
## years in), rumoured first; an undefended village burns (Willow Ferry's inn closed a year; a hut at Qinghe
## Outskirts ruined a month); slavers on the Qinghe roads; Puppet Village cages (buying only on the dark path);
## Xuesha disciples raid on their sect's side (raid missions, "Lead the raid").
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_raids")

func _press(p: EventPanel, prefix: String) -> bool:
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and not (b as Button).disabled and String(b.text).begins_with(prefix):
			b.pressed.emit()
			return true
	return false

func _labels(p: EventPanel) -> Array:
	return p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion()).map(func(b): return String(b.text))

## Run months until the raid reaches the stage (or give up after max_days).
func _until(l: Life, stage: String, max_days := 2400.0) -> bool:
	var stop := l.c.day + max_days
	while l.c.day < stop:
		l.c.day += 30.0
		World.month(l)
		if String(World.raid(l).get("stage", "")) == stage:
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

	# ---- the cycle
	var a := mk("wanderer", 1)
	var d0 := a.c.day
	World.month(a)
	var first := float(World.raid(a).next) - d0
	check(first >= 1.5 * 360.0 - 1.0 and first <= 3.0 * 360.0 + 1.0, "the first raid is due 1.5–3 years in (%.1f years)" % (first / 360.0))
	var r0: int = (a.world.rumours as Array).size()
	check(_until(a, "rumour") and a.world.rumours.size() > r0 and World.raid_rumoured(a), "it is rumoured first")
	check(_until(a, "active", 120.0) and World.raid_active(a), "then the raids begin")
	check(is_equal_approx(float(World.raid(a).end) - float(World.raid(a).start), 0.0) or float(World.raid(a).end) - a.c.day <= 90.0, "and last three months")
	# a Wanderer's hut at the Outskirts; defend Willow Ferry only
	a.c.location = "willow_ferry"
	check(World.raid_village_open(a), "Willow Ferry is open to the raid")
	World.defend_village(a, "willow_ferry")
	check(not World.raid_village_open(a), "once defended it is settled")
	check(_until(a, "", 120.0), "the raids end")
	check(not World.burned(a, "willow_ferry"), "a defended Willow Ferry keeps its inn")
	check(World.burned(a, "qinghe_outskirts"), "an undefended Qinghe Outskirts burns")
	a.c.location = "qinghe_outskirts"
	check(not a.c.caves.get("qinghe_outskirts", {}).is_empty() and a.cave_here().is_empty(), "the Wanderer's hut there is ashes for now")
	a.c.day += 31.0
	check(not a.cave_here().is_empty(), "and rebuilt a month later")
	var next := (float(World.raid(a).next) - a.c.day) / 360.0
	check(next >= 2.9 and next <= 5.0, "the next raid is 3–5 years off (%.1f)" % next)

	# ---- the village event, outsider
	var b := mk("wanderer", 2)
	World.raid(b).merge({"stage": "active", "end": b.c.day + 90.0, "count": 1}, true)
	b.c.location = "willow_ferry"
	check(Director.cond_ok(b, "raid_village()") and Director.candidates(b, "enter").any(func(x): return String(x[0]) == "raid_village"), "the village event can fire at Willow Ferry during a raid")
	p.auto_win = 1.0
	p.play(b, "raid_village", func(): pass)
	var lb := _labels(p)
	check(not lb.any(func(s): return String(s).begins_with("Lead the raid")), "an outsider cannot lead the raid")
	var st := b.c.spirit_stones
	_press(p, "Stand with")
	_press(p, "Continue")
	check(World.village_defended(b, "willow_ferry") and b.c.spirit_stones == st + 40, "winning saves the village (+40 stones)")
	check(not Director.candidates(b, "enter").any(func(x): return String(x[0]) == "raid_village"), "and it does not fire there again this raid")
	b.c.location = "qinghe_city"
	check(not Director.cond_ok(b, "raid_village()"), "not in a town that is not raided")

	# ---- the road
	b.c.location = "qinghe_city"
	check(Director.candidates(b, "travel").any(func(x): return String(x[0]) == "raid_road"), "slavers ambush the Qinghe roads during a raid")
	b.c.location = "wanbao_city"
	check(not Director.candidates(b, "travel").any(func(x): return String(x[0]) == "raid_road"), "but not outside the Qinghe Kingdom")

	# ---- Xuesha raid mission
	var x := mk("xuesha", 3)
	World.raid(x).merge({"stage": "active", "end": x.c.day + 90.0, "count": 1}, true)
	x.c.location = "xuesha_sect"
	GameSettings.dark = false   # DESIGN/17: leading a raid takes captives, so it lives behind the dark toggle
	check(not MissionHall.board(x).any(func(m): return String(m.kind) == "raid"), "without the dark path the Xuesha hall posts no raid mission")
	x.c.location = "willow_ferry"
	p.play(x, "raid_village", func(): pass)
	check(not _labels(p).any(func(s): return String(s).begins_with("Lead the raid")) and _labels(p).size() >= 2, "and a Xuesha disciple without it cannot lead the raid, but keeps the other choices")
	x.c.location = "xuesha_sect"
	GameSettings.dark = true
	MissionHall.data(x).merge({"board": [], "board_day": -999.0}, true)   # the board is drawn once; draw it again with the dark path on
	var bd := MissionHall.board(x)
	var rm: Array = bd.filter(func(m): return String(m.kind) == "raid")
	check(rm.size() == 1, "the Xuesha Mission Hall posts a raid mission (%s)" % (String(rm[0].title) if rm.size() > 0 else "none"))
	check(not Director.candidates(x, "travel").any(func(y): return String(y[0]) == "raid_road"), "Xuesha disciples are not ambushed by their own")
	MissionHall.accept(x, int(rm[0].id))
	x.c.location = String(rm[0].dest)
	check(String(MissionHall.on_arrive(x).event) == "raid_village", "arriving at the village plays the raid")
	var cp := x.c.contribution
	var inf := x.c.infamy
	p.play(x, "raid_village", func(): pass)
	check(_labels(p).any(func(s): return String(s).begins_with("Lead the raid")), "a Xuesha disciple may lead the raid")
	_press(p, "Lead the raid")
	_press(p, "Continue")
	check(x.c.contribution == cp + 40 and x.c.infamy > inf and (x.c.flags.get("captives", []) as Array).size() == 1, "leading it pays the mission (+40), raises infamy and leaves you a captive")
	check(not World.raid_village_open(x), "and the village's fate is settled")
	World.raid(x)["end"] = x.c.day
	x.c.day += 30.0
	World.month(x)
	check(World.burned(x, String(rm[0].dest)), "it burns when the raids end")
	x.c.location = "willow_ferry"
	var ex := Director.candidates(x, "enter").any(func(y): return String(y[0]) == "raid_village")
	check(not ex, "no raid events once the raid is over")

	# ---- Puppet Village cages
	var c := mk("wanderer", 4)
	World.raid(c).merge({"stage": "active", "end": c.c.day + 90.0, "count": 1}, true)
	c.c.location = "puppet_village"
	c.c.spirit_stones = 500
	GameSettings.dark = false
	check(Director.cond_ok(c, "raid"), "cages at Puppet Village during a raid")
	GameSettings.dark = true
	p.play(c, "raid_captives", func(): pass)
	check(_labels(p).any(func(s): return String(s).begins_with("Buy a captive")), "with the dark path on you may buy a captive")
	_press(p, "Buy a captive")
	_press(p, "Continue")
	var caps: Array = c.c.flags.get("captives", [])
	check(caps.size() == 1 and String(caps[0].kind) == "cultivator" and (caps[0].npc as Dictionary).has("root") and c.c.spirit_stones == 380, "buying one: 120 stones, a captive cultivator with a root and talents")
	GameSettings.dark = false
	p.play(c, "raid_captives", func(): pass)
	var l2 := _labels(p)
	check(not l2.any(func(s): return String(s).contains("Buy a captive")) and l2.any(func(s): return String(s).begins_with("Ransom")) and l2.any(func(s): return String(s).begins_with("Break the cages")), "with it off you can only ransom or free them")
	_press(p, "Ransom")
	_press(p, "Continue")
	check(c.c.spirit_stones == 300, "ransoming a family costs 80")
	GameSettings.dark = dark0
	# ---- M1b.2c 2.10d: every raid fight, won and lost
	GameSettings.dark = true
	var v := mk("xuesha", 81)
	World.raid(v).merge({"stage": "active", "end": v.c.day + 90.0, "count": 1}, true)
	v.c.location = "willow_ferry"
	p.auto_win = 0.0
	p.play(v, "raid_village", func(): pass)
	_press(p, "Lead the raid")
	_press(p, "Continue")
	check(World.raid_village_open(v) and (v.c.flags.get("captives", []) as Array).is_empty() and v.c.injury_days > 0.0, "leading a raid and losing: no captive, the village still stands")
	var w := mk("wanderer", 82)
	World.raid(w).merge({"stage": "active", "end": w.c.day + 90.0, "count": 1}, true)
	w.c.location = "willow_ferry"
	p.play(w, "raid_village", func(): pass)
	_press(p, "Stand with")
	_press(p, "Continue")
	check(not World.village_defended(w, "willow_ferry") and w.c.injury_days > 0.0, "defending and losing: the village is not saved")
	for won in [true, false]:
		var r := mk("wanderer", 83)
		r.c.location = "qinghe_city"
		r.c.spirit_stones = 100
		World.raid(r).merge({"stage": "active", "end": r.c.day + 90.0, "count": 1}, true)
		p.auto_win = 1.0 if won else 0.0
		p.play(r, "raid_road", func(): pass)
		_press(p, "Fight")
		_press(p, "Continue")
		check(r.c.spirit_stones == (125 if won else 80), "the road ambush, %s: %d stones" % ["won" if won else "lost", r.c.spirit_stones])
		var m := mk("wanderer", 84)
		m.c.location = "qinghe_city"
		m.c.spirit_stones = 0
		m.c.eye = {"id": "fiend_eye", "stage": 0}
		m.c.attrs["divine_sense"] = 5.0
		m.c._mods_key = ""
		var fought := false
		for k in 30:   # below Divine Sense 22 the Fiend Eye is a coin flip: take a run where it fails
			m.c.spirit_stones = 100
			p.play(m, "raid_road", func(): pass)
			_press(p, "Turn the Fiend Eye")
			_press(p, "Continue")
			if p.prose.get_parsed_text().contains("Demonic trickery"):
				fought = true
				break
		check(fought and m.c.spirit_stones == (115 if won else 80), "a failed intimidation ends in the fight, %s (%d stones)" % ["won" if won else "lost", m.c.spirit_stones])
		var g := mk("wanderer", 85)
		g.c.location = "puppet_village"
		World.raid(g).merge({"stage": "active", "end": g.c.day + 90.0, "count": 1}, true)
		g.c.infamy = 10.0
		p.play(g, "raid_captives", func(): pass)
		_press(p, "Break the cages")
		var txt := p.prose.get_parsed_text()
		_press(p, "Continue")
		check(txt.contains("cages stand open") == won and (g.c.injury_days > 0.0) == (not won), "breaking the cages, %s" % ("won" if won else "lost"))
	GameSettings.dark = dark0
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_raids.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
