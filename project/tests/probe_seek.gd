extends SceneTree
## Bug 7 check: auto-battle with no input finishes a hunt whose packs start far away.
func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var cv := Cultivator.create("Seek", "male", "genius", Talents.roll_root("genius", rng), "fate", "cultivator", "choose", rng, {"physique": {}, "bone": {}, "eye": {}})
	cv.layer = 6
	var l := Life.start_new(cv, 5, "probe")
	for g in ["baishou", "hills", "blood_pens"]:
		var o := l.fight_opts("hunt:" + g)
		o["headless"] = true
		o["seed"] = 9
		var w := CombatWorld.new()
		root.add_child(w)
		w.setup("map", o)
		w.player_auto = true
		var r := w.simulate(300.0)
		print(g, ": ", r, " in ", roundi(w.elapsed), "s")
		w.queue_free()
	quit()
