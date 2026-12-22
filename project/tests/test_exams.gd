extends SceneTree
## M1b.2c 2.6: the sect entrance examination 收徒大典 for Wanderers (your answers 2026-12-22): yearly at each
## sect's gate (rumoured a month ahead, open 10 days), age 20 or younger, one try per sect per year; pass below
## QC 5 → servant, from QC 5 → outer disciple; failing means waiting a year. Qingxu: root reading + sparring;
## Xuanji: a formation puzzle; Xuesha: the Blood Pit with no healing pills.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start := "wanderer", seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_exams")

## Move the calendar to this sect's examination day (keeping the year).
func to_exam(l: Life, loc: String) -> void:
	var y := floorf(l.c.day / 360.0)
	l.c.day = y * 360.0 + float(SectExam.EXAMS[loc].day) + 1.0
	if l.c.day < l.c.birth_day:
		l.c.day += 360.0
	l.c.location = loc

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
	root.add_child(p)
	await process_frame

	# ---- timing and gating
	var a := mk("wanderer", 1)
	a.c.location = "qingxu_sect"
	a.c.day = floorf(a.c.day / 360.0) * 360.0 + 360.0 + 10.0
	check(not SectExam.is_open(a, "qingxu_sect") and SectExam.blocked(a, "qingxu_sect").contains("opens in 50 days") and SectExam.gate_text(a, "qingxu_sect").contains("opens in 50 days"), "closed outside its days: the gate says when it opens")
	var r0: int = (a.world.rumours as Array).size()
	a.c.day += 25.0
	SectExam.month(a)
	check((a.world.rumours as Array).size() == r0 + 1 and str(a.world.rumours[-1][1]).contains("Qingxu Sect opens its gate"), "rumoured a month before it opens")
	SectExam.month(a)
	check((a.world.rumours as Array).size() == r0 + 1, "only once a year")
	to_exam(a, "qingxu_sect")
	check(SectExam.is_open(a, "qingxu_sect") and SectExam.blocked(a, "qingxu_sect") == "" and SectExam.gate_text(a, "qingxu_sect").begins_with("Take the entrance examination"), "open for ten days at the gate")
	a.c.day += 10.0
	check(not SectExam.is_open(a, "qingxu_sect"), "and closed again after ten days")
	var old := mk("wanderer", 2)
	to_exam(old, "xuanji_sect")
	old.c.birth_day = old.c.day - 21.0 * 360.0
	check(SectExam.blocked(old, "xuanji_sect").contains("20 or younger"), "a 21-year-old is turned away")
	var dis := mk("qingxu", 3)
	to_exam(dis, "xuanji_sect")
	check(SectExam.gate_text(dis, "xuanji_sect") == "", "sect disciples never see the examination")

	# ---- Qingxu: a loss, then wait a year
	var q := mk("wanderer", 4)
	to_exam(q, "qingxu_sect")
	p.auto_win = 0.0
	p.play(q, SectExam.begin(q, "qingxu_sect"), func(): pass)
	_press(p, "Step onto")
	_press(p, "Continue")
	check(q.c.sect == "" and SectExam.blocked(q, "qingxu_sect").contains("next year"), "losing the sparring match: try again next year")
	to_exam(q, "xuanji_sect")
	check(SectExam.blocked(q, "xuanji_sect") == "", "but another sect may still be tried")
	q.c.day += 360.0
	to_exam(q, "qingxu_sect")
	q.c.layer = 3
	p.auto_win = 1.0
	p.play(q, SectExam.begin(q, "qingxu_sect"), func(): pass)
	_press(p, "Step onto")
	var t := p.prose.get_parsed_text()
	_press(p, "Continue")
	check(q.c.sect == "Qingxu Sect" and q.c.rank == "servant" and t.contains("servant disciple"), "a year later at QC 3 they take you as a servant disciple")
	check(not q.c.caves.get("qingxu_sect", {}).is_empty() and not q.c.caves.get("qinghe_outskirts", {}).is_empty(), "with a room on the mountain, and your old hut is still yours")
	check(MissionHall.hall_here(q) and MissionHall.is_servant(q), "the Mission Hall now gives you servant chores")
	check(SectExam.gate_text(q, "xuanji_sect") == "", "and no other sect's examination is offered")

	# ---- Xuanji: the formation puzzle, at QC 6 → outer
	var x := mk("wanderer", 5)
	to_exam(x, "xuanji_sect")
	x.c.layer = 6
	x.c.attrs["comprehension"] = 23.0
	x.c._mods_key = ""
	p.play(x, SectExam.begin(x, "xuanji_sect"), func(): pass)
	check(_press(p, "Read the formation"), "Comprehension 22 reads the formation")
	_press(p, "Continue")
	check(x.c.sect == "Xuanji Sect" and x.c.rank == "outer", "at QC 6 you join the Xuanji Sect as an outer disciple")
	var x2 := mk("wanderer", 6)
	to_exam(x2, "xuanji_sect")
	var d0 := x2.c.day
	p.play(x2, SectExam.begin(x2, "xuanji_sect"), func(): pass)
	check(not _press(p, "Read the formation") and _press(p, "Ask to sit"), "without the attributes: sit with the pillars")
	_press(p, "Continue")
	check(x2.c.day >= d0 + 10.0 - 0.01, "which takes ten days (%s)" % ("passed" if x2.c.sect != "" else "failed"))

	# ---- Xuesha: the Blood Pit, no healing pills
	var b := mk("wanderer", 7)
	to_exam(b, "xuesha_sect")
	b.c.combat_items["pill_vitality"] = 4
	var o := b.fight_opts("event:exam_blood_pit")
	check(int(o.combat_items.get("pill_vitality", -1)) == 0 and int(b.c.combat_items.pill_vitality) == 4, "the Blood Pit: no Vitality Pills in the fight")
	b.apply_fight({"fight": "event:exam_blood_pit", "result": "victory", "kills": {}, "spirit_stones": 0, "cores": 0, "hp_frac": 0.5, "combat_items": o.combat_items})
	check(int(b.c.combat_items.pill_vitality) == 4, "and you get them back afterwards")
	p.play(b, SectExam.begin(b, "xuesha_sect"), func(): pass)
	_press(p, "Go down")
	_press(p, "Continue")
	check(b.c.sect == "Xuesha Sect" and b.c.rank == "servant" and bool(b.c.flags.get("sutra_blood", false)) and b.c.injury_days > 0.0, "climbing out: a Xuesha servant who knows the Blood Devouring Sutra, injured")
	# ---- M1b.2c 2.10d: losing the Blood Pit, and both ends of the other Xuanji routes
	var bl := mk("wanderer", 41)
	to_exam(bl, "xuesha_sect")
	p.auto_win = 0.0
	p.play(bl, SectExam.begin(bl, "xuesha_sect"), func(): pass)
	_press(p, "Go down")
	_press(p, "Continue")
	p.auto_win = 1.0
	check(bl.c.sect == "" and bl.c.injury_days > 0.0 and SectExam.blocked(bl, "xuesha_sect").contains("next year"), "losing in the Blood Pit: thrown out hurt, no sect")
	var ds := mk("wanderer", 42)
	to_exam(ds, "xuanji_sect")
	ds.c.attrs["divine_sense"] = 23.0
	ds.c._mods_key = ""
	p.play(ds, SectExam.begin(ds, "xuanji_sect"), func(): pass)
	_press(p, "Feel which pillar")
	_press(p, "Continue")
	check(ds.c.sect == "Xuanji Sect", "Divine Sense 22 finds the pillar")
	var seen := {}
	for k in 30:
		var s := mk("wanderer", 50 + k)
		to_exam(s, "xuanji_sect")
		p.play(s, SectExam.begin(s, "xuanji_sect"), func(): pass)
		_press(p, "Ask to sit")
		_press(p, "Continue")
		seen[s.c.sect] = true
		if seen.size() == 2:
			break
	check(seen.has("") and seen.has("Xuanji Sect"), "sitting with the pillars can both pass and fail")
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_exams.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
