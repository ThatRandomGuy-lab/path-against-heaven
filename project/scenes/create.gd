extends Control
## Character creation as five step pages (M1b.2c 1.7, DESIGN/15 §2.4):
##   1 Name and gender · 2 Start (four painted cards) · 3 Root (Fate: the root-testing ceremony, or Choice) ·
##   4 Talents and attributes (Fate tablets, or the Choice point shop and attribute placing) ·
##   5 Difficulty, death mode and save slot, beside a summary of the whole build.
## Back and Next stay visible on every page (Back on page 1 returns to the menu; Next on page 5 is "Begin this
## life"). Next is disabled with a reason while the page is invalid. Pages 3–5 show a "Your life" sidebar.
## Fate: separate rerolls (root 3, physique 2, bone 2, eyes 1) and +5 hidden Fortune. Choice: the 12-point budget
## from Creation (scripts/core/creation.gd); leftover points become 3 attribute points each (cap 25 at birth).
## Starts give no stats. Pages and the sidebar sit in scroll areas, so no text size can push them over the
## buttons (render_creation.gd and render_screens.gd check Small to Large text at 1920×1080 and 2520×1080 for overflow).

var rng := RandomNumberGenerator.new()
var start := "qingxu"
var root_mode := "fate"
var root := {}
var talents := {"physique": {}, "bone": {}, "eye": {}}
var attrs := {}
var rerolls := {"root": 3, "physique": 2, "bone": 2, "eye": 1}
const REROLLS := {"root": 3, "physique": 2, "bone": 2, "eye": 1}
var chosen := {}            # Choice mode: element -> true
var choice_talent := {"physique": "", "bone": "", "eye": ""}
var placement := {}         # Choice mode: attribute -> placed attribute points
var difficulty := "cultivator"
var death_mode := "choose"
var gender := "male"
var slot := "life1"
var page := 0

const STEPS := ["Name", "Start", "Root", "Talents", "Begin"]
const PAGE_TITLES := ["Who are you?", "Where does your story begin?", "Your spiritual root", "Talents and attributes", "The last choices"]
## M1b.2c 2.9: the four start cards (painted scenes, not the hero).
const START_ART := {"qingxu": "res://art/cards/start_qingxu.jpg", "xuanji": "res://art/cards/start_xuanji.jpg",
	"xuesha": "res://art/cards/start_xuesha.jpg", "wanderer": "res://art/cards/start_wanderer.jpg"}
const DIFFS := [["mortal", "Mortal", "Soft lifespan, gentler tribulations."],
	["cultivator", "Cultivator", "The main mode: a hard lifespan."],
	["heaven", "Heaven-Defier", "Permanent death, one ironman save."]]
const DEATHS := [["choose", "Choose at death"], ["legacy", "Continue as an heir"], ["restart", "Restart a new life"]]
const INK := Color(0.15, 0.1, 0.08)
const LIGHT := Color(0.97, 0.93, 0.84)

var surname_edit: LineEdit
var given_edit: LineEdit
var random_name_btn: Button
var name_auto := true        # the boxes hold the default or a rolled name (it follows the gender)
var _fallback_name := {}     # the name used while both boxes are empty (kept, so sidebar and new life agree)
var choice_used := false     # Choice mode was visited: a Fate re-roll must not change its base attributes
var choice_base := {}        # Choice's base attributes once a Fate re-roll has replaced the rolled ones
var gender_btns := {}
var portrait: TextureRect
var start_btns := {}
var stone: RootStone
var tablets := {}
var reroll_btns := {}
var mode_btns := {}
var choice_section: VBoxContainer
var el_box: GridContainer    # Choice: the five plain elements
var fu_box: GridContainer    # Choice: the seven fusions
var root_hint: Label
var talent_pick := {}        # kind -> OptionButton (Choice)
var talent_ids := {}         # kind -> Array of ids in the dropdown ("" first)
var attr_rows := {}          # attribute -> {"val": Label, "minus": Button, "plus": Button}
var attr_note: Label
var attr_grid: GridContainer
var attr_head: Label   # the sidebar's "Birth attributes" (page 4 shows them itself)
var diff_btns := {}
var death_btns := {}
var slot_btns := {}
var summary: RichTextLabel
var info: Label
var attr_label: RichTextLabel
var sidebar: ScrollContainer
var page_scroll: ScrollContainer
var pages: Array = []
var step_btns: Array = []
var status: Label
var back_btn: Button
var next_btn: Button
var begin_btn: Button
var _seen := {}              # pages already shown (the ceremony plays the first time)

func _ready() -> void:
	rng.randomize()
	Controls.ensure()
	var bg: ColorRect = Ui.fill(ColorRect.new())
	bg.color = Color(0.1, 0.1, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	if ResourceLoader.exists("res://art/ui/create_bg.jpg"):
		var art: TextureRect = Ui.fill(TextureRect.new())
		art.texture = load("res://art/ui/create_bg.jpg")
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(art)
		var shade: ColorRect = Ui.fill(ColorRect.new())
		shade.color = Color(0, 0, 0, 0.3)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(shade)
	var title := _outlined(Ui.label("A New Life", 56, Color(1, 0.94, 0.8)), 10)
	title.position = Vector2(70, 26)
	add_child(title)
	# ---- the step bar: jump back to any page, or forward while every page before it is valid
	var steps := HBoxContainer.new()
	steps.position = Vector2(560, 34)
	steps.add_theme_constant_override("separation", 8)
	add_child(steps)
	for i in STEPS.size():
		var sb := Ui.button("%d  %s" % [i + 1, STEPS[i]], func(): _go(i))
		sb.custom_minimum_size = Vector2(252, 60)
		sb.clip_text = true
		sb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		steps.add_child(sb)
		step_btns.append(sb)
	# ---- the parchment: the page (scrolls if a large text size needs it) and the "Your life" sidebar
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.parchment())
	panel.position = Vector2(30, 108)
	panel.custom_minimum_size = Vector2(1860, 832)
	panel.size = panel.custom_minimum_size
	add_child(panel)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 24)
	panel.add_child(split)
	page_scroll = _scroll()
	page_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(page_scroll)
	var stack := MarginContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_scroll.add_child(stack)
	for i in STEPS.size():
		var pv := VBoxContainer.new()
		pv.add_theme_constant_override("separation", 12)
		pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pv.add_child(Ui.label(PAGE_TITLES[i], 34))
		stack.add_child(pv)
		pages.append(pv)
	sidebar = _scroll()
	sidebar.custom_minimum_size = Vector2(600, 0)
	split.add_child(sidebar)
	_build_sidebar()
	_build_identity(pages[0])
	_build_starts(pages[1])
	_build_root(pages[2])
	_build_talents(pages[3])
	_build_final(pages[4])
	# ---- bottom bar: Back, the reason line, Next / Begin
	back_btn = _big_btn("Back", _back, Vector2(240, 80))
	back_btn.position = Vector2(30, 950)
	add_child(back_btn)
	next_btn = _big_btn("Next", _next, Vector2(240, 80))
	next_btn.position = Vector2(1650, 950)
	add_child(next_btn)
	begin_btn = _big_btn("Begin this life", _begin, Vector2(460, 80))
	begin_btn.position = Vector2(1430, 950)
	add_child(begin_btn)
	status = _outlined(Ui.label("", 18, LIGHT), 5)
	status.position = Vector2(300, 944)
	status.size = Vector2(1100, 100)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status.clip_text = true
	add_child(status)
	_roll_all()
	_set_start("qingxu")
	_go(0)
	Ui.fit_stage(self)

