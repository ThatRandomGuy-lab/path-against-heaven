extends SceneTree
## M1b.2c 2.10e, extended in M1b.3: every screen at Small, Normal and Large text, at 1920×1080 and 2520×1080,
## with a layout scan. Exits non-zero on any finding. A finding is:
##  - a Label or Button that reaches outside the screen or outside its parchment panel (outside a scroll area);
##  - inside a ScrollContainer, one whose left or right edge is outside that container (content cut at the side);
##  - a one-line Label or Button whose text is wider than its box;
##  - two top-level parchment panels that overlap;
##  - a map marker, place name, region name or "unexplored" name under the map legend.
## "SCROLL" lines (not findings) name the screens whose content needs a vertical scroll.
## Shots land in user:// as screen_<size>_t<text>_<name>.png. All six combinations run by default; one of them:
## SHOT_SIZE=1920x1080 TEXT=168 xvfb-run -a godot --rendering-driver opengl3 --fixed-fps 20 -s res://tests/render_screens.gd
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
func _shot(n: String, r: Node, frames := 5) -> void:
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	sub.get_texture().get_image().save_png("user://screen_%s_%s.png" % [tag, n])
	shots += 1
	var view := Rect2(Vector2.ZERO, Vector2(sub.size))
	var scrolls := {}
	for d in _all(r):
		if d is ScrollContainer and (d as Control).is_visible_in_tree():
			var bar: VScrollBar = d.get_v_scroll_bar()
			if bar.max_value > bar.page + 1.0:
				scrolls[d] = bar.max_value - bar.page
		if not (d is Label or d is Button) or not (d as Control).is_visible_in_tree() or String(d.text).strip_edges() == "":
			continue
		var g: Rect2 = d.get_global_rect()
		var scroll: ScrollContainer = null
		var panel: PanelContainer = null
		var q: Node = d.get_parent()
		while q != null and q != sub:
			if q is ScrollContainer and scroll == null:
				scroll = q
			if q is PanelContainer and panel == null and scroll == null:
				panel = q
			q = q.get_parent()
		if scroll == null and not view.grow(2).encloses(g):
			_finding(n, "off screen %s" % str(g), String(d.text))
		if scroll == null and panel != null and not panel.get_global_rect().grow(2).encloses(g):
			_finding(n, "outside its panel %s vs %s" % [str(g), str(panel.get_global_rect())], String(d.text))
		if scroll != null:
			var sr := scroll.get_global_rect().intersection(view)
			if g.position.x < sr.position.x - 2.0 or g.end.x > sr.end.x + 2.0:
				_finding(n, "cut at the side: %d..%d outside %d..%d" % [g.position.x, g.end.x, sr.position.x, sr.end.x], String(d.text))
		var one_line: bool = (d is Label and d.autowrap_mode == TextServer.AUTOWRAP_OFF) or (d is Button and not d is OptionButton and not d is CheckBox and d.autowrap_mode == TextServer.AUTOWRAP_OFF)
		if one_line:
			var f: Font = d.get_theme_font("font")
			var w := 0.0
			for ln in String(d.text).split("\n"):
				w = maxf(w, f.get_string_size(ln, 0, -1, d.get_theme_font_size("font_size")).x)
			w *= d.get_global_transform().get_scale().x   # the writing on a building's sign is scaled with it
			if w > g.size.x + 3.0:
				_finding(n, "text %d wider than its box %d" % [w, g.size.x], String(d.text))
	for sc in scrolls:
		print("SCROLL %s %s: %d px below the fold" % [tag, n, int(scrolls[sc])])
	# top-level panels: inside the screen and apart from each other
	var panels: Array = r.get_children().filter(func(x): return x is PanelContainer and x.is_visible_in_tree())
	for i in panels.size():
		var a: Rect2 = panels[i].get_global_rect()
		if not view.grow(2).encloses(a):
			_finding(n, "panel off screen %s" % str(a), "panel")
		for j in range(i + 1, panels.size()):
			var b: Rect2 = panels[j].get_global_rect()
			if a.grow(-2).intersects(b.grow(-2)) and not _is_dialog(panels[i]) and not _is_dialog(panels[j]):
				_finding(n, "panels overlap %s %s" % [str(a), str(b)], "panels")

## A dialog lies over the screen's panels on purpose (it is added after the dimmed layer).
func _is_dialog(p: Node) -> bool:
	var i := p.get_index()
	return i > 0 and p.get_parent().get_child(i - 1) is ColorRect

