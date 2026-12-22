extends SceneTree
## M1b.3 (DESIGN/19 §10): homes, the recruiting elder and the Recommendation Letter, the sect entrance
## examinations (show or hide the root, rank, gifts), discovery, revealing, the guest seat, old saves, and a walk
## through every branch of the new Ink events. Also the M1b.2c 2.6 yearly timing and the Blood Pit rules.
var fails := 0
var p: EventPanel

const ROOTS := {
	1: {"elements": {"metal": 90}, "fused": []},
	2: {"elements": {"metal": 65, "water": 65}, "fused": []},
	3: {"elements": {"metal": 50, "water": 50, "wood": 50}, "fused": []},
	4: {"elements": {"metal": 50, "water": 50, "wood": 50, "fire": 50}, "fused": []},
	5: {"elements": {"metal": 50, "water": 50, "wood": 50, "fire": 50, "earth": 50}, "fused": []},
}

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start := "qinghe_city", seed_val := 7, tier := 3) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, (ROOTS[tier] as Dictionary).duplicate(true), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_exams")

## Move the calendar to this sect's examination day (keeping the year) and stand at its gate.
func to_exam(l: Life, loc: String) -> void:
	var y := floorf(l.c.day / 360.0)
	l.c.day = y * 360.0 + float(SectExam.EXAMS[loc].day) + 1.0
	l.c.location = loc

func _live() -> Array:
	return p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion() and not (b as Button).disabled)

func _press(prefix: String) -> bool:
	for b in _live():
		if String(b.text).begins_with(prefix):
			b.pressed.emit()
			return true
	return false

func _text() -> String:
	return p.prose.get_parsed_text()

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	GameSettings.load_once()
	p = EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame
	_homes()
	_recruiter()
	_letter()
	_ranks()
	_gifts_and_reveal()
	_hiding()
	_discovery()
	_guest()
	_old_saves()
	_events()
	await process_frame
	await _walk()
	_resume()   # last: it asks for the combat scene, which this test never enters
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_exams.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)

# ---------------------------------------------------------------- homes
func _homes() -> void:
	var want := {"qinghe_city": 40, "willow_ferry": 30, "hunters_camp": 30, "cloudmist_town": 60, "puppet_village": 40, "wanbao_city": 80}
	check(Cultivation.HOMES.size() == 6 and want.keys().all(func(h): return Cultivation.HOMES.has(h) and int(Cultivation.HOMES[h].stones) == int(want[h])), "six homes with their starting stones")
	var bad := []
	var roads := []
	for id in Cultivation.HOMES:
		var h: Dictionary = Cultivation.HOMES[id]
		if not (h.has("name") and h.has("blurb") and h.danger in ["Low", "Medium", "High"] and WorldMap.LOCATIONS.has(h.location)):
			bad.append(id)
		var gates: Array = SectExam.EXAMS.keys() if String(h.sect) == "" else [h.sect]
		var near := 1e9
		for gate in gates:
			near = minf(near, float(WorldMap.route(h.location, gate).days))
		roads.append("%s %d" % [id, int(near)])
		if near > SectExam.LETTER_DAYS or gates.any(func(g): return float(WorldMap.route(h.location, g).days) > SectExam.LETTER_DAYS):
			bad.append(id)
		if String(h.sect) != "":
			for other in SectExam.EXAMS:
				if int(WorldMap.route(h.location, other).days) < int(near):
					bad.append(id + " nearest")
		var l := mk(id, 3)
		var c := l.c
		if not (c.start == id and c.sect == "" and c.rank == "none" and c.realm == 1 and c.layer == 1 and c.location == h.location and c.spirit_stones == int(h.stones)
				and float(c.caves[c.location].qi) == WorldMap.START_CAVE_QI and c.caves[c.location].kind == "own" and c.shown_root == 0
				and c.age_years() >= 15.0 and c.age_years() < 17.0 and not c.flags.get("sutra_blood", false) and l.dwelling(c.location) == "room"):
			bad.append(id + " life")
	check(bad.is_empty(), "every home has its data, a new sectless life with a room, and its nearest sect inside the letter's 60 days (days: %s) %s" % [", ".join(roads), str(bad)])
	check(not WorldMap.shown(mk("qinghe_city").c, "qinghe_outskirts") and WorldMap.shown(mk("wanderer").c, "qinghe_outskirts"), "Qinghe Outskirts is on the map only for who holds the hut")
	check(not String(WorldMap.loc("qingxu_sect").desc).contains("servant"), "Qingxu's place text no longer gives you a servant's hut")
	check(World.raid_villages(mk("qinghe_city")) == ["willow_ferry"], "raids do not strike a hidden place")
	var w := mk("wanbao_city", 9)
	w.c.spirit_stones = 500
	w.c.location = "wanbao_city"
	w.rent_room(1)
	check(is_equal_approx(w.density, WorldMap.ROOM_QI), "a Wanbao home can rent a Quiet Room")
	w.c.day += 40.0
	check(is_equal_approx(w.density, 1.0) and not w.open_air(), "and keeps its own room when the rent runs out")