# ---------------------------------------------------------------- building blocks
func _outlined(l: Label, w: int) -> Label:
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02, 0.9))
	l.add_theme_constant_override("outline_size", w)
	return l

func _scroll() -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return s

func _big_btn(t: String, cb: Callable, sz: Vector2) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = sz
	b.add_theme_font_size_override("font_size", Ui.fs(26))
	b.pressed.connect(cb)
	return b

func _small_btn(t: String, cb: Callable) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 44)
	b.add_theme_font_size_override("font_size", Ui.fs(18))
	return b

## A toggle button whose text wraps (cards, modes, slots): its height follows its text at any text size.
func _choice_btn(t: String, w: float, cb: Callable, font := 19) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.text = t
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(w, 64)
	b.add_theme_font_size_override("font_size", Ui.fs(font))
	b.pressed.connect(cb)
	return b

func _wrap(t: String, size: int, w: float, col := INK) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(w, 0)
	return l

func _row(sep := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

# ---------------------------------------------------------------- page 1: name and gender
func _build_identity(pv: VBoxContainer) -> void:
	var row := _row(40)
	pv.add_child(row)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiTheme._flat(Color(0.12, 0.08, 0.06), Color(0.75, 0.6, 0.3), 2, 3, 4.0))
	row.add_child(frame)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(500, 640)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	frame.add_child(portrait)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	var names := _row(20)
	col.add_child(names)
	surname_edit = _name_box(names, "Surname", "Lin")
	given_edit = _name_box(names, "Given name", "Mo")
	surname_edit.focus_next = surname_edit.get_path_to(given_edit)
	given_edit.focus_previous = given_edit.get_path_to(surname_edit)
	random_name_btn = _small_btn("Random name", _random_name)
	random_name_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(random_name_btn)
	col.add_child(Ui.label("Gender", 24))
	var grow := _row()
	col.add_child(grow)
	for g in ["male", "female"]:
		var b := _choice_btn(g.capitalize(), 220, func(): _set_gender(g), 22)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		grow.add_child(b)
		gender_btns[g] = b
	col.add_child(_wrap("Every life begins at fifteen or sixteen: a mortal youth on the first rung of Qi Condensation. (Portrait art comes in a later art pass.)", 19, 900))

## One labelled name box; typing in it makes the name yours (the gender no longer changes it).
func _name_box(row: HBoxContainer, title: String, text: String) -> LineEdit:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	row.add_child(v)
	v.add_child(Ui.label(title, 24))
	var e := LineEdit.new()
	e.text = text
	e.max_length = 12
	e.custom_minimum_size = Vector2(420, 70)
	e.add_theme_font_size_override("font_size", Ui.fs(26))
	e.text_changed.connect(func(_t):
		name_auto = false
		_refresh())
	v.add_child(e)
	return e

func _random_name() -> void:
	var n := CharNames.random(gender, rng, String(_full_name()))
	surname_edit.text = n.surname
	given_edit.text = n.given
	name_auto = true
	_refresh()

func _set_gender(g: String) -> void:
	if g != gender:
		gender = g
		_fallback_name = {}
		if name_auto:   # an untouched default or rolled name follows the gender; the surname stays
			var was := given_edit.text
			if was in ["Mo", "Xue"]:
				given_edit.text = "Xue" if g == "female" else "Mo"
			else:
				given_edit.text = CharNames.given_name(g, rng, was)
	_refresh()

## Trimmed, single spaces, first letter capital.
static func _tidy(s: String) -> String:
	var out := " ".join(s.split(" ", false)).strip_edges()
	return out if out == "" else out[0].to_upper() + out.substr(1)

## {surname, given} as the new life will have them: one box may be empty; both empty gives a random name.
func _name_parts() -> Dictionary:
	var s := _tidy(surname_edit.text) if surname_edit else "Lin"
	var g := _tidy(given_edit.text) if given_edit else "Mo"
	if s == "" and g == "":
		if _fallback_name.is_empty():
			_fallback_name = CharNames.random(gender, rng)
		return _fallback_name
	return {"surname": s, "given": g}

func _full_name() -> String:
	var n := _name_parts()
	return ("%s %s" % [n.surname, n.given]).strip_edges()

