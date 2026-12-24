extends SceneTree
## M1b.3: friendly fights (examinations, tests, challenges between disciples). Every encounter marked "spar" is
## fought for real, headless, and must leave no spoils, no body loot, no karma and no infamy, and count no dead.
## A hostile ambush is fought the same way as a control.

## The list this test expects: a new friendly encounter must be marked in CombatWorld.ENCOUNTERS and added here.
const FRIENDLY := ["elder_test", "exam_blood_pit", "exam_spar", "hall_bully", "inner_gate", "outer_exam", "scene_ice", "scene_lecture", "scene_steps", "senior_bully", "soul_spar",
	"spar_bai_ruxue", "spar_chi_yao", "spar_fang_ji", "spar_old_liu", "spar_shen_lan", "spar_su_wan", "spar_xiao_chengfeng", "spar_xue_lang", "spar_zhou_hao"]

var fails := 0

func check(c: bool, m: String) -> void:
	if c:
		print("PASS ", m)
	else:
		fails += 1
		print("FAIL ", m)

func mk(seed_val: int) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", "xuanji", Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	var l := Life.start_new(cv, seed_val, "test_spar")
	l.c.layer = 9
	return l

## Fight an encounter with a hero who cannot lose; returns [life_result, loot lying on the ground, log lines].
func fight(l: Life, enc: String, seed_val: int) -> Array:
	var o := l.fight_opts("event:" + enc)
	o["headless"] = true
	o["seed"] = seed_val
	o["hero_stats"]["hp"] = 1000000.0
	o["hero_stats"]["power"] = 40.0
	var w := CombatWorld.new()
	root.add_child(w)
	var said: Array = []
	w.message.connect(func(t, _col): said.append(String(t)))
	w.setup("encounter", o)
	w.player_auto = true
	w.simulate(240.0)
	var res := [w.life_result(), w.loot.size(), said]
	w.queue_free()
	return res

func _initialize() -> void:
	var marked: Array = CombatWorld.ENCOUNTERS.keys().filter(func(k): return bool(CombatWorld.ENCOUNTERS[k].get("spar", false)))
	marked.sort()
	check(marked == FRIENDLY, "the friendly encounters are exactly %s (got %s)" % [str(FRIENDLY), str(marked)])
	var seed_val := 11
	for enc in FRIENDLY:
		seed_val += 1
		var l := mk(seed_val)
		var karma := l.c.karma
		var infamy := l.c.infamy
		var stones := l.c.spirit_stones
		var mats := l.c.materials.duplicate()
		var gear := l.c.gear.duplicate()
		var base := l.c.base
		check(Life.is_spar("event:" + enc), "%s is a spar" % enc)
		var out := fight(l, enc, seed_val)
		var lr: Dictionary = out[0]
		check(lr.result == "victory" and not (lr.kills as Dictionary).is_empty(), "%s: the fight is won (%s)" % [enc, lr.result])
		check((lr.get("defeated", []) as Array).is_empty(), "%s: nobody is left lying for the Spoils panel" % enc)
		check(int(out[1]) == 0 and int(lr.spirit_stones) == 0 and (lr.materials as Dictionary).is_empty() and (lr.gear as Array).is_empty(), "%s: nothing drops" % enc)
		var lines := l.apply_fight(lr)
		check(not l.world.has("spoils"), "%s: no Spoils panel" % enc)
		check(l.c.karma == karma and l.c.infamy == infamy, "%s: no karma, no infamy" % enc)
		check(l.c.spirit_stones == stones and l.c.materials == mats and l.c.gear == gear, "%s: no loot taken" % enc)
		check(l.c.base > base, "%s: battle insight stays" % enc)
		var text := " ".join(out[2] + lines).to_lower()
		check(not (text.contains("died") or text.contains("slain") or text.contains("slew") or text.contains("killed")), "%s: no text says anyone died" % enc)
		# a result claiming loot (an old pending fight) still gives none
		var l2 := mk(seed_val + 100)
		var s2 := l2.c.spirit_stones
		l2.apply_fight({"fight": "event:" + enc, "result": "victory", "kills": {"rogue": 1}, "defeated": [{"name": "X", "npc": {}}],
			"spirit_stones": 50, "cores": 2, "materials": {"Beast Bone": 3}, "gear": [], "hp_frac": 0.8})
		check(not l2.world.has("spoils") and l2.c.spirit_stones == s2 and l2.c.materials.is_empty(), "%s: a stored result with loot gives none" % enc)
	# control: a real ambush still leaves spoils
	var lf := mk(3)
	var amb := fight(lf, "rogue_toll", 5)
	lf.apply_fight(amb[0])
	check(not Life.is_spar("event:rogue_toll") and lf.world.has("spoils"), "control: a won ambush still opens the Spoils panel")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