func _scene(path: String) -> Control:
	var h: Control = load(path).instantiate()
	h.theme = UiTheme.get_theme()
	sub.add_child(h)
	for i in 5:
		await process_frame
	if "events" in h and h.events is EventPanel:
		h.events.paged = false   # the whole text at once: the fullest screen
	PersonPortrait.still = true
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
	var sizes := [OS.get_environment("SHOT_SIZE")] if OS.get_environment("SHOT_SIZE") != "" else ["1920x1080", "2520x1080"]
	var texts := [OS.get_environment("TEXT")] if OS.get_environment("TEXT") != "" else ["140", "168", "190"]
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true   # no first-launch prompt; memory only
	sub = SubViewport.new()
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sub)
	for sz in sizes:
		for ts in texts:
			tag = "%s_t%s" % [sz, ts]
			GameSettings.text_scale = float(ts) / 100.0
			UiTheme.rebuild(self)
			sub.size = Vector2i(int(String(sz).split("x")[0]), int(String(sz).split("x")[1]))
			await _all_screens()
			print("INFO %s: %d screens so far, %d findings so far" % [tag, shots, bad])
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_screens.json"))
	print("RESULT: ", "OK" if bad == 0 else "%d FAILED" % bad)
	quit(1 if bad > 0 else 0)

## OS env ONLY=hub,create limits the run to screens whose group starts with one of these (for quick looks).
func _want(group: String) -> bool:
	var only := OS.get_environment("ONLY")
	return only == "" or group in only.split(",")

func _all_screens() -> void:
	if _want("title"):
		await _title_screens()
	if _want("hub"):
		await _hub_screens()
	if _want("town"):
		await _town_screens()
	if _want("city"):
		await _city_screens()
	if _want("places"):
		await _place_screens()
	if _want("char"):
		await _char_screens()
	if _want("hub"):
		await _homeless_screens()
	if _want("people"):
		await _people_screens()
	if _want("event"):
		await _event_screens()
	if _want("map"):
		await _map_screens()
	if _want("age"):
		await _age_screens()
	if _want("create"):
		await _create_screens()
	if _want("combat"):
		await _combat_screens()

func _title_screens() -> void:
	var h: Control = await _scene("res://scenes/boot.tscn")
	await _shot("title", h)
	for d in _all(h):
		if d is Button and String(d.text).begins_with("Combat sandbox"):
			d.pressed.emit()
	await _shot("title_sandbox", h)
	h._open_settings()
	await _shot("settings", h)
	h.settings.close()
	h._adult_prompt()
	await _shot("adult_prompt", h)
	await _drop(h)

func _rich(start: String, loc: String) -> Life:
	var l := _life(start, loc)
	l.c.physique = {"id": "heaven_envied", "stage": 1}
	l.c.bone = {"id": "golden_skeleton", "stage": 1}
	l.c.eye = {"id": "heaven_eye", "stage": 1}
	l.c.injury_days = 40.0
	l.c.base = l.c.needed() * 1.2
	l.c.combat_items["tal_bind"] = 2
	for k in ["sutra_blood", "canon_graft"]:
		l.c.flags[k] = true
	l.c.flags["captives"] = [{"kind": "mortal", "name": "a mortal captive", "realm": 0, "layer": 0}]
	return l

