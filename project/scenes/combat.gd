extends Node
## Combat screen (combat v2): world + HUD + loadout panel (L) + AI settings (Esc) + result buttons.

var world: CombatWorld
var hud: CombatHud
var loadout_panel: LoadoutPanel
var ai_panel: AiPanel
var pause_menu: PauseMenu
var result_box: HBoxContainer

func _ready() -> void:
	Controls.ensure()
	var opts: Dictionary = get_tree().root.get_meta("combat_opts", {"mode": "map", "element": "fire", "form": "sword", "companions": 0, "situational": "none", "realm": "fe"}).duplicate()
	opts["seed"] = int(Time.get_ticks_msec()) % 100000
	world = CombatWorld.new()
	add_child(world)
	world.setup(opts.mode, opts)
	world.finished.connect(func(_r): result_box.visible = true)
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = CombatHud.new()
	hud.world = world
	ui.add_child(hud)
	world.message.connect(hud.push_log)
	loadout_panel = LoadoutPanel.new()
	ui.add_child(loadout_panel)
	ai_panel = AiPanel.new()
	ui.add_child(ai_panel)
	pause_menu = PauseMenu.new()
	ui.add_child(pause_menu)
	pause_menu.open_loadout.connect(func(): loadout_panel.open(world))
	pause_menu.open_ai.connect(func(): ai_panel.open(world))
	pause_menu.to_menu.connect(_menu)
	result_box = HBoxContainer.new()
	result_box.position = Vector2(760, 600)
	result_box.add_theme_constant_override("separation", 30)
	result_box.visible = false
	var life: bool = bool(opts.get("life", false))
	var buttons := [["Return to your cave", _to_residence]] if life else [["Again", func(): get_tree().reload_current_scene()], ["Menu", _menu]]
	if life:
		pause_menu.to_menu.disconnect(_menu)
		pause_menu.to_menu.connect(func(): _to_residence(true))
	for spec in buttons:
		var b := Button.new()
		b.text = spec[0]
		b.custom_minimum_size = Vector2(180, 70)
		b.add_theme_font_size_override("font_size", 26)
		b.pressed.connect(spec[1])
		result_box.add_child(b)
	ui.add_child(result_box)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("loadout") and not ai_panel.visible and not pause_menu.visible:
		if loadout_panel.visible: loadout_panel.close()
		else: loadout_panel.open(world)
	elif e.is_action_pressed("pause"):
		if loadout_panel.visible: loadout_panel.close()
		elif ai_panel.visible: ai_panel.close()
		elif pause_menu.visible: pause_menu.close()
		else: pause_menu.open()

## M1a: bring the fight's outcome and loot back to the cave residence.
func _to_residence(retreat := false) -> void:
	get_tree().paused = false
	var r: Dictionary = world.life_result()
	if retreat and world.running:
		r["result"] = "retreat"
	get_tree().root.set_meta("combat_result", r)
	# M1b: fights started from the map (travel events) return to the map; the rest to the place you are at
	var back := String(get_tree().root.get_meta("return_scene", "res://scenes/residence.tscn"))
	if get_tree().root.has_meta("return_scene"):
		get_tree().root.remove_meta("return_scene")
	get_tree().change_scene_to_file(back)

func _menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/boot.tscn")
