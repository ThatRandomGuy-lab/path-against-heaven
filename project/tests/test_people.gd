extends SceneTree
## M1b.3 E (DESIGN/20): people, personality, the 60 scenes (every choice of every scene is played), saves.
var fails := 0
var passes := 0
func check(ok: bool, m: String) -> void:
	if ok: passes += 1
	else: fails += 1; print("FAIL ", m)

func new_life(loc: String, rank := "outer") -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var c := Cultivator.create("Lin Mo", "male", "qinghe_city", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, 11, "test_people")
	c.location = loc
	c.sect = People.sect_at(loc)
	c.rank = rank
	c.spirit_stones = 1000
	return l

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	GameSettings.load_once()
	_basics()
	_actions()
	_time()
	await _scenes()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_people.json"))
	print("%d checks passed" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _basics() -> void:
	var l := new_life("qingxu_sect")
	check(People.LIST.size() == 12 and People.here(l) == ["old_liu", "su_wan", "zhou_hao", "fang_ji"], "four people at the Qingxu Sect")
	for id in People.LIST:
		var d: Dictionary = People.LIST[id]
		check(int(d.age) >= 18, id + " is an adult")
		check(People.layers(l, id).size() >= 4, id + " has a portrait")
		var t: Dictionary = PeopleText.TEXT[id]
		for k in ["cold", "plain", "warm"]:
			check((t[k] as Array).size() >= 2, "%s has %s lines" % [id, k])
		for k in ["yes", "no", "love", "thanks", "help", "enemy"]:
			check(String(t[k]) != "", "%s has a %s line" % [id, k])
		if d.spar:
			check(t.won != "" and t.lost != "" and Life.is_spar("event:" + People.spar_encounter(id)), id + " can spar")
		for n in 5:
			check(Director.index().has(People.scene_id(id, n + 1)), "%s has scene %d" % [id, n + 1])
	check(Director.index().keys().filter(func(k): return Director.index()[k].trigger == "person").size() == 60, "60 scenes")
	l.c.sect = ""
	check(People.here(l) == ["old_liu"] and People.next_scene(l, "old_liu").why == "", "an outsider sees only the gatekeeper")
	l.c.location = "wanbao_city"
	check(People.here(l).is_empty(), "nobody of the twelve in the city")
	# personality
	var p := new_life("qingxu_sect")
	check(People.known_traits(p).is_empty() and People.persona(p, "calm") == 0.0, "you start neutral")
	People.shift(p, "cunning", 30.0)
	check(People.persona(p, "honest") == -30.0 and People.persona(p, "cunning") == 30.0 and People.known_traits(p) == ["cunning"], "cunning is the other end of honest")
	People.shift(p, "cunning", 500.0)
	check(People.persona(p, "cunning") == 100.0, "traits stop at 100")
	check(People.fit(p, "fang_ji") > 1.0 and People.fit(p, "su_wan") < 1.0, "Fang Ji likes a cunning person, Su Wan doesn't")
	var a := People.like(p, "fang_ji", 10.0)
	var b := People.like(p, "su_wan", 10.0)
	check(a > 10.0 and b < 10.0 and People.like(p, "su_wan", -10.0) < -10.0, "a good fit counts kind acts for more, a bad one insults")

func _actions() -> void:
	var l := new_life("qingxu_sect")
	var r := People.talk(l, "su_wan", "listen")
	check(float(r.change) > 0.0 and String(r.text) != "" and People.persona(l, "calm") == 2.0, "listening to Su Wan pleases her and calms you")
	check(People.talk(l, "su_wan", "listen").text == "" and People.waiting(l, "talk", "su_wan") == 30, "one talk a month")
	check(float(People.talk(l, "fang_ji", "plain").change) < 0.0, "Elder Fang doesn't like plain talk")
	var st := l.c.spirit_stones
	var g1: float = People.give(l, "old_liu", "stones", "").change
	check(l.c.spirit_stones == st - 20 and g1 > 5.0, "stones for the gatehouse roof")
	check(People.give(l, "zhou_hao", "pill", "healing_pill").text == "", "you can't give what you don't have")
	l.c.items["healing_pill"] = 1
	check(float(People.give(l, "zhou_hao", "pill", "healing_pill").change) > 0.0 and int(l.c.items.healing_pill) == 0, "a pill is used up")
	check(not People.can_help(l, "su_wan"), "no favours from a stranger")
	for id in People.LIST:
		People.state(l, id).op = 60.0
		check(People.ask_help(l, id) != "" and not People.can_help(l, id), id + " does one favour a year")
	var before := People.opinion(l, "zhou_hao")
	var lines := l.apply_fight({"fight": "event:spar_zhou_hao", "result": "defeat", "kills": {}, "hp_frac": 0.0})
	check(People.opinion(l, "zhou_hao") > before and l.c.injury_days <= 5.0 and lines.has(PeopleText.TEXT.zhou_hao.lost), "losing a spar: bruises, and he likes you better")
	People.turn_on(l, "zhou_hao")
	check(People.is_enemy(l, "zhou_hao") and People.next_scene(l, "zhou_hao").why != "" and not People.can_spar(l, "zhou_hao"), "an enemy won't talk or spar")
	l.c.day += 31.0
	st = l.c.spirit_stones
	check(People.make_peace(l, "zhou_hao") != "" and not People.is_enemy(l, "zhou_hao") and l.c.spirit_stones == st - People.PEACE_STONES, "peace can be bought")

func _time() -> void:
	var l := new_life("xuesha_sect")
	People.talk(l, "xue_lang", "challenge")
	var a := People.age_of(l, "xue_lang")
	var r0 := People.realm_of(l, "xue_lang")
	var op := People.opinion(l, "xue_lang")
	People.month(l)
	l.c.realm = 2
	l.c.layer = 0
	People.month(l)
	check(People.opinion(l, "xue_lang") < op, "a rival dislikes your breakthrough")
	l.c.day += 360.0 * 60.0
	check(People.age_of(l, "xue_lang") == a + 60, "people grow older")
	check(r0 == [2, 0] and People.realm_of(l, "xue_lang") == [2, 3], "people train on their own, up to their limit")
	var p := new_life("qingxu_sect")
	check(People.realm_of(p, "su_wan") == [1, 2] and People.realm_of(p, "fang_ji") == [3, 0] and People.realm_of(new_life("xuanji_sect"), "qin_wuya") == [4, 2], "realms at the start")
	# the month: moods change without touching the life's own dice
	var s := p.rng.state
	People.turn_on(p, "fang_ji")
	p.c.contribution = 500
	for i in 100:
		p.c.day += 30.0
		People.month(p)
	check(p.rng.state == s, "people never use the life's dice")
	check(p.c.contribution < 500 and not p.news.is_empty(), "an enemy costs you something now and then")
	# saves
	var q := Life.from_dict(JSON.parse_string(JSON.stringify(SaveSystem._encode(p.to_dict()))), "test_people")
	check(absf(People.opinion(q, "fang_ji") - People.opinion(p, "fang_ji")) < 0.01 and People.age_of(q, "su_wan") == People.age_of(p, "su_wan") and (q.world.people.fang_ji.mem as Array).size() > 0, "people survive a save")
	var old := new_life("xuanji_sect")
	old.world.erase("people")
	old.world.erase("persona")
	check(People.opinion(old, "bai_ruxue") == 0.0 and People.persona(old, "calm") == 0.0, "an older save gets them when needed")
	# visits
	var v := new_life("qingxu_sect")
	v.c.layer = 9
	check(People.take_visit(v) == "", "nobody visits a stranger")
	People.begin_scene(v, "old_liu_1")
	v.c.day += 45.0
	check(People.next_scene(v, "old_liu").why == "" and People.take_visit(v) == "old_liu_2", "Old Liu comes at night")
	People.begin_scene(v, "old_liu_2")
	check(People.take_visit(v) == "" and People.next_scene(v, "old_liu").why != "", "one visit a month, and the next scene waits")

## Play every scene once for each of its choices, with and without strong traits.
func _scenes() -> void:
	var panel := EventPanel.new()
	root.add_child(panel)
	await process_frame
	panel.auto = true
	var places := {"Qingxu Sect": "qingxu_sect", "Xuanji Sect": "xuanji_sect", "Xuesha Sect": "xuesha_sect"}
	var played := 0
	var flags := {}
	for id in People.LIST:
		for n in 5:
			var sid := People.scene_id(id, n + 1)
			var pick := 0
			var total := 1
			var locked := 0
			while pick < total:
				var l := new_life(places[People.LIST[id].sect])
				if pick % 2 == 0:
					for t in ["cunning", "ruthless", "hot", "proud"]:
						People.shift(l, t, 40.0)
				panel.auto_win = 1.0 if pick % 2 == 0 else 0.0
				l.c.realm = 1
				l.c.layer = 10
				panel.play(l, sid, Callable())
				check(panel.img.texture != null and panel.place.folk.get_child_count() == 2 and str(panel.place.folk.get_child(0).get_children().map(func(r): return r.get_meta("tex"))).contains("hair_" + People.LOOK[id].hair[0]), sid + " shows the person")
				var btns := panel.choices_box.get_children().filter(func(x): return not x.is_queued_for_deletion())
				total = btns.size()
				if pick == 0:
					check(total >= 3, "%s has %d choices" % [sid, total])
				if (btns[pick] as Button).disabled:
					locked += 1
				else:
					var before := str(l.world.people) + str(l.world.get("persona", {}))
					(btns[pick] as Button).pressed.emit()
					var left := panel.choices_box.get_children().filter(func(x): return not x.is_queued_for_deletion())
					check(left.size() == 1 and left[0].text == "Continue", "%s choice %d ends" % [sid, pick + 1])
					check(str(l.world.people) + str(l.world.persona) != before, "%s choice %d changes something" % [sid, pick + 1])
					var txt := panel.prose.get_parsed_text()
					check(not txt.contains("§") and not txt.contains("~") and not txt.contains("{") and not txt.contains("->"), "%s choice %d reads clean" % [sid, pick + 1])
					played += 1
				for f in l.world.flags:
					flags[f] = true
				check(int(People.state(l, id).scene) == n + 1, sid + " is counted")
				pick += 1
			check(locked <= 1, "%s: %d locked for a strong character" % [sid, locked])
	for f in ["liu_knows", "law_ledger", "shen_map", "qin_mark", "mei_thread", "kurong_stand", "away_su_wan"]:
		check(flags.has(f), "flag %s can be reached" % f)
	print("played %d choices in 60 scenes" % played)
	panel.queue_free()