func _hub_screens() -> void:
	_life("xuanji", "")
	var h: Control = await _scene("res://scenes/residence.tscn")
	await _shot("hub", h)
	h._open_missions()
	await _shot("missions", h)
	h._open_store("sect")
	await _shot("store", h)
	h._open_journal()
	await _shot("journal", h)
	h._open_seclusion()
	await _shot("seclusion", h)
	h._start_lapse(360.0)
	await _shot("lapse", h)
	h.lapse_on = false
	h._open_training()
	await _shot("training", h)
	h._open_forging()
	await _shot("forging", h)
	h._open_rest()
	await _shot("rest", h)
	h._open_breakthrough()
	await _shot("breakthrough", h)
	h._message("Return from battle", ["Victory!  Battle insight: +120 cultivation base  (fatigued: rest between fights)", "Spirit stones +85 (beast cores sold)", "Materials: Spirit Wolf Pelt ×2, Iron Tusk ×1 (sell at the market, or keep for crafting)"])
	await _shot("message", h)
	h._close_dialog()
	await _drop(h)

	# the most crowded hub: cursed, injured, a full bar, every talent
	_rich("qingxu", "")
	h = await _scene("res://scenes/residence.tscn")
	await _shot("hub_full", h)
	h._open_breakthrough()
	await _shot("breakthrough_full", h)
	h._confirm_shatter()
	await _shot("shatter", h)
	h._open_altar()
	await _shot("altar", h)
	Life.current.world["spoils"] = [{"name": "Examining Senior Brother", "realm": 1, "layer": 9, "realm_name": "Qi Condensation, Layer 9",
		"npc": {"root": {"elements": {"fire": 60, "wood": 40}, "fused": []}, "physique": {"id": "war_body"}, "bone": {"id": "jade_marrow"}, "eye": {}, "ds": 15.0}}]
	h._open_spoils()
	await _shot("spoils", h)
	Life.current.world.erase("spoils")
	h._death_screen()
	await _shot("death", h)
	await _drop(h)

	# a Wanderer in Wanbao City: the market, the Bounty Hall, rooms and the tavern
	_life("wanderer", "wanbao_city")
	h = await _scene("res://scenes/residence.tscn")
	await _shot("hub_wanbao", h)
	h._open_store("wanbao")
	await _shot("market", h)
	h._open_bounties()
	await _shot("bounties", h)
	h._open_rooms()
	await _shot("rooms", h)
	h._open_tavern()
	await _shot("tavern", h)
	h._open_store("peddler")
	await _shot("peddler", h)
	await _drop(h)

	for loc in [["iron_tusk_hills", "hills"], ["hunters_camp", "camp"]]:
		_life("wanderer", loc[0])
		h = await _scene("res://scenes/residence.tscn")
		await _shot("hub_" + loc[1], h)
		if loc[1] == "hills":
			h._open_ground("hills")
			await _shot("ground", h)
		else:
			h._open_store("camp")
			await _shot("market_camp", h)
		await _drop(h)

