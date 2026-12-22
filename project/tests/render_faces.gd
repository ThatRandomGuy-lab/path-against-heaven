extends SceneTree
## DESIGN/33: a sheet of moods. OS env: MOODS=calm,smile… (default all) WHO=n people · saves user://faces.jpg
func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	PersonPortrait.still = true
	var moods: Array = Array(OS.get_environment("MOODS").split(",", false)) if OS.get_environment("MOODS") != "" else Mood.KEYS.keys()
	var ppl := [["female", 26.0, "gentle", "long_loose", "2a2422", "none"], ["male", 24.0, "calm", "topknot", "3a2a20", "none"], ["female", 95.0, "proud", "high_bun", "241f2a", "none"], ["male", 90.0, "rough", "half_up", "2a2422", "none"], ["male", 16.0, "gentle", "high_tail", "4a3022", "none"]]
	var n := int(OS.get_environment("WHO")) if OS.get_environment("WHO") != "" else ppl.size()
	var w := int(OS.get_environment("W")) if OS.get_environment("W") != "" else 168
	var h := int(w * 1.13)
	var cols := int(OS.get_environment("COLS")) if OS.get_environment("COLS") != "" else 11
	root.size = Vector2i(w * cols, (h + 22) * ceili(moods.size() / float(cols)) * n)
	var y0 := 0
	for q in ppl.slice(0, n):
		var rng := RandomNumberGenerator.new()
		rng.seed = 4
		var p := PersonLook.make(rng, q[0], "village")
		p.face = q[2]
		p.hair = {"id": q[3], "col": q[4]}
		p.beard = ""
		p.mark = ""
		for i in moods.size():
			var pic := PersonPortrait.new()
			var f := PersonPortrait.framed(pic, Vector2(w - 8, h - 8))
			f.position = Vector2((i % cols) * w, y0 + (i / cols) * (h + 22))
			root.add_child(f)
			pic.cover = true
			pic.show_person(p, q[1], 100.0, [], true)
			pic.feel(moods[i], true)
			var l := Label.new()
			l.text = moods[i]
			l.add_theme_font_size_override("font_size", 16)
			l.position = f.position + Vector2(6, h - 4)
			root.add_child(l)
		y0 += (h + 22) * ceili(moods.size() / float(cols))
	for i in 12:
		await process_frame
	root.get_texture().get_image().save_jpg("user://faces.jpg", 0.92)
	quit()
