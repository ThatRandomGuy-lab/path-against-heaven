class_name HomeMap
extends HBoxContainer
## M1b.3 part B (DESIGN/19 §3): creation's page 2. The painted eastern Liufang with the six homes on it, and beside it
## what the picked one is like: danger, stones, Qi, the nearest open hunting ground, the nearest sect.

signal picked(home: String)

const MAP_SIZE := Vector2(898, 617)   # the world map's proportions (1286 × 884)
const DANGER_COL := {"Low": Color(0.12, 0.36, 0.2), "Medium": Color(0.52, 0.32, 0.04), "High": Color(0.6, 0.1, 0.06)}
const INK := Color(0.15, 0.1, 0.08)
const SOFT := Color(0.35, 0.28, 0.2)

var home := ""
var btns := {}               # home id -> its name plate on the map
var panel_text: VBoxContainer
var art: TextureRect

class Pins extends Control:
	var owner_map: HomeMap
	func _draw() -> void:
		var brush: Font = UiTheme.brush_font()
		# the three sects, small: where the examinations are held
		for id in WorldMap.LOCATIONS:
			if String(WorldMap.LOCATIONS[id].kind) == "sect":
				var p := HomeMap.at(id)
				draw_circle(p, 15, Color(0.55, 0.16, 0.12))
				draw_string(brush, p + Vector2(-10, 9), "宗", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(0.98, 0.95, 0.88))
				var f := UiTheme.body_font()
				var n := String(WorldMap.LOCATIONS[id].name)
				var fs := Ui.fs(14)
				var w := f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var q := Vector2(clampf(p.x - w / 2.0, 4.0, size.x - w - 4.0), p.y + 18 + fs)
				draw_rect(Rect2(q.x - 6, q.y - f.get_ascent(fs), w + 12, f.get_height(fs)), Color(0.97, 0.93, 0.83, 0.88))
				draw_string(f, q, n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.32, 0.04, 0.03))
		for id in Cultivation.HOMES:
			var on: bool = owner_map.home == id
			var h := HomeMap.at(id)
			if on:
				draw_circle(h, 25, Color(1, 0.86, 0.4, 0.55))
			draw_circle(h, 17, Color(0.72, 0.1, 0.07) if on else Color(0.3, 0.2, 0.12))
			draw_arc(h, 17, 0, TAU, 32, Color(1, 0.88, 0.55), 3.0, true)
			draw_string(brush, h + Vector2(-11, 9), "我" if on else "家", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color(1, 0.97, 0.9))

static func at(id: String) -> Vector2:
	return Vector2(WorldMap.loc(id).pos) * MAP_SIZE

func _init() -> void:
	add_theme_constant_override("separation", 26)
	var map := TextureRect.new()
	map.texture = load("res://art/map/liufang_east.jpg")
	map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode = TextureRect.STRETCH_SCALE
	map.custom_minimum_size = MAP_SIZE
	map.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(map)
	var pins := Pins.new()
	pins.owner_map = self
	pins.size = MAP_SIZE
	pins.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map.add_child(pins)
	for id in Cultivation.HOMES:
		var b := Button.new()
		b.text = String(Cultivation.HOMES[id].name)
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", Ui.fs(17))
		b.pressed.connect(func(): picked.emit(id))
		map.add_child(b)
		var place := func():   # beside its marker, inside the map
			var p := at(id)
			var sz := b.get_combined_minimum_size()
			b.size = sz
			b.position = Vector2(p.x + 26.0 if p.x + 30.0 + sz.x < MAP_SIZE.x else p.x - 26.0 - sz.x, p.y - sz.y / 2.0)
		b.minimum_size_changed.connect(place)
		b.ready.connect(place)
		btns[id] = b
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 6)
	add_child(side)
	art = TextureRect.new()
	art.custom_minimum_size = Vector2(0, clampf(200.0 - (GameSettings.text_scale - 1.4) * 250.0, 60.0, 200.0))   # bigger text needs the room
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.clip_contents = true
	side.add_child(art)
	panel_text = VBoxContainer.new()
	panel_text.add_theme_constant_override("separation", 4)
	side.add_child(panel_text)

## Left and right arrows step through the homes from west to east.
func _unhandled_key_input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or not ev.is_pressed():
		return
	var step := int(ev.is_action_pressed("ui_right", true)) - int(ev.is_action_pressed("ui_left", true))
	if step == 0:
		return
	var ids: Array = Cultivation.HOMES.keys()
	ids.sort_custom(func(a, b): return at(a).x < at(b).x)
	picked.emit(ids[posmod(ids.find(home) + step, ids.size())])
	get_viewport().set_input_as_handled()

## The closest hunting ground open to someone without a sect: {name, days, beast}.
static func nearest_ground(id: String) -> Dictionary:
	var best := {}
	for g in CombatWorld.GROUNDS:
		var loc := Life.ground_location(String(g))
		if loc == "" or WorldMap.LOCATIONS[loc].has("members"):
			continue
		var r := WorldMap.route(id, loc)
		if not r.is_empty() and (best.is_empty() or int(r.days) < int(best.days)):
			best = {"name": String(WorldMap.loc(loc).name), "days": int(r.days), "beast": String(MissionHall.BEAST_NAME[CombatWorld.GROUNDS[g].pop[0][0]])}
	return best

## What the panel says about a home, line by line: [text, colour, size].
static func facts(id: String) -> Array:
	var h: Dictionary = Cultivation.HOMES[id]
	var L: Dictionary = WorldMap.loc(id)
	var out := [[String(h.blurb), INK, 18], ["Danger: %s" % h.danger, DANGER_COL[h.danger], 18],
		["You start with %d spirit stones and a small room (Qi\u00a0%.1f). Around it: Qi\u00a0%.1f." % [int(h.stones), WorldMap.START_CAVE_QI, float(L.qi)], INK, 17]]
	var g := nearest_ground(id)
	if not g.is_empty():
		out.append(["Hunting: %s, %d days away (mostly %s)." % [g.name, g.days, g.beast], INK, 17])
	if String(h.sect) == "":
		out.append(["No sect holds this city.", INK, 17])
	else:
		out.append(["Nearest sect: %s, %d days away." % [WorldMap.loc(String(h.sect)).name, int(WorldMap.route(id, String(h.sect)).days)], INK, 17])
	return out

func show_home(id: String) -> void:
	home = id
	for k in btns:
		btns[k].button_pressed = k == id
	var kind := String(WorldMap.loc(id).kind)
	art.texture = load("res://art/backdrops/%s.jpg" % kind) if ResourceLoader.exists("res://art/backdrops/%s.jpg" % kind) else null
	for ch in panel_text.get_children():
		panel_text.remove_child(ch)
		ch.queue_free()
	panel_text.add_child(Ui.label(String(Cultivation.HOMES[id].name), 30))
	var R: Dictionary = WorldMap.REGIONS[WorldMap.loc(id).region]
	panel_text.add_child(Ui.label("%s (%s)" % [R.name, R.zh], 17, SOFT))
	for f in facts(id):
		var l := Ui.label(f[0], f[2], f[1])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(500, 0)
		panel_text.add_child(l)
	get_child(0).get_child(0).queue_redraw()
