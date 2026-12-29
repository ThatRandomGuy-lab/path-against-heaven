extends SceneTree
## M1b: the event index, the director, and every event played many times by a random-choice bot
## (coverage: no dead ends, no runaway loops, locked choices never taken, the 18+ guard holds).
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Cultivation.roll_root(rng), "fate", "cultivator", "choose", rng)
	return Life.start_new(cv, seed_val, "test_events")

func _press(panel: EventPanel, prefix: String) -> void:
	for b in panel.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and String(b.text).begins_with(prefix):
			b.pressed.emit()
			return

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	GameSettings.load_once()
	var idx := Director.index()
	check(idx.size() >= 16, "the event index holds the M1b events (%d)" % idx.size())
	var triggers := {}
	var no_cg := []
	for id in idx:
		triggers[String(idx[id].trigger)] = true
		if String(idx[id].cg) == "":
			no_cg.append(id)
	check(triggers.has("travel") and triggers.has("enter") and triggers.has("rest") and triggers.has("tavern") and triggers.has("seclusion"), "every trigger has events (%s)" % str(triggers.keys()))
	check(no_cg.is_empty(), "every event names its illustration")
	var no_img := []
	for id in idx:
		var cg := String(idx[id].cg)   # "p_<id>": a person's portrait (M1b.3 E)
		if not (People.LOOK.has(cg.substr(2)) if cg.begins_with("p_") else Cast.data().places.has(cg)):
			no_img.append(id)
	check(no_img.is_empty(), "every event's illustration has a recipe (%s)" % str(no_img))
	# play every event 10 times with random choices
	var panel := EventPanel.new()
	panel.auto = true
	root.add_child(panel)
	await process_frame
	var stuck := []
	var locked_taken := 0
	var plays := 0
	var starts := ["qingxu", "xuanji", "xuesha"]
	for id in idx:
		for k in 10:
			var l := mk(starts[k % 3], 50 + k)
			l.c.spirit_stones = [0, 25, 200][k % 3]
			l.c.layer = [1, 6, 12][k % 3]
			var loc := String(idx[id].location)
			if loc != "":
				l.c.location = loc
			var done := [false]
			panel.play(l, id, func(): done[0] = true)
			var steps := 0
			while not done[0] and steps < 40:
				steps += 1
				var btns := panel.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion())
				var live := btns.filter(func(b): return not b.disabled)
				for b in btns:
					if b.disabled and not String(b.text).contains("("):
						locked_taken += 1
				if live.is_empty():
					break
				live[l.rng.randi_range(0, live.size() - 1)].pressed.emit()
			plays += 1
			if not done[0]:
				stuck.append(id)
		await process_frame   # frees the old buttons and pictures; without it this suite grows past 4 GB
	check(stuck.is_empty(), "%d random plays end cleanly (stuck: %s)" % [plays, str(stuck)])
	check(locked_taken == 0, "locked choices always show their reason")
	# the 18+ guard: toggle off → the adult knot is skipped with neutral text; the director never picks adult events
	GameSettings.adult = false
	var la := mk("xuanji", 9)
	la.c.location = "wanbao_city"
	la.c.spirit_stones = 100
	var adult_text := ""
	panel.play(la, "pleasure_house", func(): pass)
	_press(panel, "Ask whether")
	adult_text = panel.prose.get_parsed_text()
	check(adult_text.contains("fills your cup again") and not adult_text.contains("sandalwood"), "18+ off: the adult scene is skipped with neutral text")
	var any_adult := false
	for t in ["travel", "service", "enter", "tavern"]:
		for cnd in Director.candidates(la, t):
			if bool(idx[cnd[0]].adult):
				any_adult = true
	check(not any_adult, "18+ off: the director never offers adult events")
	GameSettings.adult = true
	check(la.c.age_years() < 18.0, "a new cultivator is %.1f years old" % la.c.age_years())
	panel.play(la, "pleasure_house", func(): pass)
	_press(panel, "Ask whether")
	check(not panel.prose.get_parsed_text().contains("I would like that"), "18+ on but you are under 18: the guard blocks the scene")
	la.c.birth_day -= 4.0 * Cultivation.DAYS_PER_YEAR
	panel.play(la, "pleasure_house", func(): pass)
	_press(panel, "Ask whether")
	check(panel.prose.get_parsed_text().contains("I would like that"), "18+ on and both adults: the scene plays")
	var ly := mk("qingxu", 21)
	var young_adult := false
	for t in ["travel", "service"]:
		for cnd in Director.candidates(ly, t):
			if bool(idx[cnd[0]].adult):
				young_adult = true
	check(not young_adult, "18+ on: the director never offers adult events to a cultivator under 18")
	GameSettings.adult = false
	# the director: place, conditions, cooldowns, once
	var ld := mk("qingxu", 11)
	ld.c.location = "willow_ferry"
	var ids := Director.candidates(ld, "enter").map(func(x): return x[0])
	check(ids.has("village_boars") and not ids.has("tide_ferry"), "Willow Ferry: boars in quiet times (%s)" % str(ids))
	ld.world.tide = {"stage": "active", "end": ld.c.day + 30.0}
	ids = Director.candidates(ld, "enter").map(func(x): return x[0])
	check(ids.has("tide_ferry") and not ids.has("village_boars"), "during the Beast Tide, Willow Ferry begs for defenders")
	Director.record(ld, "tide_ferry")
	ids = Director.candidates(ld, "enter").map(func(x): return x[0])
	check(not ids.has("tide_ferry"), "an event rests for its cooldown after it fires")
	var lg := mk("xuanji", 12)
	lg.c.location = "xuanji_sect"
	check(Director.candidates(lg, "enter").map(func(x): return x[0]).has("elder_test"), "a Xuanji member meets Elder Mo at Xuanji")
	Director.record(lg, "elder_test")
	check(not Director.candidates(lg, "enter").map(func(x): return x[0]).has("elder_test"), "once-only events never repeat")
	var lm := mk("qingxu", 13)
	lm.c.location = "xuanji_sect"
	check(not Director.candidates(lm, "enter").map(func(x): return x[0]).has("elder_test"), "conditions filter events (only Xuanji members are tested)")
	var lw := mk("wanderer", 15)
	lw.c.location = "xuanji_sect"
	check(not Director.candidates(lw, "enter").map(func(x): return x[0]).has("elder_test"), "a Wanderer at Xuanji is not tested (no sect yet)")
	check(Director.cond_ok(lg, 'start == "xuanji" and sect == "Xuanji Sect" and rank == "outer"'), "director conditions read start, sect and rank")
	check(Director.cond_ok(lw, 'start == "wanderer" and sect == "" and rank == "none"'), "the Wanderer has no sect and rank none")
	# the black seed event can fire for anyone now (M1b.2c)
	var lseed := mk("wanderer", 16)
	check(Director.candidates(lseed, "rest").map(func(x): return x[0]).has("black_seed"), "the black seed event is open to every start")
	# sect summons: any sect member who is not a servant, in a sealed cave
	check(Director.cond_ok(lg, 'not open_air and sect != "" and rank != "servant"'), "sect summons: a Xuanji outer disciple in a cave qualifies")
	check(not Director.cond_ok(lm, 'not open_air and sect != "" and rank != "servant"'), "sect summons: a Qingxu servant is not summoned")
	check(not Director.cond_ok(lw, 'not open_air and sect != "" and rank != "servant"'), "sect summons: a Wanderer is not summoned")
	var lo := mk("qingxu", 14)
	lo.c.location = "willow_ferry"
	check(Director.candidates(lo, "seclusion").map(func(x): return x[0]).has("open_thief"), "open-air seclusion can draw a thief")
	lo.c.location = "qingxu_sect"
	check(not Director.candidates(lo, "seclusion").map(func(x): return x[0]).has("open_thief"), "a sealed cave keeps thieves out")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_events.json"))
	# ---- M1b.2c 2.1: no origin names left; stat- and talent-gated conditions and Ink externals
	var g_l := mk("wanderer", 91)
	check(not Director.COND_NAMES.has("genius") and not Director.COND_NAMES.has("mortal") and not Director.COND_NAMES.has("demonic"), "2.1: the old origin names are gone from event conditions")
	g_l.c.attrs["body"] = 27.0
	g_l.c._mods_key = ""
	check(Director.cond_ok(g_l, 'attr("body") >= 25') and not Director.cond_ok(g_l, 'attr("body") >= 30') and not Director.cond_ok(g_l, 'attr("nonsense") > 0'), "2.1: cond attr(\"body\") reads the current Body (27)")
	check(Director.cond_ok(g_l, 'sect == "" and rank == "none" and start == "wanderer"'), "2.1: a Wanderer matches sect \"\" and rank none")
	var g_panel := EventPanel.new()
	root.add_child(g_panel)
	await process_frame
	g_panel.life = g_l
	g_l.c.eye = {"id": "truth_eye", "stage": 0}
	check(int(g_panel._x_attr("body")) == int(floor(g_l.c.attr("body"))) and g_panel._x_talent("truth_eye") and not g_panel._x_talent("emperor"), "2.1: Ink attr() and talent() read the life")
	g_panel.queue_free()
	# ---- M1b.2c 2.10a: one panel keeps its parsed story; a second event starts from a clean state
	var s_panel := EventPanel.new()
	s_panel.auto = true
	root.add_child(s_panel)
	await process_frame
	var s_first := mk("qingxu", 31)
	s_first.c.location = "willow_ferry"
	s_first.c.spirit_stones = 50
	s_panel.play(s_first, "ferry_toll", func(): pass)
	var s_story = s_panel.story
	var s_text := s_panel.prose.get_parsed_text()
	var s_choices: Array = s_panel.story.current_choices.map(func(x): return x.text)
	_press(s_panel, "Pay the three")
	s_panel.story.variables_state.set_variable("won", true)
	_press(s_panel, "Continue")
	var s_second := mk("qingxu", 31)
	s_second.c.location = "willow_ferry"
	s_second.c.spirit_stones = 50
	s_panel.play(s_second, "ferry_toll", func(): pass)
	check(s_panel.story == s_story, "2.10a: the parsed story is kept on the panel")
	check(s_panel.prose.get_parsed_text() == s_text and s_panel.story.current_choices.map(func(x): return x.text) == s_choices and not s_panel.story.variables_state.get_variable("won"),
		"2.10a: a story played twice on one panel gives a clean second run")
	s_second.c.spirit_stones = 0
	s_panel.play(s_second, "ferry_toll", func(): pass)
	check(s_panel.story.variables_state.get_variable("stones") == 0, "2.10a: the variables are set again from the life on every play")
	s_panel.queue_free()
	# ---- M1b.2c 2.10a: the arrival order (hidden spot, mission arrival, bounty, else "enter")
	var r_l := mk("qingxu", 41)
	r_l.c.location = "qinghe_city"
	var r_a := Director.arrival(r_l)
	check(r_a.hidden == "" and (r_a.lines as Array).is_empty() and r_a.event == "" and r_a.trigger == "enter", "2.10a arrival: nothing waiting asks for an enter event")
	r_l.world["hidden_spot"] = {"loc": "qinghe_city", "until": r_l.c.day + 10.0}
	r_a = Director.arrival(r_l)
	check(r_a.hidden != "" and r_a.trigger == "enter", "2.10a arrival: a hidden spot is collected")
	var r_mission := func(kind: String): return {"id": 1, "kind": kind, "dest": "qinghe_city", "need": 1, "have": 0, "cp": 8, "stones": 5, "title": kind, "deadline": r_l.c.day + 30.0}
	MissionHall.data(r_l).active.append(r_mission.call("deliver"))
	r_a = Director.arrival(r_l)
	check((r_a.lines as Array).size() == 1 and r_a.event == "" and r_a.trigger == "enter", "2.10a arrival: a delivery is paid")
	BountyHall.data(r_l)["taken"] = "red_silk"
	BountyHall.data(r_l)["where"] = "qinghe_city"
	r_a = Director.arrival(r_l)
	check(r_a.event == "bounty_red_silk" and r_a.trigger == "", "2.10a arrival: the bounty target's event")
	MissionHall.data(r_l).active.append(r_mission.call("escort"))
	r_a = Director.arrival(r_l)
	check(r_a.event == "mission_escort" and r_a.trigger == "", "2.10a arrival: an escort's event comes before the bounty")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_events.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
