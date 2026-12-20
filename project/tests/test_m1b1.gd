extends SceneTree
## M1b.1a: breakthrough pity, foundation quality, heart demon, equipment, flying, tavern rumours, Chronicle,
## and the character screen.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(origin: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", origin, Cultivation.roll_root(origin, rng), "fate", "cultivator", "choose", rng, {"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	cv.attrs["fortune"] = 15.0
	return Life.start_new(cv, seed_val, "test_m1b1")

func peak(l: Life) -> void:
	l.c.realm = 1
	l.c.layer = 15
	l.c.base = l.c.needed()

func _initialize() -> void:
	# pity
	var lp := mk("mortal", 1)
	lp.c.layer = 8
	var ch0 := Cultivation.minor_chance(lp.c)
	lp.c.flags["bt_fails"] = 1
	check(is_equal_approx(Cultivation.minor_chance(lp.c), ch0 + 0.25), "a failed breakthrough adds +25%")
	# foundation quality: a rushed, injured, unsettled breakthrough vs a prepared one
	var bad := mk("mortal", 2)
	peak(bad)
	bad.c.layer = 10   # rushed: the earliest layer Foundation allows (M1b.2b)
	bad.c.base = bad.c.needed()
	bad.c.attrs["dao_heart"] = 2.0
	bad.c.injury_days = 40.0
	bad.apply_tribulation({"result": "victory"})
	check(bad.c.foundation <= 1, "rushed, injured and unsettled: a %s foundation" % Cultivation.FOUNDATION[bad.c.foundation])
	var good := mk("genius", 3)
	peak(good)
	good.c.attrs["dao_heart"] = 15.0 + 0.2 / 0.006
	good.c.base = good.c.needed() * 1.5
	good.c.flags["tempering"] = true
	good.c.caves["hermits_peak"] = {"qi": 1.5, "kind": "own", "until": -1.0}
	good.c.location = "hermits_peak"
	var fc := good.foundation_forecast()
	check(float(fc.score) >= 60.0, "a prepared breakthrough forecasts a high quality (%d: %s)" % [roundi(float(fc.score)), fc.text])
	good.apply_tribulation({"result": "victory"})
	check(good.c.foundation == 4 and not good.c.flags.has("tempering"), "overfull bar, steady heart, tempering pill and a qi-1.5 cave: Perfect Foundation")
	check(is_equal_approx(good.c.lifespan(), 250.0 * 1.1 * (1.0 + 0.004 * Attributes.d(good.c.attr("vitality")))), "a Perfect Foundation lives longer (%d years, with Vitality)" % roundi(good.c.lifespan()))
	var std := mk("genius", 4)
	std.c.realm = 2
	std.c.layer = 0
	std.c.foundation = 2
	var p_std := float(std.fight_opts("hunt").hero_stats.power)
	var g_std := Cultivation.gain_per_day(std.c)
	var b_std := Cultivation.minor_chance(std.c)
	std.c.foundation = 4
	check(is_equal_approx(float(std.fight_opts("hunt").hero_stats.power), p_std * 1.2), "Perfect: power ×1.2")
	check(is_equal_approx(Cultivation.gain_per_day(std.c), g_std * 1.3), "Perfect: cultivation ×1.3")
	check(is_equal_approx(Cultivation.minor_chance(std.c), b_std + 0.15), "Perfect: breakthroughs +15%")
	# repair and rebuild
	bad.c.items["mending_pill"] = 3
	var g0 := bad.c.foundation
	bad.use_item("mending_pill")
	check(bad.c.foundation == g0 + 1, "a Foundation-Mending Pill raises the grade")
	bad.c.foundation = 3
	bad.use_item("mending_pill")
	check(bad.c.foundation == 3, "mending stops at Superior")
	bad.c.location = WorldMap.start_location(bad.c.origin)
	var day0 := bad.c.day
	check(bad.shatter_foundation() and bad.c.realm == 1 and bad.c.layer == 15 and bad.c.foundation == -1 and bad.c.day - day0 >= 359.0, "shatter and rebuild: back to Qi Condensation 15, a year lost")
	# heart demon
	var lh := mk("genius", 5)
	peak(lh)
	lh.c.attrs["dao_heart"] = 0.0
	check(is_equal_approx(lh.heart_demon_mult(), 1.25), "an unsettled Dao Heart (0) feeds the heart demon ×1.25")
	lh.c.attrs["dao_heart"] = 15.0 + 0.2 / 0.006
	check(is_equal_approx(lh.heart_demon_mult(), 0.8), "a steady Dao Heart (48) weakens it ×0.8")
	lh.c.items["incense"] = 1
	lh.use_item("incense")
	check(is_equal_approx(lh.heart_demon_mult(), 0.8 * 0.85), "Heart-Calming Incense weakens it further")
	var to := lh.tribulation_opts()
	lh.c.flags.erase("incense")
	lh.c.attrs["dao_heart"] = 15.0
	var to2 := lh.tribulation_opts()
	check(float(to.shadow_power) < float(to2.shadow_power) * 0.7, "the tribulation's heart demon follows the Dao heart and incense")
	lh.c.items["pure_heart_pill"] = 1
	var dh0 := lh.c.attr("dao_heart")
	lh.use_item("pure_heart_pill")
	check(is_equal_approx(lh.c.attr("dao_heart"), dh0 + 6.0), "a Pure Heart Pill steadies the Dao Heart (+6)")
	# equipment
	var le := mk("mortal", 6)
	le.c.location = "qinghe_city"
	le.c.spirit_stones = 500
	var p0 := float(le.fight_opts("hunt").hero_stats.power)
	var h0 := float(le.fight_opts("hunt").hero_stats.hp)
	check(le.buy_gear("weapon_mortal", "qinghe") and le.c.equipped.weapon == "weapon_mortal", "buy an Iron Sword in Qinghe City: equipped at once")
	check(is_equal_approx(float(le.fight_opts("hunt").hero_stats.power), p0 * 1.05), "the weapon adds +5% power")
	le.buy_gear("robe_mortal", "qinghe")
	check(is_equal_approx(float(le.fight_opts("hunt").hero_stats.hp), h0 * 1.08), "the robe adds +8% HP")
	check(le.gear_price("fly_wind", "qinghe") == 0 and le.gear_price("fly_wind", "wanbao") == 798, "flying swords are sold in Wanbao (798), not in Qinghe")
	le.buy_gear("weapon_mortal", "qinghe")
	var st0 := le.c.spirit_stones
	check(le.sell_gear("weapon_mortal", "qinghe") == 24 and le.c.spirit_stones == st0 + 24 and int(le.c.gear.weapon_mortal) == 1, "spare gear sells for 40%")
	check(le.sell_gear("weapon_mortal", "qinghe") == 0, "worn gear is not sold")
	# a fight's gear drops reach the cultivator
	var lines := le.apply_fight({"fight": "event:rogue_toll", "result": "victory", "kills": {"rogue": 1}, "spirit_stones": 0, "cores": 0, "gear": ["acc_jade"], "hp_frac": 0.8})
	check(int(le.c.gear.get("acc_jade", 0)) == 1 and str(lines).contains("Jade Pendant"), "gear dropped in a fight goes to your pack")
	var w := CombatWorld.new()
	root.add_child(w)
	var o := le.fight_opts("event:rogue_toll")
	o["headless"] = true
	w.setup("encounter", o)
	var drops := 0
	for i in 200:
		var inv := w._make_inventory("rogue", CombatWorld.ENEMIES.rogue)
		drops += (inv.gear as Array).size()
	check(drops > 30 and drops < 100, "rogue cultivators sometimes carry gear (%d pieces in 200)" % drops)
	w.queue_free()
	# flying
	var lf := mk("mortal", 8)
	lf.c.gear["fly_wind"] = 1
	lf.equip("fly_wind")
	var d0 := lf.c.day
	lf.travel_leg("qinghe_city")
	check(is_equal_approx(lf.c.day - d0, 1.0), "on a Wind-Riding Sword the 2-day road takes 1 day")
	# tavern rumours and the Chronicle
	var lt := mk("mortal", 9)
	lt.c.location = "qinghe_city"
	var r1 := lt.tavern_rumours()
	var r2 := lt.tavern_rumours()
	check(r1.size() >= 1 and r2.size() >= 1 and not r2.any(func(x): return r1.has(x)), "the tavern tells fresh rumours (%d, then %d new)" % [r1.size(), r2.size()])
	lt.c.base = lt.c.needed()
	lt.c.flags["bt_fails"] = 10
	lt.minor_breakthrough()
	lt.travel_leg("willow_ferry")
	lt.c.add_log("Arrived at Willow Ferry.")
	var chron := lt.c.chronicle.map(func(e): return String(e[1]))
	check(chron.any(func(t): return t.begins_with("Broke through")) and not chron.any(func(t): return t.begins_with("Arrived")), "the Chronicle keeps milestones, not arrivals")
	# the character screen
	Controls.ensure()
	var cp := CharacterPanel.new()
	root.add_child(cp)
	await process_frame
	cp.open(good)
	var ok := true
	for t in CharacterPanel.TABS:
		cp._show(t)
		await process_frame
		if cp.box.get_child_count() == 0:
			ok = false
	check(ok and cp.visible, "all 7 character tabs open")
	cp._show("Overview")
	await process_frame
	var txt := ""
	for ch in cp.box.get_children():
		if ch is Label: txt += ch.text + "\n"
	check(txt.contains("Perfect Foundation"), "the overview shows your foundation")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_m1b1.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
