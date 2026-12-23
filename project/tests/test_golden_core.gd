extends SceneTree
## DESIGN/39 part G: the Golden Core and the Nascent Soul. The grade of the core, what both steps need, both tribulations
## won and failed on all three difficulties, the real storms with a bot, saves, chapters 3 and 4 of the story, the great
## pills at the auction, and a whole life of pure cultivation for good and bad roots ("Numbers to hold").

var fails := 0
func check(ok: bool, m: String) -> void:
	print(("PASS " if ok else "FAIL ") + m)
	if not ok:
		fails += 1

## A life without the world around it (no souls, no saves): years pass in no time. The gem gives its yearly insight.
class Quiet extends Life:
	func _world_time(days: float) -> void:
		world.tick = float(world.tick) + days
		while float(world.tick) >= MONTH:
			world.tick = float(world.tick) - MONTH
			Story.month(self)
	func autosave(_why := "") -> void:
		pass

func hero(elements: int, sd: int, difficulty := "cultivator", heart := 30.0, g := "male") -> Cultivator:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var els := {}
	for i in elements:
		els[Talents.FIVE[i]] = [0, 90, 65, 50, 50, 50][elements]
	var a := Attributes.neutral()
	a["dao_heart"] = heart
	return Cultivator.create("Lin Mo", g, "willow_ferry", {"elements": els, "fused": []}, "choice", difficulty, "choose", rng, {"physique": {}, "bone": {}, "eye": {}, "attrs": a})

## At the Peak of Foundation (realm 2) or Core (realm 3) with a full bar and both pills.
func at_peak(c: Cultivator, realm: int) -> void:
	c.realm = realm
	c.layer = 3
	c.foundation = 2
	c.core = 5 if realm >= 3 else 0
	c.base = c.needed()
	c.birth_day = c.day - (100.0 if realm == 2 else 260.0) * Cultivation.DAYS_PER_YEAR
	c.items = {"core_pill": 1, "soul_pill": 1}

func quiet(realm: int, difficulty := "cultivator", sd := 5, heart := 45.0) -> Quiet:
	var l := Quiet.new()
	l.c = hero(3, sd, difficulty, heart)
	l.c.flags.erase("recruit_day")
	l.rng.seed = sd
	l.slot = "test_golden"
	at_peak(l.c, realm)
	return l

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	GameSettings.load_once()
	_numbers()
	_grades()
	_needs()
	_won_and_failed()
	_inside_the_realms()
	_saves()
	_ages()
	_auction()
	await _storms_and_story()
	_pace()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_golden.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _numbers() -> void:
	var want := {9: [0.9, 0.9], 7: [0.9, 0.9], 6: [1.0, 1.0], 4: [1.0, 1.0], 3: [1.12, 1.15], 2: [1.12, 1.15], 1: [1.25, 1.3]}
	check(want.keys().all(func(g): return GoldenCore.kind(g)[3] == want[g][0] and GoldenCore.kind(g)[4] == want[g][1]), "the nine grades give what DESIGN/39 says")
	var l := quiet(2)
	var p0: Dictionary = l.fight_opts("hunt").hero_stats
	var g0 := Cultivation.gain_per_day(l.c)
	l.c.core = 1
	check(is_equal_approx(l.fight_opts("hunt").hero_stats.power, p0.power) and is_equal_approx(Cultivation.gain_per_day(l.c), g0), "a core counts for nothing before Core Formation")
	l.c.realm = 3
	var by := {}
	for g in [0, 5, 1, 9]:
		l.c.core = g
		var hs: Dictionary = l.fight_opts("hunt").hero_stats
		by[g] = [hs.power, hs.hp, Cultivation.gain_per_day(l.c)]
	check(by[0] == by[5] and is_equal_approx(by[1][0], by[5][0] * 1.25) and is_equal_approx(by[1][1], by[5][1] * 1.25) and is_equal_approx(by[1][2], by[5][2] * 1.3), "a Heavenly Core: power and Vitality ×1.25, cultivation ×1.3")
	check(is_equal_approx(by[9][0], by[5][0] * 0.9) and is_equal_approx(by[9][2], by[5][2] * 0.9), "a Dull Core: ×0.9")
	l.c.core = 3
	check(GoldenCore.badge(l.c) == "Golden Core, 3rd Grade" and GoldenCore.badge(l.c, true) == "Golden Core, 3rd Grade", "the badge shows the core from Core Formation on")
	l.c.realm = 2
	check(GoldenCore.badge(l.c) == "Standard" and GoldenCore.badge(l.c, true) == "Standard Foundation", "and the foundation before it")
	var same := true
	for r in [1, 2]:
		for y in (range(1, 16) if r == 1 else [0, 1]):
			l.c.realm = r
			l.c.layer = y
			same = same and GoldenCore.lesson_bar(l.c) == l.c.needed() and GoldenCore.insight_bar(l.c) == l.c.needed()
	check(same and Cultivation.base_needed(2, 0) == 4000.0 and Cultivation.base_needed(2, 1) == 6400.0, "Qi Condensation and the early Foundation are as they were")
	var up := true
	for k in range(1, 12):
		up = up and Cultivation.base_needed(2 + k / 4, k % 4) > Cultivation.base_needed(2 + (k - 1) / 4, (k - 1) % 4)
	check(up, "every bar is longer than the one before it")

