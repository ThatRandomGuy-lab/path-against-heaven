extends SceneTree
## L1.3: body shapes side by side. ROWS picks the sheet: "presets", "moves", "sliders", "hair" or "people". OUT = png path.
const S := 0.27
func _initialize() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1920, 1080)
	var bg := ColorRect.new(); bg.color = Color(0.86, 0.82, 0.72); bg.size = Vector2(1920, 1080); root.add_child(bg)
	var mode := OS.get_environment("ROWS")
	var robe: Array = Looks.robe("Qingxu Sect", "outer")
	if mode == "people":
		var rng := RandomNumberGenerator.new(); rng.seed = int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 7
		var keys := ["Qingxu Sect", "Xuanji Sect", "Xuesha Sect"]
		for i in 27:
			var age: float = [16.0, 22.0, 35.0, 50.0, 62.0, 76.0][rng.randi_range(0, 5)]
			var p := PersonLook.make(rng, ["male", "female"][rng.randi_range(0, 1)])
			var col: Array = Looks.robe(keys[i / 9], ["servant", "outer", "inner"][rng.randi_range(0, 2)])
			var f := PersonLook.figure(p, age, 80.0, col)
			_one(f.rig, f.body, col, Vector2(110 + (i % 9) * 212, 335 + (i / 9) * 350), "idle", 0.6 + i * 0.1, "%d" % age, f.hair)
	elif mode == "hair":   # every hairstyle, in the uniform and in village clothes, standing and moving
		var mv2 := [["idle", 0.6], ["run", 0.25], ["atk_sword_0", 0.1], ["hurt_heavy", 0.1]]
		var row2 := 0
		for g in ["m_c1", "f_adult", "f_youth"]:
			var styles: Array = [""] + (JSON.parse_string(FileAccess.get_file_as_string("res://art/rigs/%s/rig.json" % g)).hair as Dictionary).keys()
			for i in 12:
				var village := i % 2 == 1
				var at := Vector2(80 + i * 160, 335 + row2 * 350)
				var m2: Array = mv2[(i / 2 + i) % 4]
				_one(g + ("_village" if village else ""), {}, [0.09, 0.3, 1.25] if village else robe, at, m2[0], m2[1], styles[i / 2], [Color(0.2, 0.19, 0.25), Color(0.4, 0.26, 0.16), Color(0.55, 0.16, 0.12)][i % 3], styles[i / 2])
			row2 += 1
	elif mode == "moves":
		var mv := [["idle", 0.6], ["run", 0.1], ["run", 0.4], ["atk_sword_0", 0.1], ["atk_spear_1", 0.12], ["atk_palm_0", 0.1], ["tech_divine", 0.6], ["hurt_heavy", 0.1]]
		var who := [["m_c1", BodyShape.PRESETS.strong], ["m_c1", BodyShape.PRESETS.heavy], ["f_adult", BodyShape.aged({}, 1.0)]]
		for r in who.size():
			for i in mv.size():
				_one(who[r][0], who[r][1], robe, Vector2(130 + i * 235, 335 + r * 350), mv[i][0], mv[i][1], "")
	else:
		var rows := []
		for g in [["m_c1", "male", 30.0], ["f_adult", "female", 30.0], ["f_youth", "female", 16.0]]:
			var row := []
			if mode == "presets":
				for p in BodyShape.PRESETS:
					row.append([p, BodyShape.clean(BodyShape.PRESETS[p], g[1], g[2])])
				row.append(["old, near the end", BodyShape.aged({}, 1.0) if g[2] >= 18.0 else {}])
				row.append(["heavy + strong", BodyShape.clean({"weight": 1.0, "muscle": 1.0, "shoulders": 1.0, "height": 1.0}, g[1], g[2])])
			else:
				for s in BodyShape.sliders(g[1], g[2]):
					for v in [-1.0, 1.0]:
						row.append(["%s %+d" % [s, v], BodyShape.clean({s: v}, g[1], g[2])])
			rows.append([g[0], row])
		for r in rows.size():
			var n: int = rows[r][1].size()
			for i in n:
				_one(rows[r][0], rows[r][1][i][1], robe, Vector2(1920.0 / n * (i + 0.5), 335 + r * 350), "idle", 0.6, rows[r][1][i][0])
	for f in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("OUT"))
	quit()

func _one(rig_name: String, body: Dictionary, robe: Array, at: Vector2, mv: String, t: float, txt: String, hair := Color(0, 0, 0, 0), style := "") -> void:
	var h := Node2D.new(); h.position = at; root.add_child(h)
	var r := CutoutRig.new(); h.add_child(r)
	r.load_rig(rig_name, S, body, style)
	r.apply_look({"robe": robe, "hair": hair if hair.a > 0.0 else Looks.HAIR if not body.has("stoop") else Color(0.7, 0.7, 0.72)})
	if mv.begins_with("atk_s"):
		r.set_weapon("combo_sword_fire" if mv.contains("sword") else "combo_spear_fire", mv.get_slice("_", 1))
	for k in 12:
		r.animate({"move": mv, "t": t, "prog": 0.7, "no_blend": true, "stance": ""}, 0.05)
	var l := Label.new(); l.text = txt; l.position = at + Vector2(-80, 4); l.add_theme_color_override("font_color", Color(0.2, 0.1, 0.05)); root.add_child(l)
