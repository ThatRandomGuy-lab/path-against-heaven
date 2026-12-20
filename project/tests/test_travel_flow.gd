extends SceneTree
## M1b: a real journey on the map screen: Qingxu Sect → Wanbao City, leg by leg, events allowed on the way.
var fails := 0
func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	Controls.ensure()
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var cv := Cultivator.create("Walker", "female", "mortal", Cultivation.roll_root("mortal", rng), "fate", "cultivator", "choose", rng)
	var life := Life.start_new(cv, 8, "test_travel")
	var day0 := life.c.day
	var map: Node = load("res://scenes/world_map.tscn").instantiate()
	root.add_child(map)
	current_scene = map
	await process_frame
	map.events.auto = true
	map._travel_to("wanbao_city")
	var frames := 0
	var events_seen := 0
	while current_scene == map and frames < 4000:
		frames += 1
		if map.events.visible:
			events_seen += 1
			var live: Array = map.events.choices_box.get_children().filter(func(b): return b is Button and not b.disabled and not b.is_queued_for_deletion())
			if not live.is_empty():
				live[0].pressed.emit()
		await process_frame
	check(life.c.location == "wanbao_city", "the journey ends in Wanbao City (%s)" % life.c.location)
	check(is_equal_approx(life.c.day - day0, 14.0) or life.c.day - day0 > 14.0, "14 days pass on the road (%.0f)" % (life.c.day - day0))
	check(not life.world.has("travel"), "the journey is finished")
	await process_frame
	check(current_scene != null and String(current_scene.scene_file_path).ends_with("residence.tscn"), "arriving opens the place (%s)" % (current_scene.scene_file_path if current_scene else "none"))
	print("events on the way (frames with an event open): ", events_seen)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_travel.json"))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
