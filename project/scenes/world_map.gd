extends Control
## M1b world map: the painted eastern Liufang map with roads, places and your token.
## Click a place to see it; travel walks the road leg by leg while the calendar runs (events can fire per leg).

## M1b.3: the legend is a strip below the map, so the bigger labels have the whole map to themselves.
const MAP_RECT := Rect2(16, 82, 1286, 884)
## DESIGN/17: how a place's kind is named in its title line.
const KIND_NAME := {"sect": "Sect", "town": "Town", "city": "City", "village": "Village", "camp": "Camp", "ground": "Hunting Ground", "spot": "Spirit Spot", "realm": "Secret Realm"}
const KIND_GLYPH := {"sect": "宗", "town": "镇", "city": "城", "village": "村", "camp": "营", "ground": "猎", "spot": "灵", "realm": "秘"}
const KIND_COL := {"sect": Color(0.55, 0.16, 0.12), "town": Color(0.42, 0.32, 0.2), "city": Color(0.62, 0.48, 0.12),
	"village": Color(0.45, 0.38, 0.26), "camp": Color(0.36, 0.3, 0.2), "ground": Color(0.22, 0.32, 0.18), "spot": Color(0.2, 0.42, 0.5), "realm": Color(0.4, 0.22, 0.42)}

var life: Life
var c: Cultivator
var layer: MapLayer
var side: VBoxContainer
var top_label: Label
var toast: Label
var toast_t := 0.0
var selected := ""
var task_places := []   # where your tasks point
var events: EventPanel
var char_panel: CharacterPanel
# travel animation
var travelling := false
var leg_from := Vector2.ZERO
var leg_to := Vector2.ZERO
var leg_t := 0.0
var leg_dur := 1.0
var leg_dest := ""

func _ready() -> void:
	Controls.ensure()
	life = Life.current
	if life == null:
		get_tree().change_scene_to_file.call_deferred("res://scenes/residence.tscn")
		return
	c = life.c
	_build()
	Ui.fit_stage(self)
	selected = c.location
	task_places = Tasks.list(life).map(func(t): return t.place)
	if get_tree().root.has_meta("map_show"):   # from the page of tasks
		selected = String(get_tree().root.get_meta("map_show"))
		get_tree().root.remove_meta("map_show")
	_show_place(selected)
	# back from a fight that a travel event started: finish the event, then walk on
	var tr := get_tree().root
	if tr.has_meta("combat_result") and life.world.has("pending_event"):
		var r: Dictionary = tr.get_meta("combat_result")
		tr.remove_meta("combat_result")
		events.resume(life, r, _after_event)
	elif life.world.has("travel"):
		_next_leg()

func _build() -> void:
	var bg: ColorRect = Ui.fill(ColorRect.new())
	bg.color = Color(0.12, 0.11, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	top_label = Ui.label("", 26, Color(0.95, 0.92, 0.85))
	top_label.position = Vector2(30, 14)
	add_child(top_label)
	var tex := TextureRect.new()
	tex.texture = load("res://art/map/liufang_east.jpg")
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.position = MAP_RECT.position
	tex.size = MAP_RECT.size
	add_child(tex)
	layer = MapLayer.new()
	layer.screen = self
	layer.position = MAP_RECT.position
	layer.size = MAP_RECT.size
	add_child(layer)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.parchment())
	panel.position = Vector2(1314, 88)
	panel.custom_minimum_size = Vector2(590, 892)   # room below for the Character button
	panel.size = Vector2(590, 892)
	add_child(panel)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(510, 820)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(sc)
	side = VBoxContainer.new()
	side.add_theme_constant_override("separation", 10)
	side.custom_minimum_size = Vector2(494, 0)
	sc.add_child(side)
	toast = Ui.label("", 22, Color(1, 0.95, 0.8))
	toast.position = Vector2(40, 916)
	toast.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	toast.add_theme_constant_override("outline_size", 6)
	add_child(toast)
	# (your note 8: no Maximize/Minimize/Quit row here; display mode lives in Settings, Quit in the menus)
	events = EventPanel.new()
	add_child(events)
	char_panel = CharacterPanel.new()
	add_child(char_panel)
	var cb := Ui.button("Character (C)", func(): if not travelling: char_panel.open(life))
	cb.toggle_mode = false
	cb.position = Vector2(1314, 992)
	cb.custom_minimum_size = Vector2(590, 70)
	add_child(cb)
	var qb := Ui.button("Show Qi", func(): pass)   # DESIGN/41 §3
	qb.toggle_mode = true
	qb.name = "qi"
	qb.position = Vector2(1072, 994)   # on the free end of the legend
	qb.custom_minimum_size = Vector2(222, 62)
	qb.toggled.connect(func(on):
		layer.show_qi = on
		qb.text = "Hide Qi" if on else "Show Qi"
		layer.queue_redraw())
	add_child(qb)
	_refresh_top()

