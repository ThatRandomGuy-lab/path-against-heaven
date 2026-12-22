extends SceneTree
## DESIGN/25: your own look. Nothing adult before 18 on any path (creation, Random, Ink, saves, make), the
## coming-of-age page once and only from 18, the same person everywhere and after a save, old saves refused politely.
const FakeYouth := preload("res://tests/fake_youth.gd")
const ADULT_ONLY := ["waist", "hips", "bust"]
var fails := 0
var passes := 0
func check(ok: bool, m: String) -> void:
	if ok: passes += 1; print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

## "" when nothing about this look is adult at this age, neither in the data nor as drawn.
func young(p: Dictionary, age: float) -> String:
	for s in p.body:
		if not s in BodyShape.YOUTH_SLIDERS or absf(p.body[s]) > BodyShape.YOUTH_LIMIT + 0.0001:
			return "body %s %s" % [s, p.body[s]]
	if p.beard != "":
		return "beard"
	var f := PersonLook.figure(p, age, 100.0, Looks.ROBES.none)
	if f.rig.begins_with("f_adult") or f.body.keys().any(func(k): return not k in BodyShape.YOUTH_SLIDERS):
		return "figure %s" % str(f)
	for sect in [["", "none"], ["Qingxu Sect", "outer"]]:
		var ls := Looks.layers(p, age, 100.0, sect[0], sect[1])
		if ls.any(func(l): return "/face_" in l.tex and not "_youth" in l.tex):
			return "adult face"
		if not ls.is_empty() and not ls.any(func(l): return "/robe_" in l.tex):
			return "no clothes"
	return ""

