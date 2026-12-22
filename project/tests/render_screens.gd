extends SceneTree
## M1b.2c 2.10e: every stage 2 screen at one size and text scale, with a layout scan. Exits non-zero on any
## finding. A finding is:
##  - a Label or Button that reaches outside the screen (outside a scroll area);
##  - inside a ScrollContainer, one whose left or right edge is outside that container (content cut at the side;
##    content below the fold is fine, that is what scrolling is for);
##  - a one-line Label whose text is wider than its box;
##  - a map marker, place name, region name or "unexplored" name under the map legend.
## Screens: the place hub and its dialogs (missions, store, market, journal, bounties), every character tab, an
## event, the world map, the five creation pages and combat. Shots land in user:// as
## screen_<size>_t<text>_<name>.png. Run one combination (about a minute):
## SHOT_SIZE=1920x1080 TEXT=140 xvfb-run -a godot --rendering-driver opengl3 -s res://tests/render_screens.gd
var sub: SubViewport
var tag := ""
var bad := 0
var shots := 0

func _all(n: Node) -> Array:
	var out: Array = []
	for ch in n.get_children():
		out.append(ch)
		out.append_array(_all(ch))
	return out

func _finding(screen: String, why: String, what: String) -> void:
	bad += 1
	print("FAIL %s %s: %s | %s" % [tag, screen, why, what.left(70).replace("\n", "/")])

## Save a shot of the current screen and scan every visible text under `r`.
func _shot(n: String, r: Node) -> void:
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	sub.get_texture().get_image().save_png("user://screen_%s_%s.png" % [tag, n])
	shots += 1
	var view := Rect2(Vector2.ZERO, Vector2(sub.size))
	for d in _all(r):
		if not (d is Label or d is Button) or not (d as Control).is_visible_in_tree() or String(d.text).strip_edges() == "":
			continue
		var g: Rect2 = d.get_global_rect()
		var scroll: ScrollContainer = null
		var q: Node = d.get_parent()
		while q != null and q != sub:
			if q is ScrollContainer:
				scroll = q
				break
			q = q.get_parent()
		if scroll == null and not view.grow(2).encloses(g):
			_finding(n, "off screen %s" % str(g), String(d.text))
		if scroll != null:
			var s := scroll.get_global_rect().intersection(view)
			if g.position.x < s.position.x - 2.0 or g.end.x > s.end.x + 2.0:
				_finding(n, "cut at the side: %d..%d outside %d..%d" % [g.position.x, g.end.x, s.position.x, s.end.x], String(d.text))
		if d is Label and d.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var f: Font = d.get_theme_font("font")
			var w := 0.0
			for ln in String(d.text).split("\n"):
				w = maxf(w, f.get_string_size(ln, 0, -1, d.get_theme_font_size("font_size")).x)
			if w > g.size.x + 3.0:
				_finding(n, "text %d wider than its box %d" % [w, g.size.x], String(d.text))

func _scene(path: String) -> Control:
	var h: Control = load(path).instantiate()
	h.theme = UiTheme.get_theme()
	sub.add_child(h)
	for i in 5:
		await process_frame
	return h

func _drop(h: Node) -> void:
	h.queue_free()
	for i in 2:
		await process_frame

## A mid-life character with plenty on every screen (stones, contribution, a notice, materials, gear).
func _life(start: String, loc: String) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	# the disciple has the longest name the two boxes allow, so name lines are checked at their widest
	var cv := Cultivator.create("Shangguan Wanqingxiang" if start == "xuanji" else "Lin Mo", "male", start, Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(cv, 12, "shot_screens")
	l.c.layer = 9
	l.c.spirit_stones = 1640
	l.c.contribution = 220
	l.c.infamy = 45.0
	l.c.karma = -12.0
	l.c.materials = {"Spirit Wolf Pelt": 12, "Thunder Feather": 3}
	l.c.gear = {"robe_spirit": 2}
	l.c.attrs["body"] = 10.0   # below 15: damage taken goes up
	if loc != "":
		l.c.location = loc
	l.autosave()
	return l

func _initialize() -> void:
	var sz := OS.get_environment("SHOT_SIZE") if OS.get_environment("SHOT_SIZE") != "" else "1920x1080"
	var ts := OS.get_environment("TEXT") if OS.get_environment("TEXT") != "" else "120"
	tag = sz + "_t" + ts
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true   # no first-launch prompt; memory only
	GameSettings.text_scale = float(ts) / 100.0
	UiTheme.rebuild(self)
	sub = SubViewport.new()
	sub.size = Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1]))
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)

	# ---- a Xuanji disciple at the sect
	_life("xuanji", "")
	var h: Control = await _scene("res://scenes/residence.tscn")
	await _shot("hub", h)
	h._open_missions()
	await _shot("missions", h)
	h._open_store("sect")
	await _shot("store", h)
	h._open_journal()
	await _shot("journal", h)
	h._close_dialog()
	for t in CharacterPanel.TABS:
		h._open_character(t)
		await _shot("char_" + String(t).to_lower(), h)
	h.char_panel.visible = false
	h._play_event("xuanji_garden")
	await _shot("event", h)
	await _drop(h)

	# ---- a Wanderer in Wanbao City: the market, the Bounty Hall and the map
	_life("wanderer", "wanbao_city")
	h = await _scene("res://scenes/residence.tscn")
	await _shot("hub_wanbao", h)
	h._open_store("wanbao")
	await _shot("market", h)
	h._open_bounties()
	await _shot("bounties", h)
	await _drop(h)
	h = await _scene("res://scenes/world_map.tscn")
	await _shot("map", h)
	var legend: Rect2 = h.layer.legend_rect()
	for pair in h.layer.name_rects():
		if legend.intersects(pair[1]):
			_finding("map", "under the legend", String(pair[0]))
	await _drop(h)

	# ---- creation pages and combat
	h = await _scene("res://scenes/create.tscn")
	for i in h.STEPS.size():
		h._go(i)
		if h.page != i:
			_finding("create", "page did not open", str(i + 1))
		await _shot("create_%d" % (i + 1), h)
	await _drop(h)
	root.set_meta("combat_opts", _life("xuanji", "").fight_opts("spar"))   # the longest name on the combat HUD
	var fight: Node = load("res://scenes/combat.tscn").instantiate()   # its root is a plain Node
	sub.add_child(fight)
	for i in 8:
		await process_frame
	fight.world.set_physics_process(false)
	await _shot("combat", fight)
	await _drop(fight)

	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_screens.json"))
	print("INFO %s: %d screens, %d findings" % [tag, shots, bad])
	print("RESULT: ", "OK" if bad == 0 else "%d FAILED" % bad)
	quit(1 if bad > 0 else 0)
