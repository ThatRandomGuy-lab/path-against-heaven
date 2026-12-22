extends SceneTree
## DESIGN/33: living faces. Every mood is complete and its extra parts exist for both genders; every painted face has all
## its parts; every paragraph's mood tags are known; the event page shows them, paragraph by paragraph.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var bad := []
	for g in ["male", "female"]:
		var x: Dictionary = PersonLook.face_data(g, "_x")
		for m in Mood.KEYS:
			for e in Mood.extras(m):
				if not x.has(e) or not ResourceLoader.exists(PersonLook.ART % [g, "x/" + e]):
					bad.append("%s %s %s" % [g, m, e])
			var o := Mood.open_mouth(m)
			if o != "" and (not x.has("mouth_" + o) or not x.has("mouth_%s_lip" % o)):
				bad.append("%s %s mouth %s" % [g, m, o])
	check(bad.is_empty(), "%d moods, and the kit has every part they need %s" % [Mood.KEYS.size(), str(bad)])
	# the closed eye is closed, the open one is open
	var w := PersonPortrait.new()
	root.add_child(w)
	w.size = Vector2(300, 400)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	w.show_person(PersonLook.make(rng, "female", "village"), 30.0, 80.0)
	PersonPortrait.still = true
	w.feel("weep", true)
	check(w._extra.has("tears") and w._extra.tears[0].modulate.a > 0.95 and w._extra.has("mouth_sob"), "somebody who weeps has tears and an open mouth")
	check(w._mouths.all(func(m): return m[0].modulate.a < 0.05), "and the closed mouth is gone")
	w.feel("calm", true)
	check(w._extra.tears[0].modulate.a < 0.05 and w._mouths[0][0].modulate.a > 0.95, "calm again: no tears, the own mouth")
	w.feel("nonsense")
	check(w.mood == "calm", "an unknown mood is calm")
	w.free()
	# tags
	var re := RegEx.create_from_string("# mood:([^#\\n]*)")
	var n := 0
	var unknown := []
	for f in DirAccess.get_files_at("res://ink/events"):
		if f.ends_with(".ink"):
			for m in re.search_all(FileAccess.get_file_as_string("res://ink/events/" + f)):
				n += 1
				for pair in m.get_string(1).split(","):
					var kv := pair.strip_edges().split("=")
					if kv.size() != 2 or not Mood.KEYS.has(kv[1]) or not (kv[0] == "you" or kv[0].is_valid_int()):
						unknown.append(f + pair)
	check(n > 1400 and unknown.is_empty(), "%d paragraphs carry a mood, all of them known %s" % [n, str(unknown.slice(0, 5))])
	# the event page
	root.add_child(load("res://addons/inkgd/ink_runtime.gd").new())
	var c := Cultivator.create("Lin Mo", "male", "willow_ferry", Talents.roll_root(rng), "random", "normal", "normal", rng)
	var l := Life.start_new(c, 7, "test_faces")
	c.sect = "Qingxu Sect"
	c.rank = "outer"
	c.location = "qingxu_sect"
	var p := EventPanel.new()
	root.add_child(p)
	await process_frame
	await process_frame
	p.paged = true
	p.play(l, "old_liu_1", func(): pass)
	var seen := {}
	var steps := 0
	check(p.waiting() and p.choices_box.get_child_count() == 0, "the first paragraph comes alone, without choices")
	while p.waiting() and steps < 30:
		seen[(p.place.folk.get_child(0) as PersonPortrait).mood] = true
		steps += 1
		p.read_on()   # the rest of the paragraph
		p.read_on()   # the next one
	seen[(p.place.folk.get_child(0) as PersonPortrait).mood] = true
	check(steps >= 2 and seen.size() >= 3, "the face changes while you read (%s)" % ", ".join(seen.keys()))
	check(p.choices_box.get_children().filter(func(b): return not b.is_queued_for_deletion()).size() >= 2, "after the last paragraph come the choices")
	p.free()
	check(Mood.of_words("\"At night we can hear them howling.\"") == "fear" and Mood.of_words("\"Good morning.\"") == "smile", "short lines have a feeling too")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
