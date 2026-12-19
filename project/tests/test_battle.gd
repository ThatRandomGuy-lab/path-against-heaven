extends SceneTree
## M0.6/0.7: headless combat bot. Both sides on AI, 3 modes x 8 seeds.
## Checks every fight resolves, nothing errors, and reports win rates / durations for balance.

var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func run_one(mode: String, seed_val: int, preset := "balanced") -> Dictionary:
	var b := Battle.new()
	root.add_child(b)
	b.setup(mode, seed_val, true)
	b.player_brain.preset = preset
	var r := b.simulate(180.0)
	var out := {"result": r, "time": b.elapsed, "hp": b.player.hp, "casts": b.player.stats.casts,
		"dodges": b.player.stats.dodges, "dealt": b.player.stats.dmg_dealt}
	b.queue_free()
	return out

func _initialize() -> void:
	for mode in ["rival", "wolf", "both"]:
		var wins := 0
		var times := 0.0
		var casts := 0
		var dodges := 0
		var timeouts := 0
		for s in 8:
			var o := run_one(mode, 100 + s)
			if o.result == "victory": wins += 1
			if o.result == "timeout": timeouts += 1
			times += o.time
			casts += o.casts
			dodges += o.dodges
		print("%-6s win %d/8  avg %.1fs  timeouts %d  player casts/fight %.1f  dodges/fight %.1f" % [mode, wins, times / 8.0, timeouts, casts / 8.0, dodges / 8.0])
		check(timeouts == 0, "%s fights all resolve within 180 s" % mode)
		check(casts > 0, "%s: AI uses techniques" % mode)
		check(dodges > 0, "%s: AI dodges" % mode)
	# presets change behaviour
	var agg := run_one("rival", 7, "aggressive")
	var dfn := run_one("rival", 7, "defensive")
	print("preset rival seed7: aggressive %s %.1fs dodges %d | defensive %s %.1fs dodges %d" % [agg.result, agg.time, agg.dodges, dfn.result, dfn.time, dfn.dodges])
	check(agg.time != dfn.time or agg.dodges != dfn.dodges, "presets produce different fights")
	# determinism: same seed -> same result
	var a1 := run_one("both", 42)
	var a2 := run_one("both", 42)
	check(a1.result == a2.result and is_equal_approx(a1.time, a2.time), "deterministic with the same seed")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
