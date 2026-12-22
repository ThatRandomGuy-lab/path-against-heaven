extends SceneTree
## DESIGN/27: the people of the events are made from parts, their places from pictures, pieces and light.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	fails += 0 if ok else 1

func _life(sect := "", age := 20.0) -> Life:
	var c := Cultivator.new()
	c.name = "Lin Mo"
	c.gender = "male"
	var r := RandomNumberGenerator.new()
	r.seed = 7
	c.look = PersonLook.make_hero(r, "male", age)
	var l := Life.start_new(c, 4, "test_scenes")
	c.birth_day = c.day - age * Cultivation.DAYS_PER_YEAR
	c.sect = sect
	c.rank = "outer" if sect != "" else "none"
	return l

func _files(ls: Array) -> Array:
	return ls.map(func(x): return String(x.tex))

func _good(ls: Array) -> bool:
	return ls.size() >= 4 and _files(ls).all(func(t): return ResourceLoader.exists(t)) and _files(ls).any(func(t): return t.contains("/face_")) and not _files(ls).any(func(t): return t.contains("_youth"))

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var d := Cast.data()
	var idx := Director.index()
	# --- places
	var bad := []
	for nm in d.places:
		var p: Dictionary = d.places[nm]
		if not ResourceLoader.exists("res://art/events/%s.jpg" % p.pic) or (p.light as Array).size() != 3:
			bad.append(nm)
		for x in p.pieces:
			if not ResourceLoader.exists("res://art/pieces/%s.png" % x.p) or x.at[0] < 0 or x.at[0] > PlaceView.SIZE.x or x.at[1] < 60 or x.at[1] > PlaceView.SIZE.y:
				bad.append("%s: %s" % [nm, x.p])
	check(bad.is_empty() and d.places.size() >= 30, "%d places: every picture and piece is there and inside the frame %s" % [d.places.size(), bad])
	check(["ev_exam_xuesha", "ev_hu", "ev_raid_cages"].all(func(n): return not d.places[n].pieces.is_empty() and d.places[n].pic != n), "the places that were painted wrong are mixed from other pictures and pieces")
	check(d.scenes.keys().all(func(e): return idx.has(e) and (d.places.has(d.scenes[e]) or ResourceLoader.exists("res://art/events/%s.jpg" % d.scenes[e]))), "every scene names a place that exists")
	var own := idx.keys().filter(func(e): return String(idx[e].cg).begins_with("p_"))
	check(own.size() == 60 and own.all(func(e): return d.scenes.has(e)), "all %d scenes of the twelve have a place" % own.size())
	# --- the twelve
	var l := _life("Qingxu Sect")
	bad = []
	for id in People.LIST:
		var ls := People.layers(l, id)
		if not _good(ls) or not PersonLook.find("face", "male" if People.LIST[id].g == "m" else "female", People.LOOK[id].face).get("painted", false):
			bad.append(id)
		var f := _files(ls)
		if not f.any(func(t): return t.contains("hair_" + People.LOOK[id].hair[0])) or not f.any(func(t): return t.contains("robe_" + People.LOOK[id].robe[0])):
			bad.append(id + " not in their own parts")
	check(bad.is_empty(), "the twelve wear their own hair and robes %s" % [bad])
	check(_files(People.layers(l, "old_liu")).any(func(t): return t.contains("beard_full")) and _files(People.layers(l, "xue_lang")).any(func(t): return t.contains("claws")), "Old Liu has his beard, Xue Lang his scars")
	var young := str(_files(People.layers(l, "zhou_hao")))
	l.c.day += 45.0 * Cultivation.DAYS_PER_YEAR
	check(str(_files(People.layers(l, "zhou_hao"))) != young, "Zhou Hao looks older after 45 years")
	l = _life("Qingxu Sect")
	# --- parts of their own are never offered or rolled
	var kinds := {}
	for g in ["male", "female"]:
		for s in ["hair", "robe", "beard", "mark"]:
			for p in PersonLook.options(s, g) + PersonLook.choices(s, g, 30.0):
				if p.get("own", false):
					kinds[p.id] = true
	check(kinds.is_empty(), "nobody else is offered the parts of the twelve %s" % [kinds.keys()])
	check(PersonLook.choices("beard", "male", 18.0).is_empty() and PersonLook.choices("beard", "male", 50.0).size() == 4, "beards need years: none at 18, four at 50")
	# --- the cast of every event
	bad = []
	for sect in ["", "Qingxu Sect", "Xuanji Sect", "Xuesha Sect"]:
		for age in [15.5, 20.0]:
			var m := _life(sect, age)
			for loc in ["willow_ferry", "wanbao_city"]:
				m.c.location = loc
				for ev in d.cast:
					if String(ev).contains("@"):   # a later picture of an event, with others in it or nobody
						if not idx.has(String(ev).get_slice("@", 0)) or not Cast.people(m, String(ev).get_slice("@", 0), String(ev).get_slice("@", 1)).all(_good):
							bad.append("no event " + ev)
						continue
					if not idx.has(ev):
						bad.append("no event " + ev)
					for p in d.cast[ev]:
						if float(p.age) < Looks.ADULT_AGE:
							bad.append(ev + ": a minor")
					var got := Cast.people(m, ev, String(idx.get(ev, {}).get("cg", "")))
					if got.is_empty() or got.size() > 2 or not got.all(_good):
						bad.append("%s (%s, %s)" % [ev, sect, loc])
	check(bad.is_empty(), "%d events have people, all of them adults and fully dressed in painted parts %s" % [d.cast.size(), bad.slice(0, 4)])
	var a := _life()
	var b := _life()
	b.c.name = "Bai Shi"
	check(str(Cast.people(a, "elder_test", "")) == str(Cast.people(b, "elder_test", "")), "Elder Mo is the same man in every life")
	check(str(Cast.people(a, "elder_test", "")) == str(Cast.people(a, "elder_test", "")), "and the same each time you look")
	check(_files(Cast.people(a, "raid_village", "")[0]).any(func(t): return t.contains("mark_veil")) and not _files(Cast.people(a, "raid_village", "")[0]).any(func(t): return t.contains("beard_")), "a raider hides mouth and nose")
	a.c.location = "willow_ferry"
	var man: Dictionary = Town.folk(a, "willow_ferry").filter(func(p): return p.role == "headman")[0]
	check(str(Cast.people(a, "village_boars", "")[0]) == str(PersonLook.portrait(man.look, Town.age(a, man), Town.LIFESPAN)), "the village head in the story is the one from the village")
	# --- faces in the fight
	var f := Cast.foes(l, CombatWorld.ENCOUNTERS.get("bounty_hu", {}))
	check(f.is_empty(), "no cast, no face")
	l.world["pending_event"] = {"id": "bounty_hu"}
	check(Cast.foes(l, CombatWorld.ENCOUNTERS.bounty_hu).has("Hu") and _good(Cast.foes(l, {}).Hu), "Bone-Digger Hu keeps his face in the fight")
	l.world.erase("pending_event")
	# --- on the screen
	var panel := EventPanel.new()
	root.add_child(panel)
	await process_frame
	await process_frame
	panel.auto = true
	bad = []
	for ev in ["su_wan_1", "elder_test", "ambush_bandits", "realm_shrine", "tavern_gossip", "exam_xuesha"]:
		panel.play(l, ev, func(): pass)
		var n: int = 1 if ev.begins_with("su_wan") else (d.cast.get(ev, []) as Array).size()
		var shown := panel.place.folk.get_child_count()
		if panel.img.texture == null or shown != (n + 1 if n > 0 else 0) or panel.you_frame.visible != (n == 0):
			bad.append("%s %d" % [ev, shown])
		if n > 0:
			var me: PersonPortrait = panel.place.folk.get_child(shown - 1)
			if me.get_child_count() < 4 or me.position.x < 100.0 or me.position.y + me.size.y < 900.0:
				bad.append(ev + ": you stand wrong")
	check(bad.is_empty(), "the event page shows the people with you beside them, or your small portrait when nobody is there %s" % [bad])
	panel._set_cast([People.layers(l, "fang_ji")])
	check(panel.place.folk.get_child_count() == 2, "one of the twelve can step into a scene")
	panel.free()
	print("RESULT: %s" % ("OK" if fails == 0 else "%d FAILED" % fails))
	quit(1 if fails > 0 else 0)
