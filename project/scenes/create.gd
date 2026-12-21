extends Control
## Character creation (M1a greybox, M1b.2 destiny, M1b.2c starts + Choice budget): name, gender, start, then the
## root-testing ceremony: a test stone lights up element by element (mutations crackle as their parents fuse), and
## fate tablets flip over for the physique, bone and eyes. Fate mode: separate rerolls (root 3, physique 2, bone 2,
## eyes 1) and +5 hidden Fortune. Choice mode: a 12-point budget (Creation rules: any 1–5 elements or one fusion,
## talents, leftover points become 3 attribute points each); "Begin this life" is disabled when the build is
## invalid or over budget. Starts give no stats.
## (M1b.2c 1.6 keeps this layout with the budget check; the step pages and the full point shop come in 1.7.)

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
var placement := {}         # Choice mode: attribute -> placed attribute points (filled by the 1.7 point shop)
var difficulty := "cultivator"
var death_mode := "choose"
var gender := "male"
var slot := "life1"

var name_edit: LineEdit
var start_btns := {}
var stone: RootStone
var tablets := {}
var reroll_btns := {}
var choice_box: GridContainer
var choice_talent_box: HBoxContainer
var attr_label: RichTextLabel
var info: Label
var begin_btn: Button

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
	var title := Ui.label("A New Life", 64, Color(1, 0.94, 0.8))
	title.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.9))
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(80, 40)
	add_child(title)
	var sub := Ui.label("Appearance comes with the M2 art round.", 20, Color(0.97, 0.94, 0.86))
	sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	sub.add_theme_constant_override("outline_size", 5)
	sub.position = Vector2(84, 112)
	add_child(sub)
	# --- left: identity, difficulty, slot
	var left := _panel(Vector2(60, 160), Vector2(470, 760))
	var lb: VBoxContainer = left.get_child(0)
	lb.add_child(Ui.label("Name", 24))
	name_edit = LineEdit.new()
	name_edit.text = "Lin Mo"
	name_edit.max_length = 24
	name_edit.add_theme_font_size_override("font_size", Ui.fs(24))
	lb.add_child(name_edit)
	lb.add_child(Ui.label("Gender", 24))
	lb.add_child(Ui.dropdown(["Male", "Female"], 0, func(i):
		gender = "male" if i == 0 else "female"
		if i == 1 and name_edit.text == "Lin Mo": name_edit.text = "Lin Xue"
		elif i == 0 and name_edit.text == "Lin Xue": name_edit.text = "Lin Mo", 410))
	lb.add_child(Ui.label("Difficulty", 24))
	var dl := Ui.label("Mortal: soft lifespan, gentler tribulations · Cultivator: hard lifespan · Heaven-Defier: permanent death, one ironman save", 15, Color(0.22, 0.16, 0.12))
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.custom_minimum_size = Vector2(410, 0)
	lb.add_child(dl)
	var death_row: OptionButton
	lb.add_child(Ui.dropdown(["Mortal", "Cultivator (main)", "Heaven-Defier"], 1, func(i):
		difficulty = ["mortal", "cultivator", "heaven"][i]
		death_row.disabled = difficulty != "cultivator", 410))
	lb.add_child(Ui.label("When you die (Cultivator)", 24))
	death_row = Ui.dropdown(["Choose at death", "Continue as an heir (legacy)", "Restart a new life"], 0, func(i):
		death_mode = ["choose", "legacy", "restart"][i], 410)
	lb.add_child(death_row)
	lb.add_child(Ui.label("Save slot", 24))
	var lives := Life.list_lives()
	var slot_names := []
	var first_free := -1
	for k in 3:
		var s := "life%d" % (k + 1)
		var found = lives.filter(func(x): return x.slot == s)
		if found.is_empty():
			slot_names.append("Slot %d — empty" % (k + 1))
			if first_free < 0: first_free = k
		else:
			var x: Dictionary = found[0]
			slot_names.append("Slot %d — %s, %s%s" % [k + 1, x.name, x.realm, " (old rules)" if x.incompatible else (" (overwrite!)" if x.alive else " (dead)")])
			if first_free < 0 and (not x.alive or x.incompatible): first_free = k
	if first_free < 0: first_free = 2
	slot = "life%d" % (first_free + 1)
	lb.add_child(Ui.dropdown(slot_names, first_free, func(i): slot = "life%d" % (i + 1), 410))
	attr_label = RichTextLabel.new()
	attr_label.bbcode_enabled = true
	attr_label.fit_content = true
	attr_label.scroll_active = false
	attr_label.custom_minimum_size = Vector2(410, 0)
	attr_label.add_theme_font_size_override("normal_font_size", Ui.fs(15))
	attr_label.add_theme_color_override("default_color", Color(0.15, 0.1, 0.08))
	lb.add_child(Ui.label("Birth attributes", 22))
	lb.add_child(attr_label)
	lb.add_theme_constant_override("separation", 6)
	for ch in lb.get_children():
		if ch is Label and (ch as Label).get_theme_font_size("font_size") >= 24:
			(ch as Label).add_theme_font_size_override("font_size", Ui.fs(21))
	# --- middle: starts (M1b.2c: where your story begins; they give no stats)
	var mid := _panel(Vector2(550, 160), Vector2(480, 760))
	var mb: VBoxContainer = mid.get_child(0)
	mb.add_child(Ui.label("Start", 30))
	for st_id in ["qingxu", "xuanji", "xuesha", "wanderer"]:
		var d: Dictionary = Cultivation.STARTS[st_id]
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.text = "%s\n%s" % [d.name, d.blurb]
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(420, 150)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", Ui.fs(18))
		b.pressed.connect(func(): _set_start(st_id))
		mb.add_child(b)
		start_btns[st_id] = b
	# --- right: destiny (root test + fate tablets)
	var right := _panel(Vector2(1050, 160), Vector2(810, 760))
	right.clip_contents = true
	var rb: VBoxContainer = right.get_child(0)
	rb.add_theme_constant_override("separation", 8)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	rb.add_child(head)
	head.add_child(Ui.label("Destiny", 30))
	head.add_child(Ui.dropdown(["Fate (rolled, +Fortune)", "Choice (pick, no bonus)"], 0, func(i):
		root_mode = "fate" if i == 0 else "choice"
		_refresh(true), 360))
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 10)
	rb.add_child(srow)
	stone = RootStone.new()
	stone.custom_minimum_size = Vector2(560, 250)
	srow.add_child(stone)
	var scol := VBoxContainer.new()
	srow.add_child(scol)
	reroll_btns["root"] = _small_btn("Reroll root", func(): _reroll("root"))
	scol.add_child(reroll_btns["root"])
	choice_box = GridContainer.new()
	choice_box.columns = 2
	scol.add_child(choice_box)
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 12)
	rb.add_child(trow)
	for k in ["physique", "bone", "eye"]:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		trow.add_child(col)
		var tab := FateTablet.new()
		tab.kind = k
		tab.custom_minimum_size = Vector2(240, 190)
		col.add_child(tab)
		tablets[k] = tab
		reroll_btns[k] = _small_btn("Reroll", func(): _reroll(k))
		col.add_child(reroll_btns[k])
	choice_talent_box = HBoxContainer.new()
	choice_talent_box.add_theme_constant_override("separation", 12)
	rb.add_child(choice_talent_box)
	info = Ui.label("", 17, Color(0.22, 0.16, 0.12))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(760, 0)
	rb.add_child(info)
	# --- bottom buttons
	begin_btn = Button.new()
	begin_btn.text = "Begin this life"
	begin_btn.custom_minimum_size = Vector2(420, 72)
	begin_btn.add_theme_font_size_override("font_size", Ui.fs(30))
	begin_btn.position = Vector2(1440, 960)
	begin_btn.pressed.connect(_begin)
	add_child(begin_btn)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(200, 72)
	back.add_theme_font_size_override("font_size", Ui.fs(26))
	back.position = Vector2(60, 960)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/boot.tscn"))
	add_child(back)
	_roll_all()
	_set_start("qingxu")
	Ui.fit_stage(self)

