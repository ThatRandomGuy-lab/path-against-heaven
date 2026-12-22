extends SceneTree
## M1b.2c 2.4: Wanbao's Bounty Hall 悬赏堂 (your answers 2026-12-22): two named targets once per life, found
## where they were last seen; Bone-Digger Hu carries your stolen talent (returned when you beat him) or someone
## else's rare physique (on him in the fight, so the spoils panel can take it); a wanted cultivator may still
## claim; your own notice can be withdrawn for stones or forged away.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", "wanderer", Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	var l := Life.start_new(cv, seed_val, "test_bounties")
	l.c.location = "wanbao_city"
	return l

func _press(p: EventPanel, prefix: String) -> bool:
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and not (b as Button).disabled and String(b.text).begins_with(prefix):
			b.pressed.emit()
			return true
	return false

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	GameSettings.load_once()
	var p := EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame

	var a := mk(1)
	check(BountyHall.hall_here(a), "the Bounty Hall is in Wanbao City")
	a.c.location = "qinghe_city"
	check(not BountyHall.hall_here(a), "and nowhere else")
	a.c.location = "wanbao_city"
	check(BountyHall.open_targets(a).size() == 2, "two named targets are posted: the Red-Silk Thief and Bone-Digger Hu")

	# ---- the Red-Silk Thief
	var said := BountyHall.accept(a, "red_silk")
	var where := String(BountyHall.data(a).where)
	check(said.contains("last seen at") and (BountyHall.TARGETS.red_silk.places as Array).has(where) and where != "wanbao_city", "taking the bounty tells you where she was last seen (%s)" % where)
	check(BountyHall.accept(a, "hu") == "", "one bounty at a time")
	check(BountyHall.journal(a).any(func(s): return String(s).contains("The Red-Silk Thief")), "the Journal lists the bounty")
	a.c.location = "qingxu_sect" if where != "qingxu_sect" else "qinghe_city"
	check(BountyHall.on_arrive(a) == "", "nothing happens anywhere else")
	a.c.location = where
	check(BountyHall.on_arrive(a) == "bounty_red_silk", "arriving where she was seen starts her event")
	p.auto_win = 0.0
	p.play(a, "bounty_red_silk", func(): pass)
	_press(p, "Draw")
	_press(p, "Continue")
	var moved := String(BountyHall.data(a).where)
	check(BountyHall.taken(a) == "red_silk" and moved != where and moved != "" and a.c.injury_days > 0.0, "losing: she gets away to another haunt (%s)" % moved)
	a.c.location = moved
	var st0 := a.c.spirit_stones
	p.auto_win = 1.0
	p.play(a, "bounty_red_silk", func(): pass)
	_press(p, "Draw")
	var txt := p.prose.get_parsed_text()
	_press(p, "Continue")
	check(a.c.spirit_stones == st0 + 300 and BountyHall.taken(a) == "" and not BountyHall.open_targets(a).has("red_silk") and txt.contains("pays 300"), "winning pays 300 stones and the notice is gone for this life")
	check(BountyHall.accept(a, "red_silk") == "", "a collected bounty cannot be taken again")

	# ---- Bone-Digger Hu with your stolen bone
	var b := mk(2)
	b.c.bone = {}
	b.world["stolen_talent"] = {"kind": "bone", "talent": {"id": "dragon_bone", "stage": 1}}
	b.world.flags["bone_thief"] = true
	BountyHall.accept(b, "hu")
	check(bool(BountyHall.data(b).hu_talent.yours) and String(BountyHall.data(b).hu_talent.talent.id) == "dragon_bone", "Hu carries your own stolen Dragon Bone")
	var o := b.fight_opts("event:bounty_hu")
	o["headless"] = true
	var cw := CombatWorld.new()
	root.add_child(cw)
	cw.setup(String(o.mode), o)
	var hu_bone := ""
	var hu_name := ""
	for ac in cw.actors:
		if ac.team != 0 and ac.has_meta("npc") and String(ac.fname) == "Bone-Digger Hu":
			hu_name = ac.fname
			hu_bone = String((ac.get_meta("npc") as Dictionary).get("bone", {}).get("id", ""))
	check(hu_name == "Bone-Digger Hu" and hu_bone == "dragon_bone", "in the fight Hu carries it (inspect or plunder can see it)")
	cw.queue_free()
	b.c.location = String(BountyHall.data(b).where)
	var st1 := b.c.spirit_stones
	p.play(b, "bounty_hu", func(): pass)
	_press(p, "Take him")
	var t2 := p.prose.get_parsed_text()
	_press(p, "Continue")
	check(b.c.spirit_stones == st1 + 500 and String(b.c.bone.get("id", "")) == "dragon_bone" and not b.world.has("stolen_talent") and not b.world.flags.has("bone_thief") and t2.contains("your own True Dragon Bone"), "beating Hu pays 500 and gives your Dragon Bone back")

	# ---- Hu carrying someone else's physique
	var c := mk(3)
	BountyHall.accept(c, "hu")
	var ht: Dictionary = BountyHall.data(c).hu_talent
	check(not bool(ht.yours) and String(ht.kind) == "physique" and String(Talents.data("physique", String(ht.talent.id)).tier) == "rare", "otherwise Hu carries a stranger's rare physique (%s)" % String(ht.talent.id))

	# ---- your own notice
	var d := mk(4)
	d.c.infamy = 40.0
	check(BountyHall.wanted(d) and BountyHall.notice_price(d) == 600 and BountyHall.journal(d).any(func(s): return String(s).contains("600 spirit stones on your head")), "at infamy 40 you are wanted for 600 stones")
	check(BountyHall.accept(d, "red_silk") != "", "a wanted cultivator may still take a bounty")
	d.c.spirit_stones = 500
	check(BountyHall.withdraw_cost(d) == 400 and BountyHall.withdraw(d) != "" and is_equal_approx(d.c.infamy, 20.0) and d.c.spirit_stones == 100 and not BountyHall.wanted(d), "withdrawing the notice: 400 stones, infamy −20")
	var e := mk(5)
	e.c.infamy = 40.0
	e.c.attrs["charm"] = 26.0
	e.c._mods_key = ""
	e.c.spirit_stones = 150
	var f1 := BountyHall.forge(e)
	check(f1.contains("stamps the claim") and is_equal_approx(e.c.infamy, 10.0) and e.c.spirit_stones == 150 - 100 + 300, "Charm 26 forges the claim: infamy −30, half your own bounty paid out")
	e.c.infamy = 40.0
	e.c.spirit_stones = 500
	check(BountyHall.can_forge(e).contains("remembers") and BountyHall.forge(e) == "", "one forged claim a year")
	var failed := false
	for k in 40:
		var g := mk(100 + k)
		g.c.infamy = 35.0
		g.c.spirit_stones = 200
		var r := BountyHall.forge(g)
		if r.contains("doubled"):
			failed = is_equal_approx(g.c.infamy, 70.0)
			break
	check(failed, "without Charm or Divine Sense 25 it is a gamble, and a failure doubles your infamy (35 → 70)")
	# ---- M1b.2c 2.10d: losing to Bone-Digger Hu
	var h := mk(9)
	BountyHall.accept(h, "hu")
	var was := String(BountyHall.data(h).where)
	h.c.location = was
	var hst := h.c.spirit_stones
	p.auto_win = 0.0
	p.play(h, "bounty_hu", func(): pass)
	_press(p, "Take him")
	_press(p, "Continue")
	check(BountyHall.taken(h) == "hu" and String(BountyHall.data(h).where) != was and h.c.spirit_stones == hst and h.c.injury_days > 0.0, "losing to Hu: no reward, he moves on, you are hurt")
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_bounties.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