# ---------------------------------------------------------------- page 2: the four start cards
func _build_starts(pv: VBoxContainer) -> void:
	pv.add_child(_wrap("Your start decides where your story begins, not how strong you are.", 19, 1700))
	var row := _row(20)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(row)
	for st_id in ["qingxu", "xuanji", "xuesha", "wanderer"]:
		var d: Dictionary = Cultivation.STARTS[st_id]
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(410, 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _set_start(st_id))
		row.add_child(b)
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 12
		v.offset_top = 12
		v.offset_right = -12
		v.offset_bottom = -12
		v.add_theme_constant_override("separation", 8)
		b.add_child(v)
		var art := TextureRect.new()
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.custom_minimum_size = Vector2(0, 200)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		if ResourceLoader.exists(START_ART[st_id]):
			art.texture = load(START_ART[st_id])
		v.add_child(art)
		var nm := Ui.label(String(d.name), 21, Color(1, 0.9, 0.62))
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(nm)
		var bl := Ui.label(String(d.blurb), 16, LIGHT)
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(bl)
		var facts := Ui.label("%s · %d spirit stones" % [String(d.sect) if String(d.sect) != "" else "No sect", int(d.stones)], 16, Color(0.9, 0.82, 0.62))
		facts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(facts)
		for l in v.get_children():
			(l as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		# the card grows with its text (a Button does not size to its children)
		var fit := func(): b.custom_minimum_size.y = v.get_combined_minimum_size().y + 24
		v.minimum_size_changed.connect(fit)
		fit.call_deferred()
		start_btns[st_id] = b

## The card's visible text (name, blurb, facts), for tests and tooltips.
func card_text(st_id: String) -> String:
	var out := ""
	var b: Button = start_btns.get(st_id)
	if b == null:
		return out
	for l in b.get_child(0).get_children():
		if l is Label:
			out += String((l as Label).text) + "\n"
	return out

## M1b.2c: the start only changes where your story begins; the roll happens once (and on rerolls).
func _set_start(s: String) -> void:
	start = s
	for k in start_btns:
		start_btns[k].button_pressed = k == s
	_refresh()

# ---------------------------------------------------------------- page 3: the root
func _build_root(pv: VBoxContainer) -> void:
	var mrow := _row(16)
	pv.add_child(mrow)
	mode_btns["fate"] = _choice_btn("Fate: the Testing Stone decides\n+5 hidden Fortune · rerolls", 0, func(): _set_mode("fate"))
	mode_btns["choice"] = _choice_btn("Choice: spend 12 points\nLeftovers become attributes", 0, func(): _set_mode("choice"))
	for k in mode_btns:
		mode_btns[k].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mrow.add_child(mode_btns[k])
	var srow := _row(18)
	pv.add_child(srow)
	stone = RootStone.new()
	stone.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	srow.add_child(stone)
	var scol := VBoxContainer.new()
	scol.add_theme_constant_override("separation", 10)
	scol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srow.add_child(scol)
	reroll_btns["root"] = _small_btn("Reroll root", func(): _reroll("root"))
	reroll_btns["root"].size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	scol.add_child(reroll_btns["root"])
	choice_section = VBoxContainer.new()
	choice_section.add_theme_constant_override("separation", 2)
	scol.add_child(choice_section)
	choice_section.add_child(Ui.label("Elements", 21))
	el_box = GridContainer.new()
	el_box.columns = 3
	el_box.add_theme_constant_override("h_separation", 18)
	el_box.add_theme_constant_override("v_separation", 0)
	choice_section.add_child(el_box)
	choice_section.add_child(Ui.label("Fusions (one, not beside its parents)", 21))
	fu_box = GridContainer.new()
	fu_box.columns = 2
	fu_box.add_theme_constant_override("h_separation", 18)
	fu_box.add_theme_constant_override("v_separation", 0)
	choice_section.add_child(fu_box)
	root_hint = _wrap("", 17, 0)
	root_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scol.add_child(root_hint)

func _set_mode(m: String) -> void:
	root_mode = m
	choice_used = choice_used or m == "choice"
	_refresh(true)

## A painted tick box (the engine's own is too small beside the larger text).
var _ticks := {}
func _tick_box(on: bool) -> Texture2D:
	if not _ticks.has(on):
		var img := Image.create(30, 30, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.42, 0.26, 0.14))
		img.fill_rect(Rect2i(3, 3, 24, 24), Color(0.96, 0.9, 0.76))
		if on:
			img.fill_rect(Rect2i(7, 7, 16, 16), Color(0.6, 0.12, 0.07))
		_ticks[on] = ImageTexture.create_from_image(img)
	return _ticks[on]

# ---------------------------------------------------------------- page 4: talents and attributes
func _build_talents(pv: VBoxContainer) -> void:
	var trow := _row(16)
	pv.add_child(trow)
	for k in ["physique", "bone", "eye"]:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 6)
		trow.add_child(col)
		var tab := FateTablet.new()
		tab.kind = k
		tab.custom_minimum_size = Vector2(374, 402)
		col.add_child(tab)
		tablets[k] = tab
		reroll_btns[k] = _small_btn("Reroll", func(): _reroll(k))
		col.add_child(reroll_btns[k])
		var ids: Array = [""] + Creation.pool(k).keys()
		talent_ids[k] = ids
		var names := ids.map(func(id): return _talent_item(k, String(id)))
		var o := Ui.dropdown(names, 0, func(i):
			choice_talent[k] = String(talent_ids[k][i])
			_refresh(false, k), 374)
		o.add_theme_font_size_override("font_size", Ui.fs(15))
		col.add_child(o)
		talent_pick[k] = o
	attr_note = _wrap("", 16, 1140)
	pv.add_child(attr_note)
	attr_grid = GridContainer.new()
	attr_grid.columns = 3
	attr_grid.add_theme_constant_override("h_separation", 20)
	attr_grid.add_theme_constant_override("v_separation", 4)
	pv.add_child(attr_grid)
	for a in Attributes.LIST:
		var cell := _row(6)
		attr_grid.add_child(cell)
		var nm := Ui.label(Attributes.NAME[a].replace("Comprehension", "Compr.").replace("Divine Sense", "Div. Sense"), 16)
		nm.custom_minimum_size = Vector2(154, 0)
		cell.add_child(nm)
		var val := Ui.label("", 16)
		val.custom_minimum_size = Vector2(176, 0)
		val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(val)
		var minus := _small_btn("−", func(): _place(a, -1))
		minus.custom_minimum_size = Vector2(52, 40)
		cell.add_child(minus)
		var plus := _small_btn("+", func(): _place(a, 1))
		plus.custom_minimum_size = Vector2(52, 40)
		cell.add_child(plus)
		attr_rows[a] = {"val": val, "minus": minus, "plus": plus}

func _talent_item(k: String, id: String) -> String:
	if id == "":
		return "0 · none"
	var d := Talents.data(k, id)
	var cost := Creation.talent_cost(k, id)
	return "%s · %s" % [("+%d" % -cost) if cost < 0 else str(cost), String(d.name)]

