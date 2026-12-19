extends Control
## M0 boot screen: placeholder title plus on-device benchmarks (sim tick, save/load).

var out: Label

func _ready() -> void:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(box)
	var title := Label.new()
	title.text = "Path Against Heaven\nM0 tech prototype"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	box.add_child(title)
	for spec in [["Duel: Rival Disciple", "rival"], ["Hunt: Spirit Wolf", "wolf"], ["Both at once", "both"]]:
		var fb := Button.new()
		fb.text = spec[0]
		fb.custom_minimum_size = Vector2(600, 110)
		fb.add_theme_font_size_override("font_size", 38)
		fb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var m: String = spec[1]
		fb.pressed.connect(func(): get_tree().root.set_meta("battle_mode", m); get_tree().change_scene_to_file("res://scenes/battle_screen.tscn"))
		box.add_child(fb)
	var b := Button.new()
	b.text = "Run device benchmark"
	b.custom_minimum_size = Vector2(600, 120)
	b.add_theme_font_size_override("font_size", 40)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(_bench)
	box.add_child(b)
	out = Label.new()
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.add_theme_font_size_override("font_size", 36)
	box.add_child(out)

func _bench() -> void:
	out.text = "Running…"
	await get_tree().process_frame
	var sim := WorldSim.new()
	sim.setup(300, 3000)
	var times: Array[float] = []
	for m in 120:
		var s := Time.get_ticks_usec()
		sim.tick_month()
		times.append((Time.get_ticks_usec() - s) / 1000.0)
	times.sort()
	var p95 := times[int(times.size() * 0.95)]
	var t0 := Time.get_ticks_msec()
	SaveSystem.save("bench", {"world": sim.to_dict(), "characters": []})
	var sv := Time.get_ticks_msec() - t0
	t0 = Time.get_ticks_msec()
	SaveSystem.load_slot("bench")
	var ld := Time.get_ticks_msec() - t0
	out.text = "Monthly tick p95: %.1f ms (target < 50)  %s\nSave %d ms · Load %d ms\n%s" % [
		p95, "✔" if p95 < 50.0 else "✘", sv, ld, OS.get_model_name()]
