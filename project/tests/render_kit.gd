extends SceneTree
## Contact sheets of the scene kit (DESIGN/33): every place with layers, without people or with (-- <out dir> [folk] names or prefixes...)
## xvfb-run -a godot --rendering-driver opengl3 -s res://tests/render_kit.gd -- /tmp/out folk sc_
func _initialize() -> void:
	_run.call_deferred()   # portraits need the tree

func _run() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	var want := Array(a.slice(1))
	var folk := want.has("folk")
	want.erase("folk")
	var pl: Dictionary = Cast.data().places
	var names := pl.keys().filter(func(n): return pl[n].has("layers") and (want.is_empty() or want.any(func(w): return String(n).begins_with(w))))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var c := Cultivator.new()
	c.name = "Lin Mo"; c.gender = "male"
	var r := RandomNumberGenerator.new(); r.seed = 5
	c.look = PersonLook.make_hero(r, "male", 20.0)
	var l := Life.start_new(c, 4, "render_kit")
	c.birth_day = c.day - 20.0 * Cultivation.DAYS_PER_YEAR
	var me := Looks.layers(c.person(), c.age_years(), c.lifespan(), "", "none")
	for wide in [false, true]:
		var ns := names.filter(func(n): return bool(pl[n].get("wide", false)) == wide)
		var cell := Vector2(960, 540) if wide else Vector2(476, 696)
		var cols := 2 if wide else 4
		var per := cols * (3 if wide else 2)
		var page := 0
		while page * per < ns.size():
			var part := ns.slice(page * per, page * per + per)
			root.size = Vector2i(int(cell.x) * cols, int(cell.y) * ceili(part.size() / float(cols)))
			var made := []
			for i in part.size():
				var v := PlaceView.new()
				root.add_child(v)
				v.position = Vector2(cell.x * (i % cols), cell.y * (i / cols))
				v.size = cell - Vector2(4, 4)
				v.show_place(pl[part[i]])
				if folk:
					v.show_people([People.layers(l, People.LIST.keys()[i % People.LIST.size()])], me)
				var t := Label.new()
				t.text = part[i]
				t.position = Vector2(6, 2)
				t.add_theme_color_override("font_outline_color", Color.BLACK)
				t.add_theme_constant_override("outline_size", 6)
				v.add_child(t)
				made.append(v)
			for k in 8:
				await process_frame
			var f := "%s/kit_%s%d.jpg" % [out, "wide_" if wide else "", page]
			root.get_texture().get_image().save_jpg(f, 0.9)
			print(f, " ", part)
			for v in made:
				v.queue_free()
			await process_frame
			page += 1
	quit()