## Choice: place or take back one attribute point (cap 25 at birth, never more than the leftover pool).
func _place(a: String, d: int) -> void:
	if root_mode != "choice":
		return
	var cur := int(placement.get(a, 0))
	if d > 0:
		var cval: Dictionary = Creation.validate(_choice_spec())
		if int(cval.attr_left) <= 0 or float(_choice_base().get(a, 15.0)) + cur + 1 > Creation.ATTR_CAP:
			return
	var nv := maxi(0, cur + d)
	if nv == 0:
		placement.erase(a)
	else:
		placement[a] = nv
	_refresh()

# ---------------------------------------------------------------- page 5: difficulty, death mode, slot
func _build_final(pv: VBoxContainer) -> void:
	pv.add_theme_constant_override("separation", 8)
	pv.add_child(Ui.label("Difficulty", 24))
	var drow := _row()
	pv.add_child(drow)
	for d in DIFFS:
		var id: String = d[0]
		var b := _choice_btn("%s\n%s" % [d[1], d[2]], 360, func():
			difficulty = id
			_refresh(), 18)
		b.custom_minimum_size.x = 0
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		drow.add_child(b)
		diff_btns[id] = b
	pv.add_child(Ui.label("When you die (Cultivator only)", 24))
	var xrow := _row()
	pv.add_child(xrow)
	for d in DEATHS:
		var id: String = d[0]
		var b := _choice_btn(String(d[1]), 0, func():
			death_mode = id
			_refresh(), 18)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		xrow.add_child(b)
		death_btns[id] = b
	pv.add_child(Ui.label("Save slot", 24))
	var lives := Life.list_lives()
	var first_free := -1
	var srow := _row()
	pv.add_child(srow)
	for k in 3:
		var s := "life%d" % (k + 1)
		var found = lives.filter(func(x): return x.slot == s)
		var t := "Slot %d\nempty" % (k + 1)
		if found.is_empty():
			if first_free < 0: first_free = k
		else:
			var x: Dictionary = found[0]
			t = "Slot %d\n%s, %s%s" % [k + 1, x.name, x.realm, " (old rules)" if x.incompatible else (" (overwrite!)" if x.alive else " (dead)")]
			if first_free < 0 and (not x.alive or x.incompatible): first_free = k
		var b := _choice_btn(t, 0, func():
			slot = s
			_refresh(), 18)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = false
		srow.add_child(b)
		slot_btns[s] = b
	if first_free < 0: first_free = 2
	slot = "life%d" % (first_free + 1)
	pv.add_child(_wrap("Check your life on the right, then begin.", 17, 1000))

# ---------------------------------------------------------------- the "Your life" sidebar
func _build_sidebar() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sidebar.add_child(v)
	v.add_child(Ui.label("Your life", 32))
	summary = RichTextLabel.new()
	summary.bbcode_enabled = true
	summary.fit_content = true
	summary.scroll_active = false
	summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary.add_theme_font_size_override("normal_font_size", Ui.fs(17))
	summary.add_theme_font_size_override("bold_font_size", Ui.fs(17))
	summary.add_theme_color_override("default_color", INK)
	v.add_child(summary)
	info = _wrap("", 16, 0, Color(0.22, 0.16, 0.12))
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(info)
	attr_head = Ui.label("Birth attributes", 22)
	v.add_child(attr_head)
	attr_label = RichTextLabel.new()
	attr_label.bbcode_enabled = true
	attr_label.fit_content = true
	attr_label.scroll_active = false
	attr_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	attr_label.add_theme_font_size_override("normal_font_size", Ui.fs(15))
	attr_label.add_theme_font_size_override("bold_font_size", Ui.fs(15))
	attr_label.add_theme_color_override("default_color", INK)
	v.add_child(attr_label)

# ---------------------------------------------------------------- paging
func _go(p: int) -> void:
	p = clampi(p, 0, STEPS.size() - 1)
	for i in p:
		if _page_problem(i) != "":
			return
	var forward := p > page
	page = p
	choice_used = choice_used or root_mode == "choice"
	for i in pages.size():
		(pages[i] as Control).visible = i == p
	sidebar.visible = p >= 2
	sidebar.custom_minimum_size.x = 720 if p == STEPS.size() - 1 else 600
	attr_head.visible = p != 3
	attr_label.visible = p != 3
	page_scroll.scroll_vertical = 0
	var first := not _seen.has(p)
	_seen[p] = true
	# M1b.2c playtest (DESIGN/15 §12): coming forward onto a Fate roll again rolls it anew, rerolls restored.
	# Going back onto a page, or jumping over it, changes nothing.
	var again := forward and not first and root_mode == "fate" and p in [2, 3]
	if again:
		_roll_page(p)
	if p == 2:
		_refresh(first or again, "")
	elif p == 3:
		_refresh(false, "all" if first or again else "")
	else:
		_refresh()

## Page 3 (index 2) rolls the root; page 4 the talents and attributes.
func _roll_page(p: int) -> void:
	if p == 2:
		rerolls["root"] = REROLLS.root
		root = Talents.roll_root(rng)
		return
	if choice_used and choice_base.is_empty():
		choice_base = attrs.duplicate()
	for k in ["physique", "bone", "eye"]:
		rerolls[k] = REROLLS[k]
	_roll_talents()

func _roll_talents() -> void:
	talents = Talents.roll_set(rng)
	if talents.bone.get("id", "") == "supreme_bone":
		talents.bone["variant"] = ["palm", "light", "seal"][rng.randi_range(0, 2)]
	attrs = Attributes.roll(rng)

func _back() -> void:
	if page == 0:
		get_tree().change_scene_to_file("res://scenes/boot.tscn")
	else:
		_go(page - 1)

func _next() -> void:
	if _page_problem(page) == "":
		_go(page + 1)

## Why a page cannot be left forward ("" when it can).
func _page_problem(p: int) -> String:
	if root_mode == "fate" or p < 2:
		return ""
	if p == 2:
		if chosen.size() < 1 or chosen.size() > 5:
			return "Pick 1–5 elements."
		var rc: Dictionary = Creation.root_check(_choice_root())
		return "" if bool(rc.ok) else String(rc.errors[0])
	var cval: Dictionary = Creation.validate(_choice_spec())
	return "" if _choice_valid() else _choice_summary(cval)

