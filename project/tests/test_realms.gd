extends SceneTree
## M1b.2c 2.2: the three secret realms 秘境 (DESIGN/15 §6, DESIGN/16). Plays each chain through the real event
## panel (fights resolved at once), checking: the map entries and roads, trials gated by stats and talents
## (locked options show what they need), losing a guardian keeps your progress, the inheritances (Sun-Flame
## Fruit, the cave abode at qi 1.3 with a manual, the Graft Canon and the claimed altar), the year-long seal,
## and the smaller reward when a realm reopens. Guardian fights carry their realm names.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(start: String, loc: String, seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	var l := Life.start_new(cv, seed_val, "test_realms")
	l.c.location = loc
	return l

func _texts(p: EventPanel) -> Array:
	var out := []
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion():
			out.append(String(b.text) + ("[locked]" if (b as Button).disabled else ""))
	return out

func _press(p: EventPanel, prefix: String) -> bool:
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and not (b as Button).disabled and String(b.text).begins_with(prefix):
			b.pressed.emit()
			return true
	print("  (no choice '%s' in %s)" % [prefix, str(_texts(p))])
	return false

func _play(p: EventPanel, l: Life, id: String, picks: Array, win := 1.0) -> String:
	p.auto_win = win
	var done := [false]
	p.play(l, id, func(): done[0] = true)
	for pk in picks:
		if not _press(p, String(pk)):
			break
	var txt: String = p.prose.get_parsed_text()
	_press(p, "Continue")
	return txt

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	GameSettings.load_once()
	# ---- map and data
	var ok_map := true
	for id in SecretRealm.REALMS:
		var L: Dictionary = WorldMap.LOCATIONS.get(id, {})
		if L.is_empty() or String(L.kind) != "realm" or String(L.services.get("realm", "")) != id or WorldMap.neighbors(id).is_empty():
			ok_map = false
		if not Director.index().has(String(SecretRealm.REALMS[id].event)) or String(Director.index()[SecretRealm.REALMS[id].event].trigger) != "realm":
			ok_map = false
	check(ok_map, "the three secret realms are map locations with roads, an Enter service and a realm-trigger event")
	check(String(WorldMap.LOCATIONS.ancient_shrine.region) == "qinghe" and String(WorldMap.LOCATIONS.fallen_abode.region) == "yunmu" and String(WorldMap.LOCATIONS.blood_altar.region) == "xuezhao", "Ancient Shrine in Qinghe, the Cave Abode in Yunmu, the Blood Altar in Xuezhao")
	var names_ok := true
	for enc_id in ["realm_shrine_keeper", "realm_abode_puppet", "realm_altar_cultists", "realm_altar_keeper"]:
		var enc: Dictionary = CombatWorld.ENCOUNTERS[enc_id]
		for e in enc.enemies:
			if not (enc.names as Dictionary).has(String(e[0])):
				names_ok = false
	check(names_ok, "every human realm guardian has a realm name (Self-Styled Shrine Keeper, Bronze Guardian Puppet, Altar Keeper...)")
	var gl := mk("qingxu", "ancient_shrine", 3)
	var co := gl.fight_opts("event:realm_shrine_keeper")
	co["headless"] = true
	var cw := CombatWorld.new()
	root.add_child(cw)
	cw.setup(String(co.mode), co)
	var foe_names := []
	for a in cw.actors:
		if a.team != 0:
			foe_names.append(a.fname)
	check(foe_names.has("Self-Styled Shrine Keeper") and foe_names.has("Keeper's Sworn Brother"), "the shrine keeper fight shows the realm names %s" % str(foe_names))
	cw.queue_free()
	check(Director.candidates(gl, "realm").size() >= 0 and not Director.BASE_CHANCE.has("realm"), "the director never rolls the realm trigger by itself")

	var p := EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame

	# ---- Ancient Shrine: full clear through the Comprehension trial
	var a := mk("qingxu", "ancient_shrine", 11)
	a.c.attrs["comprehension"] = 23.0
	a.c._mods_key = ""
	check(SecretRealm.is_open(a, "ancient_shrine") and SecretRealm.button_text(a, "ancient_shrine") == "Enter Ancient Shrine Secret Realm", "a fresh realm is open: 'Enter Ancient Shrine Secret Realm'")
	var stones0 := a.c.spirit_stones
	var t1 := _play(p, a, "realm_shrine", ["Draw your weapon", "Answer the riddle", "Pay with your sword"])
	check(int(a.c.items.get("sun_flame_fruit", 0)) == 1 and int(a.c.items.get("foundation_pill", 0)) == 1 and a.c.spirit_stones >= stones0 + 150, "Ancient Shrine inheritance: Sun-Flame Fruit, a Foundation Pill and 150 stones")
	check(SecretRealm.inherited(a, "ancient_shrine") and SecretRealm.days_closed(a, "ancient_shrine") == 360 and SecretRealm.button_text(a, "ancient_shrine").contains("sealed, opens in 360 days"), "after the inheritance the realm is sealed for a year")
	check(t1.contains("Incense fire") and t1.contains("will not open again for a year"), "the riddle and the sealing are told")

	# ---- locked trials show what they need
	var b := mk("qingxu", "ancient_shrine", 12)
	b.c.attrs["comprehension"] = 15.0
	b.c.attrs["body"] = 15.0
	b.c._mods_key = ""
	SecretRealm.set_stage(b, "ancient_shrine", 1)
	p.auto_win = 1.0
	p.play(b, "realm_shrine", func(): pass)
	var lk := _texts(p)
	check(lk.any(func(s): return s.contains("Comprehension 22") and s.ends_with("[locked]")) and lk.any(func(s): return s.contains("Body 22") and s.ends_with("[locked]")) and lk.any(func(s): return s.begins_with("Sit before the door")), "with low stats the riddle and the door show locked (Comprehension 22, Body 22), and the slow way stays open %s" % str(lk))
	check(not lk.any(func(s): return s.contains("Truth-Seeing Eye")), "no Truth-Seeing Eye option without the talent")
	_press(p, "Leave and think")
	_press(p, "Continue")
	b.c.eye = {"id": "truth_eye", "stage": 0}
	b.c._mods_key = ""
	p.play(b, "realm_shrine", func(): pass)
	check(_texts(p).any(func(s): return s.contains("Truth-Seeing Eye")), "the Truth-Seeing Eye sees through the riddle")
	_press(p, "Leave and think")
	_press(p, "Continue")

	# ---- Fallen Immortal's Cave Abode: lose, keep progress, then the inheritance and the cave
	var c := mk("xuanji", "fallen_abode", 13)
	_play(p, c, "realm_abode", ["Fight your way in"], 0.0)
	check(SecretRealm.stage(c, "fallen_abode") == 0 and c.c.injury_days > 0.0, "losing to the apes: thrown out injured, nothing passed")
	c.c.injury_days = 0.0
	_play(p, c, "realm_abode", ["Fight your way in", "Walk it and trust", "Take the crawlway", "Retreat"], 1.0)
	_play(p, c, "realm_abode", ["Face the guardian"], 0.0)
	check(SecretRealm.stage(c, "fallen_abode") == 3 and c.c.injury_days > 0.0 and not SecretRealm.inherited(c, "fallen_abode"), "losing to the bronze puppet keeps the three passed steps (stage 3)")
	check(SecretRealm.button_text(c, "fallen_abode").contains("continue: 3 passed"), "the Enter button says you continue from step 3")
	c.c.injury_days = 0.0
	var manuals0 := c.c.manuals.size()
	var t3 := _play(p, c, "realm_abode", ["Face the guardian"], 1.0)
	var cave: Dictionary = c.c.caves.get("fallen_abode", {})
	check(not cave.is_empty() and is_equal_approx(float(cave.qi), 1.3) and String(cave.kind) == "own", "the inheritance makes the abode your cave at qi 1.3")
	check(c.c.manuals.size() == manuals0 + 1 and String(c.c.manuals[-1].grade) == "spirit" and String(c.c.manuals[-1].form) != "sword", "the inheritance manual is spirit-grade, in a form you did not have (%s)" % String(c.c.manuals[-1].get("name", "")))
	check(t3.contains("remnant soul") and t3.contains("Qi 1.3"), "the remnant soul speaks and the cave's qi is named")
	check(t3.begins_with("The bronze puppet") or t3.contains("The bronze puppet folds") or t3.contains("Three hundred years"), "resuming at stage 3 goes straight to the puppet")
	c.c.location = "fallen_abode"
	check(not c.cave_here().is_empty() and float(c.cave_here().qi) == 1.3, "secluding at the abode uses your new cave")

	# ---- the year turns: smaller reward
	c.c.day += 361.0
	check(SecretRealm.is_open(c, "fallen_abode") and SecretRealm.button_text(c, "fallen_abode").contains("(reopened)"), "a year later the realm reopens")
	var st1 := c.c.spirit_stones
	var t4 := _play(p, c, "realm_abode", ["Clear them out"], 1.0)
	check(c.c.spirit_stones >= st1 + 70 and t4.contains("apes have moved back") and SecretRealm.days_closed(c, "fallen_abode") == 360, "the reopened realm gives the smaller yearly reward and seals again")

	# ---- Blood Altar: the warning, the Charm trial, the Canon and the altar
	var d := mk("xuesha", "blood_altar", 14)
	d.c.attrs["charm"] = 24.0
	d.c._mods_key = ""
	p.auto_win = 1.0
	p.play(d, "realm_altar", func(): pass)
	check(p.prose.get_parsed_text().contains("Foundation Establishment") and _texts(p).any(func(s): return s.begins_with("Turn back")), "at Qi Condensation the Blood Altar warns you and offers a way back (warned, not blocked)")
	_press(p, "Go in anyway")
	_press(p, "Talk to it as a guest")
	_press(p, "Fight for the altar")
	_press(p, "Continue")
	check(int(d.c.items.get("graft_canon", 0)) == 1 and int(d.c.items.get("soul_lamp", 0)) == 2 and int(d.c.items.get("marrow_pill", 0)) == 1, "Blood Altar: the Graft Canon, a Soul Lamp (+1 from the spirit) and a Marrow-Setting Pill")
	check(Demonic.altar_here(d), "the claimed Blood Altar works as a blood altar")
	var e := mk("xuesha", "blood_altar", 15)
	check(not Demonic.altar_here(e), "an unclaimed Blood Altar is not your altar yet")

	# ---- every realm chain survives random play (no dead ends)
	var stuck := 0
	for k in 30:
		var rid: String = SecretRealm.REALMS.keys()[k % 3]
		var lf := mk(["qingxu", "xuanji", "xuesha"][k % 3], rid, 40 + k)
		if k % 2 == 1:
			lf.c.day += 0.0
			SecretRealm.clear(lf, rid)
			lf.c.day += 400.0
		p.auto_win = 0.6
		p.play(lf, String(SecretRealm.REALMS[rid].event), func(): pass)
		var steps := 0
		while steps < 20:
			var live := []
			for bt in p.choices_box.get_children():
				if bt is Button and not bt.is_queued_for_deletion() and not (bt as Button).disabled:
					live.append(bt)
			if live.is_empty():
				stuck += 1
				break
			var pick: Button = live[lf.rng.randi_range(0, live.size() - 1)]
			var was_end: bool = pick.text == "Continue"
			pick.pressed.emit()
			if was_end:
				break
			steps += 1
		if steps >= 20:
			stuck += 1
	check(stuck == 0, "30 random plays of the realm chains all end (no dead ends or loops)")
	# ---- M1b.2c 2.10d: every realm fight, won and lost, also after the realm reopens
	var s1 := mk("qingxu", "ancient_shrine", 71)
	_play(p, s1, "realm_shrine", ["Draw your weapon"], 0.0)
	check(SecretRealm.stage(s1, "ancient_shrine") == 0 and s1.c.injury_days > 0.0, "Ancient Shrine: losing to the boars passes nothing")
	s1.c.attrs["body"] = 24.0
	s1.c._mods_key = ""
	_play(p, s1, "realm_shrine", ["Draw your weapon", "Force the doors", "Pay with your sword"], 1.0)
	check(SecretRealm.inherited(s1, "ancient_shrine"), "Ancient Shrine: the Body 22 route reaches the inheritance")
	var k1 := mk("qingxu", "ancient_shrine", 72)
	SecretRealm.set_stage(k1, "ancient_shrine", 2)
	_play(p, k1, "realm_shrine", ["Pay with your sword"], 0.0)
	check(SecretRealm.stage(k1, "ancient_shrine") == 2 and not SecretRealm.inherited(k1, "ancient_shrine") and k1.c.injury_days > 0.0, "Ancient Shrine: losing to the keeper keeps the two passed steps")
	s1.c.day += 361.0
	_play(p, s1, "realm_shrine", ["Clear the courtyard"], 0.0)
	check(SecretRealm.is_open(s1, "ancient_shrine"), "reopened shrine, lost: it stays open for another try")
	var s1st := s1.c.spirit_stones
	_play(p, s1, "realm_shrine", ["Clear the courtyard"], 1.0)
	check(s1.c.spirit_stones == s1st + 80 and SecretRealm.days_closed(s1, "ancient_shrine") == 360, "reopened shrine, won: 80 stones and it seals again")
	var a1 := mk("xuanji", "fallen_abode", 73)
	SecretRealm.clear(a1, "fallen_abode")
	a1.c.day += 361.0
	_play(p, a1, "realm_abode", ["Clear them out"], 0.0)
	check(SecretRealm.is_open(a1, "fallen_abode") and a1.c.injury_days > 0.0, "reopened abode, lost: injured, and it stays open")
	var t1a := mk("xuesha", "blood_altar", 74)
	_play(p, t1a, "realm_altar", ["Go in anyway"], 0.0)
	check(SecretRealm.stage(t1a, "blood_altar") == 0 and t1a.c.injury_days > 0.0, "Blood Altar: losing at the gate passes nothing")
	SecretRealm.set_stage(t1a, "blood_altar", 2)
	_play(p, t1a, "realm_altar", ["Fight for the altar"], 0.0)
	check(SecretRealm.stage(t1a, "blood_altar") == 2 and not SecretRealm.inherited(t1a, "blood_altar"), "Blood Altar: losing to the keeper keeps the two passed steps")
	_play(p, t1a, "realm_altar", ["Fight for the altar"], 1.0)
	check(SecretRealm.inherited(t1a, "blood_altar"), "and winning later takes the inheritance")
	t1a.c.day += 361.0
	_play(p, t1a, "realm_altar", ["Drive them off"], 0.0)
	check(SecretRealm.is_open(t1a, "blood_altar"), "reopened altar, lost: the cultists keep it")
	var t1st := t1a.c.spirit_stones
	var t1pill := int(t1a.c.items.get("marrow_pill", 0))
	_play(p, t1a, "realm_altar", ["Drive them off"], 1.0)
	check(t1a.c.spirit_stones == t1st + 120 and int(t1a.c.items.get("marrow_pill", 0)) == t1pill + 1 and not SecretRealm.is_open(t1a, "blood_altar"), "reopened altar, won: 120 stones, a pill, sealed again")
	p.queue_free()
	for f in ["test_realms"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/%s.json" % f))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