func _panel(pos: Vector2, size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.parchment())
	p.position = pos
	p.custom_minimum_size = size
	p.size = size
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	add_child(p)
	return p

func _small_btn(t: String, cb: Callable) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 40)
	b.add_theme_font_size_override("font_size", Ui.fs(18))
	return b

## M1b.2c: the start only changes where your story begins; the roll happens once (and on rerolls).
func _set_start(s: String) -> void:
	start = s
	for k in start_btns:
		start_btns[k].button_pressed = k == s
	_refresh()

func _roll_all() -> void:
	rerolls = REROLLS.duplicate()
	root = Talents.roll_root(rng)
	talents = Talents.roll_set(rng)
	if talents.bone.get("id", "") == "supreme_bone":
		talents.bone["variant"] = ["palm", "light", "seal"][rng.randi_range(0, 2)]
	attrs = Attributes.roll(rng)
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

# ---- Choice mode (1.6 keeps the 1.5 controls; the point shop pages come in 1.7): any 1–5 elements or one
# fusion, minor talents, and a 12-point budget checked by Creation (scripts/core/creation.gd).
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
		"eye": choice_talent.eye, "attrs": attrs, "placement": placement}

## Choice is valid when the root holds 1–5 picks and the whole build passes Creation.validate (budget, cap).
func _choice_valid() -> bool:
	if chosen.size() < 1 or chosen.size() > 5:
		return false
	return bool(Creation.validate(_choice_spec()).ok)