func _roll_all() -> void:
	rerolls = REROLLS.duplicate()
	root = Talents.roll_root(rng)
	_roll_talents()
	choice_base = {}
	chosen.clear()
	for e in root.elements:
		if not Talents.is_mutation(String(e)):
			chosen[e] = true
	choice_talent = {"physique": "", "bone": "", "eye": ""}
	placement.clear()

func _reroll(k: String) -> void:
	if int(rerolls[k]) <= 0:
		return
	rerolls[k] = int(rerolls[k]) - 1
	if k == "root":
		root = Talents.roll_root(rng)
	else:
		talents[k] = Talents.roll(k, rng)
		if k == "bone" and talents.bone.get("id", "") == "supreme_bone":
			talents.bone["variant"] = ["palm", "light", "seal"][rng.randi_range(0, 2)]
	_refresh(k == "root", k)

# ---- Choice mode: any 1–5 elements or one fusion, talents from the Creation pools, and a 12-point budget
# checked by Creation (scripts/core/creation.gd).
func _choice_pool() -> Array:
	return Talents.FIVE + ["lightning", "ice", "wind", "poison", "magma", "gravity", "illusion"]

func _toggle(e: String, on: bool) -> void:
	if on:
		chosen[e] = true
		if chosen.size() > 5:
			chosen.erase(e)
	else:
		chosen.erase(e)
	_refresh(true)

## Chosen root: purity at the top of its band (single 90, dual 75, triple 60, four 45, five 35; Creation.PURITY).
func _choice_root() -> Dictionary:
	var pur: int = Creation.choice_purity(chosen.size())
	var els := {}
	var fused := []
	for e in chosen:
		els[e] = pur
		for f in Talents.FUSIONS:
			if String(f[0]) == String(e):
				fused = (f[1] as Array).duplicate()
	return {"elements": els, "fused": fused}

## The current Choice build as a Creation spec (root, talents, rolled base attributes, placed points).
func _choice_spec() -> Dictionary:
	return {"root": _choice_root(), "physique": choice_talent.physique, "bone": choice_talent.bone,
		"eye": choice_talent.eye, "attrs": _choice_base(), "placement": placement}

## Choice is valid when the root holds 1–5 picks and the whole build passes Creation.validate (budget, cap).
func _choice_valid() -> bool:
	if chosen.size() < 1 or chosen.size() > 5:
		return false
	return bool(Creation.validate(_choice_spec()).ok)

## One short line: points left, over budget, or the first blocking reason.
func _choice_summary(cval: Dictionary) -> String:
	var errors: Array = cval.get("errors", [])
	var spent := int(cval.get("spent", 0))
	if spent > Creation.BUDGET and spent < Creation.NOT_PURCHASABLE:
		return "Over budget: %d / %d points — remove %d to begin." % [spent, Creation.BUDGET, spent - Creation.BUDGET]
	if not errors.is_empty():
		return "Cannot begin: %s" % String(errors[0])
	var out := "Choice: %d spent of %d · %d left = %d attribute points" % [spent, Creation.BUDGET, int(cval.left), int(cval.attr_points)]
	if int(cval.unplaceable) > 0:
		out += " (%d beyond the cap of %d cannot be placed)" % [int(cval.unplaceable), int(Creation.ATTR_CAP)]
	return out

func _current_root() -> Dictionary:
	return root if root_mode == "fate" else _choice_root()

func _current_talents() -> Dictionary:
	if root_mode == "fate":
		return talents
	var out := {}
	for k in ["physique", "bone", "eye"]:
		out[k] = {} if choice_talent[k] == "" else {"id": choice_talent[k], "stage": 0}
	return out

## Choice builds on the rolled attributes as they were when it was first used.
func _choice_base() -> Dictionary:
	return attrs if choice_base.is_empty() else choice_base

## Attributes for the new life: Fate passes its rolled values (Cultivator.create adds +5 Fortune);
## Choice adds the placed attribute points through Creation.apply_attrs.
func _current_attrs() -> Dictionary:
	if root_mode == "fate":
		return attrs.duplicate()
	if placement.is_empty():
		return _choice_base().duplicate()
	var res: Dictionary = Creation.apply_attrs(_choice_base(), placement)
	return (res.attrs as Dictionary).duplicate()

func _attr_text(k: String, v: float) -> String:
	return Attributes.fortune_word(v) if k == "fortune" else "%d %s" % [roundi(v), Attributes.grade(v)]

