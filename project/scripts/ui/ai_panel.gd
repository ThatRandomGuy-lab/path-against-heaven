class_name AiPanel
extends PanelContainer
## Auto-battle settings (Esc): preset, IF/THEN rules, priority, plus auto-resolve. Pauses the game.

var world: CombatWorld
var _box: VBoxContainer

const COND_LABEL := {"always": "Always", "hp_below": "My Vitality below %", "qi_above": "My Qi above %",
	"enemy_close": "Enemy closer than", "enemy_far": "Enemy farther than", "bullets_near": "Shots about to hit me"}
const VALUES := [0, 20, 40, 60, 80, 150, 300]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	position = Vector2(160, 30)
	custom_minimum_size = Vector2(1600, 1020)
	add_theme_stylebox_override("panel", Ui.parchment())
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1540, 970)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_box)

func open(w: CombatWorld) -> void:
	world = w
	get_tree().paused = true
	visible = true
	move_to_front()
	_rebuild()

func close() -> void:
	visible = false
	get_tree().paused = false

func _rebuild() -> void:
	for c in _box.get_children():
		c.queue_free()
	var br := world.player_brain
	_box.add_child(Ui.label("Auto-battle settings  (T toggles auto-battle; it is OFF unless you turn it on)", 30))
	var row := HBoxContainer.new()
	for pr in ["aggressive", "balanced", "defensive", "conserve"]:
		row.add_child(Ui.button(pr.capitalize(), func(): br.preset = pr; _rebuild(), br.preset == pr))
	_box.add_child(row)
	_box.add_child(Ui.label("Rules (checked top to bottom)", 26))
	for g in br.gambits:
		var r := HBoxContainer.new()
		r.add_child(Ui.button("ON" if g.on else "OFF", func(): g.on = not g.on; _rebuild(), g.on))
		r.add_child(Ui.label(" IF ", 22))
		r.add_child(Ui.button(COND_LABEL[g.cond], func(): g.cond = _cycle(Brain2D.CONDITIONS, g.cond); _rebuild()))
		if g.cond in ["hp_below", "qi_above", "enemy_close", "enemy_far"]:
			r.add_child(Ui.button(str(g.value), func(): g.value = _cycle(VALUES, g.value); _rebuild()))
		r.add_child(Ui.label(" THEN ", 22))
		r.add_child(Ui.button(_action_label(g.action), func(): g.action = _cycle(Brain2D.ACTIONS, g.action); _rebuild()))
		_box.add_child(r)
	var add := HBoxContainer.new()
	add.add_child(Ui.button("+ Add rule", func(): br.gambits.append({"cond": "always", "value": 0, "action": "basic", "on": true}); _rebuild()))
	if br.gambits.size() > 0:
		add.add_child(Ui.button("- Remove last", func(): br.gambits.pop_back(); _rebuild()))
	_box.add_child(add)
	_box.add_child(Ui.label("Technique priority (tap ↑ to raise)", 26))
	for idx in br.priority.size():
		var key: String = br.priority[idx]
		var r2 := HBoxContainer.new()
		r2.add_child(Ui.label("%d. %s" % [idx + 1, _action_label(key)], 22))
		if idx > 0:
			r2.add_child(Ui.button("↑", func(): br.priority.remove_at(idx); br.priority.insert(idx - 1, key); _rebuild()))
		_box.add_child(r2)
	var end := HBoxContainer.new()
	end.add_child(Ui.button("Auto-resolve this fight now", func(): close(); world.auto_resolve()))
	var c := Ui.button("Close and resume", close)
	c.toggle_mode = false
	end.add_child(c)
	_box.add_child(end)

func _cycle(arr: Array, cur):
	return arr[(arr.find(cur) + 1) % arr.size()]

func _action_label(a: String) -> String:
	var p := world.player
	match a:
		"dodge": return "Movement art (dodge)"
		"ward": return "Raise ward (Shift)"
		"retreat": return "Retreat"
		"basic": return "Basic art"
		"item0": return "Use a healing pill (first slot with one)"
	var keys := {"t0": "RMB", "t1": "Q", "t2": "E", "t3": "R", "divine": "F", "mystic": "G"}
	if keys.has(a):
		return "%s: %s" % [keys[a], Arts.tech(p.slot_tech(a)).get("name", "-")]
	return a