func _grades() -> void:
	check(GoldenCore.grade_of(-100.0) == 9 and GoldenCore.grade_of(0.0) == 7 and GoldenCore.grade_of(10.0) == 6 and GoldenCore.grade_of(50.0) == 3 and GoldenCore.grade_of(100.0) == 1, "quality to grade: 9 is the lowest, 1 the highest")
	var l := quiet(2, "cultivator", 5, 30.0)
	var plain := GoldenCore.forecast(l)
	check(int(plain.grade) in [5, 6, 7], "an ordinary cultivator: %s (quality %d: %s)" % [GoldenCore.title(plain.grade), roundi(plain.score), plain.text])
	l.c.injury_days = 50.0
	check(float(GoldenCore.forecast(l).score) < float(plain.score), "wounds make it worse")
	l.c.injury_days = 0.0
	l.c.foundation = 4
	var better := GoldenCore.forecast(l)
	check(float(better.score) == float(plain.score) + 20.0, "a Perfect Foundation carries a better core")
	l.c.base = l.c.needed() * 1.5
	check(float(GoldenCore.forecast(l).score) == float(better.score) + 25.0, "so does an overfilled bar")
	l.c.attrs["dao_heart"] = 58.0
	l.c.flags["craft"] = {"fine": {"core_pill": 1}}
	var best := GoldenCore.forecast(l)
	check(int(best.grade) == 1 and String(best.text).contains("pill halo +15"), "with everything prepared: %s (%s)" % [GoldenCore.title(best.grade), best.text])