func life(gender := "male", years := 16.0, slot := "test_look") -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var c := Cultivator.create("Test Person", gender, "willow_ferry", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	c.birth_day = c.day - years * Cultivation.DAYS_PER_YEAR
	return Life.start_new(c, 21, slot)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	Controls.ensure()
	GameSettings.load_once()
	root.add_child(load("res://addons/inkgd/ink_runtime.gd").new())
	await process_frame
	# both ways: without any youth face (PersonLook.no_youth hides painted ones) and with them
	for faces in [false, true]:
		PersonLook.no_youth = not faces
		if faces:
			FakeYouth.on()
		var w := "youth faces" if faces else "no youth faces"
		_rules(w, faces)
		await _creation(w, faces)
		await _ink(w)
		_saves(w)
		await _same_person(w, faces)
	_missing_youth()
	await _coming_of_age()
	_old_saves()
	FakeYouth.off()
	for s in ["test_look", "life1", "life2", "life3"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/%s.json" % s))
	print("%d passed" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

# ---------------------------------------------------------------- the rules under every path
func _rules(w: String, faces: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var bad := []
	var unpainted := 0
	var seen := {}
	for n in 1500:
		var g: String = ["male", "female"][n % 2]
		var age: float = [15.0, 16.0, 17.99][n % 3]
		var kinds := [PersonLook.make(rng, g, "", age), PersonLook.make_hero(rng, g, age)]
		for p in kinds:
			var y := young(p, age)
			if y != "": bad.append(y)
		var h: Dictionary = kinds[1]
		seen["%s%s%s%s" % [h.hair, h.face, h.body, h.robe.col]] = true
		unpainted += int(not PersonLook.find("hair", g, h.hair.id).painted or not PersonLook.find("face", g, h.face).painted or h.robe.id != "village" or h.mark != "" or h.jewel != "")
		if faces:
			unpainted += int(not PersonLook.youth_face(g, h.face))
		# an adult's data under a youth's age: what is drawn is still a youth
		var adult := PersonLook.make(rng, g)
		var f := PersonLook.figure(adult, age, 100.0, Looks.ROBES.none)
		if f.rig.begins_with("f_adult") or f.body.keys().any(func(k): return k in ADULT_ONLY) or PersonLook.beard(adult, age) != "" or PersonLook.portrait(adult, age, 100.0).any(func(l): return "/face_" in l.tex and not "_youth" in l.tex):
			bad.append("drawn adult")
		# and tidying it for a hero of that age takes the adult parts out of the data
		var t := young(PersonLook.tidy(adult, g, age), age)
		if t != "": bad.append("tidy: " + t)
	check(bad.is_empty(), "%s: 6,000 random youths, no adult slider, face, beard or figure (%s)" % [w, str(bad.slice(0, 3))])
	check(unpainted == 0 and seen.size() > 1400, "%s: Random uses painted parts only, plain clothes, and %d of 1,500 differ" % [w, seen.size()])
	for g in ["male", "female"]:
		var p := PersonLook.make_hero(rng, g, 16.0)
		var before := str(p)
		for s in ADULT_ONLY + ["stoop"]:
			check(not PersonLook.put(p, 17.99, s, 0.5) and str(p) == before, "%s %s: %s is refused at 17.99" % [w, g, s])
		check(PersonLook.put(p, 16.0, "muscle", 5.0) and is_equal_approx(p.body.muscle, BodyShape.YOUTH_LIMIT) and PersonLook.put(p, 16.0, "weight", -5) and is_equal_approx(p.body.weight, -BodyShape.YOUTH_LIMIT), "%s %s: a youth's sliders stop at %.1f" % [w, g, BodyShape.YOUTH_LIMIT])
		check(not PersonLook.put(p, 16.0, "beard", "moustache") and not PersonLook.put(p, 16.0, "beard", "nonsense") and PersonLook.put(p, 30.0, "beard", ""), "%s %s: no beard for a youth" % [w, g])
		check(PersonLook.put(p, 18.0, "waist", 0.5) and PersonLook.put(p, 18.0, "hips", -2.0) and p.body.hips == -1.0 and PersonLook.put(p, 18.0, "bust", 0.2) == (g == "female"), "%s %s: the last sliders open at exactly 18, bust for women only" % [w, g])
		check(PersonLook.read(p, 17.0, "waist") == 0.0 and PersonLook.read(p, 18.0, "waist") == 0.5, "%s %s: reading a closed slider gives 0" % [w, g])
		before = str(p)
		var unhair: Array = PersonLook.options("hair", g).filter(func(o): return not o.painted)
		var unface: Array = PersonLook.options("face", g).filter(func(o): return not o.painted)
		var no := [["hair", "nonsense"], ["hair", ""], ["hair", 3], ["face", "aged"], ["face", "calm_youth"], ["face", ""], ["robe", "disciple"], ["gender", "male"], ["own", "x"],
			["hair_colour", "red?"], ["hair_colour", "fff"], ["hair_colour", 5], ["skin", "0.5"], ["skin", NAN], ["skin", true], ["weight", "big"], ["", 1.0], ["adult", true]]
		if not unhair.is_empty(): no.append(["hair", unhair[0].id])
		if not unface.is_empty(): no.append(["face", unface[0].id])
		for v in no:
			check(not PersonLook.put(p, 30.0, v[0], v[1]) and str(p) == before, "%s %s: %s = %s is refused" % [w, g, v[0], v[1]])
		check(PersonLook.put(p, 16.0, "hair_colour", "#FFFFFF") and p.hair.col == "ffffff" and PersonLook.read(p, 16.0, "hair_colour") == "ffffff", "%s %s: a colour goes in and can be read" % [w, g])
		check(PersonLook.put(p, 16.0, "face", "calm") == faces, "%s %s: a youth gets a face only if its youth version is painted" % [w, g])

## A painted face whose youth version is missing: not offered before 18, another youth face stands in, their own at 18.
func _missing_youth() -> void:
	for g in ["male", "female"]:
		var without: Array = PersonLook.choices("face", g, 18.0).filter(func(o): return not PersonLook.youth_face(g, o.id))
		if without.is_empty():
			continue
		var id: String = without[0].id
		var p := PersonLook.make_hero(RandomNumberGenerator.new(), g, 16.0)
		p.face = id
		check(not PersonLook.choices("face", g, 16.0).any(func(o): return o.id == id) and not PersonLook.put(p, 16.0, "face", id), "%s: the face '%s' has no youth version, so creation does not offer it" % [g, id])
		check(young(p, 16.0) == "" and PersonLook.portrait(p, 16.0, 100.0).any(func(l): return l.tex.ends_with("_youth.png")) and PersonLook.portrait(p, 18.0, 100.0).any(func(l): return l.tex.ends_with("face_%s.png" % id)), "%s: whoever has it borrows a youth face, and shows their own at 18" % g)

# ---------------------------------------------------------------- creation
func _creation(w: String, faces: bool) -> void:
	var cr: Control = load("res://scenes/create.tscn").instantiate()
	root.add_child(cr)
	await process_frame
	cr.look_rng.seed = 8
	var words := []
	for g in ["female", "male"]:
		var was := str(cr.look)
		cr._set_gender(g)
		check(cr.look.gender == g and str(cr.look) != was, "%s: a new gender rolls a new look (%s)" % [w, g])
		var same := str(cr.look)
		cr._set_gender(g)
		check(str(cr.look) == same, "%s: the same gender again keeps it" % w)
		cr._go(cr.LOOK)
		await process_frame
		var lp: LookPage = cr.look_page
		var bad := []
		for tab in LookPage.GROUPS:
			lp.show_group(tab)
			for b in lp.find_children("*", "Label", true, false) + lp.find_children("*", "Button", true, false):
				if not b.is_queued_for_deletion():
					words.append(String(b.text) + " " + String(b.tooltip_text))
			for t in lp._thumbs:
				(t[0] as Button).pressed.emit()
				if PersonLook.read(cr.look, 16.0, t[2]) != t[3] or not PersonLook.find(t[2], g, t[3]).painted:
					bad.append(t[3])
			for sw in lp._swatches:
				(sw[0] as Button).pressed.emit()
				if PersonLook.read(cr.look, 16.0, sw[1]) != sw[2]:
					bad.append(sw[2])
			for s in lp._sliders:
				for v in [lp._sliders[s].min_value, lp._sliders[s].max_value]:
					lp._sliders[s].value = v
					if not is_equal_approx(PersonLook.read(cr.look, 16.0, s), v):
						bad.append("%s %s" % [s, v])
			if tab == "Body":
				check(lp._sliders.keys() == ["height", "shoulders", "weight", "muscle"] and lp._sliders.values().all(func(s): return is_equal_approx(s.max_value, BodyShape.YOUTH_LIMIT)), "%s %s: four sliders, a youth's limits" % [w, g])
				for b in LookPage.PRESETS:
					lp.preset(b)
					bad.append_array([young(cr.look, 16.0)].filter(func(x): return x != ""))
			if tab == "Hair":
				check(lp._thumbs.size() == PersonLook.choices("hair", g, 16.0).size() and lp._thumbs.size() >= 3, "%s %s: every painted hairstyle is offered (%d)" % [w, g, lp._thumbs.size()])
			if tab == "Face":
				check((lp._thumbs.size() >= 2) == faces, "%s %s: youth faces are offered once painted (%d)" % [w, g, lp._thumbs.size()])
		check(bad.is_empty(), "%s %s: every picture, colour and slider sets the look (%s)" % [w, g, str(bad)])
		for n in 200:
			lp.randomise()
			var y := young(cr.look, 16.0)
			if y != "": bad.append(y)
		check(bad.is_empty(), "%s %s: 200 presses of Random stay a youth (%s)" % [w, g, str(bad.slice(0, 2))])
		for g2 in LookPage.GROUPS:   # each lock keeps its own group and nothing else
			for k in lp.locks: lp.locks[k].button_pressed = k == g2
			var kept := str(LookPage.GROUPS[g2].map(func(k): return cr.look[k]))
			var rest := str(cr.look)
			for n in 5: lp.randomise()
			check(str(LookPage.GROUPS[g2].map(func(k): return cr.look[k])) == kept and str(cr.look) != rest, "%s %s: the lock keeps %s" % [w, g, g2])
		for k in lp.locks: lp.locks[k].button_pressed = false
		# the navigation keeps the look, and the new life gets it
		var mine := str(cr.look)
		for p in [5, 0, 3, 1, 4, 2, 0]:
			cr._go(p)
		var c: Cultivator = cr._make_cultivator()
		check(str(cr.look) == mine and str(c.look) == mine and c.age_years() < 18.0 and young(c.look, c.age_years()) == "", "%s %s: the pages keep the look and the new life has it" % [w, g])
		cr.look.hair.col = "123456"
		check(c.look.hair.col != "123456", "the life has its own copy")
	for pv in cr.pages:
		for b in pv.find_children("*", "Label", true, false) + pv.find_children("*", "Button", true, false):
			words.append(String(b.text) + " " + String(b.tooltip_text))
	var said := []
	for t: String in words:
		for x in ["adult", "years old", "eighteen", "come of age", "waist", "hips", "bust", "beard", "grown"]:
			if t.to_lower().contains(x):
				said.append(t)
	check(words.size() > 100 and said.is_empty(), "%s: creation never mentions the adult body (%s)" % [w, str(said.slice(0, 3))])
	cr.free()
	await process_frame

# ---------------------------------------------------------------- events
func _ink(w: String) -> void:
	var p := EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame
	for g in ["male", "female"]:
		var l := life(g)
		p.life = l
		p._parse_story()
		var hair: String = PersonLook.choices("hair", g, 16.0)[-1].id
		check(p._x_look_set("hair_colour", "ffffff") and l.c.look.hair.col == "ffffff" and p._x_look("hair_colour") == "ffffff" and p._x_look_set("hair", hair) and p._x_look("hair") == hair, "%s: an event turns the hair white and can read it" % w)
		var refused := true
		for v in [["waist", 0.5], ["hips", 0.5], ["bust", 0.5], ["beard", "moustache"], ["face", "aged"], ["hair", "nonsense"], ["nose", "x"]]:
			refused = refused and not p._x_look_set(v[0], v[1])
		check(refused and young(l.c.look, 16.0) == "", "%s: before 18 an event cannot open the adult parts, nor use unknown ones" % w)
		l.c.birth_day -= 3.0 * Cultivation.DAYS_PER_YEAR
		check(p._x_look_set("hips", 0.5) and p._x_look("hips") == 0.5 and p._x_look_set("bust", 0.5) == (g == "female"), "%s: from 18 it can" % w)
		check(Director.cond_ok(l, "look(\"hair_colour\") == \"ffffff\" and look(\"hips\") > 0.4") and not Director.cond_ok(l, "look(\"hair_colour\") == \"000000\""), "%s: an event's condition can ask for the look" % w)
	p.queue_free()
	await process_frame

# ---------------------------------------------------------------- saves
func _saves(w: String) -> void:
	for g in ["male", "female"]:
		var l := life(g)
		l.c.set_look("weight", 0.333)
		l.autosave()
		var back := Life.load_life("test_look")
		check(str(back.c.look) == str(l.c.look) and str(Looks.hero(back.c)) == str(Looks.hero(l.c)), "%s %s: the look comes back unchanged from a save" % [w, g])
		back.autosave()
		check(str(Life.load_life("test_look").c.look) == str(l.c.look), "%s %s: and again" % [w, g])
		# edited data: whatever is in the file, a youth stays a youth
		var good: Dictionary = l.to_dict()
		var bad := []
		var edits := [null, 5, "x", [], {}, {"body": 7, "hair": "wild", "eyes": null, "face": 3, "robe": []},
			{"gender": "female", "body": {"waist": 1.0, "hips": 1, "bust": 1.0, "stoop": 1.0, "muscle": 9.0, "height": "tall"}, "face": "aged", "beard": "moustache", "hair": {"id": "nonsense", "col": "zz"}, "skin": -4.0, "own": ["x"]},
			PersonLook.make(RandomNumberGenerator.new(), "female"), PersonLook.make(RandomNumberGenerator.new(), "male")]
		for e in edits:
			var d: Dictionary = good.duplicate(true)
			d.cultivator.look = e
			var c := Life.from_dict(JSON.parse_string(JSON.stringify(d)), "test_look").c
			var y := young(c.look, c.age_years())
			if y != "" or c.look.gender != g or not c.look.has("robe") or Looks.hero(c).rig == "f_adult":
				bad.append([y, e])
		var gone: Dictionary = good.duplicate(true)
		gone.cultivator.erase("look")
		var a := Life.from_dict(gone, "test_look").c
		var b := Life.from_dict(gone, "test_look").c
		check(bad.is_empty() and str(a.look) == str(b.look) and not a.look.is_empty(), "%s %s: %d damaged or edited looks load as a plain youth, without a crash (%s)" % [w, g, edits.size() + 1, str(bad)])

# ---------------------------------------------------------------- the same person everywhere
func _tex(pic: PersonPortrait) -> String:
	return "|".join(pic.get_children().map(func(r):
		var t: Texture2D = r.texture
		return (t.atlas if t is AtlasTexture else t).resource_path + (str(r.material.get_shader_parameter("col")) if r.material.get_shader_parameter("mode") != null else "")))

func _same_person(w: String, faces: bool) -> void:
	for g in ["male", "female"]:
		var cr: Control = load("res://scenes/create.tscn").instantiate()
		root.add_child(cr)
		await process_frame
		cr._set_gender(g)
		cr._set_home("willow_ferry")
		var made: Cultivator = cr._make_cultivator()
		var on_look_page := _tex(cr.look_page.portrait)
		check(on_look_page.contains("youth"), "%s %s: the look page shows a youth" % [w, g])
		check(cr.pages[0].find_children("*", "PersonPortrait", true, false).is_empty(), "%s %s: no face on the name page yet (DESIGN/27)" % [w, g])
		check(cr.pages[0].find_children("*", "TextureRect", true, false).any(func(t): return t.texture != null and t.is_visible_in_tree()), "%s %s: a landscape stands there instead" % [w, g])
		cr.free()
		await process_frame
		var l := Life.start_new(made, 4, "test_look")
		for years in [16.0, 18.5]:
			made.birth_day = made.day - years * Cultivation.DAYS_PER_YEAR
			made.flags["came_of_age"] = true
			for sect in [["", "none"], ["Qingxu Sect", "outer"]]:
				made.sect = sect[0]
				made.rank = sect[1]
				l.autosave()
				var saved := Life.load_life("test_look")   # the hub shows the life as it comes back from its save
				var h: Control = load("res://scenes/residence.tscn").instantiate()
				root.add_child(h)
				await process_frame
				h._refresh()
				h._open_character()
				h._play_event("herb_guardian")
				var all := [_tex(h.portrait), _tex(h.town_face), _tex(h.char_panel.portrait), _tex(h.events.you)]
				var hs: Dictionary = saved.hero_stats().look
				if years < 18.0 and sect[0] == "":
					check(all[0] == on_look_page, "%s %s: the page shows the person made in creation" % [w, g])
				check(all.all(func(x): return x == all[0] and x != ""), "%s %s, %.1f, %s: page, town, character screen and event show one person" % [w, g, years, sect[1]])
				check(all[0].contains("youth") == (years < 18.0), "%s %s, %.1f: %s face" % [w, g, years, "a youth's" if years < 18.0 else "an adult"])
				if faces or years >= 18.0:
					check((hs.layers as Array).size() >= 4 and (hs.layers as Array).all(func(x): return all[0].contains(x.tex)) and all[0].contains("robe_disciple") == (sect[0] != ""), "%s %s, %.1f, %s: the fight shows the same layers, in the right robe" % [w, g, years, sect[1]])
				var fight := CombatWorld.new()
				var a := Actor.new()
				root.add_child(a)
				a.setup(fight, hs.rig, 0.17, 0, hs.body)
				a.set_look(hs)
				var plain := Actor.new()
				root.add_child(plain)
				plain.setup(fight, hs.rig, 0.17, 0)
				check(hs.rig == Looks.rig(g, years) + ("" if sect[0] != "" else "_village") and hs.hair == Color.html(made.look.hair.col) and str(hs.body) == str(PersonLook.figure(made.look, years, made.lifespan(), []).body) and hs.style == made.look.hair.id and not a.rig._shape.is_empty(), "%s %s, %.1f: the fighter has the figure, body and hair" % [w, g, years])
				check(is_equal_approx(a.body_h, plain.body_h) and a.radius == plain.radius, "%s %s, %.1f: the body never changes where a fighter is hit" % [w, g, years])
				a.free()
				plain.free()
				fight.free()
				h.free()
				await process_frame
		made.sect = ""
		made.rank = "none"

# ---------------------------------------------------------------- the coming-of-age page
func _hub(l: Life) -> Control:
	Life.current = l
	var h: Control = load("res://scenes/residence.tscn").instantiate()
	root.add_child(h)
	for i in 4:
		await process_frame
	return h

func _coming_of_age() -> void:
	for g in ["male", "female"]:
		var l := life(g, 17.99)
		var face: String = l.c.look.face
		l.c.set_look("muscle", 0.4)
		check(not l.coming_of_age(), g + ": not at 17.99")
		var h := await _hub(l)
		h.age_page.open(l)   # not even when asked to
		check(not h.age_page.visible, g + ": no page before 18")
		l.c.birth_day = l.c.day - 18.0 * Cultivation.DAYS_PER_YEAR
		l.c.location = "qinghe_city"
		h._refresh()
		for i in 3: await process_frame
		check(not h.age_page.visible and not l.c.flags.has("came_of_age"), g + ": away from home it waits")
		l.c.location = "willow_ferry"
		h.lapse_on = true
		h._quiet_event()
		check(not h.age_page.visible and h.lapse_on, g + ": in seclusion it waits")
		h.lapse_on = false
		h._refresh()
		for i in 3: await process_frame
		check(h.age_page.visible and h.age_page.rows.get_children().map(func(r): return String(r.name)) == (["waist", "hips", "bust"] if g == "female" else ["waist", "hips"]), g + ": at home, at 18, the page opens with the last sliders")
		check(_tex(h.age_page.portrait).contains("face_" + face) and _tex(h.age_page.portrait).contains("robe_") and h.age_page.done.disabled, g + ": your own adult face, clothed")
		var before := str(l.c.look)
		(h.age_page.rows.get_child(0).get_node("slider") as HSlider).value = 0.6
		check(is_equal_approx(l.c.look.body.waist, 0.6) and not h.age_page.done.disabled, g + ": the slider works")
		h.age_page.keep.pressed.emit()
		check(str(l.c.look) == before and not h.age_page.visible and l.c.flags.came_of_age, g + ": Keep as it is takes it back and closes")
		h._refresh()
		for i in 3: await process_frame
		check(not h.age_page.visible, g + ": it does not come again")
		h.free()
		var back := Life.load_life("test_look")
		check(back.c.flags.get("came_of_age", false) and not back.coming_of_age(), g + ": nor after a save")
		# "Done" keeps the new body, the first four sliders stay
		l.c.flags.erase("came_of_age")
		h = await _hub(l)
		(h.age_page.rows.get_child(1).get_node("slider") as HSlider).value = -0.5
		h.age_page.done.pressed.emit()
		back = Life.load_life("test_look")
		check(is_equal_approx(back.c.look.body.hips, -0.5) and is_equal_approx(back.c.look.body.muscle, 0.4) and not h.age_page.visible, g + ": Done keeps it, also in the save")
		h.free()
		# decades in seclusion: the page comes late, and only once
		var l2 := life(g, 60.0)
		h = await _hub(l2)
		check(h.age_page.visible, g + ": it waits as long as it must")
		h.free()
		l2.c.caves["willow_ferry"] = {"qi": 2.0, "kind": "rent", "until": l2.c.day + 90.0, "own_qi": 1.0}
		l2.c.caves["qinghe_city"] = {"qi": 2.0, "kind": "rent", "until": l2.c.day + 90.0}
		var here := l2.coming_of_age()
		l2.c.location = "qinghe_city"
		check(here and not l2.coming_of_age(), g + ": a Quiet Room rented at home is home, one elsewhere is not")
		l2.c.alive = false
		check(not l2.coming_of_age(), g + ": the dead do not come of age")

# ---------------------------------------------------------------- lives from an older version
func _old_saves() -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.DIR)
	var l := life("male", 16.0, "life1")
	var v6 := {"version": 6, "life": l.to_dict(), "characters": []}
	v6.life.cultivator.erase("look")
	var files := {"life1": v6, "life2": {"version": 5, "life": {"cultivator": {"name": "Older"}}, "characters": []}, "life3": {"version": 4, "life": {"cultivator": {}, "rng_state": "1"}}}
	for s in files:
		var f := FileAccess.open(SaveSystem.DIR + s + ".json", FileAccess.WRITE)
		f.store_string(JSON.stringify(files[s]))
		f.close()
	var text := FileAccess.get_file_as_string(SaveSystem.DIR + "life1.json")
	Life.current = null
	var lives := Life.list_lives()
	check(lives.size() == 3 and lives.all(func(x): return x.incompatible), "older lives are listed as incompatible")
	check(Life.load_life("life1") == null and Life.current == null, "and do not load")
	var boot: Control = load("res://scenes/boot.tscn").instantiate()
	root.add_child(boot)
	var btns := boot.find_children("*", "Button", true, false).filter(func(b): return b.text == "Continue")
	check(btns.size() == 1 and btns[0].disabled and boot.find_children("*", "Label", true, false).any(func(x): return x.text.contains("from an older version") and x.text.contains("not deleted") and x.text.contains("Test Person")), "the title screen says so, and Continue is off")
	boot._continue()
	boot.free()
	var cr: Control = load("res://scenes/create.tscn").instantiate()
	root.add_child(cr)
	check(cr.slot_btns.life1.text.contains("from an older version") and cr.slot == "life1", "creation names them in the slots")
	SaveSystem.set_aside("life1")
	Life.start_new(cr._make_cultivator(), 1, "life1")
	check(FileAccess.get_file_as_string(SaveSystem.DIR + "life1_old1.json") == text and Life.load_life("life1") != null, "a new life in that slot sets the old file aside, untouched")
	check(Life.list_lives().filter(func(x): return not x.incompatible).size() == 1, "the new life can be continued")
	cr.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveSystem.DIR + "life1_old1.json"))
	Life.current = null
