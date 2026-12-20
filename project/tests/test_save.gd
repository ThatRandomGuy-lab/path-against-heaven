extends SceneTree
## M0.9: save round-trip, size and timing, and v1 -> v2 migration.

var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	var sim := WorldSim.new()
	sim.setup(300, 3000)
	for m in 24: sim.tick_month()
	var data := {"world": sim.to_dict(), "characters": [{"name": "Test", "age": 16, "origin": "mortal"}]}
	var t0 := Time.get_ticks_msec()
	check(SaveSystem.save("test", data) == OK, "save writes")
	var save_ms := Time.get_ticks_msec() - t0
	t0 = Time.get_ticks_msec()
	var back := SaveSystem.load_slot("test")
	var load_ms := Time.get_ticks_msec() - t0
	var size_kb := FileAccess.open("user://saves/test.json", FileAccess.READ).get_length() / 1024.0
	print("save %d ms, load %d ms, size %.0f KB" % [save_ms, load_ms, size_kb])
	check(back.get("version") == SaveSystem.VERSION, "version stamped")
	check(int(back.world.month) == 24, "world month round-trips")
	check(back.world.t2.age is PackedFloat32Array and back.world.t2.age.size() == 3000, "packed T2 arrays round-trip")
	check(is_equal_approx(back.world.t2.age[123], sim.t2_age[123]), "T2 values exact")
	check(back.world.t1.size() == 300, "T1 NPCs round-trip")
	check(back.characters[0].name == "Test", "character list")
	# v1 migration
	var v1 := {"version": 1, "player": {"name": "Old"}, "world": {}}
	var mig := SaveSystem.migrate(v1)
	check(mig.version == SaveSystem.VERSION and mig.characters[0].name == "Old" and not mig.has("player"), "v1 -> v2 migration")
	check(mig.has("life"), "v2 -> v3 migration adds the life section")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
