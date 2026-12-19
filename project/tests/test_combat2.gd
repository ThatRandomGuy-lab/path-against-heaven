extends SceneTree
## Combat v2 bot: arena duels (player on auto) across seeds and builds; map pack clear;
## nothing auto-fires by default; determinism.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func run(mode: String, seed_val: int, el: String, form: String, secs := 120.0) -> Dictionary:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup(mode, {"headless": true, "seed": seed_val, "element": el, "form": form})
	w.player_auto = true
	var r := w.simulate(secs)
	var o := {"r": r, "t": w.elapsed, "hp": w.player.hp, "casts": w.player.stats.casts, "dodges": w.player.stats.dodges,
		"dealt": w.player.stats.dealt, "loot": w.player.manuals.size() - 1 + w.loot.size(), "alive": w.actors.filter(func(a): return a.team != 0 and a.alive()).size()}
	w.queue_free()
	return o

func _initialize() -> void:
	# 1. nothing fires by itself (auto OFF by default, no input, no auto-battle)
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("arena", {"headless": true, "seed": 9})
	for f in 240: w.step(1.0 / 60.0)
	check(w.player.stats.casts == 0 and w.player.swords.all(func(s): return s.out <= 0.0), "idle player: no skills or flying swords fire by themselves")
	w.player.loadout().auto["slot1"] = true
	w.player.position = w.actors[1].position + Vector2(-300, 0)
	for f in 120: w.step(1.0 / 60.0)
	check(w.player.stats.casts > 0, "per-skill Auto toggle ON: that skill fires when ready")
	w.queue_free()
	# 2. arena duels across builds
	for build in [["fire", "sword"], ["lightning", "finger"], ["water", "spell"], ["earth", "palm"]]:
		var wins := 0
		var tsum := 0.0
		for s in 6:
			var o := run("arena", 200 + s, build[0], build[1])
			if o.r == "victory": wins += 1
			tsum += o.t
		print("arena %s+%s: win %d/6 avg %.1fs" % [build[0], build[1], wins, tsum / 6.0])
		check(wins >= 1 and wins <= 6, "arena %s %s resolves" % build)
	# 3. map: auto clears the hunting ground (incl. boss) or at least makes progress
	var m := run("map", 77, "fire", "sword", 400.0)
	print("map: %s in %.0fs, enemies left %d, loot %d, dealt %d" % [m.r, m.t, m.alive, m.loot, m.dealt])
	check(m.alive < 11, "map: auto-battle kills enemies across packs")
	# 4. boss fight (player starts at the shrine clearing, auto-battle on)
	for sd in [5, 6]:
		var wb := CombatWorld.new()
		root.add_child(wb)
		wb.setup("map", {"headless": true, "seed": sd, "element": "fire", "form": "sword"})
		wb.player.position = wb.boss.position + Vector2(-450, 250)
		wb.player_auto = true
		var phase2 := false
		var t := 0.0
		while t < 240.0 and wb.boss.alive() and wb.player.alive():
			wb.step(1.0 / 60.0)
			t += 1.0 / 60.0
			if "spiral" in wb.boss.enemy_techs: phase2 = true
		print("boss seed %d: %s at %.0fs, boss hp %d, player hp %d, phase2 %s, peak dodges %d" % [sd,
			"boss down" if not wb.boss.alive() else ("player down" if not wb.player.alive() else "timeout"), t, wb.boss.hp, wb.player.hp, phase2, wb.player.stats.dodges])
		check(phase2, "boss reaches the bullet-hell phase (seed %d)" % sd)
		wb.queue_free()
	# 5. determinism
	var a := run("arena", 42, "fire", "sword")
	var b := run("arena", 42, "fire", "sword")
	check(a.r == b.r and is_equal_approx(a.t, b.t), "deterministic with the same seed")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