func _refresh_top() -> void:
	task_places = Tasks.list(life).map(func(t): return t.place)
	Sound.place(life)
	top_label.text = "%s   ·   Age %d   ·   %s" % [Life.date_text(c.day), floori(c.age_years()), WorldMap.place_text(c.location)]

func map_pos(id: String) -> Vector2:
	var p: Vector2 = WorldMap.loc(id).pos
	return Vector2(p.x * MAP_RECT.size.x, p.y * MAP_RECT.size.y)

func _say(t: String) -> void:
	toast.text = t
	toast_t = 6.0

# ---------------------------------------------------------------- side panel
func _clear_side() -> void:
	for ch in side.get_children():
		ch.queue_free()

func _txt(t: String, size := 20, col := Color(0.15, 0.1, 0.08)) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(494, 0)
	side.add_child(l)
	return l

func _btn(t: String, cb: Callable) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(494, 56)
	b.add_theme_font_size_override("font_size", Ui.fs(20))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(b)
	return b

## Danger of a hunting ground for you: "level" | "below" | "danger".
func ground_risk(g: String) -> String:
	var band: Array = CombatWorld.GROUNDS[g].band
	var you := life.ladder()
	if you > float(band[1]):
		return "below"
	if you < float(band[0]):
		return "danger"
	return "level"

