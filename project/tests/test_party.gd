extends SceneTree
## DESIGN/39 A (L5): friends travel with you, fight beside you, are wounded, die, go home; never in duels and exams.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk() -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var c := Cultivator.create("Hero", "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_party"
	l.rng.seed = 77
	c.birth_day = c.day - 24.0 * Cultivation.DAYS_PER_YEAR
	c.realm = 1
	c.layer = 9
	c.location = "forest_edge"
	Souls.state(l)
	return l

func fight(l: Life, id: String, seed_val: int) -> Dictionary:
	var o := l.fight_opts(id)
	o["headless"] = true
	o["seed"] = seed_val
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup(o.mode, o)
	w.player_auto = true
	w.simulate(150.0, 1.0 / 30.0)
	var r := w.life_result()
	r["party"] = w.party.size()
	r["names"] = w.party.map(func(a): return a.fname)
	w.queue_free()
	return r

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame
	var l := mk()
	var them := Souls.living(l).filter(func(p): return int(p.realm) == 1 and int(p.layer) >= 7 and int(p.layer) <= 11).slice(0, 4)
	check(Party.blocked(l, them[0]) == "you are not close enough", "a stranger does not come along")
	for p in them:
		p.inj = 0.0
		Bonds.remember(l, p, "rescue", "me", "You saved a life.", 2.0)
	check(Party.join(l, them[0]) != "" and Party.join(l, them[1]) != "" and Party.list(l).size() == 2, "two friends come along")
	check(Party.join(l, them[2]) == "" and Party.blocked(l, them[2]) == "two companions are enough", "a third one does not")
	l.travel_leg("hunters_camp")
	check(them[0].loc == "hunters_camp" and them[1].loc == "hunters_camp" and Souls.here(l).any(func(p): return p.id == them[0].id), "they go where you go")
	l.c.location = "forest_edge"
	var alone := 0
	var wins := 0
	var hp0 := 0.0
	var hp1 := 0.0
	var N := 6
	var pr: Array = l.world.party
	for i in N:
		l.world.party = pr
		var a := fight(l, "hunt:baishou", i)
		if i == 0:
			check(int(a.party) == 3 and a.names.has(them[0].name) and (a.allies as Dictionary).size() == 2, "they stand beside you in a hunt: %s" % ", ".join(a.names))
		wins += 1 if a.result == "victory" else 0
		hp1 += float(a.hp_frac)
		l.world.party = []
		var b := fight(l, "hunt:baishou", i)
		alone += 1 if b.result == "victory" else 0
		hp0 += float(b.hp_frac)
	print("   %d hunts: %d won together (%.2f Vitality left), %d alone (%.2f)" % [N, wins, hp1 / N, alone, hp0 / N])
	check(wins >= alone and hp1 >= hp0 - 0.3, "help helps")
	l.world.party = pr
	for id in ["event:soul_spar", "event:soul_duel", "tribulation", "event:exam_spar", "event:elder_test"]:
		check(not Party.allowed(id), "nobody helps in " + id)
	check(Party.allowed("event:rogue_toll") and Party.allowed("king:baishou"), "but in an ambush and against a king")
	# afterwards
	var st := l.c.spirit_stones
	var before := Bonds.opinion(l, them[0])
	var lines := Party.after_fight(l, {"result": "victory", "allies": {them[0].id: true, them[1].id: false}}, 100)
	print("   ", " | ".join(lines))
	check(l.c.spirit_stones == st - 40 and Bonds.opinion(l, them[0]) > before, "they take their share, and danger binds")
	check(them[1].has("died") or float(them[1].inj) >= 60.0, "who falls is badly hurt")
	check(not Party.has(l, them[1].id), "and goes home")
	var dead := 0
	for i in 300:
		var q := Souls._add(l, "ally%d" % i, "", 1, 9, 20.0, 30.0, l.c.day)
		l.world.party = [{"id": q.id, "until": l.c.day + 60.0}]
		Party.after_fight(l, {"result": "defeat", "allies": {q.id: false}}, 0)
		dead += 1 if q.has("died") else 0
	print("   300 who fell in a lost fight: %d died" % dead)
	check(dead > 10 and dead < 80, "some of them die")
	l.world.party = []
	Party.join(l, them[2])
	for i in 3:
		l.c.day += 30.0
		Souls.month(l)
	check(not Party.has(l, them[2].id) and l.news.any(func(n): return String(n).contains("has to go home")), "after 60 days they go home")
	check(Party.blocked(l, them[2]).begins_with("again in"), "and rest for a month")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