## Redraw every page from the state. restart_stone replays the root test; flip = a talent kind or "all" turns
## those tablets over (other refreshes just show the current talent).
func _refresh(restart_stone := false, flip := "") -> void:
	if stone == null or begin_btn == null:
		return
	var fate := root_mode == "fate"
	# page 1
	for g in gender_btns:
		gender_btns[g].button_pressed = g == gender
	var pp := Ui.hero_portrait(gender)
	if portrait and ResourceLoader.exists(pp) and (portrait.texture == null or portrait.texture.resource_path != pp):
		portrait.texture = load(pp)
	# page 3
	for m in mode_btns:
		mode_btns[m].button_pressed = m == root_mode
	for k in reroll_btns:
		var b: Button = reroll_btns[k]
		b.visible = fate
		b.text = "Reroll root (%d left)" % rerolls[k] if k == "root" else "Reroll (%d left)" % rerolls[k]
		b.disabled = int(rerolls[k]) <= 0
	for box in [el_box, fu_box]:
		for ch in box.get_children():
			box.remove_child(ch)
			ch.queue_free()
	choice_section.visible = not fate
	stone.custom_minimum_size = Vector2(680, 540) if fate else Vector2(370, 550)
	if not fate:
		for e in _choice_pool():
			var cb := CheckBox.new()
			var fusion := Talents.is_mutation(e)
			cb.text = Talents.el_name(e) + ((" (%s)" % Creation._join_names(Creation.fusion_parents(e))) if fusion else "")
			cb.button_pressed = chosen.has(e)
			cb.focus_mode = Control.FOCUS_NONE
			for st in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
				cb.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			cb.add_theme_font_size_override("font_size", Ui.fs(17))
			cb.add_theme_constant_override("outline_size", 0)
			cb.add_theme_constant_override("h_separation", 8)
			for ic in ["unchecked", "unchecked_disabled"]:
				cb.add_theme_icon_override(ic, _tick_box(false))
			for ic in ["checked", "checked_disabled"]:
				cb.add_theme_icon_override(ic, _tick_box(true))
			cb.add_theme_color_override("font_color", INK)
			cb.add_theme_color_override("font_pressed_color", INK)
			cb.add_theme_color_override("font_hover_color", Color(0.35, 0.2, 0.08))
			cb.toggled.connect(func(on): _toggle(e, on))
			(fu_box if fusion else el_box).add_child(cb)
	var r := _current_root()
	var picks_ok: bool = chosen.size() >= 1 and chosen.size() <= 5
	var root_ok: bool = fate or (picks_ok and Creation.root_cost(r) < Creation.NOT_PURCHASABLE)
	var cval: Dictionary = {} if fate else Creation.validate(_choice_spec())
	var build_ok: bool = fate or (picks_ok and bool(cval.ok))
	stone.set_root(r if root_ok else {}, restart_stone)
	if fate:
		root_hint.text = "%s\nSeclusion speed ×%.2f\n\nRerolls: root 3, physique 2, bone 2, eyes 1. Going back and returning rolls this page again." % [Talents.root_name(r), Talents.root_factor(r)]
	else:
		root_hint.text = "Cost: five elements 0 · four 1 · three 3 · two 5 · one 7. Fusion: parents +2.\n%s" % (
			("This root costs %d of your 12 points." % Creation.root_cost(r)) if root_ok else ("Pick 1–5 elements." if not picks_ok else String(Creation.root_check(r).errors[0])))
	# page 4
	var tl := _current_talents()
	for k in tablets:
		# the choice page also carries the dropdowns and the attribute placing: shorter cards there
		(tablets[k] as FateTablet).custom_minimum_size.y = 402 if fate else 320
		(tablets[k] as FateTablet).set_talent(tl[k], flip == "all" or flip == k)
		var o: OptionButton = talent_pick[k]
		o.visible = not fate
		o.selected = maxi(0, (talent_ids[k] as Array).find(choice_talent[k]))
	var shown_attrs: Dictionary = attrs if fate else _current_attrs()
	var left_pts := int(cval.get("attr_left", 0))
	for a in attr_rows:
		var row: Dictionary = attr_rows[a]
		var v := float(shown_attrs.get(a, 15.0)) + (5.0 if a == "fortune" and fate else 0.0)
		var placed := int(placement.get(a, 0))
		# Choice has − and + beside the value: number only (the sidebar and tooltips keep the grade words)
		(row.val as Label).text = _attr_text(a, v) if fate or a == "fortune" else "%d" % roundi(v) + (("  +%d" % placed) if placed > 0 else "")
		(row.val as Label).custom_minimum_size.x = 176 if fate else 80
		for bk in ["minus", "plus"]:
			(row[bk] as Button).visible = not fate
		(row.minus as Button).disabled = fate or placed <= 0
		(row.plus as Button).disabled = fate or left_pts <= 0 or v + 1.0 > Creation.ATTR_CAP + 0.001
	if fate:
		attr_note.text = "Birth attributes, with Fate's +5 Fortune. Going back and returning rolls this page again."
	else:
		attr_note.text = "Attribute points: %d placed, %d left (1 creation point = 3). At most %d at birth." % [int(cval.get("placed", 0)), left_pts, int(Creation.ATTR_CAP)]
	# page 5
	for d in diff_btns:
		diff_btns[d].button_pressed = d == difficulty
	for d in death_btns:
		death_btns[d].button_pressed = d == death_mode
		death_btns[d].disabled = difficulty != "cultivator"
	for s in slot_btns:
		slot_btns[s].button_pressed = s == slot
	# sidebar
	var cells := []
	for k in Attributes.LIST:
		var v2 := float(shown_attrs.get(k, 15.0)) + (5.0 if k == "fortune" and fate else 0.0)
		var shown := Attributes.fortune_word(v2) if k == "fortune" else "%d [color=#5e4426]%s[/color]" % [roundi(v2), Attributes.grade(v2)]
		cells.append("[cell]%s [b]%s[/b]   [/cell]" % [Attributes.NAME[k].replace("Divine Sense", "Div. Sense").replace("Comprehension", "Compr."), shown])
	attr_label.text = "[table=2]" + "".join(cells) + "[/table]"
	var sd: Dictionary = Cultivation.STARTS[start]
	var lines := []
	lines.append("[b]%s[/b] · %s" % [_display_name(), gender.capitalize()])
	lines.append("Start: %s (%s)" % [sd.name, sd.sect if String(sd.sect) != "" else "no sect"])
	lines.append("Destiny: %s" % ("Fate (+5 hidden Fortune)" if fate else "Choice (12 points)"))
	for k in ["physique", "bone", "eye"]:
		var tid := String((tl[k] as Dictionary).get("id", ""))
		lines.append("%s: %s" % [Talents.KIND_NAME[k], "none" if tid == "" else "%s (%s)" % [String(Talents.data(k, tid).name), String(Talents.data(k, tid).tier).capitalize()]])
	if page == 2 or page == STEPS.size() - 1:
		# the three talents on one line (lines 3–5): the sidebar stays on the page at every text size
		lines[3] = "%s · %s · %s" % [lines[3], lines[4], lines[5]]
		lines.remove_at(5)
		lines.remove_at(4)
	if page == STEPS.size() - 1:
		lines.append("Difficulty: %s · %s · slot %s" % [_diff_name(), _death_name(), slot.trim_prefix("life")])
	summary.text = "\n".join(lines)
	var speed := Talents.root_factor(r) if root_ok else 0.0
	var seed_b := Cultivation.seed_base_for(r) if root_ok else 0.0
	info.text = "%s\nSeclusion ×%.2f · black seed ×%.2f (up to ×%.2f)" % [
		(Talents.root_name(r) + (" · " + Talents.tier_name(r) if Talents.mutation(r) != "" else "")) if root_ok else "Pick 1–5 elements.",
		speed, seed_b, Cultivation.SEED_CAP_MULT * seed_b]
	if not fate and page != 2 and page != 4:   # pages 3 and 5 show it in the bar below the page
		info.text += "\n" + _choice_summary(cval)
	# bottom bar and step bar
	begin_btn.disabled = not build_ok
	begin_btn.tooltip_text = "" if build_ok else _choice_summary(cval)
	begin_btn.visible = page == STEPS.size() - 1
	next_btn.visible = not begin_btn.visible
	back_btn.text = "Menu" if page == 0 else "Back"
	var problem := _page_problem(page) if page < STEPS.size() - 1 else ("" if build_ok else _choice_summary(cval))
	next_btn.disabled = problem != ""
	next_btn.tooltip_text = problem
	status.text = problem if problem != "" else ("Step %d of %d" % [page + 1, STEPS.size()] + (" · " + _choice_summary(cval) if not fate and page >= 2 else ""))
	var reachable := true
	for i in step_btns.size():
		var sbn: Button = step_btns[i]
		sbn.button_pressed = i == page
		sbn.disabled = not reachable and i != page
		if _page_problem(i) != "":
			reachable = false

