extends Control
## M1a greybox character creation: name, gender, origin, spiritual root (Fate roll with 3 rerolls, or free
## Choice within the origin's limits), difficulty, death mode, save slot.

var rng := RandomNumberGenerator.new()
var origin := "mortal"
var root_mode := "fate"
var root := {}
var rerolls := 3
var chosen := {}            # Choice mode: element -> bool
var difficulty := "cultivator"
var death_mode := "choose"
var gender := "male"
var slot := "life1"

var name_edit: LineEdit
var origin_btns := {}
var root_label: Label
var reroll_btn: Button
var choice_box: GridContainer
var fate_box: VBoxContainer
var death_row: OptionButton
var info: Label

const VARIANTS := ["lightning", "ice", "wind"]

func _ready() -> void:
	rng.randomize()
	Controls.ensure()
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# M1b.1b: a painted ink landscape behind the creation panels
	if ResourceLoader.exists("res://art/ui/create_bg.jpg"):
		var art := TextureRect.new()
		art.texture = load("res://art/ui/create_bg.jpg")
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(art)
		var shade := ColorRect.new()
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
	var left := _panel(Vector2(80, 160), Vector2(520, 760))
	var lb: VBoxContainer = left.get_child(0)
	lb.add_child(Ui.label("Name", 24))
	name_edit = LineEdit.new()
	name_edit.text = "Lin Mo"
	name_edit.max_length = 24
	name_edit.add_theme_font_size_override("font_size", 24)
	lb.add_child(name_edit)
	lb.add_child(Ui.label("Gender", 24))
	lb.add_child(Ui.dropdown(["Male", "Female"], 0, func(i):
		gender = "male" if i == 0 else "female"
		if i == 1 and name_edit.text == "Lin Mo": name_edit.text = "Lin Xue"
		elif i == 0 and name_edit.text == "Lin Xue": name_edit.text = "Lin Mo", 460))
	lb.add_child(Ui.label("Difficulty", 24))
	var dl := Ui.label("Mortal: soft lifespan, gentler tribulations · Cultivator: hard lifespan · Heaven-Defier: permanent death, one ironman save", 17, Color(0.3, 0.25, 0.2))
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.custom_minimum_size = Vector2(460, 0)
	lb.add_child(dl)
	lb.add_child(Ui.dropdown(["Mortal", "Cultivator (main)", "Heaven-Defier"], 1, func(i):
		difficulty = ["mortal", "cultivator", "heaven"][i]
		death_row.disabled = difficulty != "cultivator"
		_refresh(), 460))
	lb.add_child(Ui.label("When you die (Cultivator)", 24))
	death_row = Ui.dropdown(["Choose at death", "Continue as an heir (legacy)", "Restart a new life"], 0, func(i):
		death_mode = ["choose", "legacy", "restart"][i], 460)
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
			slot_names.append("Slot %d — %s, %s%s" % [k + 1, x.name, x.realm, " (overwrite!)" if x.alive else " (dead)"])
			if first_free < 0 and not x.alive: first_free = k
	if first_free < 0: first_free = 2
	slot = "life%d" % (first_free + 1)
	lb.add_child(Ui.dropdown(slot_names, first_free, func(i): slot = "life%d" % (i + 1), 460))
	# --- middle: origins
	var mid := _panel(Vector2(630, 160), Vector2(600, 760))
	var mb: VBoxContainer = mid.get_child(0)
	mb.add_child(Ui.label("Origin", 30))
	for o in ["mortal", "genius", "demonic"]:
		var d: Dictionary = Cultivation.ORIGINS[o]
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.text = "%s — %s\n%s" % [d.name, d.start, d.blurb]
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(540, 190)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 23)
		b.pressed.connect(func(): _set_origin(o))
		mb.add_child(b)
		origin_btns[o] = b
	# --- right: root
	var right := _panel(Vector2(1260, 160), Vector2(580, 760))
	right.clip_contents = true
	var rb: VBoxContainer = right.get_child(0)
	rb.add_child(Ui.label("Spiritual root", 30))
	rb.add_child(Ui.label("Fate: rolled within your origin, 3 rerolls, +1 hidden fortune.\nChoice: pick within your origin's limits, no fortune bonus.", 18, Color(0.3, 0.25, 0.2)))
	rb.add_child(Ui.dropdown(["Fate (rolled)", "Choice (pick)"], 0, func(i):
		root_mode = "fate" if i == 0 else "choice"
		_refresh(), 520))
	fate_box = VBoxContainer.new()
	rb.add_child(fate_box)
	reroll_btn = Ui.button("Reroll (3 left)", func(): _reroll())
	reroll_btn.toggle_mode = false
	fate_box.add_child(reroll_btn)
	choice_box = GridContainer.new()
	choice_box.columns = 2
	rb.add_child(choice_box)
	root_label = Ui.label("", 24)
	root_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root_label.custom_minimum_size = Vector2(530, 0)
	rb.add_child(root_label)
	info = Ui.label("", 19, Color(0.3, 0.25, 0.2))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(520, 0)
	rb.add_child(info)
	# --- bottom buttons
	var begin := Button.new()
	begin.text = "Begin this life"
	begin.custom_minimum_size = Vector2(420, 72)
	begin.add_theme_font_size_override("font_size", 30)
	begin.position = Vector2(1420, 960)
	begin.pressed.connect(_begin)
	add_child(begin)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(200, 72)
	back.add_theme_font_size_override("font_size", 26)
	back.position = Vector2(80, 960)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/boot.tscn"))
	add_child(back)
	_set_origin("mortal")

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