func _needs() -> void:
	var l := quiet(2)
	check(l.can_major() and not l.can_minor() and GoldenCore.missing(l.c).is_empty(), "the Peak of Foundation, a full bar and the pill: it can begin")
	l.c.items = {}
	check(GoldenCore.missing(l.c).size() == 1 and String(GoldenCore.missing(l.c)[0]).contains("Core-Condensing Pill"), "without the pill it says so")
	l.c.base = 10.0
	check(not l.can_major() and GoldenCore.missing(l.c).size() == 2, "and without a full bar")
	l.c.layer = 1
	l.c.base = l.c.needed()
	check(not l.can_major() and l.can_minor() and GoldenCore.page(l).is_empty() and GoldenCore.missing(l.c).is_empty(), "Middle Stage: an ordinary breakthrough")
	var n := quiet(3, "cultivator", 5, 39.0)
	check(n.can_major() and GoldenCore.missing(n.c).size() == 1 and String(GoldenCore.missing(n.c)[0]).contains("Dao Heart 40"), "the Nascent Soul asks for Dao Heart 40")
	n.c.attrs["dao_heart"] = 40.0
	check(GoldenCore.missing(n.c).is_empty(), "with 40 it can begin")
	for l2 in [quiet(2), quiet(3)]:
		var all := " ".join(GoldenCore.page(l2).map(func(r): return r[0]))
		check(all.contains(["six waves", "nine waves"][l2.c.realm - 2]) and all.contains("8–20 years") and all.contains("up in any case") and not all.contains("%s"), "the page to %s tells the waves and the risk" % Cultivation.REALMS[l2.c.realm + 1])
	var o := quiet(3).tribulation_opts()
	check(o.trib.waves == 9 and o.has("child") and not o.get("allies", []).size() > 0, "nine waves, you as a child, and nobody beside you")
	check(quiet(2).tribulation_opts().trib.waves == 6 and not quiet(2).tribulation_opts().has("child"), "six waves for the core")
	var q := quiet(3)
	var hd := q.heart_demon_mult()
	q.c.flags["craft"] = {"fine": {"soul_pill": 1}}
	check(is_equal_approx(q.heart_demon_mult(), hd * GoldenCore.HALO_CALM), "a halo on the Soul-Birth Pill calms the heart demon")
	for g in ["male", "female"]:
		var y := Looks.fighter(hero(3, 9, "cultivator", 45.0, g).person(), 15.0, 1000.0, "", "none")
		check(not y.rig.begins_with("f_adult") and y.body.keys().all(func(k): return k in BodyShape.YOUTH_SLIDERS), "the %s child is drawn with the youth's figure (%s)" % [g, y.rig])

func _won_and_failed() -> void:
	for diff in ["mortal", "cultivator", "heaven"]:
		for realm in [2, 3]:
			var to: String = Cultivation.REALMS[realm + 1]
			var pill: String = ["core_pill", "soul_pill"][realm - 2]
			var w := quiet(realm, diff)
			var span := w.c.lifespan()
			var body := w.c.attr("body")
			var lines := w.apply_fight({"fight": "tribulation", "result": "victory"})
			check(w.c.realm == realm + 1 and w.c.layer == 0 and w.c.base < w.c.needed() * 0.1 and w.c.core in range(1, 10) and int(w.c.items[pill]) == 0, "%s, won: %s, %s" % [diff, w.c.label(), GoldenCore.badge(w.c)])
			check(w.c.lifespan() > span * 1.9 and w.c.attr("body") == body + 6.0 and lines.size() >= 3, "%s: lifespan %d, and the body is remade" % [to, roundi(w.c.lifespan())])
			var years := []
			var back := 0
			var dead := 0
			for sd in 40:
				var f := quiet(realm, diff, 100 + sd)
				var a0 := f.c.age_years()
				f.apply_fight({"fight": "tribulation", "result": "defeat"})
				if sd == 0:
					check(int(f.c.items[pill]) == 0 and f.c.realm == realm, "%s, failed: the pill is gone, the realm stays" % diff)
				dead += int(not f.c.alive)
				if f.c.alive:
					years.append(f.c.age_years() - a0)
					back += int(f.c.layer == 2)
					if f.c.injury_days <= 0.0 or f.c.bar_full():
						check(false, "a failed attempt wounds and empties the bar")
			match diff:
				"mortal": check(dead == 0 and back == 0 and years.min() >= 3.0 and years.max() <= 8.0, "Mortal, %s failed: %.1f to %.1f years" % [to, years.min(), years.max()])
				"cultivator": check(dead == 0 and back in range(6, 24) and years.min() >= 8.0 and years.max() <= 20.0, "Cultivator, %s failed: %.1f to %.1f years, %d of 40 fall back one stage" % [to, years.min(), years.max(), back])
				"heaven": check(dead == 40, "Heaven-Defier, %s failed: death" % to)
			var again := quiet(realm, diff, 7)
			again.apply_fight({"fight": "tribulation", "result": "fled"})
			check(again.c.alive, "%s: whoever flees from the storm lives" % diff)
	var e := quiet(2)
	e.c.flags["craft"] = {"fine": {"core_pill": 1}}
	e.apply_fight({"fight": "tribulation", "result": "defeat"})
	check(Craft.fine(e.c, "core_pill") == 0 and int(e.c.flags.craft.fine.get("core_pill", 0)) == 0, "a pill with a halo is used up too")
	var old := quiet(2, "mortal")
	old.c.birth_day = old.c.day - (old.c.death_age() - 1.0) * Cultivation.DAYS_PER_YEAR
	var last := old.apply_fight({"fight": "tribulation", "result": "defeat"})
	check(not old.c.alive and String(last[-1]).contains("lifespan"), "too old for a failure: the years run out")
	var s := quiet(3)
	s.c.layer = 1
	s.c.flags.merge({"lamp_art": true, "captives": [{"kind": "cultivator", "name": "Host", "realm": 2, "layer": 1, "npc": {}}]}, true)
	s.c.items["soul_lamp"] = 1
	s.c.attrs["soul"] = 60.0
	s.die("a test")
	check(not s.c.alive or (s.c.realm == 2 and s.c.core == 0), "whoever wakes in a weaker body has no core")