## DESIGN/28: the three districts of Qinghe City and every menu in them; the pavilion at 17 and at 18.
func _city_screens() -> void:
	var l := _life("qinghe_city", "qinghe_city")
	l.c.injury_days = 40.0
	l.c.materials["Iron Tusk"] = 3
	var h: Control = await _scene("res://scenes/residence.tscn")
	for d in Town.districts("qinghe_city"):
		h.town.step(Town.districts("qinghe_city").find(d))
		await _shot("city_" + d, h)
		for s in Town.view("qinghe_city", d).spots:
			h.town.hits.get_node("spot_" + s[0]).mouse_entered.emit()
			h._town_spot(s[0])
			await _shot("city_%s_%s" % [d, s[0]], h)
			h._close_dialog()
	h._open_folk()
	await _shot("city_people", h)
	h._close_dialog()
	l.c.day += (18.5 - l.c.age_years()) * Cultivation.DAYS_PER_YEAR
	h._refresh()
	h._town_spot("moon")
	await _shot("city_moon_18", h)
	h._close_dialog()
	# the auction (DESIGN/28 c): between sales, the list, the sale, sold to you, and the proud loser on the road
	h._town_spot("auction")
	l.c.day = Auction.day_of(Auction.next(l)) - 6.0
	l.c.spirit_stones = 1640
	l.c.gear["weapon_earth"] = 1
	l.c.gear["acc_wind"] = 1
	Auction.sale(l).crowd = [{"i": 1, "purse": 2400}, {"i": 0, "purse": 700}, {"i": 3, "purse": 1200}, {"i": 6, "purse": 1500}, {"i": 7, "purse": 1300}]
	h._town_spot("auction")
	await _shot("city_auction_door", h)
	h._close_dialog()
	h.auction_panel.open(l)
	await _shot("city_auction_list", h)
	Auction.hand_in(l, {"kind": "gear", "id": "weapon_earth"})
	l.c.day += 6.0
	h.auction_panel.open(l)
	h.auction_panel._next()
	await _shot("city_auction_yours", h)
	h.auction_panel._next()
	h.auction_panel._bid(false)
	await _shot("city_auction_bid", h)
	for i in 40:
		h.auction_panel._bid(true)
	await _shot("city_auction_won", h)
	Auction.close(l)
	h.auction_panel.close_panel()
	l.world["grudge"] = {"who": 1, "item": "Cloud-Silk Belt", "price": 390, "until": l.c.day + 9.0}
	h._play_event("auction_grudge")
	await _shot("city_auction_grudge", h)
	h.events.visible = false
	l.world.erase("grudge")
	l.c.day += 1.0
	# the law (DESIGN/28 d): the City Lord's Hall, the gate, the arrest, the cells, the city's work
	l.c.infamy = 74.0
	CityLaw.job_start(l, "watch")
	h._town_spot("lord")
	await _shot("city_law_hall", h)
	h._town_spot("smith")
	await _shot("city_law_shop", h)
	h._close_dialog()
	for ev in ["city_fine", "city_arrest", "city_watch", "city_road", "city_wall"]:
		l.c.infamy = 74.0 if ev == "city_fine" else 128.0
		h._play_event(ev)
		await _shot("city_law_" + ev, h)
		if ev == "city_arrest":
			for b in h.events.choices_box.get_children():
				if b is Button and b.text.contains("Hold out"):
					b.pressed.emit()
					break
			await _shot("city_law_cells", h)
		h.events.visible = false
	l.c.infamy = 0.0
	# small wishes (DESIGN/28 e): the marks in the People list, a wish, a promise, thanks, a friend, the two events
	var day0: float = l.c.day
	var shown := {}
	for i in 200:
		for w in Wishes.offers(l):
			if shown.has(w.kind) or shown.size() < 1 and w.kind != "bring":
				continue
			shown[w.kind] = true
			var who := Wishes.person(l, w.role)
			if w.kind == "bring":
				h._town_spot(Town.place_of(l, who))
				await _shot("city_wish_place", h)
				h._open_talk(who)
				await _shot("city_wish_asks", h)
				Wishes.take(l, w.role)
				h._open_folk()
				await _shot("city_wish_people", h)
				l.c.materials[Wishes.BRING[w.role][int(w.k)][0]] = 5
				h._open_talk(who)
				await _shot("city_wish_promise", h)
				for b in h.dialog_box.find_children("keep", "Button", true, false):
					b.pressed.emit()
				await _shot("city_wish_thanks", h)
				h._open_talk(who)
				await _shot("city_wish_friend", h)
				h._close_dialog()
			elif w.kind == "letter":
				Wishes.take(l, w.role)
				l.c.location = Wishes.LETTERS[int(w.k)][0]
				var told := Wishes.on_arrive(l)
				l.c.location = "qinghe_city"
				h._message("The letter is delivered", [told])
				await _shot("city_wish_letter", h)
				Wishes.data(l).mine = {}
				h._close_dialog()
			else:
				h._play_event(Wishes.take(l, w.role))
				await _shot("city_wish_" + w.kind, h)
				h.events.visible = false
				Wishes.data(l).mine = {}
			break
		if shown.size() == 4:
			break
		l.c.day += 30.0
	l.c.day = day0
	# the busiest price board: a raid, a tide fading and a lot sold (DESIGN/28 b)
	l.world["raid"] = {"stage": "active", "end": l.c.day + 60.0}
	l.world.tide = {"stage": "", "end": l.c.day - 20.0}
	for m in ["Iron Tusk", "Spirit Wolf Pelt", "Coarse Beast Hide"]:
		l.c.materials[m] = 30
		l.sell_material(m, 18, "qinghe")
	for s in ["guild", "pills", "smith"]:
		h._town_spot(s)
		await _shot("city_prices_" + s, h)
	await _drop(h)

## L3.2: every place with its own picture, and an event that plays in front of one.
func _place_screens() -> void:
	for id in WorldMap.LOCATIONS:
		if not Town.has(id):
			_life("wanbao_city", id)
			var h: Control = await _scene("res://scenes/residence.tscn")
			await _shot("place_" + id, h)
			await _drop(h)
	_life("wanbao_city", "xuesha_sect")
	var e: Control = await _scene("res://scenes/residence.tscn")
	e._play_event("road_cultivator")
	await _shot("place_event", e, 8)
	await _drop(e)

## L1.7: the town picture on a crowded day (hurt, with a task and a peddler), its menus, a burned village, the woods.
func _town_screens() -> void:
	var l := _life("willow_ferry", "willow_ferry")
	l.c.injury_days = 40.0
	l.c.materials["Iron Tusk"] = 3
	l.world.peddler = {"until": l.c.day + 5.0}
	var h: Control = await _scene("res://scenes/residence.tscn")
	await _shot("town", h)
	for s in ["shop", "tavern", "clinic", "home", "gate", "ferry"]:
		h.town.hits.get_node("spot_" + s).mouse_entered.emit()
		h._town_spot(s)
		await _shot("town_" + s, h)
	h._open_talk(Town.host(l, "shop"))
	await _shot("town_talk", h)
	h._open_folk()
	await _shot("town_people", h)
	h._walk(true)
	await _shot("town_woods", h)
	h._walk(false)
	h._town_action("hub")
	await _shot("town_hub", h)
	l.world.flags["burned_willow_ferry"] = l.c.day + 100.0
	h._town_action("town")
	await _shot("town_burned", h)
	await _drop(h)

