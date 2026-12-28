extends SceneTree
## M1b.2c 2.7: the talent event functions deferred from 2b, and stat-gated options in the older events (your
## answers 2026-12-22): Heavenly Eye hints under key choices; True Dragon Bone kings may yield (35%, 50%
## awakened; take the core or fight); Tyrant Body / Fiend Eye intimidation in human ambushes (Body / Divine
## Sense 22, else a coin flip that makes them angrier); Truth Eye and Ethereal options; 1–2 stat options per event.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func mk(seed_val := 7) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cv := Cultivator.create("Test", "male", "wanderer", Talents.roll_root(rng), "fate", "cultivator", "choose", rng,
		{"physique": {}, "bone": {}, "eye": {}, "attrs": Attributes.neutral()})
	return Life.start_new(cv, seed_val, "test_talent_events")

func give(l: Life, kind: String, id: String, stage := 0) -> void:
	l.c.set(kind, {"id": id, "stage": stage, "hidden": false})
	l.c._mods_key = ""

func set_attr(l: Life, a: String, v: float) -> void:
	l.c.attrs[a] = v
	l.c._mods_key = ""

func _labels(p: EventPanel) -> Array:
	return p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion()).map(func(b): return String(b.text))

func _enabled(p: EventPanel, prefix: String) -> bool:
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and String(b.text).begins_with(prefix):
			return not (b as Button).disabled
	return false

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

	# ---- Heavenly Eye hints
	var a := mk(1)
	a.c.location = "willow_ferry"
	p.play(a, "ferry_toll", func(): pass)
	var plain := _labels(p)
	check(not plain.any(func(s): return String(s).contains("§") or String(s).contains("天眼")), "without the Heavenly Eye the hints are hidden and no markup shows")
	give(a, "eye", "heaven_eye")
	p.play(a, "ferry_toll", func(): pass)
	var seen := _labels(p)
	check(seen.any(func(s): return String(s).contains("天眼 · he speaks to the water")), "with it, a 天眼 hint appears under the key choices")
	_press(p, "Pay the three")
	check(not p.prose.get_parsed_text().contains("天眼") and not p.prose.get_parsed_text().contains("§"), "the chosen line is echoed without its hint")
	# every event's first screen renders without stray markup, for a seer with every talent option visible
	var bad := []
	var hinted := 0
	for id in Director.index():
		p.play(a, String(id), func(): pass)
		for s in _labels(p):
			if String(s).contains("§"):
				bad.append(String(id))
			if String(s).contains("天眼"):
				hinted += 1
	check(bad.is_empty(), "no event shows raw § markup (%s)" % str(bad))
	check(hinted >= 12, "Heavenly Eye hints across the events' first screens (%d)" % hinted)

	# ---- intimidation
	var t := mk(2)
	t.c.location = "qinghe_city"
	p.play(t, "ambush_toll", func(): pass)
	check(not _labels(p).any(func(s): return String(s).contains("Tyrant Body") or String(s).contains("Fiend Eye")), "no intimidation option without the talent")
	give(t, "physique", "tyrant")
	set_attr(t, "body", 30.0)
	p.play(t, "ambush_toll", func(): pass)
	check(_enabled(p, "Let the Tyrant Body"), "the Tyrant Body offers intimidation in a road ambush")
	var st := t.c.spirit_stones
	_press(p, "Let the Tyrant Body")
	check(p.prose.get_parsed_text().contains("throws away his sword and runs") and t.c.stats.fights == 0, "Body 22+: he backs off, no fight")
	set_attr(t, "body", 1.0)
	var oks := 0
	var angry := false
	for k in 200:
		t.world.erase("angry_foes")
		if t.intimidate("tyrant"):
			oks += 1
		elif t.world.has("angry_foes"):
			angry = true
	check(oks > 70 and oks < 130 and angry, "below Body 22 it is a coin flip (%d/200), and a failure angers them" % oks)
	t.world["angry_foes"] = Life.ANGRY_SCALE
	var base := float(t.fight_opts("event:rogue_toll").enemy_scale)
	var o2 := t.fight_opts("event:rogue_toll")
	check(not t.world.has("angry_foes") and is_equal_approx(float(o2.enemy_scale), base / Life.ANGRY_SCALE), "the angry fight is 25%% harder, once")
	var f := mk(3)
	give(f, "eye", "fiend_eye")
	set_attr(f, "divine_sense", 30.0)
	var inf := f.c.infamy
	check(f.intimidate("fiend") and f.c.infamy > inf, "the Fiend Eye's fear spreads your name (infamy +1)")
	check(not f.intimidate("tyrant"), "without a Tyrant Body there is no Tyrant intimidation")
	for ev in ["ambush_bandits", "bounty_hunters", "raid_road"]:
		p.play(f, ev, func(): pass)
		check(_labels(p).any(func(s): return String(s).begins_with("Turn the Fiend Eye")), "%s offers the Fiend Eye" % ev)

	# ---- True Dragon Bone: beast kings may yield
	var d := mk(4)
	check(not d.dragon_yields("baishou"), "no yield without the bone")
	give(d, "bone", "dragon_bone")
	var n := 0
	for k in 400:
		if d.dragon_yields("baishou"):
			n += 1
	check(n > 110 and n < 170, "35%% of challenges a king yields (%d/400)" % n)
	give(d, "bone", "dragon_bone", 1)
	n = 0
	for k in 400:
		if d.dragon_yields("baishou"):
			n += 1
	check(n > 170 and n < 230, "50%% once the bone is awakened (%d/400)" % n)
	var s0 := d.c.spirit_stones
	var pelts := int(d.c.materials.get("Spirit Wolf Pelt", 0))
	var msg := d.dragon_accept("baishou")
	check(d.c.spirit_stones == s0 + 170 and int(d.c.materials.get("Spirit Wolf Pelt", 0)) == pelts + 2 and msg.contains("Silvermane Wolf King"), "taking its core: half its stones + a core (170), half its pelts")
	check(d.king_alive("baishou") and not d.dragon_yields("baishou"), "the king lives on, and will not yield again for a year")
	d.c.day += 361.0
	var again := false
	for k in 40:
		again = again or d.dragon_yields("baishou")
	check(again, "a year later it may yield again")
	d.c.location = "willow_ferry"
	p.play(d, "village_boars", func(): pass)
	check(_press(p, "Let the boars smell"), "the dragon in your bones drives off lesser beasts in events")
	_press(p, "Continue")
	check(bool(d.world.flags.get("ferry_friend", false)) and d.c.stats.fights == 0, "the boars flee without a fight")

	# ---- Truth Eye and Ethereal
	var e := mk(5)
	give(e, "eye", "truth_eye")
	e.c.location = "wanbao_city"
	var miss := 0
	for k in 10:
		var s1 := e.c.spirit_stones
		p.play(e, "pickpocket", func(): pass)
		if not p.prose.get_parsed_text().contains("thin wrist"):
			miss += 1
	check(miss == 0, "the Truth-Seeing Eye always catches the pickpocket")
	p.play(e, "ambush_toll", func(): pass)
	check(_press(p, "See what he is really guarding"), "it sees through the toll-taker")
	var g := mk(6)
	give(g, "physique", "ethereal")
	g.c.location = "ancient_shrine"
	p.play(g, "realm_shrine", func(): pass)
	check(_press(p, "Send your soul ahead"), "the Ethereal Soul Body scouts a secret realm")
	check(SecretRealm.stage(g, "ancient_shrine") == 1, "and finds the way past its first guardians")

	# ---- stat-gated options
	var h := mk(7)
	h.c.location = "willow_ferry"
	set_attr(h, "charm", 10.0)
	p.play(h, "ferry_toll", func(): pass)
	check(_labels(p).any(func(s): return String(s).begins_with("Trade him a story") and String(s).contains("(Charm 20)")) and not _enabled(p, "Trade him a story"), "Charm 20 option shown locked below 20")
	set_attr(h, "charm", 21.0)
	p.play(h, "ferry_toll", func(): pass)
	check(_press(p, "Trade him a story"), "and open at 21")
	_press(p, "Continue")
	check(int(h.c.items.get("qi_gathering", 0)) >= 1, "the story pays a pill")
	var gated := 0
	for f2 in ["qinghe", "baishou", "wanbao_road", "yunmu_xuezhao", "demonic"]:
		var txt := FileAccess.get_file_as_string("res://ink/events/%s.ink" % f2)
		gated += txt.count("attr(\"") + txt.count("talent(\"")
	check(gated >= 30, "the older events now carry stat and talent options (%d conditions)" % gated)
	p.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_talent_events.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