# ---------------------------------------------------------------- the recruiter
func _recruiter() -> void:
	var days := {}
	for k in 60:
		days[int(mk("qinghe_city", 100 + k).c.flags.recruit_day)] = true
	check(days.keys().min() >= 20 and days.keys().max() <= 50 and days.size() > 10, "the recruiter's day is rolled between 20 and 50 (%d–%d)" % [days.keys().min(), days.keys().max()])
	var names := {"qinghe_city": "recruit_qingxu", "willow_ferry": "recruit_qingxu", "hunters_camp": "recruit_qingxu", "cloudmist_town": "recruit_xuanji", "puppet_village": "recruit_xuesha", "wanbao_city": "recruit_wanbao"}
	for h in names:
		var l := mk(h, 11)
		l.c.day = float(l.c.flags.recruit_day) - 1.0
		var early := SectExam.quiet_event(l)
		l.c.day += 1.0
		check(early == "" and SectExam.quiet_event(l) == names[h], "%s: nobody before the day, then %s" % [h, names[h]])
	var a := mk("qinghe_city", 12)
	a.c.day = 60.0
	a.c.location = "willow_ferry"
	check(SectExam.quiet_event(a) == "", "away from home he waits")
	a.c.location = "qinghe_city"
	a.c.day = 90.0
	check(SectExam.quiet_event(a) == "recruit_qingxu", "and is still there on day 90")
	a.c.day = 90.5
	check(SectExam.quiet_event(a) == "", "after day 90 he has gone")
	a.c.day = 60.0
	check(SectExam.take_quiet(a) == "recruit_qingxu" and SectExam.quiet_event(a) == "", "he comes only once")
	var b := mk("qinghe_city", 13)
	b.c.day = 60.0
	b.c.sect = "Qingxu Sect"
	check(SectExam.quiet_event(b) == "", "never once in a sect")
	check(SectExam.quiet_event(mk("wanderer", 14)) == "", "old starts get no recruiter")
	var s := mk("qinghe_city", 15)
	s.c.base = s.c.needed()   # a full bar would stop the seclusion first
	var r := s.seclude_step(360.0)
	check(r.stop == "recruit" and is_equal_approx(s.c.day, float(s.c.flags.recruit_day)), "a long seclusion at home breaks off when he arrives (day %.0f)" % s.c.day)
	SectExam.take_quiet(s)
	r = s.seclude_step(90.0)
	check(r.stop != "recruit", "and only that once")
	var t := mk("qinghe_city", 16)
	t.train("qi", 6)
	check(SectExam.quiet_event(t) == "recruit_qingxu", "training breaks off too (day %.0f)" % t.c.day)

# ---------------------------------------------------------------- the letter
func _letter() -> void:
	var a := mk("qinghe_city", 21)
	a.c.day = 30.0
	check(SectExam.blocked(a, "qingxu_sect").contains("opens in"), "without a letter the gate waits for its yearly day")
	var line := SectExam.recommend(a, "qingxu_sect")
	check(line.contains("Recommendation Letter 荐帖") and line.contains("60 days") and SectExam.letter_text(a).contains("60 days left") and SectExam.letter_text(a).contains("days' travel"), "the letter, and the hub's line: %s" % SectExam.letter_text(a))
	check(SectExam.blocked(a, "qingxu_sect") == "" and SectExam.gate_text(a, "qingxu_sect").contains("with your letter") and SectExam.blocked(a, "xuanji_sect") != "", "it opens that sect's gate only, on any day")
	a.c.day = 90.0 + 300.0
	a.c.flags["letter"] = {"loc": "qingxu_sect", "until": a.c.day - 1.0}
	check(not SectExam.has_letter(a, "qingxu_sect") and SectExam.letter_text(a) == "", "after 60 days it is worthless")
	var b := mk("qinghe_city", 22)
	b.c.day = 20.0
	SectExam.recommend(b, "qingxu_sect")
	b.c.day = 80.0
	check(SectExam.blocked(b, "qingxu_sect") == "", "good on its 60th day")
	b.c.day = 80.5
	check(SectExam.blocked(b, "qingxu_sect") != "", "and not after")
	b.c.day = 70.0
	b.c.location = "qingxu_sect"
	check(SectExam.begin(b, "qingxu_sect") == "exam_qingxu" and not b.c.flags.has("letter") and SectExam.blocked(b, "qingxu_sect").contains("tried this year"), "using it takes the year's attempt")
	b.c.birth_day = b.c.day - 21.0 * 360.0
	SectExam.recommend(b, "xuanji_sect")
	check(SectExam.blocked(b, "xuanji_sect").contains("20 or younger"), "no letter helps after 20")
	var o := mk("qinghe_city", 23)
	to_exam(o, "qingxu_sect")
	check(SectExam.blocked(o, "qingxu_sect") == "", "the yearly dates stay")
	o.c.day += 10.0
	check(not SectExam.is_open(o, "qingxu_sect"), "open for ten days")
	o.c.day = 35.0
	SectExam.month(o)
	check(str(o.world.rumours[-1][1]).contains("Qingxu Sect opens its gate"), "rumoured a month before")

