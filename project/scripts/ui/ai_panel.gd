class_name AiPanel
extends PanelContainer
## Auto-battle settings: behaviour preset, gambit rules (IF condition THEN action),
## art priority order and per-slot auto-cast. Pauses the battle while open.

var battle: Battle
var _box: VBoxContainer

const COND_LABEL := {"always": "Always", "hp_below": "My HP below %", "qi_above": "My Qi above %",
	"enemy_close": "Enemy closer than", "enemy_casting": "Enemy starts a technique", "enemy_far": "Enemy farther than"}
const VALUES := [0, 20, 35, 50, 70, 120, 300]

func open(b: Battle) -> void:
	battle = b
	get_tree().paused = true
	visible = true
	_rebuild()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	position = Vector2(260, 90)
	custom_minimum_size = Vector2(1400, 880)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.93, 0.89, 0.8, 0.97)   # parchment placeholder
	sb.border_color = Color(0.2, 0.15, 0.1)
	sb.set_border_width_all(4)
	sb.set_content_margin_all(24)
	add_theme_stylebox_override("panel", sb)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1350, 830)
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 12)
	scroll.add_child(_box)

func _label(t: String, size := 30) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.15, 0.1, 0.08))
	return l

func _btn(t: String, cb: Callable, on := false) -> Button:
	var b := Button.new()
	b.text = t
	b.toggle_mode = true
	b.button_pressed = on
	b.custom_minimum_size = Vector2(0, 64)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(cb)
	return b

func _rebuild() -> void:
	for c in _box.get_children():
		c.queue_free()
	var br := battle.player_brain
	var p := battle.player
	_box.add_child(_label("Auto-battle settings", 40))
	# presets
	_box.add_child(_label("Behaviour", 28))
	var row := HBoxContainer.new()
	for pr in ["aggressive", "balanced", "defensive", "conserve"]:
		row.add_child(_btn(pr.capitalize(), func(): br.preset = pr; _rebuild(), br.preset == pr))
	_box.add_child(row)
	# gambits
	_box.add_child(_label("Rules (checked top to bottom)", 28))
	for gi in br.gambits.size():
		var g: Dictionary = br.gambits[gi]
		var r := HBoxContainer.new()
		r.add_child(_btn("ON" if g.on else "OFF", func(): g.on = not g.on; _rebuild(), g.on))
		r.add_child(_label("IF", 26))
		r.add_child(_btn(COND_LABEL[g.cond], func(): g.cond = _cycle(FighterBrain.CONDITIONS, g.cond); _rebuild()))
		if g.cond in ["hp_below", "qi_above", "enemy_close", "enemy_far"]:
			r.add_child(_btn(str(g.value), func(): g.value = _cycle(VALUES, g.value); _rebuild()))
		r.add_child(_label("THEN", 26))
		r.add_child(_btn(_action_label(g.action), func(): g.action = _cycle(FighterBrain.ACTIONS, g.action); _rebuild()))
		_box.add_child(r)
	var add := HBoxContainer.new()
	add.add_child(_btn("+ Add rule", func(): br.gambits.append({"cond": "always", "value": 0, "action": "attack", "on": true}); _rebuild()))
	if br.gambits.size() > 0:
		add.add_child(_btn("- Remove last", func(): br.gambits.pop_back(); _rebuild()))
	_box.add_child(add)
	# priority
	_box.add_child(_label("Technique priority (tap ↑ to raise)", 28))
	var lo := p.current_loadout()
	for idx in br.priority.size():
		var slot: int = br.priority[idx]
		var r2 := HBoxContainer.new()
		r2.add_child(_label("%d. %s" % [idx + 1, Techniques.get_def(lo[slot]).name], 24))
		if idx > 0:
			r2.add_child(_btn("↑", func(): br.priority.remove_at(idx); br.priority.insert(idx - 1, slot); _rebuild()))
		_box.add_child(r2)
	# auto-cast
	_box.add_child(_label("Auto-cast while playing manually (ToI style)", 28))
	var r3 := HBoxContainer.new()
	for i in lo.size():
		r3.add_child(_btn(Techniques.get_def(lo[i]).short, func(): p.auto_slots[i] = not p.auto_slots[i]; _rebuild(), p.auto_slots[i]))
	_box.add_child(r3)
	var close := _btn("Close and resume", func(): visible = false; get_tree().paused = false)
	close.toggle_mode = false
	_box.add_child(close)

func _cycle(arr: Array, cur):
	var i := arr.find(cur)
	return arr[(i + 1) % arr.size()]

func _action_label(a: String) -> String:
	if a.begins_with("slot"):
		var i := int(a.substr(4)) - 1
		var lo := battle.player.current_loadout()
		return "Use " + (Techniques.get_def(lo[i]).name if i < lo.size() else a)
	return {"dodge": "Dodge", "retreat": "Retreat", "attack": "Strike"}.get(a, a)