func _char_screens() -> void:
	_rich("xuanji", "")
	var h: Control = await _scene("res://scenes/residence.tscn")
	for t in CharacterPanel.TABS:
		h._open_character(t)
		await _shot("char_" + String(t).to_lower(), h)
	await _drop(h)

## M1b.3: a home without a sect (letter in hand), a sect's gate, and its gate past 20 (tasks for outsiders).
func _homeless_screens() -> void:
	for at in [["hub_home", "wanbao_city", 16.0], ["hub_gate", "xuanji_sect", 16.0], ["hub_gate_late", "qingxu_sect", 24.0]]:
		var l := _life("wanbao_city", at[1])
		l.c.birth_day = l.c.day - float(at[2]) * Cultivation.DAYS_PER_YEAR
		if at[2] <= SectExam.MAX_AGE:
			SectExam.recommend(l, "xuanji_sect")
		l.autosave()
		var h: Control = await _scene("res://scenes/residence.tscn")
		await _shot(at[0], h)
		if at[0] == "hub_gate_late":
			h._open_missions()
			await _shot("missions_outsider", h)
		await _drop(h)

func _event_screens() -> void:
	for ev in [["xuanji", "xuanji_garden"], ["xuanji", "elder_test"], ["qingxu", "qingxu_credit"], ["qingxu", "outer_exam"], ["wanderer", "exam_xuanji"]]:
		_life(ev[0], "")
		var h: Control = await _scene("res://scenes/residence.tscn")
		h._play_event(ev[1])
		await _shot("event_" + ev[1], h, 8)
		await _drop(h)

## M1b.3 E: the People screen and the longest scenes.
func _people_screens() -> void:
	var l := _life("qingxu", "")
	for n in 4:
		People.begin_scene(l, "old_liu_%d" % (n + 1))
	People.like(l, "old_liu", 60.0)
	People.turn_on(l, "zhou_hao")
	l.c.day += 100.0
	l.c.materials["Thunder Feather"] = 1
	for it in ["qi_gathering", "healing_pill", "layer_pill", "tempering_herbs"]:
		l.c.items[it] = 1
	var h: Control = await _scene("res://scenes/residence.tscn")
	h.events.visible = false
	h.people_panel.open(l, "old_liu")
	await _shot("people", h)
	h.people_panel._set_ask("gift")
	await _shot("people_gift", h)
	h.people_panel._done(People.talk(l, "old_liu", "plain"))
	await _shot("people_talk", h)
	h.people_panel.open(l, "zhou_hao")
	await _shot("people_enemy", h)
	h.people_panel.open(l, "fang_ji")
	await _shot("people_new", h)
	h.people_panel.visible = false
	for sid in ["fang_ji_5", "su_wan_3"]:
		l.c.layer = 10
		h._play_event(sid)
		await _shot("event_" + sid, h, 8)
	await _drop(h)

func _map_screens() -> void:
	_life("wanderer", "wanbao_city")
	var h: Control = await _scene("res://scenes/world_map.tscn")
	await _shot("map", h)
	var legend: Rect2 = h.layer.legend_rect()
	for pair in h.layer.name_rects():
		if legend.intersects(pair[1]):
			_finding("map", "under the legend", String(pair[0]))
	for id in ["iron_tusk_hills", "qingxu_sect", "xuesha_sect"]:
		h._show_place(id)
		await _shot("map_" + id, h)
	h._hawk_choice("none")
	await _shot("map_ambush", h)
	await _drop(h)

## DESIGN/25: the Look page, every group, both genders, and once as it is without any youth face.
func _look_screens() -> void:
	var h: Control = await _scene("res://scenes/create.tscn")
	for g in ["male", "female"]:
		h.look_rng.seed = 5
		h.gender = "" if h.gender == g else h.gender
		h._set_gender(g)
		h._go(h.LOOK)
		for tab in h.look_page.GROUPS:
			h.look_page.show_group(tab)
			h.look_page.locks["Clothes"].button_pressed = tab == "Clothes"
			await _shot("look_%s_%s" % [g, String(tab).to_lower()], h)
			_look_fits(h)
		h.look_page.preset("heavy" if g == "male" else "strong")
		await _shot("look_%s_preset" % g, h)
	h._go(h.NAME)
	await _shot("look_name", h)
	PersonLook.no_youth = true
	h._go(h.LOOK)
	h.look_page.show_group("Hair")
	await _shot("look_standin", h)
	_look_fits(h)
	PersonLook.no_youth = false
	await _drop(h)