# ---------------------------------------------------------------- ranks and gifts
func _ranks() -> void:
	# shown tier -> [lost, passed, strong]
	var table := {1: ["outer", "inner", "inner"], 2: ["servant", "outer", "inner"], 3: ["", "outer", "inner"],
		4: ["", "servant", "outer"], 5: ["", "servant", "outer"]}
	var gifts := {1: [100, "foundation_pill", 1], 2: [50, "qi_gathering", 3], 3: [30, "qi_gathering", 1], 4: [10, "", 0], 5: [10, "", 0]}
	var bad := []
	var n := 0
	for true_t in [1, 2, 3, 4, 5]:
		for shown in [true_t, 2, 4]:
			if shown < true_t or (shown == true_t and n < 0):
				continue
			for score in [0, 1, 2]:
				n += 1
				var l := mk("qinghe_city", 30 + n, true_t)
				l.c.location = "qingxu_sect"
				l.c.shown_root = shown if shown > true_t else 0
				var stones := l.c.spirit_stones
				var pills := int(l.c.items.get("qi_gathering", 0))
				var text := SectExam.exam_result(l, score)
				var rank := String(table[shown][score])
				var key := "true %d shown %d score %d" % [true_t, shown, score]
				if rank == "":
					if text != "" or l.c.sect != "" or l.c.rank != "none" or l.c.spirit_stones != stones or l.c.shown_root != 0:
						bad.append(key + " not sent home")
					continue
				var g: Array = gifts[shown]
				var raised: bool = score == 2 and shown != 1
				if not (l.c.sect == "Qingxu Sect" and l.c.rank == rank and text.contains(Cultivation.rank_name(rank)) and text.contains("room") and text.contains("raised you a rank") == raised):
					bad.append(key + " rank " + l.c.rank)
				if l.c.spirit_stones - stones != int(g[0]) or not text.contains("%d spirit stones" % int(g[0])):
					bad.append(key + " stones")
				if int(l.c.items.get("qi_gathering", 0)) - pills != (int(g[2]) if g[1] == "qi_gathering" else 0) or int(l.c.items.get("foundation_pill", 0)) != (1 if shown == 1 else 0):
					bad.append(key + " pills")
				if (int(l.c.gear.get("weapon_spirit", 0)) == 1) != (shown == 1) or (shown == 1 and l.c.equipped.weapon != "weapon_spirit"):
					bad.append(key + " weapon")
				if l.c.caves.get("qingxu_sect", {}).is_empty() or SectExam.exam_result(l, 2) != "" or l.c.spirit_stones - stones != int(g[0]):
					bad.append(key + " room/twice")
	check(bad.is_empty(), "every rank result for each root tier × score × hidden or not, gifts given once (%d cases) %s" % [n, str(bad.slice(0, 6))])
	_mutated()
	check(Talents.tier({"elements": {"lightning": 90}, "fused": ["earth", "water"]}) == 1, "a mutated single root counts as one element")
	check(Cultivation.rank_name("inner") == "inner disciple" and Cultivation.rank_name("guest") == "guest elder" and Cultivation.rank_with_article("inner") == "an inner disciple", "one helper names the ranks")
	var z := mk("puppet_village", 39, 3)
	z.c.location = "xuesha_sect"
	SectExam.exam_result(z, 1)
	check(bool(z.c.flags.get("sutra_blood", false)) and z.has_sect_store() and z.ground_open("blood_pens") and z.home_place() == "xuesha_sect" and z.c.standing() == "Xuesha Sect · outer disciple", "joining Xuesha teaches the Blood Devouring Sutra")

