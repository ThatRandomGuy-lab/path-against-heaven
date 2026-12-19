class_name LoadoutPanel
extends PanelContainer
## Loadout screen (L): basic art from collected manuals, ultimate / movement / 4 slots,
## and per-skill Auto toggles (all OFF by default). Pauses the game while open.

var world: CombatWorld
var _box: VBoxContainer

const LEARNED := {
	"ult": ["thunder", "sword_storm"],
	"move": ["cloud_step", "blink"],
	"skill": ["fan", "sword_rain", "frost_ring", "spike", "qi_barrier", "heal"],
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	position = Vector2(200, 60)
	custom_minimum_size = Vector2(1520, 940)
	add_theme_stylebox_override("panel", Ui.parchment())
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1470, 900)
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_box)

func open(w: CombatWorld) -> void:
	world = w
	get_tree().paused = true
	visible = true
	_rebuild()

func close() -> void:
	visible = false
	get_tree().paused = false

func _rebuild() -> void:
	for c in _box.get_children():
		c.queue_free()
	var p := world.player
	var lo: Dictionary = p.loadout()
	_box.add_child(Ui.label("Loadout %d of 3" % (p.loadout_idx + 1), 38))
	var tabs := HBoxContainer.new()
	for i in 3:
		tabs.add_child(Ui.button("Loadout %d" % (i + 1), func(): p.loadout_idx = i; p.rebuild_basic(); _rebuild(), p.loadout_idx == i))
	_box.add_child(tabs)
	# basic art
	var art: Dictionary = lo.basic
	_box.add_child(Ui.label("Basic Art (left click): %s  —  %s × %s" % [art.get("name", "?"), Arts.ELEMENTS[p.element].name, Arts.FORMS[art.form].name], 26))
	_box.add_child(Ui.label(Affixes.describe(art.get("affixes", []), int(art.get("mastery", 5))), 20, Affixes.GRADE_COL.get(art.get("grade", "mortal"), Color.BLACK).darkened(0.45)))
	_box.add_child(Ui.label("Collected manuals (click to equip as Basic Art):", 24))
	for m in p.manuals:
		var row := HBoxContainer.new()
		var b := Ui.button(m.name, func(): lo.basic = m; p.rebuild_basic(); _rebuild(), m == art)
		row.add_child(b)
		var tag := Ui.label("  [%s]" % m.grade.capitalize(), 20, Affixes.GRADE_COL[m.grade].darkened(0.35))
		row.add_child(tag)
		row.add_child(Ui.label("  " + ", ".join(m.affixes.map(func(k): return Affixes.POOL[k].name)) if m.affixes.size() > 0 else "  (no affixes)", 18))
		_box.add_child(row)
	# technique slots with Auto toggles
	_box.add_child(Ui.label("Techniques  (Auto = cast automatically when ready; OFF by default)", 26))
	_slot_row("Ultimate (right click)", "ult", "ult", -1)
	_slot_row("Movement art (Space)", "move", "move", -1)
	for i in 4:
		_slot_row("Slot %d" % (i + 1), "skill", "slot%d" % (i + 1), i)
	var row2 := HBoxContainer.new()
	row2.add_child(Ui.label("Flying swords (R)   ", 22))
	row2.add_child(Ui.button("Auto: ON" if p.auto_on("swords") else "Auto: OFF", func(): _toggle("swords"), p.auto_on("swords")))
	_box.add_child(row2)
	var close_b := Ui.button("Close and resume", close)
	close_b.toggle_mode = false
	_box.add_child(close_b)

func _slot_row(label: String, kind: String, key: String, idx: int) -> void:
	var p := world.player
	var lo: Dictionary = p.loadout()
	var cur: String = lo.get(key, "") if idx < 0 else lo.slots[idx]
	var row := HBoxContainer.new()
	row.add_child(Ui.label(label + ":  ", 22))
	row.add_child(Ui.button(Arts.tech(cur).get("name", "-") + "  ▸", func(): _cycle(kind, key, idx)))
	if kind != "move":
		row.add_child(Ui.button("Auto: ON" if p.auto_on(key) else "Auto: OFF", func(): _toggle(key), p.auto_on(key)))
	_box.add_child(row)

func _cycle(kind: String, key: String, idx: int) -> void:
	var lo: Dictionary = world.player.loadout()
	var list: Array = LEARNED[kind]
	if idx < 0:
		lo[key] = list[(list.find(lo.get(key, "")) + 1) % list.size()]
	else:
		lo.slots[idx] = list[(list.find(lo.slots[idx]) + 1) % list.size()]
	_rebuild()

func _toggle(key: String) -> void:
	var lo: Dictionary = world.player.loadout()
	if not lo.has("auto"):
		lo["auto"] = {}
	lo.auto[key] = not bool(lo.auto.get(key, false))
	_rebuild()