func _show_place(id: String) -> void:
	selected = id
	layer.queue_redraw()
	_clear_side()
	var L: Dictionary = WorldMap.loc(id)
	var R: Dictionary = WorldMap.REGIONS[L.region]
	_txt(L.name, 30)
	_txt("%s (%s) · %s" % [R.name, R.zh, KIND_NAME.get(String(L.kind), String(L.kind).capitalize())], 19, Color(0.35, 0.28, 0.2))
	var top_at := 2 + side.get_children().filter(func(n): return n.is_queued_for_deletion()).size()
	_txt(L.desc, 20)
	for t in Tasks.at(life, id):   # M1b.3 D
		_txt("事 " + Tasks.line(t), 20, Color(0.1, 0.35, 0.22))
	var cv: Dictionary = c.caves.get(id, {})
	var qi_line := "Qi density %.1f" % float(L.qi)
	if not cv.is_empty():
		qi_line += "  ·  your %s here: %.1f" % [life.dwelling(id) if cv.kind == "own" else "rented room", float(cv.qi)]
	if id == "spirit_spring" and life.spring_flowing():
		qi_line = "Qi density 2.0 (the spring runs with Qi!)"
	var pels := WorldMap.place_elements(id)
	if not pels.is_empty():
		qi_line += "  ·  element %s" % " + ".join(pels.map(func(e): return Talents.el_name(e)))
	_txt(qi_line, 20, Color(0.2, 0.3, 0.45))
	var hsp: Dictionary = life.world.get("hidden_spot", {})
	if String(hsp.get("loc", "")) == id:
		_txt("Your Spirit-Seeing Eye sees hidden Qi here (until %s)." % Life.date_text(float(hsp.until)), 19, Color(0.15, 0.35, 0.2))
	# DESIGN/38, 39, 41: who lives here, what grows here, what is on
	var many := Crowd.words(life, id)
	if many != "":
		_txt(many, 18, Color(0.24, 0.18, 0.13))
	var friends := Souls.living(life).filter(func(p): return p.loc == id and float(p.met) >= 0.0)
	if not friends.is_empty():
		_txt("You know here: %s%s." % [", ".join(friends.slice(0, 5).map(func(p): return p.name)), " and %d more" % (friends.size() - 5) if friends.size() > 5 else ""], 19, Color(0.24, 0.13, 0.38))
	if Nature.grows(id):
		_txt("Herbs and ore (%s): %s." % [Nature.words(life, id), ", ".join((Nature.FIELDS[id] as Dictionary).keys())], 18, Color(0.15, 0.35, 0.2))
	for gd_id in GreatDays.LIST:
		if id in GreatDays.LIST[gd_id].places and GreatDays.month_of(c.day) in [int(GreatDays.LIST[gd_id].month), posmod(int(GreatDays.LIST[gd_id].month) - 1, 12)]:
			_txt("%s: %s." % ["This month" if GreatDays.month_of(c.day) == int(GreatDays.LIST[gd_id].month) else "Next month", GreatDays.LIST[gd_id].name], 20, Color(0.5, 0.25, 0.05))
	var svc := []
	var S: Dictionary = L.services
	if S.has("market"): svc.append(WorldMap.MARKETS[S.market].name)
	if S.has("sect"): svc.append("%s%s" % [S.sect, " (your Treasure Pavilion)" if c.sect == S.sect and c.rank != "servant" else (" (your sect)" if c.sect == S.sect else "")])
	if S.has("rooms"): svc.append("Quiet Rooms for rent (Qi %.1f)" % WorldMap.ROOM_QI)
	if S.has("tavern"): svc.append("tavern (rumours)")
	if S.has("inn"): svc.append("inn (rest)")
	if S.has("pleasure"): svc.append("House of Drifting Lanterns (18+)")
	if not svc.is_empty():
		_txt("Here: " + ", ".join(svc), 19)
	var g := WorldMap.ground_at(id)
	if g != "":
		var gd: Dictionary = CombatWorld.GROUNDS[g]
		var risk := ground_risk(g)
		_txt("Hunting ground · %s · %s" % [_band_text(gd.band), {"level": "your realm", "below": "below you: little insight", "danger": "DANGEROUS: above your realm"}[risk]], 20,
			{"level": Color(0.15, 0.4, 0.15), "below": Color(0.4, 0.38, 0.35), "danger": Color(0.6, 0.1, 0.05)}[risk])
		if not life.ground_open(g):
			_txt("Only %s disciples may hunt here." % Life.members_sect(String(gd.members)), 19, Color(0.5, 0.1, 0.05))
	if L.has("closed"):
		_txt(L.closed, 20, Color(0.5, 0.1, 0.05))
	if id == c.location:
		_txt("You are here.", 22, Color(0.35, 0.12, 0.08))
		side.move_child(_btn("Enter %s" % L.name, _enter_here), top_at)
	elif not L.has("closed") and not travelling:
		var rt := WorldMap.route(c.location, id)
		if rt.is_empty():
			_txt("No road leads there.", 20)
		else:
			var names := []
			for p in rt.path:
				names.append(WorldMap.loc(p).name)
			var tm := life.travel_mult()
			var days := float(rt.days) * tm
			var dtext := ("%s days flying (%d walking)" % [_days(days), int(rt.days)]) if tm < 1.0 else "%d days" % int(rt.days)
			_txt("Route: %s · %s" % [dtext, " → ".join(names)], 19)
			_txt("You age %.2f years on the road and cultivate at %d%% while %s." % [days / Cultivation.DAYS_PER_YEAR, roundi(Cultivation.ROAD_RATE * 100), "flying" if tm < 1.0 else "walking"], 18, Color(0.24, 0.18, 0.13))
			if tm >= 1.0:
				_txt("A flying treasure (Wind-Riding Sword: Cloudmist, Wanbao) would halve the journey.", 17, Color(0.24, 0.18, 0.13))
			side.move_child(_btn("%s there (%s days)" % ["Fly" if tm < 1.0 else "Travel", _days(days)], func(): _travel_to(id)), top_at)
	if id != c.location:
		_btn("Back to %s" % WorldMap.loc(c.location).name, func(): _show_place(c.location))

func _days(d: float) -> String:
	return ("%d" % roundi(d)) if absf(d - roundf(d)) < 0.05 else "%.1f" % d

func _band_text(band: Array) -> String:
	return Cultivation.band_text(band)