## DESIGN/27: a mutated root counts by its rarity; the mutation alone can be hidden too.
func _mutated() -> void:
	var fused := {1: {"elements": {"lightning": 90}, "fused": ["earth", "water"]}, 2: {"elements": {"lightning": 80, "fire": 40}, "fused": ["earth", "water"]},
		3: {"elements": {"ice": 70, "fire": 40, "wood": 30}, "fused": ["metal", "water"]}, 4: {"elements": {"ice": 60, "fire": 40, "wood": 30, "earth": 20}, "fused": ["metal", "water"]}}
	var bad := []
	# elements -> [lost, passed, strong], gift stones
	var table := {1: [["outer", "inner", "inner"], 100], 2: [["outer", "inner", "inner"], 100], 3: [["outer", "inner", "inner"], 50], 4: [["servant", "outer", "inner"], 30]}
	var plain := {1: ["outer", "inner", "inner"], 2: ["servant", "outer", "inner"], 3: ["", "outer", "inner"], 4: ["", "servant", "outer"]}
	for t in fused:
		for score in 3:
			var l := mk("qinghe_city", 300 + t * 10 + score)
			l.c.root = (fused[t] as Dictionary).duplicate(true)
			l.c.location = "qingxu_sect"
			var st := l.c.spirit_stones
			SectExam.exam_result(l, score)
			if l.c.rank != table[t][0][score] or l.c.spirit_stones - st != int(table[t][1]):
				bad.append("fused %d score %d: %s +%d" % [t, score, l.c.rank, l.c.spirit_stones - st])
			var h := mk("qinghe_city", 400 + t * 10 + score)
			h.c.root = (fused[t] as Dictionary).duplicate(true)
			h.c.location = "qingxu_sect"
			h.c.shown_root = t   # the mutation hidden, the elements shown
			SectExam.exam_result(h, score)
			if h.c.rank != (plain[t][score] if plain[t][score] != "" else "none"):
				bad.append("hidden %d score %d: %s" % [t, score, h.c.rank])
	for el in ["dark", "light", "space", "time", "chaos"]:
		for n in [1, 3, 5]:
			for score in 3:
				var l := mk("qinghe_city", 500 + n)
				var els := {el: 80}
				for f in ["fire", "wood", "earth", "metal"].slice(0, n - 1):
					els[f] = 30
				l.c.root = {"elements": els, "fused": []}
				l.c.location = "xuanji_sect"
				var st := l.c.spirit_stones
				SectExam.exam_result(l, score)
				if l.c.rank != ("outer" if score == 0 else "inner") or l.c.spirit_stones - st != 100 or int(l.c.items.get("foundation_pill", 0)) != 1:
					bad.append("%s %d score %d: %s" % [el, n, score, l.c.rank])
	check(bad.is_empty(), "mutated roots by rarity: a fused root one step higher, the rarest always inner with the best gift, a lost test costs one rank, hidden = like a plain root %s" % str(bad.slice(0, 6)))
	var seen := {}
	for k in 60:
		var l := mk("qinghe_city", 800 + k)
		l.c.root = (fused[3] as Dictionary).duplicate(true)
		l.c.location = "qingxu_sect"
		var res := SectExam.hide_mutation(l)
		seen[res] = true
		if res == "caught":
			if SectExam.shown_mutation(l) != "fusion":
				seen["bad caught"] = true
			SectExam.exam_silence(l)
		if l.c.shown_root != 3 or SectExam.shown_mutation(l) != "" or SectExam.shown_tier(l) != 3:
			seen["bad"] = true
		l.c.sect = "Qingxu Sect"
		l.c.rank = "outer"
		var line := SectExam.root_unveil(l, "self")
		if l.c.rank != "inner" or l.c.shown_root != 0 or not line.contains("inner disciple"):
			seen["bad reveal"] = true
	check(seen.size() == 2 and seen.has("hidden") and seen.has("caught"), "the mutation alone can be hidden, bought quiet, and shown later %s" % str(seen.keys()))
	var none := mk("qinghe_city", 900)
	check(SectExam.hide_mutation(none) == "true" and none.c.shown_root == 0, "a plain root has no mutation to hide")

