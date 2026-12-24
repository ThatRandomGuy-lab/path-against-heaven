class_name LoadoutPanel
extends PanelContainer
## Loadout screen (L): basic art from collected manuals; RMB/Q/E techniques, R divine art, F mystical
## ability, Space movement art; per-slot Auto toggles (all OFF by default). Pauses the game while open. What you change
## here is kept after the fight; between fights the same sets stand in the character screen, tab Techniques.

var world: CombatWorld
var _box: VBoxContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	position = Vector2(40, 30)
	custom_minimum_size = Vector2(1840, 1020)
	add_theme_stylebox_override("panel", Ui.parchment())
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1780, 970)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_box)

func open(w: CombatWorld) -> void:
	world = w
	get_tree().paused = true
	visible = true
	move_to_front()   # above the HUD's auto-battle button
	_rebuild()

func close() -> void:
	visible = false
	get_tree().paused = false

func _rebuild() -> void:
	for c in _box.get_children():
		c.queue_free()
	var p := world.player
	var lo: Dictionary = p.loadout()
	_box.add_child(Ui.label("%s — Technique Set %d of 3 (Tab swaps in battle)" % [p.fname, p.loadout_idx + 1], 34))
	var tabs := HBoxContainer.new()
	for i in p.loadouts.size():
		tabs.add_child(Ui.button("Set %d" % (i + 1), func(): p.loadout_idx = i; p.rebuild_basic(); _rebuild(), p.loadout_idx == i))
	_box.add_child(tabs)
	var art: Dictionary = lo.basic
	_box.add_child(Ui.label("Basic Art (left click): %s  —  %s × %s" % [art.get("name", "?"), Arts.ELEMENTS[p.element].name, Arts.FORMS[art.form].name], 24))
	_box.add_child(Ui.label(Affixes.describe(art.get("affixes", []), int(art.get("mastery", 5))), 18, Affixes.GRADE_COL.get(art.get("grade", "mortal"), Color.BLACK).darkened(0.45)))
	if p.hero:
		_box.add_child(Ui.label("Your manuals (click one to use it as Basic Art):", 22))
		for m in p.manuals:
			var row := HBoxContainer.new()
			row.add_child(Ui.button(m.name, func(): _use(m), m == art))
			row.add_child(Ui.label("  [%s]" % m.grade.capitalize(), 18, Affixes.GRADE_COL[m.grade].darkened(0.35)))
			row.add_child(Ui.label("  " + (", ".join(m.affixes.map(func(k): return Affixes.POOL[k].name)) if m.affixes.size() > 0 else "(no affixes)"), 16))
			_box.add_child(row)
	_box.add_child(Ui.label("Techniques  (Auto = cast automatically when ready; OFF by default)", 24))
	_slot_row("Right click", "skill", "t0")
	_slot_row("Q", "skill", "t1")
	_slot_row("E", "skill", "t2")
	_slot_row("R", "skill", "t3")
	_slot_row("F  Divine Art (fills from damage dealt and taken)", "divine", "divine")
	_slot_row("G  Mystical Ability" + ("" if p.mystic_unlocked() else "  [unlocks at Foundation Establishment]"), "mystic", "mystic")
	_slot_row("Space  Movement art", "move", "move")
	var close_b := Ui.button("Close and resume", close)
	close_b.toggle_mode = false
	_box.add_child(close_b)

func _slot_row(label: String, kind: String, key: String) -> void:
	var p := world.player
	var cur := p.slot_tech(key)
	var row := HFlowContainer.new()   # M1b.3: the buttons wrap under a long label at the largest text
	row.add_child(Ui.label(label + ":  ", 20))
	row.add_child(Ui.button(Arts.tech(cur).get("name", "—") + "  ▸", func(): _cycle(kind, key)))
	if kind != "move":
		row.add_child(Ui.button("Auto: ON" if p.auto_on(key) else "Auto: OFF", func(): _toggle(key), p.auto_on(key)))
	_box.add_child(row)

func _cycle(kind: String, key: String) -> void:
	var lo: Dictionary = world.player.loadout()
	var list: Array = Arts.LEARNED[kind]
	if not world.hero.arts.is_empty() and world.player == world.hero:   # only what you have learned, and only in an open slot
		list = list.filter(func(id): return world.hero.arts.has(id))
		if Life.current and ArtBook.shut(Life.current.c, key) != "":
			return
	if list.is_empty():
		return
	Arts.put_slot(lo, key, list[(list.find(Arts.in_slot(lo, key)) + 1) % list.size()])
	_rebuild()

## The basic art is the same in all three sets.
func _use(m: Dictionary) -> void:
	for lo in world.player.loadouts:
		lo.basic = m
	world.player.rebuild_basic()
	_rebuild()

func _toggle(key: String) -> void:
	var lo: Dictionary = world.player.loadout()
	if not lo.has("auto"):
		lo["auto"] = {}
	lo.auto[key] = not bool(lo.auto.get(key, false))
	_rebuild()
