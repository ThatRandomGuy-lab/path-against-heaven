extends SceneTree
## M1b: world map data, travel, places and caves, markets, the world clock (tide, spring, peddler), save v4.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Cultivation.roll_root(rng), "fate", "cultivator", "choose", rng, {"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_world")

func _initialize() -> void:
	# data integrity
	var bad := []
	for r in WorldMap.ROADS:
		if not WorldMap.LOCATIONS.has(r[0]) or not WorldMap.LOCATIONS.has(r[1]) or int(r[2]) <= 0:
			bad.append(r)
	check(bad.is_empty(), "every road joins two real places")
	var unreachable := []
	for id in WorldMap.LOCATIONS:
		if WorldMap.route("qingxu_sect", id).is_empty():
			unreachable.append(id)
	check(unreachable.is_empty(), "every place can be reached from Qingxu Sect (%s)" % str(unreachable))
	var grounds_ok := true
	for id in WorldMap.LOCATIONS:
		var g := WorldMap.ground_at(id)
		if g != "" and not CombatWorld.GROUNDS.has(g):
			grounds_ok = false
	check(grounds_ok, "every hunting place points at a real hunting ground")
	var placed := {}
	for id in WorldMap.LOCATIONS:
		var g := WorldMap.ground_at(id)
		if g != "":
			placed[g] = true
	check(placed.size() == CombatWorld.GROUNDS.size(), "every hunting ground is on the map (%d)" % placed.size())
	check(WorldMap.start_location("qingxu") == "qingxu_sect" and WorldMap.start_location("xuanji") == "xuanji_sect" and WorldMap.start_location("xuesha") == "xuesha_sect" and WorldMap.start_location("wanderer") == "qinghe_outskirts", "each start has its own place (M1b.2c)")
	var rt := WorldMap.route("qingxu_sect", "wanbao_city")
	check(rt.path[0] == "qingxu_sect" and rt.path[-1] == "wanbao_city" and int(rt.days) == 14, "routes take the shortest road (%s, %d days)" % [str(rt.path), int(rt.days)])
	check(WorldMap.route("forest_edge", "spirit_spring").path.find("deep_forest") < 0, "routes never pass through closed places")
	# a life on the map
	var l := mk("qingxu")
	check(l.c.location == "qingxu_sect" and not l.cave_here().is_empty() and is_equal_approx(l.density, 1.0), "the Qingxu servant starts in a qi-1.0 cave at Qingxu Sect")
	var b0 := l.c.base
	l.pass_time(30.0)
	var at_cave := l.c.base - b0
	l.travel_leg("qinghe_city")
	check(l.c.location == "qinghe_city" and l.open_air() and is_equal_approx(l.density, 0.6), "Qinghe City: open air, qi 0.6")
	b0 = l.c.base
	l.pass_time(30.0)
	var in_town := l.c.base - b0
	check(in_town < at_cave * 0.4, "away from your cave you cultivate at 20%% and the place's qi (%.0f vs %.0f)" % [in_town, at_cave])
	check(l.market_here() == "qinghe" and l.price("foundation_pill", "qinghe") == 480, "Qinghe City sells the Foundation Pill at 480")
	check(l.price("tal_meteor", "qinghe") == 0, "small markets do not stock everything")
	check(l.price("foundation_pill", "wanbao") < 480 and l.price("foundation_pill", "peddler") == 0, "Wanbao is cheaper; the peddler has no Foundation Pills")
	l.c.materials = {"Iron Tusk": 4}
	var got := l.sell_material("Iron Tusk", -1, "wanbao")
	check(got == 4 * int(round(8 * 1.25)), "Wanbao pays +25%% for materials (%d)" % got)
	# Wanbao rooms
	l.c.location = "wanbao_city"
	l.c.spirit_stones = 200
	check(l.rent_room(2) and is_equal_approx(l.density, WorldMap.ROOM_QI) and not l.open_air(), "a rented Quiet Room gives qi 1.2 and shelter")
	l.pass_time(70.0)
	check(l.open_air(), "the room is lost when the rent runs out")
	# the world clock
	var lt := mk("xuanji", 3)
	var seen := {"rumour": false, "active": false, "peddler": false}
	for m in 12 * 8:
		lt.c.location = "xuanji_sect"
		lt.pass_time(30.0, false)
		if World.tide_rumoured(lt): seen.rumour = true
		if World.tide_active(lt): seen.active = true
		if lt.peddler_here(): seen.peddler = true
	check(seen.rumour and seen.active, "a Beast Tide is rumoured, then breaks, within 8 years")
	check(seen.peddler, "the peddler visits your cave")
	check(lt.world.rumours.size() >= 2, "rumours are kept for the journal (%d)" % lt.world.rumours.size())
	# open-air seclusion is interrupted more often
	var cave_stops := 0
	var open_stops := 0
	for k in 40:
		var a := mk("qingxu", 100 + k)
		var r1 := a.seclude_step(360.0)
		if r1.stop == "event": cave_stops += 1
		var b := mk("qingxu", 100 + k)
		b.c.location = "willow_ferry"
		var r2 := b.seclude_step(360.0)
		if r2.stop == "event": open_stops += 1
	check(open_stops > cave_stops * 1.8, "secluding in the open is interrupted far more often (%d vs %d of 40)" % [open_stops, cave_stops])
	# training grounds
	var lg := mk("xuanji", 5)
	check(lg.ground_open("beast_garden") and not lg.ground_open("blood_pens") and lg.home_ground() == "beast_garden", "the Xuanji disciple trains in the Xuanji Beast Garden")
	var lx := mk("xuesha", 6)
	check(lx.ground_open("blood_pens") and not lx.ground_open("beast_garden"), "the Xuesha disciple trains in the Xuesha Blood Pens")
	var lv := mk("wanderer", 7)
	check(not lv.ground_open("beast_garden") and not lv.ground_open("blood_pens"), "a Wanderer may not use sect training grounds yet")
	lv.c.sect = "Xuanji Sect"
	check(lv.ground_open("beast_garden") and not lv.ground_open("blood_pens"), "a Wanderer who later joins Xuanji may use the Beast Garden")
	# save v6 round trip and migration from v3
	l.autosave()
	var ll := Life.load_life("test_world")
	check(ll.c.location == l.c.location and ll.world.rumours.size() == l.world.rumours.size(), "location and world state survive a save")
	var v3 := {"version": 3, "life": {"cultivator": {"name": "Old", "origin": "demonic", "realm": 1, "layer": 4}, "rng_state": "5"}}
	var mig := SaveSystem.migrate(v3)
	var lm := Life.from_dict(mig.life, "x")
	check(int(mig.version) == 6 and mig.life.has("incompatible") and lm.c.location == "qingxu_sect" and not lm.cave_here().is_empty(), "old saves migrate to v6, marked new-game-required (their data still reads)")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_world.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
