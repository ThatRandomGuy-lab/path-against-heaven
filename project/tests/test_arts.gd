extends SceneTree
## DESIGN/44: a life begins with one art and one weapon; every other art is learned; use makes both better.
var fails := 0
func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what); fails += 0 if ok else 1
func _initialize() -> void: _run.call_deferred()

func life(n: int) -> Life:
	var r := RandomNumberGenerator.new(); r.seed = n
	var c := Cultivator.create("Lin Mo %d" % n, "male", Cultivation.HOMES.keys()[0], Talents.roll_root(r), "random", "normal", "legacy", r)
	return Life.start_new(c, n, "test_arts")

func fight(l: Life, id := "event:rogue_toll", secs := 90.0, sd := 5) -> Dictionary:
	var w := CombatWorld.new(); w.headless = true; root.add_child(w)
	var o := l.fight_opts(id); o["seed"] = sd; w.setup(o.mode, o); w.player_auto = true
	w.simulate(secs)
	var out := w.life_result(); w.free()
	return out

func _run() -> void:
	var forms := {}; var firsts := {}; var bad := []
	for n in 60:
		var l := life(n); var c := l.c
		forms[c.form] = int(forms.get(c.form, 0)) + 1
		var sk := ArtBook.known(c, "skill"); firsts[sk[0]] = int(firsts.get(sk[0], 0)) + 1
		if sk.size() != 1 or ArtBook.known(c, "divine").size() + ArtBook.known(c, "mystic").size() != 0 or not ArtBook.knows(c, "cloud_step") or c.form != ArtBook.best(c.apt) or String(c.manuals[0].form) != c.form:
			bad.append(n)
	check(bad.is_empty() and forms.size() == 6 and firsts.size() >= 5, "60 births: one art each, six weapons (%s), first arts %s" % [forms, firsts])
	var l := life(3); var c := l.c
	check(ArtBook.shut(c, "t0") == "" and ArtBook.shut(c, "t1") != "" and ArtBook.usable(c)[0].techs.count("") == 3, "one slot at the start")
	ArtBook.learn(c, "fan"); ArtBook.learn(c, "heal")
	check(c.sets[0].techs.has("fan") and not ArtBook.usable(c)[0].techs.has("fan"), "a new art waits in a closed slot")
	c.layer = 3; check(ArtBook.usable(c)[0].techs.has("fan") and not ArtBook.usable(c)[0].techs.has("heal"), "the 3rd Layer opens the second")
	c.layer = 7; check(ArtBook.usable(c)[0].techs.has("heal"), "the 7th Layer the third")
	Arts.put_slot(c.sets[0], "t3", "sword_storm"); check(not ArtBook.usable(c)[0].techs.has("sword_storm"), "nothing unknown reaches a fight")
	Arts.clear_slot(c.sets[0], "t3")
	var c2 := Cultivator.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	check(c2.arts == c.arts and c.apt.keys().all(func(k): return is_equal_approx(c2.apt[k], c.apt[k])) and c2.sets == c.sets and not c2.flags.has("old_arts"), "arts and aptitudes come back from a save")
	var d := c.to_dict(); for k in ["arts", "apt", "apt_born", "sets"]: d.erase(k)
	var old := Cultivator.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(old.arts.size() == Arts.OLD.size() and ArtBook.usable(old)[0].divine == "thunder" and ArtBook.best(old.apt) == old.form, "a save from before keeps all it could do")
	# mastery
	var id: String = ArtBook.known(c, "skill")[0]
	check(ArtBook.practise(c, id, 2000.0).size() == 1 and ArtBook.step_of(c, id) == 3 and ArtBook.to_go(c, id) == "", "practice leads to Perfection")
	var was: float = c.arts.fan; var res := fight(l)
	check(res.has("casts") and int(res.casts.values().reduce(func(a, b): return a + b, 0)) > 0, "a fight counts what you used %s" % res.casts)
	l.apply_fight(res); check(not res.casts.has("fan") or c.arts.fan > was, "and makes it better")
	# aptitude
	var w := c.form; c.apt[w] = 59.9; c.apt_born[w] = 50.0
	check(ArtBook.train(c, w, 1.0).size() == 1 and c.apt[w] == 60.0 and ArtBook.train(c, w, 1.0).is_empty() and c.apt[w] == 60.0, "at 60 there is a wall")
	ArtBook.train(c, w, 1.0, true); check(c.apt[w] > 60.0, "a great fight breaks it")
	c.apt[w] = 79.0; for i in 40: ArtBook.train(c, w, 1.0, true)
	check(is_equal_approx(c.apt[w], 80.0), "nobody rises more than 30 above their birth (%s)" % c.apt[w])
	# learning
	c.location = "qinghe_city"; c.spirit_stones = 500
	var rows := ArtBook.slips(l, "qinghe"); var n0 := c.arts.size()
	check(rows.size() >= 5 and ArtBook.buy(l, rows[0]) != "" and c.arts.size() == n0 + 1 and c.spirit_stones == 500 - int(rows[0].cost), "a jade slip teaches an art")
	c.sect = "Qingxu Sect"; c.rank = "servant"; c.contribution = 100
	var t := ArtBook.taught(l); check(t.size() == 6 and t.filter(func(x): return x.why == "").size() == 2, "the sect teaches by rank")
	check(Arts.LEARNED.values().reduce(func(a, b): return a + b, []).all(func(x): return ArtBook.WHERE.has(x) and ArtBook.where(x) != "" and Arts.DESC.has(x) and ResourceLoader.exists("res://art/icons/skills/%s.png" % x)), "every art has a place where it is found, words and a picture")
	var c3 := life(8).c; ArtBook.foundation(c3); check(ArtBook.known(c3, "divine").size() == 1 and ArtBook.knows(c3, "ink_domain"), "Foundation brings a divine art and the domain")
	# every new art works
	var bad2 := []
	for x in ["flame_qi", "flowing_qi", "sharp_qi", "green_qi", "heavy_qi", "mountain_drop", "returning_crane", "still_mountain"]:
		for pts in [0.0, 700.0]:
			var lx := life(20); lx.c.arts = {x: pts, "crane_step": 0.0}; lx.c.sets = Arts.empty_sets(x); lx.c.sets[0].move = "crane_step"
			var rx := fight(lx, "event:rogue_toll", 60.0, 9)
			if int(rx.casts.get(x, 0)) < 1: bad2.append(x)
	check(bad2.is_empty(), "the new arts are used in a fight %s" % [bad2])
	# how hard are the first fights?
	var won := 0; var hp := 0.0
	for n in 12:
		var lb := life(200 + n); lb.c.location = "willow_ferry"
		var rb := fight(lb, "event:rogue_toll" if n % 2 else "event:village_boars", 100.0, n)
		won += int(rb.result == "victory"); hp += float(rb.hp_frac)
	print("INFO first fights at the 1st Layer: %d of 12 won, %.2f of the health left" % [won, hp / 12.0])
	check(won >= 8, "most first fights can be won by the auto-battle")
	print("RESULT: %s" % ("OK" if fails == 0 else "%d FAILED" % fails)); quit(1 if fails else 0)
