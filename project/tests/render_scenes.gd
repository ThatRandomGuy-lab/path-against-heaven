extends SceneTree
## Pictures of event scenes: places mixed from pieces, people from parts (DESIGN/27).
## godot --path project -s res://tests/render_scenes.gd -- <out dir> [ids...]
func _initialize() -> void:
	_run.call_deferred()   # portraits need the tree

func _run() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	var ids := Array(a.slice(1))
	if ids.is_empty():
		ids = Cast.data().cast.keys() + Cast.data().scenes.keys()
	var c := Cultivator.new()
	c.name = "Lin Mo"; c.gender = "male"
	var r := RandomNumberGenerator.new(); r.seed = 5
	c.look = PersonLook.make_hero(r, "male", 20.0)
	c.birth_day = c.day - 20.0 * Cultivation.DAYS_PER_YEAR
	var l := Life.start_new(c, 4, "render_scenes")
	c.birth_day = c.day - 20.0 * Cultivation.DAYS_PER_YEAR
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	# Windows cuts a window down to the desktop, which squeezed the picture: draw into a viewport of the full size instead
	var sheet := SubViewport.new()
	sheet.size = Vector2i(540 * mini(6, ids.size()), 930 * (2 if ids.size() > 6 else 1))
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	var n := 0
	var page := 0
	var views := []
	for i in 12:
		var v := PlaceView.new()
		sheet.add_child(v)
		v.position = Vector2(540 * (i % 6), 930 * (i / 6)); v.size = Vector2(540, 930)
		views.append(v)
	for id in ids:
		var cg := String(Director.index().get(id, {}).get("cg", ""))
		var sect: String = People.LIST[cg.substr(2)].sect if cg.begins_with("p_") else ["Qingxu Sect", "Xuanji Sect", "Xuesha Sect"][n % 3]
		c.sect = sect; c.rank = ["servant", "outer", "inner"][n % 3]
		c.location = {"Qingxu Sect": "qingxu", "Xuanji Sect": "xuanji", "Xuesha Sect": "xuesha"}[sect]
		for loc in SectExam.EXAMS:
			if SectExam.EXAMS[loc].sect == sect:
				c.location = loc
		var v: PlaceView = views[n % 12]
		v.show_place(Cast.place(l, id, cg))
		v.show_people(Cast.people(l, id, cg), Looks.layers(c.person(), c.age_years(), c.lifespan(), c.sect, c.rank))
		n += 1
		if n % 12 == 0 or n == ids.size():
			for k in 8:
				await process_frame
			var im := sheet.get_texture().get_image()
			im.resize(1890, roundi(1890.0 * im.get_height() / im.get_width()), Image.INTERPOLATE_LANCZOS)
			im.save_jpg("%s/scenes_%d.jpg" % [out, page], 0.88)
			print(page, " ", ids.slice(page * 12, page * 12 + 12))
			page += 1
			for w in views:
				w.show_place({}); w.show_people([], [])
	quit()
