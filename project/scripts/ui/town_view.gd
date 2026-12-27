class_name TownView
extends Control
## The town as one picture (DESIGN/21 L1.7): buildings light up with their name under the mouse and open their menu.
## `chosen` gives the spot's id. Also shows a wild place: the same picture-with-spots without buildings.

signal chosen(id: String)
signal pressed(action: String)

const BAR := [["Cultivate", "hub"], ["People", "people"], ["Character (C)", "character"], ["Techniques", "techniques"], ["Tasks", "tasks"], ["Journal", "journal"], ["World map", "map"], ["Settings", "settings"], ["Save & menu", "menu"]]
const LIT := Color(1.2, 1.15, 1.02)

var loc := ""
var wild := false
var district := ""      # which picture of a city; "" in a village
var tabs: HBoxContainer
var pic: TextureRect
var scene: PlaceView   # DESIGN/41: a town whose ground is put together from the scene kit (data/places.json, "scene": name)
var front: PlaceView   # and the air in front of its houses: mist, smoke, light
var world_box: Node2D
var hits: Control
var tag: PanelContainer
var tag_label: Label
var top: Label
var stats: Label
var notes: VBoxContainer
var bar: HBoxContainer
var _built := ""

func _init() -> void:
	size = Ui.STAGE
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP   # nothing behind the picture can be clicked
	pic = TextureRect.new()
	pic.size = Ui.STAGE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pic)
	scene = _place()
	world_box = Node2D.new()
	add_child(world_box)
	front = _place()
	var shade := PlaceView.edge_shade()
	shade.size = Ui.STAGE
	add_child(shade)
	add_to_group("place_views")   # the setting "moving pictures"
	hits = Control.new()
	hits.size = Ui.STAGE
	hits.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hits)
	# a slim strip on top: the place, the date and you
	var card := _panel(Vector2(16, 10))
	card.custom_minimum_size = Vector2(1888, 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	card.add_child(row)
	top = Ui.label("", 30, Color(1.0, 0.93, 0.75))
	row.add_child(top)
	stats = Ui.label("", 18, Color(0.95, 0.91, 0.82))
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(stats)
	# top right: anything special here today (letters, tasks, the peddler)
	notes = VBoxContainer.new()
	notes.position = Vector2(1360, 84)
	notes.custom_minimum_size = Vector2(544, 0)
	notes.add_theme_constant_override("separation", 6)
	add_child(notes)
	tabs = HBoxContainer.new()   # the districts of a city
	tabs.position = Vector2(16, 84)
	tabs.add_theme_constant_override("separation", 8)
	add_child(tabs)
	bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	bar.position = Vector2(16, 1004)
	bar.custom_minimum_size = Vector2(1888, 62)
	add_child(bar)
	for b in BAR:
		_button(b[0], func(): pressed.emit(b[1]), bar).name = "bar_" + b[1]
	tag = _panel(Vector2.ZERO)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_label = Ui.label("", 28, Color(1.0, 0.93, 0.75))
	tag.add_child(tag_label)
	tag.visible = false

func _place() -> PlaceView:
	var v := PlaceView.new()
	v.size = Ui.STAGE
	add_child(v)
	return v

func _move_again() -> void:
	for n in world_box.get_children():
		if n.has_meta("part"):
			PlaceView.move_all(n)

func _panel(at: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := Ui.slim_panel()
	p.add_theme_stylebox_override("panel", sb)
	p.position = at
	add_child(p)
	return p

func _button(text: String, cb: Callable, parent: Control) -> Button:
	var b := Ui.button(text, cb)
	b.toggle_mode = false
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 62)
	b.add_theme_font_size_override("font_size", Ui.fs(18))
	# The fixed bottom row allocates more width to long labels at large text sizes.
	if parent != bar:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Ui.slim(b, parent == bar and text == "Cultivate")
	parent.add_child(b)
	return b

## Bring the picture up to date. `extra` = [[text, Callable], ...]: what else this place offers today.
func update(life: Life, extra: Array) -> void:
	loc = life.c.location
	var ds := Town.districts(loc)
	if not district in ds:
		district = "" if ds.is_empty() else ds[0]
	var burned := World.burned(life, loc)
	var cause := TownVoices.cause(life)
	var key := "%s|%s|%s|%s|%s" % [loc, district, wild, burned, cause]
	if key != _built:
		_built = key
		_build(burned, cause)
	(bar.get_node("bar_tasks") as Button).text = Tasks.label(life)
	top.text = String(Town.data(loc).wild.name) if wild else String(life.here().get("name", ""))
	stats.text = "%s · Age %d · %s · %d spirit stones%s" % [Life.date_text(life.c.day), floori(life.c.age_years()), life.c.label(), life.c.spirit_stones,
		" · Injured: %d days left" % ceili(life.c.injury_days) if life.c.injury_days > 0.0 else ""]
	# one line at every text size: only the longest line at the biggest text gets a little smaller
	var px := Ui.fs(18 * 1.1)
	var room := 1830.0 - top.get_minimum_size().x
	var wide := UiTheme.body_font().get_string_size(stats.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	stats.add_theme_font_size_override("font_size", floori(px * minf(1.0, room / maxf(wide, 1.0))))
	notes.position.y = 28.0 + maxf(top.get_minimum_size().y, stats.get_minimum_size().y) + 14.0
	for ch in notes.get_children():
		notes.remove_child(ch)
		ch.queue_free()
	if not wild:
		for e in extra:
			_button(e[0], e[1], notes)
	for ch in tabs.get_children():
		tabs.remove_child(ch)
		ch.queue_free()
	for i in ds.size():
		var t := _button(Town.view(loc, ds[i]).name, go.bind(ds[i], life, extra), tabs)
		t.name = "district_" + String(ds[i])
		t.toggle_mode = true
		t.set_pressed_no_signal(ds[i] == district)
		t.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		t.autowrap_mode = TextServer.AUTOWRAP_OFF
		t.custom_minimum_size = Vector2(190, 54)
	tabs.position = Vector2(162, notes.position.y)   # beside your portrait
	tabs.visible = not wild and not ds.is_empty()
	bar.visible = not wild
	tag.visible = false

## Walk to another district: another picture, no time passes.
func go(id: String, life: Life, extra: Array) -> void:
	district = id
	update(life, extra)

## The n-th district (keys 1 to 3).
func step(n: int) -> void:
	if n < tabs.get_child_count():
		(tabs.get_child(n) as Button).pressed.emit()

## A recipe has besides "layers": "stand" (parts between the houses, sorted by their foot), "front" (in front of everything)
## and "when" {cause: layers in front while it lasts} (TownVoices.cause).
func _build(burned: bool, cause := "") -> void:
	var d := Town.data(loc) if wild else Town.view(loc, district)
	var recipe: Dictionary = Cast.data().places.get(String((d.wild if wild else d).get("scene", "")), {})
	pic.texture = load(WorldMap.picture(loc) if not recipe.is_empty() else d.wild.art if wild else d.art)   # also what is behind a wide window
	scene.visible = not recipe.is_empty()
	scene.show_place(recipe)
	var air := recipe if not recipe.is_empty() else d   # a painted ground may have its own mist and light
	front.show_place({"wide": true, "layers": air.get("front", []) + (air.get("when", {}) as Dictionary).get(cause, [])})
	for ch in world_box.get_children() + hits.get_children():   # not free(): one of them may be the button just clicked
		ch.get_parent().remove_child(ch)
		ch.queue_free()
	if wild:
		for id in d.wild.spots:
			_hit(id, d.wild.spots[id][0], d.wild.spots[id][1], null)
		return
	world_box.y_sort_enabled = true   # what stands further down the picture is in front
	for l in air.get("stand", []):
		var spot := Node2D.new()
		spot.set_meta("part", true)
		spot.position = Vector2(l.at[0], l.at[1])
		world_box.add_child(spot)
		PlaceView.lay(spot, (l as Dictionary).merged({"at": [0, 0]}, true), world_box.get_child_count())
	var decor := []
	for e in d.get("decor", []):   # a fifth number: so many of them side by side, as wide as they are
		for i in (int(e[4]) if (e as Array).size() > 4 else 1):
			decor.append([e[0], float(e[1]) + i * (float(Building.meta(String(e[0]).get_slice("/", 0), String(e[0]).get_slice("/", 1)).size[0]) * float(e[3]) if i > 0 else 0.0), e[2], e[3]])
	for e in decor:
		var it := Building.new()
		world_box.add_child(it)
		if String(e[0]).begins_with("plan:"):
			it.build(Building.PLANS[String(e[0]).substr(5)])
		else:
			it._piece(e[0], Vector2.ZERO)
		it.position = Vector2(e[1], e[2])
		it.scale = Vector2(e[3], e[3])
	for s in d.spots:
		var b: Building = null
		var r: Rect2 = d.get("area", {}).get(s[0], Rect2())
		if s[1] != "":
			var sh := Polygon2D.new()   # a soft shadow on the ground
			var half := float(Building.PLANS[s[1]].get("half", Building.BAY * (Building.PLANS[s[1]].get("bays", [0, 0, 0]) as Array).size() * 0.5 + 40.0)) * float(s[4])
			sh.polygon = PackedVector2Array([Vector2(-half, -16), Vector2(half, -16), Vector2(half + 26, 5), Vector2(half - 14, 15), Vector2(-half + 34, 15), Vector2(-half + 6, 3)])
			sh.color = Color(0.1, 0.12, 0.05, 0.28)
			sh.position = Vector2(s[2], s[3] - 0.5)
			world_box.add_child(sh)
			b = Building.new()
			world_box.add_child(b)
			b.build(Building.PLANS[s[1]])
			b.position = Vector2(s[2], s[3])
			b.scale = Vector2(s[4], s[4])
			b.modulate = _base(burned, s[0])
			r = _bounds(b)
		_hit(s[0], Town.place_name(loc, s[0]) + (" · burned, closed" if burned and s[0] in Town.shut(loc) else ""), r, b)

func _base(burned: bool, id: String) -> Color:
	return Color(0.45, 0.4, 0.38) if burned and id != "gate" else Color.WHITE

static func _bounds(b: Building) -> Rect2:
	var r := Rect2()
	for s in b.get_children():
		if s is Sprite2D:
			var q: Rect2 = b.transform * (s.transform * s.get_rect())
			r = q if r.size == Vector2.ZERO else r.merge(q)
	return r

func _hit(id: String, title: String, r: Rect2, b: Building) -> void:
	var h := Button.new()
	h.name = "spot_" + id
	h.flat = true
	h.focus_mode = Control.FOCUS_NONE
	h.position = r.position
	h.size = r.size
	h.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		h.add_theme_stylebox_override(st, empty)
	var glow: Panel = null
	if b == null:   # an area without a building gets a soft frame instead
		glow = Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 0.95, 0.75, 0.16)
		sb.border_color = Color(1, 0.95, 0.75, 0.75)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(18)
		glow.add_theme_stylebox_override("panel", sb)
		glow.size = r.size
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.visible = false
		h.add_child(glow)
	var base := b.modulate if b else Color.WHITE
	h.mouse_entered.connect(func(): _light(b, glow, base, true, title, r))
	h.mouse_exited.connect(func(): _light(b, glow, base, false, title, r))
	h.pressed.connect(func(): chosen.emit(id))
	hits.add_child(h)

func _light(b: Building, glow: Panel, base: Color, on: bool, title: String, r: Rect2) -> void:
	if b:
		b.modulate = base * LIT if on else base
	if glow:
		glow.visible = on
	tag.visible = on
	if on:
		tag_label.text = title
		tag.reset_size()
		tag.position = Vector2(clampf(r.get_center().x - tag.size.x * 0.5, 8.0, Ui.STAGE.x - tag.size.x - 8.0), maxf(8.0, r.position.y - tag.size.y - 6.0))
