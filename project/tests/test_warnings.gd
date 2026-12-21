extends SceneTree
## M1b.2c 1.2: hostile warning circles use the dark element palette (lightning deep violet, poison dark green,
## earth dark umber, fire/blood dark red, water/ice deep blue, metal/none dark slate); player strikes keep
## today's pale telegraph and carry no warn_col. Hit radius and timing are unchanged.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func col_close(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.002 and absf(a.g - b.g) < 0.002 and absf(a.b - b.b) < 0.002 and absf(a.a - b.a) < 0.002

func world(mode: String, sd: int) -> CombatWorld:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup(mode, {"headless": true, "seed": sd, "element": "fire", "form": "sword", "companions": 0, "realm": "fe"})
	return w

## The last spawned telegraph bullet (-1 if none).
func last_tele(w: CombatWorld) -> int:
	for i in range(w.bullets.count - 1, -1, -1):
		if w.bullets.meta[i].get("telegraph", false):
			return i
	return -1

func tele_count(w: CombatWorld, team: int) -> int:
	var n := 0
	for i in w.bullets.count:
		if w.bullets.meta[i].get("telegraph", false) and int(w.bullets.team[i]) == team:
			n += 1
	return n

func warn_of(w: CombatWorld, i: int) -> Color:
	var c: Color = w.bullets.meta[i].get("warn_col", Color(0, 0, 0, 0))
	return c

func _initialize() -> void:
	_test_palette()
	_test_tribulation()
	_test_player_unchanged()
	_test_hostile_elements()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)

func _test_palette() -> void:
	check(col_close(BulletSystem.warn_color("lightning", Color(0.8, 0.85, 1.0)), Color(0.35, 0.15, 0.55)), "palette: lightning -> deep violet (0.35, 0.15, 0.55)")
	check(col_close(BulletSystem.warn_color("poison", Color(0.45, 0.9, 0.3)), Color(0.15, 0.35, 0.12)), "palette: poison -> dark green (0.15, 0.35, 0.12)")
	check(col_close(BulletSystem.warn_color("earth", Color(0.65, 0.55, 0.45)), Color(0.35, 0.22, 0.1)), "palette: earth -> dark umber (0.35, 0.22, 0.1)")
	check(col_close(BulletSystem.warn_color("fire", Color(1.0, 0.45, 0.15)), Color(0.5, 0.08, 0.06)), "palette: fire -> dark red (0.5, 0.08, 0.06)")
	check(col_close(BulletSystem.warn_color("blood", Color(0.85, 0.1, 0.2)), Color(0.5, 0.08, 0.06)), "palette: blood -> dark red (0.5, 0.08, 0.06)")
	check(col_close(BulletSystem.warn_color("water", Color(0.3, 0.6, 1.0)), Color(0.08, 0.2, 0.45)), "palette: water -> deep blue (0.08, 0.2, 0.45)")
	check(col_close(BulletSystem.warn_color("ice", Color(0.7, 0.95, 1.0)), Color(0.08, 0.2, 0.45)), "palette: ice -> deep blue (0.08, 0.2, 0.45)")
	check(col_close(BulletSystem.warn_color("metal", Color(0.9, 0.9, 0.75)), Color(0.2, 0.2, 0.25)), "palette: metal -> dark slate (0.2, 0.2, 0.25)")
	check(col_close(BulletSystem.warn_color("none", Color(0.82, 0.9, 1.0)), Color(0.2, 0.2, 0.25)), "palette: none -> dark slate (0.2, 0.2, 0.25)")
	var base := Color(0.85, 0.85, 1.0)
	check(col_close(BulletSystem.warn_color("wood", base), base.darkened(0.6)), "palette: unknown element falls back to the passed colour darkened 60%")
	var pa := [Color(0.8, 0.85, 1.0), Color(0.45, 0.9, 0.3), Color(0.65, 0.55, 0.45), Color(0.9, 0.2, 0.35), Color(0.3, 0.6, 1.0), Color(0.85, 0.85, 1.0)]
	var ea := ["lightning", "poison", "earth", "blood", "water", "metal"]
	var darker := true
	for i in pa.size():
		if BulletSystem.warn_color(ea[i], pa[i]).get_luminance() >= pa[i].get_luminance() * 0.6:
			darker = false
	check(darker, "every warning palette colour is markedly darker than the strike's pale colour (reads on pale wash)")