# ---------------------------------------------------------------- revealing
func _gifts_and_reveal() -> void:
	var a := mk("qinghe_city", 41, 1)
	a.c.location = "qingxu_sect"
	a.c.shown_root = 2
	SectExam.exam_result(a, 1)
	var st := a.c.spirit_stones
	var qi := int(a.c.items.get("qi_gathering", 0))
	var text := SectExam.root_unveil(a, "self")
	check(a.c.rank == "inner" and a.c.shown_root == 0 and a.c.spirit_stones - st == 50 and int(a.c.items.get("foundation_pill", 0)) == 1 and int(a.c.gear.get("weapon_spirit", 0)) == 1 and int(a.c.items.qi_gathering) == qi, "revealing yourself: the rank and the difference in gifts (%s)" % text)
	st = a.c.spirit_stones
	check(SectExam.root_unveil(a, "self") == "" and a.c.spirit_stones == st and int(a.c.items.foundation_pill) == 1, "and only once")
	var b := mk("qinghe_city", 42, 1)
	b.c.location = "qingxu_sect"
	b.c.shown_root = 4
	SectExam.exam_result(b, 1)
	st = b.c.spirit_stones
	SectExam.root_unveil(b, "found")
	check(b.c.rank == "inner" and b.c.shown_root == 0 and b.c.spirit_stones == st and int(b.c.items.get("foundation_pill", 0)) == 0, "found out: the rank, no gift")
	var low := []
	for true_t in [2, 3, 4]:
		for rank in ["servant", "outer", "inner", "guest"]:
			for how in ["self", "found"]:
				var l := mk("qinghe_city", 43, true_t)
				l.c.sect = "Qingxu Sect"
				l.c.rank = rank
				l.c.shown_root = 5
				SectExam.root_unveil(l, how)
				if Cultivation.rank_order(l.c.rank) < Cultivation.rank_order(rank):
					low.append("%d %s %s" % [true_t, rank, how])
	check(low.is_empty(), "revealing never lowers a rank %s" % str(low))

# ---------------------------------------------------------------- hiding
func _hiding() -> void:
	var a := mk("qinghe_city", 51, 1)
	a.c.location = "wanbao_city"
	check(SectExam.hide_chance(a, 2) == 45 and SectExam.hide_chance(a, 4) == 25, "hide chance: 45 at average attributes, −10 for each further step")
	a.c.location = "qingxu_sect"
	check(SectExam.hide_chance(a, 2) == 50, "Qingxu +5")
	a.c.location = "xuanji_sect"
	check(SectExam.hide_chance(a, 2) == 35, "Xuanji −10")
	a.c.attrs["qi_control"] = 20.0
	a.c.attrs["divine_sense"] = 20.0
	check(SectExam.hide_chance(a, 2) == 55, "+2 per point of Qi Control + Divine Sense above 30")
	a.c.items["veil_talisman"] = 1
	check(SectExam.hide_chance(a, 2) == 90, "a Root-Veiling Talisman +35")
	a.c.attrs["qi_control"] = 40.0
	check(SectExam.hide_chance(a, 2) == 95, "at most 95")
	a.c.attrs["qi_control"] = 0.0
	a.c.attrs["divine_sense"] = 0.0
	a.c.items["veil_talisman"] = 0
	check(SectExam.hide_chance(a, 4) == 5, "at least 5")
	check(a.price("veil_talisman", "puppet") > 0 and a.price("veil_talisman", "wanbao") > 0 and a.price("veil_talisman", "qinghe") == 0 and int(Cultivation.HUB_ITEMS.veil_talisman.market) == 90, "the talisman is sold at Puppet Village and Wanbao for 90")
	var t := mk("qinghe_city", 52, 1)
	t.c.location = "qingxu_sect"
	t.c.items["veil_talisman"] = 2
	var state := t.rng.state
	for i in 20:
		SectExam.hide_chance(t, 2)
	check(t.rng.state == state and int(t.c.items.veil_talisman) == 2, "reading the chance costs nothing")
	check(SectExam.show_root(t, 1) == "true" and int(t.c.items.veil_talisman) == 2 and t.c.shown_root == 0, "showing the true root keeps the talisman")
	SectExam.show_root(t, 2)
	check(int(t.c.items.veil_talisman) == 1, "hiding uses one up")
	var seen := {}
	for k in 60:
		var h := mk("qinghe_city", 600 + k, 1)
		h.c.location = "qingxu_sect"
		var res := SectExam.show_root(h, 2)
		seen[res] = true
		if res == "hidden" and not (h.c.shown_root == 2 and SectExam.shown_tier(h) == 2):
			seen["bad hidden"] = true
		if res == "caught":
			if h.c.shown_root != 0:
				seen["bad caught"] = true
			SectExam.exam_silence(h)
			if h.c.shown_root != 2 or not h.world.flags.get("elder_knows_root", false):
				seen["bad silence"] = true
	check(seen.size() == 2 and seen.has("hidden") and seen.has("caught"), "hidden or caught; a bought silence puts the lower root on record %s" % str(seen.keys()))
	var back := Life.from_dict(t.to_dict(), "test_exams")
	t.c.shown_root = 4
	back = Life.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())), "test_exams")
	check(back.c.shown_root == 4 and typeof(back.c.shown_root) == TYPE_INT, "shown_root is saved")

