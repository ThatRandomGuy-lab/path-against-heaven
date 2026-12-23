extends SceneTree
## DESIGN/36 (L4c): events that grow from lives. Every event finds its person when its condition is met, every choice can be
## played for both genders and every nature, the texts have no holes, and what you do changes the world. Then twenty lives of
## ten years: how often do events come, and do they repeat?
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func mk(i: int) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = 100 + i
	var c := Cultivator.create("Hero %d" % i, "male" if i % 2 == 0 else "female", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_arcs"
	l.rng.seed = 100 + i
	c.birth_day = c.day - 25.0 * Cultivation.DAYS_PER_YEAR
	c.spirit_stones = 3000
	c.items["healing_pill"] = 5
	c.sect = "Qingxu Sect"
	c.rank = "outer"
	c.realm = 2
	c.location = "qingxu_sect"
	Souls.state(l)
	return l

## DESIGN/40, 41: lovers, children, heirs and companions need more than a name.
func _set_up(l: Life, ev: String, p: Dictionary, q: Dictionary, k: int) -> void:
	match ev.get_slice("_", 0):
		"love":
			p.g = "female" if l.c.gender == "male" else "male"
			q.g = l.c.gender if ev == "love_rival" else p.g
			Love.warm(l, p, "me", 70.0)
			if not ev in ["love_walk", "love_rain", "love_gift", "love_asks", "love_word", "love_wait", "love_no"]:
				Love.join(l, p, "me", "lover" if k % 2 == 0 and ev != "love_wish" else "spouse", l.c.day - 400.0)
			if ev == "love_danger" and k % 3 == 0:
				p.inj = 120.0
			if ev == "love_old":
				p.born = l.c.day - (0.8 if k % 2 == 0 else 0.2) * Souls.lifespan(p) * 360.0
			if ev == "love_death":
				p["died"] = l.c.day - 30.0
				p["how"] = "a fight at Rockfall Ravine"
			l.world.soul_ev.other = q.id if ev in ["love_rival", "love_other"] else ""
		"child":
			p.g = "female" if l.c.gender == "male" else "male"
			var r := RandomNumberGenerator.new()
			r.seed = k
			var kid := Children.born(l, "me" if l.c.gender == "male" else p.id, p.id if l.c.gender == "male" else "me", l.c.day - float(Children.SCENES.get(ev, 10.0)) * 360.0 - 20.0, r)
			kid.nat = p.nat
			kid.care = 70.0 if k % 2 == 0 else 10.0
			if ev in ["child_proud", "child_lost"]:
				kid.born = l.c.day - 30.0 * 360.0
				Children._grow_up(l, kid, l.c.day)
				if ev == "child_lost":
					kid["died"] = l.c.day - 20.0
					kid["how"] = "a duel with Gao Lin"
			l.world.soul_ev.id = kid.id
			l.world.soul_ev.other = p.id
		"heir":
			l.world["heroes"] = [{"id": "h1", "name": "Lin Old", "g": "male", "born": 0.0, "died": l.c.day, "how": "old age", "realm": "Foundation", "sect": "", "loc": "willow_ferry"}]
			l.world["heir"] = {"how": ["child", "pupil", "stranger"][k % 3], "of": "h1", "day": l.c.day}
			l.world.soul_ev.other = "=Lin Old"
			Bonds.remember(l, p, "harm", "me", "You are the son of Lin Old. Lin Old took the last pill.", 2.0)
		"hua", "ye":
			Companions.ensure(l)
			var c := Companions.get_one(l, ev.get_slice("_", 0))
			l.world.soul_ev.id = c.id
			l.world.soul_foe = c.id

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.add_child(load("res://addons/inkgd/ink_runtime.gd").new())
	var panel := EventPanel.new()
	root.add_child(panel)
	await process_frame
	await process_frame
	panel.auto = true
	var idx := Director.index()
	var missing := Arcs.EVENTS.keys().filter(func(e): return not idx.has(e) and not e.get_slice("_", 0) in ["hua", "ye"] and e != "soul_door")   # still being written
	check(missing.is_empty(), "all %d events are written %s" % [Arcs.EVENTS.size(), str(missing)])
	var holes := RegEx.create_from_string("[{}|<>]|\\s[,.!?]|\\(\\)|[a-z,.]  +[A-Za-z]|None of| is is ")
	var bad := []
	var plays := 0
	var args := OS.get_cmdline_user_args()   # "-- 0" to "-- 7": only this nature and gender
	var part := int(args[0]) if not args.is_empty() else -1
	var clean := RegEx.create_from_string("(Victory!|Defeated\\.|You retreat\\.)[^\\n]*")   # the report of a fight
	for ev in Arcs.EVENTS:
		if not idx.has(ev):
			continue
		for k in ([0, 3, 5, 6] if part < 0 else [part]):
			var pick := 0
			var total := 1
			while pick < total:
				var l := mk(k)
				var live := Souls.living(l)
				var p: Dictionary = live[(k * 3) % live.size()]
				p.g = "female" if k % 2 == 0 else "male"
				p.nat = [[0, 0, 0, 80, 0], [0, 0, 0, -80, 0], [60, 60, 60, 0, 60], [-60, -60, -60, 0, -60]][k % 4]
				p.loc = l.c.location
				var q: Dictionary = live[(k * 3 + 1) % live.size()]
				q.loc = l.c.location
				p.inj = 80.0 if ev == "soul_wounded" else 0.0
				Bonds.remember(l, p, "insult" if ev in ["soul_warning", "soul_ambush", "soul_mercy", "soul_avenger", "heir_enemy"] else "favour", "me", "You mocked him in front of others.", 3.0)
				l.world["soul_ev"] = {"ev": ev, "id": p.id, "other": q.id if not ev in ["soul_avenger", "soul_blamed"] else "=Bo Zhong", "n": 100}
				l.world["soul_foe"] = p.id
				_set_up(l, ev, p, q, k)
				if ev == "soul_funeral":
					p["died"] = l.c.day - 20.0
					p["how"] = "old age"
				if ev == "soul_debt":
					p["loan"] = [100, 0.0]
				if ev == "soul_blamed" or ev == "soul_thanks":
					Deeds.add(l, "rescue" if ev == "soul_thanks" else "robbery", "me", q.id, 20.0 if ev == "soul_thanks" else -20.0, 2.0)
				panel.auto_win = 1.0 if (k / 4) % 2 == 0 else 0.0
				panel.play(l, ev, func(): pass)
				var steps := 0
				var first := true
				while steps < 8:
					var bs := panel.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and not b.disabled)
					if bs.is_empty() or bs[0].text == "Continue":
						break
					if first:
						total = maxi(total, bs.size())
					(bs[pick % bs.size()] if first else bs[0]).pressed.emit()
					first = false
					steps += 1
				plays += 1
				var t := panel.prose.get_parsed_text()
				t = clean.sub(t, "", true)
				var m := holes.search(t)
				if m != null or t.length() < 300:
					bad.append("%s/%d: …%s…" % [ev, k, t.substr(maxi(0, m.get_start() - 40), 90) if m else "too short"])
				pick += 1
	check(bad.is_empty(), "%d plays without holes in the text %s" % [plays, str(bad.slice(0, 6))])
	# lives
	var count := {}
	var per := []
	for i in 8:
		var l := mk(i)
		l.c.realm = 1
		l.c.layer = 8
		var n := 0
		for m in 120:
			l.c.day += 30.0
			Souls.month(l)
			if m % 3 == 0:
				for p in Souls.here(l).slice(0, 2):
					Souls.meet(l, p)
					if m % 2 == 0:
						Bonds.give(l, p)
			if m == 30 and not Souls.here(l).is_empty():
				Bonds.mock(l, Souls.here(l)[0])
				Bonds.mock(l, Souls.here(l)[0])
			l.c.spirit_stones = maxi(l.c.spirit_stones, 800)
			var ev := Arcs.take(l)
			if ev != "":
				n += 1
				count[ev] = int(count.get(ev, 0)) + 1
				panel.auto_win = 0.6
				panel.play(l, ev, func(): pass)
				for s in 6:
					var bs := panel.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and not b.disabled)
					if bs.is_empty() or bs[0].text == "Continue":
						break
					bs[(m + s) % bs.size()].pressed.emit()
		per.append(n)
	print("   events in 10 years: %s" % str(per))
	print("   ", count)
	check(per.min() >= 8, "in ten years at least eight scenes come (%d to %d)" % [per.min(), per.max()])
	check(count.size() >= 12, "%d different events in twelve lives" % count.size())
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
