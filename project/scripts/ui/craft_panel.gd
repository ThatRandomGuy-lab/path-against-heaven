class_name CraftPanel
extends Control
## DESIGN/39 B to E (L5): the workshop. Left: the three crafts, your grade and your recipes. Middle: the room with the game.
## Right: what the recipe needs, what you may expect, the buttons, and what came out of it.

signal closed

const DARK := Color(0.15, 0.1, 0.08)
const RED := Color(0.4, 0.12, 0.07)
const PALE := Color(0.33, 0.27, 0.21)
const GREEN := Color(0.12, 0.33, 0.16)
const LEFT_W := 470.0
const MID := Vector2(600, 820)
const RIGHT_W := 690.0

var life: Life
var craft := "alchemy"
var rid := ""
var left: VBoxContainer
var right: VBoxContainer
var room: PlaceView
var game: CraftGame
var tip: Label
var last := {}      # what came out just now
var auto := false   # tests: every game ends at once

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.parchment())
	panel.position = Vector2(24, 36)
	panel.custom_minimum_size = Vector2(1872, 1008)
	panel.size = Vector2(1872, 1008)
	add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 22)
	panel.add_child(hb)
	left = _scroll(hb, LEFT_W)
	var mid := VBoxContainer.new()
	mid.custom_minimum_size = Vector2(MID.x, 0)
	mid.add_theme_constant_override("separation", 10)
	hb.add_child(mid)
	var frame := Control.new()
	frame.custom_minimum_size = MID
	frame.clip_contents = true
	mid.add_child(frame)
	room = PlaceView.new()
	room.position = Vector2.ZERO
	room.size = MID
	frame.add_child(room)
	game = CraftGame.new()
	game.size = MID
	game.done.connect(_finished)
	frame.add_child(game)
	tip = _t("", mid, 20, PALE)
	right = _scroll(hb, RIGHT_W)

func _scroll(parent: Node, w: float) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(w + 12, 950)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(s)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(w, 0)
	v.add_theme_constant_override("separation", 8)
	s.add_child(v)
	return v

func open(l: Life, p_craft := "") -> void:
	life = l
	last = {}
	rid = ""
	if p_craft != "":
		craft = p_craft
	elif not bool(Craft.place(l, craft).ok):
		for x in Craft.CRAFTS:
			if bool(Craft.place(l, x).ok):
				craft = x
				break
	visible = true
	refresh()

func close_panel() -> void:
	game.on = false
	visible = false
	life.autosave()
	closed.emit()

func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if not game.on:
			close_panel()

func _btn(t: String, cb: Callable, parent: Node, off := false) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 54)
	b.add_theme_font_size_override("font_size", Ui.fs(19))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = off
	parent.add_child(b)
	return b

func _t(t: String, parent: Node, size := 20, col := DARK) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l

func _clear(n: Node) -> void:
	for ch in n.get_children():
		n.remove_child(ch)
		ch.queue_free()

# ---------------------------------------------------------------- the page
func refresh() -> void:
	_clear(left)
	_clear(right)
	var c := life.c
	var known := Craft.known(c, craft)
	if rid == "" or Craft.RECIPES[rid].craft != craft:
		rid = "" if known.is_empty() else known[0]
	room.show_place(Cast.data().places.get("craft_" + craft, {}))
	game.craft = craft
	game.visible = game.on
	tip.text = _tip()
	_left(known)
	if not Craft.knows_craft(c, craft):
		_first_lesson()
	elif rid != "":
		_recipe()
	_btn("Leave the workshop", close_panel, right, game.on).name = "leave"

func _tip() -> String:
	if not game.on:
		return ""
	return {"alchemy": "Hold the mouse button or the space bar to fan the fire. Keep the golden arrow inside the green band.", "forging": "Click or press space when the closing ring lies on the pale mark. Seven blows.",
		"talisman": "Lead the brush from one glowing point to the next, as fast as you can."}[craft]