func _enter_here() -> void:
	if travelling:
		return
	life.autosave()
	get_tree().change_scene_to_file("res://scenes/residence.tscn")

# ---------------------------------------------------------------- travel
func _travel_to(dest: String) -> void:
	var rt := WorldMap.route(c.location, dest)
	if rt.is_empty():
		return
	var path: Array = rt.path.slice(1)
	life.world["travel"] = {"path": path, "dest": dest}
	c.add_log("Set out for %s (%d days)." % [WorldMap.loc(dest).name, int(rt.days)])
	_next_leg()

func _next_leg() -> void:
	if not c.alive:
		life.world.erase("travel")
		get_tree().change_scene_to_file("res://scenes/residence.tscn")
		return
	var tv: Dictionary = life.world.get("travel", {})
	var path: Array = tv.get("path", [])
	if path.is_empty():
		_arrive()
		return
	var nxt: String = path[0]
	var days := 0
	for e in WorldMap.neighbors(c.location):
		if e[0] == nxt:
			days = int(e[1])
	leg_from = map_pos(c.location)
	leg_to = map_pos(nxt)
	leg_dur = clampf(0.12 * days * life.travel_mult(), 0.45, 2.4)
	leg_t = 0.0
	leg_dest = nxt
	travelling = true
	_clear_side()
	_txt("On the road…", 30)
	_txt("To %s (%s days%s)." % [WorldMap.loc(nxt).name, _days(days * life.travel_mult()), ", flying" if life.travel_mult() < 1.0 else ""], 21)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_C and not travelling and not events.visible and not char_panel.visible:
		char_panel.open(life)
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if toast_t > 0.0:
		toast_t -= delta
		if toast_t <= 0.0:
			toast.text = ""
	if not travelling:
		return
	leg_t += delta
	layer.queue_redraw()
	if leg_t >= leg_dur:
		travelling = false
		_leg_done()

func _leg_done() -> void:
	var tv: Dictionary = life.world.travel
	var path: Array = tv.path
	var alive_after := life.travel_leg(leg_dest)
	path.pop_front()
	tv["path"] = path
	life.world["travel"] = tv
	_refresh_top()
	layer.queue_redraw()
	var news := life.take_news()
	if not news.is_empty():
		_say(" · ".join(news))
	if not alive_after:
		_next_leg()
		return
	# a travel event may fire on each leg (the director decides)
	var ev := Auction.road(life)   # DESIGN/28 c: a proud bidder you shamed
	if ev == "":
		ev = Director.pick(life, "travel", {"leg_to": leg_dest})
	if ev != "" and String(c.eye.get("id", "")) == "hawk_eye" and String(Director.kind_of(ev)) == "ambush":
		_hawk_choice(ev)   # Hawk-Spirit Eye: you see it coming
		return
	if ev != "":
		events.play(life, ev, _after_event, "res://scenes/world_map.tscn")
	else:
		_next_leg()

func _hawk_choice(ev: String) -> void:
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.55)
	add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.parchment())
	p.position = Vector2(400, 280)
	p.custom_minimum_size = Vector2(1120, 0)
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	v.add_child(Ui.label("Your Hawk-Spirit Eye", 30))
	var t := Ui.label("Far ahead, where the road narrows, something glints in the brush: armed cultivators lying in wait. They have not seen you yet.", 22)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(1060, 0)
	v.add_child(t)
	var close := func():
		dim.queue_free()
		p.queue_free()
	var b1 := Ui.button("Take the long way round (+1 day)", func():
		close.call()
		life.pass_time(1.0, true, Cultivation.ROAD_RATE)
		c.add_log("Saw an ambush coming and took a detour.")
		if ev == "auction_grudge":
			Auction.grudge_end(life, "talked")
		_next_leg())
	b1.toggle_mode = false
	v.add_child(b1)
	var b2 := Ui.button("Walk on and face them", func():
		close.call()
		events.play(life, ev, _after_event, "res://scenes/world_map.tscn"))
	b2.toggle_mode = false
	v.add_child(b2)
	Ui.fit_stage(self)

func _after_event() -> void:
	_refresh_top()
	if not c.alive:
		life.world.erase("travel")
		get_tree().change_scene_to_file("res://scenes/residence.tscn")
		return
	_next_leg()

