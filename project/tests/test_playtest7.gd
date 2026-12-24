extends SceneTree
## Your notes on build 7: the realm in the text is the realm in the fight (5), technique sets are kept (3), one page of tasks (4).
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	fails += 0 if ok else 1

func _initialize() -> void:
	_run.call_deferred()

func life(realm: int, layer: int, seed_n := 3) -> Life:
	var r := RandomNumberGenerator.new(); r.seed = seed_n
	var c := Cultivator.create("Lin Mo", "male", "willow_ferry" if Cultivation.HOMES.has("willow_ferry") else Cultivation.HOMES.keys()[0], Talents.roll_root(r), "random", "normal", "legacy", r)
	c.realm = realm; c.layer = layer
	c.arts = {}; c.sets = Arts.default_sets(); ArtBook.adopt(c)   # somebody who knows the fifteen old arts
	return Life.start_new(c, seed_n, "test_playtest7")

func fight(l: Life, enc: String) -> CombatWorld:
	var w := CombatWorld.new()
	w.headless = true
	root.add_child(w)
	var o := l.fight_opts("event:" + enc)
	o["seed"] = 7
	w.setup(o.mode, o)
	return w

func _run() -> void:
	_foes()
	_sets()
	await _tasks()
	print("RESULT: %s" % ("OK" if fails == 0 else "%d FAILED" % fails))
	quit(1 if fails else 0)

func _foes() -> void:
	var bad := []
	var strong := []
	for at in [[1, 2], [1, 10], [2, 1]]:
		var l := life(at[0], at[1])
		for loc in [{2: "willow_ferry", 10: "xuesha_sect", 1: "wanbao_city"}[at[1]]]:
			l.c.location = loc
			for enc in CombatWorld.ENCOUNTERS:
				if enc.begins_with("soul_") or enc.begins_with("prologue") or enc == "story_ning_yu":
					continue
				l.world["pending_event"] = {"id": "x"}   # inside an event: the text has asked first
				Foes.forget(l)
				var said := Foes.words(l, enc)
				var rl := Foes.rl(l, enc)
				var o := l.fight_opts("event:" + enc)
				var w := fight(l, enc)
				var label := Cultivation.realm_label(int(rl[0]), int(rl[1]))
				var foes := w.actors.filter(func(a): return a.team != 0)
				if not foes.any(func(a): return a.realm_name.begins_with(label)) or said == "":
					bad.append("%s at %s: said %s, has %s" % [enc, at, said, foes.map(func(a): return a.realm_name)])
				if foes.any(func(a): return int(a.get_meta("rl", [9, 9])[0]) * 100 + int(a.get_meta("rl", [9, 9])[1]) > int(rl[0]) * 100 + int(rl[1])):
					bad.append("%s: somebody stands above the leader" % enc)
				var me := Foes.power(at)
				if float(o.enemy_scale) > 0.86 * maxf(Foes.power(rl), me * Foes.SPAR_MAX) * float(GoldenCore.FOES.get(at[0], 1.0)) * 2.0:
					strong.append(enc)
				w.free()
	check(bad.is_empty(), "the enemy stands where the text says %s" % [bad.slice(0, 6)])
	check(strong.is_empty(), "and is as strong as that %s" % [strong])
	var l2 := life(1, 2)
	check(Foes.rl(l2, "senior_bully") == [1, 6], "Senior Brother Zhao is at the sixth layer, as his scene says")
	check(Foes.rl(l2, "scene_ice")[0] == 2 and l2.fight_opts("event:scene_ice").foe_held, "Bai Ruxue has reached Foundation Establishment and holds back")
	check(Foes.words(l2, "senior_bully") == "the sixth layer of Qi Condensation", "in words")
	# no layer in the text of an event that leads to a fight may be written by hand, unless the encounter fixes it
	var hand := []
	for f in DirAccess.get_files_at("res://ink/events"):
		if not f.ends_with(".ink") or f == "companions.ink":
			continue
		for knot in FileAccess.get_file_as_string("res://ink/events/" + f).split("\n=== "):
			for m in RegEx.create_from_string("# fight: (\\w+)").search_all(knot):
				var e: Dictionary = CombatWorld.ENCOUNTERS.get(m.get_string(1), {})
				if RegEx.create_from_string("(at|stands at|is at) the \\w+ layer of Qi").search(knot) and not e.has("at"):
					hand.append(knot.get_slice(" ", 0))
	check(hand.is_empty(), "no hand-written realm before a rolled fight %s" % [hand])