func _test_tribulation() -> void:
	var tw := 0.0
	var w := world("tribulation", 11)
	var idx := -1
	while tw < 3.0 and idx < 0:
		w.step(1.0 / 60.0)
		tw += 1.0 / 60.0
		idx = last_tele(w)
	check(idx >= 0, "tribulation: a lightning telegraph appears (after %.2f s)" % tw)
	if idx < 0:
		w.queue_free()
		return
	check(int(w.bullets.team[idx]) == 1, "tribulation telegraph belongs to Heaven (team 1)")
	check(col_close(warn_of(w, idx), Color(0.35, 0.15, 0.55)), "tribulation telegraph carries the deep violet lightning warn_col (%s)" % str(warn_of(w, idx)))
	var td0: float = w.bullets.meta[idx].get("delay0", 0.0)
	check(is_equal_approx(w.bullets.radius[idx], 90.0) and is_equal_approx(td0, 0.8) and is_equal_approx(w.bullets.delay[idx], 0.8), "tribulation telegraph keeps its hit radius (90) and delay (0.8 s)")
	# the fill grows from ~0.15 to ~0.45 as 1 - delay/delay0 goes 0 -> 1 (drawn in bullets.gd _draw)
	for f in 12:
		w.step(1.0 / 60.0)
	idx = last_tele(w)
	check(idx >= 0 and w.bullets.delay[idx] > 0.0 and w.bullets.delay[idx] < 0.75, "tribulation telegraph is mid-delay after 0.2 s (delay %.2f of %.2f)" % [w.bullets.delay[idx], td0])
	w.queue_free()

func _test_player_unchanged() -> void:
	var w := world("duel_rival", 12)
	w.cast_tech(w.hero, "thunder", w.hero.position + Vector2(140, 0))
	check(tele_count(w, 0) == 5, "player thunder spawns its 5 telegraphed strikes (team 0)")
	var no_warn := true
	var pale := true
	for i in w.bullets.count:
		if w.bullets.meta[i].get("telegraph", false):
			if w.bullets.meta[i].has("warn_col"):
				no_warn = false
			var c: Color = w.bullets.col[i]
			if not col_close(c, Color(0.8, 0.85, 1.0)):
				pale = false
	check(no_warn, "player strikes carry no warn_col (the dark palette is hostile-only)")
	check(pale, "player thunder keeps its pale colour (0.8, 0.85, 1.0)")
	# a player talent skill (strike kind) is also left alone
	w.cast_tech(w.hero, "tk_bone_sword", w.hero.position + Vector2(100, 0))
	w.cast_tech(w.hero, "tk_dragon_claw", w.hero.position + Vector2(100, 0))
	var no_warn2 := true
	for i in w.bullets.count:
		if w.bullets.meta[i].get("telegraph", false) and w.bullets.meta[i].has("warn_col"):
			no_warn2 = false
	check(no_warn2, "player talent strikes (Bone Sword, Dragon Claw) carry no warn_col either")
	w.queue_free()

