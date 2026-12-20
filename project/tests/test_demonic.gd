extends SceneTree
## M1b.2b: the demonic path (DESIGN/13 §4): spoils, devour, capture, plunder + graft, blood sacrifice,
## the Soul Lamp escape, karma / impurity / infamy and their consequences, bounty hunters, the bone digger.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(origin: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", origin, Talents.roll_root(origin, rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_demonic")

func foe(realm := 1, layer := 8) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	return {"type": "rogue", "name": "Rogue Disciple", "realm": realm, "layer": layer, "realm_name": Cultivation.realm_label(realm, layer),
		"npc": {"root": {"elements": {"fire": 90}, "fused": []}, "physique": {"id": "tyrant", "stage": 0}, "bone": {}, "eye": {}, "ds": 20.0}}

func _initialize() -> void:
	# a real ambush fight leaves a defeated cultivator for the Spoils panel
	var lf := mk("demonic", 3)
	lf.c.layer = 9
	var o := lf.fight_opts("event:rogue_toll")
	o["headless"] = true
	o["seed"] = 5
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("encounter", o)
	w.player_auto = true
	w.simulate(120.0)
	var lr := w.life_result()
	w.queue_free()
	if lr.result == "victory":
		lf.apply_fight(lr)
		check(lf.world.has("spoils") and (lf.world.spoils as Array).size() >= 1 and (lf.world.spoils[0] as Dictionary).has("npc"), "a won ambush leaves a defeated cultivator in the Spoils")
	else:
		check(false, "the test ambush was won (%s)" % lr.result)
	# devour
	var ld := mk("demonic", 4)
	check(Demonic.knows(ld.c, "sutra_blood"), "the demonic origin knows the Blood Devouring Sutra")
	ld.c.layer = 5
	var b0 := ld.c.base
	var msg := Demonic.devour(ld, foe(1, 8))
	check(ld.c.base > b0 and ld.c.impurity >= 19.0 and ld.c.karma < 0.0 and ld.c.infamy > 0.0, "devouring a stronger cultivator: base, impurity +20, karma and infamy (%s)" % msg.left(60))
	var lg := mk("genius", 5)
	check(Demonic.devour(lg, foe()) == "", "without the sutra you cannot devour")
	# capture needs a Binding Talisman
	var lc := mk("mortal", 6)
	lc.c.combat_items["tal_bind"] = 1
	check(Demonic.capture(lc, foe()) != "" and Demonic.captives(lc.c).size() == 1 and int(lc.c.combat_items.tal_bind) == 0, "a Binding Talisman takes a captive")
	check(Demonic.capture(lc, foe()) == "", "no talisman, no captive")
	# plunder + graft
	var lp := mk("genius", 7)
	lp.c.flags["canon_graft"] = true
	lp.c.attrs["body"] = 60.0
	lp.c.attrs["vitality"] = 60.0
	var tries := 0
	var grafted := false
	while tries < 10 and not grafted:
		tries += 1
		Demonic.plunder(lp, foe(), "physique")
		grafted = String(lp.c.physique.get("id", "")) == "tyrant"
	check(grafted and lp.c.physique.get("catch_up", false) and int(lp.c.physique.stage) == 0, "a successful graft gives you their physique, Dormant, waking month by month")
	lp.c.realm = 2
	lp.pass_time(31.0)
	check(int(lp.c.physique.stage) >= 1, "the grafted physique catches up to your realm")
	check(lp.c.karma <= -20.0 and lp.c.heaven_attention >= 5.0, "plunder costs karma and Heaven's attention")
	# blood sacrifice at the Xuesha altar
	var ls := mk("demonic", 8)
	ls.c.location = "xuesha_sect"
	ls.c.flags["captives"] = [{"kind": "mortal", "name": "a mortal", "realm": 0, "layer": 0}]
	var sb := ls.c.base
	check(Demonic.can_sacrifice(ls) and Demonic.sacrifice(ls, 0) != "" and ls.c.base > sb and Demonic.captives(ls.c).is_empty(), "a blood sacrifice turns a captive into base")
	ls.c.location = "qinghe_city"
	ls.c.flags["captives"] = [{"kind": "mortal", "name": "a mortal", "realm": 0, "layer": 0}]
	check(not Demonic.can_sacrifice(ls), "only at a blood altar")
	# the Soul Lamp escape
	var le := mk("demonic", 9)
	le.c.flags["lamp_art"] = true
	le.c.items["soul_lamp"] = 1
	le.c.attrs["soul"] = 55.0
	le.c.flags["captives"] = [{"kind": "cultivator", "name": "Rogue Disciple", "realm": 1, "layer": 6, "npc": foe().npc}]
	le.die("a sword through the heart")
	check(le.c.alive and int(le.c.items.soul_lamp) == 0 and Demonic.captives(le.c).is_empty() and String(le.c.physique.get("id", "")) == "tyrant", "the Soul-Transfer Lamp moves you into the captive's body")
	le.die("another sword")
	check(not le.c.alive, "without a lamp you die for real")
	# karma, impurity, infamy consequences
	var lk := mk("genius", 10)
	var p0 := lk.price("healing_pill", "sect")
	lk.c.karma = -50.0
	check(p0 > 0 and lk.price("healing_pill", "sect") == 0, "a righteous sect will not sell to the wicked (karma −50)")
	var hd0 := mk("genius", 10).heart_demon_mult()
	check(lk.heart_demon_mult() > hd0, "bad karma feeds the heart demon")
	lk.c.impurity = 60.0
	check(Cultivation.minor_chance(lk.c) < Cultivation.minor_chance(mk("genius", 10).c), "impurity lowers breakthrough chances")
	var li := mk("demonic", 11)
	Demonic.add_infamy(li, 35.0)
	check(Director.cond_ok(li, "infamy >= 30") and li.news.any(func(n): return String(n).contains("bounty")), "infamy 30 posts a bounty (the hunters' event can fire)")
	li.pass_time(30.0 * 6.0)
	check(li.c.infamy < 35.0, "infamy fades month by month")
	# the bone digger only hunts rare talents
	var lb := mk("genius", 12)
	lb.c.bone = {"id": "dragon_bone", "stage": 0, "hidden": false}
	check(Director.cond_ok(lb, "rare_talent()"), "a rare bone attracts bone diggers")
	lb.c.bone = {}
	lb.c.physique = {}
	check(not Director.cond_ok(lb, "rare_talent()"), "nothing rare, no bone digger")
	print("RESULT ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
