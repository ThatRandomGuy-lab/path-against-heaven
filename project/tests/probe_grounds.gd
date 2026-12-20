extends SceneTree
## M1a.1 difficulty probe (not part of the test runner): auto-battle a cultivator through each hunting
## ground at the low end / middle / top of its band, normal hunts and king fights, several seeds.
##   godot --headless --path project -s res://tests/probe_grounds.gd

func mk(layer: int) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var root := Cultivation.roll_root("genius", rng)
	var cv := Cultivator.create("Probe", "male", "genius", root, "fate", "cultivator", "choose", rng)
	if layer <= 15:
		cv.realm = 1
		cv.layer = layer
	else:
		cv.realm = 2
		cv.layer = layer - 16
	return Life.start_new(cv, 11, "probe")

func run(fid: String, layer: int, seeds: int) -> String:
	var wins := 0
	var t := 0.0
	var hp := 0.0
	var kills := 0
	var taken := 0.0
	var items := 0
	for s in seeds:
		var o := mk(layer).fight_opts(fid)
		o["headless"] = true
		o["seed"] = 100 + s
		var w := CombatWorld.new()
		root.add_child(w)
		w.setup("map", o)
		w.player_auto = true
		w.player_brain.seek = true
		var r := w.simulate(300.0)
		var lr := w.life_result()
		if r == "victory":
			wins += 1
		t += w.elapsed
		hp += float(lr.hp_frac)
		taken += float(w.hero.stats.taken) / maxf(w.hero.max_hp, 1.0)
		items += int(w.hero.stats.items)
		for k in lr.kills:
			kills += int(lr.kills[k])
		w.queue_free()
	return "%-14s L%-2d  win %d/%d  t %.0fs  hp %.2f  taken %.2f×hp  items %.1f  kills %.1f" % [fid, layer, wins, seeds, t / seeds, hp / seeds, taken / seeds, float(items) / seeds, float(kills) / seeds]

func _initialize() -> void:
	var only := OS.get_environment("PROBE")
	for g in CombatWorld.GROUNDS:
		if only != "" and only != g:
			continue
		var band: Array = CombatWorld.GROUNDS[g].band
		var lo := int(band[0])
		var mid := int((int(band[0]) + int(band[1])) / 2.0)
		var hi := int(band[1])
		for L in [lo, mid, hi]:
			print(run("hunt:" + g, L, 3))
		for L in [hi, hi + 2]:
			print(run("king:" + g, L, 3))
	quit()