func _inside_the_realms() -> void:
	for realm in [3, 4]:
		var l := quiet(realm)
		l.c.layer = 0
		var tries := 0
		while l.c.layer < 3 and tries < 60:
			l.c.base = l.c.needed()
			if tries == 0:
				check(l.can_minor() and not l.can_major(), "%s: the next stage is an ordinary breakthrough" % l.c.label())
			var ch := Cultivation.minor_chance(l.c)
			if ch < 0.05 or ch > 0.95:
				check(false, "a sane chance")
			l.minor_breakthrough()
			tries += 1
		check(l.c.layer == 3 and l.c.realm == realm, "%s after %d attempts" % [l.c.label(), tries])
	var e := quiet(4)
	check(GoldenCore.at_end(e.c) and not e.can_major() and not e.can_minor() and String(GoldenCore.page(e)[0][0]).contains("the sky that Heaven has closed") and GoldenCore.peak_text(e.c).contains("Nascent Soul"), "the Peak of the Nascent Soul is the end, and it says so")

func _saves() -> void:
	var l := Life.start_new(hero(3, 3), 3, "test_golden")
	at_peak(l.c, 3)
	l.c.core = 2
	l.autosave()
	var back := Life.load_life("test_golden")
	check(back != null and back.c.core == 2 and back.c.realm == 3 and typeof(back.c.core) == TYPE_INT and GoldenCore.badge(back.c) == "Golden Core, 2nd Grade", "the core is saved and loaded")
	var d: Dictionary = l.c.to_dict()
	d.erase("core")
	d["realm"] = 2
	var c := Cultivator.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(c.core == 0 and GoldenCore.badge(c) == "Standard", "a save from before the core loads")
	d["realm"] = 3
	c = Cultivator.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(GoldenCore.power(c) == 1.0 and GoldenCore.badge(c) == "Standard", "even one that says Core Formation")

func _ages() -> void:
	var c := hero(3, 4)
	at_peak(c, 3)
	check(absf(c.lifespan() / 500.0 - 1.0) < 0.1, "a Golden Core lives about 500 years (%d)" % roundi(c.lifespan()))
	var seen := []
	for a in [60.0, 200.0, 400.0]:
		c.birth_day = c.day - a * Cultivation.DAYS_PER_YEAR
		seen.append(PersonLook.stage(c.age_years(), c.lifespan())[0])
		check(c.alive and not c.declining() and not Looks.hero(c).layers.is_empty(), "at %d the hero has a face and is not declining" % roundi(a))
	check(seen[0] == 0 and seen[1] in [1, 2] and seen[2] == 3, "young at 60, mature at 200, old at 400 (%s)" % str(seen))
	c.realm = 4
	check(PersonLook.stage(c.age_years(), c.lifespan())[0] <= 1, "the Nascent Soul makes the old face young again")
	var l := quiet(3)
	l.c.birth_day = l.c.day - (l.c.lifespan() - 0.5) * Cultivation.DAYS_PER_YEAR
	l.pass_time(360.0)
	check(not l.c.alive and l.c.cause_of_death.begins_with("old age"), "and the lifespan ends in the fifth century")