func _left(known: Array) -> void:
	var c := life.c
	_t("Workshop", left, 32, RED)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	left.add_child(row)
	for x in Craft.CRAFTS:
		var b := _btn(Craft.NAME[x], func():
			craft = x
			rid = ""
			last = {}
			refresh(), row, game.on or x == craft)
		b.name = "craft_" + x
		b.add_theme_font_size_override("font_size", Ui.fs(17))
	if Craft.knows_craft(c, craft):
		var lv := Craft.level(c, craft)
		var xp := float(Craft.data(c).xp[craft])
		_t("You are %s." % Craft.with_article(craft, lv), left, 22)
		if lv < 9:
			var bar := ProgressBar.new()
			bar.custom_minimum_size = Vector2(LEFT_W, 16)
			bar.show_percentage = false
			bar.max_value = 1.0
			bar.value = (xp - Craft.LEVEL_XP[lv - 1]) / float(Craft.LEVEL_XP[lv] - Craft.LEVEL_XP[lv - 1])
			left.add_child(bar)
	var pl := Craft.place(life, craft)
	_t("You can work here: %s%s." % [pl.where, "" if int(pl.fee) == 0 else ", for a fee"] if pl.ok else "There is no place for this work here.", left, 18, GREEN if pl.ok else Color(0.5, 0.1, 0.05))
	if not known.is_empty():
		_t("Your recipes", left, 25, RED)
	for id in known:
		var r: Dictionary = Craft.RECIPES[id]
		var ready := Craft.blocked(life, id) == ""
		var b := _btn("%s\nGrade %d%s" % [Craft.out_name(id, c.form), int(r.lv), "" if ready else " · " + ("materials are missing" if not Craft.missing(life, id).is_empty() else "not now")], func():
			rid = id
			last = {}
			refresh(), left, game.on)
		b.name = "recipe_" + id
		Ui.with_icon(b, id)
		if id == rid:
			b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	var sc := Craft.scrolls(life).filter(func(s): return Craft.RECIPES[s[0]].craft == craft)
	if not sc.is_empty():
		_t("Recipes for sale here", left, 25, RED)
	for s in sc:
		var id: String = s[0]
		var poor: bool = (c.contribution if s[2] == "cp" else c.spirit_stones) < int(s[1])
		var b := _btn("%s (grade %d): %d %s" % [Craft.out_name(id, c.form), int(Craft.RECIPES[id].lv), int(s[1]), "contribution" if s[2] == "cp" else "spirit stones"], func():
			if Craft.buy_scroll(life, id):
				rid = id
				last = {}
				refresh(), left, poor or game.on)
		b.name = "buy_" + id
	if String(life.cave_here().get("kind", "")) == "own" and not craft in Craft.data(c).tools and Craft.knows_craft(c, craft):
		var tl: Array = Craft.TOOLS[craft]
		_btn("Put a %s into your %s: %d spirit stones" % [tl[0], life.dwelling(c.location), int(tl[1])], func():
			Craft.buy_tool(life, craft)
			refresh(), left, c.spirit_stones < int(tl[1]) or game.on).name = "tool"
	var have := Craft.MATS.keys().filter(func(m): return int(c.materials.get(m, 0)) > 0)
	if not have.is_empty():
		_t("In your bag", left, 25, RED)
		_t(", ".join(have.map(func(m): return "%s ×%d" % [m, int(c.materials[m])])), left, 18, PALE)

func _first_lesson() -> void:
	_t(Craft.NAME[craft], right, 32, RED)
	if last.has("text"):
		_t(last.text, right, 23)
		return
	_t({"alchemy": "A furnace, a fire and patience. Alchemists are rich, and everybody is polite to them: nobody knows when they will need a pill.",
		"forging": "Iron, fire and a strong back. A sword from the shop is a stranger. A sword you have forged knows your hand.",
		"talisman": "Paper, cinnabar and one breath. A talisman is a moment of your strength that you carry in your sleeve."}[craft], right, 23)
	var no := Craft.lesson_block(life, craft)
	var home: bool = life.c.sect != "" and life.c.location == Souls.SECTS.get(life.c.sect, "")
	_btn("Take the first lesson: three days, %s%s" % ["%d contribution" % int(Craft.LESSON.cp) if home else "%d spirit stones" % int(Craft.LESSON.stones), "" if no == "" else "  (%s)" % (no if no == "not here" else "not enough")], func():
		var said := Craft.lesson(life, craft)
		if said != "":
			last = {"text": said}
			life.autosave()
			var keep := last
			refresh()
			last = keep, right, no != "").name = "lesson"