## One short line for the info text: points left, over budget, or the first blocking reason.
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

## Attributes for the new life: Fate passes its rolled values (Cultivator.create adds +5 Fortune);
## Choice adds the placed attribute points through Creation.apply_attrs.
func _current_attrs() -> Dictionary:
	if root_mode == "fate" or placement.is_empty():
		return attrs.duplicate()
	var res: Dictionary = Creation.apply_attrs(attrs, placement)
	return (res.attrs as Dictionary).duplicate()

func _refresh(restart_stone := false, flip := "") -> void:
	if stone == null:
		return
	var fate := root_mode == "fate"
	for k in reroll_btns:
		var b: Button = reroll_btns[k]
		b.visible = fate
		b.text = "Reroll root (%d left)" % rerolls[k] if k == "root" else "Reroll (%d)" % rerolls[k]
		b.disabled = int(rerolls[k]) <= 0
	for ch in choice_box.get_children():
		ch.queue_free()
	choice_box.visible = not fate
	if not fate:
		for e in _choice_pool():
			var cb := CheckBox.new()
			cb.text = Talents.el_name(e)
			cb.button_pressed = chosen.has(e)
			cb.focus_mode = Control.FOCUS_NONE
			cb.add_theme_font_size_override("font_size", Ui.fs(18))
			cb.add_theme_color_override("font_color", Color(0.15, 0.1, 0.08))
			cb.toggled.connect(func(on): _toggle(e, on))
			choice_box.add_child(cb)
	for ch in choice_talent_box.get_children():
		ch.queue_free()
	choice_talent_box.visible = not fate
	if not fate:
		for k in ["physique", "bone", "eye"]:
			var ids: Array = [""] + Talents.choices(k)
			var names := ids.map(func(id): return "No %s" % Talents.KIND_NAME[k].to_lower() if id == "" else String(Talents.data(k, id).name))
			choice_talent_box.add_child(Ui.dropdown(names, ids.find(choice_talent[k]), func(i):
				choice_talent[k] = ids[i]
				_refresh(false, k), 240))
	var r := _current_root()
	var picks_ok: bool = chosen.size() >= 1 and chosen.size() <= 5
	var root_ok: bool = fate or (picks_ok and Creation.root_cost(r) < Creation.NOT_PURCHASABLE)
	var cval: Dictionary = {} if fate else Creation.validate(_choice_spec())
	var build_ok: bool = fate or (picks_ok and bool(cval.ok))
	stone.set_root(r if root_ok else {}, restart_stone)
	var tl := _current_talents()
	for k in tablets:
		(tablets[k] as FateTablet).set_talent(tl[k], flip == "" or flip == k)
	# attributes
	var shown_attrs: Dictionary = attrs if fate else _current_attrs()
	var cells := []
	for k in Attributes.LIST:
		var v := float(shown_attrs.get(k, 15.0)) + (5.0 if k == "fortune" and fate else 0.0)
		var shown := Attributes.fortune_word(v) if k == "fortune" else "%d [color=#5e4426]%s[/color]" % [roundi(v), Attributes.grade(v)]
		cells.append("[cell]%s [b]%s[/b]   [/cell]" % [Attributes.NAME[k].replace("Divine Sense", "Div. Sense").replace("Comprehension", "Compr."), shown])
	attr_label.text = "[table=3]" + "".join(cells) + "[/table]"
	var sd: Dictionary = Cultivation.STARTS[start]
	var speed := Talents.root_factor(r) if root_ok else 0.0
	var seed_b := Cultivation.seed_base_for(r) if root_ok else 0.0
	info.text = "%s\nSeclusion speed ×%.2f · the black seed multiplies it as you grow (×%.2f now, up to ×%.2f)\nStart: %s — %s" % [
		(Talents.root_name(r) + (" · " + Talents.tier_name(r) if Talents.mutation(r) != "" else "")) if root_ok else "Pick 1–5 elements.",
		speed, seed_b, Cultivation.SEED_CAP_MULT * seed_b, sd.name, sd.sect if String(sd.sect) != "" else "no sect"]
	if not fate:
		info.text += "\n" + _choice_summary(cval)
	if begin_btn:
		begin_btn.disabled = not build_ok
		begin_btn.tooltip_text = "" if build_ok else _choice_summary(cval)