func _auction() -> void:
	var gaps := {"core_pill": [], "soul_pill": []}
	for sd in 6:
		var l := quiet(3, "cultivator", sd)
		l.c.birth_day -= sd * 100.0
		var last := {}
		for n in 900:
			for id in Auction.great(l, n):
				if last.has(id):
					gaps[id].append((n - last[id]) / 3.0)
				last[id] = n
	check(gaps.core_pill.min() >= 4.0 and gaps.core_pill.max() <= 8.0, "a Core-Condensing Pill every %.1f to %.1f years" % [gaps.core_pill.min(), gaps.core_pill.max()])
	check(gaps.soul_pill.min() >= 20.0 and gaps.soul_pill.max() <= 40.0, "a Soul-Birth Pill every %.1f to %.1f years" % [gaps.soul_pill.min(), gaps.soul_pill.max()])
	for id in ["core_pill", "soul_pill"]:
		var paid := []
		var worth := int(Cultivation.HUB_ITEMS[id].worth)
		for sd in 8:
			var l := quiet(3, "cultivator", 20 + sd)
			l.c.birth_day -= sd * 500.0   # other people, other dice
			l.c.items = {}
			var n := 0
			while not Auction.great(l, n).has(id):
				n += 1
			l.c.day = Auction.day_of(n) - 60.0
			var told := " ".join(Auction.journal(l)).contains(Cultivation.HUB_ITEMS[id].name)
			l.c.day += 60.0
			l.c.spirit_stones = 60000
			while Auction.next_lot(l):
				var guard := 0
				while not l.world.auction.bid.over and guard < 200:
					guard += 1
					if String(Auction.lot(l).get("id", "")) == id:
						Auction.bid(l)
					else:
						Auction.stop(l)
				if String(Auction.lot(l).get("id", "")) == id:
					paid.append(int(Auction.lot(l).sold.price))
			if int(l.c.items.get(id, 0)) != 1 or not told:
				check(false, "the pill is announced and sold")
		check(paid.size() == 8 and paid.min() >= worth * 0.5 and paid.max() <= worth * 1.4, "%s: worth %d, sold for %d to %d" % [Cultivation.HUB_ITEMS[id].name, worth, paid.min(), paid.max()])

## Two real storms with the fighting bot, and after each the chapter of the story that waits for it.
func _storms_and_story() -> void:
	var l := Life.start_new(hero(3, 11), 11, "test_golden")
	var c := l.c
	c.flags["recruit_done"] = true
	c.flags["came_of_age"] = true
	for k in c.attrs:
		c.attrs[k] = 45.0
	Story.begin(l, {})
	for b in Story.BEATS:   # chapters 0 to 2 are behind you
		if int(b[1]) <= 2:
			Story.state(l).seen.append(b[0])
	var p := EventPanel.new()
	p.auto = true
	p.auto_win = 1.0
	root.add_child(p)
	await process_frame
	for realm in [2, 3]:
		c.combat_items = {"pill_vitality": 5, "pill_qi": 4}
		at_peak(c, realm)
		check(Story.next(l) != ("mirror_speaks" if realm == 2 else "road_to_tianhen"), "before the step the next chapter waits")
		var o := l.tribulation_opts()
		o["headless"] = true
		o["seed"] = 5
		var w := CombatWorld.new()
		root.add_child(w)
		w.setup("tribulation", o)
		w.player_auto = true
		var t := 0.0
		var storm := 0.0
		var waves := 0
		while w.running and t < 300.0:
			w.step(1.0 / 60.0)
			t += 1.0 / 60.0
			waves = maxi(waves, w.trib_phase)
			if w.boss == null:
				storm = t
		var demon: String = w.boss.fname if w.boss != null else ""
		check(waves == [6, 9][realm - 2] and demon == ["Heart Demon · Lin Mo", "The child you were"][realm - 2], "%s: %d waves, then \"%s\"" % [w.title, waves, demon])
		check(w.result == "victory" and t < 150.0, "the bot wins after %d seconds (storm %d)" % [roundi(t), roundi(storm)])
		l.apply_fight(w.life_result())
		w.queue_free()
		check(c.realm == realm + 1, "%s" % c.label())
		var want := Story.BEATS.filter(func(b): return int(b[1]) == realm + 1).map(func(b): return b[0])
		var got := []
		for i in 14:
			c.day += 31.0
			c.location = "willow_ferry"
			var id := Story.take(l)
			if id == "":
				continue
			got.append(id)
			p.play(l, id, func(): pass)
			for k in 40:
				var open := p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and not b.disabled)
				if open.is_empty():
					check(false, "%s has no choice" % id)
					break
				open[0].pressed.emit()
				if open.size() == 1 and String(open[0].text) == "Continue":
					break
		check(got == want and c.alive, "chapter %d is played: %s" % [realm + 1, ", ".join(got)])
	check(Story.chapter(l) == 4 and String(Story.state(l).over) != "", "the main story has its end (%s)" % Story.state(l).over)
	p.queue_free()