func _display_name() -> String:
	return _full_name()

func _diff_name() -> String:
	for d in DIFFS:
		if d[0] == difficulty: return String(d[1])
	return difficulty

func _death_name() -> String:
	if difficulty == "heaven": return "an heir (legacy)"
	if difficulty == "mortal": return "restart"
	for d in DEATHS:
		if d[0] == death_mode: return String(d[1]).to_lower()
	return death_mode

func _make_cultivator() -> Cultivator:
	var names := _name_parts()
	var t := _current_talents()
	t["attrs"] = _current_attrs()
	var cv := Cultivator.create(_full_name(), gender, start, _current_root(), root_mode, difficulty,
		death_mode if difficulty == "cultivator" else ("legacy" if difficulty == "heaven" else "restart"), rng, t)
	cv.set_names(names.surname, names.given)   # keeps a two-word surname or given name as typed
	return cv

func _begin() -> void:
	if root_mode == "choice" and not _choice_valid():
		return
	var cv := _make_cultivator()
	Life.start_new(cv, rng.randi(), slot)
	get_tree().change_scene_to_file("res://scenes/residence.tscn")

# ================================================================ ceremony widgets
## The root-testing stone: element bars light up one by one; a mutation's parents flare, then fuse.
class RootStone extends Control:
	var root := {}
	var t := 0.0
	var tex: Texture2D
	var font: Font
	func _ready() -> void:
		tex = UiTheme.tex("test_stone")
		font = UiTheme.body_font()
	func set_root(r: Dictionary, restart: bool) -> void:
		root = r
		if restart:
			t = 0.0
		queue_redraw()
	func _process(dt: float) -> void:
		if t < 6.0:
			t += dt
			queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		if tex:
			draw_texture_rect(tex, r, false, Color(1, 1, 1, 0.95))
		else:
			draw_rect(r, Color(0.16, 0.15, 0.17, 0.95))
			draw_rect(r, Color(0.75, 0.6, 0.3), false, 3.0)
		draw_rect(r.grow(-14), Color(0.03, 0.03, 0.04, 0.55))
		var head := Ui.fs(20)
		while head > 20 and font.get_string_size("Spirit-root Testing Stone", HORIZONTAL_ALIGNMENT_LEFT, -1, head).x > size.x - 48:
			head -= 1
		draw_string(font, Vector2(24, 24 + head), "Spirit-root Testing Stone", HORIZONTAL_ALIGNMENT_LEFT, -1, head, Color(0.95, 0.85, 0.6))
		if root.is_empty():
			return
		var bars := Talents.root_bars(root)
		var mut := Talents.mutation(root)
		var fused: Array = root.get("fused", [])
		var fuse_t := 0.4 + 0.35 * fused.size() + 0.5
		var rows := bars
		if mut != "" and t < fuse_t and fused.size() > 0 and mut != "chaos":
			rows = bars.filter(func(b): return b[0] != mut)
			for p in fused:
				rows.append([String(p), maxi(5, int(root.elements[mut]) - 10)])
		elif mut == "chaos" and t < fuse_t:
			rows = Talents.FIVE.map(func(e): return [e, maxi(5, int(root.elements.chaos) - 10)])
		var px := Ui.fs(17)
		var lw := 0.0   # the widest element name sets where the bars start
		for row in rows:
			lw = maxf(lw, font.get_string_size(Talents.el_name(row[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
		var bx := 24.0 + lw + 14.0
		var vw := font.get_string_size("100", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var y := 44.0 + head
		var h := minf(px * 2.2, (size.y - y - 20.0) / maxf(1.0, rows.size()))
		if mut != "" and t >= fuse_t:
			h = minf(h, (size.y - y - 70.0) / maxf(1.0, rows.size()))
		for i in rows.size():
			var e: String = rows[i][0]
			var pur: int = rows[i][1]
			var k := clampf((t - 0.3 - i * 0.35) / 0.4, 0.0, 1.0)
			var col: Color = Arts.ELEMENTS[e].col if Arts.ELEMENTS.has(e) else Color(0.8, 0.8, 0.8)
			var base := y + h * 0.5 + px * 0.34
			draw_string(font, Vector2(24, base), Talents.el_name(e), HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.95, 0.92, 0.85, 0.4 + 0.6 * k))
			var bh := minf(h - 8.0, 30.0)
			var bar := Rect2(bx, y + (h - bh) / 2.0, size.x - bx - vw - 40.0, bh)
			draw_rect(bar, Color(0.1, 0.1, 0.12, 0.9))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * pur / 100.0 * k, bar.size.y)), Color(col, 0.9))
			if k > 0.0 and k < 1.0:
				draw_rect(Rect2(bar.position + Vector2(bar.size.x * pur / 100.0 * k - 6, -3), Vector2(10, bar.size.y + 6)), Color(1, 1, 0.9, 0.7))
			var is_mut := Talents.is_mutation(e)
			if is_mut and k >= 1.0:   # a mutation glows
				var pulse := 0.5 + 0.5 * sin(t * 5.0)
				draw_rect(bar.grow(3), Color(col.lightened(0.4), 0.5 + 0.3 * pulse), false, 2.0)
			draw_string(font, Vector2(size.x - vw - 24.0, base), "%d" % roundi(pur * k), HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(1, 0.92, 0.7))
			y += h
		# the fusion flash: parents crackle together into the mutation
		if mut != "" and absf(t - fuse_t) < 0.35:
			var a := 1.0 - absf(t - fuse_t) / 0.35
			var c: Color = Arts.ELEMENTS[mut].col if Arts.ELEMENTS.has(mut) else Color.WHITE
			draw_rect(r.grow(-14), Color(c.lightened(0.5), 0.35 * a))
			var rr := RandomNumberGenerator.new()
			rr.seed = int(t * 40.0)
			for q in 5:
				var p0 := Vector2(rr.randf_range(150, size.x - 90), 90)
				var pts := PackedVector2Array([p0])
				for s in 6:
					pts.append(pts[-1] + Vector2(rr.randf_range(-30, 30), (size.y - 90) / 6.0))
				draw_polyline(pts, Color(1, 1, 0.9, a), 3.0)
		if mut != "" and t >= fuse_t:
			var mtxt := "Mutated: %s (%s)" % [Talents.el_name(mut), Talents.MUT_RARITY[Talents.MUT_KIND[mut]]]
			var mpx := Ui.fs(17)
			while mpx > 16 and font.get_string_size(mtxt, HORIZONTAL_ALIGNMENT_LEFT, -1, mpx).x > size.x - 40:
				mpx -= 1
			draw_string(font, Vector2(24, size.y - 22), mtxt, HORIZONTAL_ALIGNMENT_LEFT, -1, mpx, Color(1, 0.85, 0.45))

## A fate tablet: flips over to show a physique, bone or eye.
class FateTablet extends Control:
	var kind := "physique"
	var talent := {}
	var t := 1.0
	var tex: Texture2D
	var font: Font
	var brush: Font
	var emblem: Texture2D        # kept here: a texture loaded inside _draw is freed after it and draws white
	func _ready() -> void:
		tex = UiTheme.tex("fate_tablet")
		font = UiTheme.body_font()
		brush = UiTheme.brush_font()
	func set_talent(d: Dictionary, flip: bool) -> void:
		talent = d
		var ip := "res://art/icons/talents/%s.png" % String(d.get("id", ""))
		emblem = load(ip) if String(d.get("id", "")) != "" and ResourceLoader.exists(ip) else null
		if flip:
			t = 0.0
		queue_redraw()
	func _process(dt: float) -> void:
		if t < 1.0:
			t = minf(1.0, t + dt * 1.6)
			queue_redraw()
	func _draw() -> void:
		var sx := absf(cos(PI * clampf(t, 0.0, 1.0)))   # flips edge-on halfway, then shows the face
		var face := t >= 0.5
		var w := size.x * maxf(0.04, sx)
		var r := Rect2(Vector2((size.x - w) / 2.0, 0), Vector2(w, size.y))
		if tex:
			draw_texture_rect(tex, r, false)
			draw_rect(r.grow(-10), Color(0.12, 0.04, 0.03, 0.55))   # keep the writing readable on the lacquer
		else:
			draw_rect(r, Color(0.32, 0.22, 0.14))
			draw_rect(r, Color(0.8, 0.62, 0.3), false, 3.0)
		if not face or sx < 0.6:
			var gp := Ui.fs(54)
			draw_string(brush, r.get_center() + Vector2(-gp / 2.0, gp * 0.35), "命", HORIZONTAL_ALIGNMENT_LEFT, -1, gp, Color(0.95, 0.8, 0.45))
			return
		var wide := size.x - 40.0
		var y := 14.0 + Ui.fs(16)
		draw_string(font, Vector2(20, y), Talents.KIND_NAME[kind], HORIZONTAL_ALIGNMENT_LEFT, -1, Ui.fs(16), Color(0.95, 0.85, 0.6))
		var id := String(talent.get("id", ""))
		if id == "":
			_para("None", 20.0, size.y * 0.3, wide, Ui.fs(24), Color(0.9, 0.88, 0.8))
			_para("an ordinary %s" % ("body" if kind == "physique" else ("set of bones" if kind == "bone" else "pair of eyes")), 20.0, size.y * 0.3 + Ui.fs(24) * 1.4, wide, Ui.fs(17), Color(0.8, 0.78, 0.7))
			return
		var d := Talents.data(kind, id)
		var tc: Color = Talents.TIER_COL.get(d.tier, Color.WHITE)
		if emblem:   # the painted emblem in the tablet's top-right corner
			var es := 96.0 if size.y > 360.0 else 76.0
			draw_texture_rect(emblem, Rect2(size.x - es - 20.0, 16, es, es), false)
		y = 110.0 if size.y > 360.0 else 92.0
		draw_string(brush, Vector2(20, y), String(d.cn), HORIZONTAL_ALIGNMENT_LEFT, -1, Ui.fs(30), Color(d.col).lightened(0.25))
		y = _para(String(d.name), 20.0, y + 8.0, wide, Ui.fs(19), Color(1, 0.95, 0.85))
		var tier := String(d.tier).capitalize()
		var tp := Ui.fs(15)
		draw_rect(Rect2(20, y + 4, font.get_string_size(tier, HORIZONTAL_ALIGNMENT_LEFT, -1, tp).x + 16, tp * 1.25), tc.lightened(0.1))
		draw_string(font, Vector2(28, y + 4 + tp * 0.98), tier, HORIZONTAL_ALIGNMENT_LEFT, -1, tp, Color(1, 1, 1))
		y += tp * 1.25 + 10.0
		# the description: the floor size, smaller only if a very long one would leave the card
		var px := Ui.fs(17)
		while px > 16 and y + font.get_multiline_string_size(String(d.txt[0]), HORIZONTAL_ALIGNMENT_LEFT, wide, px).y > size.y - 14.0:
			px -= 1
		_para(String(d.txt[0]), 20.0, y, wide, px, Color(0.9, 0.88, 0.8))

	## Wrapped text with its top at `y`; returns the y below it.
	func _para(txt: String, x: float, y: float, w: float, px: int, col: Color) -> float:
		draw_multiline_string(font, Vector2(x, y + font.get_ascent(px)), txt, HORIZONTAL_ALIGNMENT_LEFT, w, px, -1, col)
		return y + font.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, w, px).y