func _test_hostile_elements() -> void:
	var w := world("duel_elder", 13)
	# elder slam: blood -> dark red; hit radius and timing unchanged
	var n0: int = w.bullets.count
	w.cast_tech(w.boss, "slam", w.hero.position)
	var i_slam := last_tele(w)
	check(w.bullets.count == n0 + 1 and i_slam >= 0 and col_close(warn_of(w, i_slam), Color(0.5, 0.08, 0.06)), "elder slam telegraph carries the dark red blood warn_col")
	check(i_slam >= 0 and is_equal_approx(w.bullets.radius[i_slam], 150.0) and is_equal_approx(w.bullets.delay[i_slam], 0.85) and is_equal_approx(w.bullets.life[i_slam], 0.99), "elder slam keeps its hit radius (150) and timing (delay 0.85, life 0.99)")
	# serpent spit: poison -> dark green, plus the puddle records delay0 for its landing warning
	var sn: Actor = w.spawn_enemy("serpent", w.hero.position + Vector2(260, 40), 0)
	w.cast_tech(sn, "spit", w.hero.position + Vector2(120, 0))
	var i_spit := last_tele(w)
	check(i_spit >= 0 and col_close(warn_of(w, i_spit), Color(0.15, 0.35, 0.12)), "serpent spit telegraph carries the dark green poison warn_col")
	var hz: Dictionary = w.hazards[w.hazards.size() - 1]
	check(int(hz.team) == 1 and float(hz.delay) > 0.0 and is_equal_approx(float(hz.delay0), float(hz.delay)), "spit puddle is hostile (team 1) and records delay0 = delay (%.2f s) for its warning fill" % float(hz.delay))
	# ape slam + boulder rain: earth -> dark umber
	var ape: Actor = w.spawn_enemy("ape_king", w.hero.position + Vector2(-300, 60), 0)
	w.cast_tech(ape, "ape_slam", Vector2.ZERO)
	var i_ape := last_tele(w)
	check(i_ape >= 0 and col_close(warn_of(w, i_ape), Color(0.35, 0.22, 0.1)), "ape king slam telegraph carries the dark umber earth warn_col")
	var before: int = w.bullets.count
	w.cast_tech(ape, "boulder_rain", w.hero.position)
	var earth_ok := true
	var added := 0
	for i in range(before, w.bullets.count):
		if w.bullets.meta[i].get("telegraph", false):
			added += 1
			if not col_close(warn_of(w, i), Color(0.35, 0.22, 0.1)):
				earth_ok = false
	check(added == 6 and earth_ok, "boulder rain: all 6 telegraphs carry the dark umber earth warn_col (%d)" % added)
	# hawk thunder_call: lightning -> deep violet
	var hawk: Actor = w.spawn_enemy("hawk_lord", w.hero.position + Vector2(420, -60), 0)
	w.cast_tech(hawk, "thunder_call", w.hero.position)
	var i_hc := last_tele(w)
	check(i_hc >= 0 and col_close(warn_of(w, i_hc), Color(0.35, 0.15, 0.55)), "hawk thunder_call telegraph carries the deep violet lightning warn_col")
	# water caster mines: water -> deep blue
	var ca: Actor = w.spawn_enemy("caster", w.hero.position + Vector2(-420, 0), 0)
	w.cast_tech(ca, "mines", w.hero.position)
	var i_min := last_tele(w)
	check(i_min >= 0 and col_close(warn_of(w, i_min), Color(0.08, 0.2, 0.45)), "water caster's mines telegraph carries the deep blue water warn_col")
	# unknown element: wolf king stomp (wood) -> the passed colour darkened 60%
	var wk: Actor = w.spawn_enemy("wolf_king", w.hero.position + Vector2(0, 260), 0)
	w.cast_tech(wk, "stomp", Vector2.ZERO)
	var i_st := last_tele(w)
	check(i_st >= 0 and col_close(warn_of(w, i_st), Color(0.85, 0.85, 1.0).darkened(0.6)), "unknown element (wolf king stomp, wood) darkens the passed colour 60%")
	# player-owned ground hazard (Earth + Fire combo) is not hostile: team 0, no landing warning
	w.add_hazard(w.hero.position, 70.0, 6.0, 2.5, w.hero, "magma")
	var hz2: Dictionary = w.hazards[w.hazards.size() - 1]
	check(int(hz2.team) == 0 and float(hz2.delay0) == 0.0 and float(hz2.delay) == 0.0, "player-owned magma pool stays team 0 with no warning delay")
	# every hostile telegraph carries a warn_col
	var all_have := true
	for i in w.bullets.count:
		if w.bullets.meta[i].get("telegraph", false) and int(w.bullets.team[i]) != 0 and not w.bullets.meta[i].has("warn_col"):
			all_have = false
	check(all_have and tele_count(w, 1) > 0, "every hostile telegraph spawned here carries a warn_col (%d hostile telegraphs)" % tele_count(w, 1))
	w.queue_free()