func _arrive() -> void:
	var tv: Dictionary = life.world.get("travel", {})
	life.world.erase("travel")
	c.add_log("Arrived at %s." % WorldMap.loc(c.location).name)
	life.autosave()
	get_tree().root.set_meta("arrived", String(tv.get("dest", c.location)))
	get_tree().change_scene_to_file("res://scenes/residence.tscn")

func token_pos() -> Vector2:
	if travelling:
		var k := clampf(leg_t / leg_dur, 0.0, 1.0)
		return leg_from.lerp(leg_to, k * k * (3.0 - 2.0 * k))
	return map_pos(c.location)

# ---------------------------------------------------------------- drawing + input
class MapLayer extends Control:
	var screen
	var show_qi := false
	var hover := ""
	var font: Font
	var brush: Font

	func _ready() -> void:
		font = ThemeDB.fallback_font
		brush = load("res://fonts/MaShanZheng-Regular.ttf")
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _hit(p: Vector2) -> String:
		var best := ""
		var bd := 30.0
		for id in WorldMap.LOCATIONS:
			if not WorldMap.shown(screen.life.c, id):
				continue
			var d: float = screen.map_pos(id).distance_to(p)
			if d < bd:
				bd = d
				best = id
		return best

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			var h := _hit(e.position)
			if h != hover:
				hover = h
				queue_redraw()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not screen.travelling:
			var h2 := _hit(e.position)
			if h2 != "":
				screen._show_place(h2)

	## M1b.3: the map's own labels follow the text size (design px at the old 120% size).
	func px(n: float) -> int:
		return roundi(n * GameSettings.text_scale / 1.2)

	## The legend's strip, below the map (map coordinates).
	func legend_rect() -> Rect2:
		return Rect2(0, size.y + 8, size.x, 104)

	## The left edge of a name centred at x, kept inside the map.
	func _left(x: float, w: float) -> float:
		return clampf(x - w / 2.0, 4.0, size.x - w - 4.0)

	## Where the map's markers and names are drawn (map coordinates), as [what, rect]: nothing may cover them.
	func name_rects() -> Array:
		var out := []
		for rid in WorldMap.REGIONS:
			var R: Dictionary = WorldMap.REGIONS[rid]
			if rid == "wanbao":
				continue
			out.append(_text_rect(brush, "%s %s" % [R.zh, R.name], px(34), Vector2(R.label.x * size.x, R.label.y * size.y)))
		for m in WorldMap.MIST:
			out.append(_text_rect(font, "%s (unexplored)" % m[0], px(16), Vector2(m[1].x * size.x, m[1].y * size.y)))
		for id in WorldMap.LOCATIONS:
			if not WorldMap.shown(screen.life.c, id):
				continue
			var p: Vector2 = screen.map_pos(id)
			out.append(["%s marker" % WorldMap.LOCATIONS[id].name, Rect2(p - Vector2(20, 20), Vector2(40, 40))])
			out.append(_text_rect(font, String(WorldMap.LOCATIONS[id].name), px(17), p + Vector2(0, 17 + px(17))))
		return out

	## A name centred on its baseline point, as drawn.
	func _text_rect(f: Font, t: String, px: int, at: Vector2) -> Array:
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		return [t, Rect2(_left(at.x, w), at.y - f.get_ascent(px), w, f.get_height(px))]

	func _draw() -> void:
		var life: Life = screen.life
		# region names (brush) and the regions still in the mist
		for rid in WorldMap.REGIONS:
			if rid == "wanbao":   # the city itself carries the name
				continue
			var R: Dictionary = WorldMap.REGIONS[rid]
			var p := Vector2(R.label.x * size.x, R.label.y * size.y)
			var t := "%s %s" % [R.zh, R.name]
			var w := brush.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px(34)).x
			draw_string_outline(brush, Vector2(_left(p.x, w), p.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px(34), 6, Color(0.95, 0.92, 0.84, 0.75))
			draw_string(brush, Vector2(_left(p.x, w), p.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px(34), Color(0.2, 0.14, 0.1, 0.85))
		for m in WorldMap.MIST:
			var mp := Vector2(m[1].x * size.x, m[1].y * size.y)
			var mt := "%s (unexplored)" % m[0]
			var mw := font.get_string_size(mt, HORIZONTAL_ALIGNMENT_LEFT, -1, px(16)).x
			draw_string(font, Vector2(_left(mp.x, mw), mp.y), mt, HORIZONTAL_ALIGNMENT_LEFT, -1, px(16), Color(0.35, 0.33, 0.3, 0.75))
		if show_qi:   # a soft glow: pale blue where there is little Qi, jade and gold where there is much
			for id in WorldMap.LOCATIONS:
				if not WorldMap.shown(life.c, id):
					continue
				var q := float(WorldMap.LOCATIONS[id].qi) * Story.world_qi(life)
				var k := clampf((q - 0.5) / 1.0, 0.0, 1.0)
				var qc := Color(0.45, 0.65, 1.0).lerp(Color(0.2, 0.95, 0.65), minf(1.0, k * 1.6)).lerp(Color(1.0, 0.85, 0.3), maxf(0.0, k * 1.6 - 0.9))
				var qp: Vector2 = screen.map_pos(id)
				for i in 7:
					draw_circle(qp, (46.0 + 70.0 * k) * (1.0 - i / 7.5), Color(qc.r, qc.g, qc.b, 0.055 + 0.03 * k))
				var qt := "Qi %.1f" % q
				draw_string_outline(font, qp + Vector2(20, -16), qt, HORIZONTAL_ALIGNMENT_LEFT, -1, px(15), 5, Color(0.05, 0.12, 0.1, 0.85))
				draw_string(font, qp + Vector2(20, -16), qt, HORIZONTAL_ALIGNMENT_LEFT, -1, px(15), qc.lightened(0.35))
		# roads: ink lines; long roads dashed
		var route: Array = []
		if not screen.travelling and screen.selected != "" and screen.selected != life.c.location:
			route = WorldMap.route(life.c.location, screen.selected).get("path", [])
		elif life.world.has("travel"):
			route = [life.c.location] + Array(life.world.travel.get("path", []))
		for r in WorldMap.ROADS:
			if not (WorldMap.shown(life.c, r[0]) and WorldMap.shown(life.c, r[1])):
				continue
			var a: Vector2 = screen.map_pos(r[0])
			var b: Vector2 = screen.map_pos(r[1])
			var on_route := false
			for i in route.size() - 1:
				if (route[i] == r[0] and route[i + 1] == r[1]) or (route[i] == r[1] and route[i + 1] == r[0]):
					on_route = true
			var col := Color(0.62, 0.1, 0.06, 0.9) if on_route else Color(0.22, 0.16, 0.1, 0.55)
			var wdt := 4.0 if on_route else 2.5
			if int(r[2]) >= 10:
				draw_dashed_line(a, b, col, wdt, 12.0)
			else:
				draw_line(a, b, col, wdt, true)
			var mid := (a + b) / 2.0
			var dt := "%dd" % int(r[2])
			draw_string_outline(font, mid + Vector2(4, -4), dt, HORIZONTAL_ALIGNMENT_LEFT, -1, px(14), 4, Color(0.95, 0.92, 0.84, 0.8))
			draw_string(font, mid + Vector2(4, -4), dt, HORIZONTAL_ALIGNMENT_LEFT, -1, px(14), Color(0.3, 0.22, 0.15))
		# places
		for id in WorldMap.LOCATIONS:
			if not WorldMap.shown(life.c, id):
				continue
			var L: Dictionary = WorldMap.LOCATIONS[id]
			var p2: Vector2 = screen.map_pos(id)
			var rad := 17.0 if (id == hover or id == screen.selected) else 14.0
			var fill: Color = KIND_COL.get(L.kind, Color(0.3, 0.3, 0.3))
			if L.has("closed"):
				fill = Color(0.25, 0.25, 0.25)
			var ring := Color(0.95, 0.9, 0.78)
			var g := WorldMap.ground_at(id)
			if g != "":
				ring = {"level": Color(0.45, 0.85, 0.4), "below": Color(0.7, 0.7, 0.68), "danger": Color(0.95, 0.25, 0.15)}[screen.ground_risk(g)]
			if life.c.caves.has(id):
				ring = Color(1.0, 0.8, 0.25)
			draw_circle(p2, rad + 3.0, ring)
			draw_circle(p2, rad, fill)
			if String(life.world.get("hidden_spot", {}).get("loc", "")) == id:   # Spirit-Seeing Eye: a glint of hidden qi
				var tw := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
				for k in 4:
					var dv := Vector2.RIGHT.rotated(k * PI / 2.0 + 0.4) * (rad + 10.0 + 4.0 * tw)
					draw_line(p2 + dv * 0.7, p2 + dv * 1.25, Color(0.6, 1.0, 0.75, 0.9), 3.0)
			var glyph: String = KIND_GLYPH.get(L.kind, "·")
			draw_string(brush, p2 + Vector2(-10, 9), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.98, 0.95, 0.88))
			var nm: String = L.name
			var nw := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, px(17)).x
			draw_string_outline(font, Vector2(_left(p2.x, nw), p2.y + rad + 3 + px(17)), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, px(17), 5, Color(0.95, 0.92, 0.84, 0.9))
			draw_string(font, Vector2(_left(p2.x, nw), p2.y + rad + 3 + px(17)), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, px(17), Color(0.15, 0.1, 0.07))
			# M1b.3 D: a green seal where a task points (its place, or your hall once it is done)
			if id in screen.task_places:
				var mk := p2 + Vector2(rad + 4.0, -rad - 4.0)
				draw_rect(Rect2(mk - Vector2(11, 11), Vector2(22, 22)), Color(0.1, 0.42, 0.28))
				draw_string(brush, mk + Vector2(-8, 7), "事", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.98, 0.95, 0.88))
		# legend (M1b.1b)
		var lg := legend_rect()
		draw_rect(lg, Color(0.96, 0.92, 0.82, 0.96))
		draw_rect(lg, Color(0.35, 0.22, 0.12, 0.9), false, 2.0)
		var items := [["宗", "sect"], ["镇", "town"], ["城", "city"], ["猎", "hunting ground"], ["灵", "spirit spot"], ["营", "camp"], ["村", "village"], ["秘", "secret realm"]]
		var lp := lg.position + Vector2(20, 28)
		for it in items:
			draw_circle(lp, 15, Color(0.45, 0.3, 0.2))
			draw_string(brush, lp + Vector2(-11, 9), it[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.98, 0.95, 0.88))
			draw_string(font, lp + Vector2(20, px(14) * 0.35), it[1], HORIZONTAL_ALIGNMENT_LEFT, -1, px(14), Color(0.2, 0.14, 0.1))
			lp.x += 50.0 + font.get_string_size(it[1], HORIZONTAL_ALIGNMENT_LEFT, -1, px(14)).x
		var rings := [[Color(0.45, 0.85, 0.4), "your realm"], [Color(0.95, 0.25, 0.15), "dangerous"], [Color(0.7, 0.7, 0.68), "below you"], [Color(1.0, 0.8, 0.25), "your cave"]]
		var rp := lg.position + Vector2(20, 76)
		for ring_item in rings:
			draw_arc(rp, 12, 0, TAU, 24, ring_item[0], 5.0, true)
			draw_string(font, rp + Vector2(20, px(14) * 0.35), ring_item[1], HORIZONTAL_ALIGNMENT_LEFT, -1, px(14), Color(0.2, 0.14, 0.1))
			rp.x += 70.0 + font.get_string_size(ring_item[1], HORIZONTAL_ALIGNMENT_LEFT, -1, px(14)).x
		# your token: a red seal
		var tp: Vector2 = screen.token_pos() + Vector2(0, -34)
		draw_rect(Rect2(tp - Vector2(16, 16), Vector2(32, 32)), Color(0.72, 0.1, 0.07))
		draw_rect(Rect2(tp - Vector2(16, 16), Vector2(32, 32)), Color(0.98, 0.9, 0.8), false, 2.0)
		draw_string(brush, tp + Vector2(-12, 10), "我", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.98, 0.92, 0.85))
		draw_line(tp + Vector2(0, 16), screen.token_pos() + Vector2(0, -16), Color(0.72, 0.1, 0.07), 3.0)