# ---------------------------------------------------------------- discovery
func _discovery() -> void:
	var due := 0
	for k in 400:
		var l := mk("qinghe_city", 700 + k, 1)
		l.c.sect = "Qingxu Sect"
		l.c.rank = "outer"
		l.c.shown_root = 2
		l.c.items["foundation_pill"] = 1
		l.c.layer = 15
		l.c.base = l.c.needed()
		l.apply_tribulation({"result": "victory"})
		if SectExam.quiet_event(l) == "root_discovered":
			due += 1
	check(due > 70 and due < 130, "a major breakthrough with a hidden root: found out about one time in four (%d / 400)" % due)
	var h := mk("qinghe_city", 71, 1)
	h.c.sect = "Qingxu Sect"
	h.c.rank = "outer"
	h.apply_tribulation({"result": "victory"})
	check(SectExam.quiet_event(h) == "", "nothing hidden, nothing to find")
	for pick in [["\"I was afraid", 30.0, false], ["\"You never asked", 15.0, true]]:
		var l := mk("qinghe_city", 72, 1)
		l.c.sect = "Qingxu Sect"
		l.c.rank = "outer"
		l.c.shown_root = 2
		l.c.attrs["charm"] = float(pick[1])
		l.world["root_due"] = true
		l.c.flags["gift_tier"] = 2
		var st := l.c.spirit_stones
		check(SectExam.take_quiet(l) == "root_discovered" and SectExam.quiet_event(l) == "", "the sect asks once")
		p.play(l, "root_discovered", Callable())
		check(_press(pick[0]), "answer: %s" % pick[0])
		check(l.c.rank == "inner" and l.c.shown_root == 0 and bool(l.world.flags.get("root_mark", false)) == bool(pick[2]) and l.c.spirit_stones - st == (0 if pick[2] else 50), "%s: inner now, %s" % [pick[0], "a mark, no gift" if pick[2] else "the difference in gifts"])

# ---------------------------------------------------------------- the guest seat
func _guest() -> void:
	var a := mk("qinghe_city", 81, 3)
	a.c.location = "xuanji_sect"
	check(not SectExam.guest_open(a, "xuanji_sect") and SectExam.guest_join(a) == "", "no guest seat in Qi Condensation")
	a.c.realm = 2
	a.c.layer = 0
	a.c.foundation = 2
	a.c.birth_day = a.c.day - 40.0 * 360.0
	check(SectExam.guest_open(a, "xuanji_sect") and not SectExam.guest_open(a, "qinghe_city"), "Foundation, no sect, at a sect's gate")
	p.play(a, "guest_elder", Callable())
	_press("Take the guest seat")
	check(a.c.sect == "Xuanji Sect" and a.c.rank == "guest" and a.has_sect_store() and a.sect_store_here() and MissionHall.hall_here(a) and not MissionHall.is_servant(a) and MissionHall.board(a).size() == MissionHall.BOARD_SIZE and a.c.caves.has("xuanji_sect"), "guest elder 客卿: Treasure Pavilion, Mission Hall and a room, at any age")
	check(a.c.standing() == "Xuanji Sect · guest elder" and Director.cond_ok(a, 'sect != "" and rank != "servant"') and not SectExam.guest_open(a, "xuanji_sect"), "named everywhere as a guest elder")

# ---------------------------------------------------------------- old saves
func _old_saves() -> void:
	var want := {"qingxu": ["qingxu_sect", "Qingxu Sect", "servant"], "xuanji": ["xuanji_sect", "Xuanji Sect", "outer"],
		"xuesha": ["xuesha_sect", "Xuesha Sect", "inner"], "wanderer": ["qinghe_outskirts", "", "none"]}
	for st in want:
		var l := mk(st, 91, 3)
		var d := l.to_dict()
		(d.cultivator as Dictionary).erase("shown_root")   # as written before M1b.3
		(d.cultivator.flags as Dictionary).erase("recruit_day")
		SaveSystem.save("test_exams", {"life": d, "world": {}, "characters": []})
		var b := Life.load_life("test_exams")
		var ok: bool = b != null and b.c.start == st and b.c.location == want[st][0] and b.c.sect == want[st][1] and b.c.rank == want[st][2] and b.c.shown_root == 0 and SectExam.quiet_event(b) == ""
		ok = ok and WorldMap.shown(b.c, "qinghe_outskirts") == (st == "wanderer") and not Cultivation.start_data(st).is_empty() and b.dwelling(want[st][0]) == ("hut" if st == "wanderer" else "cave")
		ok = ok and b.seclude_step(90.0).stop != "recruit" and b.pass_time(30.0)
		check(ok, "an old %s save loads and plays on" % st)