## "Numbers to hold": pure cultivation without a fight. Two years behind the door, then a year of other things on the road; three
## of four tribulations are won.
func _pace() -> void:
	var mid := {}
	for n in [1, 3, 5]:
		var took := {3: [], 4: []}
		var died := 0
		for sd in 15:
			var l := Quiet.new()
			l.c = hero(n, 100 + sd)
			var c := l.c
			l.rng.seed = 100 + sd
			l.slot = "test_golden"
			c.flags.erase("recruit_day")
			Story.state(l).seen.append("gem_awakening")
			for i in 14:
				Cultivation.grow_seed(c, Cultivation.SEED_GROW_BREAK)
			Cultivation.grow_seed(c, Cultivation.SEED_GROW_FOUNDATION)
			c.realm = 2
			c.layer = 0
			c.foundation = 2
			c.birth_day = c.day - 23.0 * Cultivation.DAYS_PER_YEAR
			var luck := RandomNumberGenerator.new()
			luck.seed = sd * 7 + 1
			var from := c.age_years()
			var sealed := 0.0
			while c.alive and c.realm < 4:
				if l.can_major():
					c.items = {"core_pill": 1, "soul_pill": 1}
					var was := c.realm
					l.apply_tribulation({"result": "victory" if luck.randf() < 0.75 else "defeat"})
					if c.realm > was:
						took[c.realm].append(c.age_years() - from)
						from = c.age_years()
						c.attrs["dao_heart"] = 45.0
				elif l.can_minor():
					l.minor_breakthrough()
				elif sealed < 720.0:
					sealed += float(l.seclude_step(720.0 - sealed).days)
				else:
					sealed = 0.0
					l.pass_time(360.0, true, Cultivation.ROAD_RATE)
			died += int(not c.alive)
		for k in took:
			took[k].sort()
		mid[n] = [took[3][took[3].size() / 2], took[4][took[4].size() / 2]]
		print("INFO root of %d: Foundation → Core %d years (%d to %d), Core → Nascent Soul %d years (%d to %d), %d of 15 died of age" % [n,
			mid[n][0], took[3][0], took[3][-1], mid[n][1], took[4][0], took[4][-1], died])
	check(mid[3][0] >= 60.0 and mid[3][0] <= 110.0, "a common root: 60 to 110 years from Foundation to Core (%d)" % mid[3][0])
	check(mid[1][0] >= 30.0 and mid[1][0] <= 60.0, "a good root: 30 to 60 (%d)" % mid[1][0])
	check(mid.values().all(func(m): return m[1] >= 120.0 and m[1] <= 260.0), "Core to Nascent Soul: 120 to 260 years")
	check(mid[1][0] < mid[3][0] and mid[3][0] < mid[5][0] and mid[1][1] < mid[3][1] and mid[3][1] < mid[5][1], "the better root is always faster")