func _sets() -> void:
	var l := life(1, 5)
	check(l.c.sets.size() == 3, "three sets from the start")
	Arts.put_slot(l.c.sets[1], "t0", "heal")
	check(l.c.sets[1].techs .slice(0, 3) == ["heal", "summon_beast", "frost_ring"], "an art that is in the set already changes places")
	l.c.set_now = 1
	l.c.sets[1].auto["t1"] = true
	l.c.manuals.append({"form": "spear", "grade": "earth", "affixes": [], "mastery": 5, "name": "Test Spear"})
	l.c.use_art(1)
	check(l.c.form == "spear", "the basic art brings its weapon")
	var c2 := Cultivator.from_dict(JSON.parse_string(JSON.stringify(l.c.to_dict())))
	check(c2.sets == l.c.sets and c2.set_now == 1 and c2.basic_art() == 1, "they come back from a save")
	var w := fight(l, "rogue_toll")
	check(w.hero.loadout_idx == 1 and w.hero.loadout().techs[0] == "heal" and w.hero.loadout().basic.name == "Test Spear" and w.hero.auto_on("t1"), "and stand ready in the fight")
	w.hero.loadout_idx = 2
	w.hero.loadouts[2].techs[0] = "fan"
	var r := w.life_result()
	r["result"] = "victory"
	l.apply_fight(r)
	check(l.c.set_now == 2 and l.c.sets[2].techs[0] == "fan" and l.c.form == "spear" and not l.c.sets[2].has("basic"), "what you change in battle stays")
	w.free()
	check(Arts.clean_sets([{"techs": ["nonsense", "heal"]}, 5]).size() == 3, "a broken save gives good sets")
	var known := []
	for k in Arts.LEARNED:
		known.append_array(Arts.LEARNED[k])
	check(known.all(func(id): return Arts.DESC.has(id) and Arts.TECH.has(id) and ResourceLoader.exists("res://art/icons/skills/%s.png" % id)), "every art has words and a picture")
	check(not Auction.finds(l).any(func(f): return f.kind == "manual" and f.art.name == "Test Spear"), "the art in use is not offered for sale")

func _tasks() -> void:
	var l := life(1, 6)
	check(Tasks.list(l).is_empty() and Tasks.label(l) == "Tasks", "nothing promised, nothing listed")
	var g := MissionHall.data(l)
	l.c.location = "qingxu_sect"; l.c.sect = "Qingxu Sect"; l.c.rank = "outer"
	var n := 0
	for m in MissionHall.board(l).duplicate():
		n += int(MissionHall.accept(l, int(m.id)))
	l.c.location = "qinghe_city"
	var wish := {}
	for i in 24:
		if not Wishes.offers(l).is_empty():
			wish = Wishes.offers(l)[0]
			break
		l.c.day += 30.0
	if not wish.is_empty():
		Wishes.take(l, wish.role)
	BountyHall.data(l).taken = "red_silk"; BountyHall.data(l)["where"] = "willow_ferry"
	var all := Tasks.list(l)
	var kinds := all.map(func(t): return t.kind)
	check(n > 0 and kinds.count("mission") == (g.active as Array).size() and "bounty" in kinds and (wish.is_empty() or "wish" in kinds), "missions, wishes and bounties are in one list (%s)" % [kinds])
	check(all.all(func(t): return t.title != "" and t.step != "" and (t.place == "" or not WorldMap.loc(t.place).is_empty())), "each says what to do, and where")
	check(Tasks.label(l).begins_with("Tasks (%d)" % all.size()) and Tasks.at(l, "willow_ferry").size() >= 1, "the button counts them, the map marks them")
	for m in CombatWorld.COMMON_MATS + ["Iron Tusk", "Venom Sac", "Thunder Feather", "Spirit Ape Hide", "Spirit Wolf Pelt"]:
		check(Tasks.source(l, m) != "", "%s: found at %s" % [m, Tasks.source(l, m)])
	Life.current = l
	var h = load("res://scenes/residence.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h._open_tasks()
	await process_frame
	check(h.dialog.visible and h.dialog_box.find_children("*", "Label", true, false).any(func(x): return x.text.contains("Red-Silk")), "the page opens")
	h._close_dialog()
	h._open_character("Techniques")
	await process_frame
	var b: Button = h.char_panel.box.find_child("art_qi_barrier", true, false)
	check(b != null, "the page of techniques opens")
	b.pressed.emit()
	await process_frame
	check(l.c.sets[l.c.set_now].techs[0] == "qi_barrier", "a click puts the art into the slot")
	h.queue_free()
	await process_frame