## The page needs no scrolling.
func _look_fits(h: Control) -> void:
	var sc: ScrollContainer = h.page_scroll
	var bar := sc.get_v_scroll_bar()
	if bar.max_value > bar.page + 1.0:
		_finding("look", "needs %d px more height" % int(bar.max_value - bar.page), h.look_page.group)

## DESIGN/25: the page that opens once at home after the 18th birthday; you in a town, in an event and on your page.
func _age_screens() -> void:
	for g in ["male", "female"]:
		var l := _life("willow_ferry", "willow_ferry")
		l.c.gender = g
		l.c.birth_day = l.c.day - 18.2 * Cultivation.DAYS_PER_YEAR
		l.c.flags.erase("came_of_age")
		var h: Control = await _scene("res://scenes/residence.tscn")
		await _shot("age_" + g, h)
		if not h.age_page.visible:
			_finding("age", "the page did not open", g)
		(h.age_page.rows.get_child(0).get_node("slider") as HSlider).value = 0.9
		await _shot("age_moved_" + g, h)
		h.age_page.keep.pressed.emit()
		await _shot("age_town_" + g, h)
		h._open_character("Equipment")
		await _shot("age_character_" + g, h)
		h.char_panel.close_panel()
		h._play_event("ferry_night" if Director.index().has("ferry_night") else String(Director.index().keys()[0]))
		await _shot("age_event_" + g, h, 8)
		await _drop(h)

func _create_screens() -> void:
	await _look_screens()
	var h: Control = await _scene("res://scenes/create.tscn")
	for mode in ["fate", "choice"]:
		h.root_mode = mode
		if mode == "choice":
			h.chosen = {"metal": true, "water": true}
			h.choice_talent = {"physique": "war_body", "bone": "jade_marrow", "eye": ""}
			h.placement = {"body": 2, "fortune": 2}
		for i in h.STEPS.size():
			if mode == "choice" and i < h.ROOT:
				continue
			h._go(i)
			h._refresh()
			if h.page != i:
				_finding("create", "page did not open", str(i + 1))
			# let the testing stone and the tablets finish; nothing is drawn meanwhile (run with --fixed-fps 20)
			sub.render_target_update_mode = SubViewport.UPDATE_DISABLED
			for f in (400 if i in [h.ROOT, h.TALENTS] else 1):
				await process_frame
			sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			await _shot("create_%s%d" % ["" if mode == "fate" else "choice_", i + 1], h)
	await _drop(h)

func _combat_screens() -> void:
	var l := _rich("xuanji", "")   # the longest name on the combat HUD
	l.c.injury_days = 0.0
	root.set_meta("combat_opts", l.fight_opts("hunt:baishou"))
	var fight: Node = load("res://scenes/combat.tscn").instantiate()   # its root is a plain Node
	sub.add_child(fight)
	for i in 8:
		await process_frame
	fight.world.set_physics_process(false)
	for ln in ["Silvermane Wolf defeated.", "Obtained: Spirit Wolf Pelt (material, 2)", "+12 spirit stones (total 40)"]:
		fight.hud.push_log(ln, Color(1, 0.85, 0.6))
	await _shot("combat", fight)
	fight.pause_menu.open()
	await _shot("pause", fight)
	fight.pause_menu.close()
	paused = false
	fight.loadout_panel.open(fight.world)
	await _shot("loadout", fight)
	fight.loadout_panel.close()
	paused = false
	fight.ai_panel.open(fight.world)
	await _shot("ai", fight)
	fight.ai_panel.close()
	paused = false
	fight.world._finish("victory")
	await _shot("result", fight)
	await _drop(fight)
	# a human foe: the target frame and divine-sense lines, with companions
	root.set_meta("combat_opts", {"mode": "duel_rival", "element": "fire", "form": "sword", "companions": 2, "situational": "none", "realm": "fe"})
	fight = load("res://scenes/combat.tscn").instantiate()
	sub.add_child(fight)
	for i in 30:
		await process_frame
	fight.world.set_physics_process(false)
	await _shot("combat_duel", fight)
	await _drop(fight)