func _recipe() -> void:
	var c := life.c
	var r: Dictionary = Craft.RECIPES[rid]
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	right.add_child(head)
	var ic := TextureRect.new()
	ic.texture = Ui.item_icon(rid)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(84, 84)
	head.add_child(ic)
	_t(Craft.out_name(rid, c.form), head, 32, RED)
	if last.has("q"):
		_result()
	_t(Gear.describe(rid) if Craft.is_gear(rid) else String((Cultivation.HUB_ITEMS.get(rid, {}) as Dictionary).get("desc", "Carried in the pouch, for battle.")), right, 20, PALE)
	_t("Grade %d · %d day%s · gives %d%s" % [int(r.lv), int(r.days), "" if int(r.days) == 1 else "s", int(r.n), "" if Craft.fee(life, rid) == 0 else " · room %d spirit stones" % Craft.fee(life, rid)], right, 20)
	_t("Materials", right, 25, RED)
	for m in r.mats:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		right.add_child(line)
		var mi := TextureRect.new()
		mi.texture = Ui.item_icon(m)
		mi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mi.custom_minimum_size = Vector2(40, 40)
		line.add_child(mi)
		var have := Craft.have(life, m)
		_t("%s: %d of %d%s" % [m, have, int(r.mats[m]), "" if have >= int(r.mats[m]) else "   %s" % _where(m)], line, 20, GREEN if have >= int(r.mats[m]) else Color(0.5, 0.1, 0.05))
	var o := Craft.odds(life, rid)
	var parts := []
	for i in 5:
		if o[i] >= 0.02:
			parts.append("%s %d%%" % [Craft.QUALITY[i], roundi(o[i] * 100)])
	_t("If you trust your hands: %s." % ", ".join(parts), right, 20, Color(0.24, 0.13, 0.38))
	_t("Good play makes it better, and an excellent %s." % ("piece receives a name" if Craft.is_gear(rid) else "pill has a halo and works half as strong again" if craft == "alchemy" else "talisman brings one more"), right, 18, PALE)
	var no := Craft.blocked(life, rid)
	if no != "":
		_t("Not now: %s." % no, right, 21, Color(0.5, 0.1, 0.05))
	_btn({"alchemy": "Tend the fire yourself", "forging": "Take the hammer yourself", "talisman": "Take the brush yourself"}[craft], _play, right, no != "" or game.on).name = "play"
	_btn("Trust your hands", func(): _make(-1.0), right, no != "" or game.on).name = "trust"

## Where a material comes from, in a few words.
func _where(m: String) -> String:
	var wild := Nature.FIELDS.keys().filter(func(x): return Nature.FIELDS[x].has(m)).map(func(x): return WorldMap.loc(x).name)
	if not wild.is_empty():
		return "(%s)" % ", ".join(wild.slice(0, 2))
	return "(markets)" if Craft.MATS.has(m) and Craft.MATS[m][1] == "paper" else "(beast kings)" if m == "King's Core" else "(beasts)"

func _play() -> void:
	last = {}
	game.start(craft, float(int(Craft.RECIPES[rid].lv) - Craft.level(life.c, craft)), life.rng.randi())
	refresh()
	if auto:
		game._end(0.7)

func _finished(score: float) -> void:
	_make(score)

func _make(score: float) -> void:
	last = Craft.make(life, rid, score)
	Sound.outcome(int(last.get("q", 0)) > 0)
	life.autosave()
	refresh()

func _result() -> void:
	var q := int(last.q)
	_t(String(last.text), right, 23, [Color(0.5, 0.1, 0.05), PALE, DARK, GREEN, Color(0.5, 0.3, 0.02)][q])
	if String(last.uid) == "" or q < 4 or bool(last.get("named", false)):
		return
	_t("Such a piece wants a name.", right, 22, RED)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	right.add_child(row)
	var ed := LineEdit.new()
	ed.max_length = 28
	ed.text = Craft.suggest(last.uid, life.rng)
	ed.custom_minimum_size = Vector2(330, 54)
	ed.add_theme_font_size_override("font_size", Ui.fs(22))
	ed.name = "piece_name"
	row.add_child(ed)
	_btn("Another idea", func(): ed.text = Craft.suggest(last.uid, life.rng), row)
	_btn("Give it this name", func():
		Craft.give_name(life, last.uid, ed.text)
		last["named"] = true
		life.autosave()
		refresh(), row).name = "name_it"
