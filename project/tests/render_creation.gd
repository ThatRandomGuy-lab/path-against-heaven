extends SceneTree
## M1b.2c 1.7 (DESIGN/15 §2.4): the six creation pages at SHOT_SIZE (default 1920x1080; also run 2520x1080),
## at text size Small, Normal and Large. For every page, in Fate and in Choice, it checks that:
##   - the page and the "Your life" sidebar fit their parchment without scrolling and without anything clipped
##     at the sides (the 1.6 save-slot dropdown pushed its panel to 748 px; Executor review 9);
##   - Back and Next (or Begin on page 6) are visible, below the parchment, and do not overlap it;
##   - the step bar, title and reason line do not overlap the parchment.
## Shots land in user:// (%APPDATA%\Godot\app_userdata\Path Against Heaven\) as
##   shot_<SHOT_TAG>_<SHOT_SIZE>_t<text%>_<page>.png
## Run: SHOT_TAG=create SHOT_SIZE=1920x1080 godot --rendering-driver opengl3 -s res://tests/render_creation.gd

var fails := 0
var tag := "create"
var sz := "1920x1080"
var sub: SubViewport

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _all(n: Node) -> Array:
	var out: Array = []
	for ch in n.get_children():
		out.append(ch)
		# A PlaceView clips its oversized artwork. Check the viewport itself for layout overflow.
		if not ch is PlaceView:
			out.append_array(_all(ch))
	return out

func _shot(n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = sub.get_texture().get_image()
	var file := "shot_%s_%s_%s.png" % [tag, sz, n]
	img.save_png("user://" + file)
	print("shot ", ProjectSettings.globalize_path("user://" + file), " ", img.get_size())

## "" when every visible control under `box` lies inside its rect horizontally and the scroll needs no bar.
func _fits(sc: ScrollContainer) -> String:
	if not sc.is_visible_in_tree():
		return ""
	var r: Rect2 = sc.get_global_rect()
	var content: Control = sc.get_child(0)
	var need := content.get_combined_minimum_size().y
	if need > r.size.y + 0.5:
		return "content %.0f px tall in a %.0f px area" % [need, r.size.y]
	for d in _all(content):
		if d is Control and (d as Control).is_visible_in_tree():
			var dr: Rect2 = (d as Control).get_global_rect()
			if dr.size.x > 0.5 and dr.size.y > 0.5 and (dr.position.x < r.position.x - 1.0 or dr.end.x > r.end.x + 1.0):
				return "%s '%s' %s sticks out of %s" % [d.get_class(), String(d.get("text")) if d.get("text") != null else "", str(dr), str(r)]
	return ""

func _overlaps(cr: Control) -> String:
	var panel: Rect2 = cr.page_scroll.get_parent().get_parent().get_global_rect()
	var out := ""
	for b in [cr.back_btn, cr.next_btn, cr.begin_btn]:
		if (b as Control).visible and (b as Control).get_global_rect().intersects(panel):
			out += "%s overlaps the parchment; " % (b as Button).text
	if (cr.step_btns[0] as Control).get_parent().get_global_rect().intersects(panel):
		out += "step bar overlaps the parchment; "
	if cr.status.get_global_rect().intersects(panel):
		out += "reason line overlaps the parchment; "
	var view := Rect2(Vector2.ZERO, Vector2(sub.size))
	for b in [cr.back_btn, cr.next_btn, cr.begin_btn]:
		if (b as Control).visible and not view.encloses((b as Control).get_global_rect()):
			out += "%s is off screen; " % (b as Button).text
	return out

func _page(cr: Control, p: int) -> void:
	cr._go(p)
	for i in 3:
		await process_frame

func _make(scale: float) -> Control:
	GameSettings.text_scale = scale
	UiTheme.rebuild(self)
	var cr: Control = load("res://scenes/create.tscn").instantiate()
	cr.theme = UiTheme.get_theme()
	sub.add_child(cr)
	return cr

func _initialize() -> void:
	var t := OS.get_environment("SHOT_TAG")
	if t != "": tag = t
	var s := OS.get_environment("SHOT_SIZE")
	if s != "": sz = s
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true   # memory only
	var keep_scale := GameSettings.text_scale
	sub = SubViewport.new()
	sub.size = Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1]))
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)
	for scale in [1.4, 1.68, 1.9]:
		var pct := int(round(scale * 100))
		var cr := _make(scale)
		for i in 4:
			await process_frame
		var shoot: bool = pct == 168 or pct == 190
		for mode in ["fate", "choice"]:
			cr.root_mode = mode
			if mode == "choice":
				# a full Choice build: Heavenly metal + minor talents (12 points), then a cheaper one with placed points
				cr.chosen = {"metal": true, "water": true}
				cr.choice_talent = {"physique": "war_body", "bone": "jade_marrow", "eye": ""}
				cr.placement = {"body": 2, "fortune": 2}
			for p in 6:
				if mode == "choice" and p < cr.ROOT:
					continue
				await _page(cr, p)
				var bad: String = _fits(cr.page_scroll)
				check(bad == "", "%s %d%% %s page %d fits%s" % [sz, pct, mode, p + 1, "" if bad == "" else " — " + bad])
				var bad_side: String = _fits(cr.sidebar)
				check(bad_side == "", "%s %d%% %s page %d sidebar fits%s" % [sz, pct, mode, p + 1, "" if bad_side == "" else " — " + bad_side])
				var ov: String = _overlaps(cr)
				check(ov == "", "%s %d%% %s page %d: buttons, step bar and reason line clear of the parchment%s" % [sz, pct, mode, p + 1, "" if ov == "" else " — " + ov])
				check(cr.back_btn.visible and (cr.next_btn.visible != cr.begin_btn.visible) and (cr.begin_btn.visible == (p == cr.FINAL)), "%s %d%% %s page %d: Back plus Next (Begin on page 6) visible" % [sz, pct, mode, p + 1])
				if shoot and (pct == 168 or p >= 1):
					if p == cr.ROOT or p == cr.TALENTS:   # let the stone and the tablets finish their ceremony
						for i in 150:
							await process_frame
					await _shot("t%d_%s_p%d" % [pct, mode, p + 1])
		cr.queue_free()
		for i in 2:
			await process_frame
	GameSettings.text_scale = keep_scale
	UiTheme.rebuild(self)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