# ---------------------------------------------------------------- through the Ink
func _events() -> void:
	p.auto_win = 1.0
	for h in [[0.9, "inner", "raised"], [0.5, "outer", ""]]:
		var q := mk("qinghe_city", 101, 3)
		to_exam(q, "qingxu_sect")
		p.auto_hp = h[0]
		p.play(q, SectExam.begin(q, "qingxu_sect"), Callable())
		_press("Hold out your hand")
		_press("Step onto")
		check(q.c.rank == h[1] and _text().contains("raised you a rank") == (h[2] != ""), "health left %d%%: %s" % [int(float(h[0]) * 100), q.c.rank])
	p.auto_hp = 0.5
	var x := mk("cloudmist_town", 102, 3)
	to_exam(x, "xuanji_sect")
	x.c.attrs["comprehension"] = 23.0
	p.play(x, SectExam.begin(x, "xuanji_sect"), Callable())
	_press("Put your hand")
	check(_press("Read the formation") and x.c.sect == "Xuanji Sect" and x.c.rank == "inner", "solving the formation without a mistake raises a rank")
	var seen := {}
	for k in 40:
		var s := mk("cloudmist_town", 110 + k, 3)
		to_exam(s, "xuanji_sect")
		var d0 := s.c.day
		p.play(s, SectExam.begin(s, "xuanji_sect"), Callable())
		_press("Put your hand")
		_press("Ask to sit")
		seen[s.c.rank] = true
		if s.c.day < d0 + 9.9:
			seen["no wait"] = true
		if seen.size() == 2:
			break
	check(seen.has("outer") and seen.has("none") and seen.size() == 2, "sitting with the pillars for ten days passes or fails %s" % str(seen.keys()))
	var b := mk("puppet_village", 103, 3)
	to_exam(b, "xuesha_sect")
	b.c.combat_items["pill_vitality"] = 4
	var o := b.fight_opts("event:exam_blood_pit")
	check(int(o.combat_items.get("pill_vitality", -1)) == 0 and int(b.c.combat_items.pill_vitality) == 4, "the Blood Pit: no Vitality Pills in the fight")
	p.play(b, SectExam.begin(b, "xuesha_sect"), Callable())
	_press("Hold out your finger")
	_press("Go down")
	check(b.c.sect == "Xuesha Sect" and b.c.injury_days > 0.0 and int(b.c.combat_items.pill_vitality) == 4, "climbing out injured, pills back")
	# caught, then bribed or honest
	var done := {}
	for k in 80:
		var l := mk("qinghe_city", 200 + k, 1)
		to_exam(l, "qingxu_sect")
		var rich := k % 2 == 0
		l.c.spirit_stones = 100 if rich else 0
		l.c.items["veil_talisman"] = 1
		l.c.attrs["qi_control"] = 0.0
		l.c.attrs["divine_sense"] = 0.0
		p.play(l, SectExam.begin(l, "qingxu_sect"), Callable())
		_press("Press your Qi down and show two")
		if not _text().contains("Which are you"):
			continue
		if rich and not done.has("bribe"):
			var st := l.c.spirit_stones
			check(int(l.c.items.veil_talisman) == 0, "the talisman is used up, caught or not")
			check(_press("\"A poor traveller") and l.c.spirit_stones == st - 40 and l.c.shown_root == 2 and l.world.flags.elder_knows_root, "caught and bribed: 40 stones, the lower root on record")
			_press("Step onto")
			check(l.c.rank == "outer" and int(l.c.items.get("foundation_pill", 0)) == 0, "rank and gift of the root shown")
			done["bribe"] = true
		elif not rich and not done.has("honest"):
			check(not _press("\"A poor traveller") and _press("\"Somebody who is afraid"), "without 40 stones the bribe is locked")
			check(l.c.shown_root == 0 and l.world.flags.root_mark, "caught and honest: the true root, and a mark")
			_press("Step onto")
			check(l.c.rank == "inner" and int(l.c.items.get("foundation_pill", 0)) == 1, "true rank and gift")
			done["honest"] = true
		if done.size() == 2:
			break
	check(done.size() == 2, "both ways out of being caught happen")