func _set_origin(o: String) -> void:
	origin = o
	for k in origin_btns:
		origin_btns[k].button_pressed = k == o
	rerolls = 3
	root = Cultivation.roll_root(o, rng)
	chosen.clear()
	for e in root.elements:
		chosen[e] = true
	_refresh()

func _reroll() -> void:
	if rerolls <= 0:
		return
	rerolls -= 1
	root = Cultivation.roll_root(origin, rng)
	_refresh()

func _choice_pool() -> Array:
	if origin == "demonic":
		return []
	return Cultivation.FIVE + (VARIANTS if origin == "genius" else [])

func _toggle(e: String, on: bool) -> void:
	var o: Dictionary = Cultivation.ORIGINS[origin]
	if origin == "genius":
		chosen.clear()
		if on: chosen[e] = true
	else:
		if on: chosen[e] = true
		else: chosen.erase(e)
	var count := chosen.keys().size()
	if origin == "mortal" and count > int(o.elements[1]):
		chosen.erase(e)
	_refresh()

func _choice_root() -> Dictionary:
	var o: Dictionary = Cultivation.ORIGINS[origin]
	if origin == "demonic":
		return {"elements": ["blood"], "purity": int(o.purity)}
	return {"elements": chosen.keys(), "purity": int(o.purity)}

func _choice_valid() -> bool:
	var o: Dictionary = Cultivation.ORIGINS[origin]
	if origin == "demonic":
		return true
	var n := chosen.keys().size()
	return n >= int(o.elements[0]) and n <= int(o.elements[1])

func _refresh() -> void:
	if root_label == null:
		return
	fate_box.visible = root_mode == "fate"
	reroll_btn.text = "Reroll (%d left)" % rerolls
	reroll_btn.disabled = rerolls <= 0
	for ch in choice_box.get_children():
		ch.queue_free()
	choice_box.visible = root_mode == "choice"
	if root_mode == "choice":
		for e in _choice_pool():
			var cb := CheckBox.new()
			cb.text = Arts.ELEMENTS[e].name
			cb.button_pressed = chosen.has(e)
			cb.focus_mode = Control.FOCUS_NONE
			cb.add_theme_font_size_override("font_size", 22)
			cb.add_theme_color_override("font_color", Color(0.15, 0.1, 0.08))
			cb.toggled.connect(func(on): _toggle(e, on))
			choice_box.add_child(cb)
	var r := root if root_mode == "fate" else _choice_root()
	var o: Dictionary = Cultivation.ORIGINS[origin]
	var limits := "Blood root (fixed)" if origin == "demonic" else ("%d–%d elements" % [o.elements[0], o.elements[1]] if o.elements[0] != o.elements[1] else "1 element")
	if root_mode == "choice" and not _choice_valid():
		root_label.text = "Pick %s." % limits
	else:
		root_label.text = Cultivation.root_name(r)
	var speed := Cultivation.root_factor(r)
	info.text = "Origin limits: %s, %s purity.\nSeclusion speed ×%.2f%s\nSecret: %s" % [limits, Cultivation.PURITY[int(o.purity)], speed,
		"  · the black seed multiplies it as you grow" if o.get("seed", false) else ("  · +40% battle insight (harvest)" if float(o.get("harvest", 1.0)) > 1.0 else ""),
		o.secret]

func _begin() -> void:
	if root_mode == "choice" and not _choice_valid():
		return
	var r := root if root_mode == "fate" else _choice_root()
	var nm := name_edit.text.strip_edges()
	if nm == "":
		nm = "Lin Mo"
	var cv := Cultivator.create(nm, gender, origin, r, root_mode, difficulty, death_mode if difficulty == "cultivator" else ("legacy" if difficulty == "heaven" else "restart"), rng)
	Life.start_new(cv, rng.randi(), slot)
	get_tree().change_scene_to_file("res://scenes/residence.tscn")