func _make_cultivator() -> Cultivator:
	var nm := name_edit.text.strip_edges()
	if nm == "":
		nm = "Lin Mo"
	var t := _current_talents()
	t["attrs"] = _current_attrs()
	return Cultivator.create(nm, gender, start, _current_root(), root_mode, difficulty,
		death_mode if difficulty == "cultivator" else ("legacy" if difficulty == "heaven" else "restart"), rng, t)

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
		draw_string(font, Vector2(28, 44), "Root-testing stone", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.95, 0.85, 0.6))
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
		var y := 64.0
		var h := minf(34.0, (size.y - 80.0) / maxf(1.0, rows.size()))
		for i in rows.size():
			var e: String = rows[i][0]
			var pur: int = rows[i][1]
			var k := clampf((t - 0.3 - i * 0.35) / 0.4, 0.0, 1.0)
			var col: Color = Arts.ELEMENTS[e].col if Arts.ELEMENTS.has(e) else Color(0.8, 0.8, 0.8)
			draw_string(font, Vector2(28, y + h * 0.7), Talents.el_name(e), HORIZONTAL_ALIGNMENT_LEFT, 120, 19, Color(0.95, 0.92, 0.85, 0.4 + 0.6 * k))
			var bar := Rect2(150, y + 6, size.x - 240, h - 12)
			draw_rect(bar, Color(0.1, 0.1, 0.12, 0.9))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * pur / 100.0 * k, bar.size.y)), Color(col, 0.9))
			if k > 0.0 and k < 1.0:
				draw_rect(Rect2(bar.position + Vector2(bar.size.x * pur / 100.0 * k - 6, -3), Vector2(10, bar.size.y + 6)), Color(1, 1, 0.9, 0.7))
			var is_mut := Talents.is_mutation(e)
			if is_mut and k >= 1.0:   # a mutation glows
				var pulse := 0.5 + 0.5 * sin(t * 5.0)
				draw_rect(bar.grow(3), Color(col.lightened(0.4), 0.5 + 0.3 * pulse), false, 2.0)
			draw_string(font, Vector2(size.x - 80, y + h * 0.7), "%d" % roundi(pur * k), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(1, 0.92, 0.7))
			y += h
		# the fusion flash: parents crackle together into the mutation
		if mut != "" and absf(t - fuse_t) < 0.35:
			var a := 1.0 - absf(t - fuse_t) / 0.35
			var c: Color = Arts.ELEMENTS[mut].col if Arts.ELEMENTS.has(mut) else Color.WHITE
			draw_rect(r.grow(-14), Color(c.lightened(0.5), 0.35 * a))
			var rr := RandomNumberGenerator.new()
			rr.seed = int(t * 40.0)
			for q in 5:
				var p0 := Vector2(rr.randf_range(150, size.x - 90), 70)
				var pts := PackedVector2Array([p0])
				for s in 6:
					pts.append(pts[-1] + Vector2(rr.randf_range(-30, 30), (size.y - 90) / 6.0))
				draw_polyline(pts, Color(1, 1, 0.9, a), 3.0)
		if mut != "" and t >= fuse_t:
			draw_string(font, Vector2(28, size.y - 22), "Mutated root: %s (%s)" % [Talents.el_name(mut), Talents.MUT_RARITY[Talents.MUT_KIND[mut]]], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(1, 0.85, 0.45))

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
			draw_string(brush, r.get_center() + Vector2(-26, 22), "命", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, Color(0.95, 0.8, 0.45))
			return
		draw_string(font, Vector2(16, 30), Talents.KIND_NAME[kind], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.95, 0.85, 0.6))
		var id := String(talent.get("id", ""))
		if id == "":
			draw_string(font, Vector2(16, 90), "None", HORIZONTAL_ALIGNMENT_LEFT, size.x - 30, 22, Color(0.9, 0.88, 0.8))
			draw_string(font, Vector2(16, 118), "an ordinary %s" % ("body" if kind == "physique" else ("frame" if kind == "bone" else "pair of eyes")), HORIZONTAL_ALIGNMENT_LEFT, size.x - 30, 15, Color(0.8, 0.78, 0.7))
			return
		var d := Talents.data(kind, id)
		var tc: Color = Talents.TIER_COL.get(d.tier, Color.WHITE)
		if emblem:   # the painted emblem in the tablet's top-right corner
			draw_texture_rect(emblem, Rect2(size.x - 78, 12, 64, 64), false)
		draw_string(brush, Vector2(16, 76), String(d.cn), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(d.col).lightened(0.25))
		draw_string(font, Vector2(16, 104), String(d.name), HORIZONTAL_ALIGNMENT_LEFT, size.x - 24, 18, Color(1, 0.95, 0.85))
		draw_rect(Rect2(16, 112, font.get_string_size(String(d.tier).capitalize(), HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 12, 20), tc.lightened(0.1))
		draw_string(font, Vector2(22, 127), String(d.tier).capitalize(), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1))
		var txt := String(d.txt[0])
		var lines := []
		var cur := ""
		for word in txt.split(" "):
			if font.get_string_size(cur + " " + word, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x > size.x - 30:
				lines.append(cur)
				cur = word
			else:
				cur = (cur + " " + word).strip_edges()
		lines.append(cur)
		for i in mini(lines.size(), 3):
			draw_string(font, Vector2(16, 150 + i * 16), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.9, 0.88, 0.8))