# ---------------------------------------------------------------- every branch of the new events
## Play `id` on a fresh life along `path` (indices of the enabled buttons); returns the buttons open afterwards.
func _replay(setup: Callable, id: String, path: Array) -> Array:
	var l: Life = setup.call()
	p.play(l, id, Callable())
	for i in path:
		_live()[i].pressed.emit()
	return _live()

func _walk() -> void:
	var events := {
		"exam_qingxu": "qingxu_sect", "exam_xuanji": "xuanji_sect", "exam_xuesha": "xuesha_sect",
		"recruit_qingxu": "qinghe_city", "recruit_xuanji": "cloudmist_town", "recruit_xuesha": "puppet_village", "recruit_wanbao": "wanbao_city",
		"root_reveal": "qingxu_sect", "root_discovered": "qingxu_sect", "guest_elder": "qingxu_sect"}
	var dead := []
	var labels := {}
	var runs := 0
	for id in events:
		var loc: String = events[id]
		for tier in [1, 3, 5, 13, 23]:   # 13 and 23: three elements, one of them fused or heaven-born
			for v in 8:   # v: rich or poor, strong or weak fights, won or lost, gifted or dull
				var exam: bool = String(id).begins_with("exam_")
				if not exam and v > 3 or tier > 10 and not (exam or id == "root_reveal"):
					continue
				var setup := func() -> Life:
					var l := mk("qinghe_city", 300 + v * 13 + tier, tier % 10)
					if tier > 10:
						l.c.root = {"elements": {"ice" if tier == 13 else "space": 70, "fire": 40, "wood": 30}, "fused": ["metal", "water"] if tier == 13 else []}
					l.c.location = loc
					l.c.spirit_stones = 100 if v % 2 == 0 else 0
					p.auto_win = 1.0 if v < 4 else 0.0
					p.auto_hp = 0.9 if v % 4 < 2 else 0.4
					for k in ["comprehension", "divine_sense", "charm"]:
						l.c.attrs[k] = 30.0 if v % 2 == 0 else 10.0
					if id in ["root_reveal", "root_discovered"]:
						l.c.sect = "Qingxu Sect"
						l.c.rank = "outer"
						l.c.shown_root = 5 if tier < 5 else 3 if tier > 10 else 0
					if id == "guest_elder":
						l.c.realm = 2
						l.c.layer = 0
					return l
				var stack := [[]]
				while not stack.is_empty():
					var path: Array = stack.pop_back()
					var btns := _replay(setup, id, path)
					runs += 1
					if btns.is_empty() or path.size() > 12:
						dead.append("%s tier %d v%d %s" % [id, tier, v, str(path)])
						continue
					if btns.size() == 1 and String(btns[0].text) == "Continue":
						continue
					for i in btns.size():
						labels["%s|%s" % [id, String(btns[i].text).get_slice(" (about", 0)]] = true
						stack.append(path + [i])
			await process_frame
	check(dead.is_empty(), "every branch of the %d new events ends (%d plays, %d different choices) %s" % [events.size(), runs, labels.size(), str(dead.slice(0, 4))])
	var missing := []
	for want in ["exam_qingxu|[", "exam_qingxu|\"A poor traveller", "exam_qingxu|\"Somebody who is afraid", "exam_xuanji|\"Then write quickly", "exam_xuanji|Take your hand away",
			"exam_xuesha|Let him name it", "exam_xuesha|\"Test it again", "exam_xuanji|Feel which pillar", "exam_xuanji|Ask to sit"]:
		if not want.ends_with("[") and not labels.keys().any(func(k): return k.begins_with(want)):
			missing.append(want)
	check(missing.is_empty(), "the walk reaches the caught and puzzle branches %s" % str(missing))
	p.auto_win = 1.0
	p.auto_hp = 0.5

# ---------------------------------------------------------------- back from a real fight
func _resume() -> void:
	var q := mk("qinghe_city", 101, 3)
	to_exam(q, "qingxu_sect")
	p.auto = false
	p.play(q, SectExam.begin(q, "qingxu_sect"), Callable())
	_press("Hold out your hand")
	_press("Step onto")
	check(q.world.has("pending_event"), "the sparring match leaves the event waiting")
	p.resume(q, {"fight": "event:exam_spar", "result": "victory", "kills": {}, "spirit_stones": 0, "cores": 0, "hp_frac": 0.9}, Callable())
	check(q.c.rank == "inner", "back from the fight with 90%% health: a strong showing (%s)" % q.c.rank)
	p.auto = true
