extends SceneTree
## Check sheet for DESIGN/26: one life of 120 years, drawn by the game. WHO=male|female, OUT=file. Top: the four faces at
## nine ages; bottom: the fighter growing from 15 to 18, then ageing.
const AGES := [16.0, 18.0, 32.0, 45.0, 55.0, 65.0, 78.0, 92.0, 115.0]
const GROW := [15.0, 16.0, 17.0, 17.9, 18.0, 40.0, 80.0, 100.0, 118.0]
const HAIR := {"male": ["topknot", "half_up", "short", "high_tail"], "female": ["high_bun", "long_loose", "side_braid", "bun_half"]}

func _initialize() -> void:
	var g := OS.get_environment("WHO") if OS.has_environment("WHO") else "male"
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	root.size = Vector2i(1800, 1480)
	var bg := ColorRect.new()
	bg.color = Color(0.72, 0.76, 0.7)
	bg.size = Vector2(1800, 1480)
	root.add_child(bg)
	var ids: Array = PersonLook.choices("face", g, 30.0).map(func(o): return o.id)
	for r in ids.size():
		var p := PersonLook.make_hero(rng, g, 16.0)
		p.face = ids[r]
		p.hair = {"id": HAIR[g][r], "col": ["2a2833", "3b2c22", "1f1d26", "5a3420"][r]}
		p.beard = ""
		for i in AGES.size():
			var pic := PersonPortrait.new()
			root.add_child(pic)
			pic.position = Vector2(i * 200, r * 260)
			pic.size = Vector2(198, 258)
			pic.show_look(p, AGES[i], 120.0, "", "none", true)
			if r == 0: _label("%d" % int(AGES[i]), Vector2(i * 200 + 6, 0))
	var q := PersonLook.make_hero(rng, g, 16.0)
	q.hair.id = HAIR[g][0]
	for i in GROW.size():
		var f := PersonFigure.new()
		root.add_child(f)
		f.position = Vector2(i * 200, 1050)
		f.size = Vector2(198, 420)
		f.show_figure(Looks.fighter(q, GROW[i], 120.0, "", "none"))
		_label("%.1f" % GROW[i], Vector2(i * 200 + 6, 1044))
	for i in 20:
		await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("OUT"))
	quit()

func _label(t: String, at: Vector2) -> void:
	var l := Label.new()
	l.text = t
	l.position = at
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", Color.BLACK)
	root.add_child(l)
